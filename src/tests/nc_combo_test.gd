extends Node
## Všech 16 kombinací mapa × obtížnost skutečnými kliknutími myší v menu:
##  Nový případ → mapa → Dál → obtížnost → Vstoupit. Kontroluje, že menu ani načítací
##  obrazovka nic o případu neprozradí, že spis odpovídá volbě (mapa, obtížnost, počet osob)
##  a že úvodní desky se ukážou až po vstupu do 3D. Ukládá snímky do --shots=.
## xvfb-run godot --path src --resolution 1600x900 res://tests/nc_combo_test.tscn -- --shots=/tmp/shots

const ND := preload("res://scripts/cases/nc_data.gd")

var shots := ""
var fails: Array[String] = []
var lines: Array[String] = []
var clicks := 0


func _say(t: String) -> void:
	print(t)
	lines.append(t)


func _fail(t: String) -> void:
	fails.append(t)
	_say("  CHYBA: " + t)


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots = a.substr(8)
	if shots != "":
		DirAccess.make_dir_recursive_absolute(shots)
	GameState.calibrated = true
	CaseSession.archive_path = "user://test_combo_archive.json"
	Career.path = "user://test_combo_profile.json"
	var only: Array = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = Array(a.substr(7).split(","))
	await get_tree().process_frame
	for m in 4:
		for d in 4:
			if not only.is_empty() and not ("%d%d" % [m, d]) in only:
				continue
			await _combo(m, d)
	_say("")
	_say("KOMBINACE: " + ("PASS" if fails.is_empty() else "FAIL (%d)" % fails.size()) + " · kliknutí myší: %d" % clicks)
	var fa := FileAccess.open("user://nc_combo_report.txt", FileAccess.WRITE)
	if fa:
		fa.store_string("\n".join(lines))
	get_tree().quit(0 if fails.is_empty() else 1)


func _combo(m: int, d: int) -> void:
	var mname: String = preload("res://scripts/cases/case_terms.gd").pavilion(ND.MAPS[m].id)
	var dname: String = preload("res://scripts/cases/case_terms.gd").difficulty(d)
	_say("== %s × %s" % [mname, dname])
	# hlavní menu jako aktuální scéna (test sám zůstává v kořeni stromu)
	var old := get_tree().current_scene
	if old != null and old != self:
		old.queue_free()
		await get_tree().process_frame
	CaseSession.pending_case = {}
	var menu: Node = load("res://scenes/main_menu.tscn").instantiate()
	get_tree().root.add_child(menu)
	get_tree().current_scene = menu
	var tw := 0.0
	while _find_text(menu, "New Case") == null and tw < 30.0:
		await _wait(0.5)
		tw += 0.5
	await _wait(0.8)
	if m == 0 and d == 0:
		await _shot("main-menu")
	if not await _click_text(menu, "New Case"):
		_fail("tlačítko Nový případ nenalezeno")
		return
	await _wait(0.6)
	var cm: Node = menu.find_children("*", "CaseMenu", true, false)[0] if not menu.find_children("*", "CaseMenu", true, false).is_empty() else null
	if cm == null:
		_fail("menu spisů se neotevřelo")
		return
	if m == 0 and d == 0:
		await _shot("pavilion-selection")
	if not await _click_text(cm, mname.to_upper()):
		_fail("mapa %s nenalezena" % mname)
	await _wait(0.3)
	if not await _click_text(cm, "Choose Difficulty"):
		_fail("Dál nenalezeno")
	await _wait(0.3)
	if not await _click_text(cm, dname.to_upper()):
		_fail("obtížnost %s nenalezena" % dname)
	await _wait(0.4)
	if CaseMenu.sel_map != m or CaseMenu.sel_diff != d:
		_fail("volba se nezapsala (%d/%d)" % [CaseMenu.sel_map, CaseMenu.sel_diff])
	# zpět na mapy a znovu dopředu: volba musí zůstat
	await _click_text(cm, "Back to Pavilions")
	await _wait(0.3)
	if CaseMenu.sel_map != m:
		_fail("Zpět neudrželo mapu")
	await _click_text(cm, "Choose Difficulty")
	await _wait(0.3)
	if CaseMenu.sel_diff != d:
		_fail("Zpět/Dál neudrželo obtížnost")
	await _shot("%d%d_a_obtiznost" % [m, d])
	var menu_text := _all_text(cm)
	if not await _click_text(cm, "Enter Hospital"):
		_fail("Vstoupit nenalezeno")
		return
	await _wait(0.2)
	var c: Dictionary = CaseSession.pending_case
	if c.is_empty():
		# změna scény už mohla spis převzít
		await _wait(0.5)
	var game: Node = null
	var loading_text := ""
	var t := 0.0
	var leak := ""
	var frames := 0
	while t < 90.0:
		var cs := get_tree().current_scene
		if cs != null and cs.has_method("open_player"):
			game = cs
			if loading_text == "":
				loading_text = _all_text(cs)
			# každý snímek přechodu: nikde na obrazovce (mimo úvodní desky) nesmí být jméno oběti ani název
			var vis := _visible_text(cs)
			var cc: Dictionary = game.file.c if game.file != null else {}
			if not cc.is_empty():
				for sp: String in [String(cc["victim"]["name"]).to_lower(), String(cc["title"]).to_lower(), String(preload("res://scripts/cases/case_brief.gd").view(cc).title).to_lower()]:
					if vis.to_lower().contains(sp) and leak == "":
						leak = sp + " [" + _leak_node(cs, sp) + ", snímek %d, ready %s]" % [frames, str(game._ready_done)]
			frames += 1
			if game._ready_done and game._intro.visible:
				break
		await get_tree().process_frame
		t += get_process_delta_time()
	if leak != "":
		_fail("během přechodu se na obrazovce objevilo: " + leak)
	else:
		_say("  přechod: %d snímků zkontrolováno, jméno oběti ani název se před deskami neobjevily" % frames)
	if game == null or not game._ready_done:
		_fail("hra se nenačetla")
		return
	var f = game.file
	c = f.c
	for spoiler: String in [String(c["victim"]["name"]), String(c["title"]), String(preload("res://scripts/cases/case_brief.gd").view(c).title)]:
		spoiler = spoiler.to_lower()
		if menu_text.to_lower().contains(spoiler):
			_fail("menu prozradilo: " + spoiler)
		if loading_text.to_lower().contains(spoiler):
			_fail("načítání prozradilo: " + spoiler)
	if int(c["map"]) != m or int(c["diff"]) != d:
		_fail("spis neodpovídá volbě: mapa %d obtížnost %d" % [int(c["map"]), int(c["diff"])])
	if (c["persons"] as Array).size() != int(ND.DIFFS[d]["people"]):
		_fail("počet podezřelých %d místo %d" % [(c["persons"] as Array).size(), int(ND.DIFFS[d]["people"])])
	var wi := 0.0
	while not game._intro.visible and wi < 15.0:
		await _wait(0.25)
		wi += 0.25
	await _wait(0.4)
	if not game._intro.visible:
		_fail("úvodní desky se po vstupu neukázaly")
	_say("  %s · %s · %s · %d osob · %s · úvod po vstupu: %s" % [c["code"], c["pav_name"], c["layout_name"], (c["persons"] as Array).size(), c["variant"], "ano" if game._intro.visible else "NE"])
	await _shot("%d%d_b_uvod" % [m, d])
	# převzetí spisu klávesou (skutečný vstup)
	await _wait(0.5)
	_key(KEY_ENTER)
	await _wait(0.4)
	if game._intro.visible:
		_fail("Enter nepřevzal spis")
	await _shot("%d%d_c_ve_hre" % [m, d])
	game.queue_free()
	get_tree().paused = false
	await _wait(0.3)


