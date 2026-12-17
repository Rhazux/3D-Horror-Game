class_name DreadAtmosphere
extends Node
## One horror character for every address and difficulty: old, half-working light,
## deep shadows, a storm behind the windows and a paced soundscape whose every sound
## has a real 3D source in the building.
##
## Light is balanced per room, never by brightening the whole map. Each room keeps at
## least one working or half-working fitting; the others may be dead or faulty.
## Every light shines from a visible fitting; a bare light gets one. Lights near
## evidence never die, so records stay readable with the torch.
##
## Sound: distant hints are common, near events rare, long silences in between.
## Events never overlap, never repeat back to back, use several variants and come
## from believable places behind walls and doors (occluded audio, per-address reverb).
## Physical events are real: a loose iron bar or tin actually falls and every impact
## plays its own sound. Story echoes use only the victim and the place of discovery.

const AMBIENT_SCALE := 0.61        # deep shadows between the fittings
const EVIDENCE_SAFE := 3.5         # metres around a record where no light dies
const REVERB := {                  # address -> room size, damping, wet
	"prijem": [0.55, 0.55, 0.22], "provoz": [0.62, 0.75, 0.2], "zasobovani": [0.72, 0.35, 0.26], "hudba": [0.9, 0.3, 0.34]}

var level: HospitalLevel
var player: Node3D
var case_data: Dictionary
var storm: StormWindows
var _rng := RandomNumberGenerator.new()
var _faulty: Array[Dictionary] = []
var _rooms := {}                    # room key -> Array of light dicts
var _phase := "calm"
var _phase_left := 0.0
var _next_event := 0.0
var _silence := 0.0
var _last_kind := ""
var _last_variant := {}
var _remaining := {}
var _whisper_rest := 0.0
var _near_rest := 0.0               # close events are rare
var _scare_rest := 0.0
var _echoes_done := {}
var _busy := false                  # one event at a time, never overlapping
var _props: Array[RigidBody3D] = []
var played := []                    # [time, kind] for tests and tuning
var bus := "Ambient"

const KINDS := {
	"after_hours": {"strong":false},
	"echo": {"strong": true}, # The story chooses its own sound and caption.
	"pipes": {"clips": ["foley_pipe_a", "foley_pipe_b", "foley_pipe_c"], "strong": false, "caption": "Pipes knock inside the wall."},
	"creak": {"clips": ["foley_frame_a", "foley_frame_b", "foley_frame_c"], "strong": false, "caption": "The old structure creaks."},
	"light": {"clips": ["field_tube1", "field_tube2", "field_tube3"], "strong": false, "caption": "A failing tube crackles."},
	"metal": {"clips": ["foley_clang_a", "foley_clang_b", "foley_clang_c"], "strong": false, "caption": "Metal clangs somewhere far off."},
	"fall_far": {"clips": ["foley_tray", "foley_trolley", "foley_steel", "foley_case"], "strong": false, "caption": "Something falls in a distant room."},
	"door": {"clips": ["foley_swing_a", "foley_swing_b", "foley_swing_c"], "strong": true, "caption": "A door creaks somewhere nearby."},
	"steps": {"clips": ["foley_shoe1", "foley_shoe2", "foley_shoe3", "foley_shoe4"], "strong": true, "caption": "Footsteps behind a door, then silence."},
	"whisper": {"clips": ["foley_voice1", "foley_voice2", "foley_voice3", "foley_voice4"], "strong": true, "caption": "A whisper further down the corridor."},
	"prop": {"clips": [], "strong": true, "caption": "Something metal falls and rings on the floor."},
	"scare": {"clips": ["foley_slam"], "strong": true, "caption": "A door slams right beside you."},
}


# Events come from installed workstations. Do not invent a sound in a room
# with no corresponding fixture, and never seek or alter an evidence recording.
const AFTER_HOURS := [
	[["medical","station0","records"],"foley_trolley","foley_tray","A trolley rattles. Metal rings against a tray."],
	[["projection","projector","filmcart","splicer","station1","films"],"foley_case","foley_tin_a","A case shuts. A thin metal can rattles."],
	[["cage","station2","roller","freight","dispatch"],"foley_rattle","foley_box","A frame shakes. A parcel drops."],
	[["choir_set","kneeler","hymns","station3","reading","score"],"foley_boards","foley_frame_b","Wood knocks twice in the chapel."]
]
var _after_hours:Array[Vector3]=[]
var _last_origin:=Vector3.INF
var _room_rest:=0.

func setup(l: HospitalLevel, p: Node3D, c: Dictionary) -> void:
	level = l
	player = p
	case_data = c
	add_to_group("dread_atmosphere")
	_reverb_bus()
	_rng.seed = hash(str(c.get("code", "")) + "light")
	_darken()
	_lights()
	_place_props()
	if int(c.get("gen_version",0)) in [6,7,8,9]:_rng.seed=int(c.atmosphere_seed)
	else:_rng.randomize()
	if c.has("atmosphere_seed"):
		var props:Array=AFTER_HOURS[int(c.map)][0]
		for station:Node3D in level.find_children("*","Node3D",true,false):
			if station.has_meta("station") and station.get_meta("station") in props:
				_after_hours.append(station.global_position+Vector3.UP*.83)
		_room_rest=12.+float(int(c.atmosphere_seed)%31)
	storm = StormWindows.new()
	add_child(storm)
	storm.setup(level,int(c.atmosphere_seed) if int(c.get("gen_version",0)) in [6,7,8,9] else -1)
	_enter_phase("calm")
	_next_event = _rng.randf_range(18.0, 40.0)
	_whisper_rest = _rng.randf_range(90.0, 160.0)
	_near_rest = _rng.randf_range(80.0, 150.0)
	_scare_rest = _rng.randf_range(240.0, 420.0)


