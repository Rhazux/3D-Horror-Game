class_name Player
extends CharacterBody3D
## Hráč z pohledu první osoby: WASD pohyb, myš rozhlížení, E interakce, F baterka.

signal focus_changed(prompt: String)

const SPEED := 2.5
const ACCEL := 9.0
const GRAVITY := 12.0
const BASE_SENS := 0.0022
const REACH := 2.3
const HEAD_Y := 1.62

var controls_enabled := true
var flashlight_on := true
var head: Node3D
var cam: Camera3D
var flashlight: SpotLight3D
var bounce: OmniLight3D
var ray: RayCast3D
var _flash_pivot: Node3D
var _bob_t := 0.0
var _last_step := 0
var _focus: Node = null
var _focus_prompt := ""
var _flicker_time := 0.0
var _flash_energy := 7.5
var _look_target := Vector2.ZERO
var _cutscene_tween: Tween


func _ready() -> void:
	add_to_group("player")
	collision_layer = 1
	collision_mask = 1
	floor_snap_length = 0.3
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.75
	cs.shape = cap
	cs.position.y = 0.875
	add_child(cs)

	head = Node3D.new()
	head.position.y = HEAD_Y
	add_child(head)
	cam = Camera3D.new()
	cam.fov = 72.0
	cam.near = 0.04
	cam.far = 80.0
	cam.current = true
	head.add_child(cam)

	ray = RayCast3D.new()
	ray.target_position = Vector3(0, 0, -REACH)
	ray.collision_mask = 1 | 2
	ray.add_exception(self)
	cam.add_child(ray)

	# baterka zpožděně následuje pohled (houpání ruky)
	_flash_pivot = Node3D.new()
	_flash_pivot.top_level = true
	add_child(_flash_pivot)
	flashlight = SpotLight3D.new()
	flashlight.light_color = Color(1.0, 0.93, 0.8)
	flashlight.light_energy = _flash_energy
	flashlight.spot_range = 20.0
	flashlight.spot_angle = 36.0
	flashlight.spot_angle_attenuation = 1.4
	flashlight.spot_attenuation = 0.75
	flashlight.shadow_enabled = true
	flashlight.shadow_bias = 0.03
	flashlight.light_projector = load("res://assets/textures/flashlight_cookie.png")
	flashlight.light_volumetric_fog_energy = 1.4
	flashlight.light_specular = 0.6
	_flash_pivot.add_child(flashlight)

	# falešné odražené světlo v místě, kam baterka míří
	bounce = OmniLight3D.new()
	bounce.light_color = Color(1.0, 0.9, 0.78)
	bounce.light_energy = 0.12
	bounce.omni_range = 3.5
	bounce.omni_attenuation = 1.5
	bounce.light_volumetric_fog_energy = 0.0
	bounce.top_level = true
	add_child(bounce)

	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_flash_pivot.global_transform = cam.global_transform


func _unhandled_input(event: InputEvent) -> void:
	if not controls_enabled:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var sens := BASE_SENS * GameState.mouse_sensitivity
		var mm := event as InputEventMouseMotion
		rotate_y(-mm.relative.x * sens)
		head.rotate_x(-mm.relative.y * sens)
		head.rotation.x = clampf(head.rotation.x, deg_to_rad(-85), deg_to_rad(85))
	elif event.is_action_pressed("flashlight"):
		set_flashlight(not flashlight_on)
	elif event.is_action_pressed("interact"):
		if _focus != null and is_instance_valid(_focus):
			_focus.call("interact", self)


func set_flashlight(on: bool) -> void:
	flashlight_on = on
	flashlight.visible = on
	bounce.visible = on
	GameState.play_2d("flashlight_click", -10.0)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	var input := Vector2.ZERO
	if controls_enabled:
		input = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var dir := (transform.basis * Vector3(input.x, 0, input.y))
	dir.y = 0
	dir = dir.normalized() * minf(input.length(), 1.0)
	var target := dir * SPEED
	velocity.x = move_toward(velocity.x, target.x, ACCEL * delta)
	velocity.z = move_toward(velocity.z, target.z, ACCEL * delta)
	move_and_slide()
	_head_bob(delta)
	_update_focus()


