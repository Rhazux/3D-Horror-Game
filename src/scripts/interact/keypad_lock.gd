class_name KeypadLock
extends Node3D
## Číselný zámek u dveří vyšetřovny. Po zadání správného kódu odemkne dveře.

signal unlocked
signal wrong_code

@export var code := "0317"
var door: HingedDoor
var solved := false
var _led: StandardMaterial3D


func _ready() -> void:
	_led = Mats.emissive_unique(Color(1.0, 0.08, 0.04), 1.5)
	if Props.has_model("keypad"):
		Props.spawn(self, "keypad", Vector3.ZERO, 0.0, false, {"lamp_red": _led})
	else:
		Geo.box(self, Vector3(0.14, 0.22, 0.03), Vector3(0, 0, 0.015), Mats.dark_metal())
	var sb := Geo.collider(self, Vector3(0.2, 0.28, 0.08), Vector3(0, 0, 0.03))
	sb.collision_layer = 1 | 2


func get_prompt() -> String:
	return "" if solved else "Zadat kód"


func interact(_p: Node) -> void:
	if solved:
		return
	get_tree().call_group("keypad_view", "open_keypad", self)


## Volá UI po potvrzení kódu. Vrací true, pokud je kód správně.
func try_code(entered: String) -> bool:
	if entered == code:
		solved = true
		_led.emission = Color(0.1, 1.0, 0.3)
		_led.albedo_color = Color(0.1, 0.6, 0.2)
		GameState.play_3d("keypad_ok", global_position, -2.0)
		if door:
			door.locked = false
			await get_tree().create_timer(0.8, false).timeout
			GameState.play_3d("door_unlock", door.handle_pos(), -2.0)
			door.set_open(true)
		unlocked.emit()
		return true
	GameState.play_3d("keypad_err", global_position, -2.0)
	wrong_code.emit()
	return false
