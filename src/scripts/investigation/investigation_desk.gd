extends Control
## Terénní zápisník a archivní terminál sdílejí tentýž spis.
## Pohyb hráče, pauzu a zachycení myši spravuje nadřazená scéna.
signal closed

const INK := Color("#192c29")
const PAPER := Color("#e8e3d4")
const PAPER_MUTED := Color("#455a52")
const SHELL := Color("#132423")
const WELL := Color("#1c3431")
const EDGE := Color("#536b60")
const LIGHT := Color("#f2f1e7")
const SOFT := Color("#bfd0bf")
const MINT := Color("#a9e8c7")
const AMBER := Color("#ffcc8e")
const TABS := {"journal": "Stopy", "people": "Kartotéka", "lab": "Laboratoř", "links": "Souvislosti", "verdict": "Závěr"}
const FONT_BASE := "res://assets/fonts/"

var _case
var _panel := PanelContainer.new()
var _scroll := ScrollContainer.new()
var _page := VBoxContainer.new()
var _tabs := HFlowContainer.new()
var _status := Label.new()
var _context := Label.new()
var _close := Button.new()
var _tab_buttons := {}
var _terminal := false
var _tab := "journal"
var _evidence := ""
var _person := ""
var _sample := ""
var _reference := ""
var _link := ""
var _left := ""
var _right := ""
var _accused := ""
var _refresh_pending := false
var _bold: Font
var _mono: Font


func setup(case_model) -> void:
	if _case != null and _case.changed.is_connected(_schedule_refresh):
		_case.changed.disconnect(_schedule_refresh)
	_case = case_model
	_case.changed.connect(_schedule_refresh)


func _ready() -> void:
	hide()
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = _desk_theme()
	var shade := ColorRect.new()
	shade.color = Color(0.018, 0.036, 0.036, 0.76)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_panel)
	var shell := _box(SHELL, 21, 16)
	shell.border_color = EDGE
	shell.set_border_width_all(1)
	shell.border_width_top = 3
	_panel.add_theme_stylebox_override("panel", shell)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	_panel.add_child(layout)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	layout.add_child(header)
	var title_stack := VBoxContainer.new()
	title_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_stack.add_theme_constant_override("separation", 2)
	header.add_child(title_stack)
	title_stack.add_child(_context)
	_format(_context, 14, MINT, _mono)
	title_stack.add_child(_label("Spis pacienta Nováka", 35, LIGHT, _bold))
	_close.text = "Zavřít"
	_close.tooltip_text = "Zavřít spis (Esc)"
	_close.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(_close)
	_close.pressed.connect(close_desk)
	layout.add_child(_tabs)
	for id in TABS:
		var button := Button.new()
		button.text = TABS[id]
		button.toggle_mode = true
		button.pressed.connect(_switch_tab.bind(id))
		_tabs.add_child(button)
		_tab_buttons[id] = button
	layout.add_child(HSeparator.new())
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.follow_focus = true
	layout.add_child(_scroll)
	_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_page.add_theme_constant_override("separation", 12)
	_scroll.add_child(_page)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_format(_status, 18, MINT)
	layout.add_child(_status)
	resized.connect(_fit_panel)
	_panel.minimum_size_changed.connect(_fit_panel.call_deferred)
	_fit_panel()


func open_desk(at_terminal: bool = false) -> void:
	if _case == null:
		return
	_terminal = at_terminal
	_tab = "lab" if at_terminal and not _case.solved else "journal"
	_reference = ""
	_accused = ""
	_context.text = "NEMOCNIČNÍ TERMINÁL" if _terminal else "TERÉNNÍ ZÁPISNÍK"
	_status.hide()
	show()
	_redraw()
	_fit_panel.call_deferred()
	_tab_buttons[_tab].grab_focus()
	_scroll.scroll_vertical = 0


func open_entry(entry: String) -> void:
	if _case == null or not _case.has_evidence(entry):
		return
	if not visible:
		open_desk(false)
	_tab = "journal"
	_status.hide()
	_choose_record(entry)
	_scroll.scroll_vertical = 0


