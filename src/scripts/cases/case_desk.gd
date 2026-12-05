extends Control
## Zápisník samostatného případu (J), laboratorní terminál a služební linka.
## Stejná vizuální rodina jako zápisník Poslední služby. Pauzu a myš spravuje řadič.

signal closed
signal shelve_requested
signal finished_requested(action: String)

const INK := Color("#192c29")
const PAPER := Color("#e8e3d4")
const SHELL := Color("#132423")
const WELL := Color("#1c3431")
const EDGE := Color("#536b60")
const LIGHT := Color("#f2f1e7")
const SOFT := Color("#bfd0bf")
const MINT := Color("#a9e8c7")
const AMBER := Color("#ffcc8e")
const RED := Color("#ff9a8a")
const FONT_BASE := "res://assets/fonts/"

var f   # CaseFile
var mode := "journal"            # journal | terminal | phone
var _tab := "spis"
var _sel := ""                   # vybraná stopa
var _flip := false
var _person := ""
var _sample := ""
var _link_a := ""
var _link_b := ""
var _acc := {"who": "", "place": "", "window": "", "dispute": "", "support": []}
var _filter := ""
var _hint_level := 0
var _hint_text := ""
var _panel := PanelContainer.new()
var _page := VBoxContainer.new()
var _scroll := ScrollContainer.new()
var _tabs := HFlowContainer.new()
var _title := Label.new()
var _context := Label.new()
var _status := Label.new()
var _bold: Font
var _mono: Font
var _dirty := false


func setup(case_file) -> void:
	f = case_file
	f.changed.connect(func() -> void: _dirty = true)


func _sz(n: int) -> int:
	return n + (5 if GameState.text_large else 0)


func _ready() -> void:
	hide()
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_bold = load(FONT_BASE + "LiberationSans-Bold.ttf")
	_mono = load(FONT_BASE + "LiberationMono-Regular.ttf")
	theme = _theme()
	var shade := ColorRect.new()
	shade.color = Color(0.018, 0.036, 0.036, 0.8)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_panel)
	var sb := StyleBoxFlat.new()
	sb.bg_color = SHELL
	sb.border_color = EDGE
	sb.set_border_width_all(1)
	sb.border_width_top = 3
	sb.set_corner_radius_all(4)
	sb.set_content_margin_all(18)
	_panel.add_theme_stylebox_override("panel", sb)
	var lay := VBoxContainer.new()
	lay.add_theme_constant_override("separation", 10)
	_panel.add_child(lay)
	var head := HBoxContainer.new()
	lay.add_child(head)
	var ts := VBoxContainer.new()
	ts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(ts)
	_fmt(_context, 14, MINT, _mono)
	ts.add_child(_context)
	_fmt(_title, 32, LIGHT, _bold)
	ts.add_child(_title)
	var close := Button.new()
	close.text = "Zavřít (Esc)"
	close.pressed.connect(close_desk)
	head.add_child(close)
	lay.add_child(_tabs)
	lay.add_child(HSeparator.new())
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lay.add_child(_scroll)
	_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_page.add_theme_constant_override("separation", 10)
	_scroll.add_child(_page)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fmt(_status, 18, AMBER)
	lay.add_child(_status)
	resized.connect(_fit)
	_fit()


func _fit() -> void:
	var vp := get_viewport_rect().size
	var w := minf(vp.x - 60, 1180)
	var h := vp.y - 60
	_panel.position = Vector2((vp.x - w) * 0.5, 30)
	_panel.size = Vector2(w, h)
	_panel.custom_minimum_size = Vector2(w, h)


func _process(_d: float) -> void:
	if visible and _dirty:
		_dirty = false
		_redraw()


