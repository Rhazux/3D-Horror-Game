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
	if "--fast" in OS.get_cmdline_user_args():
		GameState.gi = false
		GameState.reflections = false
		GameState.high_quality = false
	var menu: Node = load("res://scenes/main_menu.tscn").instantiate()
	get_tree().root.add_child.call_deferred(menu)
	await get_tree().create_timer(9.0).timeout
	await _shot("01_menu")
	menu._open_cases("new")
	await get_tree().create_timer(1.0).timeout
	var cm: CaseMenu = menu._cases
	for lv in 4:
		cm._level = lv
		cm.show_difficulty()
		await _shot("02_obtiznost_%d" % lv)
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
	var known: Array = game.file.known_persons()
	for p: Dictionary in known:
		game.file.hear(p["id"])
	game.file.set_mark(known[0]["id"], "out")
	game.file.set_mark(known[1]["id"], "sus")
	game.file.notes["soupis"] = "Vrátná hlídala jediný vchod – okruh je uzavřený."
	game._open("journal")
	for t in ["spis", "podezreli", "dukazy", "osa", "souvislosti"]:
		game.desk._tab = t
		if t == "souvislosti":
			game.desk._link_a = "soupis"
			game.desk._link_b = "ohledani"
		game.desk._redraw()
		await _shot("05_denik_" + t)
	game.desk.close_desk()
	# koncept protokolu: osoba správně, místo chybně, čas prázdný, spor správně
	var t0: Dictionary = c["truth"]
	game.file.set_draft("who", t0["person"])
	game.file.set_draft("place", "O" if t0["place"] == "S" else "S")
	game.file.set_draft("dispute", t0["dispute"])
	for e: Dictionary in game.file.known_for_solver().slice(0, 5):
		game.file.toggle_support(e["id"])
	game._open("terminal")
	for t in ["lab", "zaver"]:
		game.desk._tab = t
		game.desk._redraw()
		await _shot("07_terminal_" + t)
	game.desk.close_desk()
	game.request_exit()
	await get_tree().create_timer(0.5).timeout
	await _shot("10_odchod")
	game._exit_dialog._set_confirm(true)
	await _shot("10b_odchod_potvrzeni")
	game._exit_dialog._choose("submit")
	await get_tree().create_timer(0.5).timeout
	await _shot("11_vysledek_SPOILER")
	for b in game._result.find_children("*", "Button", true, false):
		if (b as Button).text.begins_with("Rozhodující"):
			(b as Button).pressed.emit()
			break
	await get_tree().create_timer(0.2).timeout
	game._result._scroll.scroll_vertical = 420
	await _shot("11b_vysledek_podklady_SPOILER")
	game.queue_free()
	get_tree().paused = false
	await get_tree().process_frame
	var menu2: Node = load("res://scenes/main_menu.tscn").instantiate()
	get_tree().root.add_child(menu2)
	await get_tree().create_timer(4.0).timeout
	menu2._open_cases("archive")
	await get_tree().create_timer(1.0).timeout
	await _shot("12_archiv")
	var top: Dictionary = CaseSession.archive()[0]
	menu2._cases._show_result(top)
	await get_tree().create_timer(0.5).timeout
	await _shot("13_archiv_vysledek_SPOILER")
	print("DONE")
	get_tree().quit()
	return
	game._open("phone")
	game.desk._person = known[0]["id"]
	game.desk._redraw()
	await _shot("09_vyslech")
	print("DONE")
	get_tree().quit()