func close_desk() -> void:
	if visible:
		hide()
		closed.emit()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel") or (InputMap.has_action("journal") and event.is_action_pressed("journal")):
		get_viewport().set_input_as_handled()
		close_desk()


func _fit_panel() -> void:
	var inset := 12.0 if size.x < 700.0 or size.y < 550.0 else 34.0
	var extent := Vector2(minf(1010.0, size.x - 2.0 * inset), minf(765.0, size.y - 2.0 * inset))
	_panel.position = ((size - extent) / 2.0).floor()
	_panel.size = extent


func _switch_tab(id: String) -> void:
	_tab = id
	_status.hide()
	_redraw()
	_scroll.scroll_vertical = 0


func _schedule_refresh() -> void:
	if visible and not _refresh_pending:
		_refresh_pending = true
		_flush.call_deferred()


func _flush() -> void:
	_refresh_pending = false
	if visible:
		var old_focus := get_viewport().gui_get_focus_owner()
		var action_caption := ""
		if old_focus is Button and _page.is_ancestor_of(old_focus):
			action_caption = old_focus.text
		_redraw()
		if not action_caption.is_empty():
			for button in _page.find_children("*", "Button", true, false):
				if button.text == action_caption and not button.disabled:
					button.grab_focus()
					return
			_tab_buttons[_tab].grab_focus()


func _redraw() -> void:
	for child in _page.get_children():
		_page.remove_child(child)
		child.queue_free()
	for id in _tab_buttons:
		_tab_buttons[id].set_pressed_no_signal(id == _tab)
	match _tab:
		"journal": _journal_page()
		"people": _people_page()
		"lab": _lab_page()
		"links": _links_page()
		"verdict": _verdict_page()


func _journal_page() -> void:
	var records := _records()
	_page.add_child(_label("Zajištěné stopy (%d)" % records.size(), 25, LIGHT, _bold))
	if records.is_empty():
		_copy("Ve spisu zatím chybí první nález. Záznam se přidá při prohlídce předmětu nebo při odběru vzorku.")
	else:
		if not records.has(_evidence):
			_evidence = records.keys().back()
		var document_parent: Container = _page
		if records.size() > 1 and _panel.size.x >= 760.0:
			var columns := HBoxContainer.new()
			columns.add_theme_constant_override("separation", 16)
			_page.add_child(columns)
			var index := VBoxContainer.new()
			index.custom_minimum_size.x = 228.0
			columns.add_child(index)
			for id in records:
				var button := Button.new()
				button.text = records[id]
				button.alignment = HORIZONTAL_ALIGNMENT_LEFT
				button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				button.toggle_mode = true
				button.set_pressed_no_signal(id == _evidence)
				button.set_meta("field", id)
				button.pressed.connect(_choose_record.bind(id))
				index.add_child(button)
			document_parent = VBoxContainer.new()
			document_parent.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			columns.add_child(document_parent)
		else:
			_selector(_page, "Otevřít záznam", records, _evidence, _choose_record)
		var entry: Dictionary = _case.EVIDENCE[_evidence]
		_document(entry["room"] + "  /  " + entry["kind"], entry["title"], entry["text"], document_parent)
		if _terminal and _case.SAMPLES.has(_evidence):
			_action(document_parent, "Porovnat tento vzorek", func() -> void:
				_sample = _evidence
				_switch_tab("lab")
				_tab_buttons[_tab].grab_focus())

	_action(_page, "Vyžádat vodítko", func() -> void: _feedback(_case.next_hint(), true))


func _choose_record(id: String) -> void:
	_evidence = id
	var field := id if _records().size() > 1 and _panel.size.x >= 760.0 else "Otevřít záznam"
	_redraw_and_focus(field)


func _people_page() -> void:
	_page.add_child(_label("Osobní karty", 25, LIGHT, _bold))
	var people := _people_names()
	if not people.has(_person):
		_person = people.keys().front()
	_selector(_page, "Osoba", people, _person, func(id: String) -> void:
		_person = id
		_redraw_and_focus("Osoba"))
	var file: Dictionary = _case.PEOPLE[_person]
	_document(file["role"], file["name"], file["text"])
	if _terminal:
		_field(_page, "Referenční profil v archivu", str(_case.PROFILES[_person]))
	else:
		_copy("Referenční profily jsou přístupné na nemocničním terminálu.")


