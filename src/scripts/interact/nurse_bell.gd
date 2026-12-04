class_name NurseBell
extends Node3D
## Panel sesterského zvonku u postele na pokoji 104. Zvonek má vlastní baterii,
## takže zvoní i bez proudu. Kontrolka bliká, zvuk se ozývá v pravidelných intervalech.

var ringing := false
var _player: AudioStreamPlayer3D
var _lamp_mat: StandardMaterial3D
var _t := 0.0
var _next := 1.5


func _ready() -> void:
	_lamp_mat = Mats.emissive_unique(Color(1.0, 0.08, 0.05), 0.0)
	if Props.has_model("call_panel"):
		Props.spawn(self, "call_panel", Vector3.ZERO, 0.0, false, {"lamp_red": _lamp_mat})
	else:
		Geo.box(self, Vector3(0.16, 0.24, 0.04), Vector3(0, 0, 0.02), Mats.plastic(Color(0.62, 0.59, 0.5)))
		Geo.cyl(self, 0.015, 0.012, Vector3(0, -0.06, 0.045), _lamp_mat, Vector3(90, 0, 0), 12)
	var sb := Geo.collider(self, Vector3(0.22, 0.3, 0.1), Vector3(0, 0, 0.04))
	sb.collision_layer = 1 | 2
	_player = GameState.OCCLUDED_AUDIO.new()
	_player.stream = GameState.sound("nurse_bell")
	_player.bus = "SFX"
	_player.unit_size = 6.0
	_player.max_distance = 40.0
	_player.volume_db = 2.0
	add_child(_player)
	_player.position = Vector3(0, 0, 0.1)


func _process(delta: float) -> void:
	_t += delta
	var blink := 0.5 + 0.5 * sin(_t * 6.0)
	_lamp_mat.emission_energy_multiplier = 0.3 + blink * 4.0
	if ringing:
		_next -= delta
		if _next <= 0.0:
			_next = randf_range(4.5, 6.5)
			_player.play()


func start() -> void:
	ringing = true
	_next = 0.8


func stop(abrupt: bool = true) -> void:
	ringing = false
	if abrupt:
		_player.stop()


func ring_once(volume: float = 4.0) -> void:
	(_player as Object).call("set_base_volume", volume)
	_player.play()


func get_prompt() -> String:
	return "Stisknout tlačítko zvonku" if ringing else ""


func interact(_p: Node) -> void:
	if not ringing:
		return
	stop()
	GameState.play_3d("flashlight_click", global_position, -2.0, 0.7)
	GameState.show_message("Zvonek utichl. Kontrolka ale bliká dál.")
	GameState.set_flag("bell_silenced")