# ------------------------------------------------------------------ reverb
func _reverb_bus() -> void:
	var pav := str(case_data.get("pavilion", "prijem"))
	var name := "Dread"
	var idx := AudioServer.get_bus_index(name)
	if idx < 0:
		AudioServer.add_bus()
		idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, name)
		AudioServer.set_bus_send(idx, "Ambient")
		AudioServer.add_bus_effect(idx, AudioEffectReverb.new())
	var rv := AudioServer.get_bus_effect(idx, 0) as AudioEffectReverb
	var p: Array = REVERB.get(pav, REVERB.prijem)
	rv.room_size = p[0]
	rv.damping = p[1]
	rv.wet = p[2]
	rv.dry = 0.85
	rv.predelay_msec = 35.0 + 50.0 * float(p[0])
	bus = name
	_room_effect=rv
	_base_room=Vector3(p[0],p[1],p[2])
	_target_room=_base_room
	_current_room=_base_room

# The player crosses a real threshold. Blend decay and HF absorption on
# the *existing* world effects bus. Never change the player's saved levels,
# captions, music, terminal or recorded speech.
var _room_effect:AudioEffectReverb
var _base_room:=Vector3.ZERO
var _current_room:=Vector3.ZERO
var _target_room:=Vector3.ZERO
var _acoustic_key:=""
var _acoustic_age:=0.
var _acoustic_step:=0.
const ROOM_MIX := {
	"prijem": {"R":Vector3(.716,.42,.246), "X":Vector3(.46,.621,.179),
		"O":Vector3(.515,.485,.218), "A":Vector3(.39,.714,.15),"L":Vector3(.61,.44,.236)},
	"provoz": {"X":Vector3(.728,.832,.171), "S":Vector3(.36,.536,.139),
		"O":Vector3(.39,.7,.151), "R":Vector3(.415,.62,.153),"L":Vector3(.448,.485,.173)},
	"zasobovani": {"O":Vector3(.792,.378,.285),"X":Vector3(.635,.442,.222),
		"A":Vector3(.475,.72,.161),"T":Vector3(.395,.567,.161),"S":Vector3(.465,.657,.167)},
	"hudba": {"X":Vector3(.918,.33,.346), "O":Vector3(.757,.44,.271),
		"A":Vector3(.523,.686,.181), "S":Vector3(.645,.55,.215),"T":Vector3(.812,.463,.281),
		"R":Vector3(.576,.52,.217),"L":Vector3(.532,.493,.224)}
}
func _acoustics(delta:float)->void:
	if not is_instance_valid(_room_effect) or not is_instance_valid(player):return
	_acoustic_age+=delta
	_acoustic_step+=delta
	if _acoustic_age>=.116:
		_acoustic_age=0.
		var at:=room_key(player.global_position)
		if _acoustic_key!=at:
			_acoustic_key=at
			var zones:Dictionary=ROOM_MIX.get(case_data.get("pavilion","prijem"),{})
			_target_room=zones.get(at,_base_room)
	if _acoustic_step<.048:return
	var dt:=minf(_acoustic_step,.095)
	_acoustic_step=0.
	if _target_room==_current_room:return
	_current_room=_current_room.lerp(_target_room,1.-exp(-dt*3.4))
	if _target_room.distance_squared_to(_current_room)<.000003:_current_room=_target_room
	_room_effect.room_size=_current_room.x
	_room_effect.damping=_current_room.y
	_room_effect.wet=_current_room.z


# ------------------------------------------------------------------ light
func _darken() -> void:
	level.ambient_scale = AMBIENT_SCALE * float({"hudba":1.07, "provoz":1.13, "zasobovani":0.97}.get(case_data.pavilion,1.0))
	level.apply_quality(GameState.high_quality)
	if is_instance_valid(level.moon):
		level.moon.light_energy *= 0.55
	for we: Node in level.find_children("*", "WorldEnvironment", true, false):
		var attr := (we as WorldEnvironment).camera_attributes as CameraAttributesPractical
		if attr:
			# the eye adapts less: darkness stays dark, the torch reveals detail
			attr.auto_exposure_max_sensitivity = minf(attr.auto_exposure_max_sensitivity, 380.0)


func _evidence_points() -> Array[Vector3]:
	var out: Array[Vector3] = []
	if "evidence_nodes" in level:
		for n: Variant in level.get("evidence_nodes").values():
			if is_instance_valid(n) and n is Node3D:
				out.append((n as Node3D).global_position)
	return out


func room_key(p: Vector3) -> String:
	if "room_rects" in level:
		var rects: Dictionary = level.get("room_rects")
		for role: Variant in rects:
			if (rects[role] as Rect2).has_point(Vector2(p.x, p.z)):
				return str(role)
	var i := level._room_at(p.x, p.z)
	if i >= 0:
		return "h%d" % i
	if "public_hall" in level and is_instance_valid(level.get("public_hall")) and level.get("public_hall").contains(p):
		return "hall:" + str(level.get("public_hall").public_room(p))
	return "x%d_%d" % [floori(p.x / 6.0), floori(p.z / 6.0)]


func _is_natural(l: Light3D) -> bool:
	# moonlight spots through windows are not fittings
	return l.light_color.b > l.light_color.r * 1.45 and l is SpotLight3D


