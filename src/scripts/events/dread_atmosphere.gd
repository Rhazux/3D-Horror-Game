class_name DreadAtmosphere
extends Node
## One horror character for every address and difficulty: old, half-working light,
## deep shadows and a paced soundscape that comes from believable places.
##
## Lights: every fitting is dimmed; a deterministic share of them (per case code) is
## faulty and flickers in irregular bursts, a smaller share is dead. Lights near
## evidence never die, so records stay readable with the torch.
## Sound: quiet and tense phases alternate. Events never repeat back to back, use
## several variants, keep a distance and are occluded by walls and closed doors
## (GameState.play_3d uses occluded audio). Some events echo the public story of the
## case (the victim and the place of discovery) and never point to a person.

const LIGHT_SCALE := 0.62          # all fittings run on old, tired tubes
const AMBIENT_SCALE := 0.5         # deep shadows between the fittings
const FAULTY_SHARE := 0.3
const DEAD_SHARE := 0.12
const EVIDENCE_SAFE := 3.5         # metres around a record where no light dies

var level: HospitalLevel
var player: Node3D
var case_data: Dictionary
var _rng := RandomNumberGenerator.new()
var _faulty: Array[Dictionary] = []
var _phase := "calm"
var _phase_left := 0.0
var _next_event := 0.0
var _silence := 0.0
var _last_kind := ""
var _last_variant := {}
var _whisper_rest := 0.0
var _echoes_done := {}
var _active: AudioStreamPlayer3D
var played := []                    # [time, kind] for tests and tuning

const KINDS := {
	"pipes": {"clips": ["pipe_knock_1", "pipe_knock_2", "pipe_knock_3", "distant_metal"], "strong": false, "caption": "Pipes knock inside the wall."},
	"creak": {"clips": ["creak_1", "creak_2", "creak_3", "lamp_creak"], "strong": false, "caption": "The old structure creaks."},
	"light": {"clips": ["light_crackle_1", "light_crackle_2", "light_pop"], "strong": false, "caption": "A failing tube crackles."},
	"door": {"clips": ["door_creak_1", "door_creak_2", "hinge_wood", "hinge_metal"], "strong": true, "caption": "A door creaks somewhere nearby."},
	"steps": {"clips": ["step_1", "step_2", "step_3", "step_4", "step_t_1", "step_t_2", "step_t_3", "step_t_4"], "strong": true, "caption": "A single footstep in another room."},
	"whisper": {"clips": ["whisper", "whisper_2", "whisper_3", "whisper_4"], "strong": true, "caption": "A faint whisper beyond the doorway."},
}


func setup(l: HospitalLevel, p: Node3D, c: Dictionary) -> void:
	level = l
	player = p
	case_data = c
	add_to_group("dread_atmosphere")
	_rng.seed = hash(str(c.get("code", "")) + "light")
	_darken()
	_lights()
	_rng.randomize()
	_enter_phase("calm")
	_next_event = _rng.randf_range(20.0, 45.0)
	_whisper_rest = _rng.randf_range(90.0, 160.0)


# ------------------------------------------------------------------ light
func _darken() -> void:
	level.ambient_scale = AMBIENT_SCALE
	level.apply_quality(GameState.high_quality)
	if is_instance_valid(level.moon):
		level.moon.light_energy *= 0.6
	for we: Node in level.find_children("*", "WorldEnvironment", true, false):
		var attr := (we as WorldEnvironment).camera_attributes as CameraAttributesPractical
		if attr:
			# the eye adapts less: darkness stays dark, the torch matters
			attr.auto_exposure_max_sensitivity = minf(attr.auto_exposure_max_sensitivity, 380.0)


func _evidence_points() -> Array[Vector3]:
	var out: Array[Vector3] = []
	if "evidence_nodes" in level:
		for n: Variant in level.get("evidence_nodes").values():
			if is_instance_valid(n) and n is Node3D:
				out.append((n as Node3D).global_position)
	return out


