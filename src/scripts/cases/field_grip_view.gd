extends Node3D
## One transparent depth buffer for a real skinned hand, instrument and cuff.
const HAND:=preload("res://scripts/cases/field_hand_rig.gd")
var art:=Node2D.new()
var view:=SubViewport.new()
var rig:=HAND.new()
var camera:Camera3D
var tool:String
var target:Node3D
var reach:=0.
var elapsed:=0.
var lock_lean:=Vector3.ZERO
var sway:=Vector2.ZERO
var previous:=Vector3.ZERO
var exposure:=.69
var environment_light: RefCounted

func bind_lighting(level: Node3D, storm: StormWindows) -> void:
	environment_light = preload("res://scripts/cases/field_radiance.gd").new()
	environment_light.bind(level,actor,storm)

func _physics_process(delta: float) -> void:
	if environment_light and art.visible and is_instance_valid(camera):
		environment_light.sample(camera,delta)

var actor:Player
var phase:=0.
var breath:=0.
var stride_weight:=0.
var trailing_step:=0.
var lock_point:=Vector3.ZERO
var reach_axis:=Vector3.FORWARD
const MASS:={"torch":1.1,"camera":1.43,"handset":1.25,"key":.69,"photo":.81,"folio":1.16,"cassette":.97,"print":.88,"sample":.75,"tweezers":.90,"lift_tape":.79}
var last_contact:=Vector2.ZERO
var switch_time:=0.
var stowed:=false
var clock:=0.
var shutter:=0.
var player_projection := false
var projection_fov := -1.0
var crop_shift:=.232
var last_shift:=-1.
# Carriers are brought briefly into reading distance before the journal opens.
const INSPECTION_WRISTS := {
	"key": Vector3(.113,-.128,-.36), "cassette": Vector3(.126,-.122,-.34),
	"photo": Vector3(.135,-.12,-.36), "folio": Vector3(.144,-.128,-.39)
}
var last_switch:=true
var switch_pulse:=0.
var near_wall:=0.
var running:=0.
var panel:=SubViewportContainer.new()

## Submit the first physical document to this rig's actual MSAA render target
## while the loading sheet is up. Label3D creates its surfaces on an idle frame.
func warm_document() -> void:
	var previous_tool: String = rig.kind
	var previous_title: String = rig.inscription
	var previous_excerpt: String = rig.abstract
	var previous_pose: Transform3D = rig.hand.transform
	var was_processing := is_processing()
	var was_visible := art.visible
	var previous_update := view.render_target_update_mode
	set_process(false)
	art.hide()
	# Populate both font sizes in the actual 3D atlas before the first
	# document. Two test letters left a burst of glyph uploads at pickup.
	const GLYPHS := "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789.,:;!?()–—‘’'-/ÁČĎÉĚÍŇÓŘŠŤÚŮÝŽáčďéěíňóřšťúůýž"
	rig.inscription = GLYPHS
	rig.abstract = GLYPHS
	rig.equip("folio")
	rig.pose(1.0, 0.0, 0.0, Vector2.ZERO, exposure)
	if rig.camera.projection == Camera3D.PROJECTION_FRUSTUM:
		rig.hand.position = INSPECTION_WRISTS["folio"]
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for frame in 3:
		await get_tree().process_frame
	rig.inscription = previous_title
	rig.abstract = previous_excerpt
	rig.equip(previous_tool)
	rig.hand.transform = previous_pose
	art.visible = was_visible
	view.render_target_update_mode = previous_update
	set_process(was_processing)


func change_tool(kind:String)->void:
	if tool==kind:return
	tool=kind
	# Repeated wheel steps change the pending tool without pulling the hand
	# back on screen. Reverse a partially drawn tool at its current height.
	if switch_time<=0.0:
		var duration:=.19+.078*float(MASS.get(rig.kind,1.))
		switch_time=maxf(.001,.135*clampf(elapsed/duration,0.,1.))
	stowed=kind==""

var has_shutter:=false
var has_stop:=false
var side_light:=false
var beam_angle:=12
var lens_offset:=0.