func _lights() -> void:
	var protect := _evidence_points()
	if level.get("spawn") is Transform3D:
		protect.append((level.get("spawn") as Transform3D).origin)
	var all: Array[Dictionary] = []
	for tube: Node in get_tree().get_nodes_in_group("ceiling_lights"):
		if level.is_ancestor_of(tube) and not (tube as CeilingLight).broken:
			all.append({"node": tube, "tube": true, "base": (tube as CeilingLight).energy})
	var meshes := _mesh_boxes()
	for node: Node in level.find_children("*", "OmniLight3D", true, false) + level.find_children("*", "SpotLight3D", true, false):
		var l := node as Light3D
		if l.get_parent() is CeilingLight or l.light_energy <= 0.0 or not l.visible or _is_natural(l):
			continue
		if l.get_parent() is GPUParticles3D or l.light_energy < 0.25:
			continue                    # sparks and glints
		var d := {"node": l, "tube": false, "base": l.light_energy}
		d["glow"] = _fixture_for(l, meshes)
		all.append(d)
	for d: Dictionary in all:
		var pos: Vector3 = (d.node as Node3D).global_position
		d["key"] = room_key(pos)
		d["safe"] = false
		for q: Vector3 in protect:
			if q.distance_to(pos) < EVIDENCE_SAFE:
				d.safe = true
		if not _rooms.has(d.key):
			_rooms[d.key] = []
		_rooms[d.key].append(d)
	# per room: weak working light, some half-working, some dead, never all dark
	for key: String in _rooms:
		var list: Array = _rooms[key]
		_shuffle_local(list)
		var n := list.size()
		var lit := 0
		for i in n:
			var d: Dictionary = list[i]
			var roll := _rng.randf()
			var state := "work"
			if roll < 0.24 and not d.safe and n > 1 and i < n - 1:
				state = "dead"
			elif roll < 0.62:
				state = "faulty"
			if i == n - 1 and lit == 0 and state == "dead":
				state = "faulty"
			if state != "dead":
				lit += 1
			_apply_state(d, state, n)


func _apply_state(d: Dictionary, state: String, in_room: int) -> void:
	# a room with several fittings shares its light; each one is weak on its own
	var scale := clampf(0.5 - 0.05 * (in_room - 1), 0.3, 0.5)
	d["state"] = state
	d["base"] = float(d.base) * scale
	if d.tube:
		var t := d.node as CeilingLight
		t.energy = float(d.base)
		if state == "dead":
			t.set_level(0.0)
			t.is_on = false
		elif t.is_on:
			t.set_level(1.0)
	else:
		var l := d.node as Light3D
		l.light_energy = float(d.base)
		if state == "dead":
			l.visible = false
		_glow(d, 0.0 if state == "dead" else 1.0)
	if state == "faulty":
		d["level"] = 1.0
		d["wait"] = _rng.randf_range(3.0, 30.0)
		d["burst"] = 0.0
		d["step"] = 0.0
		d["floor"] = 0.45 if d.safe else 0.03
		d["crackle_rest"] = 0.0
		_faulty.append(d)
		_buzz(d)


## Boxes of visible meshes, used to tell whether a light has a fitting around it.
func _mesh_boxes() -> Array[AABB]:
	var out: Array[AABB] = []
	for m: Node in level.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.is_visible_in_tree() and mi.mesh:
			var a: AABB = mi.global_transform * mi.get_aabb()
			if a.size.length() < 4.0:
				out.append(a)
	for a: Variant in level.get_meta("merged_boxes", []):
		out.append(a)
	return out


## Returns the emissive material of the fitting that holds this light, adding a
## simple metal shade with a bulb when the light has no visible fitting.
func _fixture_for(l: Light3D, boxes: Array[AABB]) -> StandardMaterial3D:
	var p := l.global_position
	for a: AABB in boxes:
		if a.grow(0.45).has_point(p):
			return null
	var shade := Node3D.new()
	level.add_child(shade)
	shade.global_position = p + Vector3.UP * 0.18
	var metal := Mats.dark_metal()
	var cone := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.05
	cm.bottom_radius = 0.17
	cm.height = 0.13
	cone.mesh = cm
	cone.material_override = metal
	shade.add_child(cone)
	var cable := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.006
	cyl.bottom_radius = 0.006
	cyl.height = 0.6
	cable.mesh = cyl
	cable.material_override = metal
	cable.position.y = 0.36
	shade.add_child(cable)
	var bulb := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.045
	sm.height = 0.09
	bulb.mesh = sm
	var glow := StandardMaterial3D.new()
	glow.albedo_color = l.light_color
	glow.emission_enabled = true
	glow.emission = l.light_color
	glow.emission_energy_multiplier = 2.5
	bulb.material_override = glow
	bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bulb.position.y = -0.07
	shade.add_child(bulb)
	l.global_position = p + Vector3.DOWN * 0.02
	return glow


func _glow(d: Dictionary, v: float) -> void:
	var g: Variant = d.get("glow")
	if g is StandardMaterial3D:
		(g as StandardMaterial3D).emission_energy_multiplier = 2.5 * v


func _buzz(d: Dictionary) -> void:
	var b: AudioStreamPlayer3D = GameState.OCCLUDED_AUDIO.new()
	b.stream = GameState.loop_stream("light_buzz_loop")
	b.bus = bus
	b.volume_db = -24.0
	b.unit_size = 1.6
	b.max_distance = 9.0
	(d.node as Node).add_child(b)
	b.play(_rng.randf_range(0.0, 3.0))
	d["buzz"] = b


func _set_light(d: Dictionary, v: float) -> void:
	var node: Node = d.node
	if not is_instance_valid(node):
		return
	d.level = v
	if d.tube:
		if (node as CeilingLight).is_on:
			(node as CeilingLight).set_level(v)
	else:
		(node as Light3D).visible = v > 0.02
		(node as Light3D).light_energy = float(d.base) * v
		_glow(d, v)


