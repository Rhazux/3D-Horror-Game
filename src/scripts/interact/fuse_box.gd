class_name FuseBox
extends Node3D
## Rozvodná skříň v sesterně. Počátek = povrch zdi, skříň míří do +Z.
## Postup: otevřít -> (chybí pojistka) -> vložit pojistku -> zapnout hlavní jistič.

signal checked
signal fuse_inserted
signal power_on

var door_open := false
var has_fuse := false
var powered := false
var _door_pivot: Node3D
var _lever_pivot: Node3D
var _fuse_node: Node3D
var _lamp_mat: StandardMaterial3D
var _busy := false


func _ready() -> void:
	_lamp_mat = Mats.emissive_unique(Color(1.0, 0.08, 0.04), 0.6)
	if Props.has_model("fuse_box_body"):
		Props.spawn(self, "fuse_box_body", Vector3.ZERO, 0.0, false, {"lamp_red": _lamp_mat})
	else:
		Geo.box(self, Vector3(0.62, 0.82, 0.18), Vector3(0, 0, 0.09), Mats.metal_green())
	Geo.collider(self, Vector3(0.64, 0.84, 0.2), Vector3(0, 0, 0.1))
	# dvířka (pant vlevo)
	_door_pivot = Geo.node(self, Vector3(-0.31, 0, 0.19))
	if Props.has_model("fuse_box_door"):
		Props.spawn(_door_pivot, "fuse_box_door", Vector3.ZERO, 0.0, false)
	else:
		Geo.box(_door_pivot, Vector3(0.62, 0.82, 0.015), Vector3(0.31, 0, 0), Mats.metal_green())
	Geo.label(_door_pivot, "ROZVADĚČ\n230 V", Vector3(0.31, -0.02, 0.012), Vector3.ZERO, 40, 0.0014, Color(0.12, 0.12, 0.1))
	# páka hlavního jističe
	_lever_pivot = Geo.node(self, Vector3(0, -0.2, 0.1))
	if Props.has_model("fuse_lever"):
		Props.spawn(_lever_pivot, "fuse_lever", Vector3.ZERO, 0.0, false)
	else:
		Geo.box(_lever_pivot, Vector3(0.03, 0.03, 0.14), Vector3(0, 0, 0.07), Mats.plastic(Color(0.5, 0.05, 0.04)))
	_lever_pivot.rotation_degrees.x = -60.0
	# pojistka ve třetí patici (zatím skrytá)
	_fuse_node = Geo.node(self, Vector3(0.16, 0.17, 0.13))
	_fuse_node.rotation_degrees.z = 90.0
	if Props.has_model("fuse"):
		Props.spawn(_fuse_node, "fuse", Vector3.ZERO, 0.0, false)
	_fuse_node.visible = false
	Geo.label(self, "HLAVNÍ VYPÍNAČ", Vector3(0, -0.07, 0.102), Vector3.ZERO, 22, 0.0012, Color(0.1, 0.1, 0.1))


func get_prompt() -> String:
	if _busy:
		return ""
	if not door_open:
		return "Otevřít rozvodnou skříň"
	if powered:
		return ""
	if has_fuse:
		return "Zapnout hlavní jistič"
	if GameState.has_item("fuse"):
		return "Vložit pojistku"
	return "Prohlédnout rozvodnou skříň"


func interact(_player: Node) -> void:
	if _busy:
		return
	if not door_open:
		_busy = true
		door_open = true
		GameState.play_3d("fusebox_open", global_position + Vector3(0, 0, 0.2), -2.0)
		var tw := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(_door_pivot, "rotation:y", deg_to_rad(-115.0), 0.9)
		await tw.finished
		_busy = false
		_after_open_check()
		return
	if powered:
		return
	if not has_fuse:
		if GameState.has_item("fuse"):
			_insert_fuse()
		else:
			_after_open_check()
		return
	_switch_on()


func _after_open_check() -> void:
	if has_fuse or GameState.has_item("fuse"):
		return
	GameState.show_message("V jedné patici chybí pojistka. Bez ní dveře nedostanou proud.", 4.0)
	checked.emit()


func _insert_fuse() -> void:
	GameState.remove_item("fuse")
	has_fuse = true
	_fuse_node.visible = true
	GameState.play_3d("fuse_insert", _fuse_node.global_position, -2.0)
	GameState.show_message("Pojistka zapadla na své místo.")
	fuse_inserted.emit()


func _switch_on() -> void:
	_busy = true
	var tw := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_property(_lever_pivot, "rotation:x", deg_to_rad(60.0), 0.35)
	await tw.finished
	GameState.play_3d("breaker_on", global_position + Vector3(0, 0, 0.2), 0.0)
	_lamp_mat.emission = Color(0.1, 1.0, 0.3)
	_lamp_mat.albedo_color = Color(0.1, 0.6, 0.2)
	_lamp_mat.emission_energy_multiplier = 3.0
	powered = true
	_busy = false
	power_on.emit()
