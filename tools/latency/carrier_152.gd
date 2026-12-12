extends Node
## Actual lock and call in an isolated Windows hospital session.
var failed := false
var code:=""
var out:=""
func _ready():
	process_mode=PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):out=a.substr(6)
		if a.begins_with("--solve="):code=a.substr(8)
	go.call_deferred()
func go():
	seed(14450001)
	var gs=get_node("/root/GameState")
	gs.calibrated=true;gs.frame_limit=0;gs.vsync=false;gs.set_preset(2);gs.auto_resolution=false;gs.fullscreen=false;gs.window_resolution=Vector2i(1920,1080);gs.apply_settings()
	var session=load("res://scripts/cases/case_session.gd")
	session.pending_case=load("res://scripts/cases/nc_generator.gd").from_code(code)
	await get_tree().process_frame
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	var game
	while true:
		await get_tree().process_frame
		game=get_tree().current_scene
		if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
	game._intro._take()
	var vp=get_viewport()
	vp.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	get_window().size=Vector2i(1280,720)
	await get_tree().create_timer(1.0).timeout
	game.dread._next_event=999.
	game.dread.storm._next=999.
	game.hud._title_bg.hide()
	game.hud._title.hide()
	game.hud._msg.hide()
	game.player.look_enabled=false
	game.kit.hide()
	# Hospital case doors start unlocked. Re-arm an original lock only in the
	# isolated test, then use its normal interact method and real unlock signal.
	var actor=game.player
	var door=game.level.doors["nurse"]
	door.locked=true
	gs.add_item(door.key_item)
	var goal:Vector3=door.handle_pos()-Vector3.UP*.072
	await face(actor,goal,door.global_basis.z)
	door.interact(actor)
	var closest:=INF
	var peak:=0.
	var grip=game.held_model
	for i in 64:
		await RenderingServer.frame_post_draw
		if grip.rig.kind=="key" and grip.rig.turning_key:
			var tip:Vector3=actor.cam.to_global(grip.rig.hand.transform*grip.rig.tip)
			var gap:=tip.distance_to(goal)
			if gap<closest:
				closest=gap
				save_frame("unlock")
			peak=maxf(peak,grip.rig.wrist_angle)
	print("LOCK mm ",closest*1000.," bend ",peak," open ",door.is_open," returned ",grip.tool)
	if closest>.01 or door.locked or not door.is_open or grip.tool=="key":failed=true
	var answered:=false
	print("CARRIERS PRESENT ", game.level.evidence_nodes.keys())
	for n in game.level.evidence_nodes.values():
		if n.kind!="phone":continue
		await face(actor,n.global_position,n.global_basis.z)
		n.interact(actor)
		for i in 62:
			await RenderingServer.frame_post_draw
			if i==31 and grip.rig.kind=="handset":
				save_frame("answer")
				answered=true
		print("PHONE ",answered," UI ",game.desk.visible," returned ",grip.tool)
		if game.desk.visible:game.desk.close_desk()
		break
	if not answered:failed=true
	for i in 25:await get_tree().process_frame
	print("CARRIERS ",not failed)
	gs.quit_game(1 if failed else 0)

func face(actor,goal:Vector3,side:Vector3):
	actor.position=Vector3(goal.x,.01,goal.z)+side*.54
	actor.velocity=Vector3.ZERO
	actor.reset_physics_interpolation()
	for i in 6:await get_tree().physics_frame
	var dir:Vector3=actor.head.global_position.direction_to(goal)
	actor.rotation.y=atan2(-dir.x,-dir.z)
	actor.head.rotation.x=asin(dir.y)
	for i in 24:await get_tree().process_frame

func save_frame(id:String):
	get_viewport().get_texture().get_image().save_jpg(out+"/"+id+".jpg",.96)