var _near_t := 0.0

func _flicker(delta: float) -> void:
	var calm := GameState.calm_motion
	# buzzing tubes out of earshot do not mix at all
	_near_t -= delta
	if _near_t <= 0.0 and is_instance_valid(player):
		_near_t = 0.5
		for d: Dictionary in _faulty:
			var b: Variant = d.get("buzz")
			if b is AudioStreamPlayer3D and is_instance_valid(b):
				var beyond := (d.node as Node3D).global_position.distance_squared_to(player.global_position) > 100.0
				if b.stream_paused != beyond: b.stream_paused = beyond
	if calm:return
	for d: Dictionary in _faulty:
		d.crackle_rest -= delta
		if d.burst > 0.0:
			d.burst -= delta
			d.step -= delta
			if d.step <= 0.0:
				# limited flicker: slower changes, never fully dark
				d.step = _rng.randf_range(0.25, 0.6) if calm else _rng.randf_range(0.03, 0.22)
				var low: float = maxf(float(d.floor), 0.4) if calm else float(d.floor)
				_set_light(d, _rng.randf_range(0.6, 1.0) if _rng.randf() < 0.45 else low)
				if d.crackle_rest <= 0.0 and _rng.randf() < 0.5 and _audible(d):
					d.crackle_rest = _rng.randf_range(7.0, 16.0)
					var p := GameState.play_3d(["field_tick1", "field_tick2"][_rng.randi() % 2], (d.node as Node3D).global_position, -26.0, _rng.randf_range(0.95, 1.05), 1.6, 12.0)
					if is_instance_valid(p): p.bus = bus
			if d.burst <= 0.0:
				_set_light(d, _rng.randf_range(0.7, 1.0))
				d.wait = (10.0 if calm else 5.0) - 22.0 * log(maxf(0.0001, _rng.randf()))
		else:
			d.wait -= delta
			if d.wait <= 0.0:
				d.burst = _rng.randf_range(0.4, 2.4)


func _audible(d: Dictionary) -> bool:
	return is_instance_valid(player) and (d.node as Node3D).global_position.distance_to(player.global_position) < 12.0


## Starts a burst on the faulty light nearest to the point; returns it (or {}).
func burst_near(point: Vector3, max_distance: float) -> Dictionary:
	if GameState.calm_motion:return {}
	var best := {}
	var best_d := max_distance
	for d: Dictionary in _faulty:
		if not is_instance_valid(d.node):
			continue
		var dist: float = (d.node as Node3D).global_position.distance_to(point)
		if dist < best_d:
			best_d = dist
			best = d
	if not best.is_empty():
		best.burst = _rng.randf_range(0.9, 2.2)
	return best


func light_states() -> Dictionary:
	var out := {"work": 0, "faulty": 0, "dead": 0, "rooms": _rooms.size(), "dark_rooms": 0}
	for key: String in _rooms:
		var lit := 0
		for d: Dictionary in _rooms[key]:
			out[d.state] += 1
			if d.state != "dead": lit += 1
		if lit == 0: out.dark_rooms += 1
	return out


# ------------------------------------------------------------------ physical props
## Loose metal in believable places: an iron bar on a free work surface, a tin on a
## shelf. They stay put until an event knocks them off; every impact plays a sound.
func _shuffle_local(values: Array) -> void:
	for i in range(values.size()-1,0,-1):
		var j:=_rng.randi_range(0,i)
		var keep=values[i]
		values[i]=values[j]
		values[j]=keep

func _place_props() -> void:
	var surfaces: Dictionary = level.get("_surfaces") if "_surfaces" in level else {}
	var protect := _evidence_points()
	var spots: Array[Dictionary] = []
	for role: Variant in surfaces:
		for s: Dictionary in surfaces[role]:
			if not s.get("free", false):
				continue
			var near := false
			for q: Vector3 in protect:
				if q.distance_to(s.pos) < 1.2:
					near = true
			if not near:
				spots.append(s)
	_shuffle_local(spots)
	if not spots.is_empty():
		_props.append(_prop("tin", spots[0].pos, float(spots[0].get("rot", 0.0))))
	# iron bars leaning in free room corners, away from doors, furniture and records
	var rects: Dictionary = level.get("room_rects") if "room_rects" in level else {}
	var blocked: Dictionary = level.get("_blocked") if "_blocked" in level else {}
	var doors: Dictionary = level.get("room_doors") if "room_doors" in level else {}
	var roles := rects.keys()
	_shuffle_local(roles)
	var bars := 0
	# beside a door: the floor in front of doors is kept clear for walking, so the
	# bar stands against the wall next to the frame and falls into an empty floor
	for role: Variant in roles:
		if bars >= 2:
			break
		var r: Rect2 = rects[role]
		for dp: Variant in doors.get(role, []):
			var dv := Vector2((dp as Vector3).x, (dp as Vector3).z)
			# which wall of the room holds this door
			var dist := [absf(dv.x - r.position.x), absf(dv.x - r.end.x), absf(dv.y - r.position.y), absf(dv.y - r.end.y)]
			var side: int = dist.find(dist.min())
			var inward: Vector2 = [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP][side]
			var along := Vector2(-inward.y, inward.x)
			for sgn in [1.0, -1.0]:
				var c: Vector2 = dv + along * sgn * 0.95 + inward * 0.14
				var ok := r.grow(-0.05).has_point(c)
				for other: Variant in doors.get(role, []):
					if other != dp and Vector2((other as Vector3).x, (other as Vector3).z).distance_to(c) < 1.3: ok = false
				for q: Vector3 in protect:
					if Vector2(q.x, q.z).distance_to(c) < 1.5: ok = false
				for bl: Variant in blocked.get(role, []):
					if (bl as Rect2).grow(0.1).has_point(c + inward * 0.5): ok = false
				if ok:
					_props.append(_leaning_bar(Vector3(c.x, 0.0, c.y), Vector3(inward.x, 0, inward.y)))
					bars += 1
					break
			if bars >= 2 or (bars > 0 and _props.size() > bars):
				break


