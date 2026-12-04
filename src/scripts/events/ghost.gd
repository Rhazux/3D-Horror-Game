class_name Ghost
extends Node3D
## Duch pana Nováka. Model z Blenderu (ghost.glb) má samostatně pohyblivou hlavu a ruce,
## animace jsou procedurální: dýchání, kymácení, nepravidelné škubání hlavou,
## trhaný "stop-motion" pohyb při pronásledování a výpad s nataženýma rukama.

signal caught_player

enum Mode { HIDDEN, IDLE, STALK, LUNGE }

static var _skin: StandardMaterial3D
static var _gown: StandardMaterial3D

var mode := Mode.HIDDEN
var target: Node3D            # koho sleduje (kamera hráče)
var stalk_speed := 2.6
var catch_distance := 1.1
var head: Node3D
var arm_l: Node3D
var arm_r: Node3D
var body: Node3D
var _t := 0.0
var _twitch := 0.0
var _head_goal := Vector3.ZERO
var _step_t := 0.0
var _arm_raise := 0.0
var _arm_goal := 0.0
var _drag: AudioStreamPlayer3D


static func skin_mat() -> StandardMaterial3D:
	if _skin == null:
		_skin = StandardMaterial3D.new()
		_skin.albedo_color = Color(0.6, 0.63, 0.6)
		_skin.albedo_texture = Mats.tex("sheet_albedo.png")
		_skin.uv1_triplanar = true
		_skin.uv1_scale = Vector3(3, 3, 3)
		_skin.roughness = 0.55
		_skin.rim_enabled = true
		_skin.rim = 0.9
		_skin.rim_tint = 0.4
		_skin.emission_enabled = true
		_skin.emission = Color(0.12, 0.15, 0.16)
		_skin.emission_energy_multiplier = 0.35
		_skin.backlight_enabled = true
		_skin.backlight = Color(0.25, 0.3, 0.3)
	return _skin


static func gown_mat() -> StandardMaterial3D:
	if _gown == null:
		_gown = (Mats.pbr("sheet", 2.0, false, Color(0.78, 0.84, 0.78), 1.0) as StandardMaterial3D).duplicate()
		_gown.cull_mode = BaseMaterial3D.CULL_DISABLED
		_gown.emission_enabled = true
		_gown.emission = Color(0.1, 0.12, 0.12)
		_gown.emission_energy_multiplier = 0.3
		_gown.rim_enabled = true
		_gown.rim = 0.6
	return _gown


func _ready() -> void:
	visible = false
	if Props.has_model("ghost"):
		var scene: PackedScene = load(Props.MODELS + "ghost.glb")
		var inst := scene.instantiate()
		add_child(inst)
		Props.remap_materials(inst)
		body = inst
		head = inst.find_child("ghost_head", true, false) as Node3D
		arm_l = inst.find_child("ghost_arm_l", true, false) as Node3D
		arm_r = inst.find_child("ghost_arm_r", true, false) as Node3D
	else:
		body = Node3D.new()
		add_child(body)
		Geo.cyl(body, 0.18, 1.5, Vector3(0, 0.75, 0), gown_mat())
		head = Geo.node(body, Vector3(0, 1.55, 0.05))
		Geo.mesh(head, SphereMesh.new(), skin_mat(), Vector3(0, 0.1, 0)).scale = Vector3(0.2, 0.26, 0.22)
		arm_l = Geo.node(body, Vector3(-0.2, 1.44, 0.05))
		arm_r = Geo.node(body, Vector3(0.2, 1.44, 0.05))
		for a: Node3D in [arm_l, arm_r]:
			Geo.cyl(a, 0.035, 0.8, Vector3(0, -0.4, 0.05), skin_mat())
	_drag = AudioStreamPlayer3D.new()
	_drag.bus = "SFX"
	_drag.unit_size = 3.0
	_drag.max_distance = 25.0
	add_child(_drag)
	_drag.position = Vector3(0, 0.3, 0)


func appear(pos: Vector3, look_at_target: Node3D = null) -> void:
	global_position = pos
	target = look_at_target
	visible = true
	mode = Mode.IDLE
	_arm_goal = 0.0
	if target:
		_face(target.global_position, 1.0)


