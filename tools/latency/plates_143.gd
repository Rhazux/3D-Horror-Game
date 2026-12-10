extends Node
var gs
var game
var code := ""
func _ready():
	process_mode = PROCESS_MODE_ALWAYS
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--solve="): code=arg.substr(8)
	run.call_deferred()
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
	var checked := 0
	var blocked := 0
	var projection := 0
	var level=game.level
	var space=level.get_world_3d().direct_space_state
	for label in level.find_children("*","Label3D",true,false):
		if label.get_parent().get_parent()!=level or label.font_size!=52: continue
		var origin=label.global_position
		var norm=label.global_basis.z
		var x=label.global_basis.x
		var point=Vector3.ZERO
		var nearest=99.
		for record in level._door_record:
			var dist=origin.distance_to(record[0]+Vector3.UP*1.55)
			if dist<nearest:
				point=record[0]+Vector3.UP*1.55
				nearest=dist
		if nearest>1.25: continue
		var eye=point+norm*1.8+Vector3.UP*.08
		var count=0
		for offset in [-.275,0.,.275]:
			var target=origin+x*offset
			var q=PhysicsRayQueryParameters3D.create(eye,target,1)
			q.exclude=[game.player.get_rid()]
			var hit=space.intersect_ray(q)
			if not hit.is_empty() and hit.position.distance_to(target)>.025: count+=1
		checked+=1
		if count: blocked+=1
		if label.text.contains("PROJECTION"):projection+=count
		if count or label.text.contains("PROJECTION"):print("PLATE ",label.text," blocked ",count," from ",level.room_name_at(eye)," point ",origin)
	print("RESULT ",code," plates ",checked," blocked ",blocked," booth rays blocked ",projection)
	gs.quit_game(0 if checked>0 else 1)
