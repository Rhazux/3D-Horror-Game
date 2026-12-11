extends Node3D
## One registered right hand. Pivot is the working end, not the wrist.
const SHEET:=preload("res://assets/ui/field_grips.png")
const CELLS:={"lift_tape":0,"print":1,"sample":2,"tweezers":3}
const TIPS:=[Vector2(.113,.046),Vector2(.098,.030),Vector2(.091,.033),Vector2(.074,.029)]
var art:=Sprite2D.new()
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

func change_tool(kind:String)->void:
	if tool==kind:return
	tool=kind
	switch_time=.135 if elapsed>.15 else .001
	stowed=kind==""
	# A single Sprite2D retracts, changes cell below the frame and comes back.

func _select_cell(kind:String)->void:
	var cell:int=CELLS[kind]
	var side:=SHEET.get_size()*.5
	art.region_rect=Rect2(Vector2(cell%2,cell/2)*side+Vector2.ONE*2.,side-Vector2.ONE*4.)
	art.offset=-TIPS[cell]*art.region_rect.size
	art.name="TraceTool" if kind in ["tweezers","lift_tape"] else "SamplingTool"

func setup(cam:Camera3D,kind:String,person:Player=null)->void:
	camera=cam
	actor=person
	tool=kind
	name="FieldGrip"
	art.texture=SHEET
	art.region_enabled=true
	_select_cell(kind)
	art.region_filter_clip_enabled=true
	art.centered=false
	art.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(art)
	visibility_changed.connect(_sync_visibility)
	previous=camera.global_basis.z
	_sync_visibility()
	_process(0.)

func _sync_visibility()->void:
	art.visible=is_visible_in_tree() and not stowed

func follow_tip(point:Node3D)->void:
	if switch_time>0. and not stowed:
		_select_cell(tool)
		switch_time=0.
		elapsed=0.
	target=point
	# Retain the physical probe for world coordinates and the jaw animation.
	point.hide()

func _process(delta:float)->void:
	if not is_instance_valid(camera) or not is_instance_valid(art):return
	if switch_time>0.:
		switch_time=maxf(0.,switch_time-delta)
		if switch_time==0.:
			if not stowed:_select_cell(tool)
			elapsed=0.
	if stowed and switch_time==0.:
		art.hide()
		return
	var visible_now:=is_visible_in_tree() and camera.current
	if actor:visible_now=visible_now and actor.controls_enabled
	art.visible=visible_now
	if not visible_now:return
	var screen:=get_viewport().get_visible_rect().size
	var h:=screen.y
	elapsed+=delta
	var speed:=0.
	var lit:=true
	if actor:
		speed=clampf(Vector2(actor.velocity.x,actor.velocity.z).length()/2.5,0.,1.5)
		lit=actor.flashlight.visible
	exposure=lerpf(exposure,.77 if lit else .38,1.-exp(-delta*10.))
	art.modulate=Color(exposure,exposure*.98,exposure*.94)
	phase+=delta*(1.5+speed*7.8)
	var drift:=camera.global_basis.inverse()*(camera.global_basis.z-previous)
	previous=camera.global_basis.z
	var inertia:=Vector2(-drift.x,drift.y).limit_length(.04)
	sway=sway.lerp(inertia,1.-exp(-delta*10.))
	var rest:=Vector2(screen.x*.611,h*.453)+h*(sway+Vector2(.008*speed*sin(phase),(.003+.009*speed)*cos(phase)))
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
	var pitch:float={"sample":.15,"print":.105,"lift_tape":.125,"tweezers":.085}.get(tool,.12)
	art.rotation=pitch+.04*blend+.29*lift+sway.x*.62+.009*speed*sin(phase)
	var edge:=clampf((h-point.y)*1.23,.68*h,.84*h)
	art.scale=Vector2.ONE*(edge/art.region_rect.size.y)
