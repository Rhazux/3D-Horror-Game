extends Node
## External photo check only. Fixed viewpoints are not player investigations.
## Run on N213-CLMUB-A or N313-K6DSZ-A with --out and --solve on a QA profile.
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
	gs.set_preset(2)
	gs.auto_resolution=false
	gs.vsync=false
	gs.frame_limit=20
	gs.fullscreen=false
	gs.window_resolution=Vector2i(1600,900)
	gs.apply_settings()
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
	var folder:=""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):folder=arg.substr(6)
	var postal=code.begins_with("N3")
	var level=game.level
	for label in level.find_children("*","Label3D",true,false):
		if label.get_parent().get_parent()!=level or label.font_size!=52:continue
		if postal:
			if not (label.text.contains("LOADING") or label.text.contains("TOOL")):continue
		elif not label.text.contains("PROJECTION"):continue
		var origin=label.global_position
		var norm=label.global_basis.z
		var point=Vector3.ZERO
		var nearest=99.
		for record in level._door_record:
			var dist=origin.distance_to(record[0]+Vector3.UP*1.55)
			if dist<nearest:
				point=record[0]+Vector3.UP*1.55
				nearest=dist
		var eye=point+norm*1.8
		if not level.room_name_at(eye).to_lower().contains("reception" if postal else "manager"):continue
		var actor=game.player
		actor.set_controls(false)
		actor.head.rotation.x=0
		actor.set_flashlight(true)
		var offsets=[0.,.42] if postal else [0.,.42,.7]
		for offset in offsets:
			var target=point+norm*(3.4 if postal else 2.22)+Vector3.BACK*offset
			target.y=.01
			var aim=Vector3(point.x,target.y,point.z-(1.14 if not postal and offset<.6 else 0.))
			actor.teleport(Transform3D(Basis.looking_at(aim-target),target))
			for j in 30:await get_tree().process_frame
			await RenderingServer.frame_post_draw
			print("GAIN ",actor._flash_k," SIGNS ",(actor.get("sign_centers").size() if actor.get("sign_centers")!=null else 0)," VIEW ",actor.cam.global_position," plate ",origin)
			get_viewport().get_texture().get_image().save_jpg(folder.path_join((label.text.left(4) if postal else "booth")+str(roundi(offset*100))+".jpg"),.95)
		if not postal:break
	gs.quit_game()
