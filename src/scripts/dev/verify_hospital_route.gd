extends Node
# Acceptance replay using the ordinary board, movement, crosshair and evidence action.
var output_dir:=""
var game
var actor
var film_dir: String = ""
var recording := false
var sequence := 0

func _ready() -> void:
	run.call_deferred()

func save_frame() -> void:
	if not recording: return
	var result := get_viewport().get_texture().get_image().save_jpg(film_dir.path_join("%06d.jpg" % sequence), .92)
	if result != OK:
		recording = false
		fail("Could not save frame "+str(sequence))
	sequence += 1

func frames(n:int):
	for i in n:await get_tree().process_frame

func fail(reason:String):
	push_error(reason)
	get_tree().quit(1)

func choose(panel:Node,label:String) -> bool:
	for button in panel.find_children("*","Button",true,false):
		if button.is_visible_in_tree() and button.text.trim_prefix("›  ").to_lower()==label.to_lower():
			button.grab_focus()
			button.pressed.emit()
			await frames(2)
			return true
	return false

func shot(label:String):
	if output_dir=="" or DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	get_tree().root.get_texture().get_image().save_jpg(output_dir+"/"+label+".jpg",.92)

func walk(to:Vector3) -> bool:
	for i in 550:
		var delta:Vector3=to-actor.global_position
		delta.y=0
		if delta.length()<.16:
			Input.action_release("move_forward")
			await get_tree().physics_frame
			return true
		var goal:=atan2(-delta.x,-delta.z)
		actor.rotation.y=lerp_angle(actor.rotation.y,goal,.26)
		Input.action_press("move_forward")
		await get_tree().physics_frame
	Input.action_release("move_forward")
	return false

func show_room_plate() -> void:
	var plate: Node3D = game.level.get_node("RoomPlate_POKOJ 104")
	for i in 28:
		var aim := (plate.global_position - Vector3(actor.head.global_position)).normalized()
		actor.rotation.y = lerp_angle(actor.rotation.y, atan2(-aim.x, -aim.z), .22)
		actor.head.rotation.x = lerpf(actor.head.rotation.x, asin(aim.y), .22)
		await get_tree().physics_frame
	await frames(12)


func run():
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--frames="):film_dir=a.trim_prefix("--frames=")
		if a.begins_with("--capture="):output_dir=a.trim_prefix("--capture=")
	var gs=get_tree().root.get_node("GameState")
	gs.calibrated=true
	if not film_dir.is_empty():
		RenderingServer.frame_post_draw.connect(save_frame)
	for i in 1200:
		await get_tree().process_frame
		if get_tree().current_scene and get_tree().current_scene.get("player") and get_tree().current_scene.player.is_inside_tree():break
	await frames(24)
	recording = not film_dir.is_empty()
	await frames(36)
	await shot("office")
	var event_board:=InputEventAction.new()
	event_board.action="planning_board"
	event_board.pressed=true
	get_tree().root.push_input(event_board,true)
	await frames(3)
	event_board.pressed=false
	get_tree().root.push_input(event_board,true)
	var board=get_tree().current_scene.page
	if not board:fail("Planning board unavailable");return
	if not await choose(board,TranslationServer.translate("pavilion.prijem.name")):fail("Hospital unavailable");return
	await frames(24)
	await shot("board")
	await frames(30)
	if not await choose(board,TranslationServer.translate("select.next")):fail("Difficulty unavailable");return
	await frames(16)
	if not await choose(board,TranslationServer.translate("select.enter")):fail("Departure unavailable");return
	for i in 1800:
		await get_tree().process_frame
		if get_tree().current_scene and get_tree().current_scene.has_method("_on_intro_taken") and get_tree().current_scene._ready_done and get_tree().current_scene._intro.visible and not get_tree().current_scene._intro._locked:break
	game=get_tree().current_scene
	if not game or not game.has_method("_on_intro_taken") or not is_instance_valid(game._intro) or not game._intro.visible:fail("Arrival failed");return
	game._intro._take()
	await frames(110)
	actor=game.player
	if game.level.get_script() != load("res://scripts/cases/original_case_hospital.gd") or actor.position.distance_to(Vector3(6,0,12.4))>.45:fail("Wrong hospital or spawn");return
	await shot("reception")
	print("QA SPAWN ",actor.position," ",game.file.c.code)
	# Walk along the near side of the reception counter, then past its west end
	# (on the player's right as the player returns towards Ward A).
	for to in [Vector3(9.60,0,11.50),Vector3(9.00,0,8.4),Vector3(8.35,0,6.45),Vector3(6.10,0,5.25),Vector3(6.08,0,2.1)]:
		if not await walk(to):fail("Route blocked at "+str(actor.position)+" towards "+str(to));return
	await show_room_plate()
	await shot("pokoj-104-chodba")
	if not await walk(Vector3(5.58,0,-.44)):fail("Room 104 approach blocked");return
	await show_room_plate()
	await shot("pokoj-104-detail")
	if not await walk(Vector3(6.02,0,-6.47)):fail("Trolley approach blocked");return
	if not game.level.room_rects.R.has_point(Vector2(actor.position.x,actor.position.z)):fail("Did not enter A");return
	await shot("corridor-a")
	var id:String=game.level.corridor_record
	if id=="" or id in game.file.found:fail("Missing new material on the trolley");return
	var record:Node3D=game.level.evidence_nodes[id]
	for i in 45:
		var dir:Vector3=(record.global_position+Vector3.UP*.025-actor.head.global_position).normalized()
		actor.rotation.y=lerp_angle(actor.rotation.y,atan2(-dir.x,-dir.z),.30)
		actor.head.rotation.x=lerpf(actor.head.rotation.x,asin(dir.y),.30)
		await get_tree().physics_frame
	if actor._focus!=record:
		print("QA AIM ",record.global_position," head ",actor.head.global_position," ray ",actor.ray.global_position," to ",actor.ray.to_global(actor.ray.target_position)," hit ",actor.ray.get_collider()," at ",actor.ray.get_collision_point())
	if actor._focus!=record:fail("Could not aim at "+id+" from "+str(actor.position)+" focus "+str(actor._focus));return
	await shot("trolley")
	var event:=InputEventAction.new()
	event.action="interact"
	event.pressed=true
	get_tree().root.push_input(event,true)
	await get_tree().process_frame
	event.pressed=false
	get_tree().root.push_input(event,true)
	await frames(28)
	if not game.file.has(id):fail("Inspection failed for "+id);return
	await shot("record")
	await frames(45)
	recording=false
	print("QA BOARD TO EVIDENCE PASS ",game.file.c.code," ",id," ",actor.position)
	gs.quit_game()
