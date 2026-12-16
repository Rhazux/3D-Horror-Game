class_name Player
extends CharacterBody3D
## Hráč z pohledu první osoby: WASD pohyb, Shift sprint, myš rozhlížení, E interakce, F baterka.

signal focus_changed(prompt: String)

const SPEED := 2.5
const SPRINT := 4.3
const ACCEL := 9.0
const GRAVITY := 12.0
const BASE_SENS := 0.0022
const REACH := 2.5
const NOTICE_RANGE := 3.35
var out_of_reach := false
const HEAD_Y := 1.62

static var pointer_walk := false
var pointer_nav
var controls_enabled := true
var look_enabled := true
var flashlight_on := true
var flashlight_dead := false
var head: Node3D
var cam: Camera3D
var flashlight: SpotLight3D
var bounce: OmniLight3D
var ray: RayCast3D
var field_lens:=Vector3(.18,-.2,-.1)
var _field_axis := Vector3.ZERO

func set_field_torch(lens:Vector3, axis:Vector3)->void:
	field_lens=lens
	_field_axis=axis
	# Write after the finger rig has finished its pose for this rendered frame.
	_flash_pivot.global_transform=cam.global_transform*Transform3D(Basis.looking_at(axis,Vector3.UP),lens)

func clear_field_torch()->void:
	if is_instance_valid(flashlight) and flashlight.spot_angle!=36.:flashlight.spot_angle=36.
	field_lens=Vector3(.18,-.2,-.1)
	_field_axis=Vector3.ZERO

var _flash_pivot: Node3D
var _bob_t := 0.0
var _last_step := 0
var _last_footfall := 0
var _focus: Node = null
var _focus_prompt := ""
var _flicker_time := 0.0
# Static room signs. Use the existing beam hit, with no extra physics queries.
var sign_centers := PackedVector3Array()
var _flash_energy := 7.5
var _flash_k := 1.0   # automatické ztlumení baterky u blízkých povrchů (proti přepalu)
var _shake := 0.0
var _shake_time := 0.0
var _fov_kick := 0.0
var _sprint_time := 0.0
var _breath: AudioStreamPlayer
var _cutscene_tween: Tween
var _floor_ray: RayCast3D
var _bob_off := Vector3.ZERO   # houpání hlavy a třes (místní posun kamery)
var _roll := 0.0


func _ready() -> void:
	pointer_nav = load("res://scripts/cases/pointer_walk.gd").new()
	add_child(pointer_nav)
	add_to_group("player")
	add_to_group("settings_listeners")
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
	cam.fov = GameState.fov
	cam.near = 0.04
	cam.far = 90.0
	cam.current = true
	head.add_child(cam)
	# Pohyb běží ve fyzice, obraz se kreslí častěji (144 Hz+). Kamera proto není dítě
	# s interpolací: polohu bere z interpolované hlavy a natočení z aktuální myši,
	# takže pohyb je plynulý a rozhlížení bez zpoždění.
	cam.top_level = true
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF

	ray = RayCast3D.new()
	ray.target_position = Vector3(0, 0, -NOTICE_RANGE)
	ray.collision_mask = 1 | 2
	ray.add_exception(self)
	head.add_child(ray)   # paprsek interakce visí na hlavě (aktuální stav fyziky), ne na kameře

	_floor_ray = RayCast3D.new()
	_floor_ray.target_position = Vector3(0, -0.6, 0)
	_floor_ray.position = Vector3(0, 0.3, 0)
	_floor_ray.add_exception(self)
	add_child(_floor_ray)

	_flash_pivot = Node3D.new()
	_flash_pivot.top_level = true
	_flash_pivot.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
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
	flashlight.shadow_blur = 1.3
	flashlight.light_size = 0.04       # malá žárovka = jemně změkčené okraje stínů
	flashlight.light_projector = load("res://assets/textures/flashlight_cookie.png")
	flashlight.light_volumetric_fog_energy = 1.4
	flashlight.light_specular = 0.30
	_flash_pivot.add_child(flashlight)

	bounce = OmniLight3D.new()
	bounce.light_color = Color(1.0, 0.9, 0.78)
	bounce.light_energy = 0.12
	bounce.omni_range = 3.5
	bounce.omni_attenuation = 1.5
	bounce.light_volumetric_fog_energy = 0.0
	bounce.top_level = true
	add_child(bounce)
	_make_dust()
	apply_settings()

	_breath = AudioStreamPlayer.new()
	_breath.stream = GameState.loop_stream("breath_fast_loop")
	_breath.bus = "SFX"
	_breath.volume_db = -60.0
	add_child(_breath)

	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_flash_pivot.global_transform = cam.global_transform


