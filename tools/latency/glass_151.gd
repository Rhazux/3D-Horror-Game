extends Node
## Regression for the sealed records-office window in N113-AAAD8-A.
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
	await get_tree().physics_frame
	await get_tree().physics_frame
	var space = game.level.get_world_3d().direct_space_state
	var checks := 0
	for n in game.level.find_children("*","StaticBody3D",true,false):
		if not n.has_meta("sealed_pane"):continue
		for side in [-1,1]:
			var offset = n.global_basis.z * .19 * side
			var contact = space.intersect_ray(PhysicsRayQueryParameters3D.create(n.global_position+offset,n.global_position-offset,3))
			if contact.get("collider") == n:checks += 1
			else:
				print("FAIL glass at ", n.global_position, " direction ", side)
				failed=true
	print("PANE RAYS ", checks)
	# Eleven external windows and the partition between the two rooms.
	if checks != 24:failed=true
	var paper = game.level.evidence_nodes["evidence_log"]
	var end = paper.global_position + Vector3.UP*.026
	var start := Vector3(13.45,1.62,2.65)
	for origin in [start,end+Vector3.UP*.5]:
		var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(origin,end-Vector3.UP*.03,3))
		var block=hit.get("collider")
		var pane=block != null and block.has_meta("sealed_pane")
		print("RECORD ",end," from ",origin," pane ",pane," target ",block==paper," at ",hit.get("position"))
		if (origin == start and not pane) or (origin != start and block != paper):failed=true
	print("GLASS COMPLETE errors ",int(failed))
	gs.quit_game(1 if failed else 0)