## An iron bar standing against a wall, its top resting on it.
func _leaning_bar(foot: Vector3, away: Vector3) -> RigidBody3D:
	var body := _prop("bar", foot, 0.0)
	var tilt := Basis(away.cross(Vector3.UP).normalized(), deg_to_rad(8.0))
	# standing: the bar's long axis is local X in _prop, so turn it upright first
	body.global_transform = Transform3D(tilt * Basis(Vector3.BACK, deg_to_rad(90.0)), foot + Vector3.UP * 0.49 - away * 0.03)
	body.set_meta("away", away)
	return body


func _prop(kind: String, top: Vector3, rot_deg: float) -> RigidBody3D:
	var body := RigidBody3D.new()
	body.collision_layer = 0          # the player walks through it; the world stops it
	body.collision_mask = 1
	body.freeze = true
	body.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	body.contact_monitor = true
	body.max_contacts_reported = 4
	body.continuous_cd = true
	body.set_meta("kind", kind)
	body.set_meta("hit_rest", 0.0)
	var shape := CollisionShape3D.new()
	var mesh := MeshInstance3D.new()
	if kind == "bar":
		var cs := CylinderShape3D.new()
		cs.radius = 0.022
		cs.height = 0.95
		shape.shape = cs
		var cm := CylinderMesh.new()
		cm.top_radius = 0.022
		cm.bottom_radius = 0.022
		cm.height = 0.95
		mesh.mesh = cm
		var rust := StandardMaterial3D.new()
		rust.albedo_color = Color("#6b4a36")
		rust.metallic = 0.55
		rust.roughness = 0.62
		mesh.material_override = rust
		body.mass = 2.4
		shape.rotation_degrees.z = 90
		mesh.rotation_degrees.z = 90
	else:
		var cs := CylinderShape3D.new()
		cs.radius = 0.045
		cs.height = 0.12
		shape.shape = cs
		var cm := CylinderMesh.new()
		cm.top_radius = 0.045
		cm.bottom_radius = 0.045
		cm.height = 0.12
		mesh.mesh = cm
		mesh.material_override = Mats.metal_cream()
		body.mass = 0.3
	body.add_child(shape)
	body.add_child(mesh)
	level.add_child(body)
	body.global_transform = Transform3D(Basis(Vector3.UP, deg_to_rad(rot_deg + _rng.randf_range(-12, 12))), top + Vector3.UP * 0.05)
	body.body_entered.connect(_prop_hit.bind(body))
	return body


func _prop_hit(_other: Node, body: RigidBody3D) -> void:
	if body.freeze or not body.has_meta("released"): return
	var speed := body.linear_velocity.length() + body.angular_velocity.length() * 0.1
	var now := Time.get_ticks_msec() / 1000.0
	if speed < 0.35 or now - float(body.get_meta("hit_rest")) < 0.07:
		return
	body.set_meta("hit_rest", now)
	body.set_meta("impacts",int(body.get_meta("impacts",0))+1)
	var kind := str(body.get_meta("kind"))
	var suffix := "a" if _rng.randi_range(0,1) == 0 else "b"
	var clip := ("foley_rod_" if kind == "bar" else "foley_tin_") + suffix
	var db := clampf(-17.0 + 7.0 * log(speed + 1.0) / log(2.0), -24.0, -2.5)
	var first := not body.has_meta("impact_caption")
	if first: db = maxf(-4.0, db)
	var p := _sound(clip,body.global_position,db,12.0,46.0)
	if first and is_instance_valid(p) and p.playing:
		body.set_meta("impact_caption",true)
		_caption(KINDS.prop.caption if kind=="bar" else "A tin drops and rolls across the floor.",body.global_position)


# A falling prop still receives indirect light and casts its regular
# shadow. Its transient pose must not be baked into a static SDFGI strip.
func _set_prop_in_motion(body: RigidBody3D, moving: bool) -> void:
	for child in body.get_children():
		if child is MeshInstance3D:
			child.gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC if moving else GeometryInstance3D.GI_MODE_STATIC


func _drop_prop(only: RigidBody3D = null) -> bool:
	var best: RigidBody3D = only
	var best_d := 1e9
	for b in _props:
		if only != null or not is_instance_valid(b) or not b.freeze:
			continue
		var d := b.global_position.distance_to(player.global_position)
		if d >= 4.0 and d <= 14.0 and d < best_d:
			best = b
			best_d = d
	if best == null:
		return false
	best.set_meta("released",true)
	_set_prop_in_motion(best, true)
	best.freeze = false
	var push: Vector3 = best.get_meta("away") if best.has_meta("away") else Vector3(_rng.randf_range(-1, 1), 0, _rng.randf_range(-1, 1)).normalized()
	best.can_sleep = false
	if best.has_meta("away"):
		# topple: the bar turns about its foot and falls into the room
		best.angular_velocity = Vector3.UP.cross(push).normalized() * 3.0
		best.linear_velocity = push * 0.6
	else:
		best.apply_central_impulse(push * best.mass * 1.6 + Vector3.UP * best.mass * 0.4)
	best.apply_torque_impulse(Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-1, 1), _rng.randf_range(-1, 1)) * best.mass * 0.08)
	_settle(best)
	return true


