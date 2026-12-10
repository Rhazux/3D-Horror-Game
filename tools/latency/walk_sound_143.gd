extends Node
var gs
var game
var code := ""
var heard := []
var failures := []
var measuring := false
func _ready():
	process_mode = PROCESS_MODE_ALWAYS
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--solve="): code=arg.substr(8)
	run.call_deferred()
func added(n):
	if measuring and n is AudioStreamPlayer and n.stream:
		var sound = n.stream.resource_path.get_file()
		if sound.begins_with("foley_"):
			var surf = game.player._surface()
			var family = game.player.step_family(surf)
			print("STRIKE ",sound," floor ",surf," gain ",n.volume_db)
			if not sound.begins_with("foley_"+family): failures.append("surface mismatch")
			if not heard.is_empty() and heard.back()==sound: failures.append("repeat")
			heard.append(sound)
func run():
	gs=get_node("/root/GameState")
	gs.calibrated=true
	var session=load("res://scripts/cases/case_session.gd")
	session.pending_case=load("res://scripts/cases/nc_generator.gd").from_code(code)
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	while true:
		await get_tree().process_frame
		game=get_tree().current_scene
		if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
	game._intro._take()
	game.dread._next_event=500.0
	await get_tree().create_timer(.5).timeout
	var counts={}
	for body in game.level.find_children("*","StaticBody3D",true,false):
		if body.has_meta("surface"):
			var key=body.get_meta("surface")
			counts[key]=counts.get(key,0)+1
			if body.has_meta("runner"):
				for x in [-.7,-.5,0,.5,.7]:
					var point=body.to_global(Vector3(x,.08,0))
					var material=game.player.floor_surface(body,point)
					print("RUNNER ",x," ",material)
					if material!=("wood" if abs(x)>.585 else "carpet"): failures.append("runner")
	print("SURFACES ",code," ",counts)
	gs.child_entered_tree.connect(added)
	measuring=true
	var start=game.player.global_position
	for input in ["move_forward","move_back","move_left","move_right"]:
		Input.action_press(input)
		for frame in 62: await get_tree().physics_frame
		Input.action_release(input)
		for frame in 12: await get_tree().physics_frame
	measuring=false
	if heard.size()<2: failures.append("no footfalls")
	print("WALK ",heard.size()," failures ",failures)
	gs.quit_game(0 if failures.is_empty() else 1)