func open_desk(m: String, focus := "") -> void:
	mode = m
	_status.text = ""
	_hint_text = ""
	_hint_level = 0
	match m:
		"terminal":
			_tab = "lab" if _has_unanalysed() else "zaver"
		"phone":
			_tab = "vyslech"
		_:
			_tab = "stopy" if focus != "" else "spis"
	if focus != "":
		_sel = focus
		_flip = false
	_context.text = {"terminal": "LABORATORNÍ TERMINÁL", "phone": "SLUŽEBNÍ LINKA", "journal": "ZÁPISNÍK  ·  J"}[m] + "   ·   SPIS " + String(f.c.get("code", ""))
	_title.text = f.c["title"]
	show()
	_redraw()


func close_desk() -> void:
	hide()
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause") or event.is_action_pressed("journal")):
		get_viewport().set_input_as_handled()
		close_desk()


func _has_unanalysed() -> bool:
	for e: Dictionary in f.found_evidence():
		if e["kind"] == "sample" and not f.analysed.has(e["id"]):
			return true
	return false


# ------------------------------------------------------------ kreslení
func _redraw() -> void:
	for ch in _tabs.get_children():
		ch.queue_free()
	var tabs := [["spis", "Spis"], ["stopy", "Stopy (%d)" % f.found_evidence().size()], ["osoby", "Osoby"], ["osa", "Časová osa"], ["souvislosti", "Souvislosti"]]
	if mode == "terminal":
		tabs.append(["lab", "Laboratoř"])
		tabs.append(["zaver", "Závěr"])
	if mode == "phone":
		tabs.push_front(["vyslech", "Výslech"])
	for t: Array in tabs:
		var b := Button.new()
		var label: String = t[1]
		if t[0] == "stopy" and not f.unread.is_empty():
			label += "  •  nové %d" % f.unread.size()
		b.text = label
		b.toggle_mode = true
		b.button_pressed = _tab == t[0]
		b.pressed.connect(func() -> void:
			_tab = t[0]
			_status.text = ""
			_redraw())
		_tabs.add_child(b)
	for ch in _page.get_children():
		ch.queue_free()
	match _tab:
		"spis": _draw_spis()
		"stopy": _draw_stopy()
		"osoby": _draw_osoby()
		"osa": _draw_osa()
		"souvislosti": _draw_links()
		"lab": _draw_lab()
		"zaver": _draw_zaver()
		"vyslech": _draw_vyslech()


func _draw_spis() -> void:
	var c: Dictionary = f.c
	var lv: Dictionary = CaseLibrary.LEVELS[int(c["level"])]
	_add(_label("%s  ·  %s  ·  %s" % [lv["name"], c["layout_name"], c["family_title"]], 15, MINT, _mono))
	_add(_para(c["report"], 20, LIGHT))
	_add(_para("Komu na tom záleží: " + c["reason"], 18, SOFT))
	_add(_para("Známé od začátku: " + c["known"], 18, SOFT))
	_add(_para("Otevřená otázka: " + c["open"], 20, AMBER))
	if int(c["level"]) == 0 and f.found.size() < 2:
		_add(_para("První úkol: " + c["first_task"], 18, MINT))
	_add(HSeparator.new())
	_add(_label("Nápověda", 22, LIGHT, _bold))
	_add(_para("Nápověda má tři stupně: otázku, místo a nakonec konkrétní porovnání. Bez ní nic neztratíš – ale průzkum má větší cenu.", 16, SOFT))
	var hb := HBoxContainer.new()
	for i in [1, 2, 3]:
		var b := Button.new()
		b.text = ["Položit otázku", "Připomenout místo", "Ukázat porovnání"][i - 1]
		b.disabled = i > _hint_level + 1
		b.pressed.connect(func() -> void:
			_hint_level = maxi(_hint_level, i)
			_hint_text = f.hint(i)
			_redraw())
		hb.add_child(b)
	_add(hb)
	if _hint_text != "":
		_add(_para("„%s“" % _hint_text, 19, AMBER))
	_add(HSeparator.new())
	var shelve := Button.new()
	shelve.text = "Odložit spis a vrátit se na oddělení (uloží se)"
	shelve.pressed.connect(func() -> void: shelve_requested.emit())
	_add(shelve)
	if f.solved:
		_add(_para("Spis je uzavřený.", 20, MINT))
		var hb2 := HBoxContainer.new()
		for a: Array in [["novy", "Nový případ"], ["menu", "Návrat na oddělení"]]:
			var b := Button.new()
			b.text = a[1]
			b.pressed.connect(func() -> void: finished_requested.emit(a[0]))
			hb2.add_child(b)
		_add(hb2)


