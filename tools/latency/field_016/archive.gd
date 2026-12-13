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
	await frames(24)
	var ticks: Array=[]
	for i in 45:
		await frames(1)
		ticks.append(RenderingServer.viewport_get_measured_render_time_gpu(rid))
	ticks.sort()
	print("OFFICE ",label," ",ticks[22]," ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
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
	room.open_station("archive")
	await frames(24)
	await shot("archive")
	var x=load("res://scripts/cases/case_session.gd").archive()[0]
	room.page._show_result(x)
	await frames(25)
	await shot("result")
	print("HISTORY ", x.code)
	gs.quit_game()
