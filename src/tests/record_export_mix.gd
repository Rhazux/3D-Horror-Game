extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var folder := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--audio-out="): folder = arg.trim_prefix("--audio-out=")
	if folder.is_empty(): quit(2); return
	DirAccess.make_dir_recursive_absolute(folder)
	var gs = root.get_node("GameState")
	gs.calibrated = true
	var ng = load("res://scripts/cases/nc_generator.gd")
	var session = load("res://scripts/cases/case_session.gd")
	var mix := AudioEffectRecord.new()
	mix.format = AudioStreamWAV.FORMAT_16_BITS
	var master := AudioServer.get_bus_index("Master")
	AudioServer.add_bus_effect(master,mix)
	print("DRIVER ",AudioServer.get_driver_name()," rate ",AudioServer.get_mix_rate())
	for spec in [["N122-AAAA4-A","admissions_clock"],["N222-AAAAB-A","exchange_fan"],["N322-AAABE-A","stores_vent"],["N422-AAABD-A","chapel_air"]]:
		var data: Dictionary = ng.from_code(spec[0])
		session.pending_case = data
		var game = load("res://scenes/case_game.tscn").instantiate()
		root.add_child(game)
		while not game._intro or not game._intro.visible or not game._ready_done: await process_frame
		while game._intro._locked: await process_frame
		game._intro._take()
		var emitter: AudioStreamPlayer3D
		for source: AudioStreamPlayer3D in game.level.find_children("*","AudioStreamPlayer3D",true,false):
			if source.stream and source.stream.resource_path.contains(spec[1]): emitter = source; break
		if not emitter: quit(3); return
		var role: String = game.level.role_at(emitter.global_position)
		var door: Vector3 = game.level.room_doors[role][0]
		var rect: Rect2 = game.level.room_rects[role]
		var centre := Vector3(rect.get_center().x,0.02,rect.get_center().y)
		door.y = 0.02
		var inside := (centre-door).normalized()
		var elapsed := 0.0
		var crossings := 0
		var prev := emitter.get_playback_position()
		mix.set_recording_active(true)
		while elapsed < 13.0:
			await process_frame
			elapsed += root.get_process_delta_time()
			var route := clampf(elapsed / 2.0,0,1) if elapsed < 10.5 else clampf((13.0-elapsed)/2.5,0,1)
			game.player.global_position = door + inside * lerpf(-1.3,1.8,route)
			var current := emitter.get_playback_position()
			if current+0.20 < prev: crossings += 1
			prev=current
		mix.set_recording_active(false)
		var sample := mix.get_recording()
		var status := sample.save_to_wav(folder.path_join(spec[1]+".wav"))
		print("ROOM ", spec[1], " length ",sample.get_length()," observed_wraps ",crossings," file_status ",status)
		if status != OK or crossings < 1: quit(4); return
		if spec[0] == "N322-AAABE-A":
			for ev: Dictionary in data.evidence:
				if ev.has("recording"): game.file.collect(ev.id,ev.room,1.0)
			var deck = game._player_ui
			deck.upgraded = true
			deck.open_player()
			var recordings: Array = deck.recordings()
			var pair_count := 0
			for ev: Dictionary in recordings:
				for event: Dictionary in ev.recording.events:
					if not event.get("common",false): continue
					deck._load_deck(0,ev.id)
					var d: Dictionary = deck._decks[0]
					d.a=float(event.t)-0.25
					d.b=float(event.t)+1.2
					d.t=d.a
					d.loop=true
					d.playing=true
					mix.set_recording_active(true)
					await create_timer(3.65).timeout
					mix.set_recording_active(false)
					mix.get_recording().save_to_wav(folder.path_join("deck-"+str(pair_count)+".wav"))
					print("A-B ",ev.id," ", d.ui.sound.text)
					d.playing=false
					pair_count+=1
			if pair_count != 2: quit(5); return
			deck.close_player()
		game.queue_free()
		await process_frame
		paused = false
	AudioServer.remove_bus_effect(master,AudioServer.get_bus_effect_count(master)-1)
	print("MIX CAPTURE PASS")
	quit()