func _lab_page() -> void:
	_page.add_child(_label("Porovnání krevních vzorků", 25, LIGHT, _bold))
	if not _terminal:
		_copy("K porovnání vzorků otevři nemocniční terminál. Výsledek se přepíše do zápisníku a můžeš si ho znovu otevřít v terénu.")
		return
	var samples := {}
	for id in _case.SAMPLES:
		if _case.has_evidence(id):
			samples[id] = _case.SAMPLES[id]["title"]
	if samples.is_empty():
		_copy("Nemáš žádný zajištěný vzorek. U krevní stopy proveď odběr a vrať se sem.")
		return
	if not samples.has(_sample):
		_sample = samples.keys().front()
	var choices := GridContainer.new()
	choices.columns = 2 if _panel.size.x >= 650.0 else 1
	choices.add_theme_constant_override("h_separation", 16)
	_page.add_child(choices)
	var sample_column := VBoxContainer.new()
	var reference_column := VBoxContainer.new()
	for column in [sample_column, reference_column]:
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		choices.add_child(column)
	_selector(sample_column, "Odebraný vzorek", samples, _sample, func(id: String) -> void:
		_sample = id
		_redraw_and_focus("Odebraný vzorek"))
	_selector(reference_column, "Srovnávací karta", _people_names(), _reference, func(id: String) -> void:
		_reference = id
		_redraw_and_focus("Srovnávací karta"), "Vyber osobu z kartotéky")
	var card := _card(false)
	_profile_strip(card, "Odebraný vzorek", str(_case.SAMPLES[_sample]["code"]), MINT)
	var reference_profile := str(_case.PROFILES[_reference]) if not _reference.is_empty() else ""
	_profile_strip(card, "Archivní profil", reference_profile, AMBER)

	_action(card, "Porovnat profily", func() -> void:
		_result(_case.compare(_sample, _reference)), _reference.is_empty())
	if _case.matches.has(_sample):
		var matched: String = _case.PEOPLE[_case.matches[_sample]]["name"]
		_copy("Ve spisu je uložená shoda se jménem %s." % matched)


func _links_page() -> void:
	_page.add_child(_label("Rekonstrukce událostí", 25, LIGHT, _bold))
	var questions := {}
	for id in _case.LINKS:
		questions[id] = _case.LINKS[id]["title"]
	if not questions.has(_link):
		_link = questions.keys().front()
	_selector(_page, "Otázka případu", questions, _link, func(id: String) -> void:
		_link = id
		_left = ""
		_right = ""
		_redraw_and_focus("Otázka případu"))
	var question: Dictionary = _case.LINKS[_link]
	if _case.links.has(_link):
		_document("Doložená souvislost", question["question"], question["answer"])
		return
	_copy(question["question"])
	var records := _records()
	if records.size() < 2:
		_copy("K doložení souvislosti potřebuješ dvě různé zajištěné stopy.")
		return
	var card := _card(false)
	_selector(card, "První podklad", records, _left, func(id: String) -> void:
		_left = id
		_redraw_and_focus("První podklad"), "Vyber stopu")
	_selector(card, "Druhý podklad", records, _right, func(id: String) -> void:
		_right = id
		_redraw_and_focus("Druhý podklad"), "Vyber další stopu")
	_action(card, "Zapsat souvislost", func() -> void:
		_result(_case.connect_evidence(_link, _left, _right)), _left.is_empty() or _right.is_empty())
	if not _left.is_empty() or not _right.is_empty():
		var comparison := GridContainer.new()
		comparison.columns = 2 if _panel.size.x >= 760.0 else 1
		comparison.add_theme_constant_override("h_separation", 12)
		comparison.add_theme_constant_override("v_separation", 10)
		_page.add_child(comparison)
		for id in [_left, _right]:
			if id.is_empty() or not records.has(id):
				continue
			var file: Dictionary = _case.EVIDENCE[id]
			var slip := _card(true, comparison)
			slip.get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL
			slip.add_child(_label(file["room"].to_upper(), 14, PAPER_MUTED, _mono))
			slip.add_child(_label(file["title"], 20, INK, _bold))
			slip.add_child(_label(file["text"], 18, INK))


