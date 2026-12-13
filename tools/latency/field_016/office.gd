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
	var origin:float=room.player.rotation.y
	var values:=PackedStringArray()
	var prev:=Time.get_ticks_usec()
	var start:=prev
	while prev-start<12000000:
		room.player.rotation.y=origin+(prev-start)*TAU/6000000.
		await get_tree().process_frame
		var now:=Time.get_ticks_usec()
		values.append(str(now-prev))
		prev=now
	room.player.rotation.y=origin
	var log:=FileAccess.open(out.path_join("spin.us"),FileAccess.WRITE)
	log.store_string("\n".join(values))
	log.close()
	await action("planning_board")
	await get_tree().create_timer(.50).timeout
	await shot("02-board")
	if room.page!=room.board:push_error("Board did not open");get_tree().quit(4);return
	await click_control(room.board.map_buttons[2])
	await frames(4)
	await shot("02-selection")
	if room.board.sel_map != 2:
		push_error("Location card click missed")
		get_tree().quit(5)
		return
	await click_control(room.board.controls[0].back())
	await get_tree().create_timer(.50).timeout
	if room.board.active_side != 1:
		push_error("Dispatch order could not be reached")
		get_tree().quit(5)
		return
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
	await inspect(Vector3(2.42,.02,1.29),Vector3(2.72,1.78,4.24))
	await shot("09-returns")
	await inspect(Vector3(-.69,.02,.78),Vector3(-5.65,1.76,.596))
	await shot("12-west")
	await inspect(Vector3(-2.39,.02,.77),Vector3(-3.85,1.42,3.98))
	await shot("13-bench")
	if "review" in room.world:
		room.open_station("wall")
		await get_tree().create_timer(.6).timeout
		await shot("10-cork")
		room.switch_station("dry")
		await get_tree().create_timer(.6).timeout
		var unit=room.world.review
		var ink=unit.ink
		print("LOADED ",ink.strokes.size())
		if ink.strokes.is_empty():
			unit.place("Check the desk clock")
			await drag(Vector2(.33,.31),Vector2(.33,.31))
			for job in [["Arrow",1,.41,.38,.55,.57],["Circle",2,.5,.56,.63,.64],["Pen",0,.44,.75,.53,.73],["Erase",2,.47,.74,.49,.73]]:
				ink.tool=job[0]
				ink.colour=job[1]
				await drag(Vector2(job[2],job[3]),Vector2(job[4],job[5]))
			ink.undo()
			unit.place(unit.selectors.get_item_text(1))
			await drag(Vector2(.52,.61),Vector2(.52,.61))
		print("SAVED ",ink.strokes.size()," ",ink.saved)
		await shot("11-notes")
		await action("ui_cancel")
	for side in 2:
		var frame:Node3D=room.world.board_frames[side]
		var floor_at:=frame.to_global(Vector3(0,0,1.08))
		floor_at.y=.01
		await inspect(floor_at,frame.global_position)
		await action("interact")
		if room.page!=room.board or room.board.active_side!=side:
			push_error("Physical E missed board "+str(side))
			get_tree().quit(7)
			return
		await action("ui_cancel")
		if side==1:
			if room.page!=room.board or room.board.active_side!=0:
				push_error("Dispatch did not return to locations")
				get_tree().quit(7)
				return
			await action("ui_cancel")
	await action("planning_board")
	await action("planning_board")
	if room.page!=null or not room.player.cam.current:
		push_error("Interrupted zoom did not release controls")
		get_tree().quit(8)
		return
	print("OFFICE INPUT PASS")
	gs.quit_game()

func drag(a:Vector2,b:Vector2) -> void:
	for i in 12:
		var e:InputEventMouse
		if i==0 or i==11:
			e=InputEventMouseButton.new()
			e.button_index=MOUSE_BUTTON_LEFT
			e.pressed=i==0
		else:e=InputEventMouseMotion.new()
		e.position=a.lerp(b,i/11.)*get_viewport().get_visible_rect().size
		e.global_position=e.position
		get_viewport().push_input(e,true)
		await frames(2)