func _seat_instrument(kind:String)->void:
	rig.equip(kind)
	if kind=="torch":rig.fit_shutter(has_shutter,has_stop,beam_angle if side_light else 0)
	art.name="TraceTool" if kind in ["tweezers","lift_tape"] else "SamplingTool"

func setup(cam:Camera3D,kind:String,person:Player=null)->void:
	camera=cam
	actor=person
	tool=kind
	name="FieldGrip"
	add_child(art)
	panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	panel.position=Vector2.ZERO
	art.add_child(panel)
	# The upper 144 scanlines of the first-person buffer contain no equipment.
	# Preserve the original pixels per degree and shift the projection centre.
	view.size=Vector2i(708,706 if actor else 850)
	view.transparent_bg=true
	view.own_world_3d=true
	view.msaa_3d=Viewport.MSAA_2X
	view.positional_shadow_atlas_size=0
	# The render target has a fixed pixel size even before a window resize.
	panel.custom_minimum_size = Vector2(view.size)
	panel.size = Vector2(view.size)
	panel.add_child(view)
	view.add_child(rig)
	rig.build()
	rig.field_chain=person!=null
	panel.position=-rig.camera.unproject_position(Vector3.ZERO)
	_seat_instrument(kind)
	visibility_changed.connect(_sync_visibility)
	previous=camera.global_basis.z
	_sync_visibility()
	_process(0.)

func _sync_visibility()->void:
	art.visible=is_visible_in_tree() and not stowed

var contact_depth := .47
# A pickup is a transaction. The tween runs only after a clear approach.
var posture:="stand"
var offset:=Vector3.ZERO
var stance:=Vector3.ZERO
var gaze:=Vector3.FORWARD
var facing:=Vector3.FORWARD
var progress:=0.
var interrupted:=false
var returning:=false
var moving:=false
var point_owner:Node3D
var duration:=.0
var probe:=SphereShape3D.new()

func clearance(from:Vector3,motion:Vector3)->bool:
	if motion.length_squared()<.00001:return true
	probe.radius=.11
	var q:=PhysicsShapeQueryParameters3D.new()
	q.shape=probe
	q.transform=Transform3D(Basis.IDENTITY,from)
	q.collision_mask=1
	q.exclude=[actor.get_rid()]
	q.motion=motion
	var sweep:=actor.get_world_3d().direct_space_state.cast_motion(q)
	return sweep.size()==2 and sweep[0]>.999

# Preview and commit use the same head, world geometry and contact point.
# An invalid path must not switch equipment or start the arm animation.
func sample_offset(mark:Node3D)->Vector3:
	if moving:return Vector3.INF
	var eye:=actor.head.global_position
	var goal:=mark.global_position
	var line:=goal-eye
	var level:=goal.y-actor.global_position.y
	var flat:=Vector2(line.x,line.z).length()
	var direction:=line.normalized()
	var normal:=mark.global_basis.y
	var wall:=absf(normal.y)<.55
	if wall and normal.dot(direction)>0.:normal=-normal
	var distance:=.616 if not GameState.calm_motion else .665
	var destination:=goal-direction*minf(line.length(),distance)
	if wall:destination=destination.lerp(goal+normal*distance,.12)
	var travel:=destination-eye
	# On the floor the knees can travel a little further forward. Keep
	# the original wrist-to-contact distance and check the whole lean.
	var low := level < .28 and not wall
	if flat > (1.29 if low else 1.17) or line.length() > (2.16 if low else 2.07):
		return Vector3.INF
	if travel.y < -1.18 or travel.y > .24 or Vector2(travel.x,travel.z).length() > (.92 if low else .82):
		return Vector3.INF
	if not clearance(eye,travel):return Vector3.INF
	var sight:=PhysicsRayQueryParameters3D.create(destination,goal-direction*.058,1,[actor.get_rid()])
	if not actor.get_world_3d().direct_space_state.intersect_ray(sight).is_empty():return Vector3.INF
	return travel

