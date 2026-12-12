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
var sway:=Vector2.ZERO
var previous:=Vector3.ZERO
var exposure:=.69
var actor:Player
var phase:=0.
var breath:=0.
var stride_weight:=0.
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
	rig.inscription = "Aa"
	rig.abstract = "Aa"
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

func _seat_instrument(kind:String)->void:
	rig.equip(kind)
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
	view.size=Vector2i(708,850)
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
	panel.position=-rig.camera.unproject_position(Vector3.ZERO)
	_seat_instrument(kind)
	visibility_changed.connect(_sync_visibility)
	previous=camera.global_basis.z
	_sync_visibility()
	_process(0.)

func _sync_visibility()->void:
	art.visible=is_visible_in_tree() and not stowed

var contact_depth := .47
var shoulder_lean:=.0

func follow_tip(point:Node3D)->void:
	# The old tool finishes lowering before the new tip approaches the find.
	target=point
	shoulder_lean=0.
	if actor and not GameState.calm_motion and actor.ray.is_colliding():
		var clear:=actor.ray.global_position.distance_to(actor.ray.get_collision_point())
		shoulder_lean=clampf(minf(clear-.4,-camera.to_local(point.global_position).z-.80),0.,.235)
	rig.jaw_pressure=0.
	# The real pickup anchor is the working end of the rendered instrument.
	point.hide()
	if actor and not RenderingServer.frame_pre_draw.is_connected(_seat_after_tween):
		RenderingServer.frame_pre_draw.connect(_seat_after_tween)

func _seat_after_tween()->void:
	# Godot advances the evidence tween after Node._process. Use its final
	# transform for this draw, without replaying the animation or the physics.
	if not is_instance_valid(target) or target.is_queued_for_deletion():
		RenderingServer.frame_pre_draw.disconnect(_seat_after_tween)
		return
	if reach<.999 or switch_time>0. or not art.visible or not is_instance_valid(camera):return
	var point:=camera.to_local(target.global_position)
	if point.z>=-.18:return
	# Past normal leaning distance, project along the sight line instead
	# of stretching the wrist or moving the player's collision body.
	point*=minf(1.,.945/-point.z)
	rig.hand.position=point-rig.hand.basis*rig.tip
	last_contact=camera.unproject_position(target.global_position)
	contact_depth=-point.z

func _process(delta:float)->void:
	if not is_instance_valid(camera) or not is_instance_valid(art):return
	if switch_time>0.:
		switch_time=maxf(0.,switch_time-delta)
		if switch_time==0.:
			reach=0.
			if not stowed:_seat_instrument(tool)
			elapsed=0.
	if stowed and switch_time==0.:
		art.hide()
		if actor:
			actor.field_lean=0.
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
			actor.field_lean=0.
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
	exposure=lerpf(exposure,.77 if lit else .38,1.-exp(-delta*10.))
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
	reach=move_toward(reach,1. if tracking else 0.,delta*(6. if tracking else 5.))
	var blend:=smoothstep(0.,1.,reach)
	if actor:
		var advance:=shoulder_lean if active and not unlocking else 0.
		actor.field_lean=lerpf(actor.field_lean,advance,1.-exp(-delta*15.))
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
	if not is_instance_valid(target) or target.is_queued_for_deletion():
		rig.jaw_pressure=move_toward(rig.jaw_pressure,0.,delta*6.)
	shutter=move_toward(shutter,0.,delta*2.35)
	var press:=smoothstep(.0,.45,shutter)*(1.-smoothstep(.45,1.,shutter))
	rig.action_age=elapsed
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
		crop_shift=.541 if show_torch else .354
		if blend>0.:
			# Keep the entire stroke in the buffer, including the elbow side.
			crop_shift=lerpf(crop_shift,(last_contact.x-screen.x*.5)/h+.305,blend)
		if projection_fov!=camera.fov or last_shift!=crop_shift:
			last_shift=crop_shift
			projection_fov=camera.fov
			var near_plane:=.012
			var height_at_near:=2.0*near_plane*tan(deg_to_rad(camera.fov*.5))
			rig.camera.set_frustum(height_at_near,Vector2(crop_shift*height_at_near,0),near_plane,2.1)
		art.position=screen*.5+Vector2(h*crop_shift,0)
		art.scale=Vector2.ONE*h/view.size.y
		var stride := smoothstep(.0,1.5,stride_weight)
		var bob:=Vector3(.0036*stride*sin(phase),.0011*sin(breath)+stride*(.0028*cos(phase*2.-.42)+.00085*sin(phase)),.0016*stride*sin(phase*2.)+.0006*cos(breath))
		var carry_motion:=bob+Vector3(sway.x,-sway.y,0)*.13
		carry_motion+=Vector3(-.034*near_wall+.008*running+.046*lift,-.081*near_wall-.038*running-.44*lift,.029*near_wall+.024*lift)
		rig.torch_origin=Vector3(.165,-.095,-.36)+carry_motion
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
				if tracking: contact_depth=clampf(-camera.to_local(goal).z,.18,.945)
				var work_depth:=contact_depth
				var contact:=camera.to_local(camera.project_position(last_contact,work_depth))
				contact.y+=sin(PI*blend)*.009
				var tip_here:Vector3=rig.hand.transform*rig.tip
				rig.hand.position+=(contact-tip_here)*blend
	else:
		rig.pose(closed,maxf(blend,press),clock,sway,exposure)
	if in_field and blend<1.:
		# Preserve room perspective. Pull back only the carried arm at narrow FOV.
		var margin:=clampf(.7673/tan(deg_to_rad(camera.fov*.5)),.86,1.34)
		rig.hand.position.z-=.32*(margin-1.)*(1.-blend)
	if actor:
		if show_torch and camera.current:
			var grip:Transform3D=rig.hand.transform*rig.handle.transform
			actor.set_field_torch(grip*HAND.TORCH_LENS,grip.basis.y.normalized())
		else:
			actor.clear_field_torch()

func _exit_tree() -> void:
	if RenderingServer.frame_pre_draw.is_connected(_seat_after_tween):RenderingServer.frame_pre_draw.disconnect(_seat_after_tween)
	if is_instance_valid(actor):
		actor.field_lean=0.
		actor.clear_field_torch()

func press_jaws(amount:float)->void:
	rig.jaw_pressure=amount
