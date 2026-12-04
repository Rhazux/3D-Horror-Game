extends Node3D
## Hlavní menu: v pozadí se pomalu pohybuje kamera opuštěnou recepcí.

var level: HospitalLevel
var cam: Camera3D
var light: SpotLight3D
var _t := 0.0
var _root: Control
var _menu: VBoxContainer
var _side: PanelContainer
var _title: Label
var _music: AudioStreamPlayer


func _ready() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	level = HospitalLevel.new()
	add_child(level)
	level.build(true)
	# v menu svítí pár zářivek na chodbě (jedna problikává)
	for n: String in ["corr_a", "corr_c", "corr_d", "lobby_c"]:
		(level.lights[n] as CeilingLight).power_on(0.5)
	level.exit_sign_mat.emission_energy_multiplier = 3.0
	cam = Camera3D.new()
	cam.fov = 62.0
	cam.current = true
	add_child(cam)
	light = SpotLight3D.new()
	light.light_color = Color(1.0, 0.92, 0.8)
	light.light_energy = 2.2
	light.spot_range = 16.0
	light.spot_angle = 24.0
	light.shadow_enabled = true
	light.light_projector = load("res://assets/textures/flashlight_cookie.png")
	light.light_volumetric_fog_energy = 1.6
	cam.add_child(light)
	light.position = Vector3(0.25, -0.2, 0)
	_build_ui()
	_music = AudioStreamPlayer.new()
	var st: AudioStream = load("res://assets/music/menu_theme.ogg")
	if st is AudioStreamOggVorbis:
		st = st.duplicate()
		(st as AudioStreamOggVorbis).loop = true
	_music.stream = st
	_music.bus = "Music"
	_music.volume_db = -3.0
	add_child(_music)
	_music.play()
	_update_cam(0.0)


func _process(delta: float) -> void:
	_t += delta
	_update_cam(delta)
	# občasné problikávání světla
	var f := 1.0
	if fmod(_t, 9.0) > 8.6:
		f = 0.15 if randf() < 0.5 else 1.0
	light.light_energy = lerpf(light.light_energy, 2.2 * f, 0.5)
	if _title:
		_title.modulate.a = 0.85 + 0.15 * sin(_t * 0.9) - (0.5 if randf() < 0.004 else 0.0)


func _update_cam(_delta: float) -> void:
	var p := Vector3(4.6 + sin(_t * 0.07) * 1.2, 1.55 + sin(_t * 0.31) * 0.03, 11.8 - sin(_t * 0.05) * 0.8)
	cam.position = p
	var look := Vector3(6.2 + sin(_t * 0.11) * 1.5, 1.2 + sin(_t * 0.17) * 0.2, 2.0)
	cam.look_at(look, Vector3.UP)


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.theme = UITheme.get_theme()
	layer.add_child(_root)
	var post := ColorRect.new()
	post.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	post.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sm := ShaderMaterial.new()
	sm.shader = load("res://assets/shaders/post.gdshader")
	sm.set_shader_parameter("vignette", 0.75)
	post.material = sm
	_root.add_child(post)
	var shade := TextureRect.new()
	var grad := Gradient.new()
	grad.set_color(0, Color(0, 0, 0, 0.85))
	grad.set_color(1, Color(0, 0, 0, 0.0))
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(1, 0)
	shade.texture = gt
	shade.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	shade.offset_right = 900
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(shade)

	var col := VBoxContainer.new()
	col.position = Vector2(110, 150)
	col.add_theme_constant_override("separation", 4)
	_root.add_child(col)
	var pre := UITheme.label("EXPLORE", 30, Color(0.7, 0.2, 0.16))
	pre.add_theme_font_override("font", load(UITheme.FONT_TITLE))
	col.add_child(pre)
	_title = UITheme.title_label("ABANDONED\nHOSPITAL", 108, Color(0.86, 0.86, 0.82))
	_title.add_theme_constant_override("line_spacing", -22)
	col.add_child(_title)
	var sp := Control.new()
	sp.custom_minimum_size.y = 40
	col.add_child(sp)
	_menu = VBoxContainer.new()
	_menu.add_theme_constant_override("separation", 4)
	col.add_child(_menu)
	_menu.add_child(UITheme.button("Nová hra", _start))
	_menu.add_child(UITheme.button("Nastavení", func() -> void: _show_side(SettingsPanel.new())))
	_menu.add_child(UITheme.button("Ovládání", func() -> void: _show_side(_controls_panel())))
	_menu.add_child(UITheme.button("Ukončit", func() -> void: get_tree().quit()))

	_side = PanelContainer.new()
	_side.position = Vector2(760, 330)
	_side.visible = false
	_root.add_child(_side)

	var foot := UITheme.label("Daniel Verner  ·  2026  ·  VOŠ, SPŠ a SOŠ Varnsdorf  ·  v" + str(ProjectSettings.get_setting("application/config/version", "")), 16, Color(0.45, 0.47, 0.45))
	foot.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	foot.offset_left = 110
	foot.offset_top = -60
	foot.offset_bottom = -30
	foot.offset_right = 1000
	_root.add_child(foot)
	var tip := UITheme.label("Hraj se zapnutým zvukem, ideálně ve sluchátkách.", 16, Color(0.45, 0.47, 0.45))
	tip.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	tip.offset_left = -560
	tip.offset_top = -60
	tip.offset_right = -60
	tip.offset_bottom = -30
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_root.add_child(tip)
	(_menu.get_child(0) as Button).grab_focus()


func _show_side(content: Control) -> void:
	for c in _side.get_children():
		c.queue_free()
	_side.add_child(content)
	_side.visible = true


func _controls_panel() -> Control:
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	vb.add_child(UITheme.title_label("OVLÁDÁNÍ", 40))
	var rows := [["W A S D", "Pohyb"], ["Myš", "Rozhlížení"], ["E", "Interakce s předměty, dveřmi a zařízeními"],
		["F", "Zapnutí a vypnutí baterky"], ["Esc", "Pozastavení hry a nabídka"]]
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 40)
	grid.add_theme_constant_override("v_separation", 10)
	for r: Array in rows:
		var k := UITheme.label(r[0], 22, Color(0.9, 0.6, 0.5))
		k.add_theme_font_override("font", load(UITheme.FONT_BOLD))
		grid.add_child(k)
		grid.add_child(UITheme.label(r[1], 20))
	vb.add_child(grid)
	return vb


func _start() -> void:
	var tw := create_tween()
	tw.tween_property(_music, "volume_db", -40.0, 0.8)
	GameState.change_scene("res://scenes/game.tscn")
