extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var gs = root.get_node("GameState")
	gs.calibrated = true
	var generator = load("res://scripts/cases/nc_generator.gd")
	var session = load("res://scripts/cases/case_session.gd")
	change_scene_to_file("res://scenes/main_menu.tscn")
	for cycle in 4:
		while not current_scene or not current_scene.get("_music"): await process_frame
		await create_timer(2.0).timeout
		var active := []
		for player in root.find_children("*","AudioStreamPlayer",true,false)+root.find_children("*","AudioStreamPlayer3D",true,false):
			if player.playing and player.stream: active.append([player.stream.get_class(),player.stream.resource_path])
		print("MENU_AUDIO ",cycle," active ",active.size()," audio_nodes ",root.find_children("*","AudioStreamPlayer",true,false).size()+root.find_children("*","AudioStreamPlayer3D",true,false).size()," resources ",Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))
		if cycle == 3:
			for b: Button in current_scene.find_children("*","Button",true,false):
				if b.text == tr("menu.quit"):
					print("QUIT BUTTON ",b.text)
					b.pressed.emit()
					return
			quit(3)
			return
		session.pending_case = generator.from_code("N222-AAAAB-A")
		gs.change_scene("res://scenes/case_game.tscn")
		while not current_scene or not current_scene.get("_intro") or not current_scene._intro.visible: await process_frame
		while current_scene._intro._locked: await process_frame
		current_scene._intro._take()
		await create_timer(0.3).timeout
		current_scene._shelve()
		while current_scene and current_scene.get("_intro"): await process_frame
