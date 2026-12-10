extends Node
## Shared atmosphere on all four addresses: dimmed and faulty lights, every sound kind
## finds a believable source, story echoes stay on public facts. -- --out=DIR
const V3 := preload("res://scripts/cases/nc_gen_v3.gd")
var out := "/tmp/dread"
var errors := PackedStringArray()

func _shot(name: String) -> void:
	if DisplayServer.get_name() == "headless": return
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
	var maps := [0, 1, 2, 3]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--no="): for x in a.substr(5).split(","): StormWindows.parts[x] = false
		if a.begins_with("--maps="): maps = Array(a.substr(7).split(",")).map(func(x): return int(x))
	for map in maps:
		var c: Dictionary = V3.generate_new(map, [0, 1, 2, 3][map], 5150 + map)
		CaseSession.pending_case = c
		var game: Node = load("res://scenes/case_game.tscn").instantiate()
		get_tree().root.add_child(game)
		while not game._ready_done: await get_tree().create_timer(0.3).timeout
		await get_tree().create_timer(2.0).timeout
		if game._intro.visible: game._intro.hide()
		game.file.intro_seen = true
		game._resume()
		var d: DreadAtmosphere = game.dread
		var had_props: bool = not d._props.is_empty()
		var dead := 0
		var lights := 0
		for l in game.level.find_children("*", "OmniLight3D", true, false):
			lights += 1
			if not (l as Light3D).visible: dead += 1
		var kinds := {}
		for k in ["pipes", "creak", "light", "metal", "fall_far", "door", "steps", "whisper", "prop", "scare", "echo"]:
			# stand somewhere central so rooms and doors lie at a distance
			for attempt in 6:
				if k=="scare":
					# The event requires a real, already-open, unlocked passage.
					for candidate in d._door_points(4.1,8.0):
						if candidate is HingedDoor and not candidate.locked and not candidate.interact_override.is_valid() and candidate.width<=1.45:
							candidate.restore_open()
							break
				d._whisper_rest = 0.0
				if await d._play(k):
					kinds[k] = true
					if k=="scare":
						await get_tree().create_timer(.34).timeout
						var landed:=false
						for candidate in d._door_points(4.1,8.0):
							if candidate is HingedDoor and candidate.has_meta("last_atmosphere_latch"):
								landed=not candidate.is_open and absf(candidate._pivot.rotation.y)<.0001 and not candidate.locked
						if not landed: errors.append("map %d: missing latch impact" % map)
					if k == "prop":
						await get_tree().create_timer(3.0).timeout
						var fallen := 0
						for b in game.level.find_children("*", "RigidBody3D", true, false):
							if not b.has_meta("kind"): continue
							print("   BODY ",b.get_meta("kind")," y ",b.global_position.y," hit ",b.get_meta("impacts",0)," frozen ",b.freeze)
							if b.global_position.y < 0.3 and b.has_meta("impacts"): fallen += 1
						print("   prop fell: ", fallen)
						if fallen==0: errors.append("map %d: no prop settled on the floor after impact" % map)
					break
				var rects: Dictionary = game.level.room_rects
				var keys := rects.keys()
				var r: Rect2 = rects[keys[attempt % keys.size()]]
				game.player.global_position = Vector3(r.get_center().x, game.player.global_position.y, r.get_center().y)
				await get_tree().physics_frame
			await get_tree().create_timer(0.2).timeout
		print("MAP %d %s  lights %s  windows %d  props left %d  kinds %s  echoes %s" % [map, c.code, d.light_states(), d.storm.windows.size(), d._props.size(), kinds.keys(), d._echoes_done.keys()])
		if d.light_states().dark_rooms > 0: errors.append("map %d: a room without any working light" % map)
		if d.storm.windows.is_empty(): errors.append("map %d: no windows for the storm" % map)
		if c.pavilion == "hudba":
			var arches := d.storm.windows.filter(func(win): return win.has("glazing"))
			if arches.size() != 10: errors.append("chapel: expected 10 paired lancets, got %d" % arches.size())
		d.storm.strike(1.0)
		await get_tree().create_timer(0.08).timeout
		await _shot("map%d_lightning" % map)
		await get_tree().create_timer(2.5).timeout
		for k in ["pipes", "creak", "door", "steps", "whisper", "metal", "scare", "prop"]:
			if not kinds.has(k) and (k != "prop" or had_props): errors.append("map %d: no source for %s" % [map, k])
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
	GameState.quit_game(0 if errors.is_empty() else 1)
