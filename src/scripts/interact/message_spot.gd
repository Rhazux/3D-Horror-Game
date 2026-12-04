class_name MessageSpot
extends StaticBody3D
## Jednoduchý interaktivní objekt, který jen zobrazí zprávu (zamčené dveře, výtah…).

@export var prompt := "Prohlédnout"
@export var message := ""
@export var sound := ""


func setup(size: Vector3, p_prompt: String, p_message: String, p_sound: String = "") -> MessageSpot:
	prompt = p_prompt
	message = p_message
	sound = p_sound
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	add_child(cs)
	return self


func get_prompt() -> String:
	return prompt


func interact(_player: Node) -> void:
	if sound != "":
		GameState.play_3d(sound, global_position, -4.0)
	GameState.show_message(message, 3.5)
