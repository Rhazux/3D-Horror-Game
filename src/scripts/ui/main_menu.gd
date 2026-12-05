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
var _title_shadow: Label
var _music: AudioStreamPlayer
var _glitch := 0.0
var _ghost: Ghost
var _ghost_t := 14.0
var _storm_t := 6.0
var _dust: GPUParticles3D


func _ready() -> void:
	get_tree().paused = false
	# Měření a testy: hra spuštěná s „-- --case-code=… --benchmark“ jde rovnou do spisu.
	for a in OS.get_cmdline_user_args():
		if a == "--story-benchmark":
			GameState.calibrated = true
			GameState.change_scene.call_deferred("res://scenes/game.tscn")
			return
		if a.begins_with("--case-code="):
			GameState.calibrated = true
			GameState.change_scene.call_deferred("res://scenes/case_game.tscn")
			return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	GameState.set_fade(1.0)
	cam = Camera3D.new()
	cam.fov = 62.0
	cam.current = true
	add_child(cam)
	light = SpotLight3D.new()
	light.light_color = Color(1.0, 0.92, 0.8)
	light.light_energy = 2.4
	light.spot_range = 16.0
	light.spot_angle = 24.0
	light.shadow_enabled = true
	light.light_projector = load("res://assets/textures/flashlight_cookie.png")
	light.light_volumetric_fog_energy = 1.6
	cam.add_child(light)
	light.position = Vector3(0.25, -0.2, 0)
	level = HospitalLevel.new()
	add_child(level)
	await level.build(true)
	StaticBatcher.merge(level, func(p: Vector3) -> String: return level.room_name_at(p))
	for n: String in ["corrA_0", "corrA_2", "corrA_3", "lobby_c"]:
		(level.lights[n] as CeilingLight).power_on(0.5)
	level.exit_sign_mat.emission_energy_multiplier = 3.0
	_build_ui()
	_make_dust()
	add_to_group("settings_listeners")
	apply_settings()
	_ghost = Ghost.new()
	add_child(_ghost)
	_music = AudioStreamPlayer.new()
	_music.stream = GameState.loop_stream_music("menu_theme")
	_music.bus = "Music"
	_music.volume_db = -3.0
	add_child(_music)
	_music.play()
	_update_cam()
	GameState.fade_to(0.0, 2.0)
	if not GameState.calibrated:
		var c := CalibrationScreen.new()
		add_child(c)


func _process(delta: float) -> void:
	_t += delta
	if cam:
		_update_cam()
	if light:
		var f := 1.0
		if fmod(_t, 9.0) > 8.6:
			f = 0.15 if randf() < 0.5 else 1.0
		light.light_energy = lerpf(light.light_energy, 2.4 * f, 0.5)
	if level and level.moon:
		_storm_t -= delta
		if _storm_t <= 0.0:
			_storm_t = randf_range(16.0, 30.0)
			level.lightning_flash(randf_range(0.5, 1.0))
	if _ghost:
		_ghost_t -= delta
		if _ghost_t <= 0.0:
			_ghost_t = randf_range(22.0, 38.0)
			_ghost_peek()
	if _dust and _dust.visible:
		_dust.global_position = cam.global_position - cam.global_transform.basis.z * 2.0
	if _title:
		_glitch -= delta
		if _glitch <= 0.0:
			_glitch = randf_range(2.5, 7.0)
			_do_glitch()
		_title.modulate.a = 0.88 + 0.12 * sin(_t * 0.9)


## Prach poletující ve světle baterky.
func apply_settings() -> void:
	if _dust:
		_dust.emitting = GameState.dust
		_dust.visible = GameState.dust


func _make_dust() -> void:
	_dust = GPUParticles3D.new()
	_dust.amount = 120
	_dust.fixed_fps = 20
	_dust.emitting = GameState.dust
	_dust.visible = GameState.dust
	_dust.lifetime = 9.0
	_dust.preprocess = 9.0
	_dust.local_coords = false
	_dust.visibility_aabb = AABB(Vector3(-4, -3, -4), Vector3(8, 6, 8))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(2.5, 1.4, 2.5)
	pm.gravity = Vector3(0, -0.015, 0)
	pm.initial_velocity_min = 0.0
	pm.initial_velocity_max = 0.05
	pm.direction = Vector3(0.3, 0.2, 0.1)
	pm.spread = 180.0
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.15
	pm.turbulence_noise_speed = Vector3(0.05, 0.02, 0.05)
	pm.scale_min = 0.4
	pm.scale_max = 1.0
	_dust.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.008, 0.008)
	var m := StandardMaterial3D.new()
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.albedo_color = Color(0.9, 0.88, 0.8, 0.55)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.emission_enabled = true
	m.emission = Color(0.5, 0.48, 0.42)
	m.emission_energy_multiplier = 0.4
	q.material = m
	_dust.draw_pass_1 = q
	add_child(_dust)


## Na konci chodby se na okamžik objeví postava (jen když se tam kamera dívá).
func _ghost_peek() -> void:
	var pos := Vector3(6.0, 0.0, -9.5)
	if (pos - cam.global_position).normalized().dot(-cam.global_transform.basis.z) < 0.9:
		_ghost_t = 3.0
		return
	_ghost.appear(pos, cam)
	await get_tree().create_timer(randf_range(0.25, 0.45)).timeout
	for n: String in ["corrA_2", "corrA_3"]:
		var l := level.lights[n] as CeilingLight
		l.set_level(0.05)
	await get_tree().create_timer(0.12).timeout
	_ghost.vanish()
	for n: String in ["corrA_2", "corrA_3"]:
		(level.lights[n] as CeilingLight).set_level(1.0)


