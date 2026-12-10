extends AudioStreamPlayer3D
## Prostorový zvuk s jednoduchou okluzí.
## Pokud je mezi kamerou (posluchačem) a zdrojem zeď, zvuk se ztiší a ztlumí se výšky,
## takže hráč slyší, že zvuk přichází "zpoza zdi" (např. kroky ze sousední místnosti).

@export var occlusion_enabled := true
var base_volume_db := 0.0
var _timer := 0.0
var _occ := 0.0
var _target := 0.0


func _ready() -> void:
	base_volume_db = volume_db
	attenuation_filter_db = -12.0


func set_base_volume(db: float) -> void:
	base_volume_db = db
	volume_db = db - 10.0 * _occ


func _physics_process(delta: float) -> void:
	if not playing or not occlusion_enabled:
		return
	_timer -= delta
	if _timer <= 0.0:
		# far or inaudible sources need no ray every frame: check them less often
		var cam := get_viewport().get_camera_3d()
		var dist := cam.global_position.distance_to(global_position) if cam else 0.0
		if max_distance > 0.0 and dist > max_distance:
			_timer = 0.5
			return
		_timer = 0.12 if dist < 8.0 else 0.25
		_target = 1.0 if _is_occluded() else 0.0
	_occ = move_toward(_occ, _target, delta * 4.0)
	volume_db = base_volume_db - 10.0 * _occ
	attenuation_filter_cutoff_hz = lerpf(12000.0, 900.0, _occ)


func _is_occluded() -> bool:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return false
	var from := cam.global_position
	var to := global_position
	if from.distance_to(to) < 1.0:
		return false
	var q := PhysicsRayQueryParameters3D.create(from, to, 1)
	var players := get_tree().get_nodes_in_group("player")
	if players.size() > 0 and players[0] is CollisionObject3D:
		q.exclude = [(players[0] as CollisionObject3D).get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return false
	return (hit["position"] as Vector3).distance_to(to) > 0.8