func plan(mark:Node3D)->bool:
	if not actor:return true
	var travel:=sample_offset(mark)
	if not travel.is_finite():
		GameState.show_message(tr("Move closer"),1.8)
		return false
	var wall:=absf(mark.global_basis.y.y)<.55
	var level:=mark.global_position.y-actor.global_position.y
	posture="wall" if wall else ("kneel" if level<.28 else ("crouch" if level<.66 else "lean"))
	offset=travel
	stance=actor.global_position
	gaze=-camera.global_basis.z
	facing=-actor.global_basis.z
	progress=0.
	moving=true
	interrupted=false
	returning=false
	point_owner=mark
	duration=.24+travel.length()*(.44 if GameState.calm_motion else .36)
	return true

func begin_stroke()->void:
	if not moving:return
	while progress<1. and not interrupted:
		await get_tree().process_frame

func finish_stroke()->bool:
	if not moving:return true
	returning=true
	while progress>0.:
		await get_tree().process_frame
	moving=false
	returning=false
	point_owner=null
	posture="stand"
	actor.field_offset=Vector3.ZERO
	return not interrupted

func update_stance(delta:float)->void:
	if not moving:return
	if not returning and (not actor.controls_enabled or not is_instance_valid(point_owner) or actor.global_position.distance_to(stance)>.14 or gaze.dot(-camera.global_basis.z)<.975 or facing.dot(-actor.global_basis.z)<.94 or not is_instance_valid(target) or tool!=rig.kind and switch_time==0.):
		interrupted=true
	var back:=returning or interrupted
	# On assisted pickup finish lowering the old tool before starting the
	# reach. Otherwise the new tool inherits a partially extended wrist.
	if not back and switch_time>0.:return
	if not back and not clearance(actor.head.global_position,offset):
		interrupted=true
		back=true
	progress=move_toward(progress,0. if back else 1.,delta/(duration*(.92 if back else 1.)))
	var t:=smoothstep(0.,1.,progress)
	actor.field_offset=offset*t
	if not GameState.calm_motion:
		# Hips drop before the final lean. Both ends are stationary.
		actor.field_offset.y-=.036*sin(PI*t)*clampf(-offset.y,0.,1.)

func follow_tip(point:Node3D)->void:
	target=point
	rig.jaw_pressure=0.
	point.hide()
	if actor and not RenderingServer.frame_pre_draw.is_connected(_seat_after_tween):
		RenderingServer.frame_pre_draw.connect(_seat_after_tween)

func _seat_after_tween()->void:
	if not is_instance_valid(target) or target.is_queued_for_deletion():
		RenderingServer.frame_pre_draw.disconnect(_seat_after_tween)
		return
	if reach<1. or switch_time>0. or not art.visible or not is_instance_valid(camera):return
	var point:=camera.to_local(target.global_position)
	if point.z>=-.18:return
	# SceneTree tweens advance after _process. Seat this frame's working end
	# without re-solving an already constrained wrist a second time.
	var shift:Vector3=point-(rig.hand.transform*rig.tip)
	rig.hand.position+=shift
	rig.wrist+=shift
	rig.elbow+=shift
	rig.shoulder+=shift
	last_contact=camera.unproject_position(target.global_position)
	contact_depth=-point.z

