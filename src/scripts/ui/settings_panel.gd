class_name SettingsPanel
extends VBoxContainer
## Nastavení se záložkami: Obraz, Zvuk, Ovládání. Vše se ukládá do user://settings.cfg.


func _ready() -> void:
	add_theme_constant_override("separation", 14)
	add_child(UITheme.title_label("NASTAVENÍ", 40))
	var tabs := TabContainer.new()
	tabs.custom_minimum_size = Vector2(640, 380)
	tabs.add_theme_font_size_override("font_size", 20)
	add_child(tabs)
	var video := _page(tabs, "Obraz")
	_check(video, "Celá obrazovka", GameState.fullscreen, func(v: bool) -> void: GameState.fullscreen = v)
	_check(video, "Vertikální synchronizace (VSync)", GameState.vsync, func(v: bool) -> void: GameState.vsync = v)
	_check(video, "Automatické rozlišení – udrží 60 FPS i na slabším PC (FSR 2)", GameState.auto_resolution, func(v: bool) -> void: GameState.auto_resolution = v)
	_check(video, "Vysoká kvalita (volumetrická mlha, SSAO, stíny zářivek)", GameState.high_quality, func(v: bool) -> void: GameState.high_quality = v)
	_check(video, "Globální osvětlení – odražené světlo (SDFGI, náročné)", GameState.gi, func(v: bool) -> void: GameState.gi = v)
	_check(video, "Odrazy na podlaze a kovu (SSR)", GameState.reflections, func(v: bool) -> void: GameState.reflections = v)
	_check(video, "Prach poletující ve světle", GameState.dust, func(v: bool) -> void: GameState.dust = v)
	_slider(video, "Zorné pole (FOV)", GameState.fov, 60.0, 100.0, 1.0, func(v: float) -> void: GameState.fov = v, "%d°")
	_slider(video, "Jas", GameState.brightness, 0.6, 1.6, 0.01, func(v: float) -> void: GameState.brightness = v, "%.2f")
	var audio := _page(tabs, "Zvuk")
	_slider(audio, "Celková hlasitost", GameState.master_volume, 0.0, 1.0, 0.01, func(v: float) -> void: GameState.master_volume = v, "%d %%", 100.0)
	_slider(audio, "Efekty a prostředí", GameState.sfx_volume, 0.0, 1.0, 0.01, func(v: float) -> void: GameState.sfx_volume = v, "%d %%", 100.0)
	_slider(audio, "Hudba", GameState.music_volume, 0.0, 1.0, 0.01, func(v: float) -> void: GameState.music_volume = v, "%d %%", 100.0)
	var acc := _page(tabs, "Přístupnost")
	_check(acc, "Větší písmo v zápisníku a titulcích", GameState.text_large, func(v: bool) -> void: GameState.text_large = v)
	_check(acc, "Titulky zvuků a hlasů (se zdrojem)", GameState.subtitles, func(v: bool) -> void: GameState.subtitles = v)
	_check(acc, "Omezit blikání a pohyb kamery", GameState.calm_motion, func(v: bool) -> void: GameState.calm_motion = v)
	_slider(acc, "Intenzita hororu (0 klidná – 2 silná)", float(GameState.horror), 0.0, 2.0, 1.0, func(v: float) -> void: GameState.horror = int(v), "%d")
	var ctrl := _page(tabs, "Ovládání")
	_slider(ctrl, "Citlivost myši", GameState.mouse_sensitivity, 0.2, 2.5, 0.01, func(v: float) -> void: GameState.mouse_sensitivity = v, "%.2f")
	_check(ctrl, "Invertovat osu Y", GameState.invert_y, func(v: bool) -> void: GameState.invert_y = v)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 40)
	grid.add_theme_constant_override("v_separation", 6)
	for r: Array in [["W A S D", "Pohyb"], ["Shift", "Běh"], ["Myš", "Rozhlížení"], ["E", "Interakce"], ["F", "Baterka"], ["J", "Zápisník a spis"], ["Esc", "Pauza / zpět"]]:
		var k := UITheme.label(r[0], 18, Color(0.9, 0.6, 0.5))
		k.add_theme_font_override("font", load(UITheme.FONT_BOLD))
		grid.add_child(k)
		grid.add_child(UITheme.label(r[1], 18))
	ctrl.add_child(grid)


func _page(tabs: TabContainer, title: String) -> VBoxContainer:
	var m := MarginContainer.new()
	m.name = title
	m.add_theme_constant_override("margin_left", 16)
	m.add_theme_constant_override("margin_top", 16)
	m.add_theme_constant_override("margin_right", 16)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	m.add_child(vb)
	tabs.add_child(m)
	return vb


func _apply() -> void:
	GameState.apply_settings()
	GameState.save_settings()


func _slider(parent: Control, text: String, value: float, lo: float, hi: float, step: float, setter: Callable, fmt: String, mul: float = 1.0) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	var l := UITheme.label(text, 19)
	l.custom_minimum_size.x = 260
	row.add_child(l)
	var s := HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = step
	s.value = value
	s.custom_minimum_size = Vector2(240, 28)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(s)
	var val := UITheme.label(fmt % (value * mul), 17, UITheme.TEXT_DIM)
	val.custom_minimum_size.x = 70
	row.add_child(val)
	s.value_changed.connect(func(v: float) -> void:
		setter.call(v)
		val.text = fmt % (v * mul)
		_apply())
	parent.add_child(row)


func _check(parent: Control, text: String, value: bool, setter: Callable) -> void:
	var c := CheckBox.new()
	c.text = text
	c.button_pressed = value
	c.add_theme_font_size_override("font_size", 19)
	c.toggled.connect(func(v: bool) -> void:
		setter.call(v)
		_apply())
	parent.add_child(c)
