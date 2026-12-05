class_name EmergencyGlow
extends OmniLight3D
## Nouzové světlo na baterii nad dveřmi chodby. Svítí i bez proudu – slabě, do oranžova,
## a dělá ve mlze malý teplý ostrůvek. Některé baterie dodělávají a problikávají.

var dying := false
var _base := 0.0
var _t := 0.0
var _lens: StandardMaterial3D


static func lens_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1.0, 0.75, 0.5)
	m.emission_enabled = true
	m.emission = Color(1.0, 0.55, 0.22)
	m.emission_energy_multiplier = 2.5
	m.roughness = 0.2
	return m


static func attach(parent: Node3D, pos: Vector3, dying_: bool, lens: StandardMaterial3D) -> EmergencyGlow:
	var g := EmergencyGlow.new()
	g.dying = dying_
	g._lens = lens
	g.position = pos
	parent.add_child(g)
	return g


func _ready() -> void:
	light_color = Color(1.0, 0.55, 0.28)
	_base = 0.32 if not dying else 0.22
	light_energy = _base
	omni_range = 3.4
	omni_attenuation = 1.6
	light_volumetric_fog_energy = 2.4
	light_specular = 0.3
	shadow_enabled = false
	distance_fade_enabled = true
	distance_fade_begin = 22.0
	distance_fade_length = 5.0
	_t = randf_range(0.0, 5.0)


func _process(delta: float) -> void:
	_t -= delta
	if _t > 0.0:
		return
	var camera := get_viewport().get_camera_3d()
	if camera == null or camera.global_position.distance_squared_to(global_position) > 28.0 * 28.0:
		_t = 0.5
		return
	if dying:
		var on := randf() > 0.3
		_t = randf_range(0.04, 0.2) if randf() < 0.75 else randf_range(1.0, 4.0)
		light_energy = _base if on else 0.02
		_lens.emission_energy_multiplier = 2.5 if on else 0.15
	else:
		_t = 0.12
		# pomalé „dýchání“ slábnoucí baterie
		var k := 0.9 + 0.1 * sin(Time.get_ticks_msec() * 0.0011 + position.x)
		light_energy = _base * k
