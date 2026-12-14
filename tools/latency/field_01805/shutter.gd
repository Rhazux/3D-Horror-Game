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
	if root.is_empty() or not root.is_absolute_path() or not FileAccess.file_exists(root.path_join("allow-disposable-profile")):
		get_tree().quit(4)
		return
	if FileAccess.file_exists(root.path_join("case_save.json")) or FileAccess.file_exists(root.path_join("case_save.json.prev")):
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
	if OS.get_cmdline_user_args().has("saves"):
		var slot := root.path_join("case_save.json")
		for i in 12:
			game.file.notes["test"] = str(i)
			game._save_in_background()
			game.file.notes["test"] = "changed"
		game._join_save()
		var latest = JSON.parse_string(FileAccess.get_file_as_string(slot))
		var backup = JSON.parse_string(FileAccess.get_file_as_string(slot + ".prev"))
		if latest.notes.test != "11" or backup.notes.test != "10":
			get_tree().quit(12)
			return
		var restore_script = load("res://scripts/cases/case_file.gd")
		var out := FileAccess.open(slot,FileAccess.WRITE)
		out.store_string("{")
		out.close()
		if restore_script.load_save().notes.test != "10":
			get_tree().quit(13)
			return
		game.file.notes["test"] = "recovered"
		if not game._autosave() or restore_script.load_save().notes.test != "recovered":
			get_tree().quit(14)
			return
		print("GENERATION PASS 12 isolated saves + restore + recovery")
		gs.quit_game()
		return
	var closing := OS.get_cmdline_user_args().has("close")
	var leaving := OS.get_cmdline_user_args().has("leave")
	get_tree().auto_accept_quit = true
	await RenderingServer.frame_post_draw
	game.store_photo("camera_qa" if OS.get_cmdline_user_args().has("linked") else "")
	if game._readback == null or get_tree().auto_accept_quit:
		get_tree().quit(5)
		return
	print("PHOTO PENDING close=", closing, " leave=", leaving)
	if OS.get_cmdline_user_args().has("menu"):
		get_tree().paused = true
		game.pause._leave("")
		return
	if closing:
		game.notification(NOTIFICATION_WM_CLOSE_REQUEST)
		return
	# Reference readback only in this fidelity test, never in the benchmark.
	var expected := get_viewport().get_texture().get_image().save_jpg_to_buffer(.94)
	if leaving:
		get_tree().paused = true
		if not await game._save_before_leave():
			get_tree().quit(8)
			return
		get_tree().paused = false
	else:
		while not game._pending_photo.is_empty():
			await get_tree().process_frame
	if game._photo_thread != null or not get_tree().auto_accept_quit or game.file.field_photos.size()!=count+1:
		get_tree().quit(6)
		return
	var last=game.file.field_photos.back()
	var saved=FileAccess.get_file_as_string(root.path_join("case_save.json"))
	var path := root.path_join("field_photos").path_join(last.file)
	var shot=Image.load_from_file(path)
	var identical := expected == FileAccess.get_file_as_bytes(path)
	print("PHOTO VALIDATE async=",game._last_photo_async," same_frame_jpeg=",identical," stored=",saved.count(last.file))
	if OS.get_cmdline_user_args().has("linked") and last.id != "camera_qa":
		get_tree().quit(16)
		return
	if shot==null or shot.get_size()!=Vector2i(1920,1080) or saved.count(last.file)!=1 or not identical or not game._last_photo_async:
		get_tree().quit(7)
		return
	print("PHOTO PASS ",shot.get_size()," stored once")
	gs.quit_game()
