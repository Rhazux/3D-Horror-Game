class_name CaseMenu
extends Control
## Služebna: volba obtížnosti, převzetí spisu (briefing) a archiv spisů.

const G := preload("res://scripts/cases/case_generator.gd")
const CaseFileScript := preload("res://scripts/cases/case_file.gd")
const INK := Color("#192c29")
const PAPER := Color("#e8e3d4")
const SHELL := Color("#132423")
const WELL := Color("#1c3431")
const EDGE := Color("#536b60")
const LIGHT := Color("#f2f1e7")
const SOFT := Color("#bfd0bf")
const MINT := Color("#a9e8c7")
const AMBER := Color("#ffcc8e")

static var open_new_on_menu := false
static var prepared: Dictionary = {}     # připravený spis (opakované otevření náhledu = stejný obsah)

signal closed

var _level := 0
var _panel := PanelContainer.new()
var _body := VBoxContainer.new()
var _busy := false
var _transcript := false
var _bold: Font
var _mono: Font


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_bold = load("res://assets/fonts/LiberationSans-Bold.ttf")
	_mono = load("res://assets/fonts/LiberationMono-Regular.ttf")
	theme = _theme()
	var shade := ColorRect.new()
	shade.color = Color(0.0, 0.02, 0.02, 0.78)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	add_child(_panel)
	var sb := StyleBoxFlat.new()
	sb.bg_color = SHELL
	sb.border_color = EDGE
	sb.set_border_width_all(1)
	sb.border_width_top = 3
	sb.set_content_margin_all(22)
	_panel.add_theme_stylebox_override("panel", sb)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_panel.add_child(sc)
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 12)
	sc.add_child(_body)
	resized.connect(_fit)
	_fit()
	_level = GameState.last_level if GameState.last_level >= 0 else 0


func _fit() -> void:
	var vp := get_viewport_rect().size
	var w := minf(vp.x - 80, 1160)
	_panel.position = Vector2((vp.x - w) * 0.5, 36)
	_panel.size = Vector2(w, vp.y - 72)


func _unhandled_input(e: InputEvent) -> void:
	if visible and e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


func _close() -> void:
	closed.emit()
	queue_free()


func _clear() -> void:
	for ch in _body.get_children():
		ch.queue_free()


# ------------------------------------------------------------ volba obtížnosti
func show_difficulty() -> void:
	_clear()
	_add(_label("NOVÝ PŘÍPAD", 40, LIGHT, _bold))
	_add(_para("Vyber obtížnost. Kliknutí jen změní náhled – spis vznikne až po potvrzení. Při první službě doporučujeme Začátečníka.", 18, SOFT))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_add(row)
	for i in CaseLibrary.LEVELS.size():
		var lv: Dictionary = CaseLibrary.LEVELS[i]
		var b := Button.new()
		b.toggle_mode = true
		b.button_pressed = i == _level
		b.custom_minimum_size = Vector2(250, 120)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.text = "%s%s\n%d podezřelí · %d místností\nzavádějící linie: %d\n%s" % [lv["name"], "  (doporučeno)" if i == 0 and GameState.last_level < 0 else "", lv["suspects"], lv["rooms"], lv["decoys"], lv["time"]]
		b.pressed.connect(func() -> void:
			_level = i
			show_difficulty())
		row.add_child(b)
	var lv: Dictionary = CaseLibrary.LEVELS[_level]
	_add(_label(lv["name"], 30, AMBER, _bold))
	_add(_para(lv["text"], 20, LIGHT))
	_add(_para("Nápověda: " + lv["hint"], 17, SOFT))
	_add(_para("Prostor: servisní vestibul a %d místností s vyšetřovacím obsahem. Délka první služby je odhad (%s) – nic neběží na čas a čtení se nepenalizuje. Spis jde kdykoli odložit a vrátit se." % [lv["rooms"], lv["time"]], 17, SOFT))
	_add(HSeparator.new())
	_add(_label("Přístupnost (platí pro všechny obtížnosti)", 18, LIGHT, _bold))
	var acc := HFlowContainer.new()
	acc.add_theme_constant_override("h_separation", 18)
	for opt: Array in [["Titulky se zdrojem", GameState.subtitles, func(v: bool) -> void: GameState.subtitles = v],
			["Větší písmo", GameState.text_large, func(v: bool) -> void: GameState.text_large = v],
			["Klidný režim (méně blikání a lekaček)", GameState.calm_motion, func(v: bool) -> void:
				GameState.calm_motion = v
				GameState.horror = 0 if v else 1]]:
		var cb := CheckBox.new()
		cb.text = opt[0]
		cb.button_pressed = opt[1]
		cb.toggled.connect(func(v: bool) -> void:
			(opt[2] as Callable).call(v)
			GameState.save_settings())
		acc.add_child(cb)
	_add(acc)
	var bh := HBoxContainer.new()
	bh.add_theme_constant_override("separation", 14)
	var ok := Button.new()
	ok.text = "Převzít spis (%s)" % lv["name"]
	ok.pressed.connect(_confirm_level)
	bh.add_child(ok)
	var back := Button.new()
	back.text = "Zpět"
	back.pressed.connect(_close)
	bh.add_child(back)
	_add(bh)
	ok.grab_focus.call_deferred()


