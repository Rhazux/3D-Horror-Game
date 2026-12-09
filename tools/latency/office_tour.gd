extends "office_inspection.gd"

func walk(to: Vector3) -> bool:
	var player = room.player
	for tick in 270:
		var step: Vector3 = to - player.global_position
		step.y = 0
		if step.length() < .18:
			Input.action_release("move_forward")
			await frames(3)
			return true
		player.rotation.y = lerp_angle(player.rotation.y,atan2(-step.x,-step.z),.14)
		player.head.rotation.x = lerpf(player.head.rotation.x,0,.12)
		Input.action_press("move_forward")
		await get_tree().physics_frame
	Input.action_release("move_forward")
	print("Blocked near ",player.global_position," heading to ",to)
	return false

func use_station(aim: Vector3, title: String) -> bool:
	var p = room.player
	for i in 28:
		var v: Vector3 = (aim-p.head.global_position).normalized()
		p.rotation.y = lerp_angle(p.rotation.y,atan2(-v.x,-v.z),.20)
		p.head.rotation.x = lerpf(p.head.rotation.x,asin(v.y),.20)
		await frames(1)
	print("FOCUS ",p._focus, " ",room.focus_text)
	await frames(15)
	await action("interact")
	await frames(45)
	if room.page == null: return false
	print("STATION ",title)
	await action("ui_cancel")
	return true

func run() -> void:
	var size_px := Vector2i(1280,720)
	gs = get_node("/root/GameState")
	gs.fullscreen=false
	gs.auto_resolution=false
	gs.window_resolution=size_px
	gs.calibrated=true
	gs.apply_settings()
	get_window().size=size_px
	await frames(35)
	room=get_tree().current_scene
	if not await walk(Vector3(-.25,0,1.05)):
		get_tree().quit(4)
		return
	await action("planning_board")
	await frames(30)
	var b:Button=room.board.map_buttons[2]
	var center:=b.get_global_rect().get_center()/Vector2(room.surface.size)
	var wp:Vector3=room.world.BOARD_CENTER+Vector3((center.x-.5)*room.world.BOARD_SIZE.x,(.5-center.y)*room.world.BOARD_SIZE.y,0)
	var pos:Vector2=room.camera.unproject_position(wp)
	for state in [true,false]:
		var click:=InputEventMouseButton.new()
		click.button_index=MOUSE_BUTTON_LEFT
		click.position=pos
		click.global_position=pos
		click.pressed=state
		get_viewport().push_input(click,true)
		await frames(1)
	await frames(32)
	if room.board.sel_map!=2:
		get_tree().quit(5)
		return
	await action("planning_board")
	if not await walk(Vector3(2.94,0,-.35)) or not await use_station(Vector3(3.43,1.06,-1.45),"kit"):
		get_tree().quit(6)
		return
	if not await walk(Vector3(.10,0,1.30)) or not await walk(Vector3(-3.48,0,1.03)) or not await use_station(Vector3(-3.39,1.04,-.55),"book"):
		get_tree().quit(7)
		return
	await frames(20)
	print("TOUR COMPLETE")
	gs.quit_game()