func apply_settings() -> void:
	cam.fov = GameState.fov
	if _dust:
		_dust.emitting = GameState.dust
		_dust.visible = GameState.dust


var _dust: GPUParticles3D


## Prach poletující ve vzduchu kolem hráče – viditelný hlavně v kuželu baterky.
static func soft_fleck() -> GradientTexture2D:
	var spot:=GradientTexture2D.new()
	spot.width=32
	spot.height=32
	spot.fill=GradientTexture2D.FILL_RADIAL
	spot.fill_from=Vector2(.5,.5)
	spot.fill_to=Vector2(1.,.5)
	var g:=Gradient.new()
	g.colors=PackedColorArray([Color.WHITE,Color(1.,1.,1.,0.)])
	g.add_point(.47,Color(1.,1.,1.,.42))
	spot.gradient=g
	return spot

func _make_dust() -> void:
	_dust = GPUParticles3D.new()
	_dust.amount = 420
	_dust.lifetime = 9.0
	_dust.preprocess = 9.0
	_dust.local_coords = false
	_dust.fixed_fps = 30
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(4.5, 1.6, 4.5)
	pm.gravity = Vector3(0, -0.006, 0)
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 180.0
	pm.initial_velocity_min = 0.0
	pm.initial_velocity_max = 0.035
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.4
	pm.turbulence_noise_scale = 3.0
	pm.turbulence_noise_speed = Vector3(0.02, 0.01, 0.02)
	pm.turbulence_influence_min = 0.02
	pm.turbulence_influence_max = 0.06
	pm.scale_min = 0.5
	pm.scale_max = 1.4
	var a := Curve.new()
	a.add_point(Vector2(0.0, 0.0))
	a.add_point(Vector2(0.15, 1.0))
	a.add_point(Vector2(0.85, 1.0))
	a.add_point(Vector2(1.0, 0.0))
	var at := CurveTexture.new()
	at.curve = a
	pm.alpha_curve = at
	_dust.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.006, 0.006)
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = soft_fleck()
	m.albedo_color = Color(0.95, 0.9, 0.82, 0.72)
	m.roughness = 1.0
	m.disable_receive_shadows = true
	m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	q.material = m
	_dust.draw_pass_1 = q
	_dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_dust.visibility_aabb = AABB(Vector3(-6, -3, -6), Vector3(12, 6, 12))
	head.add_child(_dust)
	_dust.emitting = GameState.dust
	_dust.visible = GameState.dust


func _unhandled_input(event: InputEvent) -> void:
	if not controls_enabled:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and look_enabled:
		var sens := BASE_SENS * GameState.mouse_sensitivity
		var mm := event as InputEventMouseMotion
		var dy := mm.relative.y * (-1.0 if GameState.invert_y else 1.0)
		rotate_y(-mm.relative.x * sens)
		head.rotate_x(-dy * sens)
		head.rotation.x = clampf(head.rotation.x, deg_to_rad(-85), deg_to_rad(85))
	elif event.is_action_pressed("flashlight"):
		set_flashlight(not flashlight_on)
	elif event.is_action_pressed("cycle_record") and not field_records.is_empty():
		ray.force_raycast_update()
		_update_focus(true)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact"):
		# Revalidate after mouse input in the same frame and after a moving door.
		ray.force_raycast_update()
		_update_focus()
		if _focus != null and is_instance_valid(_focus):
			_focus.call("interact", self)