func _lights() -> void:
	var protect := _evidence_points()
	if level.get("spawn") is Transform3D:
		protect.append((level.get("spawn") as Transform3D).origin)
	for tube: Node in get_tree().get_nodes_in_group("ceiling_lights"):
		if level.is_ancestor_of(tube):
			_adopt(tube, true, protect)
	for light: Node in level.find_children("*", "OmniLight3D", true, false) + level.find_children("*", "SpotLight3D", true, false):
		if light.get_parent() is CeilingLight or (light as Light3D).light_energy <= 0.0:
			continue
		_adopt(light, false, protect)


func _adopt(node: Node, tube: bool, protect: Array[Vector3]) -> void:
	var pos: Vector3 = (node as Node3D).global_position
	var safe := false
	for q: Vector3 in protect:
		if q.distance_to(pos) < EVIDENCE_SAFE:
			safe = true
			break
	var roll := _rng.randf()
	var base: float = (node as CeilingLight).energy if tube else (node as Light3D).light_energy
	if tube:
		(node as CeilingLight).energy = base * LIGHT_SCALE
		if (node as CeilingLight).is_on:
			(node as CeilingLight).set_level(1.0)
	else:
		(node as Light3D).light_energy = base * LIGHT_SCALE
	var main := base >= 0.7
	if main and not safe and roll < DEAD_SHARE:
		if tube:
			(node as CeilingLight).set_level(0.0)
			(node as CeilingLight).is_on = false
		else:
			(node as Light3D).visible = false
		return
	if roll < DEAD_SHARE + FAULTY_SHARE:
		_faulty.append({"node": node, "tube": tube, "base": base * LIGHT_SCALE, "level": 1.0,
			"wait": _rng.randf_range(4.0, 40.0), "burst": 0.0, "step": 0.0, "floor": 0.5 if safe else 0.05})


func _set_light(f: Dictionary, v: float) -> void:
	var node: Node = f.node
	if not is_instance_valid(node):
		return
	f.level = v
	if f.tube:
		if (node as CeilingLight).is_on:
			(node as CeilingLight).set_level(v)
	else:
		(node as Light3D).visible = v > 0.02
		(node as Light3D).light_energy = float(f.base) * v


func _flicker(delta: float) -> void:
	for f: Dictionary in _faulty:
		if f.burst > 0.0:
			f.burst -= delta
			f.step -= delta
			if f.step <= 0.0:
				f.step = _rng.randf_range(0.03, 0.22)
				_set_light(f, _rng.randf_range(0.6, 1.0) if _rng.randf() < 0.45 else float(f.floor))
			if f.burst <= 0.0:
				_set_light(f, _rng.randf_range(0.7, 1.0))
				f.wait = 6.0 - 20.0 * log(maxf(0.0001, _rng.randf()))
		else:
			f.wait -= delta
			if f.wait <= 0.0:
				f.burst = _rng.randf_range(0.4, 2.6)


## Starts a burst on the faulty light nearest to the point; returns it (or {}).
func burst_near(point: Vector3, max_distance: float) -> Dictionary:
	var best := {}
	var best_d := max_distance
	for f: Dictionary in _faulty:
		if not is_instance_valid(f.node):
			continue
		var d: float = (f.node as Node3D).global_position.distance_to(point)
		if d < best_d:
			best_d = d
			best = f
	if not best.is_empty():
		best.burst = _rng.randf_range(0.9, 2.2)
	return best


# ------------------------------------------------------------------ sound
func _quiet_play() -> bool:
	var scene := get_tree().current_scene
	return not get_tree().paused and not GameState.reading_case and is_instance_valid(player) \
		and player.get("controls_enabled") == true and (not scene or not scene.has_method("_can_act") or scene._can_act())


func _enter_phase(p: String) -> void:
	_phase = p
	var long := 1.0 if GameState.horror >= 1 else 1.6
	_phase_left = (_rng.randf_range(70.0, 160.0) * long) if p == "calm" else _rng.randf_range(35.0, 80.0)