func _verdict_page() -> void:
	_page.add_child(_label("Závěrečný protokol", 25, LIGHT, _bold))
	if _case.solved:
		_document("Podepsaný závěr", _case.PEOPLE["havel"]["name"], _case.FINAL_TEXT)
		for id in _case.LINKS:
			if _case.links.has(id):
				_copy(_case.LINKS[id]["answer"])
		return
	_copy("Doložené souvislosti: %d z %d." % [_case.links.size(), _case.LINKS.size()])
	for id in _case.LINKS:
		var prefix := "Doloženo" if _case.links.has(id) else "Otevřeno"
		_page.add_child(_label("%s  /  %s" % [prefix, _case.LINKS[id]["title"]], 18, MINT if _case.links.has(id) else SOFT))
	if not _terminal:
		_copy("Protokol můžeš podepsat u nemocničního terminálu.")
		return
	var people := _people_names()
	people.erase("novak")
	var card := _card(false)
	_selector(card, "Koho označuješ za pachatele?", people, _accused, func(id: String) -> void:
		_accused = id
		_redraw_and_focus("Koho označuješ za pachatele?"), "Vyber podezřelou osobu")
	_action(card, "Podepsat závěr", func() -> void:
		_result(_case.accuse(_accused)), _accused.is_empty())


func _result(outcome: Dictionary) -> void:
	_feedback(outcome["text"], outcome["ok"])


func _feedback(message: String, success: bool) -> void:
	_status.text = message
	_status.add_theme_color_override("font_color", MINT if success else AMBER)
	_status.show()


func _records() -> Dictionary:
	var names := {}
	for id in _case.found:
		if _case.EVIDENCE.has(id):
			names[id] = _case.EVIDENCE[id]["title"]
	return names


func _people_names() -> Dictionary:
	var names := {}
	for id in _case.PEOPLE:
		names[id] = _case.PEOPLE[id]["name"]
	return names


func _document(source: String, title: String, body: String, parent: Container = null) -> void:
	var card := _card(true, parent)
	card.add_child(_label(source.to_upper(), 15, PAPER_MUTED, _mono))
	card.add_child(_label(title, 28, INK, _bold))
	var rule := ColorRect.new()
	rule.color = Color("#abb8a7")
	rule.custom_minimum_size.y = 1
	card.add_child(rule)
	card.add_child(_label(body, 22, INK))


func _card(paper: bool, parent: Container = null) -> VBoxContainer:
	var panel := PanelContainer.new()
	var style := _box(PAPER if paper else WELL, 20, 16)
	style.border_width_left = 3
	style.border_color = Color("#92a892") if paper else EDGE
	panel.add_theme_stylebox_override("panel", style)
	(parent if parent != null else _page).add_child(panel)
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 10)
	panel.add_child(inner)
	return inner


func _profile_strip(parent: Container, caption: String, profile: String, color: Color) -> void:
	var values := profile.split(" / ")
	parent.add_child(_label(caption, 17, SOFT))
	var lane := HBoxContainer.new()
	lane.add_theme_constant_override("separation", 10)
	parent.add_child(lane)
	for i in 3:
		var value := values[i] if i < values.size() and not profile.is_empty() else ""
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel", _box(SHELL, 11, 7))
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lane.add_child(panel)
		var stack := VBoxContainer.new()
		panel.add_child(stack)
		stack.add_child(_label(value if not value.is_empty() else "—", 24, color, _mono))
		var scale_mark := Control.new()
		scale_mark.custom_minimum_size.y = 17
		scale_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stack.add_child(scale_mark)
		scale_mark.draw.connect(_draw_scale.bind(scale_mark, value, color))


func _draw_scale(mark: Control, value: String, tint: Color) -> void:
	var width := maxf(0.0, mark.size.x - 4.0)
	mark.draw_line(Vector2(2, 8), Vector2(2 + width, 8), EDGE, 1.0)
	for tick in 11:
		var x := 2.0 + width * tick / 10.0
		mark.draw_line(Vector2(x, 5), Vector2(x, 11), EDGE, 1.0)
	if not value.is_empty():
		var x := 2.0 + width * clampf(value.to_float() / 99.0, 0.0, 1.0)
		mark.draw_rect(Rect2(x - 2.0, 0, 4, 16), tint)


