class_name SettingsPanel
extends VBoxContainer
## Nastavení se záložkami: Obraz, Zvuk, Ovládání. Vše se ukládá do user://settings.cfg.


var _preset: OptionButton
var _profile_controls := {}

func _ready() -> void:
	add_theme_constant_override("separation", 14)
	add_child(UITheme.title_label(tr("settings.heading"), 40))
	var tabs := TabContainer.new()
	tabs.custom_minimum_size = Vector2(640, 380)
	tabs.add_theme_font_size_override("font_size", 20)
	add_child(tabs)
	var video := _page(tabs, tr("settings.video"))
	_preset = _options(video, tr("settings.preset"), [tr("settings.low"), tr("settings.medium"), tr("settings.high_preset"), tr("settings.ultra"), tr("settings.custom")], GameState.preset_index(), _choose_preset)
	_preset.set_item_disabled(4, true)
	var sizes := [Vector2i(1280,720), Vector2i(1600,900), Vector2i(1920,1080), Vector2i(2560,1440),Vector2i(3840,2160)]
	var current := DisplayServer.window_get_size()
	if current not in sizes:
		sizes.append(current)
	_options(video, tr("settings.resolution"), sizes.map(func(size: Vector2i) -> String: return "%d × %d" % [size.x, size.y]), sizes.find(current), func(index: int) -> void: GameState.window_resolution = sizes[index])
	var caps := [0, 30, 60, 90, 120, 144, 165, 240]
	_options(video, tr("settings.fps"), caps.map(func(cap: int) -> String: return tr("settings.unlimited") if cap == 0 else str(cap)), maxi(0, caps.find(GameState.frame_limit)), func(index: int) -> void: GameState.frame_limit = caps[index])
	_profile_controls["multisample"] = _options(video, tr("settings.aa"), [tr("settings.off"), "2×", "4×", "8×"], GameState.multisample, func(index: int) -> void: GameState.multisample = index)
	_check(video, tr("settings.fullscreen"), GameState.fullscreen, func(v: bool) -> void: GameState.fullscreen = v)
	_check(video, tr("settings.vsync"), GameState.vsync, func(v: bool) -> void: GameState.vsync = v)
	var fsr:=RenderingServer.get_current_rendering_method()=="forward_plus"
	_profile_controls["render_scale_index"] = _options(video, "3D resolution"+(" · FSR 2" if fsr else ""), ["Native / Auto","90%","80%","67%"], GameState.render_scale_index, func(i:int) -> void: GameState.render_scale_index=i)
	if fsr:
		_check(video, "Automatic scaling when set to Native / Auto", GameState.auto_resolution, func(v: bool) -> void: GameState.auto_resolution = v)
	_profile_controls["detail_index"] = _options(video, "Mesh detail", ["Low","Medium","High","Ultra"], GameState.detail_index, func(i:int) -> void: GameState.detail_index=i)
	_profile_controls["texture_index"] = _options(video,"Texture sampling", ["Soft","Standard","Sharp"], GameState.texture_index, func(i:int) -> void: GameState.texture_index=i)
	_profile_controls["local_shadows"] = _check(video, "Ceiling light shadows", GameState.local_shadows, func(v:bool) -> void: GameState.local_shadows=v)
	if fsr:
		_profile_controls["volume_mist"] = _check(video, "Volumetric fog", GameState.volume_mist, func(v:bool) -> void: GameState.volume_mist=v)
	var advice:=UITheme.label(GameState.video_advice(),17)
	advice.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	video.add_child(advice)
	_profile_controls["high_quality"] = _check(video, "Ambient shading and effects", GameState.high_quality, func(v: bool) -> void: GameState.high_quality = v)
	if fsr:
		_profile_controls["gi"] = _check(video, tr("settings.gi"), GameState.gi, func(v: bool) -> void: GameState.gi = v)
	_profile_controls["reflections"] = _check(video, tr("settings.reflections"), GameState.reflections, func(v: bool) -> void: GameState.reflections = v)
	_profile_controls["dust"] = _check(video, tr("settings.dust"), GameState.dust, func(v: bool) -> void: GameState.dust = v)
	_slider(video, tr("settings.fov"), GameState.fov, 60.0, 100.0, 1.0, func(v: float) -> void: GameState.fov = v, "%d°")
	_slider(video, tr("settings.brightness"), GameState.brightness, 0.6, 1.6, 0.01, func(v: float) -> void: GameState.brightness = v, "%.2f")
	var audio := _page(tabs, tr("settings.audio"))
	_slider(audio, tr("settings.volume"), GameState.master_volume, 0.0, 1.0, 0.01, func(v: float) -> void: GameState.master_volume = v, "%d %%", 100.0)
	_slider(audio, tr("settings.effects"), GameState.sfx_volume, 0.0, 1.0, 0.01, func(v: float) -> void: GameState.sfx_volume = v, "%d %%", 100.0)
	_slider(audio, tr("settings.music"), GameState.music_volume, 0.0, 1.0, 0.01, func(v: float) -> void: GameState.music_volume = v, "%d %%", 100.0)
	var acc := _page(tabs, tr("settings.access"))
	var print_mode:=_options(acc,"Text and field display",["Standard", "Large", "Close reading"],GameState.reading_level(), GameState.set_reading_level)
	print_mode.tooltip_text="Close reading brings the display forward, including documents, maps and the report. It also enlarges field prompts and captions."
	_check(acc, tr("settings.captions"), GameState.subtitles, func(v: bool) -> void: GameState.subtitles = v)
	_check(acc, tr("settings.motion"), GameState.calm_motion, func(v: bool) -> void: GameState.calm_motion = v)
	_slider(acc, tr("settings.horror"), float(GameState.horror), 0.0, 2.0, 1.0, func(v: float) -> void: GameState.horror = int(v), "%d")
	var ctrl := _page(tabs, tr("settings.controls"))
	_slider(ctrl, tr("settings.sens"), GameState.mouse_sensitivity, 0.2, 2.5, 0.01, func(v: float) -> void: GameState.mouse_sensitivity = v, "%.2f")
	_check(ctrl, tr("settings.invert"), GameState.invert_y, func(v: bool) -> void: GameState.invert_y = v)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 40)
	grid.add_theme_constant_override("v_separation", 6)
	_check(acc,"Dim the field kit while exploring",GameState.dim_field_kit,func(v:bool):GameState.dim_field_kit=v)
	_check(acc,"Prepare the right tool on Beginner",GameState.assist_tools,func(v:bool):GameState.assist_tools=v)
	_check(acc,"Show Beginner field tips",GameState.field_hints,func(v:bool):GameState.field_hints=v)
	var names:=["Forward","Back","Left","Right","Sprint","Interact","Switch flashlight","Field computer","Dispatch board","Flashlight","Blood swab","Fingerprint brush","Field camera","Tweezers","Fibre lift tape","Show field kit","Map & field guide","Next nearby item"]
	for i in GameState.FIELD_ACTIONS.size():
		var action:String=GameState.FIELD_ACTIONS[i]
		var bind:=Button.new()
		bind.text=preload("res://scripts/cases/case_brief.gd").key_name(action)
		bind.pressed.connect(_begin_binding.bind(bind,action))
		grid.add_child(bind)
		grid.add_child(UITheme.label(tr(names[i]),18))
	ctrl.add_child(grid)


