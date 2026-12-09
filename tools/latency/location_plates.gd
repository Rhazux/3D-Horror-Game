extends Node

func _ready() -> void:
	run.call_deferred()

func frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var gs = get_node("/root/GameState")
	gs.calibrated = true
	gs.fullscreen = false
	gs.auto_resolution = false
	gs.window_resolution = Vector2i(1600,900)
	gs.set_preset(2)
	gs.apply_settings()
	get_window().size = Vector2i(1600,900)
	var game
	for i in 2000:
		await frames(1)
		game = get_tree().current_scene
		if game and game.has_method("_on_intro_taken") and game._ready_done and game._intro.visible and not game._intro._locked:
			break
	if not game or not game.has_method("_on_intro_taken"):
		get_tree().quit(4)
		return
	game._intro._take()
	await frames(90)
	var actor = game.player
	var id: String = game.file.c.pavilion
	var aim := Vector3(5.9,1.52,1.9)
	var at := Vector3(8.7,.0,11.9)
	if id != "prijem":
		var hall = game.level.public_hall
		at = hall.to_global(Vector3(.1,0,hall.depth-2.42))
		aim = hall.to_global(Vector3(-.66,1.66,3.8))
	if id == "zasobovani" and "--sorting-cards" in args:
		var hall = game.level.public_hall
		at = hall.to_global(Vector3(-3.9,0,10.05))
		aim = hall.to_global(Vector3(-hall.width*.5+.52,1.52,7.50))
	actor.teleport(Transform3D(Basis.IDENTITY,at))
	await frames(8)
	var dir: Vector3 = (aim-actor.head.global_position).normalized()
	actor.rotation.y = atan2(-dir.x,-dir.z)
	actor.head.rotation.x = asin(dir.y)
	actor.set_flashlight(true)
	game.hud.hide()
	await frames(32)
	await RenderingServer.frame_post_draw
	var pic := get_viewport().get_texture().get_image()
	var err := pic.save_jpg(args[0].path_join(id+".jpg"),.96)
	print("LOCATION PLATE ",id," ",pic.get_size()," ",err)
	gs.quit_game()
