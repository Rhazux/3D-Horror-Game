extends SceneTree
# Use --external-focus to check two actual focus changes with the Windows harness.
var game
var failures:Array[String]=[]
var destination:=""
var physical_switch:=false

func _initialize():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):destination=arg.trim_prefix("--capture=")
		if arg=="--external-focus":physical_switch=true
	run.call_deferred()

func check(ok:bool, message:String):
	if not ok:
		failures.append(message)
		push_error(message)

func frames(n:int):
	for i in n:await physics_frame

func press(action:String):
	var ev:=InputEventAction.new()
	ev.action=action
	ev.pressed=true
	root.push_input(ev,true)
	await process_frame
	ev.pressed=false
	root.push_input(ev,true)
	await process_frame

func click(label:String):
	for b in game.ui.find_children("*","Button",true,false):
		if b.text==label and b.is_visible_in_tree():
			b.pressed.emit()
			return
	check(false,"Missing visible control "+label)

func switch_window(stage:String):
	if not physical_switch:
		root.focus_exited.emit()
		return
	print("FOCUS-REQUEST ",stage)
	await root.focus_exited
	await root.focus_entered
	print("FOCUS-RESTORED ",stage)

func aim_at(id:String):
	var point:Vector3=game.world.targets[id].global_position
	var floor_y:float=game.world.centres[game.world.target_rooms[id]].y
	game.player.position=Vector3(point.x,floor_y+.02,point.z+1.30)
	var dir:Vector3=(point-game.cam.global_position).normalized()
	game.player.rotation.y=atan2(-dir.x,-dir.z)
	game.pitch=asin(dir.y)
	game.cam.rotation.x=game.pitch
	await frames(5)
	check(game.look.get("id","")==id and game.prompt.text.contains(game.c.records[id].title),"Aim "+id+" at "+str(game.cam.fov))

func shot(tag:String):
	if destination.is_empty() or DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(destination+"/"+tag+".jpg",.94)

func run():
	game=load("res://scenes/records_office.tscn").instantiate()
	root.add_child(game)
	await frames(3)
	game.depart("SF2-22-00000")
	while game.ui.page!="Opening file":await process_frame
	game.free_look()
	var gs=root.get_node("GameState")
	gs.calm_motion=true
	for fov_value in [60.0,95.0]:
		gs.fov=fov_value
		game.apply_settings()
		for id in ["blood","trace","letter","alternate"]:
			await aim_at(id)
			if fov_value==60.0:await shot("aim-"+id)
	await aim_at("blood")
	await press("interact")
	check(game.ui.page=="Collect sample","Sample not pending")
	Input.action_press("interact")
	Input.action_press("move_forward")
	await switch_window("sample")
	check(not Input.is_action_pressed("interact") and not Input.is_action_pressed("move_forward"),"Latched controls after switching window")
	check(game.ui.page=="Collect sample" and "blood" not in game.run.found,"Focus auto-filed the sample")
	await press("ui_cancel")
	check(not game.held and "blood" not in game.run.found,"Cancelled sample was filed")
	await press("ui_cancel")
	check(game.ui.page=="Office menu","Pause menu")
	await press("ui_cancel")
	var repeated:=InputEventKey.new()
	repeated.physical_keycode=KEY_E
	repeated.keycode=KEY_E
	repeated.pressed=true
	repeated.echo=true
	root.push_input(repeated,true)
	await process_frame
	check(not game.held and "blood" not in game.run.found,"Held E reopened sample")
	await aim_at("blood")
	await press("interact")
	click("Seal and file sample")
	await frames(6)
	check(game.run.found.count("blood")==1,"Sample not sealed exactly once")
	game.free_look()
	gs.fov=75;gs.calm_motion=false
	game.apply_settings()
	await aim_at("period")
	await press("interact")
	click("Closer")
	click("Turn over")
	await switch_window("paper")
	await press("journal")
	await press("ui_cancel")
	check(game.ui.record_id=="period" and game.ui.reverse and game.ui.zoomed and game.run.found.count("period")==1,"Lost paper selection, zoom or face")
	if not game.lamp.visible:game.toggle_torch()
	for high in [false,true]:
		gs.high_quality=high;gs.gi=high;gs.reflections=high
		game.apply_settings()
		await frames(18)
		await shot("dated-reverse-"+("high" if high else "low"))
	check(game.lamp.visible and game.ui.reverse,"Quality change moved or hid the original")
	print("FIELD FOCUS / AIM ",failures.size()," failures")
	game.queue_free()
	await frames(6)
	quit(0 if failures.is_empty() else 1)
