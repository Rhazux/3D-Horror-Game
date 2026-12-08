extends SceneTree
# Deterministic capture of the shipped scene. Each clip starts with the normal
# player controller already facing the instrument, then records uninterrupted input.
const Files=preload("res://shelved/district_case.gd")
var game
var dest:String
var site:=0
var slug:String
func _initialize():run.call_deferred()

func frames(count:int):
	for i in count:await process_frame

func shot(suffix:String):
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	if image.save_jpg(dest+"/"+slug+"-"+suffix+".jpg",.92)!=OK:quit(1)

func press(action:String):
	var e:=InputEventAction.new()
	e.action=action
	e.pressed=true
	root.push_input(e,true)
	await process_frame
	e.pressed=false
	root.push_input(e,true)
	await process_frame

func aim(point:Vector3):
	var delta:Vector3=(point-game.cam.global_position).normalized()
	game.player.rotation.y=atan2(-delta.x,-delta.z)
	game.pitch=asin(delta.y)
	game.cam.rotation.x=game.pitch

func run():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):dest=arg.trim_prefix("--capture=")
		if arg.begins_with("--site="):site=int(arg.trim_prefix("--site="))
	slug=Files.addresses()[site].id
	game=load("res://scenes/records_office.tscn").instantiate()
	root.add_child(game)
	current_scene=game
	await frames(8)
	if site==0:
		await shot("office")
		game.focus_board()
		await frames(25)
		await shot("board")
		game.free_look()
	game.depart(Files.code_for(site,1,0,3))
	for i in 200:
		await process_frame
		if game.ui.page=="Opening file":break
	if game.ui.page!="Opening file":quit(1);return
	game.free_look()
	await frames(15)
	await shot("entry")
	var id:String=game.supply.details[2]
	var point:Vector3=game.world.targets[id].global_position
	var floor_y:float=game.world.centres[game.world.target_rooms[id]].y
	var approach:=Vector3.BACK
	for angle in [0,45,-45,90,-90,135,-135,180]:
		var offset:=Vector3.BACK.rotated(Vector3.UP,deg_to_rad(angle))
		game.player.global_position=Vector3(point.x,floor_y+.015,point.z)+offset*1.35
		aim(point)
		await frames(9)
		if game.look.get("id","")==id:
			approach=offset
			break
	game.player.global_position=Vector3(point.x,floor_y+.015,point.z)+approach*1.78
	if site==1:
		game.player.global_position=Vector3(point.x+.944,floor_y+.015,point.z+.760)
	aim(point)
	await frames(12)
	await shot("station")
	print("BEGIN ACTION ",Engine.get_process_frames())
	if site==1:
		Input.action_press("move_back")
		await frames(3)
		Input.action_release("move_back")
	Input.action_press("move_forward")
	await frames(3 if site==1 else 8)
	Input.action_release("move_forward")
	aim(point)
	await frames(28)
	if game.look.get("id","")!=id:
		push_error("Camera could not inspect "+id+" from "+str(game.player.position)+" camera "+str(game.cam.global_position)+" aim "+str(point)+" hit "+str(game.look))
		quit(1);return
	await press("interact")
	await frames(18)
	if game.ui.page!="Workstation":quit(1);return
	for step in 2:
		var label:String=game.c.episode[4+step]
		for button in game.ui.find_children("*","Button",true,false):
			if button.is_visible_in_tree() and button.text==label:
				button.grab_focus()
				button.pressed.emit()
				break
		await frames(28)
	if not game.run.get("reconstructed",false):quit(1);return
	print("END ACTION ",Engine.get_process_frames())
	root.get_node("GameState").quit_game()
