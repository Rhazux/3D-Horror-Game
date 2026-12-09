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
	await click_control(room.board.map_buttons[2])
	await frames(4)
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
	await click_control(room.board.modes[1])
	await frames(12)
	if room.board.sel_diff != 1 or room.board.field_mode != "night" or room.board.sel_map != 2:
		push_error("Dispatch order did not retain all selections")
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
