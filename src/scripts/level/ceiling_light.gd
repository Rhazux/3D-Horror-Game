class_name CeilingLight
extends Node3D
## Stropní zářivka. Bez proudu nesvítí. Po obnovení napájení se rozsvítí (s problikáním).
## broken = nikdy nesvítí, flicker = trvale problikává, hanging = utržené svítidlo.

@export var broken := false
@export var flicker := false
@export var hanging := false
@export var cast_shadows := false
@export var energy := 1.5

var is_on := false
var _light: OmniLight3D
var _mat: StandardMaterial3D
var _buzz: AudioStreamPlayer3D
var _flick_t := 0.0
var _tint := Color(0.86, 0.94, 1.0)
var _age := 1.0             # stárnutí trubice: 1 = nová, menší = slabší a do zelena/žluta
var _spark_t := 0.0
var _sparks: GPUParticles3D
var _spark_light: OmniLight3D
var _halo: MeshInstance3D
var _level := 0.0
var _powered := false


func _ready() -> void:
	add_to_group("ceiling_lights")
	# každá trubice je jinak stará – některé studeně modré, jiné zažloutlé nebo zelenavé
	var h := absi(hash(Vector2i(roundi(position.x * 10.0), roundi(position.z * 10.0))))
	var kind := h % 7
	match kind:
		0, 1, 2:
			_tint = Color(0.86, 0.94, 1.0)
		3:
			_tint = Color(1.0, 0.9, 0.72)
			_age = 0.8
		4:
			_tint = Color(0.82, 1.0, 0.84)
			_age = 0.75
		5:
			_tint = Color(0.95, 0.96, 0.9)
			_age = 0.9
		_:
			_tint = Color(0.78, 0.88, 1.0)
			_age = 0.85
	_mat = Mats.emissive_unique(_tint, 0.0)
	var model := "ceiling_light_hanging" if hanging else "ceiling_light"
	if Props.has_model(model):
		Props.spawn(self, model, Vector3.ZERO, 0.0, false, {"diffuser": _mat})
	else:
		Geo.box(self, Vector3(0.62, 0.07, 1.24), Vector3(0, -0.035, 0), Mats.metal_white())
		Geo.box(self, Vector3(0.56, 0.015, 1.16), Vector3(0, -0.075, 0), _mat)
	_light = OmniLight3D.new()
	_light.position = Vector3(0, -0.45, 0)
	_light.light_color = _tint
	_light.omni_range = 7.5
	_light.omni_attenuation = 1.1
	_light.light_energy = 0.0
	_light.shadow_enabled = cast_shadows
	_light.shadow_blur = 1.6
	_light.light_size = 0.35          # měkké stíny od dlouhé trubice
	_light.light_volumetric_fog_energy = 0.55
	_light.distance_fade_enabled = true
	_light.distance_fade_begin = 28.0
	_light.distance_fade_length = 6.0
	_light.distance_fade_shadow = 13.0
	_light.visible = false
	add_child(_light)
	if not hanging:
		_make_halo()
	if broken or hanging:
		_make_sparks()
	apply_quality(GameState.high_quality)
	set_process(false)


func _make_halo() -> void:
	# jemná záře kolem difuzoru – ve mlze vypadá jako opar kolem zářivky
	_halo = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(1.3, 2.0)
	_halo.mesh = q
	_halo.rotation_degrees.x = 90.0
	_halo.position = Vector3(0, -0.1, 0)
	var hm := StandardMaterial3D.new()
	hm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	hm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	hm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	hm.cull_mode = BaseMaterial3D.CULL_DISABLED
	hm.albedo_texture = _halo_texture()
	hm.albedo_color = Color(_tint.r, _tint.g, _tint.b, 0.0)
	hm.disable_receive_shadows = true
	_halo.material_override = hm
	_halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_halo.visible = false
	_halo.visibility_range_end = 25.0
	_halo.visibility_range_end_margin = 3.0
	add_child(_halo)


static var _halo_tex: Texture2D


static func _halo_texture() -> Texture2D:
	if _halo_tex:
		return _halo_tex
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 0.55), Color(1, 1, 1, 0.16), Color(1, 1, 1, 0.0)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(0.5, 0.0)
	t.width = 64
	t.height = 64
	_halo_tex = t
	return t


