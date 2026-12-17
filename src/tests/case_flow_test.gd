extends Node
## Scénáře kolem protokolu a archivu (bez chůze – ta je v case_playtest):
##  prázdné odevzdání, „Zůstat“ a pokračování, odložení a obnovení, stejný kód dvakrát
##  (dva pokusy, přežijí „restart“ = nové načtení archivu z disku), selhání zápisu archivu,
##  opakované přechody hra ↔ menu bez úniku objektů.
## godot --headless --fixed-fps 60 --path src res://tests/case_flow_test.tscn

const CaseFileScript := preload("res://scripts/cases/case_file.gd")
const G := preload("res://scripts/cases/case_generator.gd")
const CODE := "S14-AAAAB-A"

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
	CaseSession.archive_path = "user://test_archive.json"
	if FileAccess.file_exists(CaseSession.archive_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(CaseSession.archive_path))
	CaseFileScript.clear_save()
	var c := G.from_code(CODE)
	# 1) prázdné odevzdání hned po příchodu
	await _start(c)
	game.request_exit()
	var dlg = game._exit_dialog
	await get_tree().create_timer(0.35).timeout
	_say("1) odchod hned: %s" % _dialog_text(dlg))
	dlg._choose("stay")
	await get_tree().process_frame
	if get_tree().paused or not game.player.controls_enabled:
		_fail("Zůstat nevrátil ovládání")
	game.request_exit()
	await get_tree().create_timer(0.35).timeout
	dlg._set_confirm(true)
	dlg._choose("submit")
	await get_tree().create_timer(0.2).timeout
	var r: Dictionary = game.report.get("submitted", {})
	var states := (r.get("dims", []) as Array).map(func(d: Dictionary) -> String: return d["state"])
	_say("   prázdné odevzdání → %s" % str(states))
	if states != ["Bez odpovědi", "Bez odpovědi", "Bez odpovědi", "Bez odpovědi"]:
		_fail("prázdný protokol nemá 4× Bez odpovědi")
	if CaseFileScript.has_save():
		_fail("po odevzdání zůstala pozice")
	# 2) stejný kód znovu: nový pokus, rozepsaný koncept, odložit
	await _start(G.from_code(CODE))
	var f = game.file
	f.set_draft("who", c["truth"]["person"])
	f.set_draft("window", c["truth"]["window"])
	game.request_exit()
	await get_tree().create_timer(0.35).timeout
	game._exit_dialog._choose("shelve")
	await get_tree().process_frame
	var a := CaseSession.archive()
	_say("2) odloženo: v archivu %d záznamů (%s)" % [a.size(), ", ".join(a.map(func(x: Dictionary) -> String: return "%s pokus %d" % [x["status"], int(x.get("attempt_no", 0))]))])
	if a.size() != 2 or a[0]["status"] != "rozpracovaný" or int(a[0]["attempt_no"]) != 2:
		_fail("druhý pokus se nezapsal jako samostatný rozpracovaný záznam")
	# 3) „restart“: archiv znovu z disku, obnovení a odevzdání
	var again := CaseSession.archive()
	var entry: Dictionary = again[0]
	CaseSession.pending_save = entry["save"]
	await _start({}, true)
	f = game.file
	if f.draft["who"] != c["truth"]["person"] or f.draft["window"] != c["truth"]["window"]:
		_fail("koncept protokolu se po obnovení ztratil")
	else:
		_say("3) obnoveno po restartu: koncept %d ze 4" % f.draft_filled())
	f.set_draft("place", c["truth"]["place"])
	game.request_exit()
	await get_tree().create_timer(0.35).timeout
	game._exit_dialog._set_confirm(true)
	game._exit_dialog._choose("submit")
	await get_tree().create_timer(0.2).timeout
	a = CaseSession.archive()
	_say("   po odevzdání: %s" % ", ".join(a.map(func(x: Dictionary) -> String: return "%s pokus %d (%d/4)" % [x["status"], int(x.get("attempt_no", 0)), int((x.get("result", {}) as Dictionary).get("ok", -1))])))
	if a.size() != 2 or a.any(func(x: Dictionary) -> bool: return x["status"] != "uzavřený"):
		_fail("stejný kód dvakrát: čekány dva uzavřené pokusy")
	if a.size() == 2 and int(a[1]["result"]["ok"]) != 0:
		_fail("první pokus byl přepsán")
	# 4) starší záznam bez výsledku zůstane netknutý
	a.append({"code": "S13-AAAAB-A", "title": "Starý spis", "level": 0, "status": "uzavřený", "date": "2026-01-01T10:00:00", "found": 5, "notes": [], "save": {}})
	CaseSession._write(a)
	await _start(G.from_code(CODE))
	CaseSession.archive_put(game.file.to_dict(), "rozpracovaný")
	var old := CaseSession.archive().filter(func(x: Dictionary) -> bool: return x["code"] == "S13-AAAAB-A")
	if old.size() != 1 or old[0].has("result"):
		_fail("starý záznam byl změněn")
	else:
		_say("4) starý záznam bez výsledku zůstal beze změny")
	# 5) selhání zápisu: pozice zůstane, hráč dostane zprávu
	CaseSession.archive_path = "user://neexistujici_slozka/archiv.json"
	game.file.set_draft("who", c["truth"]["person"])
	game.request_exit()
	await get_tree().create_timer(0.35).timeout
	game._exit_dialog._set_confirm(true)
	game._exit_dialog._choose("submit")
	await get_tree().create_timer(0.2).timeout
	if game.report.get("archive_ok", true) or not CaseFileScript.has_save():
		_fail("při chybě zápisu se smazala pozice nebo chyba nebyla hlášena")
	else:
		var slot := CaseFileScript.load_save()
		if not (slot.get("result", {}) as Dictionary).is_empty():
			_fail("pozice po chybě zápisu obsahuje odevzdaný výsledek")
		_say("5) chyba zápisu archivu: pozice zachována (před odevzdáním), hráč informován")
	CaseSession.archive_path = "user://test_archive.json"
	# 6) přechody hra ↔ menu bez úniku
	_free_game()
	await get_tree().create_timer(0.5).timeout
	var base_obj := Performance.get_monitor(Performance.OBJECT_COUNT)
	var base_nodes := Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	for k in 3:
		CaseFileScript.clear_save()
		await _start(G.from_code(CODE))
		_free_game()
		var menu: Node = load("res://scenes/main_menu.tscn").instantiate()
		get_tree().root.add_child(menu)
		await get_tree().create_timer(0.6).timeout
		menu.queue_free()
		await get_tree().create_timer(0.6).timeout
	var d_obj := Performance.get_monitor(Performance.OBJECT_COUNT) - base_obj
	var d_nodes := Performance.get_monitor(Performance.OBJECT_NODE_COUNT) - base_nodes
	_say("6) 3× hra ↔ menu: přírůstek objektů %d, uzlů %d" % [d_obj, d_nodes])
	if d_nodes > 50:
		_fail("po přechodech zůstávají uzly (%d)" % d_nodes)
	_say("FLOW: " + ("PASS" if fails.is_empty() else "FAIL (%d)" % fails.size()))
	var fa := FileAccess.open("user://flow_test.log", FileAccess.WRITE)
	fa.store_string("\n".join(lines))
	GameState.quit_game()


func _dialog_text(dlg: Node) -> String:
	var out := []
	var stack: Array = [dlg]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Label:
			out.append((n as Label).text)
		stack.append_array(n.get_children())
	out.reverse()
	return " | ".join(out)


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
	while not game._ready_done and t < 40.0:
		await get_tree().create_timer(0.25).timeout
		t += 0.25
	if not game._ready_done:
		_fail("scéna se nenačetla")
