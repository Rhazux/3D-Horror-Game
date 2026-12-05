class_name PhoneProp
extends Node3D
## Starý telefon v kanceláři primáře. Může začít zvonit (hororová událost).

signal answered

var ringing := false
var _player: AudioStreamPlayer3D
var _handset: Node3D
var _next := 0.0
var _t := 0.0


func _ready() -> void:
	var body := Mats.solid(Color(0.08, 0.07, 0.06), 0.35)
	Geo.box(self, Vector3(0.2, 0.08, 0.22), Vector3(0, 0.04, 0), body)
	Geo.box(self, Vector3(0.16, 0.04, 0.12), Vector3(0, 0.09, -0.02), body, Vector3(-15, 0, 0))
	Geo.cyl(self, 0.06, 0.012, Vector3(0, 0.085, 0.05), Mats.solid(Color(0.75, 0.72, 0.65), 0.4), Vector3(-20, 0, 0), 18)
	_handset = Geo.node(self, Vector3(0, 0.15, -0.02))
	Geo.box(_handset, Vector3(0.22, 0.035, 0.05), Vector3.ZERO, body)
	for x in [-0.09, 0.09]:
		Geo.cyl(_handset, 0.03, 0.04, Vector3(x, -0.02, 0), body, Vector3.ZERO, 12)
	Geo.collider(self, Vector3(0.3, 0.2, 0.3), Vector3(0, 0.08, 0)).collision_layer = 2
	_player = GameState.OCCLUDED_AUDIO.new()
	_player.stream = GameState.sound("phone_ring")
	_player.bus = "SFX"
	_player.unit_size = 5.0
	_player.max_distance = 40.0
	add_child(_player)
	_player.position = Vector3(0, 0.1, 0)


func _process(delta: float) -> void:
	if not ringing:
		return
	_t += delta
	_handset.position.y = 0.125 + (absf(sin(_t * 40.0)) * 0.006 if _player.playing else 0.0)
	_next -= delta
	if _next <= 0.0:
		_next = 3.2
		_player.play()


func ring() -> void:
	ringing = true
	_next = 0.0


func get_prompt() -> String:
	return "Zvednout telefon" if ringing else "Zvednout sluchátko"


func interact(_p: Node) -> void:
	if not ringing:
		GameState.play_3d("flashlight_click", global_position, -6.0, 0.6)
		GameState.show_message("Ve sluchátku je jen ticho... a velmi tiché, pravidelné dýchání.", 3.5)
		return
	ringing = false
	_player.stop()
	_handset.position.y = 0.2
	GameState.play_2d("whisper", 2.0)
	GameState.show_message("*šepot*  „Tu obálku jí dejte. Řekněte jí, že jsem ji chtěl donést sám.“", 4.5)
	answered.emit()
