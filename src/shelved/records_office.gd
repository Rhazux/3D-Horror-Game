extends Node3D
const Files=preload("res://shelved/district_case.gd")
const Store=preload("res://shelved/district_store.gd")
const World=preload("res://shelved/district_world.gd")
const Desk=preload("res://shelved/district_desk.gd")
const OldFile=preload("res://scripts/cases/case_file.gd")
var world: Node3D
var player: CharacterBody3D
var cam: Camera3D
var lamp: SpotLight3D
var ui: Control
var caption: Label
var caption_timer: Timer
var prompt: Label
var dot: Label
var state: Dictionary
var run: Dictionary={}
var c: Dictionary={}
var mode := "cold"
var supply: Node3D
var site:=0
var level:=0
var pitch:float=0
var held:=false
var look: Dictionary={}
var since_save:=0.0
var last_result: Dictionary={}
var office_cam: Camera3D
var hud: CanvasLayer
var stepping:=0.0
var acoustic_room:=-2
var swallow_board_release:=false
var remapping:=""
var held_tool:Node3D
var torch_hand:Node3D
var thumb_motion:Tween
var board_glide:Tween
var gait_phase:=0.0
var tool_name:=""
var transferring:=false
var boot_time:=Time.get_ticks_usec()

func _ready() -> void:
	get_tree().paused=false
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--case-code=") and Files.decode(arg.trim_prefix("--case-code=")).is_empty():
			GameState.change_scene.call_deferred("res://scenes/case_game.tscn")
			return
	Career.reconcile()
	state=Store.read()
	configure_inputs()
	add_to_group("settings_listeners")
	player = CharacterBody3D.new()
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
	cam = Camera3D.new()
	player.add_child(cam)
	cam.fov=GameState.fov
	cam.position.y=1.62
	lamp = SpotLight3D.new()
	cam.add_child(lamp)
	lamp.spot_range=14
	lamp.spot_angle=31
	lamp.light_energy=3.0
	lamp.light_color=Color("#fff0cb")
	lamp.position=Vector3(.16,-.16,-.05)
	torch_hand=preload("res://shelved/field_hands.gd").build(cam,player)
	lamp.reparent(torch_hand,false)
	lamp.position=Vector3(-.010,.041,-.278)
	lamp.shadow_enabled=true
	lamp.shadow_bias=.015
	office_cam = Camera3D.new()
	add_child(office_cam)
	hud = CanvasLayer.new()
	add_child(hud)
	prompt = Label.new()
	dot = Label.new()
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
	caption=Label.new()
	hud.add_child(caption)
	caption.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	caption.anchor_left=.1
	caption.anchor_right=.9
	caption.offset_top=19
	caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	caption.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	caption.add_theme_constant_override("outline_size",6)
	caption.mouse_filter=Control.MOUSE_FILTER_IGNORE
	caption_timer=Timer.new()
	caption_timer.one_shot=true
	add_child(caption_timer)
	caption_timer.timeout.connect(caption.hide)
	GameState.notify.connect(func(message:String,seconds:float):
		caption.text=message
		caption.show()
		caption_timer.start(seconds))
	ui=Desk.new()
	ui.host=self
	hud.add_child(ui)
	ui.hide()
	hud.move_child(caption,-1)
	office()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--case-code=") and not Files.decode(arg.trim_prefix("--case-code=")).is_empty(): prepare_code(arg.trim_prefix("--case-code="))
	GameState.set_fade(0)
	if "--district-benchmark" in OS.get_cmdline_user_args():
		var driver=load("res://shelved/district_benchmark.gd").new()
		driver.game=self
		add_child(driver)

func office() -> void:
	stow_tool()
	if world: remove_child(world); world.queue_free()
	world=World.new()
	add_child(world)
	acoustic_room=-2
	world.office(state.archive)
	run={}
	c={}
	apply_settings()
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
	if fresh.version>=3:
		next.attempt.mode=mode
		next.attempt.circuit="route"
	next.last[str(fresh.site)]=fresh.variant
	if not Store.write(next): ui.notice="The case could not be saved.";ui.open("Planning Board");return
	state=next
	enter_field(true)