func set_flashlight(on: bool) -> void:
	flashlight_on = on
	_update_flash_visibility()
	GameState.play_2d("flashlight_click", -10.0)


func _update_flash_visibility() -> void:
	flashlight.visible = flashlight_on and not flashlight_dead
	bounce.visible = flashlight.visible


## Baterka na chvíli "umře" (událost). Hráč ji nemůže zapnout.
func kill_flashlight(dead: bool) -> void:
	flashlight_dead = dead
	if dead:
		GameState.play_2d("flashlight_die", -6.0)
	_update_flash_visibility()


func is_sprinting() -> bool:
	return controls_enabled and Input.is_action_pressed("sprint") and Vector2(velocity.x, velocity.z).length() > 2.0


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	var input := Vector2.ZERO
	if controls_enabled:
		input = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		if pointer_walk and is_instance_valid(pointer_nav):
			if input.is_zero_approx():input.y=pointer_nav.walk_input()
			else:pointer_nav.travel=0
	var dir := (transform.basis * Vector3(input.x, 0, input.y))
	dir.y = 0
	dir = dir.normalized() * minf(input.length(), 1.0)
	var spd := SPRINT if (controls_enabled and Input.is_action_pressed("sprint") and input.y < 0.1) else SPEED
	var target := dir * spd
	velocity.x = move_toward(velocity.x, target.x, ACCEL * delta)
	velocity.z = move_toward(velocity.z, target.z, ACCEL * delta)
	# GodotPhysics může u hrany židle vyčerpat všechny iterace dotykem
	# rovné podlahy. Na další pokus zmenšíme pouze rezervu při kontaktu.
	# Stejná kapsle, jeden pohyb na tik, bez přesunu přes překážku.
	var margin := safe_margin
	var floor_retry := get_slide_collision_count() == max_slides and is_on_floor() and get_position_delta().length_squared() < 0.00000001 and not input.is_zero_approx()
	if floor_retry:
		for i in get_slide_collision_count():
			if get_slide_collision(i).get_normal().y < 0.999:
				floor_retry = false
				break
	if floor_retry:
		safe_margin = minf(margin, 0.0002)
	move_and_slide()
	if floor_retry:
		safe_margin = margin
	_head_bob(delta)
	ray.force_raycast_update()
	_update_focus()
	_sync_cam(false)
	# zadýchání při běhu
	if is_sprinting():
		_sprint_time += delta
	else:
		_sprint_time = maxf(_sprint_time - delta * 0.6, 0.0)
	var bv := clampf((_sprint_time - 1.5) / 3.0, 0.0, 1.0)
	_breath.volume_db = lerpf(-60.0, -10.0, bv)
	if bv > 0.0 and not _breath.playing:
		_breath.play()
	elif bv <= 0.0 and _breath.playing:
		_breath.stop()


# A thin runner changes footfall only. Keep it out of the walkable collision mesh.
static func floor_surface(body: StaticBody3D, point: Vector3) -> String:
	if body.has_meta("runner"):
		var hit := body.to_local(point)
		var runner: Rect2 = body.get_meta("runner")
		if runner.has_point(Vector2(hit.x,hit.z)): return "carpet"
	return str(body.get_meta("surface","lino"))


static func step_family(surface: String) -> String:
	match surface:
		"wood", "carpet": return surface
		"concrete": return "boot"
		_: return "shoe"


func _surface() -> String:
	if _floor_ray.is_colliding():
		var c := _floor_ray.get_collider()
		if c is StaticBody3D:
			return floor_surface(c, _floor_ray.get_collision_point())
	return "lino"