func _wait(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout


func _all_text(root: Node) -> String:
	var parts := []
	for n in root.find_children("*", "", true, false):
		if n is Label or n is Button or n is RichTextLabel:
			parts.append(String(n.text))
	return "\n".join(parts)


## Text, který je opravdu vidět (bez úvodních desek, ty smějí případ ukázat).
func _leak_node(root: Node, sp: String) -> String:
	for n in root.find_children("*", "", true, false):
		if (n is Label or n is Button or n is RichTextLabel) and (n as CanvasItem).is_visible_in_tree() and String(n.text).to_lower().contains(sp):
			var chain := ""
			var q: Node = n
			while q != null and q != root:
				var sc: Script = q.get_script()
				chain = (sc.resource_path.get_file() if sc != null else q.get_class()) + ("(skryto)" if (q is CanvasLayer and not q.visible) else "") + "/" + chain
				q = q.get_parent()
			return chain + " = " + String(n.text).substr(0, 80).replace("\n", " ")
	return "?"


## Neprůhledná načítací obrazovka (vrstva 95, plné krytí) zakrývá vše pod sebou –
## hra za ní záměrně zahřívá deník. Jakmile začne mizet (alfa < 1), počítá se vše.
func _cover_layer(root: Node) -> int:
	for n in root.find_children("*", "CanvasLayer", true, false):
		if n is LoadingScreen and n.visible and n.get("_root") != null and float(n._root.modulate.a) >= 0.999:
			return (n as CanvasLayer).layer
	return -1000000


func _visible_text(root: Node) -> String:
	var parts := []
	var cover := _cover_layer(root)
	for n in root.find_children("*", "", true, false):
		if (n is Label or n is Button or n is RichTextLabel) and (n as CanvasItem).is_visible_in_tree():
			var p := n.get_parent()
			var in_intro := false
			var lay := 0
			while p != null:
				if p is CaseIntro:
					in_intro = true
				if p is CanvasLayer:
					lay = (p as CanvasLayer).layer
					break
				p = p.get_parent()
			if not in_intro and lay >= cover:
				parts.append(String(n.text))
	return "\n".join(parts)


func _find_text(root: Node, needle: String) -> Control:
	for n in root.find_children("*", "Button", true, false):
		var b := n as Button
		if b.is_visible_in_tree() and b.text.strip_edges().to_lower().contains(needle.to_lower()):
			return b
	return null


## Skutečné kliknutí myší do středu tlačítka (souřadnice okna).
func _click_text(root: Node, needle: String) -> bool:
	var b := _find_text(root, needle)
	if b == null:
		return false
	await get_tree().process_frame
	var xf := b.get_viewport().get_screen_transform() * b.get_global_transform_with_canvas()
	var pos: Vector2 = xf * (b.size * 0.5)
	var mv := InputEventMouseMotion.new()
	mv.position = pos
	mv.global_position = pos
	Input.parse_input_event(mv)
	await get_tree().process_frame
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.position = pos
		ev.global_position = pos
		Input.parse_input_event(ev)
		await get_tree().process_frame
	clicks += 1
	return true


func _key(k: Key) -> void:
	for pressed: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = k
		ev.physical_keycode = k
		ev.pressed = pressed
		Input.parse_input_event(ev)
		await get_tree().process_frame


func _shot(name: String) -> void:
	if shots == "":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(shots.path_join(name + ".png"))