func _settle(b: RigidBody3D) -> void:
	# a bar caught on a frame or skirting gets another shove until it lies down
	for i in 3:
		await get_tree().create_timer(1.0).timeout
		if not is_instance_valid(b) or b.global_position.y < 0.2 or not b.has_meta("away"):
			break
		var away: Vector3 = b.get_meta("away")
		var side := away.rotated(Vector3.UP, (PI / 2.0) * (1.0 if i % 2 == 0 else -1.0))
		b.angular_velocity = Vector3.UP.cross(away + side * 0.6).normalized() * 3.2
	await get_tree().create_timer(1.5).timeout
	if is_instance_valid(b):
		b.can_sleep = true
	await get_tree().create_timer(3.0).timeout
	if is_instance_valid(b):
		# A stationary prop only needs one transition back to static.
		b.freeze=true
		b.reset_physics_interpolation()
		_set_prop_in_motion(b, false)
		_props.erase(b)


# ------------------------------------------------------------------ sound
func _quiet_play() -> bool:
	var scene := get_tree().current_scene
	return not get_tree().paused and not GameState.reading_case and is_instance_valid(player) \
		and player.get("controls_enabled") == true and (not scene or not scene.has_method("_can_act") or scene._can_act())


func _enter_phase(p: String) -> void:
	_phase = p
	var long := 1.0 if GameState.horror >= 1 else 1.6
	_phase_left = (_rng.randf_range(80.0, 170.0) * long) if p == "calm" else _rng.randf_range(35.0, 80.0)


func _process(delta: float) -> void:
	_acoustics(delta)
	_flicker(delta)
	if not _quiet_play():
		return
	_room_rest-=delta
	_whisper_rest -= delta
	_near_rest -= delta
	_scare_rest -= delta
	_silence -= delta
	_phase_left -= delta
	if _phase_left <= 0.0:
		_enter_phase("tension" if _phase == "calm" and GameState.horror > 0 else "calm")
	_next_event -= delta
	if storm and storm._busy:return
	if _next_event > 0.0 or _silence > 0.0 or _busy:
		return
	var kind := _pick_kind()
	var ok := false
	if kind != "":
		_busy = true
		ok = await _play(kind)
		_busy = false
	var gap := _rng.randf_range(35.0, 90.0) if _phase == "calm" else _rng.randf_range(10.0, 28.0)
	if GameState.horror >= 2:
		gap *= 0.8
	_next_event = gap if ok else 6.0
	if ok and KINDS[kind].strong:
		_silence = _rng.randf_range(60.0, 120.0) if int(case_data.get("gen_version",0)) in [6,7,8,9] else _rng.randf_range(28.0, 55.0)
	if ok and kind in ["door", "steps", "prop", "scare"]:
		_near_rest = _rng.randf_range(70.0, 140.0)


func _pick_kind() -> String:
	var pool := {"pipes": 3.0, "creak": 3.0, "light": 2.0, "metal": 1.2, "fall_far": 0.8}
	if GameState.horror > 0:
		if _near_rest <= 0.0:
			pool["door"] = 1.0 if _phase == "calm" else 2.2
			if _phase == "tension":
				pool["steps"] = 2.0
				if not _props.is_empty():
					pool["prop"] = 1.6
				if _scare_rest <= 0.0:
					pool["scare"] = 0.7
		if _phase == "tension" and _whisper_rest <= 0.0:
			pool["whisper"] = 1.6
		if _phase == "tension" and _story_ready():
			pool["echo"] = 1.2
	if GameState.calm_motion:pool.erase("light")
	if _room_rest<=0. and not _after_hours.is_empty():
		pool.after_hours=3.1 if _phase=="tension" else 1.65
	pool.erase(_last_kind)
	var total := 0.0
	for k: String in pool: total += pool[k]
	var r := _rng.randf() * total
	for k: String in pool:
		r -= pool[k]
		if r <= 0.0:
			return k
	return ""


func _variant(kind: String, material := "") -> String:
	var clips: Array = KINDS[kind].clips.duplicate()
	# Preserve event pacing, distance, evidence recordings and accessibility captions.
	# The material changes with the building. Only existing spatial sources are used.
	match case_data.get("pavilion",""):
		"hudba":
			if kind=="door": clips=["foley_swing_a","foley_swing_b"]
			if kind=="steps": clips=["foley_wood1","foley_wood2","foley_wood3","foley_wood4"]
			if kind=="fall_far": clips=["foley_boards","foley_panel","foley_box","foley_case"]
		"zasobovani":
			if kind=="door": clips=["foley_swing_c","foley_swing_b"]
			if kind=="steps": clips=["foley_boot1","foley_boot2","foley_boot3","foley_boot4"]
			if kind=="fall_far": clips=["foley_rattle","foley_box","foley_steel","foley_case"]
		"provoz":
			if kind=="fall_far": clips=["foley_case","foley_panel","foley_trolley","foley_steel"]
			if kind=="door": clips=["foley_swing_b","foley_swing_a"]
	if kind == "steps" and material != "":
		var family := "foley_" + Player.step_family(material)
		clips = [family+"1",family+"2",family+"3",family+"4"]
		kind += ":" + family
	var bag: Array = _remaining.get(kind, [])
	if bag.is_empty():
		bag = clips.duplicate()
		_shuffle_local(bag)
		if bag.size() > 1 and bag.back() == _last_variant.get(kind, ""):
			bag.push_front(bag.pop_back())
		_remaining[kind] = bag
	var clip: String = bag.pop_back()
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


## The far side of a door, seen from the player.
func _beyond(leaf: Node3D, depth: float, height: float) -> Vector3:
	var side := -signf(leaf.to_local(player.global_position).z)
	if side == 0.0: side = 1.0
	return leaf.to_global(Vector3(0.45, height, side * depth))