func vanish() -> void:
	visible = false
	mode = Mode.HIDDEN
	_arm_goal = 0.0
	_arm_raise = 0.0


func stalk(t: Node3D, speed: float) -> void:
	target = t
	stalk_speed = speed
	mode = Mode.STALK
	_arm_goal = 0.35
	_step_t = 0.0


## Výpad k hráči: duch se během `dur` sekund přiblíží těsně ke kameře s nataženýma rukama.
func lunge(cam: Camera3D, dur: float = 0.28, dist: float = 0.55) -> void:
	mode = Mode.LUNGE
	target = cam
	_arm_goal = 1.0
	var fwd := -cam.global_transform.basis.z
	fwd.y = 0
	fwd = fwd.normalized()
	var end := cam.global_position + fwd * dist - Vector3(0, 1.62, 0)
	end.y = global_position.y
	var tw := create_tween().set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	tw.tween_property(self, "global_position", end, dur)


## Umístí ducha přímo před kameru (pro jumpscare).
func place_in_front(cam: Camera3D, dist: float) -> void:
	var fwd := -cam.global_transform.basis.z
	fwd.y = 0
	fwd = fwd.normalized()
	var p := cam.global_position + fwd * dist
	p.y = cam.global_position.y - 1.62
	appear(p, cam)


func _face(p: Vector3, weight: float) -> void:
	var d := p - global_position
	d.y = 0
	if d.length() < 0.01:
		return
	var yaw := atan2(d.x, d.z)
	rotation.y = lerp_angle(rotation.y, yaw, weight)


func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	# dýchání a kymácení
	if body:
		body.rotation.z = sin(_t * 0.9) * 0.03
		body.rotation.x = 0.06 + sin(_t * 1.3) * 0.015
	# škubání hlavou
	_twitch -= delta
	var fast := mode == Mode.LUNGE or mode == Mode.STALK
	if _twitch <= 0.0:
		_twitch = randf_range(0.08, 0.25) if fast else randf_range(0.5, 2.0)
		var amp := 1.6 if fast else 1.0
		_head_goal = Vector3(deg_to_rad(randf_range(-15, 25) * amp), deg_to_rad(randf_range(-25, 25) * amp), deg_to_rad(randf_range(-40, 40) * amp))
	if head:
		head.rotation = head.rotation.lerp(_head_goal, clampf(delta * 28.0, 0, 1))
	# ruce
	_arm_raise = move_toward(_arm_raise, _arm_goal, delta * 3.5)
	if arm_l and arm_r:
		var sway := sin(_t * 1.7) * 0.05
		arm_l.rotation = Vector3(-_arm_raise * 1.45 + sway, 0, -0.05 - _arm_raise * 0.15)
		arm_r.rotation = Vector3(-_arm_raise * 1.35 - sway, 0, 0.05 + _arm_raise * 0.15)
	if target and mode != Mode.HIDDEN:
		_face(target.global_position, 1.0 if mode == Mode.LUNGE else clampf(delta * 6.0, 0, 1))
	if mode == Mode.STALK:
		_stalk_step(delta)


func _stalk_step(delta: float) -> void:
	_step_t -= delta
	if _step_t > 0.0:
		return
	# trhaný pohyb: duch vždy chvíli stojí a pak "přeskočí" kus dopředu
	var interval := randf_range(0.12, 0.3)
	_step_t = interval
	var tp := target.global_position
	tp.y = global_position.y
	var d := tp - global_position
	var dist := d.length()
	if dist < catch_distance:
		mode = Mode.IDLE
		caught_player.emit()
		return
	var step := minf(stalk_speed * interval * randf_range(0.8, 1.5), dist)
	var dir := d / dist
	var side := Vector3(-dir.z, 0, dir.x) * randf_range(-0.06, 0.06)
	global_position += dir * step + side
	if randf() < 0.35:
		_drag.stream = GameState.sound("step_%d" % randi_range(1, 4))
		_drag.pitch_scale = randf_range(0.55, 0.7)
		_drag.volume_db = -2.0
		_drag.play()
