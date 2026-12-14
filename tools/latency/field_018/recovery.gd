extends Node

func _ready() -> void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	run.call_deferred()

func run() -> void:
	var gs=get_node("/root/GameState")
	if not OS.get_cmdline_user_args().has("--safe-video") or DataDir.is_default():
		get_tree().quit(4)
		return
	for i in 300:await get_tree().process_frame
	if not gs.safe_video or gs.fullscreen or not get_tree().current_scene.get("world"):
		get_tree().quit(5)
		return
	print("ISOLATED RECOVERY PASS ",gs.safe_video," ",gs.window_resolution)
	gs.quit_game()
