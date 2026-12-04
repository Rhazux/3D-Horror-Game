class_name NoteItem
extends Node3D
## Papír s textem, který lze přečíst. Otevře se v NoteView (UI).

signal read

@export var note_id := "note"
@export var title := ""
@export_multiline var text := ""
@export var paper_file := "paper_a.png"


func _ready() -> void:
	Geo.paper(self, Vector3(0, 0.003, 0), 0.0, paper_file, 0.21)
	var sb := StaticBody3D.new()
	sb.collision_layer = 2
	sb.collision_mask = 0
	add_child(sb)
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(0.26, 0.06, 0.32)
	cs.shape = sh
	sb.add_child(cs)


func get_prompt() -> String:
	return "Číst"


func interact(_player: Node) -> void:
	GameState.play_2d("paper", -6.0)
	get_tree().call_group("note_view", "open_note", title, text)
	GameState.set_flag("read_" + note_id)
	read.emit()
