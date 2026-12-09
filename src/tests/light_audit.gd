extends Node
## Every light must come from a visible fixture: reports lights without a mesh around them.
const V3 := preload("res://scripts/cases/nc_gen_v3.gd")
func _ready() -> void:
	GameState.calibrated = true
	await get_tree().process_frame
	for map in 4:
		CaseSession.pending_case = V3.generate_new(map, 1, 5150 + map)
		var game: Node = load("res://scenes/case_game.tscn").instantiate()
		get_tree().root.add_child(game)
		while not game._ready_done: await get_tree().create_timer(0.3).timeout
		var meshes := []
		for m in game.level.find_children("*", "MeshInstance3D", true, false):
			if (m as MeshInstance3D).is_visible_in_tree(): meshes.append([(m as MeshInstance3D).global_transform * (m as MeshInstance3D).get_aabb(), m])
		var bare := []
		var total := 0
		for l in game.level.find_children("*", "Light3D", true, false):
			if l is DirectionalLight3D or l.get_parent() is CeilingLight: continue
			total += 1
			var p: Vector3 = (l as Node3D).global_position
			var ok := false
			for a in meshes:
				if (a[0] as AABB).grow(0.45).has_point(p) and (a[0] as AABB).size.length() < 4.0:
					ok = true; break
			if not ok: bare.append("%s e%.2f %s" % [String(l.get_path()).get_slice("/", 4) + "/" + String(l.get_parent().name), (l as Light3D).light_energy, p.snapped(Vector3.ONE*0.1)])
		var tubes := 0
		for t in get_tree().get_nodes_in_group("ceiling_lights"):
			if game.level.is_ancestor_of(t): tubes += 1
		print("MAP %d lights %d tubes %d bare %d" % [map, total, tubes, bare.size()])
		for b in bare: print("   ", b)
		game.queue_free()
		await get_tree().create_timer(0.3).timeout
	get_tree().quit()
