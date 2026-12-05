extends Node
## Snímky rozhraní nového režimu z reálné hry: volba obtížnosti, převzetí spisu,
## vstup do nemocnice, zápisník, laboratoř, výslech, závěr.
## godot --path src res://tests/case_ui_shots.tscn -- --out=/tmp/ui
const G := preload("res://scripts/cases/case_generator.gd")
var out := "/tmp/ui"


func _shot(name: String) -> void:
	for k in 6:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, name])
	print("shot ", name)


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
	DirAccess.make_dir_recursive_absolute(out)
	GameState.calibrated = true
	var menu: Node = load("res://scenes/main_menu.tscn").instantiate()
	get_tree().root.add_child.call_deferred(menu)
	await get_tree().create_timer(9.0).timeout
	await _shot("01_menu")
	menu._open_cases("new")
	await get_tree().create_timer(1.0).timeout
	await _shot("02_obtiznost")
	var cm: CaseMenu = menu._cases
	cm._level = 1
	cm.show_difficulty()
	cm._confirm_level()
	await get_tree().create_timer(1.0).timeout
	await _shot("03_prevzeti_spisu")
	var c: Dictionary = CaseMenu.prepared
	menu.queue_free()
	await get_tree().process_frame
	CaseSession.pending_case = c
	var game: Node = load("res://scenes/case_game.tscn").instantiate()
	get_tree().root.add_child(game)
	while not game._ready_done:
		await get_tree().create_timer(0.3).timeout
	await get_tree().create_timer(3.0).timeout
	await _shot("04_vstup")
	# sebrat všechny stopy (rychle, bez chůze) a otevřít zápisník
	for e: Dictionary in c["evidence"]:
		if not e["kind"] in ["terminal", "phone"]:
			game.file.collect(e["id"], e["room"], 0.0)
	for e: Dictionary in c["evidence"]:
		if e["kind"] == "sample":
			game.file.lab_compare(e["id"], (c["persons"][0] as Dictionary)["id"])
	game._open("journal", "soupis")
	await get_tree().create_timer(0.6).timeout
	await _shot("05_zapisnik_stopa")
	game.desk._tab = "osa"
	game.desk._redraw()
	await _shot("06_casova_osa")
	game.desk.close_desk()
	game._open("terminal")
	game.desk._tab = "lab"
	game.desk._redraw()
	await _shot("07_laborator")
	game.desk._tab = "zaver"
	game.desk._redraw()
	await _shot("08_zaver")
	game.desk.close_desk()
	game._open("phone")
	var known: Array = game.file.known_persons()
	game.desk._person = known[0]["id"]
	game.file.hear(known[0]["id"])
	game.desk._redraw()
	await _shot("09_vyslech")
	print("DONE")
	get_tree().quit()