func _draw_stopy() -> void:
	var list: Array = f.found_evidence()
	if list.is_empty():
		_add(_para("Zatím nemáš žádné podklady. Prohledej místnosti – stopy leží na stolech, pultech a v policích.", 19, SOFT))
		return
	# filtr podle místnosti
	var fb := HFlowContainer.new()
	var rooms := {}
	for e: Dictionary in list:
		rooms[e["room"]] = true
	for r: String in [""] + rooms.keys():
		var b := Button.new()
		b.text = "Vše" if r == "" else f.room_name(r)
		b.toggle_mode = true
		b.button_pressed = _filter == r
		b.pressed.connect(func() -> void:
			_filter = r
			_redraw())
		fb.add_child(b)
	_add(fb)
	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 16)
	_add(split)
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 330
	split.add_child(left)
	for e: Dictionary in list:
		if _filter != "" and e["room"] != _filter:
			continue
		var b := Button.new()
		b.text = ("● " if f.unread.has(e["id"]) else "") + e["title"]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.toggle_mode = true
		b.button_pressed = _sel == e["id"]
		b.clip_text = true
		b.pressed.connect(func() -> void:
			_sel = e["id"]
			_flip = false
			f.mark_read(e["id"])
			_redraw())
		left.add_child(b)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.add_child(right)
	if _sel == "" or not f.has(_sel):
		right.add_child(_para("Vyber podklad vlevo.", 18, SOFT))
		return
	f.mark_read(_sel)
	var e: Dictionary = f.ev(_sel)
	right.add_child(_label(e["title"], 26, LIGHT, _bold))
	var info: Dictionary = f.found_info.get(_sel, {})
	right.add_child(_label("Nalezeno: %s   ·   pramen: %s" % [f.room_name(e["room"]), f.origin_name(e)], 15, MINT, _mono))
	right.add_child(_sheet(e["back"] if _flip else e["front"], _flip))
	if e["kind"] == "sample":
		var res := "Vzorek zatím nebyl porovnán. Odnes ho k laboratornímu terminálu."
		if f.analysed.has(_sel):
			var who: String = f.analysed[_sel]
			res = "Laboratoř: vzorek patří – %s." % (f.c["victim"]["name"] if who == "victim" else f.person(who)["name"])
		right.add_child(_para(res, 18, AMBER))
	var hb := HBoxContainer.new()
	var flip := Button.new()
	flip.text = "Obrátit list" if not _flip else "Zpět na líc"
	flip.pressed.connect(func() -> void:
		_flip = not _flip
		GameState.play_2d("paper", -12.0)
		_redraw())
	hb.add_child(flip)
	if e["kind"] == "tape":
		var play := Button.new()
		play.text = "Přehrát úsek znovu"
		play.pressed.connect(func() -> void: GameState.play_2d("tape_start", -8.0))
		hb.add_child(play)
	right.add_child(hb)
	right.add_child(_label("Moje poznámka (kdy a proč mi to přestalo sedět):", 15, SOFT))
	var note := LineEdit.new()
	note.text = f.notes.get(_sel, "")
	note.placeholder_text = "Napiš vlastní poznámku…"
	note.text_changed.connect(func(t: String) -> void: f.notes[_sel] = t)
	right.add_child(note)


