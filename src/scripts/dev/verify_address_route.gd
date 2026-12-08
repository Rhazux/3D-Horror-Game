extends "res://scripts/dev/verify_hospital_route.gd"

func walk(to:Vector3) -> bool:
	Input.action_release("move_forward")
	for tick in 14:
		var delta:Vector3=to-actor.global_position
		if Vector2(delta.x,delta.z).length() < .15:return true
		actor.rotation.y=lerp_angle(actor.rotation.y,atan2(-delta.x,-delta.z),.39)
		await get_tree().physics_frame
	# Rendered Windows builds may use the monitor refresh rate for physics.
	var budget:=ceili((4.0+actor.global_position.distance_to(to)*1.5)*Engine.physics_ticks_per_second)
	for tick in budget:
		var delta:Vector3=to-actor.global_position
		if Vector2(delta.x,delta.z).length() < .16:
			Input.action_release("move_forward")
			await get_tree().physics_frame
			return true
		actor.rotation.y=lerp_angle(actor.rotation.y,atan2(-delta.x,-delta.z),.26)
		if actor._focus is HingedDoor:
			var leaf: HingedDoor = actor._focus
			if not leaf.is_open and not leaf.locked:
				Input.action_release("move_forward")
				await push_action("interact")
				await get_tree().create_timer(1.25).timeout
		Input.action_press("move_forward")
		await get_tree().physics_frame
	Input.action_release("move_forward")
	print("QA WALK ",actor.global_position," to ",to," ",blocker())
	return false

func look(point: Vector3) -> void:
	for i in 32:
		var dir := (point-Vector3(actor.head.global_position)).normalized()
		actor.rotation.y = lerp_angle(actor.rotation.y,atan2(-dir.x,-dir.z),.22)
		actor.head.rotation.x = lerpf(actor.head.rotation.x,asin(dir.y),.22)
		await get_tree().physics_frame

