extends Node
## Shared atmosphere on all four addresses: dimmed and faulty lights, every sound kind
## finds a believable source, story echoes stay on public facts. -- --out=DIR
const V3 := preload("res://scripts/cases/nc_gen_v3.gd")
var out := "/tmp/dread"
var errors := PackedStringArray()

func _shot(name: String) -> void:
	for k in 8: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, name])

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
	DirAccess.make_dir_recursive_absolute(out)
	GameState.calibrated = true
	GameState.horror = 1
	await get_tree().process_frame
	for map in 4:
		var c: Dictionary = V3.generate_new(map, [0, 1, 2, 3][map], 5150 + map)
		CaseSession.pending_case = c
		var game: Node = load("res://scenes/case_game.tscn").instantiate()
		get_tree().root.add_child(game)
		while not game._ready_done: await get_tree().create_timer(0.3).timeout
		await get_tree().create_timer(1.0).timeout
		if game._intro.visible: game._intro.hide()
		game.file.intro_seen = true
		game._resume()
		var d: DreadAtmosphere = game.dread
		var dead := 0
		var lights := 0
		for l in game.level.find_children("*", "OmniLight3D", true, false):
			lights += 1
			if not (l as Light3D).visible: dead += 1
		var kinds := {}
		for k in ["pipes", "creak", "light", "door", "steps", "whisper", "echo"]:
			# stand somewhere central so rooms and doors lie at a distance
			for attempt in 6:
				d._whisper_rest = 0.0
				if d._play(k):
					kinds[k] = true
					break
				var rects: Dictionary = game.level.room_rects
				var keys := rects.keys()
				var r: Rect2 = rects[keys[attempt % keys.size()]]
				game.player.global_position = Vector3(r.get_center().x, game.player.global_position.y, r.get_center().y)
				await get_tree().physics_frame
			await get_tree().create_timer(0.2).timeout
		print("MAP %d %s  lights %d (off %d)  faulty %d  kinds %s  echoes %s" % [map, c.code, lights, dead, d._faulty.size(), kinds.keys(), d._echoes_done.keys()])
		for k in ["pipes", "creak", "door", "steps", "whisper"]:
			if not kinds.has(k): errors.append("map %d: no source for %s" % [map, k])
		if d._faulty.is_empty(): errors.append("map %d: no faulty lights" % map)
		# paused: nothing new may start
		get_tree().paused = true
		var before: int = d.played.size()
		d._next_event = 0.0
		d._silence = 0.0
		await get_tree().create_timer(0.5).timeout
		get_tree().paused = false
		if d.played.size() != before: errors.append("map %d: event while paused" % map)
		game.player.teleport(game.level.spawn)
		await get_tree().create_timer(0.5).timeout
		await _shot("map%d_spawn" % map)
		game.queue_free()
		await get_tree().create_timer(0.5).timeout
	print("ERRORS: ", errors if not errors.is_empty() else "none")
	print("PASS" if errors.is_empty() else "FAIL")
	get_tree().quit(0 if errors.is_empty() else 1)