func _sheet(text: String, back: bool) -> Control:
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = PAPER.darkened(0.08 if back else 0.0)
	sb.set_content_margin_all(16)
	sb.set_corner_radius_all(2)
	pc.add_theme_stylebox_override("panel", sb)
	var l := _para(("RUB:  " if back else "") + text, 20, INK)
	l.add_theme_font_override("font", _mono)
	pc.add_child(l)
	return pc


func _portrait(p: Dictionary) -> Control:
	var cr := ColorRect.new()
	cr.custom_minimum_size = Vector2(46, 46)
	cr.color = Color.from_hsv(float(p.get("tint", 0)) / 360.0, 0.25, 0.4)
	var l := _label(String(p["name"]).substr(0, 1) + String(p["short"]).substr(0, 1), 20, LIGHT, _bold)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cr.add_child(l)
	return cr


func _draw_osoby() -> void:
	var known: Array = f.known_persons()
	var v: Dictionary = f.c["victim"]
	_add(_label("Oběť: %s – %s" % [v["name"], v["role"]], 20, AMBER, _bold))
	if known.is_empty():
		_add(_para("Jména dalších lidí poznáš z podkladů – soupisu, záznamů a výpovědí.", 18, SOFT))
		return
	for p: Dictionary in known:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		row.add_child(_portrait(p))
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_child(_label("%s  ·  %s" % [p["name"], p["role"]], 21, LIGHT, _bold))
		if f.heard.has(p["id"]):
			for line: String in p["statement"]:
				col.add_child(_para("„%s“" % line, 17, SOFT))
		else:
			col.add_child(_para("Výpověď zatím nemáš. Spoj se přes služební linku.", 16, SOFT))
		for k: String in f.asked:
			if k.begins_with(p["id"] + "|"):
				var evid := k.get_slice("|", 1)
				col.add_child(_para("K podkladu „%s“: „%s“" % [f.ev(evid)["title"], f.asked[k]], 16, MINT))
		row.add_child(col)
		_add(row)
		_add(HSeparator.new())


func _draw_osa() -> void:
	_add(_para("Časové údaje z nalezených podkladů. Co spolu souvisí, rozhoduješ ty – osa jen řadí, co je kde napsané.", 17, SOFT))
	var rows := []
	for e: Dictionary in f.found_evidence():
		for fa: Dictionary in e["facts"]:
			match String(fa["t"]):
				"window":
					rows.append([fa["window"], "%s: událost v intervalu %s" % [e["title"], fa["window"]]])
				"alibi":
					var nm: Array = (fa["persons"] as Array).map(func(pid: String) -> String: return f.person(pid)["name"])
					rows.append([fa["window"], "%s: jinde po celý interval – %s" % [e["title"], ", ".join(nm)]])
	if rows.is_empty():
		_add(_para("Zatím žádný časový údaj.", 18, SOFT))
		return
	rows.sort_custom(func(a: Array, b: Array) -> bool: return String(a[0]) < String(b[0]))
	var last := ""
	for r: Array in rows:
		if r[0] != last:
			_add(_label(r[0], 22, AMBER, _bold))
			last = r[0]
		_add(_para("   " + r[1], 17, LIGHT))