func _process(delta:float)->void:
	if not is_instance_valid(camera) or not is_instance_valid(art):return
	update_stance(delta)
	# Move the shoulder with the eye, before the key turns. Do not extend
	# the two arm segments to make up the distance to the escutcheon.
	if actor and not moving:
		if rig.kind=="key" and rig.turning_key and switch_time==0. and actor.controls_enabled:
			var line:=lock_point-actor.head.global_position
			var amount:=clampf(line.length()-.69,0.,.56)
			var bend:=smoothstep(.0,.14,elapsed)*(1.-smoothstep(.32,.49,elapsed))
			var lean:=line.normalized()*amount*bend
			if not GameState.calm_motion and line.length()<1.29 and clearance(actor.head.global_position,lean):
				lock_lean=lean
			else:lock_lean=Vector3.ZERO
		elif not lock_lean.is_zero_approx():lock_lean=lock_lean.move_toward(Vector3.ZERO,delta*3.5)
		actor.field_offset=lock_lean
	else:lock_lean=Vector3.ZERO
	if switch_time>0.:
		switch_time=maxf(0.,switch_time-delta)
		if switch_time==0.:
			reach=0.
			if not stowed:_seat_instrument(tool)
			elapsed=0.
	if stowed and switch_time==0.:
		art.hide()
		if actor:
			actor.field_offset=Vector3.ZERO
			actor.clear_field_torch()
		view.render_target_update_mode=SubViewport.UPDATE_DISABLED
		return
	var visible_now:=is_visible_in_tree() and camera.current
	if actor:visible_now=visible_now and actor.controls_enabled
	art.visible=visible_now
	var update := SubViewport.UPDATE_ALWAYS if visible_now else SubViewport.UPDATE_DISABLED
	if view.render_target_update_mode!=update:view.render_target_update_mode = update
	if not visible_now:
		if actor:
			actor.field_offset=Vector3.ZERO
			actor.clear_field_torch()
		return
	var screen:=get_viewport().get_visible_rect().size
	var h:=screen.y
	elapsed+=delta
	var speed:=0.
	var lit:=true
	if actor:
		speed=clampf(Vector2(actor.velocity.x,actor.velocity.z).length()/2.5,0.,1.5)
		lit=actor.flashlight.visible
		if actor.flashlight_on!=last_switch:
			last_switch=actor.flashlight_on
			switch_pulse=1.
	var brightness:=.38
	if actor and lit:
		brightness+=.29*sqrt(clampf(actor.flashlight.light_energy/maxf(.01,actor._flash_energy),0.,1.))+.11*clampf(actor.bounce.light_energy*12.,0.,1.)
	elif actor==null:brightness=.77
	if environment_light:
		var reflected := clampf(actor.bounce.light_energy * 12.,0.,1.) if lit else 0.
		brightness += environment_light.apply(rig,camera,delta,reflected)
	exposure=lerpf(exposure,brightness,1.-exp(-delta*10.))
	art.modulate=Color(exposure,exposure*.98,exposure*.94)
	var mass:float=MASS.get(rig.kind,1.)
	stride_weight=lerpf(stride_weight,speed,1.-exp(-delta*9.))
	breath+=delta*(1.45+.23*sin(clock*.57)+.38*running)
	phase+=delta*stride_weight*(6.1-.53*running)
	var drift:=camera.global_basis.inverse()*(camera.global_basis.z-previous)
	previous=camera.global_basis.z
	var inertia:=(Vector2(-drift.x,drift.y)/maxf(delta*60.0,.001)).limit_length(.04)
	sway=sway.lerp(inertia*mass,1.-exp(-delta*11./mass))
	var distance:=2.0
	if actor and actor.ray.is_colliding():distance=actor.ray.global_position.distance_to(actor.ray.get_collision_point())
	var unlocking:=rig.kind=="key" and rig.turning_key and switch_time<=0. and not camera.is_position_behind(lock_point)
	var active:=is_instance_valid(target) and not target.is_queued_for_deletion()
	near_wall=lerpf(near_wall,0. if active or unlocking else 1.-smoothstep(.22,.68,distance),1.-exp(-delta*12.))
	running=lerpf(running,1. if actor and actor.is_sprinting() and not active else 0.,1.-exp(-delta*9.))
	rig.wall=near_wall
	rig.sprint=running
	var rest:=Vector2(screen.x*.65,h*.665)+h*(sway+Vector2(.008*speed*sin(phase),(.003+.009*speed)*cos(phase)))
	rest+=h*Vector2(.035*near_wall+.018*running,.13*near_wall+.056*running)
	var tracking:=switch_time<=0.0 and rig.kind==tool and is_instance_valid(target) and not target.is_queued_for_deletion() and not camera.is_position_behind(target.global_position)
	var goal:=Vector3.ZERO
	if unlocking or tracking:
		goal=lock_point if unlocking else target.global_position
		var tip:=camera.unproject_position(goal)
		tracking=Rect2(screen*Vector2(.16,.15),screen*Vector2(.72,.71)).has_point(tip)
		if tracking:
			if reach<=0.:last_contact=rest
			var normal:=Vector3.UP if unlocking else camera.global_basis.inverse()*target.get_parent_node_3d().global_basis.y
			var toward:=camera.to_local(goal).normalized()
			if unlocking:normal=-toward
			elif normal.dot(toward)>0.:normal=-normal
			reach_axis=(toward*.78-normal*.22).normalized()
			last_contact=last_contact.move_toward(tip,delta*h*2.5)
	if moving:
		reach=smoothstep(.12,1.,progress) if tracking else move_toward(reach,0.,delta*4.)
	else:
		reach=move_toward(reach,1. if tracking else 0.,delta*(6. if tracking else 5.))
	var blend:=reach if moving else smoothstep(0.,1.,reach)
	rig.incidence=rig.incidence.slerp(reach_axis,1.-exp(-delta*21.))
	var draw_time:=.19+.078*mass
	var lift:=1.-smoothstep(0.,draw_time,elapsed)
	if switch_time>0.:lift=maxf(lift,1.-smoothstep(0.,.135,switch_time))
	if (unlocking or is_instance_valid(target)) and switch_time==0.:lift*=1.-blend
	if actor == null:
		var point:=rest.lerp(last_contact,blend)
		point.y-=sin(blend*PI)*.019*h
		point+=Vector2(.112*lift-.023*sin(PI*lift),.65*lift)*h
		art.position=point
		art.scale=Vector2.ONE*(h/776.)*(1.+blend*.065)
	clock+=delta
	var closed:=smoothstep(.015,.315,elapsed)
	if switch_time>0.:closed=smoothstep(0.,.135,switch_time)
	if returning or not is_instance_valid(target) or target.is_queued_for_deletion():
		rig.jaw_pressure=move_toward(rig.jaw_pressure,0.,delta*6.)
	shutter=move_toward(shutter,0.,delta*2.35)
	var press:=smoothstep(.0,.45,shutter)*(1.-smoothstep(.45,1.,shutter))
	rig.action_age=elapsed
	if tracking and moving and rig.kind=="print":
		# Steer from the trace, independently of the clock at pickup.
		rig.sweep=clampf(target.position.x/.04,-1.,1.)
	switch_pulse=move_toward(switch_pulse,0.,delta*5.5)
	rig.thumb_switch=sin(PI*switch_pulse)
	var show_torch:bool=rig.kind=="torch"
	var in_field:bool=actor!=null
	if in_field!=player_projection:
		player_projection=in_field
		projection_fov=-1.0
		if in_field:
			rig.camera.position=Vector3.ZERO
			panel.position=-Vector2(view.size)*.5
		else:
			rig.camera.set_orthogonal(.365,.025,1.2)
			rig.camera.position=Vector3(.065,-.1225,.56)
			panel.position=-rig.camera.unproject_position(Vector3.ZERO)
	if in_field:
		# Use an off-centre crop of the eye camera. It includes the working end,
		# wrist and coat while leaving the rest of the transparent buffer unallocated.
		crop_shift=lerpf(.50,.37,smoothstep(78.,100.,camera.fov)) if show_torch else .339
		if blend>0.:
			# Keep the entire stroke in the buffer, including the elbow side.
			crop_shift=lerpf(crop_shift,(last_contact.x-screen.x*.5)/h+.305,blend)
		if projection_fov!=camera.fov or last_shift!=crop_shift:
			last_shift=crop_shift
			projection_fov=camera.fov
			var near_plane:=.012
			var height_at_near:=2.0*near_plane*tan(deg_to_rad(camera.fov*.5))
			rig.camera.set_frustum(height_at_near*706./850.,Vector2(crop_shift,-72./850.)*height_at_near,near_plane,2.1)
		art.position=screen*.5+Vector2(crop_shift,72./850.)*h
		art.scale=Vector2.ONE*h/850.
		var stride := smoothstep(.0,1.5,stride_weight)
		var bob:=Vector3(.0036*stride*sin(phase),.0011*sin(breath)+stride*(.0028*cos(phase*2.-.42)+.00085*sin(phase)),.0016*stride*sin(phase*2.)+.0006*cos(breath))
		# A separate, slower settling component acts on the wrist only.
		trailing_step=lerpf(trailing_step,stride,1.-exp(-delta*5.7/mass))
		var settle:=trailing_step-stride
		bob+=Vector3(.0019*settle*sin(phase-.5),-.008*absf(settle),.006*settle)*mass
		var carry_motion:=(bob+Vector3(sway.x,-sway.y,0)*.13)*(1.-blend)
		if GameState.calm_motion:carry_motion*=.12
		carry_motion+=Vector3(-.034*near_wall+.008*running+.046*lift,-.081*near_wall-.038*running-.44*lift,.029*near_wall+.024*lift)
		rig.torch_origin=Vector3(.174,-.137,-.404)+carry_motion
		var action:=blend
		if unlocking:action=smoothstep(.15,.295,elapsed)*(1.-smoothstep(.32,.44,elapsed))
		if rig.kind=="camera":action=press
		rig.pose(closed,action,clock,sway,exposure)
		if rig.kind=="camera":
			rig.hand.position+=Vector3(.097,-.142,-.344)+carry_motion+Vector3(-.038,.079,.011)*press
		elif rig.kind=="handset":
			var listen:=smoothstep(.09,.46,elapsed)
			rig.hand.position+=Vector3(.121+.033*listen,-.126+.074*listen,-.36+.046*listen)+carry_motion
		elif not show_torch:
			# Put the wrist at a comfortable carrying height. The shaft and its
			# working end retain the dimensions and animations of the actual tool.
			var wrist:Vector3=INSPECTION_WRISTS.get(rig.kind,Vector3(.187,-.176,-.352))
			wrist+=carry_motion
			rig.hand.position=wrist-rig.hand.basis*Vector3(0,0,.009)
			if blend>0.0:
				if tracking:contact_depth=clampf(-camera.to_local(goal).z,.18,.945) if unlocking else -camera.to_local(goal).z
				var work_depth:=contact_depth
				var contact:=camera.to_local(camera.project_position(last_contact,work_depth))
				if moving and tracking:
					# Plan in the seated eye frame. Otherwise the rising camera
					# first drives the wrist deeper into the trace on withdrawal.
					contact=camera.to_local(goal)+camera.global_basis.inverse()*(actor.field_offset-offset)
				contact.y+=sin(PI*blend)*.023
				contact.x+=sin(PI*blend)*.032
				var tip_here:Vector3=rig.hand.transform*rig.tip
				rig.hand.position+=(contact-tip_here)*blend
	else:
		rig.pose(closed,maxf(blend,press),clock,sway,exposure)
	if in_field and blend<1.:
		# Preserve room perspective. Pull back only the carried arm at narrow FOV.
		var margin:=clampf(.7673/tan(deg_to_rad(camera.fov*.5)),.86,1.34)
		rig.hand.position.z-=.32*(margin-1.)*(1.-blend)
	if actor:
		rig.solve_arm(blend,blend>.001)
		if show_torch and camera.current:
			var grip:Transform3D=rig.hand.transform*rig.handle.transform
			lens_offset=move_toward(lens_offset,float(beam_angle) if side_light else 0.,delta*128.)
			if is_instance_valid(rig.rim):rig.rim.rotation.y=deg_to_rad(lens_offset)
			actor.flashlight.spot_angle=move_toward(actor.flashlight.spot_angle,14. if side_light else 36.,delta*132.)
			actor.set_field_torch(grip*HAND.TORCH_LENS,grip.basis.y.normalized().rotated(Vector3.UP,deg_to_rad(lens_offset)))
		else:
			actor.clear_field_torch()

func _exit_tree() -> void:
	if RenderingServer.frame_pre_draw.is_connected(_seat_after_tween):RenderingServer.frame_pre_draw.disconnect(_seat_after_tween)
	if is_instance_valid(actor):
		actor.field_offset=Vector3.ZERO
		actor.clear_field_torch()

func press_jaws(amount:float)->void:
	rig.jaw_pressure=amount
