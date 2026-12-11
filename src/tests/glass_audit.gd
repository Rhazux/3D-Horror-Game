extends Node
const V3 := preload("res://scripts/cases/nc_gen_v3.gd")
func _ready() -> void:
	GameState.calibrated = true
	await get_tree().process_frame
	for map in 4:
		CaseSession.pending_case = V3.generate_new(map, 1, 5150 + map)
		var game: Node = load("res://scenes/case_game.tscn").instantiate()
		get_tree().root.add_child(game)
		while not game._ready_done: await get_tree().create_timer(0.3).timeout
		var g := Mats.glass()
		var n := 0
		var sizes := []
		for m in game.level.find_children("*", "MeshInstance3D", true, false):
			var mi := m as MeshInstance3D
			var hit := mi.material_override == g
			if not hit and mi.mesh:
				for s in mi.mesh.get_surface_count():
					if mi.get_active_material(s) == g: hit = true
			if hit:
				n += 1
				var a: AABB = mi.global_transform * mi.get_aabb()
				if sizes.size() < 6: sizes.append(a.size.snapped(Vector3.ONE*0.01))
		print("MAP %d glass meshes %d  windows listed %d  sample %s" % [map, n, game.level.window_positions.size(), sizes])
		game.queue_free()
		await get_tree().create_timer(0.3).timeout
	GameState.quit_game()