func _sound(clip: String, pos: Vector3, db: float, unit := 2.6, max_d := 30.0) -> AudioStreamPlayer3D:
	var pitch := _rng.randf_range(.96,1.04) if clip.begins_with("foley_") else _rng.randf_range(.92,1.07)
	var p := GameState.play_3d(clip, pos, db, pitch, unit, max_d, bus)
	if is_instance_valid(p) and not p.playing:
		p.queue_free()
		return null
	return p


func _caption(text: String, pos: Vector3) -> void:
	var scene := get_tree().current_scene
	if scene and scene.has_method("_caption_show") and pos.distance_to(player.global_position) < 23.0:
		scene._caption_show(tr("Sound"), tr(text))


## Waits for the clip's length (not its signal: a paused or muted player must not
## block the director forever).
func _wait_done(p: AudioStreamPlayer3D) -> void:
	if not is_instance_valid(p) or p.stream == null:
		return
	var length := clampf(p.stream.get_length() / maxf(p.pitch_scale, 0.1), 0.2, 9.0)
	await get_tree().create_timer(length + 0.3, false).timeout


# Prefer a neighbouring room. In a large public hall the next room centre
# may be 35 m away. In that case place the sound just beyond an actual door.
func _fall_points(height := .3) -> Array[Vector3]:
	var points := _room_points(12.0,40.0,height)
	var near: Array[Vector3] = []
	for point in points:
		if point.distance_to(player.global_position) <= 19.0 and room_key(point) != room_key(player.global_position):
			near.append(point)
	if not near.is_empty(): return near
	for door in _door_points(5.0,18.0):
		near.append(_beyond(door,1.35,height))
	if not near.is_empty(): return near
	for point in _room_points(6.0,22.0,height):
		if room_key(point) != room_key(player.global_position): near.append(point)
	return near

func _play(kind: String) -> bool:
	var done := false
	var p: AudioStreamPlayer3D = null
	match kind:
		"after_hours":
			var candidates:=_after_hours.filter(func(p_:Vector3):
				var distance:=p_.distance_squared_to(player.global_position)
				return p_!=_last_origin and distance>=5.0 and distance<256.)
			if candidates.is_empty():
				_last_origin=Vector3.INF
				_room_rest=18.
				return false
			var at:Vector3=candidates[_rng.randi()%candidates.size()]
			var layer:Array=AFTER_HOURS[int(case_data.map)]
			var first:=_sound(layer[1],at,-7.,10.,32.)
			if not is_instance_valid(first):return false
			_room_rest=_rng.randf_range(70.,154.)
			_last_origin=at
			await get_tree().create_timer(_rng.randf_range(.24,.59),false).timeout
			if _quiet_play():
				p=_sound(layer[2],at+Vector3.DOWN*.29,-6.,10.,32.)
				if is_instance_valid(p):_caption(layer[3],at)
			done=true
		"pipes":
			var pts := _room_points(5.0, 21.0, 2.7)
			if pts.is_empty(): pts = _fall_points(2.7)
			if not pts.is_empty():
				var at: Vector3 = pts[_rng.randi() % pts.size()]
				p = _sound(_variant(kind), at, -3.5, 11.0, 48.0)
				if is_instance_valid(p): _caption(KINDS[kind].caption, at)
		"creak":
			var pts := _room_points(0.0, 16.0, 3.0)
			if not pts.is_empty():
				p = _sound(_variant(kind), pts[_rng.randi() % pts.size()], -5.0, 11.0, 45.0)
				if is_instance_valid(p): _caption(KINDS[kind].caption, p.global_position)
		"metal":
			var pts := _room_points(8.0, 22.0, 1.0)
			if pts.is_empty(): pts = _fall_points(1.0)
			if not pts.is_empty():
				var at: Vector3 = pts[_rng.randi() % pts.size()]
				p = _sound(_variant(kind), at, -2.5, 13.0, 54.0)
				if is_instance_valid(p): _caption(KINDS[kind].caption, at)
		"fall_far":
			var pts := _fall_points()
			if not pts.is_empty():
				var at: Vector3 = pts[_rng.randi() % pts.size()]
				p = _sound(_variant(kind), at, -4.0, 11.0, 65.0)
				if is_instance_valid(p): _caption(KINDS[kind].caption, at)
		"light":
			var f := burst_near(player.global_position, 14.0)
			if not f.is_empty():
				f.crackle_rest = 3.0
				var at: Vector3 = (f.node as Node3D).global_position
				p = _sound(_variant(kind), at, -7.5, 8.0, 36.0)
				if is_instance_valid(p): _caption(KINDS[kind].caption, at)
		"door":
			var doors := _door_points(4.0, 16.0)
			if not doors.is_empty():
				var at: Vector3 = doors[_rng.randi() % doors.size()].global_position + Vector3.UP * 1.2
				p = _sound(_variant(kind), at, -4.5, 12.0, 50.0)
				if is_instance_valid(p): _caption(KINDS[kind].caption, at)
		"steps":
			var doors := _door_points(4.0, 14.0)
			if not doors.is_empty():
				done = await _steps(doors[_rng.randi() % doors.size()])
		"whisper":
			var doors := _door_points(2.7 if _rng.randf()<.22 else 5.0, 16.0)
			if not doors.is_empty():
				var at := _beyond(doors[_rng.randi() % doors.size()], 2.2, 1.55)
				p = _sound(_variant(kind), at, -5.0, 12.0, 48.0)
				if is_instance_valid(p):
					_whisper_rest = 150.0 - 260.0 * log(maxf(0.0001, _rng.randf()))
					_caption(KINDS[kind].caption, at)
		"prop":
			done = _drop_prop()
			if done: await get_tree().create_timer(4.0).timeout
		"scare":
			done = _scare()
		"echo":
			done = _story_echo()
	if is_instance_valid(p):
		done = true
		await _wait_done(p)
	if done:
		_last_kind = kind
		played.append([Time.get_ticks_msec() / 1000.0, kind])
	return done


