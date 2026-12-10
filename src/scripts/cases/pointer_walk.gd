extends CanvasLayer
## Optional single-switch / pointer navigation. Actions still use the player ray,
## acceleration, locks and collisions. No navmesh, target search or case access.
var actor: Player
var bar := HBoxContainer.new()
var travel := 0.0
var direction := 0.0
var was_visible := false
var last_pos := Vector3.ZERO
var scene:Node
var active := false

func _ready() -> void:
	actor = get_parent()
	scene = actor.get_parent()
	layer=24
	process_mode=Node.PROCESS_MODE_ALWAYS
	add_child(bar)
	bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	bar.grow_horizontal=Control.GROW_DIRECTION_BOTH
	bar.grow_vertical=Control.GROW_DIRECTION_BEGIN
	bar.offset_top=-56
	bar.offset_bottom=-16
	bar.alignment=BoxContainer.ALIGNMENT_CENTER
	for row in [["Left",-1],["Right",1],["Turn",2],["Level",0]]:
		button(row[0],_turn.bind(row[1]))
	for row in [["Back",-1.0],["Step",.65],["Walk",3.0],["Stop",0.0]]:
		button(row[0],_move.bind(row[1]))
	button("Use",_act)
	button("Torch",func():actor.set_flashlight(not actor.flashlight_on))
	button("Journal",_action.bind("journal"))
	if scene.has_method("open_station"): button("Board",_action.bind("planning_board"))
	bar.hide()

func button(caption:String,cb:Callable) -> void:
	var b:=Button.new()
	b.text=caption
	b.add_theme_font_size_override("font_size",17)
	b.focus_mode=Control.FOCUS_NONE
	b.pressed.connect(cb)
	bar.add_child(b)

func _action(key:String)->void:
	travel=0
	for state in [true,false]:
		var e:=InputEventAction.new()
		e.action=key
		e.pressed=state
		get_viewport().push_input.call_deferred(e,true)

func _move(distance:float)->void:
	direction=-signf(distance)
	travel=absf(distance)
	last_pos=actor.global_position

func _turn(side:int)->void:
	travel=0
	if side==0:actor.head.rotation.x=0
	else:actor.rotate_y(PI if side==2 else -side*PI*.25)

func _act()->void:
	travel=0
	if is_instance_valid(actor._focus):actor._focus.interact(actor)

func _process(_dt:float)->void:
	active=Player.pointer_walk and actor.controls_enabled and actor.look_enabled and not get_tree().paused and actor.cam.current and not GameState.reading_case
	if active and scene and scene.has_method("_can_act"):active=scene._can_act()
	if active!=was_visible:
		was_visible=active
		bar.visible=active
		if not active:travel=0
	if active and Input.mouse_mode!=Input.MOUSE_MODE_VISIBLE:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func walk_input()->float:
	if not active or travel<=0:return 0.0
	travel-=actor.global_position.distance_to(last_pos)
	last_pos=actor.global_position
	if travel<=.001 or actor.is_on_wall():
		if actor.is_on_wall() and actor.velocity.length_squared()<.001 and travel>.01:
			var normal:=actor.get_wall_normal()
			if normal.dot(actor.global_basis.z*direction)>0:return direction
		travel=0
		return 0.0
	return direction

func _unhandled_input(event:InputEvent)->void:
	if not active or not actor.controls_enabled or get_tree().paused:return
	if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
		get_viewport().set_input_as_handled()
		if event.button_index==MOUSE_BUTTON_RIGHT:
			_act()
			return
		var ray:=actor.cam.project_ray_normal(event.position)
		travel=0
		actor.rotation.y=atan2(-ray.x,-ray.z)
		actor.head.rotation.x=clampf(asin(clampf(ray.y,-1.0,1.0)),deg_to_rad(-85),deg_to_rad(85))