func enter_field(intro: bool) -> void:
	if transferring:return
	transferring=true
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
	world.field(c,run.packed)
	if c.version>=3:
		supply=preload("res://shelved/field_supply.gd").new()
		world.add_child(supply)
		supply.setup(self)
	if run.get("latch",false):world.toggle_latch()
	apply_settings()
	var pos: Array=run.position
	player.position=Vector3(pos[0],pos[1],pos[2]) if pos.size()>=3 else Vector3(0,.05,2.8)
	player.rotation.y=pos[3] if pos.size()==5 else 0
	pitch=pos[4] if pos.size()==5 else -.08
	cam.rotation.x=pitch
	cam.current=true
	lamp.visible=true
	free_look()
	transferring=false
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
	if not GameState.calm_motion:
		office_cam.global_transform=cam.global_transform
		if is_instance_valid(board_glide):board_glide.kill()
		board_glide=create_tween()
		board_glide.tween_property(office_cam,"global_transform",world.board_camera,.20).set_trans(Tween.TRANS_SINE)
		board_glide.finished.connect(func():
			if is_instance_valid(ui) and held and ui.page=="Planning Board":ui.align_pins())
	office_cam.current=true
	ui.open("Planning Board")

func survey_witness(view:String) -> void:
	var seat:Vector3=world.targets.context.position
	var eye:=Vector3(seat.x,1.18,seat.z)
	var at:=Vector3(seat.x,2.50 if view=="latch" else 1.59,seat.z-3.32)
	office_cam.look_at_from_position(eye,at,Vector3.UP)
	office_cam.current=true
	var query:=PhysicsRayQueryParameters3D.create(eye,at,1)
	var hit:=get_world_3d().direct_space_state.intersect_ray(query)
	if not run.has("witness_views"):run.witness_views={}
	if view=="latch" and hit.is_empty():
		run.witness_views.latch_visible=true
	elif view=="face" and not hit.is_empty() and hit.collider.has_meta("witness_screen"):
		run.witness_views.face_blocked=true
	save()

func toggle_torch() -> void:
	lamp.visible=not lamp.visible
	GameState.play_2d("flashlight_click",-16)
	var thumb:=torch_hand.find_child("Thumb_Pad",true,false) as Node3D
	if thumb:
		if thumb_motion:thumb_motion.kill()
		thumb.position.y=-.003
		thumb_motion=create_tween()
		thumb_motion.tween_property(thumb,"position:y",0.0,.085)

func pose_torch(inspecting:bool) -> void:
	if not is_instance_valid(torch_hand):return
	torch_hand.position=Vector3(.20,-.16,.11) if inspecting else Vector3(.21,-.205,-.31)
	torch_hand.rotation=Vector3(.30,.39,0) if inspecting else Vector3.ZERO
	lamp.spot_angle=64.0 if inspecting else 31.0
	lamp.spot_angle_attenuation=.35 if inspecting else 1.0
	lamp.light_energy=.10 if inspecting else 3.0
	if inspecting:
		lamp.look_at(cam.to_global(Vector3(-.025,.012,-.245)),cam.global_transform.basis.y)
	else:
		lamp.rotation=Vector3.ZERO
	if is_instance_valid(held_tool):held_tool.visible=not inspecting

