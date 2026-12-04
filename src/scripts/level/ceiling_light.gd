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


func _ready() -> void:
	add_to_group("ceiling_lights")
	_mat = Mats.emissive_unique(Color(0.85, 0.93, 1.0), 0.0)
	var model := "ceiling_light_hanging" if hanging else "ceiling_light"
	if Props.has_model(model):
		Props.spawn(self, model, Vector3.ZERO, 0.0, false, {"diffuser": _mat})
	else:
		Geo.box(self, Vector3(0.62, 0.07, 1.24), Vector3(0, -0.035, 0), Mats.metal_white())
		Geo.box(self, Vector3(0.56, 0.015, 1.16), Vector3(0, -0.075, 0), _mat)
	_light = OmniLight3D.new()
	_light.position = Vector3(0, -0.45, 0)
	_light.light_color = Color(0.86, 0.94, 1.0)
	_light.omni_range = 7.5
	_light.omni_attenuation = 1.1
	_light.light_energy = 0.0
	_light.shadow_enabled = cast_shadows
	_light.light_volumetric_fog_energy = 0.4
	_light.visible = false
	add_child(_light)


func _process(delta: float) -> void:
	if not is_on or not flicker:
		return
	_flick_t -= delta
	if _flick_t <= 0.0:
		var on := randf() > 0.35
		_flick_t = randf_range(0.03, 0.25) if randf() < 0.7 else randf_range(0.8, 2.5)
		_set_level(1.0 if on else 0.08)


func _set_level(v: float) -> void:
	_light.visible = v > 0.01
	_light.light_energy = energy * v
	_mat.emission_energy_multiplier = 3.2 * v


func power_on(delay: float = 0.0) -> void:
	if delay > 0.0:
		await get_tree().create_timer(delay).timeout
	if broken:
		GameState.play_3d("light_pop", global_position, -6.0)
		return
	GameState.play_3d("light_on", global_position, -8.0, randf_range(0.9, 1.1))
	for i in 3:
		_set_level(1.0)
		await get_tree().create_timer(randf_range(0.04, 0.1)).timeout
		_set_level(0.0)
		await get_tree().create_timer(randf_range(0.08, 0.25)).timeout
	_set_level(1.0)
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
	_set_level(1.6)
	await get_tree().create_timer(0.06).timeout
	_set_level(0.0)
	if _buzz:
		_buzz.stop()