## Jiskry z utrženého / rozbitého svítidla (po obnovení proudu občas zajiskří).
func _make_sparks() -> void:
	_sparks = GPUParticles3D.new()
	_sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sparks.fixed_fps = 30
	_sparks.amount = 28
	_sparks.lifetime = 0.9
	_sparks.one_shot = true
	_sparks.explosiveness = 0.92
	_sparks.emitting = false
	_sparks.position = Vector3(0.0, -0.55 if hanging else -0.1, 0.3 if hanging else 0.0)
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0, -1, 0)
	pm.spread = 70.0
	pm.initial_velocity_min = 1.2
	pm.initial_velocity_max = 3.4
	pm.gravity = Vector3(0, -9.8, 0)
	pm.damping_min = 0.5
	pm.damping_max = 1.5
	pm.scale_min = 0.6
	pm.scale_max = 1.2
	var cr := Gradient.new()
	cr.colors = PackedColorArray([Color(1.0, 0.95, 0.7), Color(1.0, 0.55, 0.15), Color(0.6, 0.15, 0.02, 0.0)])
	cr.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
	var crt := GradientTexture1D.new()
	crt.gradient = cr
	pm.color_ramp = crt
	var use_gpu_collision := RenderingServer.get_current_rendering_method() == "forward_plus"
	if use_gpu_collision:
		pm.collision_mode = ParticleProcessMaterial.COLLISION_RIGID
	pm.collision_friction = 0.4
	pm.collision_bounce = 0.35
	_sparks.process_material = pm
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.012, 0.05)
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.vertex_color_use_as_albedo = true
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	sm.emission_enabled = true
	sm.emission = Color(1.0, 0.7, 0.3)
	sm.emission_energy_multiplier = 6.0
	mesh.material = sm
	_sparks.draw_pass_1 = mesh
	_sparks.visibility_aabb = AABB(Vector3(-2, -4, -2), Vector3(4, 4.5, 4))
	add_child(_sparks)
	if use_gpu_collision:
		var col := GPUParticlesCollisionBox3D.new()
		col.size = Vector3(6, 0.2, 6)
		col.position = Vector3(0, -H_FLOOR - 0.1, 0)
		add_child(col)
	_spark_light = OmniLight3D.new()
	_spark_light.light_color = Color(1.0, 0.72, 0.4)
	_spark_light.omni_range = 4.0
	_spark_light.light_energy = 0.0
	_spark_light.visible = false
	_spark_light.position = _sparks.position
	add_child(_spark_light)
	_spark_t = randf_range(3.0, 9.0)

const H_FLOOR := 3.0


func spark() -> void:
	if _sparks == null or not is_inside_tree():
		return
	var camera := get_viewport().get_camera_3d()
	if camera == null or camera.global_position.distance_squared_to(global_position) > 32.0 * 32.0:
		return
	_sparks.restart()
	_sparks.emitting = true
	GameState.play_3d("spark", global_position + _sparks.position, -10.0, randf_range(0.85, 1.2))
	_spark_light.visible = true
	for e: float in [2.2, 0.3, 1.6, 0.0]:
		_spark_light.light_energy = e
		if hanging and is_on:
			set_level(randf_range(0.2, 1.0) if e > 0.0 else _level)
		await get_tree().create_timer(randf_range(0.03, 0.07)).timeout
	_spark_light.visible = false


func apply_quality(hq: bool) -> void:
	# stíny jen u vybraných zářivek a jen ve vysoké kvalitě (výkon)
	_light.shadow_enabled = cast_shadows and hq


func _process(delta: float) -> void:
	if _sparks and _powered:
		_spark_t -= delta
		if _spark_t <= 0.0:
			_spark_t = randf_range(4.0, 11.0)
			spark()
	if not is_on or not flicker:
		return
	_flick_t -= delta
	if _flick_t <= 0.0:
		var on := randf() > 0.35
		_flick_t = randf_range(0.03, 0.25) if randf() < 0.7 else randf_range(0.8, 2.5)
		set_level(1.0 if on else 0.08)


func set_level(v: float) -> void:
	_light.visible = v > 0.01
	_light.light_energy = energy * v * _age
	_mat.emission_energy_multiplier = 3.2 * v * _age
	if _halo:
		_halo.visible = v > 0.01
		(_halo.material_override as StandardMaterial3D).albedo_color.a = clampf(v * 0.35 * _age, 0.0, 0.6)


func power_on(delay: float = 0.0) -> void:
	if delay > 0.0:
		await get_tree().create_timer(delay).timeout
	_powered = true
	set_process(_sparks != null or flicker)
	if broken:
		spark()
		GameState.play_3d("light_pop", global_position, -6.0)
		return
	GameState.play_3d("light_on", global_position, -8.0, randf_range(0.9, 1.1))
	for i in 3:
		set_level(1.0)
		await get_tree().create_timer(randf_range(0.04, 0.1)).timeout
		set_level(0.0)
		await get_tree().create_timer(randf_range(0.08, 0.25)).timeout
	set_level(1.0)
	_level = 1.0
	is_on = true
	if flicker:
		_buzz = GameState.OCCLUDED_AUDIO.new()
		_buzz.stream = GameState.loop_stream("light_buzz_loop")
		_buzz.bus = "SFX"
		_buzz.volume_db = -14.0
		_buzz.unit_size = 2.0
		_buzz.max_distance = 12.0
		add_child(_buzz)
		_buzz.position = Vector3(0, -0.1, 0)
		_buzz.play()


## Prasknutí zářivky (hororová událost).
func kill() -> void:
	if not is_on:
		return
	is_on = false
	flicker = false
	GameState.play_3d("light_pop", global_position, 0.0)
	if _sparks == null:
		_make_sparks()
	set_process(_powered)
	spark()
	set_level(1.6)
	await get_tree().create_timer(0.06).timeout
	set_level(0.0)
	if _buzz:
		_buzz.stop()
