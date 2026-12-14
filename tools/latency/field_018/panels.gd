extends Node
var room
var out: String
var gs
func _ready() -> void:
	run.call_deferred()

func frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame

func shot(label: String) -> void:
	var rid=get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid,true)
	await frames(9)
	var ticks: Array=[]
	for i in 12:
		await frames(1)
		ticks.append(RenderingServer.viewport_get_measured_render_time_gpu(rid))
	ticks.sort()
	print("OFFICE ",label," ",ticks[6]," ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	await RenderingServer.frame_post_draw
	var pic:=get_viewport().get_texture().get_image()
	if pic.save_jpg(out.path_join(label+".jpg"),.94)!=OK:
		push_error("Screenshot write failed"); get_tree().quit(8); return
	print("SHOT ",label," ",pic.get_size())

func action(key: String) -> void:
	var event:=InputEventAction.new()
	event.action=key
	event.pressed=true
	get_tree().root.push_input(event,true)
	await frames(2)
	event.pressed=false
	get_tree().root.push_input(event,true)
	await frames(2)

func inspect(at: Vector3, aim: Vector3) -> void:
	var p=room.player
	p.teleport(Transform3D(Basis.IDENTITY,at))
	var delta:Vector3=(aim-p.head.global_position).normalized()
	p.rotation.y=atan2(-delta.x,-delta.z)
	p.head.rotation.x=asin(delta.y)
	p.reset_physics_interpolation()
	await frames(12)

func click_control(b: Button) -> void:
	var pixel: Vector2 = b.get_global_transform()*(b.size*.5)
	var pos: Vector2 = room.camera.unproject_position(room.board_point(pixel))
	print("POINTER ",pixel," ",pos," ",room.board.active_side," ",get_viewport().get_visible_rect())
	var move:=InputEventMouseMotion.new()
	move.position=pos
	move.global_position=pos
	get_viewport().push_input(move,true)
	await frames(2)
	for pressed in [true,false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = pos
		click.global_position = pos
		click.pressed = pressed
		get_viewport().push_input(click,true)
		await frames(2)

func run() -> void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	var args:=OS.get_cmdline_user_args()
	var size_px:=Vector2i(1600,900)
	if args[0].begins_with("--"):
		for arg in args:
			if arg.begins_with("--out="):out=arg.substr(6)
			if arg.begins_with("--size="):
				var dims:=arg.substr(7).split("x")
				size_px=Vector2i(int(dims[0]),int(dims[1]))
		if out.is_empty():return
	else:
		out=args[0]
		size_px=Vector2i(int(args[1]),int(args[2]))
	gs=get_node("/root/GameState")
	gs.fullscreen=false
	gs.calibrated=true
	gs.set_preset(2)
	gs.vsync=false
	gs.frame_limit=0
	gs.auto_resolution=false
	gs.window_resolution=size_px
	gs.text_large="large" in args
	gs.apply_settings()
	get_window().content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	get_window().size=size_px
	await frames(60)
	for i in 4:
		var texture:=get_viewport().get_texture().get_size()
		if Vector2i(texture)==size_px:break
		get_window().size=Vector2i((Vector2(get_window().size)*Vector2(size_px)/texture).round())
		await frames(10)
	room=get_tree().current_scene
	if not room.get("board"):
		get_tree().change_scene_to_file("res://scenes/records_office.tscn")
		await frames(60)
		room=get_tree().current_scene
	print("READY ",Time.get_ticks_msec())
	await shot("01-spawn")
	if "all" in args:
		var rack:Node=room.world.get_node("EquipmentCabinet/FieldKit")
		var tray=load("res://scripts/cases/field_kit.gd")
		for i in tray.IDS.size():
			var slot=rack.get_node("Slot%d"%(i+1))
			if slot.get_meta("tool")!=tray.IDS[i] or slot.get_meta("caption")!=tray.NAMES[i] or not slot.has_node("Model_"+tray.IDS[i]):
				push_error("Wrong stock")
				get_tree().quit(4)
				return
			print("STOCK ",i+1," ",slot.get_meta("tool")," ",slot.get_meta("caption"))
	await inspect(Vector3(3.76,.02,-2.61),Vector3(3.765,1.93,-3.93))
	await shot("stock")
	await inspect(Vector3(2.94,.02,-2.86),Vector3(3.69,1.94,-3.88))
	await shot("side")
	await inspect(Vector3(.05,.02,-.74),Vector3(.0,1.94,-3.89))
	await shot("panels")
	await inspect(Vector3(3.47,.02,-.66),Vector3(3.50,.95,-1.45))
	await shot("counter")
	var space:=Time.get_ticks_usec()
	await action("planning_board")
	while not room.page:await frames(1)
	print("BOARD_MS ",(Time.get_ticks_usec()-space)/1000.)
	await get_tree().create_timer(.84).timeout
	await shot("02-board")
	if room.page!=room.board:push_error("Board did not open");get_tree().quit(4);return
	if "sweep" in args:
		for i in [3,0,1,2,1,0,3,1,3,2,0]:
			await click_control(room.board.map_buttons[i])
			if room.board.sel_map!=i:
				push_error("Address selection mismatch %d"%i)
				get_tree().quit(25)
				return
			await frames(9)
		print("ELEVEN ADDRESSES PASS")
	await click_control(room.board.map_buttons[2])
	await get_tree().create_timer(.72).timeout
	await shot("02-selection")
	if room.board.sel_map != 2:
		push_error("Location card click missed")
		get_tree().quit(5)
		return
	await click_control(room.board.controls[0].back())
	await get_tree().create_timer(.84).timeout
	if room.board.active_side != 1:
		push_error("Dispatch order could not be reached")
		get_tree().quit(5)
		return
	if "sweep" in args:
		for i in [2,0,3,1,3,2,0]:
			await click_control(room.board.diff_buttons[i])
			if room.board.sel_diff!=i:
				push_error("Difficulty selection mismatch %d"%i)
				get_tree().quit(26)
				return
			await frames(12)
			await shot("order%d"%i)
		print("SEVEN DIFFICULTIES PASS")
	await click_control(room.board.diff_buttons[1])
	if room.board.depart.get_node(room.board.depart.focus_neighbor_left)!=room.board.diff_buttons[1]:
		push_error("Return focus does not match confirmed difficulty")
		get_tree().quit(5)
		return
	room.board.diff_buttons[2].grab_focus()
	await frames(12)
	if room.board.sel_diff != 1 or room.board.sel_map != 2:
		push_error("Dispatch order did not retain all selections")
		get_tree().quit(5)
		return
	await shot("02-order")
	await action("planning_board")
	if room.page!=null:push_error("Board did not close");get_tree().quit(6);return
	print("DISPLAY TEST PASS")
	gs.quit_game()