func _draw_links() -> void:
	var list: Array = f.found_evidence()
	_add(_para("Polož dva podklady vedle sebe a rozhodni, jestli se podporují, odporují si, nebo je to zatím nejasné. Rozhodnutí můžeš kdykoli odvolat.", 17, SOFT))
	if list.size() < 2:
		_add(_para("Potřebuješ aspoň dva podklady.", 18, SOFT))
		return
	var hb := HBoxContainer.new()
	hb.add_child(_picker(list, _link_a, func(id: String) -> void: _link_a = id))
	hb.add_child(_picker(list, _link_b, func(id: String) -> void: _link_b = id))
	_add(hb)
	if _link_a != "" and _link_b != "" and _link_a != _link_b:
		var cmp := HBoxContainer.new()
		cmp.add_theme_constant_override("separation", 12)
		for id: String in [_link_a, _link_b]:
			var s := _sheet(f.ev(id)["front"], false)
			s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			cmp.add_child(s)
		_add(cmp)
		var vb := HBoxContainer.new()
		for v: String in ["podporuje", "odporuje", "zatím nejasné"]:
			var b := Button.new()
			b.text = v.capitalize()
			b.pressed.connect(func() -> void:
				f.link(_link_a, _link_b, v)
				_status.text = "Zapsáno do souvislostí.")
			vb.add_child(b)
		_add(vb)
	_add(HSeparator.new())
	for i in f.links.size():
		var l: Dictionary = f.links[i]
		var row := HBoxContainer.new()
		row.add_child(_para("„%s“ – %s – „%s“" % [f.ev(l["a"])["title"], l["verdict"], f.ev(l["b"])["title"]], 17, LIGHT))
		var x := Button.new()
		x.text = "Odvolat"
		x.pressed.connect(func() -> void: f.unlink(i))
		row.add_child(x)
		_add(row)


func _picker(list: Array, current: String, on_pick: Callable) -> OptionButton:
	var ob := OptionButton.new()
	ob.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ob.add_item("– vyber podklad –")
	ob.set_item_metadata(0, "")
	var i := 1
	for e: Dictionary in list:
		ob.add_item(e["title"])
		ob.set_item_metadata(i, e["id"])
		if e["id"] == current:
			ob.select(i)
		i += 1
	ob.item_selected.connect(func(idx: int) -> void:
		on_pick.call(String(ob.get_item_metadata(idx)))
		_redraw())
	return ob


func _draw_lab() -> void:
	var samples: Array = f.found_evidence().filter(func(e: Dictionary) -> bool: return e["kind"] == "sample")
	if samples.is_empty():
		_add(_para("Nemáš žádný odebraný vzorek. Stopu na místě činu odeber odběrovou sadou (E) a přines ji sem.", 19, SOFT))
		return
	_add(_para("Vyber vzorek a referenční kartu. Terminál porovná tři fiktivní znaky. Shoda určí původ vzorku – ne čas ani důvod, proč se na místo dostal.", 17, SOFT))
	var hb := HBoxContainer.new()
	var so := OptionButton.new()
	for i in samples.size():
		so.add_item("Vzorek %s – %s" % [samples[i].get("code", "A"), f.room_name(samples[i]["room"])])
		so.set_item_metadata(i, samples[i]["id"])
	if _sample == "":
		_sample = samples[0]["id"]
	so.item_selected.connect(func(i: int) -> void: _sample = String(so.get_item_metadata(i)))
	hb.add_child(so)
	_add(hb)
	var cards := [["victim", f.c["victim"]["name"] + " (oběť)"]]
	for p: Dictionary in f.known_persons():
		cards.append([p["id"], p["name"]])
	var a: Array = f.sample_profile(_sample)
	_add(_label("VZOREK %s:   [ %s | %s | %s ]" % [f.ev(_sample).get("code", "A"), a[0], a[1], a[2]], 22, AMBER, _mono))
	var grid := GridContainer.new()
	grid.columns = 3
	for card: Array in cards:
		var pr: Array = f.profile(card[0])
		grid.add_child(_label(card[1], 18, LIGHT))
		grid.add_child(_label("[ %s | %s | %s ]" % pr, 18, SOFT, _mono))
		var b := Button.new()
		b.text = "Porovnat"
		b.pressed.connect(func() -> void:
			var r: Dictionary = f.lab_compare(_sample, card[0])
			GameState.play_2d("keypad_beep" if r["ok"] else "keypad_err", -12.0)
			_status.text = r["text"])
		grid.add_child(b)
	_add(grid)
	if not f.known_persons().size():
		_add(_para("Karty dalších lidí se objeví, až poznáš jejich jména.", 16, SOFT))
	_add(HSeparator.new())
	for t: String in f.lab_log.slice(maxi(0, f.lab_log.size() - 4)):
		_add(_para("· " + t, 16, SOFT))


