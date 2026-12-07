extends "res://tests/case_playtest.gd"

var folder := ""

func photo(label: String) -> void:
	await get_tree().create_timer(0.65).timeout
	await RenderingServer.frame_post_draw
	var cam := get_viewport().get_camera_3d()
	print("CAMERA ",label," ",cam.global_transform," FOV ",cam.fov)
	if get_viewport().get_texture().get_image().save_png(folder.path_join(label + ".png")) != OK:
		_fail("capture " + label)

func point_at(point: Vector3) -> void:
	var direction: Vector3 = (point-game.player.cam.global_position).normalized()
	game.player.rotation.y = atan2(-direction.x,-direction.z)
	game.player.head.rotation.x = asin(clampf(direction.y,-1,1))
	game.player.reset_physics_interpolation()

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="): folder = a.trim_prefix("--shots=")
	if folder.is_empty(): return
	DirAccess.make_dir_recursive_absolute(folder)
	walk = false
	GameState.calibrated = true
	var ng = load("res://scripts/cases/nc_generator.gd")
	for spec in [["Admissions","N122-AAAA4-A","R"],["Operations","N222-AAAAB-A","S"],["Supply","N322-AAABE-A","R"],["Music","N422-AAABD-A","X"]]:
		if "--only-seat" in OS.get_cmdline_user_args(): continue
		var data: Dictionary = ng.from_code(spec[1])
		await _start(data)
		while not game._intro.visible: await get_tree().process_frame
		while game._intro._locked: await get_tree().process_frame
		await _press("interact")
		assert(not game._intro.visible)
		await get_tree().create_timer(7.0).timeout
		var lv: Node3D = game.level
		for door in lv.doors.values():
			door.locked = false
			door.set_open(true,20.0,false)
		var room: String = spec[2]
		var rect: Rect2 = lv.room_rects[room]
		var mid := Vector3(rect.get_center().x,0.0,rect.get_center().y)
		var focus: Vector3 = lv.landmark_focus
		if not focus.is_finite() or lv.role_at(focus) != room: focus = mid + Vector3.UP*1.35
		var doors: Array = lv.room_doors[room].duplicate()
		doors.sort_custom(func(a: Vector3,b: Vector3) -> bool: return a.distance_to(focus)>b.distance_to(focus))
		var door_pos: Vector3 = doors[0]
		door_pos.y = 0.02
		var stand := door_pos.move_toward(mid+Vector3.UP*0.02,0.95)
		game.player.global_position = stand
		game.player.velocity = Vector3.ZERO
		for i in 4: await get_tree().physics_frame
		point_at(focus)
		game.hud.hide()
		for sign_node in lv.find_children("*","Label3D",true,false): sign_node.hide()
		await photo(spec[0]+"-entry")
		for sign_node in lv.find_children("*","Label3D",true,false): sign_node.show()
		game.hud.show()
		var items: Array = data.evidence.filter(func(e: Dictionary) -> bool: return e.kind in ["doc","photo"] and lv.evidence_nodes.has(e.id))
		items.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return lv.evidence_nodes[a.id].global_position.distance_to(focus)<lv.evidence_nodes[b.id].global_position.distance_to(focus))
		if spec[0] == "Operations":
			items.push_front(game.file.ev("vydejka_klic"))
		var taken := false
		for record: Dictionary in items:
			var n: Node3D = lv.evidence_nodes[record.id]
			if await _approach(n,n.global_position+Vector3.UP*0.05):
				await photo(spec[0]+"-interaction")
				await _press("interact")
				await get_tree().create_timer(0.35).timeout
				print("INTERACT ",spec[0]," ",record.id," ",game.file.has(record.id))
				if game.desk.visible: await photo(spec[0]+"-opened")
				taken = game.file.has(record.id)
				break
		if not taken: _fail("interaction " + spec[0])
		get_tree().paused = false
	var choir := G.from_code("S23-AAADL-A")
	await _start(choir)
	await get_tree().create_timer(7.0).timeout
	var seat: Node3D = game.level.evidence_nodes.vyhled
	if await _use(seat, seat.global_position+Vector3.UP*0.6, "choir seat"):
		await get_tree().create_timer(0.45).timeout
		if not game._seated and "--baseline-seat" in OS.get_cmdline_user_args():
			print("Historical input immediately stood up; re-entering the same seat for camera comparison")
			await game._sit("vyhled")
		await photo("Music-witness-seat")
		if get_viewport().get_camera_3d().global_position.distance_to(game.level.seat_eye.origin) > 0.02: _fail("camera did not remain at witness eye")
		print("EYE ",game.level.seat_eye.origin," TARGET ",game.level.seat_target," OBSTRUCTED ",game.report.get("seat_blocked"))
		if not game.report.get("seat_blocked",false): _fail("seat sightline")
	print("CAPTURE ", "PASS" if fails.is_empty() else str(fails))
	get_tree().quit(0 if fails.is_empty() else 1)