func _head_bob(delta: float) -> void:
	var hspeed := Vector2(velocity.x, velocity.z).length()
	var running := hspeed > SPEED + 0.3
	if is_on_floor() and hspeed > 0.3:
		_bob_t += delta * hspeed * (2.2 if running else 2.6)
		var step := int(floor(_bob_t / PI))
		if step != _last_step:
			_last_step = step
			var surf := _surface()
			# Four distinct strikes per surface. Avoid an identical strike twice.
			_last_footfall = (_last_footfall + randi_range(1,3)) % 4
			var family := step_family(surf)
			var pitch := randf_range(.96,1.04) * (.91 if surf == "lino" else 1.0)
			var db := -13.0 if running else -16.0
			if surf == "lino": db -= 2.5
			if surf == "carpet": db -= 4.0
			GameState.play_2d("foley_%s%d" % [family, _last_footfall+1],db,pitch)
	else:
		_bob_t = lerpf(_bob_t, round(_bob_t / PI) * PI, delta * 4.0)
	var amp := clampf(hspeed / SPEED, 0.0, 1.6)
	var shake_off := Vector3.ZERO
	if _shake_time > 0.0:
		_shake_time -= delta
		var s := _shake * clampf(_shake_time * 2.0, 0.0, 1.0)
		shake_off = Vector3(randf_range(-s, s), randf_range(-s, s), 0) * 0.12
		_roll = randf_range(-s, s) * 0.08
	else:
		_roll = lerpf(_roll, 0.0, delta * 8.0)
	_bob_off = Vector3(cos(_bob_t) * 0.025 * amp, -absf(sin(_bob_t)) * 0.045 * amp + 0.02 * amp, 0) + shake_off
	_fov_kick = move_toward(_fov_kick, 0.0, delta * 25.0)
	var sprint_fov := 6.0 if running else 0.0
	cam.fov = lerpf(cam.fov, GameState.fov + sprint_fov - _fov_kick, clampf(delta * 6.0, 0, 1))


func shake(strength: float, duration: float) -> void:
	if GameState.calm_motion:
		strength *= 0.2
	_shake = maxf(_shake, strength)
	_shake_time = maxf(_shake_time, duration)
	if _shake_time <= duration:
		_shake = strength


func fov_kick(amount: float) -> void:
	_fov_kick = amount


# Limited forward lean for a reachable specimen. Never moves the collision body.
var field_offset:=Vector3.ZERO

func _sync_cam(interpolated := true) -> void:
	var origin := head.get_global_transform_interpolated().origin if interpolated else head.global_position
	var b := Basis(Vector3.UP, global_rotation.y) * Basis(Vector3.RIGHT, head.rotation.x) * Basis(Vector3.BACK, _roll)
	cam.global_transform = Transform3D(b, origin + b * _bob_off + field_offset)


## Okamžitý přesun hráče (načtení, sednutí): bez dojíždění interpolace.
func teleport(tf: Transform3D) -> void:
	global_transform = tf
	reset_physics_interpolation()
	_sync_cam()


func _sign_exposure(point: Vector3, normal: Vector3, distance: float) -> float:
	if distance >= 4.6 or absf(normal.y) > .25:
		return 1.0
	for center in sign_centers:
		var offset := center - point
		var squared := offset.length_squared()
		if squared > .36:
			continue
		# A plate on the far side of the wall must not affect this side.
		var depth := offset.dot(normal)
		if depth < -.06 or depth > .12:
			continue
		var weight := (1.0 - smoothstep(.22, .60, sqrt(squared))) * (1.0 - smoothstep(3.0, 4.6, distance))
		return 1.0 - .52 * weight
	return 1.0