func _draw_zaver() -> void:
	if f.solved:
		_add(_label("Spis je uzavřený a podepsaný.", 24, MINT, _bold))
		_add(_para(f.c["story"], 20, LIGHT))
		_add(_para(f.c["consequence"], 20, AMBER))
		_add(_para("Rozhodný rozpor: " + f.c["decisive"], 17, SOFT))
		var hb := HBoxContainer.new()
		for a: Array in [["novy", "Nový případ"], ["spis", "Zobrazit spis"], ["menu", "Návrat na oddělení"]]:
			var b := Button.new()
			b.text = a[1]
			b.pressed.connect(func() -> void:
				if a[0] == "spis":
					_tab = "stopy"
					_redraw()
				else:
					finished_requested.emit(a[0]))
			hb.add_child(b)
		_add(hb)
		return
	_add(_para("Závěrečný protokol. Odpověz na čtyři otázky a přilož aspoň dva podklady z různých pramenů. Hodnotí se jen to, co jsi skutečně doložil.", 17, SOFT))
	var known: Array = f.known_persons()
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	var opts := {
		"who": known.map(func(p: Dictionary) -> Array: return [p["id"], p["name"]]),
		"place": (f.c["places"] as Array).map(func(r: String) -> Array: return [r, f.room_name(r)]),
		"window": (f.c["windows"] as Array).map(func(w: String) -> Array: return [w, w]),
		"dispute": (f.c["disputes"] as Array).map(func(d: Dictionary) -> Array: return [d["id"], d["text"]]),
	}
	var labels := {"who": "Kdo to byl?", "place": "Kde k činu došlo?", "window": "V jakém intervalu?", "dispute": "O jaký spor šlo?"}
	for k: String in ["who", "place", "window", "dispute"]:
		grid.add_child(_label(labels[k], 19, LIGHT, _bold))
		var ob := OptionButton.new()
		ob.add_item("– nevybráno –")
		ob.set_item_metadata(0, "")
		var i := 1
		for o: Array in opts[k]:
			ob.add_item(o[1])
			ob.set_item_metadata(i, o[0])
			if o[0] == _acc[k]:
				ob.select(i)
			i += 1
		ob.item_selected.connect(func(idx: int) -> void: _acc[k] = String(ob.get_item_metadata(idx)))
		grid.add_child(ob)
	_add(grid)
	_add(_label("Přiložené podklady:", 19, LIGHT, _bold))
	var flow := HFlowContainer.new()
	for e: Dictionary in f.found_evidence():
		var cb := CheckBox.new()
		cb.text = e["title"]
		cb.button_pressed = e["id"] in _acc["support"]
		cb.toggled.connect(func(on: bool) -> void:
			if on and not e["id"] in _acc["support"]:
				_acc["support"].append(e["id"])
			elif not on:
				_acc["support"].erase(e["id"]))
		flow.add_child(cb)
	_add(flow)
	var sign := Button.new()
	sign.text = "Podepsat závěrečný protokol"
	sign.pressed.connect(func() -> void:
		var r: Dictionary = f.evaluate(_acc["who"], _acc["place"], _acc["window"], _acc["dispute"], _acc["support"])
		_status.text = r["text"]
		if r["ok"]:
			GameState.play_2d("nurse_bell", -14.0, 0.85)
			_redraw()
		else:
			GameState.play_2d("keypad_err", -12.0))
	_add(sign)
	for at: Dictionary in f.attempts.slice(maxi(0, f.attempts.size() - 3)):
		_add(_para("· Předchozí pokus: " + at["text"], 15, SOFT))