func _page(tabs: TabContainer, title: String) -> VBoxContainer:
	var m := MarginContainer.new()
	var scroll := ScrollContainer.new()
	scroll.name = title
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m.add_theme_constant_override("margin_left", 16)
	m.add_theme_constant_override("margin_top", 16)
	m.add_theme_constant_override("margin_right", 16)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	m.add_child(vb)
	scroll.add_child(m)
	tabs.add_child(scroll)
	return vb


func _choose_preset(index: int) -> void:
	GameState.set_preset(index)
	for property: String in _profile_controls:
		var control: Control = _profile_controls[property]
		if control is CheckBox:
			control.set_pressed_no_signal(GameState.get(property))
		elif control is OptionButton:
			control.select(GameState.get(property))

func _options(parent: Control, caption: String, labels: Array, selected: int, change: Callable) -> OptionButton:
	var row := HBoxContainer.new()
	var label := UITheme.label(caption, 19)
	label.custom_minimum_size.x = 260
	row.add_child(label)
	var menu := OptionButton.new()
	for option: String in labels:
		menu.add_item(option)
	menu.select(selected)
	menu.item_selected.connect(func(index: int) -> void:
		change.call(index)
		_apply())
	row.add_child(menu)
	parent.add_child(row)
	return menu

func _apply() -> void:
	if _preset:
		_preset.select(GameState.preset_index())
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


func _check(parent: Control, text: String, value: bool, setter: Callable) -> CheckBox:
	var c := CheckBox.new()
	c.text = text
	c.button_pressed = value
	c.add_theme_font_size_override("font_size", 19)
	c.toggled.connect(func(v: bool) -> void:
		setter.call(v)
		_apply())
	parent.add_child(c)
	return c

var _binding: Button
var _action_name := ""

func _begin_binding(button: Button, action: String) -> void:
	_end_binding()
	_binding=button
	_action_name=action
	button.text=tr("Press a key")

func _end_binding() -> void:
	if is_instance_valid(_binding):
		_binding.text=preload("res://scripts/cases/case_brief.gd").key_name(_action_name)
	_binding=null

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not is_instance_valid(_binding):return
	if not event is InputEventKey or not event.pressed or event.echo:return
	get_viewport().set_input_as_handled()
	if event.keycode==KEY_ESCAPE:
		_end_binding()
	elif GameState.bind_field_key(_action_name,event.physical_keycode):
		GameState.save_settings()
		_end_binding()
	else:
		_binding.text=tr("Key in use · try another")