func _process(delta: float) -> void:
	_sync_cam()
	var target_t := cam.global_transform
	target_t.origin += cam.global_transform.basis * field_lens
	var cur := _flash_pivot.global_transform
	var q := cur.basis.get_rotation_quaternion().slerp(target_t.basis.get_rotation_quaternion(), clampf(delta * 14.0, 0.0, 1.0))
	if _field_axis.is_zero_approx():
		_flash_pivot.global_transform=Transform3D(Basis(q),target_t.origin)
	else:
		_flash_pivot.global_transform=cam.global_transform*Transform3D(Basis.looking_at(_field_axis,Vector3.UP),field_lens)
	if flashlight.visible:
		var from := cam.global_position
		var to := from - _flash_pivot.global_transform.basis.z * 14.0
		var qr := PhysicsRayQueryParameters3D.create(from, to, 1)
		qr.exclude = [get_rid()]
		var hit := get_world_3d().direct_space_state.intersect_ray(qr)
		if not hit.is_empty():
			var p: Vector3 = hit["position"]
			var n: Vector3 = hit["normal"]
			bounce.global_position = bounce.global_position.lerp(p + n * 0.4, clampf(delta * 10.0, 0, 1))
			var dist := from.distance_to(p)
			bounce.light_energy = lerpf(0.12, 0.06, clampf(dist / 12.0, 0, 1)) * (0.45 if GameState.gi else 1.0)  # se SDFGI se odraz baterky počítá sám
			var k := lerpf(0.040, 1.0, smoothstep(0.45, 4.0, dist)) * _sign_exposure(p, n, dist)
			_flash_k = lerpf(_flash_k, k, clampf(delta * 8.0, 0, 1))
		else:
			bounce.light_energy = 0.0
			_flash_k = lerpf(_flash_k, 1.0, clampf(delta * 8.0, 0, 1))
		if _flicker_time <= 0.0 and flashlight.light_energy > 0.0:
			flashlight.light_energy = _flash_energy * _flash_k
	if _flicker_time > 0.0:
		_flicker_time -= delta
		var on := randf() > 0.45
		flashlight.light_energy = _flash_energy * (1.0 if on else randf_range(0.0, 0.15))
		if _flicker_time <= 0.0:
			flashlight.light_energy = _flash_energy


func flicker_flashlight(duration: float = 1.0) -> void:
	_flicker_time = duration


# A near miss on a table is common with paper-thin records. Test the line
# to the small object itself, never an expanded collision through a partition.
var field_records: Array[Node] = []
## Candidate order is fixed by placement, never by significance or discovery.
## The direct ray still handles doors, phones and other ordinary interactions.
var _nearby: Array[Node] = []
var _picked_target: Node
var _picked_direction := Vector3.ZERO
var _picked_eye := Vector3.ZERO
var _sight: PhysicsRayQueryParameters3D

func _visible_record(item:Node3D, centre:Vector3, side:Vector3) -> bool:
	if not _sight:
		_sight = PhysicsRayQueryParameters3D.create(Vector3.ZERO,Vector3.ZERO,3,[get_rid()])
	_sight.from = ray.global_position
	var space := get_world_3d().direct_space_state
	for offset:float in [0.0,-1.0,1.0]:
		_sight.to = centre + side * offset
		var hit := space.intersect_ray(_sight)
		if _find_interactable(hit.get("collider")) == item:
			return true
		# Never look around a wall. Edge samples only disambiguate stacked items.
		var obstruction := _find_interactable(hit.get("collider"))
		if not obstruction or not obstruction.is_in_group("field_records"):
			return false
	return false

