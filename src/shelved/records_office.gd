extends Node3D
const Files=preload("res://shelved/district_case.gd")
const Store=preload("res://shelved/district_store.gd")
const World=preload("res://shelved/district_world.gd")
const Desk=preload("res://shelved/district_desk.gd")
const OldFile=preload("res://scripts/cases/case_file.gd")
var world: Node3D
var player:=CharacterBody3D.new()
var cam:=Camera3D.new()
var lamp:=SpotLight3D.new()
var ui: Control
var prompt:=Label.new()
var dot:=Label.new()
var state: Dictionary
var run: Dictionary={}
var c: Dictionary={}
var site:=0
var level:=0
var pitch:float=0
var held:=false
var look: Dictionary={}
var since_save:=0.0
var last_result: Dictionary={}
var office_cam:=Camera3D.new()
var hud:=CanvasLayer.new()
var return_pose: Dictionary={}
var stepping:=0.0
var swallow_board_release:=false
var remapping:=""

func _ready() -> void:
	get_tree().paused=false
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--case-code=") and not arg.begins_with("--case-code=SF1"):
			GameState.change_scene.call_deferred("res://scenes/case_game.tscn")
			return
	Career.reconcile()
	state=Store.read()
	configure_inputs()
	player.collision_layer=4
	player.collision_mask=1
	var shape:=CapsuleShape3D.new()
	shape.radius=.26
	shape.height=1.65
	var col:=CollisionShape3D.new()
	col.shape=shape
	col.position.y=.825
	player.add_child(col)
	add_child(player)
	player.add_child(cam)
	cam.fov=GameState.fov
	cam.position.y=1.62
	cam.add_child(lamp)
	lamp.spot_range=14
	lamp.spot_angle=31
	lamp.light_energy=3.0
	lamp.light_color=Color("#fff0cb")
	lamp.position=Vector3(.16,-.16,-.05)
	preload("res://shelved/field_hands.gd").build(cam,player)
	add_child(office_cam)
	add_child(hud)
	for label in [prompt,dot]:
		hud.add_child(label)
		label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		label.mouse_filter=Control.MOUSE_FILTER_IGNORE
		label.add_theme_constant_override("outline_size",5)
		label.add_theme_font_size_override("font_size",22)
		label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	dot.text="·"
	prompt.anchor_left=0
	prompt.anchor_right=1
	prompt.anchor_top=.82
	prompt.anchor_bottom=.82
	ui=Desk.new()
	ui.host=self
	hud.add_child(ui)
	ui.hide()
	office()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--case-code=SF1"): prepare_code(arg.trim_prefix("--case-code="))
	GameState.set_fade(0)

func office() -> void:
	if world: remove_child(world); world.queue_free()
	world=World.new()
	add_child(world)
	world.office(state.archive)
	run={}
	c={}
	player.position=Vector3(0,.04,2.7)
	player.rotation.y=0
	pitch=-.04
	cam.rotation.x=pitch
	cam.current=true
	lamp.visible=false
	free_look()

func prepare_code(code: String) -> void:
	if Files.decode(code).is_empty():return
	if not state.attempt.is_empty():
		ui.pending=code
		ui.open("Replace active file")
	else: depart(code)

func depart(code: String) -> void:
	var fresh:=Files.make(code)
	if fresh.is_empty():return
	var next:=state.duplicate(true)
	if not next.attempt.is_empty():next.shelved.push_front(next.attempt)
	next.attempt=Files.new_attempt(code,next.packed)
	next.last[str(fresh.site)]=fresh.variant
	if not Store.write(next): ui.notice="The case could not be saved.";ui.open("Planning Board");return
	state=next
	enter_field(true)

