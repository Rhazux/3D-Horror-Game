extends Node
## Nové spisy (kódy N) v běžící scéně – přímá volání (bez chůze):
##  úvodní desky až po vstupu, sběr všech stop, deník (podezřelí 8/20: filtr, skupiny,
##  porovnání, připnutí, vrácení vyškrtnutých, poloha seznamu), laboratoř (zpracovat,
##  porovnat, otevřít oba podklady), časová osa s hypotézou, přehrávač, uložení a načtení,
##  protokol podle schématu, odevzdání u dveří, výsledek a kariéra (bez dvojí odměny).
## godot --headless --fixed-fps 60 --path src res://tests/nc_ui_test.tscn

const CaseFileScript := preload("res://scripts/cases/case_file.gd")
const NG := preload("res://scripts/cases/nc_generator.gd")

var game: Node
var fails: Array[String] = []
var lines: Array[String] = []


func _say(t: String) -> void:
	print(t)
	lines.append(t)


func _fail(t: String) -> void:
	fails.append(t)
	_say("  CHYBA: " + t)


func _ready() -> void:
	CaseSession.archive_path = "user://test_nc_archive.json"
	Career.path = "user://test_nc_profile.json"
	for p: String in [CaseSession.archive_path, Career.path, Career.path + ".bak", Career.path + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	CaseFileScript.clear_save()
	var codes: Array = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--codes="):
			codes = Array(a.substr(8).split(","))
	if codes.is_empty():
		codes = [String(NG.generate_new(0, 1, 11, {}, [])["code"]), String(NG.generate_new(3, 3, 7, {}, [])["code"])]
	for code: String in codes:
		await _run(code)
	_say("")
	_say("NC UI: " + ("PASS" if fails.is_empty() else "FAIL (%d)" % fails.size()))
	var fa := FileAccess.open("user://nc_ui_report.txt", FileAccess.WRITE)
	if fa:
		fa.store_string("\n".join(lines))
	get_tree().quit(0 if fails.is_empty() else 1)


func _run(code: String) -> void:
	var c: Dictionary = NG.from_code(code)
	_say("== %s · %s · %s · %d osob · mechanismus %s" % [code, c["pav_name"], c["layout_name"], (c["persons"] as Array).size(), c["variant"]])
	await _start(c)
	var f = game.file
	var wi := 0.0
	while not game._intro.visible and wi < 5.0:
		await get_tree().create_timer(0.1, true, false, true).timeout
		wi += 0.1
	# 1) úvodní desky až po vstupu do 3D
	if not game._intro.visible:
		_fail("úvodní spis se po vstupu neotevřel")
	if not get_tree().paused:
		_fail("úvodní spis nepozastavil hru")
	await get_tree().create_timer(0.5, true, false, true).timeout
	game._intro._take()
	await get_tree().process_frame
	if game._intro.visible or get_tree().paused:
		_fail("Převzít spis nevrátil ovládání")
	if not f.intro_seen:
		_fail("intro_seen se nezapsal")
	# 2) všechny stopy existují ve světě a dají se vzít
	var missing := 0
	for e: Dictionary in c["evidence"]:
		if e["kind"] == "intro":
			continue
		if not game.level.evidence_nodes.has(e["id"]):
			missing += 1
			_fail("stopa %s (%s) není ve světě" % [e["id"], e.get("spot_label", e["room"])])
	_say("  stopy ve světě: %d (chybí %d)" % [game.level.evidence_nodes.size(), missing])
	for e: Dictionary in c["evidence"]:
		if not game.level.evidence_nodes.has(e["id"]):
			continue
		_close_uis()
		await get_tree().process_frame
		game._on_used(e["id"])
		await get_tree().process_frame
	_close_uis()
	var notfound: Array = (c["evidence"] as Array).filter(func(e: Dictionary) -> bool: return not e["kind"] in ["terminal", "phone", "intro"] and not f.has(e["id"]))
	if not notfound.is_empty():
		_fail("nesebráno: %s" % str(notfound.map(func(e: Dictionary) -> String: return e["id"])))
	# 3) deník – všechny záložky
	var desk = game.desk
	desk.open_desk("journal")
	for t: String in ["spis", "podezreli", "dukazy", "osa", "souvislosti"]:
		desk._tab = t
		desk._redraw()
		await get_tree().process_frame
	# podezřelí: filtr, skupiny, porovnání, vyškrtnutí a vrácení, poloha
	desk._tab = "podezreli"
	var persons: Array = c["persons"]
	for fl: String in ["open", "check", "out", "all"]:
		desk._sfilter = fl
		desk._redraw()
	desk._sgroup = "smena"
	desk._redraw()
	desk._person = persons[1]["id"]
	desk._cmp = persons[2]["id"]
	desk._redraw()
	desk._cmp = ""
	for p: Dictionary in persons:
		f.set_mark(p["id"], "out")
	desk._redraw()
	var restore_btn := _find_button(desk, "vrátit všechna vyřazená")
	if restore_btn == null:
		_fail("chybí tlačítko pro vrácení vyškrtnutých jmen")
	else:
		restore_btn.pressed.emit()
		await get_tree().process_frame
		if persons.any(func(p: Dictionary) -> bool: return f.marks.get(p["id"], "") == "out"):
			_fail("vrácení vyškrtnutých nezafungovalo")
	desk._sscroll = 240
	desk._person = persons[persons.size() - 1]["id"]
	desk._redraw()
	await get_tree().process_frame
	await get_tree().process_frame
	_say("  poloha seznamu po návratu z detailu: %d" % desk._sscroll)
	# 4) laboratoř – každá stopa zpracovat, porovnat se všemi referencemi
	desk.open_desk("terminal")
	desk._tab = "lab"
	desk._redraw()
	var results := []
	for e: Dictionary in f.found_evidence():
		if not e["kind"] in ["sample", "print"]:
			continue
		desk._trace = e["id"]
		desk._redraw()
		f.processed[e["id"]] = true
		desk._redraw()
		for who: String in f.references(f.trace_kind(e["id"])):
			var r: Dictionary = f.lab_compare_ref(e["id"], who)
			results.append("%s~%s=%s" % [e.get("code", "?"), who, r.get("result", "?")])
		desk._redraw()
	_say("  laboratoř: %d porovnání, shody: %s" % [results.size(), str(results.filter(func(x: String) -> bool: return x.ends_with("=shoda")))])
	# otevřít oba podklady
	var ob := _find_button(desk, "OTEVŘÍT OBA")
	if ob:
		ob.pressed.emit()
		await get_tree().process_frame
	# 5) časová osa s hypotézou
	desk.open_desk("journal")
	desk._tab = "osa"
	f.timeline_notes.append({"t": 5400, "text": "Hypotéza testu", "source": "hypotéza", "precision": "vlastní hypotéza"})
	desk._redraw()
	# 6) připnutí a odepnutí
	var cul: String = c["truth"]["person"]
	for id: String in c["decisive_ids"]:
		f.pin(cul, id, "test")
	var other: String = persons[0]["id"] if persons[0]["id"] != cul else persons[1]["id"]
	f.pin(other, c["decisive_ids"][0], "omyl")
	f.unpin(other, c["decisive_ids"][0])
	desk._tab = "podezreli"
	desk._person = cul
	desk._redraw()
	desk.close_desk()
	await get_tree().process_frame
	# 7) přehrávač (je-li v případu záznam)
	for e: Dictionary in f.found_evidence():
		if e.has("recording"):
			game.open_player(e["id"])
			await get_tree().process_frame
			game._player_ui.close_player()
			await get_tree().process_frame
			_say("  přehrávač: %s otevřen a zavřen" % e["id"])
			break
	# 8) uložení a načtení
	game._autosave()
	var nfound: int = f.found.size()
	var npins: int = (f.pins.get(cul, []) as Array).size()
	var nlab: int = f.lab_results.size()
	CaseSession.pending_save = CaseFileScript.load_save()
	await _start({}, true)
	f = game.file
	if game._intro.visible:
		_fail("úvodní spis se po načtení otevřel znovu")
	if f.found.size() != nfound or (f.pins.get(cul, []) as Array).size() != npins or f.lab_results.size() != nlab:
		_fail("načtení neudrželo nálezy/připnutí/laboratoř (%d/%d, %d/%d, %d/%d)" % [f.found.size(), nfound, (f.pins.get(cul, []) as Array).size(), npins, f.lab_results.size(), nlab])
	# 9) protokol podle schématu, odevzdání u dveří
	desk = game.desk
	desk.open_desk("terminal")
	desk._tab = "zaver"
	desk._redraw()
	f.set_draft("who", cul)
	for k: String in f.dims():
		if k != "who":
			f.set_draft(k, String(c["truth"][k]))
	var minimal: Array = f.minimal_support()
	_say("  minimální doložení: %s" % str(minimal))
	for id: String in minimal:
		if not id in f.draft["support"]:
			f.toggle_support(id)
	desk._redraw()
	desk.close_desk()
	await get_tree().process_frame
	game.request_exit()
	await get_tree().create_timer(0.35, true, false, true).timeout
	game._exit_dialog._set_confirm(true)
	game._exit_dialog._choose("submit")
	await get_tree().create_timer(0.3, true, false, true).timeout
	var r: Dictionary = game.report.get("submitted", {})
	_say("  výsledek: %s · %s · XP %s" % [r.get("verdict", "?"), str((r.get("dims", []) as Array).map(func(d: Dictionary) -> String: return d["state"])), str(r.get("reward", {}).get("xp", "?"))])
	if not r.get("solved", false):
		_fail("správný a doložený protokol nebyl vyřešen")
	var prof: Dictionary = Career.load_profile()
	var xp1 := int(prof.get("xp", 0))
	Career.claim(f.run_id, r["reward"])
	if int(Career.load_profile().get("xp", 0)) != xp1:
		_fail("odměna se připsala dvakrát")
	_say("  kariéra: %d XP, úroveň %s" % [xp1, Career.level_name(xp1)])
	_free_game()
	await get_tree().process_frame


func _close_uis() -> void:
	if game.desk.visible:
		game.desk.close_desk()
	if game._player_ui.visible:
		game._player_ui.close_player()
	get_tree().paused = false
	game.player.controls_enabled = true
	game._seated = false


func _find_button(root: Node, needle: String) -> Button:
	for n in root.find_children("*", "Button", true, false):
		if (n as Button).text.to_lower().contains(needle.to_lower()):
			return n
	return null


func _free_game() -> void:
	if is_instance_valid(game):
		game.queue_free()
		game = null
	get_tree().paused = false


func _start(c: Dictionary, from_save := false) -> void:
	_free_game()
	await get_tree().process_frame
	if not from_save:
		CaseSession.pending_case = c
	GameState.inventory.clear()
	game = load("res://scenes/case_game.tscn").instantiate()
	game.leave_scene = false
	get_tree().root.add_child.call_deferred(game)
	await get_tree().process_frame
	var t := 0.0
	while not game._ready_done and t < 60.0:
		await get_tree().create_timer(0.25, true, false, true).timeout
		t += 0.25
	if not game._ready_done:
		_fail("scéna se nenačetla")
	await get_tree().create_timer(0.6, true, false, true).timeout
