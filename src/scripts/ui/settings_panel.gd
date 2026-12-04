class_name SettingsPanel
extends VBoxContainer
## Nastavení: hlasitost, hudba, citlivost myši, celá obrazovka, kvalita grafiky.


func _ready() -> void:
	add_theme_constant_override("separation", 14)
	add_child(UITheme.title_label("NASTAVENÍ", 40))
	_slider("Celková hlasitost", GameState.master_volume, 0.0, 1.0, func(v: float) -> void: GameState.master_volume = v)
	_slider("Hudba", GameState.music_volume, 0.0, 1.0, func(v: float) -> void: GameState.music_volume = v)
	_slider("Citlivost myši", GameState.mouse_sensitivity, 0.2, 2.5, func(v: float) -> void: GameState.mouse_sensitivity = v)
	_check("Celá obrazovka", GameState.fullscreen, func(v: bool) -> void: GameState.fullscreen = v)
	_check("Vysoká kvalita (mlha, stínování)", GameState.high_quality, func(v: bool) -> void: GameState.high_quality = v)


func _slider(text: String, value: float, lo: float, hi: float, setter: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	var l := UITheme.label(text, 20)
	l.custom_minimum_size.x = 330
	row.add_child(l)
	var s := HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = 0.01
	s.value = value
	s.custom_minimum_size = Vector2(300, 28)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.value_changed.connect(func(v: float) -> void:
		setter.call(v)
		GameState.apply_settings()
		GameState.save_settings())
	row.add_child(s)
	add_child(row)


func _check(text: String, value: bool, setter: Callable) -> void:
	var c := CheckBox.new()
	c.text = text
	c.button_pressed = value
	c.add_theme_font_size_override("font_size", 20)
	c.toggled.connect(func(v: bool) -> void:
		setter.call(v)
		GameState.apply_settings()
		GameState.save_settings())
	add_child(c)