func _process(delta: float) -> void:
	_flicker(delta)
	if not _quiet_play():
		return
	_whisper_rest -= delta
	_silence -= delta
	_phase_left -= delta
	if _phase_left <= 0.0:
		_enter_phase("tension" if _phase == "calm" and GameState.horror > 0 else "calm")
	_next_event -= delta
	if _next_event > 0.0 or _silence > 0.0 or (is_instance_valid(_active) and _active.playing):
		return
	var kind := _pick_kind()
	var ok := _play(kind) if kind != "" else false
	var gap := _rng.randf_range(32.0, 85.0) if _phase == "calm" else _rng.randf_range(9.0, 26.0)
	if GameState.horror >= 2:
		gap *= 0.8
	_next_event = gap if ok else 6.0
	if ok and KINDS[kind].strong:
		_silence = _rng.randf_range(22.0, 45.0)


func _pick_kind() -> String:
	var pool := {"pipes": 3.0, "creak": 3.0, "light": 2.0}
	if GameState.horror > 0:
		pool["door"] = 1.0 if _phase == "calm" else 2.5
		if _phase == "tension":
			pool["steps"] = 2.0
			if _whisper_rest <= 0.0:
				pool["whisper"] = 1.6
		if _phase == "tension" and _story_ready():
			pool["echo"] = 1.4
	pool.erase(_last_kind)
	var total := 0.0
	for k: String in pool: total += pool[k]
	var r := _rng.randf() * total
	for k: String in pool:
		r -= pool[k]
		if r <= 0.0:
			return k
	return ""


func _variant(kind: String) -> String:
	var clips: Array = KINDS[kind].clips.duplicate()
	if clips.size() > 1:
		clips.erase(_last_variant.get(kind, ""))
	var clip: String = clips[_rng.randi() % clips.size()]
	_last_variant[kind] = clip
	return clip


## Room centres around the player, at a distance, at a given height.
func _room_points(min_d: float, max_d: float, height: float) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var rects: Dictionary = level.get("room_rects") if "room_rects" in level else {}
	for role: Variant in rects:
		var r: Rect2 = rects[role]
		var c := Vector3(r.get_center().x, height, r.get_center().y)
		var d := Vector3(c.x, player.global_position.y, c.z).distance_to(player.global_position)
		if d >= min_d and d <= max_d:
			out.append(c)
	if out.is_empty():
		for p: Vector3 in level.drip_positions:
			var q := Vector3(p.x, height, p.z)
			if q.distance_to(player.global_position) >= min_d and q.distance_to(player.global_position) <= max_d:
				out.append(q)
	return out


func _door_points(min_d: float, max_d: float) -> Array[Node3D]:
	var out: Array[Node3D] = []
	for leaf: Variant in level.doors.values():
		if is_instance_valid(leaf) and leaf is Node3D:
			var d: float = player.global_position.distance_to((leaf as Node3D).global_position)
			if d >= min_d and d <= max_d:
				out.append(leaf)
	return out


func _sound(clip: String, pos: Vector3, db: float, unit := 2.6, max_d := 26.0) -> AudioStreamPlayer3D:
	var p := GameState.play_3d(clip, pos, db, _rng.randf_range(0.9, 1.08), unit, max_d)
	if is_instance_valid(p):
		p.bus = "Ambient"
	return p


func _caption(text: String, pos: Vector3) -> void:
	var scene := get_tree().current_scene
	if scene and scene.has_method("_caption_show") and pos.distance_to(player.global_position) < 15.0:
		scene._caption_show(tr("Sound"), tr(text))


