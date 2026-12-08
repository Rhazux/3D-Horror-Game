extends SceneTree
# Acceptance replay using the ordinary board, movement, crosshair and evidence action.
var output_dir:=""
var game
var actor
func _initialize():run.call_deferred()

func frames(n:int):
	for i in n:await process_frame

func fail(reason:String):
	push_error(reason)
	quit(1)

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
	root.get_texture().get_image().save_jpg(output_dir+"/"+label+".jpg",.92)

func walk(to:Vector3) -> bool:
	for i in 550:
		var delta:Vector3=to-actor.global_position
		delta.y=0
		if delta.length()<.16:
			Input.action_release("move_forward")
			await physics_frame
			return true
		var goal:=atan2(-delta.x,-delta.z)
		actor.rotation.y=lerp_angle(actor.rotation.y,goal,.26)
		Input.action_press("move_forward")
		await physics_frame
	Input.action_release("move_forward")
	return false

func run():
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--capture="):output_dir=a.trim_prefix("--capture=")
	var gs=root.get_node("GameState")
	gs.calibrated=true
	change_scene_to_file("res://scenes/main_menu.tscn")
	for i in 1200:
		await process_frame
		if current_scene and current_scene.get("_menu")!=null:break
	var menu=current_scene
	if not await choose(menu,TranslationServer.translate("menu.new")):fail("New case unavailable");return
	var board=menu._cases
	if not await choose(board,TranslationServer.translate("pavilion.prijem.name")):fail("Hospital unavailable");return
	await frames(24)
	await shot("board")
	if not await choose(board,TranslationServer.translate("select.next")):fail("Difficulty unavailable");return
	await frames(16)
	if not await choose(board,TranslationServer.translate("select.enter")):fail("Departure unavailable");return
	for i in 1800:
		await process_frame
		if current_scene and current_scene.has_method("_on_intro_taken") and current_scene._ready_done and current_scene._intro.visible and not current_scene._intro._locked:break
	game=current_scene
	if not game or not game.has_method("_on_intro_taken") or not game._intro.visible:fail("Arrival failed");return
	game._intro._take()
	await frames(35)
	actor=game.player
	if game.level.get_script().resource_path!="res://scripts/cases/original_case_hospital.gd" or actor.position.distance_to(Vector3(6,0,12.4))>.45:fail("Wrong hospital or spawn");return
	await shot("reception")
	print("QA SPAWN ",actor.position," ",game.file.c.code)
	# Walk along the near side of the reception counter, then past its west end
	# (on the player's right as the player returns towards Ward A).
	for to in [Vector3(9.60,0,11.50),Vector3(9.00,0,8.4),Vector3(8.35,0,6.45),Vector3(6.10,0,5.25),Vector3(6.08,0,2.1),Vector3(6.02,0,-6.47)]:
		if not await walk(to):fail("Route blocked at "+str(actor.position)+" towards "+str(to));return
	if not game.level.room_rects.R.has_point(Vector2(actor.position.x,actor.position.z)):fail("Did not enter A");return
	await shot("corridor-a")
	var id:String=game.level.corridor_record
	if id=="" or id in game.file.found:fail("Missing new material on the trolley");return
	var record:Node3D=game.level.evidence_nodes[id]
	for i in 45:
		var dir:Vector3=(record.global_position+Vector3.UP*.025-actor.head.global_position).normalized()
		actor.rotation.y=lerp_angle(actor.rotation.y,atan2(-dir.x,-dir.z),.30)
		actor.head.rotation.x=lerpf(actor.head.rotation.x,asin(dir.y),.30)
		await physics_frame
	if actor._focus!=record:
		print("QA AIM ",record.global_position," head ",actor.head.global_position," ray ",actor.ray.global_position," to ",actor.ray.to_global(actor.ray.target_position)," hit ",actor.ray.get_collider()," at ",actor.ray.get_collision_point())
	if actor._focus!=record:fail("Could not aim at "+id+" from "+str(actor.position)+" focus "+str(actor._focus));return
	await shot("trolley")
	var event:=InputEventAction.new()
	event.action="interact"
	event.pressed=true
	root.push_input(event,true)
	await process_frame
	event.pressed=false
	root.push_input(event,true)
	await frames(28)
	if not game.file.has(id):fail("Inspection failed for "+id);return
	await shot("record")
	print("QA BOARD TO EVIDENCE PASS ",game.file.c.code," ",id," ",actor.position)
	gs.quit_game()
