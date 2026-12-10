extends Node
func _ready() -> void:
	GameState.calibrated = true
	await get_tree().process_frame
	CaseSession.pending_case = preload("res://scripts/cases/nc_generator.gd").from_code("N423-AEEZE-A")
	var game: Node = load("res://scenes/case_game.tscn").instantiate()
	get_tree().root.add_child(game)
	while not game._ready_done: await get_tree().create_timer(0.3).timeout
	await get_tree().create_timer(2.0).timeout
	if game._intro.visible: game._intro._take()
	await get_tree().create_timer(1.0).timeout
	var d = game.dread
	d._next_event = 1e9
	d.storm._next = 1e9
	var win := {}
	for w: Dictionary in d.storm.windows:
		if float(w.bottom) > 0.5 and d.storm._inside((w.centre as Vector3) - (w.outward as Vector3) * 2.4):
			win = w; break
	var c: Vector3 = win.centre
	var o: Vector3 = win.outward
	var side := o.cross(Vector3.UP)
	game.player.teleport(Transform3D(Basis.IDENTITY, c - o * 0.9 + side * 1.1 - Vector3(0, c.y - 0.05, 0)))
	await get_tree().physics_frame
	var tgt: Vector3 = c - o * 5.0 - side * 0.6
	game.player.look_at(Vector3(tgt.x, game.player.global_position.y, tgt.z), Vector3.UP)
	game.player.head.rotation.x = -0.12
	game.player.set_flashlight(false)
	for mode in ["off", "shadow"]:
		if mode == "shadow":
			d.storm.strike(1.0, win)
			await get_tree().create_timer(0.03).timeout
		for i in 2: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/tmp/bolt_%s.png" % mode)
		print("shot ", mode)
	print("moon ", game.level.moon.light_energy, " env amb ", game.level.env.ambient_light_energy)
	get_tree().quit()
