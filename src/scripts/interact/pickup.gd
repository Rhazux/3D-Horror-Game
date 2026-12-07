class_name Pickup
extends Node3D
## Předmět, který lze sebrat (klíč, pojistka). Po sebrání se uloží do inventáře.

signal picked

@export var item_id := "key"
@export var model := "key"
@export var model_scale := 1.0
## Barva visačky klíče (alfa 0 = výchozí červená).
@export var tag_color := Color(0, 0, 0, 0)

var _glint: OmniLight3D
var _t := 0.0


func _ready() -> void:
	var vis := Node3D.new()
	vis.scale = Vector3.ONE * model_scale
	add_child(vis)
	if Props.has_model(model):
		var ov := {}
		if tag_color.a > 0.0:
			ov["red_plastic"] = Mats.plastic(tag_color)
		Props.spawn(vis, model, Vector3.ZERO, 0.0, false, ov)
	else:
		Geo.box(vis, Vector3(0.09, 0.02, 0.03), Vector3(0, 0.01, 0), Mats.solid(Color(0.8, 0.65, 0.3), 0.3, 1.0))
	var sb := StaticBody3D.new()
	sb.collision_layer = 2
	sb.collision_mask = 0
	add_child(sb)
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(0.24, 0.14, 0.24)
	cs.shape = sh
	cs.position = Vector3(0, 0.05, 0)
	sb.add_child(cs)
	# jemný odlesk, aby šel předmět v baterce najít
	_glint = Geo.omni(self, Vector3(0, 0.12, 0.05), Color(1.0, 0.9, 0.7), 0.05, 0.5)


func _process(delta: float) -> void:
	_t += delta
	_glint.light_energy = 0.04 + 0.03 * (0.5 + 0.5 * sin(_t * 2.2))


func get_prompt() -> String:
	return tr("inventory.take").format({"item": GameState.item_name(item_id)})


func interact(_player: Node) -> void:
	GameState.add_item(item_id)
	GameState.play_2d("pickup_key" if item_id == "key" else "pickup_item", -4.0)
	GameState.show_message(tr("inventory.collected").format({"item": GameState.item_name(item_id)}))
	picked.emit()
	queue_free()
