extends AudioStreamPlayer3D
## Prostorový zvuk s jednoduchou okluzí.
## Pokud je mezi kamerou (posluchačem) a zdrojem zeď, zvuk se ztiší a ztlumí se výšky,
## takže hráč slyší, že zvuk přichází "zpoza zdi" (např. kroky ze sousední místnosti).

@export var occlusion_enabled := true
var base_volume_db := 0.0
# Directed one-shots must remain distinguishable from continuous machinery and rain.
# Preserve the existing response for doors, movement, field recordings and loops.
var field_event := false
var _timer := 0.0
var _occ := 0.0
var _target := 0.0


func _ready() -> void:
	base_volume_db = volume_db
	attenuation_filter_db = -8.0 if field_event else -12.0


func set_base_volume(db: float) -> void:
	base_volume_db = db
	_apply_filter()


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
		_target = _coverage(cam)
	if _occ == _target: return  # No repeated server calls while the filter is stationary.
	_occ = move_toward(_occ, _target, delta * 5.0)
	_apply_filter()


func prime_occlusion() -> void:
	# Apply at the actual emitter position before the first transient.
	if not occlusion_enabled: return
	_target = _coverage(get_viewport().get_camera_3d())
	_occ = _target
	_timer = 0.13
	_apply_filter()


func _apply_filter() -> void:
	volume_db = base_volume_db - (4.0 if field_event else 10.0) * _occ
	attenuation_filter_cutoff_hz = 12000.0 * pow(0.20 if field_event else 0.075, _occ)


func _coverage(cam: Camera3D) -> float:
	if not cam or not is_inside_tree(): return 0.0
	var origin := cam.global_position
	var target := global_position
	if origin.distance_to(target) < 0.44: return 0.0
	var query := PhysicsRayQueryParameters3D.create(origin, target, 1)
	var listener := get_tree().get_first_node_in_group("player") as CollisionObject3D
	if listener: query.exclude = [listener.get_rid()]
	var space := get_world_3d().direct_space_state
	var partial := 0.0
	# Three paths from the head to the same point soften the doorway boundary.
	for offset: float in [0.0, -0.134, 0.134]:
		query.from = origin + cam.global_basis.x * offset
		var hit := space.intersect_ray(query)
		if hit.is_empty() or (hit.position as Vector3).distance_to(target) < 0.09: continue
		partial += 0.78 if hit.collider is AnimatableBody3D else 1.0
	return partial / 3.0
