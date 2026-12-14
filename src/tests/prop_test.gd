extends Node
const V3 := preload("res://scripts/cases/nc_gen_v3.gd")
func _ready() -> void:
	GameState.calibrated = true
	await get_tree().process_frame
	for map in [0, 1]:
		CaseSession.pending_case = V3.generate_new(map, 1, 5150 + map)
		var game: Node = load("res://scenes/case_game.tscn").instantiate()
		get_tree().root.add_child(game)
		while not game._ready_done: await get_tree().create_timer(0.3).timeout
		if game._intro.visible: game._intro.hide()
		game.file.intro_seen = true
		game._resume()
		var d: DreadAtmosphere = game.dread
		print("MAP ", map, " props ", d._props.size(), " rects ", game.level.room_rects.size())
		for b in d._props: print("  ", b.get_meta("kind"), " at ", b.global_position.snapped(Vector3.ONE*0.01))
		if d._props.is_empty():
			game.queue_free(); await get_tree().create_timer(0.3).timeout; continue
		var b: RigidBody3D = d._props[-1]
		game.player.global_position = b.global_position + Vector3(5, 0, 0)
		await get_tree().physics_frame
		print("  drop: ", d._drop_prop())
		for i in 8:
			await get_tree().create_timer(0.5).timeout
			print("   t%.1f %s frozen %s v %.2f sleeping %s" % [i*0.5, b.global_position.snapped(Vector3.ONE*0.01), b.freeze, b.linear_velocity.length(), b.sleeping])
		var sp: PhysicsDirectSpaceState3D = game.level.get_world_3d().direct_space_state
		var q := PhysicsShapeQueryParameters3D.new()
		var sh := SphereShape3D.new(); sh.radius = 0.6
		q.shape = sh; q.transform = Transform3D(Basis.IDENTITY, b.global_position); q.collision_mask = 1
		for h in sp.intersect_shape(q, 12): print("   near: ", h.collider.name, " ", h.collider.get_parent().name, " ", (h.collider as Node3D).global_position.snapped(Vector3.ONE*0.01))
		# Fixed FPS can run faster than the mixer. Stop players before removing the map.
		for kind in ["AudioStreamPlayer3D", "AudioStreamPlayer", "AudioStreamPlayer2D"]:
			for player in game.find_children("*", kind, true, false):
				player.stop()
		game.queue_free()
		await get_tree().create_timer(0.3).timeout
	# Let audio callbacks drain after both fixtures have left the tree.
	for frame in 120:
		OS.delay_msec(16)
		await get_tree().process_frame
	GameState.quit_game()
