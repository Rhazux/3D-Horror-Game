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
var last_switch:=true
var switch_pulse:=0.
var near_wall:=0.
var running:=0.
var panel:=SubViewportContainer.new()

func change_tool(kind:String)->void:
	if tool==kind:return
	tool=kind
	switch_time=.135 if elapsed>.15 else .001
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

func follow_tip(point:Node3D)->void:
	if switch_time>0. and not stowed:
		_seat_instrument(tool)
		switch_time=0.
		elapsed=0.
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
		view.render_target_update_mode=SubViewport.UPDATE_DISABLED
		return
	var visible_now:=is_visible_in_tree() and camera.current
	if actor:visible_now=visible_now and actor.controls_enabled
	art.visible=visible_now
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS if visible_now else SubViewport.UPDATE_DISABLED
	if not visible_now:return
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
	var inertia:=Vector2(-drift.x,drift.y).limit_length(.04)
	sway=sway.lerp(inertia,1.-exp(-delta*10.))
	var distance:=2.0
	if actor and actor.ray.is_colliding():distance=actor.ray.global_position.distance_to(actor.ray.get_collision_point())
	var active:=is_instance_valid(target) and not target.is_queued_for_deletion()
	near_wall=lerpf(near_wall,0. if active else 1.-smoothstep(.22,.68,distance),1.-exp(-delta*12.))
	running=lerpf(running,1. if actor and actor.is_sprinting() and not active else 0.,1.-exp(-delta*9.))
	rig.wall=near_wall
	rig.sprint=running
	var rest:=Vector2(screen.x*.611,h*.445)+h*(sway+Vector2(.008*speed*sin(phase),(.003+.009*speed)*cos(phase)))
	rest+=h*Vector2(.035*near_wall+.018*running,.13*near_wall+.056*running)
	var tracking:=is_instance_valid(target) and not target.is_queued_for_deletion() and not camera.is_position_behind(target.global_position)
	if tracking:
		var tip:=camera.unproject_position(target.global_position)
		tracking=Rect2(screen*Vector2(.12,.25),screen*Vector2(.77,.61)).has_point(tip)
		if tracking:
			if reach<=0.:last_contact=rest
			last_contact=last_contact.move_toward(tip,delta*h*2.5)
	reach=move_toward(reach,1. if tracking else 0.,delta*(6. if tracking else 5.))
	var blend:=smoothstep(0.,1.,reach)
	var point:=rest.lerp(last_contact,blend)
	point.y-=sin(blend*PI)*.019*h
	var lift:=1.-smoothstep(0.,.28,elapsed)
	if switch_time>0.:lift=maxf(lift,1.-smoothstep(0.,.135,switch_time))
	if is_instance_valid(target) and switch_time==0.:lift*=1.-blend
	var sweep:=sin(PI*lift)
	point+=Vector2(.112*lift-.023*sweep,.65*lift)*h
	art.position=point
	clock+=delta
	var closed:=smoothstep(.015,.315,elapsed)
	if switch_time>0.:closed=smoothstep(0.,.135,switch_time)
	art.scale=Vector2.ONE*(h/776.)*(1.+blend*.065)
	if not is_instance_valid(target) or target.is_queued_for_deletion():
		rig.jaw_pressure=move_toward(rig.jaw_pressure,0.,delta*6.)
	shutter=move_toward(shutter,0.,delta*5.)
	rig.action_age=elapsed
	switch_pulse=move_toward(switch_pulse,0.,delta*5.5)
	rig.thumb_switch=sin(PI*switch_pulse)
	rig.pose(closed,maxf(blend,shutter),clock,sway,exposure)
	if actor:
		var emitter:=Vector3(.18,-.20,-.10)
		if rig.kind=="torch" and camera.current:
			var lens3:Vector3=rig.hand.transform*rig.handle.transform*Vector3(0,.084,0)
			var lens2:=art.position+(panel.position+rig.camera.unproject_position(lens3))*art.scale
			emitter=camera.to_local(camera.project_position(lens2,.31))
		actor.field_lens=actor.field_lens.lerp(emitter,1.-exp(-delta*22.))

func press_jaws(amount:float)->void:
	rig.jaw_pressure=amount