func _draw_vyslech() -> void:
	var known: Array = f.known_persons()
	if known.is_empty():
		_add(_para("Na lince ti nikdo neodpoví, dokud nevíš, koho hledat. Jména najdeš v soupisu na recepci.", 19, SOFT))
		return
	_add(_para("Vyber člověka. Jeho výpověď je přepsaná; předložením nalezeného podkladu otevřeš navazující otázku. Pořadí otázek původní záznam nemění.", 17, SOFT))
	var row := HFlowContainer.new()
	for p: Dictionary in known:
		var b := Button.new()
		b.text = p["name"]
		b.toggle_mode = true
		b.button_pressed = _person == p["id"]
		b.pressed.connect(func() -> void:
			_person = p["id"]
			f.hear(p["id"])
			GameState.play_2d("phone_ring", -22.0, 1.3)
			_redraw())
		row.add_child(b)
	_add(row)
	if _person == "":
		return
	var p: Dictionary = f.person(_person)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 12)
	hb.add_child(_portrait(p))
	hb.add_child(_label("%s – %s" % [p["name"], p["role"]], 24, LIGHT, _bold))
	_add(hb)
	for line: String in p["statement"]:
		_add(_para("[%s]  „%s“" % [p["short"], line], 19, PAPER))
	for k: String in f.asked:
		if k.begins_with(_person + "|"):
			_add(_para("[%s, k „%s“]  „%s“" % [p["short"], f.ev(k.get_slice("|", 1))["title"], f.asked[k]], 18, MINT))
	_add(HSeparator.new())
	_add(_label("Předložit podklad:", 18, LIGHT, _bold))
	var flow := HFlowContainer.new()
	for e: Dictionary in f.found_evidence():
		var key := "%s|%s" % [_person, e["id"]]
		var b := Button.new()
		b.text = ("✓ " if f.asked.has(key) else "") + e["title"]
		b.pressed.connect(func() -> void:
			f.ask(_person, e["id"])
			_redraw())
		flow.add_child(b)
	_add(flow)


# ------------------------------------------------------------ pomocné
func _add(c: Control) -> void:
	_page.add_child(c)


func _label(t: String, size: int, col: Color, font: Font = null) -> Label:
	var l := Label.new()
	l.text = t
	_fmt(l, size, col, font)
	return l


func _para(t: String, size: int, col: Color) -> Label:
	var l := _label(t, size, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.custom_minimum_size.x = 200
	return l


func _fmt(l: Label, size: int, col: Color, font: Font = null) -> void:
	l.add_theme_font_size_override("font_size", _sz(size))
	l.add_theme_color_override("font_color", col)
	if font:
		l.add_theme_font_override("font", font)


func _theme() -> Theme:
	var t := Theme.new()
	t.default_font = load(FONT_BASE + "LiberationSans-Regular.ttf")
	t.default_font_size = _sz(18)
	var n := StyleBoxFlat.new()
	n.bg_color = WELL
	n.border_color = EDGE
	n.set_border_width_all(1)
	n.set_corner_radius_all(3)
	n.content_margin_left = 12
	n.content_margin_right = 12
	n.content_margin_top = 6
	n.content_margin_bottom = 6
	var hv := n.duplicate() as StyleBoxFlat
	hv.bg_color = WELL.lightened(0.12)
	hv.border_color = MINT
	var pr := n.duplicate() as StyleBoxFlat
	pr.bg_color = Color("#2d5249")
	pr.border_color = MINT
	for cls: String in ["Button", "OptionButton"]:
		t.set_stylebox("normal", cls, n)
		t.set_stylebox("hover", cls, hv)
		t.set_stylebox("pressed", cls, pr)
		t.set_stylebox("focus", cls, hv)
		t.set_color("font_color", cls, LIGHT)
		t.set_color("font_hover_color", cls, Color.WHITE)
		t.set_color("font_pressed_color", cls, MINT)
	t.set_color("font_color", "Label", LIGHT)
	t.set_color("font_color", "CheckBox", LIGHT)
	var le := n.duplicate() as StyleBoxFlat
	le.bg_color = Color("#0e1b1a")
	t.set_stylebox("normal", "LineEdit", le)
	t.set_color("font_color", "LineEdit", LIGHT)
	return t