func push_action(action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	get_tree().root.push_input(event,true)
	await frames(1)
	event.pressed = false
	get_tree().root.push_input(event,true)
	await frames(2)

func blocker() -> String:
	var hit=actor.get_last_slide_collision()
	if not hit:return "no collider"
	var node:Node=hit.get_collider()
	var answer:=""
	while node and node!=game.level:
		answer+=str(node.name)+" "+str(node.get_meta("prop_root",""))+" / "
		node=node.get_parent()
	return answer+" at "+str(game.level.public_hall.to_local(hit.get_position()))

func traverse_wing(hall, start: int, target: int) -> bool:
	var wing = hall.wing
	var pending := [start]
	var previous := {start:null}
	while not pending.is_empty():
		var here: int = pending.pop_front()
		if here==target:break
		for link: Array in wing.LINKS[wing.address]:
			if link[0]!=here and link[1]!=here:continue
			var other: int = link[1] if link[0]==here else link[0]
			if other<0 or previous.has(other):continue
			previous[other]=[here,Vector3(link[2],0,link[3])]
			pending.append(other)
	if not previous.has(target):return false
	var steps := []
	var at := target
	while at!=start:
		steps.push_front([previous[at][1],at])
		at=previous[at][0]
	for step in steps:
		var r:Array=wing.ROOMS[wing.address][step[1]][1]
		var centre:=Vector3(r[0]+r[2]/2.0,0,r[1]+r[3]/2.0)
		var door:Vector3=step[0]
		var normal:=Vector3.RIGHT if is_equal_approx(door.x,float(r[0])) or is_equal_approx(door.x,float(r[0]+r[2])) else Vector3.BACK
		if normal.dot(centre-door)<0:normal=-normal
		for point in [door-normal*.83,door+normal*.83,centre]:
			if not await walk(wing.to_global(point)):
				print("QA blocked ",wing.address," room ",start," to ",step[1]," local ",wing.to_local(actor.global_position)," towards ",point)
				return false
		start=step[1]
	return true

func run():
	var address := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--capture="):output_dir=a.trim_prefix("--capture=")
		if a.begins_with("--address="):address=a.trim_prefix("--address=")
	if address not in ["hudba","zasobovani","provoz"]:fail("Unknown address");return
	var gs=get_tree().root.get_node("GameState")
	gs.calibrated=true
	for i in 1200:
		await frames(1)
		if get_tree().current_scene and get_tree().current_scene.get("player") and get_tree().current_scene.player.is_inside_tree():break
	await frames(35)
	await push_action("planning_board")
	var board=get_tree().current_scene.page
	if not board or not await choose(board,tr("pavilion."+address+".name")):fail("Address missing on board");return
	await frames(12)
	if not await choose(board,tr("select.next")) or not await choose(board,tr("select.enter")):fail("Departure failed");return
	for i in 1800:
		await frames(1)
		var current=get_tree().current_scene
		if current and current.has_method("_on_intro_taken") and current._ready_done and current._intro.visible and not current._intro._locked:break
	game=get_tree().current_scene
	if not game or not game.has_method("_on_intro_taken") or not is_instance_valid(game._intro) or not game._intro.visible:fail("Arrival failed");return
	game._intro._take()
	await frames(100)
	actor=game.player
	var hall:Node3D=game.level.public_hall
	if game.file.c.pavilion!=address or not hall or not hall.contains(actor.global_position):fail("Wrong entry");return
	var wing=hall.wing
	var rooms:Array=wing.ROOMS[address]
	var start: int=-1
	var room_name:String=hall.public_room(actor.global_position)
	for i in rooms.size():
		if rooms[i][0]==room_name:start=i
	if start<0:fail("Missing entrance room");return
	if not await traverse_wing(hall,start,0):fail("Could not reach main lobby");return
	var mouth:float=wing.LINKS[address][0][2]
	for point in [Vector3(mouth,0,hall.depth+.95),Vector3(mouth,0,hall.depth-.92),Vector3(.1,0,hall.depth-2.42)]:
		if not await walk(hall.to_global(point)):fail("Main doors blocked "+str(hall.to_local(actor.global_position))+" toward "+str(point)+" object "+blocker());return
	await look(hall.to_global(Vector3(-.66,1.66,3.8)))
	if actor.flashlight_on:await push_action("flashlight")
	await frames(65)
	if actor.flashlight.visible:fail("Torch still on");return
	await shot(address+"-ambient")
	await push_action("flashlight")
	await frames(30)
	if not actor.flashlight.visible:fail("Torch is off");return
	await shot(address+"-entry")
	if "--leave-playing" in OS.get_cmdline_user_args():
		queue_free()
		return
	if output_dir!="":
		game.hud.hide()
		await frames(2)
		await shot(address+"-card")
		game.hud.show()
	var light:CeilingLight=hall.get_node("ServiceFluorescent")
	if not light.is_on or not light.flicker:fail("Service light is not running");return
	if not await walk(hall.to_global(Vector3(.08,0,10.4))):fail("Centre aisle blocked");return
	var feature:Vector3={"hudba":Vector3(-5.95,2.1,7.0),"zasobovani":Vector3(-6.48,1.37,8.1),"provoz":Vector3(-5.5,2.3,4.0)}[address]
	await look(hall.to_global(feature))
	await shot(address+"-detail")
	for waypoint in [Vector3(0,0,3.8),Vector3(-1.77,0,2.48)]:
		if not await walk(hall.to_global(waypoint)):fail("Aisle blocked at "+str(hall.to_local(actor.global_position)));return
	var id:String=game.level.hall_record
	if id=="" or game.file.has(id):fail("No undiscovered document");return
	var record:Node3D=game.level.evidence_nodes[id]
	await look(record.global_position+Vector3.UP*.025)
	if actor._focus!=record:fail("Aim missed document "+id+" from "+str(hall.to_local(actor.global_position))+" hit "+str(actor._focus));return
	await shot(address+"-work")
	await push_action("interact")
	await frames(16)
	if not game.file.has(id):fail("Document did not enter file");return
	await shot(address+"-record")
	if "--first-evidence" in OS.get_cmdline_user_args():
		print("QA FIRST EVIDENCE PASS ",address," ",game.file.c.code," ",id)
		gs.quit_game()
		return
	game.desk.close_desk()
	await frames(12)
	await look(hall.to_global(Vector3(2.64,1.56,0)))
	for waypoint in [Vector3(0,0,2.33),Vector3(2.64,0,1.54),Vector3(2.64,0,-.8)]:
		if not await walk(hall.to_global(waypoint)):fail("Service door blocked at "+str(hall.to_local(actor.global_position)));return
	if hall.contains(actor.global_position) or game.level.role_at(actor.global_position)!="V":fail("Service rooms unreachable");return
	if not await walk(hall.to_global(Vector3(2.64,0,1.54))):fail("Return to hall blocked");return
	for point in [Vector3(0,0,3.8),Vector3(0,0,hall.depth-1.6),Vector3(mouth,0,hall.depth-.92),Vector3(mouth,0,hall.depth+.92)]:
		if not await walk(hall.to_global(point)):fail("Return to lobby blocked "+str(hall.to_local(actor.global_position))+" towards "+str(point)+" "+blocker());return
	var from:=0
	for i in range(1,rooms.size()):
		if not await traverse_wing(hall,from,i):fail("Could not visit "+str(rooms[i][0]));return
		if hall.public_room(actor.global_position)!=rooms[i][0]:fail("Wrong ancillary room");return
		from=i
	if not await traverse_wing(hall,from,start):fail("Exit wing inaccessible");return
	var area:float=hall.width*hall.depth+wing.area()
	for rect:Rect2 in game.level.room_rects.values():area+=rect.get_area()
	print("QA FLOOR ",address," ",area," m2, ",rooms.size()+1+game.level.room_rects.size()," rooms; entered every public room")
	print("QA ADDRESS PASS ",address," ",game.file.c.code," ",id," torch off/on, live tube, inspection, service door both directions")
	gs.quit_game()
