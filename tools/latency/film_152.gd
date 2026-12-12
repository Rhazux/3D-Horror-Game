extends Node
## One uninterrupted Windows capture. Hospital exercise at a real print.
## The other three traces are practice props, never written into the case.
var game
var actor
var shot:=0
var max_bend:=0.
var folder:=""
func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):folder=a.substr(6)
	run.call_deferred()

func frames(count:int):
	for i in count:
		await get_tree().process_frame
		shot+=1
		if is_instance_valid(game) and is_instance_valid(game.held_model):
			var rig=game.held_model.rig
			var axis:=Vector3(.05,-1.,.18)
			var bend:=rad_to_deg(axis.angle_to(rig.sleeve.basis*axis))
			max_bend=maxf(max_bend,bend)

func turn(yaw:float,pitch:float,count:int):
	var start:Vector2=Vector2(actor.rotation.y,actor.head.rotation.x)
	for i in count:
		var t:=smoothstep(.0,1.,float(i+1)/count)
		actor.rotation.y=lerp_angle(start.x,yaw,t)
		actor.head.rotation.x=lerpf(start.y,pitch,t)
		await frames(1)

func event(title:String):
	print("CUE ",Engine.get_frames_drawn()," ",shot," ",title)

func run():
	var gs=get_node("/root/GameState")
	gs.calibrated=true
	gs.set_preset(2)
	gs.auto_resolution=false
	gs.vsync=false
	gs.frame_limit=0
	gs.fullscreen=false
	gs.window_resolution=Vector2i(1600,900)
	gs.apply_settings()
	await frames(5)
	var c=load("res://scripts/cases/nc_generator.gd").from_code("N113-AAFRD-A")
	load("res://scripts/cases/case_session.gd").pending_case=c
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	for i in 3000:
		await get_tree().process_frame
		game=get_tree().current_scene
		if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
	game._intro._take()
	game.dread._next_event=999.
	game.dread.storm._next=999.
	actor=game.player
	actor.look_enabled=false
	var mark
	for obj in game.level.evidence_nodes.values():
		if obj.kind=="print":
			mark=obj
			break
	var base:Vector3=mark.global_position
	actor.position=Vector3(base.x,.01,base.z-.70)
	actor.reset_physics_interpolation()
	actor.rotation.y=0.
	actor.head.rotation.x=0.
	await frames(42)
	game.hud._title_bg.hide()
	game.hud._title.hide()
	game.hud._msg.hide()
	var origin:Vector3=actor.global_position
	var poses:={"sample":{"kind":"sample","code":"B1"},"print":{},"tweezers":{"kind":"trait","trait":"B","method":"sample","title":"Waxed cord"},"lift_tape":{"kind":"trait","trait":"C","method":"sample","title":"Navy fibres"}}
	event("Torch")
	await frames(45)
	actor.set_flashlight(false)
	await frames(19)
	actor.set_flashlight(true)
	await frames(30)
	var dir:Vector3=actor.head.global_position.direction_to(base)
	await turn(PI,asin(dir.y),65)
	await frames(20)
	for id in poses:
		event(id)
		game._equip(id)
		var prop=mark
		mark.visible=id=="print"
		mark.collision_layer=2 if id=="print" else 0
		if id!="print":
			prop=load("res://scripts/cases/case_evidence.gd").new()
			var spec:Dictionary=poses[id]
			spec.id="drill_"+id
			prop.configure(spec)
			game.add_child(prop)
			prop.global_position=base
		await frames(36)
		if id=="print":
			assert(actor._focus==mark)
		prop.interact(actor)
		await frames(44)
		if id=="print":
			print("FILED ",mark.collected)
			if game.desk.visible:
				await frames(24)
				game.desk.close_desk()
				actor.look_enabled=false
		else:prop.queue_free()
		await frames(15)
	mark.show()
	mark.collision_layer=2
	event("Camera")
	game._equip("camera")
	await frames(38)
	game._field_exposure()
	await frames(38)
	await turn(PI,-.22,32)
	game.kit.hide()
	for item in ["key","photo","folio","cassette","handset"]:
		event(item)
		game.held_model.rig.inscription="County Records    /    07"
		game.held_model.change_tool(item)
		await frames(47)
	game.kit.show()
	game._equip("torch")
	await frames(26)
	event("Journal")
	game._open("journal")
	await frames(52)
	game.desk.close_desk()
	actor.look_enabled=false
	await frames(22)
	event("Walk")
	await turn(0.,-.05,65)
	Input.action_press("move_forward")
	await frames(31)
	Input.action_press("sprint")
	await frames(38)
	Input.action_release("sprint")
	Input.action_release("move_forward")
	print("WALKED ",actor.global_position.distance_to(origin))
	event("Wall")
	await turn(PI*.5,.0,37)
	Input.action_press("move_forward")
	var proximity:=0.
	for i in 115:
		await frames(1)
		proximity=maxf(proximity,game.held_model.near_wall)
		if proximity>.62:break
	Input.action_release("move_forward")
	await frames(40)
	print("WALL ",proximity)
	await turn(0.,0.,42)
	await frames(32)
	print("MAX WRIST ",max_bend)
	event("End")
	gs.quit_game()
