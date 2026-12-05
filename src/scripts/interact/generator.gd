class_name GeneratorProp
extends Node3D
## Záložní dieselový generátor. Startuje se tahem za šňůru – napoprvé a napodruhé nechytne.

signal started
signal failed_attempt(n: int)

var running := false
var attempts := 0
var _busy := false
var _model: Node3D
var _loop: AudioStreamPlayer3D
var _t := 0.0


func _ready() -> void:
	_model = Props.spawn(self, "generator", Vector3.ZERO, 0.0, true)
	var sb := Geo.collider(self, Vector3(1.8, 1.25, 0.95), Vector3(0, 0.62, 0))
	sb.collision_layer = 2


func _process(delta: float) -> void:
	if running:
		_t += delta
		_model.position = Vector3(sin(_t * 61.0) * 0.003, absf(sin(_t * 47.0)) * 0.004, cos(_t * 53.0) * 0.003)


func get_prompt() -> String:
	if running or _busy:
		return ""
	return "Zatáhnout za startovací šňůru"


func interact(player: Node) -> void:
	if running or _busy:
		return
	_busy = true
	attempts += 1
	if player is Player:
		(player as Player).shake(0.25, 0.35)
	GameState.play_3d("generator_pull", global_position + Vector3(-0.35, 0.6, 0.4), 0.0, randf_range(0.95, 1.05))
	await get_tree().create_timer(0.55, false).timeout
	if attempts < 3:
		GameState.play_3d("generator_sputter", global_position + Vector3(0, 0.6, 0), 0.0, 1.0 + attempts * 0.05)
		GameState.show_message("Motor zakašlal a zhasl. Zkus to znovu." if attempts == 1 else "Skoro to chytlo...")
		failed_attempt.emit(attempts)
		await get_tree().create_timer(1.2, false).timeout
		_busy = false
		return
	GameState.play_3d("generator_start", global_position + Vector3(0, 0.6, 0), 2.0)
	await get_tree().create_timer(1.6, false).timeout
	running = true
	_loop = AudioStreamPlayer3D.new()
	_loop.stream = GameState.loop_stream("generator_loop")
	_loop.bus = "SFX"
	_loop.volume_db = -2.0
	_loop.unit_size = 4.0
	_loop.max_distance = 30.0
	add_child(_loop)
	_loop.position = Vector3(0, 0.6, 0)
	_loop.play()
	_busy = false
	started.emit()
