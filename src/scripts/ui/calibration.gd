class_name CalibrationScreen
extends CanvasLayer
## Kalibrace jasu při prvním spuštění: hráč nastaví jas tak, aby byl prostřední symbol sotva vidět.

signal done

var _icons: Array[ColorRect] = []
var _root: Control


func _ready() -> void:
	layer = 60
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.theme = UITheme.get_theme()
	add_child(_root)
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(bg)
	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	vb.offset_left = -420
	vb.offset_right = 420
	vb.offset_top = -230
	vb.offset_bottom = 230
	vb.add_theme_constant_override("separation", 22)
	_root.add_child(vb)
	var t := UITheme.title_label("NASTAVENÍ JASU", 46)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(t)
	var info := UITheme.label("Posuň jas tak, aby byl LEVÝ symbol neviditelný\na PROSTŘEDNÍ jen sotva vidět.", 20, UITheme.TEXT_DIM)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(info)
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 60)
	vb.add_child(hb)
	for base in [0.015, 0.05, 0.16]:
		var r := ColorRect.new()
		r.custom_minimum_size = Vector2(110, 110)
		r.set_meta("base", base)
		hb.add_child(r)
		_icons.append(r)
	var s := HSlider.new()
	s.min_value = 0.6
	s.max_value = 1.6
	s.step = 0.01
	s.value = GameState.brightness
	s.custom_minimum_size = Vector2(500, 30)
	s.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	s.value_changed.connect(func(v: float) -> void:
		GameState.brightness = v
		_refresh())
	vb.add_child(s)
	var c := CenterContainer.new()
	c.add_child(UITheme.button("Pokračovat", _finish))
	vb.add_child(c)
	_refresh()


func _refresh() -> void:
	for r in _icons:
		var b: float = r.get_meta("base")
		var v := clampf(b * pow(GameState.brightness, 2.6) * 1.0, 0.0, 1.0)
		r.color = Color(v, v, v)


func _finish() -> void:
	GameState.calibrated = true
	GameState.apply_settings()
	GameState.save_settings()
	done.emit()
	queue_free()