func _do_glitch() -> void:
	for i in randi_range(2, 5):
		_title_shadow.visible = true
		_title_shadow.position = _title.position + Vector2(randf_range(-8, 8), randf_range(-3, 3))
		_title.position.x += randf_range(-4, 4)
		await get_tree().create_timer(0.04).timeout
	_title_shadow.visible = false
	_title.position.x = 0


func _update_cam() -> void:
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
	sm.set_shader_parameter("grain", 0.05)
	sm.set_shader_parameter("aberration", 0.0025)
	post.material = sm
	_root.add_child(post)
	var shade := TextureRect.new()
	var grad := Gradient.new()
	grad.set_color(0, Color(0, 0, 0, 0.88))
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
	col.position = Vector2(110, 140)
	col.add_theme_constant_override("separation", 4)
	_root.add_child(col)
	var pre := UITheme.label("EXPLORE   /   DETEKTIVNÍ SLUŽBA", 30, Color(0.7, 0.2, 0.16))
	pre.add_theme_font_override("font", load(UITheme.FONT_TITLE))
	col.add_child(pre)
	var title_box := Control.new()
	title_box.custom_minimum_size = Vector2(700, 220)
	col.add_child(title_box)
	_title_shadow = UITheme.title_label("ABANDONED\nHOSPITAL", 108, Color(0.8, 0.1, 0.08, 0.7))
	_title_shadow.add_theme_constant_override("line_spacing", -22)
	_title_shadow.visible = false
	title_box.add_child(_title_shadow)
	_title = UITheme.title_label("ABANDONED\nHOSPITAL", 108, Color(0.86, 0.86, 0.82))
	_title.add_theme_constant_override("line_spacing", -22)
	title_box.add_child(_title)
	var tag := UITheme.label("Každá noc v této budově skončila jinak. Převezmi spis a zjisti, která.", 24, Color(0.72, 0.68, 0.6))
	tag.add_theme_font_override("font", load("res://assets/fonts/CrimsonText-Italic.ttf"))
	col.add_child(tag)
	var line := ColorRect.new()
	line.color = Color(0.7, 0.16, 0.12, 0.85)
	line.custom_minimum_size = Vector2(320, 2)
	col.add_child(line)
	var sp := Control.new()
	sp.custom_minimum_size.y = 22
	col.add_child(sp)
	_menu = VBoxContainer.new()
	_menu.add_theme_constant_override("separation", 4)
	col.add_child(_menu)
	var save := preload("res://scripts/cases/case_file.gd").load_save()
	if not save.is_empty():
		var sc: Dictionary = save["case"]
		var lvn: String = CaseLibrary.LEVELS[int(sc["level"])]["name"]
		var where: String = String(save.get("last_room", ""))
		_menu.add_child(UITheme.button("Pokračovat – %s (%s%s)" % [sc["title"], lvn, (", " + where) if where != "" else ""], func() -> void:
			CaseSession.pending_save = save
			_start_scene("res://scenes/case_game.tscn")))
	_menu.add_child(UITheme.button("Nový případ", _open_cases.bind("new")))
	_menu.add_child(UITheme.button("Archiv spisů", _open_cases.bind("archive")))
	_menu.add_child(UITheme.button("Nastavení", func() -> void: _show_side(SettingsPanel.new())))
	_menu.add_child(UITheme.button("Jas", func() -> void: add_child(CalibrationScreen.new())))
	_menu.add_child(UITheme.button("Autoři", func() -> void: _show_side(_credits_panel())))
	_menu.add_child(UITheme.button("Ukončit", func() -> void: get_tree().quit()))

	_side = PanelContainer.new()
	_side.position = Vector2(740, 250)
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
	if CaseMenu.open_new_on_menu:
		CaseMenu.open_new_on_menu = false
		_open_cases.call_deferred("new")


func _show_side(content: Control) -> void:
	for c in _side.get_children():
		c.queue_free()
	_side.add_child(content)
	_side.visible = true
	_side.modulate.a = 0.0
	create_tween().tween_property(_side, "modulate:a", 1.0, 0.25)


func _credits_panel() -> Control:
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	vb.add_child(UITheme.title_label("AUTOŘI", 40))
	for line: Array in [["Hra, design, programování", "Daniel Verner"], ["3D modely", "Blender (skript hospital_props.py)"],
			["Textury, zvuky a hudba", "vlastní procedurální tvorba"], ["Engine", "Godot Engine (MIT)"],
			["Fonty", "Liberation Sans, Mono a Narrow"], ["Škola", "VOŠ, SPŠ a SOŠ Varnsdorf, předmět PHR"]]:
		var h := UITheme.label(line[0], 15, UITheme.TEXT_DIM)
		vb.add_child(h)
		var v := UITheme.label(line[1], 21)
		vb.add_child(v)
	return vb


func _start() -> void:
	_start_scene("res://scenes/game.tscn")


func _start_scene(path: String) -> void:
	var tw := create_tween()
	tw.tween_property(_music, "volume_db", -40.0, 0.8)
	GameState.play_2d("door_slam", -10.0, 0.8)
	GameState.change_scene(path)


var _cases: CaseMenu


func _open_cases(what: String) -> void:
	if is_instance_valid(_cases):
		_cases.queue_free()
	_cases = CaseMenu.new()
	_root.add_child(_cases)
	_cases.closed.connect(func() -> void: (_menu.get_child(0) as Button).grab_focus())
	if what == "archive":
		_cases.show_archive()
	else:
		_cases.show_difficulty()