func _head_bob(delta: float) -> void:
	var hspeed := Vector2(velocity.x, velocity.z).length()
	if is_on_floor() and hspeed > 0.3:
		_bob_t += delta * hspeed * 2.6
		var step := int(floor(_bob_t / PI))
		if step != _last_step:
			_last_step = step
			GameState.play_2d("step_%d" % randi_range(1, 4), -14.0, randf_range(0.9, 1.08))
	else:
		_bob_t = lerpf(_bob_t, round(_bob_t / PI) * PI, delta * 4.0)
	var amp := clampf(hspeed / SPEED, 0.0, 1.0)
	cam.position.y = -absf(sin(_bob_t)) * 0.045 * amp + 0.02 * amp
	cam.position.x = cos(_bob_t) * 0.025 * amp


func _process(delta: float) -> void:
	# zpožděné následování baterky
	var target_t := cam.global_transform
	target_t.origin += cam.global_transform.basis * Vector3(0.18, -0.2, -0.1)
	var cur := _flash_pivot.global_transform
	var q := cur.basis.get_rotation_quaternion().slerp(target_t.basis.get_rotation_quaternion(), clampf(delta * 14.0, 0.0, 1.0))
	_flash_pivot.global_transform = Transform3D(Basis(q), target_t.origin)
	# odražené světlo
	if flashlight_on:
		var from := cam.global_position
		var to := from - _flash_pivot.global_transform.basis.z * 14.0
		var qr := PhysicsRayQueryParameters3D.create(from, to, 1)
		qr.exclude = [get_rid()]
		var hit := get_world_3d().direct_space_state.intersect_ray(qr)
		if not hit.is_empty():
			var p: Vector3 = hit["position"]
			var n: Vector3 = hit["normal"]
			bounce.global_position = bounce.global_position.lerp(p + n * 0.4, clampf(delta * 10.0, 0, 1))
			var d := from.distance_to(p)
			bounce.light_energy = lerpf(0.45, 0.06, clampf(d / 12.0, 0, 1))
		else:
			bounce.light_energy = 0.0
	# problikávání baterky při událostech
	if _flicker_time > 0.0:
		_flicker_time -= delta
		var on := randf() > 0.45
		flashlight.light_energy = _flash_energy * (1.0 if on else randf_range(0.0, 0.15))
		if _flicker_time <= 0.0:
			flashlight.light_energy = _flash_energy


func flicker_flashlight(duration: float = 1.0) -> void:
	_flicker_time = duration


func _update_focus() -> void:
	var found: Node = null
	if controls_enabled and ray.is_colliding():
		found = _find_interactable(ray.get_collider())
	var prompt := ""
	if found != null:
		prompt = String(found.call("get_prompt"))
		if prompt == "":
			found = null
	if found != _focus or prompt != _focus_prompt:
		_focus = found
		_focus_prompt = prompt
		focus_changed.emit(prompt)


func _find_interactable(n: Object) -> Node:
	var cur := n as Node
	var depth := 0
	while cur != null and depth < 5:
		if cur.has_method("interact") and cur.has_method("get_prompt"):
			return cur
		cur = cur.get_parent()
		depth += 1
	return null


func set_controls(enabled: bool) -> void:
	controls_enabled = enabled
	if not enabled:
		_focus = null
		_focus_prompt = ""
		focus_changed.emit("")


## Plynule natočí pohled k bodu (použito v závěru hry).
func look_toward(p: Vector3, time: float = 1.0) -> void:
	var to := p - head.global_position
	var yaw := atan2(-to.x, -to.z)
	var pitch := atan2(to.y, Vector2(to.x, to.z).length())
	if _cutscene_tween:
		_cutscene_tween.kill()
	_cutscene_tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var cur_yaw := rotation.y
	var diff := wrapf(yaw - cur_yaw, -PI, PI)
	_cutscene_tween.tween_property(self, "rotation:y", cur_yaw + diff, time)
	_cutscene_tween.tween_property(head, "rotation:x", pitch, time)