func enter_field(intro: bool) -> void:
	run=state.attempt
	c=Files.make(run.code)
	ui.stack.clear()
	ui.open("Loading")
	await get_tree().process_frame
	await get_tree().process_frame
	remove_child(world)
	world.queue_free()
	world=World.new()
	add_child(world)
	world.field(c)
	var pos: Array=run.position
	player.position=Vector3(pos[0],pos[1],pos[2]) if pos.size()>=3 else Vector3(0,.05,2.8)
	player.rotation.y=pos[3] if pos.size()==5 else 0
	pitch=pos[4] if pos.size()==5 else -.08
	cam.rotation.x=pitch
	cam.current=true
	lamp.visible=true
	free_look()
	if intro:ui.open("Opening file")

func archive_old() -> void:
	var menu:=CaseMenu.new()
	hud.add_child(menu)
	ui.hide()
	menu.show_archive()
	menu.closed.connect(func():menu.queue_free();ui.open("Case Archive"))

func record_position() -> void:
	if run.is_empty():return
	run.position=[player.position.x,player.position.y,player.position.z,player.rotation.y,pitch]
	state.attempt=run

func save() -> void:
	record_position()
	if not Store.write(state):GameState.show_message("Save failed; progress remains in this session.")

func focus_board() -> void:
	held=true
	office_cam.global_transform=world.board_camera
	if not GameState.calm_motion:GameState.set_fade(.55);GameState.fade_to(0,.2)
	office_cam.current=true
	ui.open("Planning Board")

func free_look() -> void:
	ui.hide()
	ui.stack.clear()
	held=false
	cam.current=true
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	dot.show()
	prompt.show()

func freeze() -> void:
	held=true
	player.velocity=Vector3.ZERO
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	dot.hide()
	prompt.hide()

func interact(id: String) -> void:
	match id:
		"board":focus_board()
		"kit","lab":ui.open("Equipment Counter" if c.is_empty() else "Field kit")
		"practice":ui.open("Reference Desk")
		"archive":ui.open("Case Archive")
		"exit":ui.open("Leave the address")
		_:
			if not c.is_empty() and c.records.has(id):
				if id not in run.found:
					run.found.append(id)
					run.unread.append(id)
					run.collected_at[id]=Time.get_datetime_string_from_system()
					save()
				if id=="context" and c.site==1:
					var seat:Vector3=world.targets[id].position
					office_cam.global_transform=Transform3D(Basis.IDENTITY,Vector3(seat.x,1.18,seat.z))
					office_cam.current=true
				ui.record_id=id
				ui.reverse=false
				ui.open("Witness position" if id=="context" and c.site==1 else "Record")

func _unhandled_input(event: InputEvent) -> void:
	if not world:return
	if event is InputEventKey and event.echo:return
	if held:
		if is_instance_valid(ui.playback):return
		if event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			ui.back()
		elif event.is_action_pressed("journal") and not get_viewport().gui_get_focus_owner() is LineEdit and not get_viewport().gui_get_focus_owner() is TextEdit:
			get_viewport().set_input_as_handled()
			if ui.page in ["Field Manual","Evidence & Suspects"]:ui.back()
			else:ui.go("Field Manual")
		return
	if event is InputEventMouseMotion:
		player.rotate_y(-event.relative.x*.0022*GameState.mouse_sensitivity)
		pitch=clampf(pitch+event.relative.y*.0022*GameState.mouse_sensitivity*(1 if GameState.invert_y else -1),-1.42,1.42)
		cam.rotation.x=pitch
	elif event.is_action_pressed("journal"):
		ui.open("Field Manual" if c.is_empty() else run.get("page","Evidence & Suspects"))
	elif event.is_action_pressed("planning_board") and c.is_empty():
		get_viewport().set_input_as_handled()
		swallow_board_release=true
		focus_board()
	elif event.is_action_pressed("interact") and not look.is_empty():interact(look.id)
	elif event.is_action_pressed("flashlight"):lamp.visible=not lamp.visible
	elif event.is_action_pressed("ui_cancel"):ui.open("Office menu")
	else:return
	get_viewport().set_input_as_handled()

