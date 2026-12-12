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
var last_contact:=Vector2.ZERO
var switch_time:=0.
var stowed:=false
var clock:=0.
var shutter:=0.
var player_projection := false
var projection_fov := -1.0
const CROP_SHIFT := 0.16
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
		switch_time=maxf(.001,.135*clampf(elapsed/.28,0.,1.))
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

func follow_tip(point:Node3D)->void:
	# The old tool finishes lowering before the new tip approaches the find.
	target=point
	rig.jaw_pressure=0.
	# The real pickup anchor is the working end of the rendered instrument.
	point.hide()

func _process(delta:float)->void:
	if not is_instance_valid(camera) or not is_instance_valid(art):return
	if switch_time>0.:
		switch_time=maxf(0.,switch_time-delta)
		if switch_time==0.:
			if not stowed:_seat_instrument(tool)
			elapsed=0.
	if stowed and switch_time==0.:
		art.hide()
		if actor:actor.clear_field_torch()
		view.render_target_update_mode=SubViewport.UPDATE_DISABLED
		return
	var visible_now:=is_visible_in_tree() and camera.current
	if actor:visible_now=visible_now and actor.controls_enabled
	art.visible=visible_now
	var update := SubViewport.UPDATE_ALWAYS if visible_now else SubViewport.UPDATE_DISABLED
	if view.render_target_update_mode != update:
		view.render_target_update_mode = update
	if not visible_now:
		if actor:actor.clear_field_torch()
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
	phase+=delta*(1.5+speed*7.8)
	var drift:=camera.global_basis.inverse()*(camera.global_basis.z-previous)
	previous=camera.global_basis.z
	var inertia:=(Vector2(-drift.x,drift.y)/maxf(delta*60.0,.001)).limit_length(.04)
	sway=sway.lerp(inertia,1.-exp(-delta*10.))
	var distance:=2.0
	if actor and actor.ray.is_colliding():distance=actor.ray.global_position.distance_to(actor.ray.get_collision_point())
	var active:=is_instance_valid(target) and not target.is_queued_for_deletion()
	near_wall=lerpf(near_wall,0. if active else 1.-smoothstep(.22,.68,distance),1.-exp(-delta*12.))
	running=lerpf(running,1. if actor and actor.is_sprinting() and not active else 0.,1.-exp(-delta*9.))
	rig.wall=near_wall
	rig.sprint=running
	var rest:=Vector2(screen.x*.65,h*.665)+h*(sway+Vector2(.008*speed*sin(phase),(.003+.009*speed)*cos(phase)))
	rest+=h*Vector2(.035*near_wall+.018*running,.13*near_wall+.056*running)
	var tracking:=switch_time<=0.0 and rig.kind==tool and is_instance_valid(target) and not target.is_queued_for_deletion() and not camera.is_position_behind(target.global_position)
	if tracking:
		var tip:=camera.unproject_position(target.global_position)
		tracking=Rect2(screen*Vector2(.12,.25),screen*Vector2(.77,.61)).has_point(tip)
		if tracking:
			if reach<=0.:last_contact=rest
			last_contact=last_contact.move_toward(tip,delta*h*2.5)
	reach=move_toward(reach,1. if tracking else 0.,delta*(6. if tracking else 5.))
	var blend:=smoothstep(0.,1.,reach)
	var lift:=1.-smoothstep(0.,.28,elapsed)
	if switch_time>0.:lift=maxf(lift,1.-smoothstep(0.,.135,switch_time))
	if is_instance_valid(target) and switch_time==0.:lift*=1.-blend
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
	shutter=move_toward(shutter,0.,delta*5.)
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
		if projection_fov!=camera.fov:
			projection_fov=camera.fov
			var near_plane:=.012
			var height_at_near:=2.0*near_plane*tan(deg_to_rad(camera.fov*.5))
			rig.camera.set_frustum(height_at_near,Vector2(CROP_SHIFT*height_at_near,0),near_plane,2.1)
		art.position=screen*.5+Vector2(h*CROP_SHIFT,0)
		art.scale=Vector2.ONE*h/view.size.y
		var stride := smoothstep(.0,1.5,speed)
		var bob:=Vector3(.003*stride*sin(phase),(.0012+.002*stride)*cos(phase),.0014*stride*sin(phase*2.))
		var carry_motion:=bob+Vector3(sway.x,-sway.y,0)*.10
		carry_motion+=Vector3(.006*near_wall,-.03*near_wall-.02*running-.32*lift,.028*near_wall)
		rig.torch_origin=Vector3(.085,-.110,-.30)+carry_motion
		rig.pose(closed,maxf(blend,shutter),clock,sway,exposure)
		if rig.kind=="camera":
			var exposure_motion:=sin(PI*shutter)
			rig.hand.position+=Vector3(.135,-.128,-.34)+carry_motion+Vector3(-.01,.029,-.008)*exposure_motion
		elif rig.kind=="handset":
			var listen:=smoothstep(.09,.36,elapsed)
			rig.hand.position+=Vector3(.137+.029*listen,-.126+.060*listen,-.36+.043*listen)+carry_motion
		elif not show_torch:
			# Put the wrist at a comfortable carrying height. The shaft and its
			# working end retain the dimensions and animations of the actual tool.
			var wrist:Vector3=INSPECTION_WRISTS.get(rig.kind,Vector3(.134,-.159,-.335))
			wrist+=carry_motion
			rig.hand.position=wrist-rig.hand.basis*Vector3(0,0,.009)
			if blend>0.0:
				if tracking: contact_depth=clampf(-camera.to_local(target.global_position).z,.27,.54)
				var work_depth:=contact_depth
				var contact:=camera.to_local(camera.project_position(last_contact,work_depth))
				contact.y+=sin(PI*blend)*.009
				var tip_here:Vector3=rig.hand.transform*rig.tip
				rig.hand.position+=(contact-tip_here)*blend
	else:
		rig.pose(closed,maxf(blend,shutter),clock,sway,exposure)
	if actor:
		if show_torch and camera.current:
			var grip:Transform3D=rig.hand.transform*rig.handle.transform
			actor.set_field_torch(grip*HAND.TORCH_LENS,grip.basis.y.normalized())
		else:
			actor.clear_field_torch()

func _exit_tree() -> void:
	if is_instance_valid(actor):actor.clear_field_torch()

func press_jaws(amount:float)->void:
	rig.jaw_pressure=amount