func _confirm_level() -> void:
	if _busy:
		return
	_busy = true
	GameState.last_level = _level
	GameState.save_settings()
	if prepared.is_empty() or int(prepared["level"]) != _level:
		var log := []
		var seed_v := randi() % 33554432
		var c := G.generate_new(_level, seed_v, G.load_history(), log)
		CaseSession.gen_log = log
		if c.is_empty():
			_busy = false
			_add(_para("Spis se nepodařilo sestavit. Diagnostika: " + "; ".join(log), 16, AMBER))
			return
		prepared = c
	_busy = false
	show_briefing(prepared)


# ------------------------------------------------------------ převzetí spisu
func show_briefing(c: Dictionary) -> void:
	_clear()
	var lv: Dictionary = CaseLibrary.LEVELS[int(c["level"])]
	_add(_label("SPIS %s   ·   %s   ·   %s" % [c["code"], lv["name"], c["layout_name"]], 15, MINT, _mono))
	_add(_label(String(c["title"]).to_upper(), 42, LIGHT, _bold))
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 22)
	_add(top)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 10)
	top.add_child(col)
	col.add_child(_para("Hlášení přijala služba v noci události. Dnešní návštěva: %s." % Time.get_date_string_from_system(), 16, SOFT))
	col.add_child(_para("Oběť: %s, %s." % [c["victim"]["name"], c["victim"]["role"]], 20, LIGHT))
	col.add_child(_para("Proč se spis znovu otevírá: " + c["reason"], 18, SOFT))
	col.add_child(_para("Známá věta: " + c["known"], 18, SOFT))
	col.add_child(_para("Otevřená otázka: " + c["open"], 20, AMBER))
	if int(c["level"]) <= 1:
		col.add_child(_para("První úkol: " + c["first_task"], 18, MINT))
	if c.get("repeat_admitted", false):
		col.add_child(_para("Upozornění: dostupné originální varianty pro tuto obtížnost jsou vyčerpané, tento spis se podobá nedávnému.", 15, AMBER))
	var mapbox := VBoxContainer.new()
	mapbox.add_child(_label("Známá část budovy", 16, SOFT))
	var m := _MiniMap.new()
	m.case_data = c
	m.custom_minimum_size = Vector2(300, 240)
	mapbox.add_child(m)
	mapbox.add_child(_para("Dorazíš do: %s → %s" % [c["room_names"]["V"], c["room_names"]["R"]], 16, MINT))
	top.add_child(mapbox)
	if _transcript:
		var pc := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = PAPER
		sb.set_content_margin_all(14)
		pc.add_theme_stylebox_override("panel", sb)
		var l := _para("PŘEPIS HLÁŠENÍ\n\n" + c["report"], 19, INK)
		l.add_theme_font_override("font", _mono)
		pc.add_child(l)
		_add(pc)
	var bh := HBoxContainer.new()
	bh.add_theme_constant_override("separation", 12)
	var play := Button.new()
	play.text = "Přehrát hlášení"
	play.pressed.connect(func() -> void: _play_report(c))
	bh.add_child(play)
	var read := Button.new()
	read.text = "Přečíst přepis" if not _transcript else "Skrýt přepis"
	read.pressed.connect(func() -> void:
		_transcript = not _transcript
		show_briefing(c))
	bh.add_child(read)
	var go := Button.new()
	go.text = "Vstoupit do nemocnice"
	go.pressed.connect(func() -> void:
		if _busy:
			return
		_busy = true
		go.disabled = true
		_enter(c))
	bh.add_child(go)
	var back := Button.new()
	back.text = "Zpět"
	back.pressed.connect(show_difficulty)
	bh.add_child(back)
	_add(bh)
	_add(_para("Kód spisu můžeš zkopírovat a později si stejný spis zahrát znovu (Archiv spisů). Kód neprozrazuje řešení.", 15, SOFT))
	go.grab_focus.call_deferred()


