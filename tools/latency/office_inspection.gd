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

func run() -> void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	var args:=OS.get_cmdline_user_args()
	out=args[0]
	var size_px:=Vector2i(int(args[1]),int(args[2]))
	gs=get_node("/root/GameState")
	gs.fullscreen=false
	gs.calibrated=true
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
	await shot("01-spawn")
	await action("planning_board")
	await get_tree().create_timer(.50).timeout
	await shot("02-board")
	if room.page!=room.board:push_error("Board did not open");get_tree().quit(4);return
	var b:Button=room.board.map_buttons[2]
	var center:=b.get_global_rect().get_center()/Vector2(room.surface.size)
	var pt:Vector3=room.world.BOARD_CENTER+Vector3((center.x-.5)*room.world.BOARD_SIZE.x,(.5-center.y)*room.world.BOARD_SIZE.y,0)
	var pos:Vector2=room.camera.unproject_position(pt)
	var event:=InputEventMouseButton.new()
	event.button_index=MOUSE_BUTTON_LEFT
	event.position=pos
	event.global_position=pos
	event.pressed=true
	get_viewport().push_input(event,true)
	event.pressed=false
	get_viewport().push_input(event,true)
	await frames(8)
	if room.board.sel_map!=2:push_error("Physical card hit missed");get_tree().quit(5);return
	await action("planning_board")
	if room.page!=null:push_error("Board did not close");get_tree().quit(6);return
	await action("journal")
	await frames(6)
	await shot("03-book")
	await action("ui_cancel")
	if "details" in args:
		await inspect(Vector3(3.35,.02,-.42),Vector3(3.3,1.02,-1.45))
		await shot("04-kit")
		room.open_station("kit")
		await shot("05-ledger")
		room.close_page()
		await inspect(Vector3(-3.9,.02,-1.93),Vector3(-3.92,.98,-3.55))
		await shot("06-archive")
		await inspect(Vector3(-2.39,.02,.15),Vector3(-3.48,1.00,-.58))
		await shot("07-desk")
		await inspect(Vector3(.45,.02,-2.91),Vector3(-.2,1.38,3.8))
		await shot("08-reverse")
	print("OFFICE INPUT PASS")
	gs.quit_game()