## One to three steps on the far side of a door, moving along it, then silence.
func _steps(leaf: Node3D) -> bool:
	var start := _beyond(leaf, 1.6, 0.08)
	var dir := leaf.global_transform.basis.x.normalized() * (1.0 if _rng.randf() < 0.5 else -1.0)
	var count := _rng.randi_range(1, 3)
	for i in count:
		if not _quiet_play():
			return i > 0
		var point := start + dir * 0.65 * i
		var ray := PhysicsRayQueryParameters3D.create(point+Vector3.UP*.18,point-Vector3.UP*.38,1)
		var hit := leaf.get_world_3d().direct_space_state.intersect_ray(ray)
		var material := ""
		if not hit.is_empty() and hit.collider is StaticBody3D and hit.collider.has_meta("surface"):
			material = Player.floor_surface(hit.collider,hit.position)
		var step := _sound(_variant("steps",material),point,-5.0 if material=="carpet" else -2.5,12.0,50.0)
		if not is_instance_valid(step): return i > 0
		if i == 0: _caption(KINDS.steps.caption if count > 1 else "A single footstep behind a door.", start)
		await get_tree().create_timer(_rng.randf_range(0.55, 0.85)).timeout
	return true


## Only a free, already-open passage, outside the player’s reach. The
## collider travels with the leaf. A cancelled tween cannot emit the impact.
func _scare() -> bool:
	if GameState.calm_motion: return false
	var doors := _door_points(4.1, 8.0)
	_shuffle_local(doors)
	for candidate in doors:
		var leaf := candidate as HingedDoor
		if not leaf or leaf.locked or leaf._busy or not leaf.is_open: continue
		if leaf.interact_override.is_valid() or leaf.width > 1.45: continue
		leaf.set_open(false, 5.0, false)
		leaf._tween.tween_callback(_impact_at_latch.bind(leaf))
		_scare_rest = _rng.randf_range(300.0, 540.0)
		return true
	return false


func _impact_at_latch(leaf: HingedDoor) -> void:
	if not is_instance_valid(leaf) or leaf.is_open or not is_inside_tree(): return
	var at := leaf.handle_pos()
	var slam:=_sound("foley_slam", at, -3.0, 8.0, 36.0)
	if is_instance_valid(slam) and absf(leaf._pivot.rotation.y)<.0001:
		leaf.set_meta("last_atmosphere_latch",Engine.get_physics_frames())
	if not GameState.calm_motion: burst_near(at, 7.0)
	if is_instance_valid(slam): _caption(KINDS.scare.caption, at)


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
	if d < 5.0 or d > 22.0:
		return false
	var victim: Dictionary = case_data.get("victim", {})
	var first := str(victim.get("first", str(victim.get("name", "")).get_slice(" ", 0)))
	var options: Array[Array] = []
	if not _echoes_done.has("name") and _whisper_rest <= 0.0 and first != "":
		options.append(["name", _variant("whisper"), -20.0, "Indistinct whispering from the room where %s was found." % first])
	if not _echoes_done.has("knock"):
		options.append(["knock", "foley_knock", -16.0, "Three slow knocks, from the room where %s was found." % first])
	if not _echoes_done.has("clock"):
		options.append(["clock", "admissions_clock", -18.0, "A clock strikes somewhere. Nobody has wound it in years."])
	if options.is_empty():
		return false
	var o: Array = options[_rng.randi() % options.size()]
	var p := _sound(str(o[1]), at, float(o[2])+13.0, 12.0, 47.0)
	if not is_instance_valid(p):
		return false
	_echoes_done[o[0]] = true
	if o[0] == "name":
		_whisper_rest = 200.0
	burst_near(at, 8.0)
	_caption(str(o[3]), at)
	return true

func quiet_detail()->void:
	_silence=maxf(_silence,12.)
	storm._next=maxf(storm._next,12.)

func request_room_event()->void:
	if not _busy and _silence<=0.:_next_event=minf(_next_event,4.)

func snapshot_clock()->Dictionary:
	# RNG state is a signed 64-bit integer. JSON numbers cannot retain it.
	return {"rng":str(_rng.state),"weather":str(storm._rng.state),"strike":storm._next,
		"echoes":_echoes_done.duplicate(),"remaining":_remaining.duplicate(true),"last":_last_kind,
		"clips":_last_variant.duplicate(),"phase":_phase,"rest":[_phase_left,_next_event,_silence,
		_room_rest,_whisper_rest,_near_rest,_scare_rest]}

func resume_clock(d:Dictionary)->void:
	if not d.get("rest") is Array or d.rest.size()!=7:return
	_rng.state=int(d.rng)
	storm._rng.state=int(d.weather)
	storm._next=maxf(8.,d.strike)
	_echoes_done=d.echoes.duplicate()
	_remaining=d.remaining.duplicate(true)
	_last_kind=d.last
	_last_variant=d.clips.duplicate()
	_phase=d.phase
	_phase_left=d.rest[0]
	_next_event=maxf(8.,d.rest[1])
	_silence=d.rest[2]
	_room_rest=d.rest[3]
	_whisper_rest=d.rest[4]
	_near_rest=d.rest[5]
	_scare_rest=d.rest[6]