func free_look() -> void:
	if is_instance_valid(board_glide):board_glide.kill()
	ui.clear_original()
	ui.field_bookmark.clear()
	ui.in_hand=false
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
		"supply":supply.switch_branch()
		"reconstruct":supply.inspect()
		"latch":
			if "transfer" in run.found or player.position.distance_to(world.centres[5])<player.position.distance_to(world.targets.latch.position)+world.span.x*.40:
				world.toggle_latch();run.latch=true;save()
			else:
				ui.notice="The outside handle is locked. The numbered service release is kept with the issue and return counterfoils. The main passage remains open."
				ui.open("Service door")
		"board":focus_board()
		"kit","lab":
			GameState.play_2d("door_unlock",-21)
			ui.open("Equipment Counter" if c.is_empty() else "Field kit")
		"practice":ui.open("Reference Desk")
		"archive":ui.open("Case Archive")
		"folder":
			ui.archive_item=state.archive[0]
			ui.showing_archive=true
			ui.open("Filed report")
		"exit":ui.open("Leave the address")
		_:
			if not c.is_empty() and c.records.has(id):
				if c.version>=3 and id==supply.details[2] and id not in run.found:
					if not run.get("reconstructed",false):
						supply.inspect(id)
						return
				if c.version>=2 and id in ["blood","trace"] and id not in run.found:
					ui.record_id=id
					ui.in_hand=false
					ui.open("Collect sample")
					return
				file_record(id)
				if id=="context" and c.site==1:
					var seat:Vector3=world.targets[id].position
					office_cam.global_transform=Transform3D(Basis.IDENTITY,Vector3(seat.x,1.18,seat.z))
					office_cam.current=true
				ui.in_hand=id!="context" or c.site!=1
				ui.zoomed=false
				ui.original_tilt=Vector2.ZERO
				ui.record_id=id
				ui.reverse=false
				ui.open("Witness position" if id=="context" and c.site==1 else "Record")

func file_record(id:String) -> void:
	if run.is_empty() or id in run.found:return
	run.found.append(id)
	run.unread.append(id)
	run.collected_at[id]=Time.get_datetime_string_from_system()
	save()

func _unhandled_input(event: InputEvent) -> void:
	if not world:return
	if event is InputEventKey and event.echo:return
	if held:
		if ui.in_hand and ui.page=="Record" and event.is_action_pressed("flashlight"):
			toggle_torch()
			get_viewport().set_input_as_handled()
			return
		if is_instance_valid(ui.playback):return
		if event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			ui.back()
		elif event.is_action_pressed("journal") and not get_viewport().gui_get_focus_owner() is LineEdit and not get_viewport().gui_get_focus_owner() is TextEdit:
			get_viewport().set_input_as_handled()
			if ui.in_hand and ui.page=="Record":ui.open_field_journal()
			elif ui.page in ["Field Manual","Evidence & Suspects"]:ui.back()
			elif not c.is_empty() and ui.page=="Record":ui.go("Evidence & Suspects")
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
	elif event.is_action_pressed("interact") and tool_name!="":ui.chosen_tool=tool_name;ui.open("Tool")
	elif event.is_action_pressed("flashlight"):toggle_torch()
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
	var pace:=Vector2(player.velocity.x,player.velocity.z).length()
	if pace>.12:
		gait_phase=fmod(gait_phase+delta*pace*2.7,TAU)
	var weight:=0.0 if GameState.calm_motion else clampf(pace/3.1,0,1.35)
	var normal_pose:=Vector3(.21,-.205,-.31)
	var from_hand:=cam.to_global(Vector3(.20,-.16,.045))
	var forward_query:=PhysicsRayQueryParameters3D.create(from_hand,from_hand-cam.global_basis.z*.85,1)
	var obstacle:=get_world_3d().direct_space_state.intersect_ray(forward_query)
	var withdraw:=0.0
	if not obstacle.is_empty():
		withdraw=clampf((.80-from_hand.distance_to(obstacle.position))/.46,0,1)
	var goal:=normal_pose.lerp(Vector3(.15,-.21,.065),withdraw)
	goal+=Vector3(sin(gait_phase)*.009,cos(2*gait_phase)*.006,0)*weight*(1-withdraw)
	torch_hand.position=torch_hand.position.lerp(goal,1-exp(-delta*17))
	torch_hand.rotation.x=lerpf(torch_hand.rotation.x,-.74*withdraw,1-exp(-delta*17))
	var lens_query:=PhysicsRayQueryParameters3D.create(cam.global_position,lamp.global_position,1)
	lamp.light_energy=3.0 if get_world_3d().direct_space_state.intersect_ray(lens_query).is_empty() else 0.0
	var query:=PhysicsRayQueryParameters3D.create(cam.global_position,cam.global_position-cam.global_basis.z*3.1,3)
	var hit:=get_world_3d().direct_space_state.intersect_ray(query)
	look={}
	if hit and hit.collider.has_meta("action"):look={"id":hit.collider.get_meta("action"),"title":hit.collider.get_meta("caption")}
	prompt.text=key_name("interact")+"  "+str(look.title) if look else (key_name("planning_board")+"   Planning Board     ·     "+key_name("journal")+"   Field Manual" if c.is_empty() else key_name("interact")+"   "+tool_name if tool_name!="" else "")
	if motion.length()>.1:
		stepping+=delta
		if stepping>.52:
			stepping=0
			var wood:bool=not c.is_empty() and c.site in [1,4]
			var sample:="step_%d" if wood else "step_t_%d"
			GameState.play_2d(sample%randi_range(1,4),-18,randf_range(.83,.94) if wood else randf_range(.94,1.05))
	var nearest:=0
	for i in world.centres.size():
		if player.position.distance_squared_to(world.centres[i])<player.position.distance_squared_to(world.centres[nearest]):nearest=i
	if nearest!=acoustic_room:
		acoustic_room=nearest
		var effect=AudioServer.get_bus_effect(AudioServer.get_bus_index("SFX"),0)
		if effect is AudioEffectReverb:
			effect.room_size=.83 if not c.is_empty() and c.site in [1,3,4] and nearest==1 else .48
			effect.wet=.27 if not c.is_empty() and c.site in [1,3,4] and nearest==1 else .11
	if world.density.visible:world.density.global_position=player.position+Vector3.UP*1.6
	since_save+=delta
	if since_save>12 and motion.length()>.1 and not c.is_empty():since_save=0;save()

