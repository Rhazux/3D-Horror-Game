## Exercise the same close callback as a window exit with a pending shutter.
## Only run in an empty scratch profile. No input is sent to any other window.
extends Node

func _ready() -> void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	run.call_deferred()

func run() -> void:
	var root: String=""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--data-dir="):root=arg.trim_prefix("--data-dir=")
	if root.is_empty() or FileAccess.file_exists(root.path_join("case_save.json")):
		get_tree().quit(4)
		return
	var gs=get_node("/root/GameState")
	gs.calibrated=true
	gs.set_preset(2)
	gs.auto_resolution=false
	gs.vsync=false
	gs.frame_limit=0
	gs.window_resolution=Vector2i(1920,1080)
	gs.apply_settings()
	var session=load("res://scripts/cases/case_session.gd")
	session.pending_case=load("res://scripts/cases/nc_generator.gd").from_code("N114-AFUXB-A")
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	var game
	while true:
		await get_tree().process_frame
		game=get_tree().current_scene
		if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
	game._intro._take()
	await get_tree().create_timer(.9).timeout
	var count=game.file.field_photos.size()
	await RenderingServer.frame_post_draw
	game.store_photo("")
	if game._photo_thread==null or not game.file.intro_seen:
		get_tree().quit(5)
		return
	print("PENDING alive ",game._photo_thread.is_alive())
	game.notification(NOTIFICATION_WM_CLOSE_REQUEST)
	await get_tree().process_frame
	if game._photo_thread!=null or game.file.field_photos.size()!=count+1:
		get_tree().quit(6)
		return
	var last=game.file.field_photos.back()
	var saved=FileAccess.get_file_as_string(root.path_join("case_save.json"))
	var shot=Image.load_from_file(root.path_join("field_photos").path_join(last.file))
	if shot==null or shot.is_empty() or saved.count(last.file)!=1:
		get_tree().quit(7)
		return
	print("PHOTO CLOSE PASS ",shot.get_size()," stored once")
	gs.quit_game()