func _near_record(direct: Node = null, cycle := false) -> Node:
	var eye := ray.global_position
	var forward := -ray.global_basis.z
	var best := INF
	var choice: Node
	var distant_hint := false
	_nearby.clear()
	if is_instance_valid(_picked_target) and (_picked_direction.dot(forward) < .991 or _picked_eye.distance_squared_to(eye) > .09):
		_picked_target = null
	for item in field_records:
		if not is_instance_valid(item):continue
		var centre:Vector3 = item.global_position + Vector3.UP * .027
		var offset := centre - eye
		var along := offset.dot(forward)
		if along < .08 or along > NOTICE_RANGE:continue
		var distance2 := offset.length_squared()
		if distance2 > NOTICE_RANGE * NOTICE_RANGE:continue
		var aimed := direct == item
		var miss2 := maxf(0.0,distance2-along*along)
		if not aimed and miss2 > .16:continue
		if item.is_queued_for_deletion() or not item.is_visible_in_tree():continue
		var radius := float(item.get_meta(&"focus_radius",.105))
		var limit := minf(.38,radius + .128*along)
		if not aimed and miss2 > limit*limit:continue
		var distant := distance2 > REACH * REACH and not (aimed and eye.distance_squared_to(ray.get_collision_point()) <= REACH*REACH)
		if distant and not aimed and miss2 > .023:continue
		if not aimed and not _visible_record(item,centre,ray.global_basis.x*radius*.55):continue
		if String(item.call("get_prompt")).is_empty():continue
		if distant or (item.has_method("in_tool_range") and not item.in_tool_range()):
			distant_hint = true
			continue
		var miss := sqrt(miss2)
		# An item on the next desk cannot steal focus from a real direct hit.
		var score := maxf(0.0,miss - radius*.55) / along + .008*along
		if aimed:score -= .032
		if item == _focus:score -= .018
		if score < best:
			best = score
			choice = item
		_nearby.append(item)
	if cycle and _nearby.size()>1:
		_picked_target = _nearby[(_nearby.find(_focus)+1)%_nearby.size()]
		_picked_direction = forward
		_picked_eye = eye
	if is_instance_valid(_picked_target) and _picked_target in _nearby:
		return _picked_target
	_picked_target = null
	out_of_reach = not choice and distant_hint
	return choice

func _update_focus(cycle := false) -> void:
	var found: Node = null
	out_of_reach = false
	if controls_enabled and ray.is_colliding():
		found = _find_interactable(ray.get_collider())
		if found != null:
			out_of_reach = ray.global_position.distance_to(ray.get_collision_point()) > REACH or (found.has_method("in_tool_range") and not found.in_tool_range())
	var selects_record := controls_enabled and not field_records.is_empty() and (not found or found.is_in_group("field_records"))
	var prompt := ""
	if selects_record:
		found = _near_record(found,cycle)
		if out_of_reach:prompt = "Move closer"
	elif controls_enabled:
		_picked_target = null
	if found != null:
		prompt = String(found.call("get_prompt"))
		if prompt.is_empty():
			found = null
			out_of_reach = false
		elif out_of_reach:
			prompt = "Move closer"
			found = null
		elif found.has_method("focus_label"):
			prompt = found.focus_label(prompt)
		if found and selects_record and _nearby.size()>1:
			prompt += tr("    [%s] Next item  %d/%d") % [preload("res://scripts/cases/case_brief.gd").key_name("cycle_record"),_nearby.find(found)+1,_nearby.size()]
	if found != _focus or prompt != _focus_prompt:
		_focus = found
		_focus_prompt = prompt
		focus_changed.emit(prompt)


func _find_interactable(n: Object) -> Node:
	var cur := n as Node
	var depth := 0
	while cur != null and depth < 6:
		if cur.has_method("interact") and cur.has_method("get_prompt"):
			return cur
		cur = cur.get_parent()
		depth += 1
	return null


func set_controls(enabled: bool) -> void:
	controls_enabled = enabled
	if not enabled:
		velocity.x = 0
		velocity.z = 0
		_focus = null
		_focus_prompt = ""
		focus_changed.emit("")


## Plynule natočí pohled k bodu (cutscény, jumpscary).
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


func is_looking_at(p: Vector3, cos_limit: float = 0.8) -> bool:
	var d := (p - cam.global_position).normalized()
	return d.dot(-cam.global_transform.basis.z) > cos_limit