func _play(kind: String) -> bool:
	var done := false
	match kind:
		"pipes":
			var pts := _room_points(5.0, 22.0, 2.7)
			if not pts.is_empty():
				var at: Vector3 = pts[_rng.randi() % pts.size()]
				_active = _sound(_variant(kind), at, -17.0, 3.0, 28.0)
				done = is_instance_valid(_active)
				if done: _caption(KINDS[kind].caption, at)
		"creak":
			var pts := _room_points(0.0, 14.0, 3.0)
			if not pts.is_empty():
				var at: Vector3 = pts[_rng.randi() % pts.size()]
				_active = _sound(_variant(kind), at, -18.0, 2.4, 20.0)
				done = is_instance_valid(_active)
		"light":
			var f := burst_near(player.global_position, 14.0)
			if not f.is_empty():
				var at: Vector3 = (f.node as Node3D).global_position
				_active = _sound(_variant(kind), at, -14.0, 2.0, 14.0)
				done = is_instance_valid(_active)
				if done: _caption(KINDS[kind].caption, at)
		"door":
			var doors := _door_points(4.0, 16.0)
			if not doors.is_empty():
				var at: Vector3 = doors[_rng.randi() % doors.size()].global_position + Vector3.UP * 1.2
				_active = _sound(_variant(kind), at, -15.0, 2.6, 22.0)
				done = is_instance_valid(_active)
				if done: _caption(KINDS[kind].caption, at)
		"steps":
			var pts := _room_points(7.0, 18.0, 0.1)
			if not pts.is_empty():
				done = true
				_steps(pts[_rng.randi() % pts.size()])
		"whisper":
			var doors := _door_points(4.0, 12.0)
			if not doors.is_empty():
				var leaf: Node3D = doors[_rng.randi() % doors.size()]
				var side := -signf(leaf.to_local(player.global_position).z)
				var at := leaf.to_global(Vector3(0.45, 1.56, side * 0.85))
				_active = _sound(_variant(kind), at, -21.0, 2.4, 18.0)
				done = is_instance_valid(_active)
				if done:
					_whisper_rest = 150.0 - 260.0 * log(maxf(0.0001, _rng.randf()))
					_caption(KINDS[kind].caption, at)
		"echo":
			done = _story_echo()
	if done:
		_last_kind = kind
		played.append([Time.get_ticks_msec() / 1000.0, kind])
	return done


func _steps(at: Vector3) -> void:
	var dir := Vector3(_rng.randf_range(-1, 1), 0, _rng.randf_range(-1, 1)).normalized()
	var count := _rng.randi_range(1, 3)
	for i in count:
		if not _quiet_play():
			return
		_active = _sound(_variant("steps"), at + dir * 0.7 * i, -16.0, 2.2, 20.0)
		await get_tree().create_timer(_rng.randf_range(0.52, 0.8)).timeout
	_caption(KINDS.steps.caption if count == 1 else "Footsteps in another room, then silence.", at)


# ------------------------------------------------------------------ story echoes
## Echoes use only what the case file states publicly: the victim and the place
## where the body was found. They never name a person, mark a room as the scene or
## enter the case file.
func _story_ready() -> bool:
	return case_data.has("find_place") and _echoes_done.size() < 3


func _story_echo() -> bool:
	var rects: Dictionary = level.get("room_rects") if "room_rects" in level else {}
	var room := str(case_data.get("find_place", ""))
	if not rects.has(room):
		return false
	var r: Rect2 = rects[room]
	var at := Vector3(r.get_center().x, 1.4, r.get_center().y)
	var d := at.distance_to(player.global_position)
	if d < 5.0 or d > 20.0:
		return false
	var victim: Dictionary = case_data.get("victim", {})
	var first := str(victim.get("first", str(victim.get("name", "")).get_slice(" ", 0)))
	var options: Array[Array] = []
	if not _echoes_done.has("name") and _whisper_rest <= 0.0 and first != "":
		options.append(["name", _variant("whisper"), -20.0, "A whisper from where %s was found. It sounds like her name." % first if str(victim.get("gender", "f")) == "f" else "A whisper from where %s was found. It sounds like his name." % first])
	if not _echoes_done.has("knock"):
		options.append(["knock", "knock", -16.0, "Three slow knocks, from the room where %s was found." % first])
	if not _echoes_done.has("clock"):
		options.append(["clock", "admissions_clock", -18.0, "A clock strikes somewhere. Nobody has wound it in years."])
	if options.is_empty():
		return false
	var o: Array = options[_rng.randi() % options.size()]
	_active = _sound(str(o[1]), at, float(o[2]), 2.8, 24.0)
	if not is_instance_valid(_active):
		return false
	_echoes_done[o[0]] = true
	if o[0] == "name":
		_whisper_rest = 200.0
	burst_near(at, 8.0)
	_caption(str(o[3]), Vector3(at.x, player.global_position.y, at.z) if d < 15.0 else at)
	return true
