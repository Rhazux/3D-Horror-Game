class_name TriggerZone
extends Area3D
## Oblast, která hlásí vstup a výstup hráče.

signal player_entered
signal player_exited

var player_inside := false


func setup(size: Vector3) -> TriggerZone:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	monitorable = false
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	add_child(cs)
	body_entered.connect(_on_enter)
	body_exited.connect(_on_exit)
	return self


func _on_enter(b: Node3D) -> void:
	if b.is_in_group("player"):
		player_inside = true
		player_entered.emit()


func _on_exit(b: Node3D) -> void:
	if b.is_in_group("player"):
		player_inside = false
		player_exited.emit()