func _play_report(c: Dictionary) -> void:
	GameState.play_2d("phone_ring", -20.0, 1.25)
	var sentences: PackedStringArray = String(c["report"]).split(". ")
	var cap := _para("", 20, AMBER)
	_add(cap)
	for s in sentences:
		if not is_inside_tree():
			return
		cap.text = "[Hlášení služby]  " + s.strip_edges() + ("" if s.ends_with(".") else ".")
		GameState.play_2d("sheet_rustle", -26.0)
		await get_tree().create_timer(clampf(s.length() * 0.06, 2.0, 6.0)).timeout
	if is_instance_valid(cap):
		cap.text = "[Hlášení služby]  Konec hlášení."


func _enter(c: Dictionary) -> void:
	# rozehraný spis se před založením dalšího odloží do archivu
	CaseSession.shelve_current()
	G.push_history(c)
	CaseSession.pending_case = c
	prepared = {}
	GameState.change_scene("res://scenes/case_game.tscn")


# ------------------------------------------------------------ archiv
func show_archive() -> void:
	_clear()
	_add(_label("ARCHIV SPISŮ", 40, LIGHT, _bold))
	var a := CaseSession.archive()
	if a.is_empty():
		_add(_para("Archiv je zatím prázdný.", 18, SOFT))
	for x: Dictionary in a:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		var lvn: String = CaseLibrary.LEVELS[int(x.get("level", 0))]["name"]
		var t := _para("%s  ·  %s  ·  %s  ·  %s  ·  podkladů %d  ·  %s" % [x["code"], x["title"], lvn, x["status"], int(x.get("found", 0)), String(x.get("date", "")).left(16)], 17, LIGHT)
		row.add_child(t)
		if x["status"] == "rozpracovaný" and not (x.get("save", {}) as Dictionary).is_empty():
			var b := Button.new()
			b.text = "Pokračovat"
			b.pressed.connect(func() -> void:
				CaseSession.shelve_current()
				CaseSession.pending_save = x["save"]
				GameState.change_scene("res://scenes/case_game.tscn"))
			row.add_child(b)
		var r := Button.new()
		r.text = "Hrát znovu (známé řešení)"
		r.pressed.connect(func() -> void: _open_code(x["code"]))
		row.add_child(r)
		_add(row)
		for n: String in x.get("notes", []):
			_add(_para("    poznámka: „%s“" % n, 15, SOFT))
	_add(HSeparator.new())
	_add(_label("Otevřít spis podle kódu", 20, LIGHT, _bold))
	var hb := HBoxContainer.new()
	var le := LineEdit.new()
	le.placeholder_text = "např. S13-ABCDE-A"
	le.custom_minimum_size.x = 300
	hb.add_child(le)
	var ob := Button.new()
	ob.text = "Otevřít"
	ob.pressed.connect(func() -> void: _open_code(le.text))
	hb.add_child(ob)
	_add(hb)
	var back := Button.new()
	back.text = "Zpět"
	back.pressed.connect(_close)
	_add(back)


