extends Node
## Deník a laboratoř v reálném rozložení s obsahem (expertní spis, 20 jmen, rozpracované vyšetřování):
## nepřečtené podklady, připnutí s důvodem, návrat z originálu ke stejné osobě a poloze v seznamu,
## laboratorní výsledky s poznámkou, tři časy na ose, protokol a výsledek.
## Kontroluje, že důležitá tlačítka leží na obrazovce. Ukládá snímky do --shots=.
## xvfb-run godot --path src --resolution 1280x720 res://tests/nc_ui_layout.tscn -- --shots=/tmp/s --large --code=N242-AAAAE-A

const NG := preload("res://scripts/cases/nc_generator.gd")

var shots := ""
var tag := ""
var fails: Array[String] = []
var lines: Array[String] = []
var game: Node


func _say(t: String) -> void:
	print(t)
	lines.append(t)


func _fail(t: String) -> void:
	fails.append(t)
	_say("  CHYBA: " + t)


func _ready() -> void:
	var code := "N242-AAAAE-A"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="): shots = a.substr(8)
		if a.begins_with("--code="): code = a.substr(7)
		if a == "--large": GameState.text_large = true
	if shots != "":
		DirAccess.make_dir_recursive_absolute(shots)
	var vs: Vector2 = Vector2(DisplayServer.window_get_size())
	tag = "%dx%d%s" % [int(vs.x), int(vs.y), "_velke" if GameState.text_large else ""]
	_say("== rozložení %s · %s" % [tag, code])
	GameState.calibrated = true
	CaseSession.archive_path = "user://test_layout_archive.json"
	Career.path = "user://test_layout_profile.json"
	for p: String in [CaseSession.archive_path, Career.path, Career.path + ".bak"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	CaseSession.pending_case = NG.from_code(code)
	game = load("res://scenes/case_game.tscn").instantiate()
	game.leave_scene = false
	get_tree().root.add_child.call_deferred(game)
	await _w(1.0)
	while not game._ready_done:
		await _w(0.3)
	var t := 0.0
	while not game._intro.visible and t < 15.0:
		await _w(0.25)
		t += 0.25
	await _shot("01_uvodni_desky")
	game._intro._take()
	await _w(0.3)
	var f = game.file
	var c: Dictionary = f.c
	# rozpracované vyšetřování: dvě třetiny podkladů, část nepřečtená
	var evs: Array = (c["evidence"] as Array).filter(func(e: Dictionary) -> bool: return not e["kind"] in ["intro", "terminal", "phone"])
	for i in evs.size():
		if i % 3 == 2:
			continue
		f.collect(evs[i]["id"], evs[i]["room"], 60.0 * (i + 1))
		if i % 3 == 0:
			f.mark_read(evs[i]["id"])
	var traces: Array = f.found_evidence().filter(func(e: Dictionary) -> bool: return e["kind"] in ["sample", "print"])
	for e: Dictionary in traces:
		f.processed[e["id"]] = true
		for pid: String in f.references(f.trace_kind(e["id"])):
			f.lab_compare_ref(e["id"], pid)
	if not f.lab_results.is_empty():
		f.lab_results[0]["note"] = "Shoda – ale ta osoba tu pracuje každý den?"
	var persons: Array = c["persons"]
	var longest: Dictionary = persons[0]
	for p: Dictionary in persons:
		if String(p["name"]).length() > String(longest["name"]).length():
			longest = p
	var docs: Array = f.found_evidence().filter(func(e: Dictionary) -> bool: return e["kind"] == "doc")
	f.pin(longest["id"], docs[0]["id"], "nemá alibi mezi 21.30 a 21.45")
	f.pin(longest["id"], docs[1]["id"], "pohádal/a se s obětí")
	for p: Dictionary in persons.slice(0, 3):
		f.set_mark(p["id"], "out")
	f.timeline_notes.append({"t": 2000, "text": "Podle mě útok těsně po poradě.", "source": "hypotéza", "precision": "vlastní hypotéza"})
	var unread_before: int = f.unread.size()
	_say("  stav: %d podkladů, %d nepřečtených, %d stop, %d porovnání, nejdelší jméno „%s“" % [f.found.size(), unread_before, traces.size(), f.lab_results.size(), longest["name"]])
	# --- deník: přepnutí na důkazy nesmí nic označit jako přečtené
	var desk = game.desk
	desk.open_desk("journal")
	desk._tab = "dukazy"
	desk._opened = false
	desk._sel = ""
	desk._redraw()
	await _w(0.3)
	if f.unread.size() != unread_before:
		_fail("přepnutí na záložku Důkazy označilo podklady jako přečtené")
	else:
		_say("  ok: přepnutí na Důkazy nic neoznačilo (%d nepřečtených)" % f.unread.size())
	await _visible(desk, "● Nové")
	await _shot("02_dukazy_prehled_nove")
	desk._filter = "*nove"
	desk._redraw()
	await _w(0.2)
	var first_new: String = f.unread.keys()[0]
	desk._sel = first_new
	desk._opened = true
	desk._redraw()
	await _w(0.2)
	if f.unread.has(first_new):
		_fail("otevřený podklad zůstal nepřečtený")
	await _shot("03_dukazy_novy_otevreny")
	# --- podezřelí: poslední položka seznamu, připnutí, originál a návrat
	desk._tab = "podezreli"
	desk._sfilter = "all"
	desk._person = persons[persons.size() - 1]["id"]
	desk._sscroll = 100000
	desk._redraw()
	await _w(0.3)
	await _shot("04_podezreli_konec_seznamu")
	desk._person = longest["id"]
	desk._redraw()
	await _w(0.3)
	var scroll_before: int = desk._sscroll
	await _visible(desk, "Připnout podklad k tomuto jménu")
	await _visible(desk, "Otevřít originál")
	await _shot("05_osoba_pripnute")
	var ob := _find(desk, "Otevřít originál")
	if ob:
		ob.pressed.emit()
		await _w(0.3)
		await _visible(desk, "◀ Zpět k osobě")
		await _shot("06_original_zpet_k_osobe")
		var bk := _find(desk, "◀ Zpět k osobě")
		if bk:
			bk.pressed.emit()
			await _w(0.3)
			if desk._tab != "podezreli" or desk._person != longest["id"] or absi(desk._sscroll - scroll_before) > 40:
				_fail("návrat z originálu: záložka %s, osoba %s, poloha %d→%d" % [desk._tab, desk._person, scroll_before, desk._sscroll])
			else:
				_say("  ok: návrat z originálu ke stejné osobě, filtru a poloze (%d)" % desk._sscroll)
	# --- stopa s výsledky laboratoře
	if not traces.is_empty():
		desk._tab = "dukazy"
		desk._filter = ""
		desk._sel = traces[traces.size() - 1]["id"]
		desk._opened = true
		desk._redraw()
		await _w(0.3)
		await _visible(desk, "Karta")
		await _shot("07_stopa_vysledky_poznamka")
	# --- časová osa
	desk._tab = "osa"
	desk._redraw()
	await _w(0.3)
	await _visible(desk, "Přidat na osu")
	await _shot("08_casova_osa")
	# --- laboratoř a protokol
	desk.open_desk("terminal")
	desk._tab = "lab"
	if not traces.is_empty():
		desk._trace = traces[traces.size() - 1]["id"]
	desk._redraw()
	await _w(0.3)
	await _visible(desk, "POROVNAT")
	await _visible(desk, "OTEVŘÍT OBA PODKLADY")
	await _shot("09_laborator")
	desk._tab = "zaver"
	desk._redraw()
	await _w(0.3)
	var toggles: Array = desk.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text.begins_with("[ ]") or b.text.begins_with("[X]"))
	if not toggles.is_empty():
		_visible_btn(toggles[toggles.size() - 1], "poslední příloha protokolu")
	await _shot("10_protokol")
	desk.close_desk()
	await _w(0.2)
	# --- smíšený protokol u dveří (správná osoba, nedoložená; ostatní podle pravdy)
	f.set_draft("who", c["truth"]["person"])
	for k: String in f.dims():
		if k != "who":
			f.set_draft(k, String(c["truth"].get(k, "")))
	game.request_exit()
	await _w(0.5)
	await _visible(game._exit_dialog, "Odevzdat")
	await _shot("11_odchod_volby")
	game._exit_dialog._set_confirm(true)
	game._exit_dialog._choose("submit")
	await _w(0.6)
	await _shot("12_vysledek_SPOILER")
	_say("NC UI ROZLOŽENÍ %s: %s" % [tag, "PASS" if fails.is_empty() else "FAIL (%d)" % fails.size()])
	var fa := FileAccess.open("user://nc_layout_%s.txt" % tag, FileAccess.WRITE)
	if fa:
		fa.store_string("\n".join(lines))
	get_tree().quit(0 if fails.is_empty() else 1)


func _w(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout


func _find(root: Node, needle: String) -> Button:
	for n in root.find_children("*", "Button", true, false):
		if (n as Button).is_visible_in_tree() and (n as Button).text.contains(needle):
			return n
	return null


func _visible(root: Node, needle: String) -> void:
	await get_tree().process_frame
	var b := _find(root, needle)
	if b == null:
		_fail("tlačítko „%s“ chybí" % needle)
		return
	_visible_btn(b, needle)


func _visible_btn(b: Button, label: String) -> void:
	var xf := b.get_viewport().get_screen_transform() * b.get_global_transform_with_canvas()
	var r := Rect2(xf * Vector2.ZERO, xf.basis_xform(b.size))
	var vr: Rect2 = b.get_viewport().get_visible_rect()
	if not vr.encloses(r.grow(-2)):
		_fail("„%s“ je mimo obrazovku (%s, okno %s)" % [label, str(r), str(vr.size)])
	else:
		_say("  ok: „%s“ na obrazovce" % label)


func _shot(name: String) -> void:
	if shots == "":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(shots.path_join("%s_%s.png" % [tag, name]))
