extends Node
## One uninterrupted Windows capture. Hospital exercise at a real floor stain.
## Re-arm one hospital lock before the shot. Original evidence, no movement skips.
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
	var c=load("res://scripts/cases/nc_generator.gd").from_code("N111-AAFRA-A")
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
	var mark=game.level.evidence_nodes["krev_utocnika"]
	var chart=game.level.evidence_nodes["ohledani"]
	var door=game.level.doors["exam"]
	door.key_item="key"
	door.consume_key=true
	door.locked=true
	door.unlocked.connect(game._key_turn.bind(true,door))
	gs.add_item(door.key_item)
	actor.position=Vector3(9.62,.01,-6.4)
	actor.reset_physics_interpolation()
	actor.rotation.y=0.
	actor.head.rotation.x=-.1
	await frames(55)
	event("Torch")
	await frames(41)
	await gaze(mark.global_position,43)
	event("Camera")
	game._equip("camera")
	await frames(33)
	game._field_exposure()
	await frames(37)
	game._equip("torch")
	await frames(22)
	event("Floor")
	print("FOCUS ",actor._focus==mark,actor.position)
	if actor._focus==mark:mark.interact(actor)
	await frames(97)
	print("FILED ",mark.collected)
	await resume()
	await gaze(chart.global_position+Vector3.UP*.025,51)
	event("Record")
	print("RECORD ",actor._focus==chart,actor.position)
	if actor._focus==chart:chart.interact(actor)
	await frames(139)
	print("READ ",game.desk.visible)
	await resume()
	event("Walk")
	await walk(Vector3(11.,0,-6.04))
	var goal:Vector3=door.handle_pos()-Vector3.UP*.072
	await gaze(goal,30)
	event("Key")
	print("KEY ",actor._focus==door,actor.head.global_position.distance_to(goal),actor.position)
	if actor._focus==door:door.interact(actor)
	await frames(60)
	print("UNLOCK ",door.is_open,door.locked)
	await walk(Vector3(11.,0,-3.3))
	event("Sprint")
	var origin:Vector3=actor.position
	await turn(PI,-.075,21)
	Input.action_press("sprint")
	Input.action_press("move_forward")
	var proximity:=0.
	for i in 42:
		if i==46:Input.action_release("sprint")
		await frames(1)
		proximity=maxf(proximity,game.held_model.near_wall)
		if proximity>.62:break
	Input.action_release("sprint")
	Input.action_release("move_forward")
	print("RUN_DISTANCE ",actor.position.distance_to(origin))
	await frames(14)
	await walk(Vector3(11.,0,-2.86))
	await turn(PI*.5,.0,37)
	Input.action_press("move_forward")
	for i in 52:
		await frames(1)
		proximity=maxf(proximity,game.held_model.near_wall)
		if proximity>.62:break
	Input.action_release("move_forward")
	if proximity<.5:
		await turn(PI*.5,-.87,20)
		for j in 17:
			await frames(1)
			proximity=maxf(proximity,game.held_model.near_wall)
	event("Wall")
	await frames(21)
	print("SPRINT ",actor.position.distance_to(origin)," WALL ",proximity,actor.position)
	await turn(0.,-.06,50)
	await frames(36)
	print("MAX WRIST ",max_bend)
	event("End")
	gs.quit_game()

func gaze(point:Vector3,n:int):
	var d:Vector3=actor.head.global_position.direction_to(point)
	await turn(atan2(-d.x,-d.z),asin(d.y),n)
	await frames(10)

func resume():
	if game.desk.visible:game.desk.close_desk()
	actor.look_enabled=false
	await frames(24)

func walk(goal:Vector3):
	var delta:Vector3=goal-actor.position
	await turn(atan2(-delta.x,-delta.z),-.16,32)
	Input.action_press("move_forward")
	for i in 60:
		await frames(1)
		if actor.position.distance_to(goal)<.19:break
	Input.action_release("move_forward")
	await frames(12)
	print("AT ",actor.position)