func _physics_process(delta: float) -> void:
	if not world or held:return
	var pad_look:=Input.get_vector("sf_look_left","sf_look_right","sf_look_up","sf_look_down")
	player.rotate_y(-pad_look.x*delta*2.7*GameState.mouse_sensitivity)
	pitch=clampf(pitch+pad_look.y*delta*2.2*(1 if GameState.invert_y else -1),-1.42,1.42)
	cam.rotation.x=pitch
	var motion:=Input.get_vector("move_left","move_right","move_forward","move_back")
	var v:=player.transform.basis*Vector3(motion.x,0,motion.y)*(4.7 if Input.is_action_pressed("sprint") else 3.1)
	player.velocity=Vector3(v.x,player.velocity.y-15*delta,v.z)
	player.move_and_slide()
	var query:=PhysicsRayQueryParameters3D.create(cam.global_position,cam.global_position-cam.global_basis.z*3.1,3)
	var hit:=get_world_3d().direct_space_state.intersect_ray(query)
	look={}
	if hit and hit.collider.has_meta("action"):look={"id":hit.collider.get_meta("action"),"title":hit.collider.get_meta("caption")}
	prompt.text=key_name("interact")+"  "+str(look.title) if look else (key_name("planning_board")+"   Planning Board     ·     "+key_name("journal")+"   Field Manual" if c.is_empty() else "")
	if motion.length()>.1:
		stepping+=delta
		if stepping>.52:stepping=0;GameState.play_2d("step_1",-18)
	since_save+=delta
	if since_save>12 and motion.length()>.1 and not c.is_empty():since_save=0;save()

func key_name(action: String) -> String:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:return OS.get_keycode_string(event.physical_keycode if event.physical_keycode else event.keycode)
	return action


func _input(event:InputEvent) -> void:
	if not remapping.is_empty() and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode!=KEY_ESCAPE:
			var code:int=event.physical_keycode
			for action in ["journal","interact","flashlight","planning_board"]:
				if action!=remapping:
					for existing in InputMap.action_get_events(action):
						if existing is InputEventKey and existing.physical_keycode==code:
							ui.notice="That key is already assigned."
							remapping=""
							get_viewport().set_input_as_handled()
							ui.draw_page()
							return
			if not state.has("bindings"):state.bindings={}
			state.bindings[remapping]=code
			bind_key(remapping,code)
			save()
		remapping=""
		get_viewport().set_input_as_handled()
		ui.draw_page()
		return
	if swallow_board_release and event.is_action("planning_board"):
		if event.is_action_released("planning_board"):swallow_board_release=false
		get_viewport().set_input_as_handled()

func bind_key(action:String,code:int) -> void:
	for e in InputMap.action_get_events(action):
		if e is InputEventKey:InputMap.action_erase_event(action,e)
	var key:=InputEventKey.new()
	key.physical_keycode=code
	InputMap.action_add_event(action,key)

func configure_inputs() -> void:
	for action in state.get("bindings",{}):bind_key(action,int(state.bindings[action]))
	for pair in [["move_left",0,-1],["move_right",0,1],["move_forward",1,-1],["move_back",1,1],["sf_look_left",2,-1],["sf_look_right",2,1],["sf_look_up",3,-1],["sf_look_down",3,1]]:
		if not InputMap.has_action(pair[0]):InputMap.add_action(pair[0],.18)
		var motion:=InputEventJoypadMotion.new()
		motion.axis=pair[1];motion.axis_value=pair[2]
		if not InputMap.action_has_event(pair[0],motion):InputMap.action_add_event(pair[0],motion)
	for pair in [["journal",6],["interact",0],["flashlight",2]]:
		var press:=InputEventJoypadButton.new();press.button_index=pair[1]
		if not InputMap.action_has_event(pair[0],press):InputMap.action_add_event(pair[0],press)