func _open_code(code: String) -> void:
	var c := G.from_code(code)
	if c.is_empty() or c.has("error"):
		_add(_para(c.get("error", "Neplatný kód spisu."), 17, AMBER))
		return
	show_briefing(c)


# ------------------------------------------------------------ pomocné
func _add(c: Control) -> void:
	_body.add_child(c)


func _label(t: String, size: int, col: Color, font: Font = null) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", size + (4 if GameState.text_large else 0))
	l.add_theme_color_override("font_color", col)
	if font:
		l.add_theme_font_override("font", font)
	return l


func _para(t: String, size: int, col: Color) -> Label:
	var l := _label(t, size, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.custom_minimum_size.x = 260
	return l


func _theme() -> Theme:
	var t := Theme.new()
	t.default_font = load("res://assets/fonts/LiberationSans-Regular.ttf")
	t.default_font_size = 19 + (4 if GameState.text_large else 0)
	var n := StyleBoxFlat.new()
	n.bg_color = WELL
	n.border_color = EDGE
	n.set_border_width_all(1)
	n.set_corner_radius_all(3)
	n.set_content_margin_all(10)
	var hv := n.duplicate() as StyleBoxFlat
	hv.bg_color = WELL.lightened(0.12)
	hv.border_color = MINT
	var pr := n.duplicate() as StyleBoxFlat
	pr.bg_color = Color("#2d5249")
	pr.border_color = AMBER
	pr.set_border_width_all(2)
	t.set_stylebox("normal", "Button", n)
	t.set_stylebox("hover", "Button", hv)
	t.set_stylebox("pressed", "Button", pr)
	t.set_stylebox("focus", "Button", hv)
	t.set_color("font_color", "Button", LIGHT)
	t.set_color("font_pressed_color", "Button", AMBER)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_color", "Label", LIGHT)
	t.set_color("font_color", "CheckBox", LIGHT)
	var le := n.duplicate() as StyleBoxFlat
	le.bg_color = Color("#0e1b1a")
	t.set_stylebox("normal", "LineEdit", le)
	return t


## Orientační mapa: známý je jen vestibul a první místnost, zbytek budovy jako obrys.
class _MiniMap extends Control:
	var case_data: Dictionary

	func _draw() -> void:
		var plan: Dictionary = CaseLibrary.PLANS[case_data["layout"]]
		var roles: Array = case_data["roles"]
		var maxx := 0
		var maxy := 0
		for r: String in roles:
			maxx = maxi(maxx, int(plan["points"][r][0]))
			maxy = maxi(maxy, int(plan["points"][r][1]))
		var cell := minf(size.x / (maxx + 1), size.y / (maxy + 1)) - 4
		var font := ThemeDB.fallback_font
		for r: String in roles:
			var p: Array = plan["points"][r]
			var rect := Rect2(Vector2(int(p[0]), int(p[1])) * (cell + 4), Vector2(cell, cell))
			var known: bool = r in ["V", "R"]
			draw_rect(rect, Color(0.66, 0.91, 0.78, 0.25) if known else Color(1, 1, 1, 0.05))
			draw_rect(rect, Color(0.66, 0.91, 0.78, 0.9) if known else Color(1, 1, 1, 0.18), false, 1.5)
			var label: String = case_data["room_names"][r] if known else "?"
			draw_multiline_string(font, rect.position + Vector2(5, 16), label, HORIZONTAL_ALIGNMENT_LEFT, cell - 10, 12, 4, Color(0.95, 0.95, 0.9))
			if r == "V":
				draw_circle(rect.get_center() + Vector2(0, 10), 5, Color(1.0, 0.8, 0.55))