func _field(parent: Container, caption: String, value: String) -> void:
	parent.add_child(_label(caption, 16, SOFT))
	parent.add_child(_label(value, 22, MINT, _mono))


func _copy(value: String) -> void:
	_page.add_child(_label(value, 20, LIGHT))


func _action(parent: Container, caption: String, action: Callable, locked: bool = false) -> void:
	var button := Button.new()
	button.text = caption
	button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	button.disabled = locked
	button.pressed.connect(action)
	parent.add_child(button)


func _selector(parent: Container, caption: String, choices: Dictionary, current: String, update: Callable, placeholder: String = "") -> void:
	parent.add_child(_label(caption, 16, SOFT))
	var menu := OptionButton.new()
	menu.clip_text = true
	menu.fit_to_longest_item = false
	menu.alignment = HORIZONTAL_ALIGNMENT_LEFT
	menu.tooltip_text = caption
	menu.set_meta("field", caption)
	menu.get_popup().prefer_native_menu = false
	if not placeholder.is_empty():
		menu.add_item(placeholder)
		menu.set_item_disabled(0, true)
	for id in choices:
		menu.add_item(choices[id])
		var index := menu.item_count - 1
		menu.set_item_metadata(index, id)
		if id == current:
			menu.select(index)
	menu.item_selected.connect(func(index: int) -> void:
		var id: Variant = menu.get_item_metadata(index)
		if id != null:
			_status.hide()
			update.call(str(id)))
	parent.add_child(menu)


func _redraw_and_focus(field: String) -> void:
	_redraw()
	for item in _page.find_children("*", "BaseButton", true, false):
		if item.get_meta("field", "") == field:
			item.grab_focus()
			return


func _label(value: String, font_size: int, color: Color, face: Font = null) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_format(label, font_size, color, face)
	return label


func _format(label: Label, font_size: int, color: Color, face: Font = null) -> void:
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	if face:
		label.add_theme_font_override("font", face)


func _desk_theme() -> Theme:
	var skin := Theme.new()
	var regular_path := FONT_BASE + "LiberationSans-Regular.ttf"
	if ResourceLoader.exists(regular_path):
		skin.default_font = load(regular_path)
		_bold = load(FONT_BASE + "LiberationSans-Bold.ttf")
		_mono = load(FONT_BASE + "LiberationMono-Regular.ttf")
	skin.default_font_size = 20
	var normal := _box(WELL, 14, 8)
	var hover := _box(Color("#34524a"), 14, 8)
	var active := _box(Color("#43685a"), 14, 8)
	active.border_width_bottom = 2
	active.border_color = MINT
	var disabled := _box(Color("#22332f"), 14, 8)
	var focus := _box(Color.TRANSPARENT, 0, 0)
	focus.draw_center = false
	focus.set_border_width_all(2)
	focus.border_color = MINT
	for type in ["Button", "OptionButton"]:
		skin.set_stylebox("normal", type, normal)
		skin.set_stylebox("hover", type, hover)
		skin.set_stylebox("pressed", type, active)
		skin.set_stylebox("hover_pressed", type, active)
		skin.set_stylebox("disabled", type, disabled)
		skin.set_stylebox("focus", type, focus)
		for state in ["font_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color", "font_hover_color"]:
			skin.set_color(state, type, LIGHT)
		skin.set_color("font_disabled_color", type, Color("#96aaa0"))
	skin.set_stylebox("panel", "PopupMenu", _box(SHELL, 9, 7))
	skin.set_stylebox("hover", "PopupMenu", hover)
	skin.set_color("font_color", "PopupMenu", LIGHT)
	skin.set_constant("v_separation", "PopupMenu", 8)
	return skin


func _box(fill: Color, horizontal: int, vertical: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.content_margin_left = horizontal
	style.content_margin_right = horizontal
	style.content_margin_top = vertical
	style.content_margin_bottom = vertical
	return style
