class_name KeypadView
extends CanvasLayer
## Číselná klávesnice pro kódový zámek (myš nebo klávesy 0–9, Backspace, Enter, Esc).

var _root: Control
var _display: Label
var _entered := ""
var _lock: KeypadLock
var is_open := false


func _ready() -> void:
	layer = 22
	add_to_group("keypad_view")
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.theme = UITheme.get_theme()
	_root.visible = false
	add_child(_root)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(dim)
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.1, 0.1)
	sb.border_color = Color(0.3, 0.32, 0.32)
	sb.set_border_width_all(4)
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(26)
	panel.add_theme_stylebox_override("panel", sb)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left = -170
	panel.offset_right = 170
	panel.offset_top = -270
	panel.offset_bottom = 270
	_root.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	panel.add_child(vb)
	var title := UITheme.label("VYŠETŘOVNA – ZADEJTE KÓD", 16, Color(0.6, 0.62, 0.6))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(title)
	var dbg := PanelContainer.new()
	var dsb := StyleBoxFlat.new()
	dsb.bg_color = Color(0.05, 0.12, 0.07)
	dsb.set_content_margin_all(10)
	dbg.add_theme_stylebox_override("panel", dsb)
	vb.add_child(dbg)
	_display = Label.new()
	_display.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_display.add_theme_font_override("font", load(UITheme.FONT_NOTE))
	_display.add_theme_font_size_override("font_size", 46)
	_display.add_theme_color_override("font_color", Color(0.3, 1.0, 0.45))
	dbg.add_child(_display)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	vb.add_child(grid)
	for k in ["1", "2", "3", "4", "5", "6", "7", "8", "9", "C", "0", "OK"]:
		var b := Button.new()
		b.text = k
		b.custom_minimum_size = Vector2(84, 66)
		var bs := StyleBoxFlat.new()
		bs.bg_color = Color(0.22, 0.23, 0.23)
		bs.set_corner_radius_all(6)
		var bh := bs.duplicate() as StyleBoxFlat
		bh.bg_color = Color(0.32, 0.33, 0.33)
		b.add_theme_stylebox_override("normal", bs)
		b.add_theme_stylebox_override("hover", bh)
		b.add_theme_stylebox_override("pressed", bh)
		b.add_theme_font_size_override("font_size", 30)
		b.alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.pressed.connect(_press.bind(k))
		grid.add_child(b)
	var hint := UITheme.label("[Esc] zavřít", 15, UITheme.TEXT_DIM)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(hint)
	_refresh()


func open_keypad(lock: KeypadLock) -> void:
	_lock = lock
	_entered = ""
	_refresh()
	_root.visible = true
	is_open = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for p in get_tree().get_nodes_in_group("player"):
		(p as Player).set_controls(false)


func close() -> void:
	_root.visible = false
	is_open = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	for p in get_tree().get_nodes_in_group("player"):
		(p as Player).set_controls(true)


func _refresh(text: String = "") -> void:
	if text != "":
		_display.text = text
		return
	var s := ""
	for i in 4:
		s += _entered[i] if i < _entered.length() else "_"
		if i < 3:
			s += " "
	_display.text = s


func _press(k: String) -> void:
	if _lock == null:
		return
	match k:
		"C":
			_entered = ""
			GameState.play_2d("keypad_beep", -8.0, 0.8)
		"OK":
			_submit()
			return
		_:
			if _entered.length() < 4:
				_entered += k
				GameState.play_2d("keypad_beep", -8.0, randf_range(0.98, 1.05))
	_refresh()
	if _entered.length() == 4:
		await get_tree().create_timer(0.25).timeout
		_submit()


func _submit() -> void:
	if _entered.length() < 4:
		return
	var ok: bool = await _lock.try_code(_entered)
	if ok:
		_refresh("OTEVŘENO")
		_display.add_theme_color_override("font_color", Color(0.3, 1.0, 0.45))
		await get_tree().create_timer(0.7).timeout
		close()
	else:
		_display.add_theme_color_override("font_color", Color(1.0, 0.25, 0.2))
		_refresh("CHYBA")
		await get_tree().create_timer(0.8).timeout
		_display.add_theme_color_override("font_color", Color(0.3, 1.0, 0.45))
		_entered = ""
		_refresh()


func _input(event: InputEvent) -> void:
	if not is_open:
		return
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var ke := event as InputEventKey
		var code := ke.physical_keycode
		if code >= KEY_0 and code <= KEY_9:
			_press(str(code - KEY_0))
			get_viewport().set_input_as_handled()
		elif code >= KEY_KP_0 and code <= KEY_KP_9:
			_press(str(code - KEY_KP_0))
			get_viewport().set_input_as_handled()
		elif code == KEY_BACKSPACE:
			_entered = _entered.left(maxi(_entered.length() - 1, 0))
			_refresh()
		elif code == KEY_ENTER or code == KEY_KP_ENTER:
			_submit()