func key_name(action: String) -> String:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:return OS.get_keycode_string(event.physical_keycode if event.physical_keycode else event.keycode)
	return action


func _input(event:InputEvent) -> void:
	if is_instance_valid(ui) and is_instance_valid(ui.playback) and event.is_action_pressed("journal") and not event.is_echo():
		get_viewport().set_input_as_handled()
		ui.journal_from_tape()
		return
	if held and ui.page=="Planning Board" and event.is_action_pressed("planning_board") and not event.is_echo():
		var focus:=get_viewport().gui_get_focus_owner()
		if not (focus is LineEdit or focus is TextEdit):
			get_viewport().set_input_as_handled()
			swallow_board_release=true
			free_look()
			return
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

func equip_tool(item:String) -> void:
	if not item in run.packed:return
	stow_tool()
	tool_name=item
	var model:String="light_frame" if item=="Light frame" else "comparison_folio"
	held_tool=load("res://shelved/art/"+model+".glb").instantiate()
	cam.add_child(held_tool)
	held_tool.position=Vector3(-.22,-.20,-.44)
	held_tool.rotation_degrees=Vector3(24,-12,7)
	var supporting_hand:=preload("res://shelved/support_hand.gd").new()
	held_tool.add_child(supporting_hand)
	supporting_hand.build(true)
	supporting_hand.position=Vector3(-.13,-.035,.069)
	supporting_hand.rotation=Vector3(-.41,.03,-.20)
	ui.chosen_tool=item
	ui.go("Tool")

func stow_tool() -> void:
	if is_instance_valid(held_tool):held_tool.queue_free()
	held_tool=null
	tool_name=""

func apply_settings() -> void:
	if not world:return
	cam.fov=GameState.fov
	get_viewport().msaa_3d=int(GameState.multisample) as Viewport.MSAA
	for light:OmniLight3D in world.find_children("*","OmniLight3D",true,false):
		light.shadow_enabled=GameState.high_quality
		if c.get("version",0)>=3:
			light.distance_fade_enabled=true
			light.distance_fade_begin=18.0
			light.distance_fade_shadow=10.0
			light.distance_fade_length=6.0
	var node:WorldEnvironment=world.find_children("*","WorldEnvironment",true,false)[0]
	node.environment.ambient_light_energy=(.34 if run.get("mode","cold")=="night" else .59)*GameState.brightness
	node.environment.sdfgi_enabled=GameState.gi and GameState.high_quality and DisplayServer.get_name()!="headless"
	node.environment.ssr_enabled=GameState.reflections
	world.density.emitting=GameState.dust
	world.density.visible=GameState.dust
	node.environment.ssao_enabled=GameState.gi and GameState.high_quality
