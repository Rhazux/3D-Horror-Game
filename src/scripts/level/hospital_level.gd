class_name HospitalLevel
extends Node3D
## Sestavení celé mapy oddělení A: zdi, podlahy, strop, okna, světla, nábytek a interaktivní objekty.
##
## Půdorys (pohled shora, osa X doprava, osa Z dolů = na jih), rozměry v metrech:
##
##   z=-12 +-----------+--SCH--+------------------+
##         |  (venku)  |       |   VYŠETŘOVNA     |
##   z=-7  +--okno-----+   C   |                  |
##         |           |   H   +----dveře---------+ z=-5
##         | POKOJ 104 D   O   D   SESTERNA       |
##         |           |   D   |      [rozvaděč]  |
##   z=4   +-----------+   A   +------------------+
##         |            RECEPCE + ČEKÁRNA         |
##   z=14  +--okno--------[VÝCHOD]--------okno----+
##        x=-3        x=4.5  x=7.5               x=14

const H := 3.0
const T := 0.2

# --- odkazy pro skripty hry (vyplní build())
var exit_door: ExitDoor
var patient_door: HingedDoor
var nurse_door: HingedDoor
var exam_door: HingedDoor
var stairs_door: HingedDoor
var fuse_box: FuseBox
var nurse_bell: NurseBell
var key_pickup: Pickup
var fuse_pickup: Pickup
var lobby_chair: Node3D
var chair_target := Transform3D.IDENTITY
var lights := {}  # název -> CeilingLight
var zones := {}   # název -> TriggerZone
var window_positions: Array[Vector3] = []
var drip_positions: Array[Vector3] = []
var spawn := Transform3D(Basis.IDENTITY, Vector3(6.0, 0.0, 12.4))
var bang_position := Vector3(11.0, 1.4, -9.0)
var steps_from := Vector3(12.5, 0.3, 2.5)
var steps_to := Vector3(8.6, 0.3, -3.2)
var exit_exterior := Vector3(6.0, 0.0, 17.0)
var env: Environment
var moon: DirectionalLight3D
var exit_sign_light: OmniLight3D
var exit_sign_mat: StandardMaterial3D


func build(menu_mode: bool = false) -> void:
	add_to_group("quality_listeners")
	_environment()
	_shell()
	_windows()
	_lights()
	_lobby()
	_corridor()
	_patient_room()
	_nurse_station()
	_exam_room()
	_outside()
	_decals()
	if not menu_mode:
		_zones()
	apply_quality(GameState.high_quality)


# ================================================================ prostředí
func _environment() -> void:
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.004, 0.006, 0.01)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.16, 0.19, 0.24)
	env.ambient_light_energy = 0.38
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.3
	env.tonemap_white = 6.0
	env.ssao_enabled = true
	env.ssao_radius = 1.2
	env.ssao_intensity = 2.2
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.1
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.022
	env.volumetric_fog_albedo = Color(0.75, 0.8, 0.85)
	env.volumetric_fog_anisotropy = 0.5
	env.volumetric_fog_length = 32.0
	env.volumetric_fog_ambient_inject = 0.0
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.08
	env.adjustment_saturation = 0.85
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	moon = DirectionalLight3D.new()
	moon.light_color = Color(0.55, 0.66, 0.95)
	moon.light_energy = 0.9
	moon.shadow_enabled = true
	moon.directional_shadow_max_distance = 45.0
	moon.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	moon.light_volumetric_fog_energy = 2.2
	moon.basis = Basis.looking_at(Vector3(-0.42, -0.5, -0.76).normalized(), Vector3.UP)
	add_child(moon)


func apply_quality(hq: bool) -> void:
	if env == null:
		return
	env.volumetric_fog_enabled = hq
	env.ssao_enabled = hq
	env.glow_enabled = true


# ================================================================ stavební prvky
## Zeď mezi body a, b (osa X nebo Z). openings: [{at, w, bottom, top}], at = vzdálenost středu od a.
## mats = [materiál strany -X/-Z, materiál strany +X/+Z], rails = madla na stranách.
func wall(a: Vector2, b: Vector2, openings: Array, mats: Array, rails: Array = [true, true]) -> void:
	var along_x := is_equal_approx(a.y, b.y)
	var length := a.distance_to(b)
	var dir := (b - a) / length
	var ext := T * 0.5 - 0.002
	var ops := openings.duplicate()
	ops.sort_custom(func(p: Dictionary, q: Dictionary) -> bool: return p["at"] < q["at"])
	var cursor := -ext
	for o: Dictionary in ops:
		var s: float = o["at"] - o["w"] * 0.5
		var e: float = o["at"] + o["w"] * 0.5
		var bottom: float = o.get("bottom", 0.0)
		var top: float = o.get("top", 2.2)
		if s > cursor + 0.001:
			_wall_piece(a, dir, along_x, cursor, s, 0.0, H, mats, rails)
		if bottom > 0.001:
			_wall_piece(a, dir, along_x, s, e, 0.0, bottom, mats, rails if bottom > 1.05 else [false, false])
		if top < H - 0.001:
			_wall_piece(a, dir, along_x, s, e, top, H, mats, [false, false])
		cursor = e
		if bottom < 0.01:
			_door_frame(a, dir, along_x, s, e, top)
	if cursor < length + ext - 0.001:
		_wall_piece(a, dir, along_x, cursor, length + ext, 0.0, H, mats, rails)


func _wall_piece(a: Vector2, dir: Vector2, along_x: bool, s: float, e: float, y0: float, y1: float, mats: Array, rails: Array) -> void:
	var l := e - s
	var mid := a + dir * ((s + e) * 0.5)
	var h := y1 - y0
	var half := T * 0.5
	for side in 2:
		var off := -half * 0.5 if side == 0 else half * 0.5
		var size := Vector3(l, h, half) if along_x else Vector3(half, h, l)
		var pos := Vector3(mid.x, (y0 + y1) * 0.5, mid.y + off) if along_x else Vector3(mid.x + off, (y0 + y1) * 0.5, mid.y)
		Geo.box(self, size, pos, mats[side])
	var col_size := Vector3(l, h, T) if along_x else Vector3(T, h, l)
	Geo.collider(self, col_size, Vector3(mid.x, (y0 + y1) * 0.5, mid.y))
	if y0 < 0.01:
		var ss := Vector3(l, 0.12, T + 0.03) if along_x else Vector3(T + 0.03, 0.12, l)
		Geo.box(self, ss, Vector3(mid.x, 0.06, mid.y), Mats.skirting(), Vector3.ZERO, false)
		for side in 2:
			if not rails[side]:
				continue
			var off := (-1.0 if side == 0 else 1.0) * (half + 0.025)
			var rs := Vector3(l, 0.11, 0.05) if along_x else Vector3(0.05, 0.11, l)
			var rp := Vector3(mid.x, 0.92, mid.y + off) if along_x else Vector3(mid.x + off, 0.92, mid.y)
			Geo.box(self, rs, rp, Mats.wood())


func _door_frame(a: Vector2, dir: Vector2, along_x: bool, s: float, e: float, top: float) -> void:
	var fm := Mats.metal_white()
	var d := T + 0.06
	for edge in [s, e]:
		var p := a + dir * float(edge)
		var size := Vector3(0.07, top, d) if along_x else Vector3(d, top, 0.07)
		Geo.box(self, size, Vector3(p.x, top * 0.5, p.y), fm)
	var mid := a + dir * ((s + e) * 0.5)
	var ts := Vector3(e - s + 0.07, 0.08, d) if along_x else Vector3(d, 0.08, e - s + 0.07)
	Geo.box(self, ts, Vector3(mid.x, top + 0.04, mid.y), fm)


func floor_rect(x0: float, z0: float, x1: float, z1: float, mat: Material) -> void:
	Geo.solid_box(self, Vector3(x1 - x0, 0.1, z1 - z0), Vector3((x0 + x1) * 0.5, -0.05, (z0 + z1) * 0.5), mat)


func _shell() -> void:
	var cream := Mats.wall_cream()
	var green := Mats.wall_green()
	var outside := Mats.outside_wall()
	var no_rails: Array = [false, false]
	# podlahy
	floor_rect(-3.0, 4.0, 14.0, 14.0, Mats.floor_tiles())
	floor_rect(4.5, -12.0, 7.5, 4.0, Mats.floor_lino())
	floor_rect(-3.0, -7.0, 4.5, 4.0, Mats.floor_lino())
	floor_rect(7.5, -5.0, 14.0, 4.0, Mats.floor_lino())
	floor_rect(7.5, -12.0, 14.0, -5.0, Mats.floor_tiles())
	# strop
	Geo.box(self, Vector3(17.4, 0.2, 26.4), Vector3(5.5, H + 0.1, 1.0), Mats.ceiling())
	# jižní zeď se vstupem
	wall(Vector2(-3, 14), Vector2(14, 14), [
		{"at": 4.0, "w": 2.4, "bottom": 0.95, "top": 2.45},
		{"at": 9.0, "w": 2.6, "bottom": 0.0, "top": 2.6},
		{"at": 14.0, "w": 2.4, "bottom": 0.95, "top": 2.45},
	], [cream, outside], [true, false])
	# západní zeď
	wall(Vector2(-3, -7), Vector2(-3, 4), [], [outside, green], [false, true])
	wall(Vector2(-3, 4), Vector2(-3, 14), [{"at": 7.5, "w": 2.0, "bottom": 0.95, "top": 2.45}], [outside, cream], [false, true])
	# sever pokoje 104
	wall(Vector2(-3, -7), Vector2(4.5, -7), [{"at": 3.75, "w": 2.2, "bottom": 0.95, "top": 2.45}], [outside, green], [false, true])
	# západní zeď chodby (pokoj 104 / chodba)
	wall(Vector2(4.5, -12), Vector2(4.5, -7), [], [outside, cream], [false, true])
	wall(Vector2(4.5, -7), Vector2(4.5, 4), [{"at": 5.0, "w": 1.2, "top": 2.2}], [green, cream])
	# východní zeď chodby
	wall(Vector2(7.5, -12), Vector2(7.5, -5), [], [cream, green])
	wall(Vector2(7.5, -5), Vector2(7.5, 4), [{"at": 4.0, "w": 1.2, "top": 2.2}], [cream, green])
	# severní konec chodby (schodiště)
	wall(Vector2(4.5, -12), Vector2(7.5, -12), [{"at": 1.5, "w": 1.2, "top": 2.2}], [outside, cream], [false, true])
	# sever vyšetřovny
	wall(Vector2(7.5, -12), Vector2(14, -12), [], [outside, green], [false, true])
	# východní obvodová zeď
	wall(Vector2(14, -12), Vector2(14, 4), [
		{"at": 3.5, "w": 1.8, "bottom": 0.95, "top": 2.4},
		{"at": 14.5, "w": 1.8, "bottom": 0.95, "top": 2.4},
	], [green, outside], [true, false])
	wall(Vector2(14, 4), Vector2(14, 14), [{"at": 6.0, "w": 2.2, "top": 2.4}], [cream, outside], [true, false])
	# sesterna / vyšetřovna
	wall(Vector2(7.5, -5), Vector2(14, -5), [{"at": 3.5, "w": 1.2, "top": 2.2}], [green, green])
	# severní zeď recepce
	wall(Vector2(-3, 4), Vector2(4.5, 4), [], [green, cream])
	wall(Vector2(4.5, 4), Vector2(7.5, 4), [{"at": 1.5, "w": 3.0, "top": 2.7}], [cream, cream], no_rails)
	wall(Vector2(7.5, 4), Vector2(14, 4), [], [green, cream])

	# --- dveře
	patient_door = HingedDoor.new()
	patient_door.position = Vector3(4.5, 0, -2.55)
	patient_door.rotation_degrees.y = -90
	patient_door.open_angle = -90
	add_child(patient_door)

	nurse_door = HingedDoor.new()
	nurse_door.position = Vector3(7.5, 0, -1.55)
	nurse_door.rotation_degrees.y = -90
	nurse_door.open_angle = 90
	nurse_door.locked = true
	nurse_door.key_item = "key"
	nurse_door.locked_message = "Sesterna je zamčená. Potřebuješ klíč."
	add_child(nurse_door)

	exam_door = HingedDoor.new()
	exam_door.position = Vector3(10.45, 0, -5.0)
	exam_door.open_angle = 90
	add_child(exam_door)

	stairs_door = HingedDoor.new()
	stairs_door.position = Vector3(5.45, 0, -12.0)
	stairs_door.locked = true
	stairs_door.locked_message = "Zamčeno. Schodiště je uzavřené."
	add_child(stairs_door)

	exit_door = ExitDoor.new()
	exit_door.position = Vector3(6.0, 0, 14.0)
	add_child(exit_door)


# ================================================================ okna
func _windows() -> void:
	_window(Vector3(1.0, 0, 14.0), true, 2.4, 0.95, 2.45, -1.0)
	_window(Vector3(11.0, 0, 14.0), true, 2.4, 0.95, 2.45, -1.0)
	_window(Vector3(-3.0, 0, 11.5), false, 2.0, 0.95, 2.45, 1.0)
	_window(Vector3(0.75, 0, -7.0), true, 2.2, 0.95, 2.45, 1.0)
	_window(Vector3(14.0, 0, -8.5), false, 1.8, 0.95, 2.4, -1.0)
	_window(Vector3(14.0, 0, 2.5), false, 1.8, 0.95, 2.4, -1.0)
	# měsíční světlo do severního okna pokoje 104 (sem přímé světlo nedopadá)
	var sp := SpotLight3D.new()
	sp.light_color = Color(0.5, 0.6, 0.9)
	sp.light_energy = 1.6
	sp.spot_range = 9.0
	sp.spot_angle = 32.0
	sp.shadow_enabled = true
	sp.light_volumetric_fog_energy = 2.0
	add_child(sp)
	sp.position = Vector3(1.2, 3.6, -9.5)
	sp.look_at(Vector3(0.5, 0.0, -3.5))


## Okno: rám, špinavé sklo, parapet a částečně rozbité žaluzie na vnitřní straně.
## inward = směr do místnosti po ose kolmé ke zdi (+1 / -1).
func _window(c: Vector3, along_x: bool, w: float, bottom: float, top: float, inward: float) -> void:
	var n := Node3D.new()
	add_child(n)
	n.position = c
	if not along_x:
		n.rotation_degrees.y = 90.0
	# po otočení o 90° míří lokální +Z do světového +X
	var dz := inward
	var fm := Mats.metal_white()
	var h := top - bottom
	var cy := (bottom + top) * 0.5
	Geo.box(n, Vector3(w, 0.06, 0.12), Vector3(0, bottom + 0.03, 0), fm)
	Geo.box(n, Vector3(w, 0.06, 0.12), Vector3(0, top - 0.03, 0), fm)
	Geo.box(n, Vector3(0.06, h, 0.12), Vector3(-w * 0.5 + 0.03, cy, 0), fm)
	Geo.box(n, Vector3(0.06, h, 0.12), Vector3(w * 0.5 - 0.03, cy, 0), fm)
	Geo.box(n, Vector3(0.05, h, 0.1), Vector3(0, cy, 0), fm)
	Geo.box(n, Vector3(w - 0.08, h - 0.08, 0.012), Vector3(0, cy, 0), Mats.glass(), Vector3.ZERO, false)
	Geo.box(n, Vector3(w + 0.1, 0.04, 0.26), Vector3(0, bottom - 0.02, dz * 0.12), Mats.metal_cream())
	# žaluzie
	var rng := RandomNumberGenerator.new()
	rng.seed = int(c.x * 13.0 + c.z * 7.0)
	var bz := dz * 0.16
	Geo.box(n, Vector3(w + 0.04, 0.06, 0.06), Vector3(0, top + 0.02, bz), fm)
	var slat_mat := Mats.solid(Color(0.68, 0.67, 0.6), 0.6)
	var y := top - 0.06
	var stop_y := bottom + h * rng.randf_range(0.25, 0.5)
	var i := 0
	while y > stop_y:
		i += 1
		if rng.randf() < 0.1:
			y -= 0.05
			continue
		var tilt := 50.0 * dz
		var roll := 0.0
		if rng.randf() < 0.08:
			roll = rng.randf_range(-12.0, 12.0)
		Geo.box(n, Vector3(w - 0.06, 0.004, 0.045), Vector3(0, y, bz), slat_mat, Vector3(tilt, 0, roll), true)
		y -= 0.05
	Geo.box(n, Vector3(w - 0.06, 0.03, 0.05), Vector3(0, y, bz), fm)
	for sx in [-w * 0.3, w * 0.3]:
		Geo.cyl(n, 0.002, top - y, Vector3(sx, (top + y) * 0.5, bz), slat_mat, Vector3.ZERO, 4)
	window_positions.append(c + Vector3(0, cy, 0))


# ================================================================ světla
func _lights() -> void:
	var defs := [
		["lobby_a", Vector3(0.5, H, 7.5), false, false, false, false],
		["lobby_b", Vector3(0.5, H, 11.5), true, false, false, false],
		["lobby_c", Vector3(6.0, H, 7.0), false, false, false, true],
		["lobby_d", Vector3(6.0, H, 11.5), false, false, false, true],
		["lobby_e", Vector3(11.0, H, 10.5), true, false, true, false],
		["lobby_f", Vector3(11.0, H, 6.0), false, false, false, false],
		["corr_a", Vector3(6.0, H, 1.5), false, false, false, true],
		["corr_b", Vector3(6.0, H, -2.5), false, false, false, false],
		["corr_c", Vector3(6.0, H, -6.5), false, true, false, true],
		["corr_d", Vector3(6.0, H, -10.0), false, false, false, false],
		["patient_a", Vector3(0.75, H, -4.5), false, false, false, true],
		["patient_b", Vector3(0.75, H, 1.0), true, false, true, false],
		["nurse_a", Vector3(10.75, H, -2.0), false, false, false, true],
		["nurse_b", Vector3(10.75, H, 2.0), false, false, false, false],
		["exam_a", Vector3(10.75, H, -8.5), false, true, false, true],
	]
	for d: Array in defs:
		var l := CeilingLight.new()
		l.name = d[0]
		l.broken = d[2]
		l.flicker = d[3]
		l.hanging = d[4]
		l.cast_shadows = d[5]
		l.position = d[1]
		add_child(l)
		lights[d[0]] = l


# ================================================================ místnosti
func _poster(pos: Vector3, rot_y: float, file: String, w: float = 0.5, h: float = 0.7) -> void:
	var q := QuadMesh.new()
	q.size = Vector2(w, h)
	Geo.mesh(self, q, Mats.cutout(file, false), pos, Vector3(0, rot_y, randf_range(-3.0, 3.0)), false)


func _papers(center: Vector3, count: int, spread: float, seed_v: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	for i in count:
		var p := center + Vector3(rng.randf_range(-spread, spread), 0.004 + i * 0.0005, rng.randf_range(-spread, spread))
		Geo.paper(self, p, rng.randf_range(0, 360), "paper_a.png" if rng.randf() < 0.5 else "paper_b.png", rng.randf_range(0.18, 0.24))


func _lobby() -> void:
	Props.spawn(self, "reception_counter", Vector3(11.2, 0, 8.0), 0)
	Props.spawn(self, "desk", Vector3(12.2, 0, 4.5), 0)
	Props.spawn(self, "crt_monitor", Vector3(12.0, 0.75, 4.45), 0, false)
	Props.spawn(self, "office_chair", Vector3(12.0, 0, 5.4), 200)
	Props.spawn(self, "shelf_binders", Vector3(13.7, 0, 6.4), -90)
	Props.spawn(self, "wall_clock", Vector3(11.0, 2.35, 4.1), 0, false)
	Props.spawn(self, "crt_monitor", Vector3(10.3, 1.09, 7.95), 160, false)
	Geo.sign_plate(self, "RECEPCE", Vector3(11.2, 2.5, 8.2), 0, 1.3, 0.26)
	Geo.cyl(self, 0.005, 0.25, Vector3(10.7, 2.75, 8.2), Mats.chrome(), Vector3.ZERO, 4)
	Geo.cyl(self, 0.005, 0.25, Vector3(11.7, 2.75, 8.2), Mats.chrome(), Vector3.ZERO, 4)
	_papers(Vector3(11.8, 0, 9.5), 5, 0.9, 11)
	_papers(Vector3(12.0, 0.77, 4.4), 3, 0.25, 3)
	# čekárna
	Props.spawn(self, "chair_row", Vector3(-2.5, 0, 9.0), 90)
	Props.spawn(self, "chair_row", Vector3(0.7, 0, 9.0), -90)
	Props.spawn(self, "table_low", Vector3(-0.9, 0, 9.0), 90)
	Props.spawn(self, "plant_dead", Vector3(-2.4, 0, 4.7), 0)
	Props.spawn(self, "plant_dead", Vector3(13.4, 0, 13.4), 70)
	Props.spawn(self, "trash_bin", Vector3(3.3, 0, 13.5), 0)
	Props.spawn(self, "wheelchair", Vector3(2.8, 0, 6.6), 140)
	Props.spawn(self, "cardboard_box", Vector3(13.3, 0, 9.1), 20)
	Props.spawn(self, "cardboard_box", Vector3(13.4, 0.37, 9.0), -10, true)
	Props.spawn(self, "radiator", Vector3(1.0, 0, 13.9), 180)
	Props.spawn(self, "radiator", Vector3(11.0, 0, 13.9), 180)
	Props.spawn(self, "radiator", Vector3(-2.9, 0, 11.5), 90)
	_papers(Vector3(-0.9, 0, 10.6), 4, 0.8, 21)
	# židle, která se "sama" přesune (hororová událost)
	lobby_chair = Props.spawn(self, "chair", Vector3(8.4, 0, 10.4), -35)
	chair_target = Transform3D(Basis.from_euler(Vector3(0, PI, 0)), Vector3(6.0, 0, 5.3))
	# výtah mimo provoz
	Props.spawn(self, "elevator", Vector3(13.9, 0, 12.6), -90, false)
	var el := MessageSpot.new().setup(Vector3(0.4, 2.4, 1.6), "Přivolat výtah", "Tlačítko nereaguje. Na dveřích je cedule: MIMO PROVOZ.", "flashlight_click")
	add_child(el)
	el.position = Vector3(13.85, 1.2, 12.6)
	Geo.label(self, "MIMO\nPROVOZ", Vector3(13.82, 1.35, 12.6), Vector3(0, -90, -6), 34, 0.0016, Color(0.6, 0.05, 0.04))
	# oddělení B – zamčené dveře s řetězem
	Props.spawn(self, "double_door_chained", Vector3(14.0, 0, 10.0), -90, false)
	var dd := MessageSpot.new().setup(Vector3(0.3, 2.4, 2.2), "Otevřít dveře", "Oddělení B je zamčené. Dveře drží řetěz s visacím zámkem.", "door_locked")
	add_child(dd)
	dd.position = Vector3(14.0, 1.2, 10.0)
	Geo.sign_plate(self, "ODDĚLENÍ B", Vector3(13.88, 2.62, 10.0), -90, 1.2, 0.24)
	# nouzové označení východu (vlastní baterie)
	exit_sign_mat = Mats.emissive_unique(Color(0.15, 1.0, 0.4), 1.6)
	Props.spawn(self, "exit_sign", Vector3(6.0, 2.8, 13.9), 180, false, {"lamp_green": exit_sign_mat})
	Geo.label(self, "VÝCHOD", Vector3(6.0, 2.8, 13.83), Vector3(0, 180, 0), 56, 0.0022, Color(0.9, 1.0, 0.92))
	exit_sign_light = Geo.omni(self, Vector3(6.0, 2.6, 13.5), Color(0.2, 1.0, 0.45), 0.35, 3.5)
	# směrová cedule u chodby
	Geo.sign_plate(self, "POKOJ 104  ·  SESTERNA  ·  VYŠETŘOVNA", Vector3(6.0, 2.42, 4.25), 0, 2.6, 0.22, Color(0.2, 0.36, 0.42), Color(0.92, 0.92, 0.88), 60)
	Geo.sign_plate(self, "ODDĚLENÍ A – INTERNA", Vector3(6.0, 2.42, 3.75), 180, 2.0, 0.22, Color(0.2, 0.36, 0.42), Color(0.92, 0.92, 0.88), 60)
	_poster(Vector3(1.4, 1.55, 4.11), 0, "poster_hands.png")
	_poster(Vector3(2.25, 1.5, 4.11), 0, "poster_quiet.png")
	_poster(Vector3(8.6, 1.55, 4.11), 0, "poster_hands.png", 0.4, 0.56)
	drip_positions.append(Vector3(4.0, 2.95, 6.2))


func _corridor() -> void:
	Props.spawn(self, "gurney", Vector3(7.05, 0, -7.6), 0)
	Props.spawn(self, "wheelchair", Vector3(5.1, 0, -10.2), 35)
	Props.spawn(self, "linen_cart", Vector3(4.95, 0, 1.9), 90)
	Props.spawn(self, "iv_stand", Vector3(7.15, 0, -3.3), 0)
	Props.spawn(self, "bio_bin", Vector3(7.22, 0, 2.7), -90)
	Props.spawn(self, "chair", Vector3(4.85, 0, -4.4), 80)
	Geo.sign_plate(self, "POKOJ 104", Vector3(4.62, 1.75, -0.95), 90, 0.6, 0.18)
	Geo.sign_plate(self, "SESTERNA", Vector3(7.38, 1.75, -0.05), -90, 0.6, 0.18)
	Geo.sign_plate(self, "SCHODIŠTĚ", Vector3(6.0, 2.45, -11.88), 0, 0.9, 0.2)
	Props.spawn(self, "wall_clock", Vector3(7.4, 2.35, -9.0), -90, false)
	_poster(Vector3(4.61, 1.5, -8.6), 90, "poster_quiet.png", 0.42, 0.6)
	_papers(Vector3(6.0, 0, -5.5), 6, 1.0, 31)
	_papers(Vector3(5.6, 0, -10.5), 3, 0.6, 32)
	drip_positions.append(Vector3(5.5, 2.95, -4.6))


func _patient_room() -> void:
	Props.spawn(self, "bed_lump", Vector3(-1.85, 0, -5.3), 90)
	Props.spawn(self, "bed_bare", Vector3(-1.85, 0, -1.6), 90)
	Props.spawn(self, "bed", Vector3(-1.85, 0, 2.2), 95)
	Props.spawn(self, "nightstand", Vector3(-2.62, 0, -6.4), 90)
	Props.spawn(self, "nightstand", Vector3(-2.62, 0, -0.55), 90)
	Props.spawn(self, "nightstand", Vector3(-2.62, 0, 3.3), 90)
	Props.spawn(self, "iv_stand", Vector3(-0.8, 0, -6.3), 0)
	Props.spawn(self, "chair", Vector3(-0.3, 0, -0.6), -70)
	Props.spawn(self, "chair", Vector3(1.6, 0.24, 2.4), 30, true, {}, Vector3(90, 0, 0))
	Props.spawn(self, "tv_wall", Vector3(4.4, 2.25, -4.6), -90, false)
	Props.spawn(self, "sink_mirror", Vector3(2.9, 0, 3.9), 180)
	Props.spawn(self, "locker_bank", Vector3(3.6, 0, -6.62), 0)
	Props.spawn(self, "radiator", Vector3(0.75, 0, -6.9), 0)
	Props.spawn(self, "wall_clock", Vector3(0.5, 2.35, 3.9), 180, false)
	Props.spawn(self, "trash_bin", Vector3(1.6, 0, 3.6), 0)
	# drobnosti na nočním stolku u okna + klíč
	var ns_top := Vector3(-2.62, 0.75, -6.4)
	Geo.box(self, Vector3(0.1, 0.13, 0.015), ns_top + Vector3(-0.1, 0.065, -0.12), Mats.wood(), Vector3(-12, 70, 0))
	Geo.cyl(self, 0.035, 0.1, ns_top + Vector3(0.12, 0.05, -0.1), Mats.clear_glass(), Vector3.ZERO, 12)
	Geo.cyl(self, 0.018, 0.06, ns_top + Vector3(0.02, 0.03, 0.15), Mats.solid(Color(0.55, 0.32, 0.1), 0.3), Vector3.ZERO, 10)
	key_pickup = Pickup.new()
	key_pickup.item_id = "key"
	key_pickup.model = "key"
	key_pickup.model_scale = 1.4
	key_pickup.position = ns_top + Vector3(0.05, 0.005, 0.0)
	key_pickup.rotation_degrees.y = 35
	add_child(key_pickup)
	# sesterský zvonek nad postelí u okna
	nurse_bell = NurseBell.new()
	nurse_bell.position = Vector3(-2.89, 1.45, -4.55)
	nurse_bell.rotation_degrees.y = 90
	add_child(nurse_bell)
	# závěsy kolem postele u okna
	_curtain(Vector3(-2.88, 0, -3.65), Vector3(-0.3, 0, -3.65), 0.0)
	_curtain(Vector3(-0.35, 0, -6.85), Vector3(-0.35, 0, -4.9), 1.0)
	_curtain(Vector3(-2.88, 0, 0.15), Vector3(-1.6, 0, 0.15), 2.0)
	# karta pacienta
	var chart := NoteItem.new()
	chart.note_id = "chart"
	chart.title = "Karta pacienta – pokoj 104"
	chart.text = "Pacient: Josef Novák, 81 let\nPokoj: 104, lůžko 1 (u okna)\n\nPřijat: 2. 11.\nPropuštěn: —\n\nPozn. sestry:\nPacient opakovaně zvoní i v noci.\nZvonek byl odpojen od sítě,\nmá ale vlastní baterii.\n\nPoslední záznam: 13. 11., 3:17\n(rukou připsáno) Lůžko je prázdné.\nKdo tedy zvoní?"
	chart.position = Vector3(-1.6, 0.715, -1.4)
	chart.rotation_degrees.y = 80
	add_child(chart)
	_papers(Vector3(0.5, 0, -2.0), 4, 1.0, 41)
	drip_positions.append(Vector3(-0.2, 2.95, -6.4))


func _curtain(a: Vector3, b: Vector3, seed_v: float) -> void:
	var length := a.distance_to(b)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := int(length * 14.0)
	var top := 2.85
	var bottom := 0.35
	for i in segs:
		var t0 := float(i) / segs
		var t1 := float(i + 1) / segs
		var x0 := t0 * length
		var x1 := t1 * length
		var z0 := sin(x0 * 9.0 + seed_v) * 0.05 + sin(x0 * 3.1) * 0.03
		var z1 := sin(x1 * 9.0 + seed_v) * 0.05 + sin(x1 * 3.1) * 0.03
		var b0 := bottom + sin(x0 * 5.0 + seed_v * 2.0) * 0.04
		var b1 := bottom + sin(x1 * 5.0 + seed_v * 2.0) * 0.04
		var p := [Vector3(x0, top, z0), Vector3(x1, top, z1), Vector3(x1, b1, z1 * 1.3), Vector3(x0, b0, z0 * 1.3)]
		var uv := [Vector2(x0, 0), Vector2(x1, 0), Vector2(x1, 1), Vector2(x0, 1)]
		for idx in [0, 1, 2, 0, 2, 3]:
			st.set_uv(uv[idx])
			st.add_vertex(p[idx])
	st.generate_normals()
	var m := st.commit()
	var n := Node3D.new()
	add_child(n)
	n.position = a
	var d := b - a
	n.rotation.y = atan2(-d.z, d.x)
	Geo.mesh(n, m, Mats.fabric_double(Color(0.62, 0.8, 0.78)), Vector3.ZERO)
	Geo.box(n, Vector3(length + 0.1, 0.03, 0.04), Vector3(length * 0.5, H - 0.08, 0), Mats.chrome())
	Geo.collider(n, Vector3(length, 2.4, 0.08), Vector3(length * 0.5, 1.6, 0))


func _nurse_station() -> void:
	Props.spawn(self, "desk", Vector3(10.2, 0, 3.5), 180)
	Props.spawn(self, "crt_monitor", Vector3(10.0, 0.75, 3.6), 180, false)
	Props.spawn(self, "office_chair", Vector3(10.2, 0, 2.6), 15)
	Props.spawn(self, "locker_bank", Vector3(8.4, 0, -4.66), 0)
	Props.spawn(self, "med_cabinet", Vector3(12.9, 0, -4.69), 0)
	Props.spawn(self, "shelf_binders", Vector3(13.7, 0, 0.5), -90)
	Props.spawn(self, "trash_bin", Vector3(8.0, 0, 3.5), 0)
	Props.spawn(self, "cardboard_box", Vector3(13.35, 0, -3.7), -20)
	Props.spawn(self, "chair", Vector3(9.0, 0.24, 0.2), 120, true, {}, Vector3(90, 0, 0))
	Props.spawn(self, "wall_clock", Vector3(7.62, 2.35, -3.0), 90, false)
	Props.spawn(self, "whiteboard", Vector3(7.61, 1.55, 1.9), 90, false)
	Props.spawn(self, "radiator", Vector3(13.9, 0, 2.5), -90)
	Geo.label(self, "ROZPIS SLUŽEB – LISTOPAD\nPo  M. Horáková\nÚt  J. Kříž\nSt  M. Horáková\nČt  ???\n\nPOKOJ 104 – ZVONEK ZASE ZVONÍ!\nlůžko 1 je přece prázdné...",
		Vector3(7.65, 1.58, 1.9), Vector3(0, 90, 0), 30, 0.0016, Color(0.1, 0.18, 0.55))
	Geo.sign_plate(self, "VYŠETŘOVNA", Vector3(11.0, 2.45, -4.88), 0, 0.9, 0.2)
	# rozvodná skříň
	fuse_box = FuseBox.new()
	fuse_box.position = Vector3(13.9, 1.45, -2.4)
	fuse_box.rotation_degrees.y = -90
	add_child(fuse_box)
	Geo.sign_plate(self, "ROZVADĚČ", Vector3(13.88, 2.05, -2.4), -90, 0.5, 0.12, Color(0.85, 0.7, 0.1), Color(0.1, 0.1, 0.1), 48)
	# poznámka na stole
	var note := NoteItem.new()
	note.note_id = "note"
	note.title = "Vzkaz pro noční službu"
	note.text = "Pro noční službu:\n\nRozvaděč u okna zase vyhodil pojistku.\nBez proudu nejdou otevřít ani vstupní dveře!\n\nNáhradní pojistky jsou ve VYŠETŘOVNĚ\n– plechová krabička na skříňce u zdi.\n\nA ten zvonek na 104 už prosím nevypínejte.\nStejně zase začne.\n\n– sestra M. H."
	note.position = Vector3(10.75, 0.752, 3.35)
	note.rotation_degrees.y = 165
	add_child(note)
	_papers(Vector3(10.0, 0, 0.5), 5, 1.2, 51)


func _exam_room() -> void:
	Props.spawn(self, "exam_table", Vector3(12.0, 0, -9.3), 0)
	Props.spawn(self, "exam_lamp", Vector3(13.1, 0, -10.8), -130)
	Props.spawn(self, "folding_screen", Vector3(9.7, 0, -10.9), 15)
	Props.spawn(self, "sideboard", Vector3(7.88, 0, -8.0), 90)
	Props.spawn(self, "tin_box", Vector3(7.95, 0.91, -8.05), 90, false)
	Props.spawn(self, "med_cabinet", Vector3(9.0, 0, -11.68), 0)
	Props.spawn(self, "instrument_trolley", Vector3(10.2, 0, -6.4), 20)
	Props.spawn(self, "scale_weight", Vector3(13.55, 0, -6.0), -90)
	Props.spawn(self, "bio_bin", Vector3(13.6, 0, -11.55), -45)
	Props.spawn(self, "radiator", Vector3(13.9, 0, -8.5), -90)
	Props.spawn(self, "wall_clock", Vector3(10.0, 2.35, -5.1), 180, false)
	# optotyp
	var chart := Geo.node(self, Vector3(11.5, 1.5, -11.89))
	Geo.box(chart, Vector3(0.5, 0.75, 0.01), Vector3.ZERO, Mats.solid(Color(0.82, 0.8, 0.74), 0.8))
	var lines := ["E", "F  P", "T  O  Z", "L  P  E  D", "P  E  C  F  D", "E  D  F  C  Z  P", "F  E  L  O  P  Z  D"]
	var y := 0.28
	for i in lines.size():
		var fs := int(110 - i * 13)
		Geo.label(chart, lines[i], Vector3(0, y, 0.008), Vector3.ZERO, fs, 0.0011, Color(0.05, 0.05, 0.05))
		y -= 0.03 + fs * 0.0011 * 0.75
	# náhradní pojistka v plechové krabičce
	fuse_pickup = Pickup.new()
	fuse_pickup.item_id = "fuse"
	fuse_pickup.model = "fuse"
	fuse_pickup.model_scale = 1.3
	fuse_pickup.position = Vector3(7.95, 0.945, -8.05)
	fuse_pickup.rotation_degrees.y = 90
	add_child(fuse_pickup)
	_papers(Vector3(11.0, 0, -7.5), 3, 0.8, 61)


func _outside() -> void:
	var ground := Mats.pbr("concrete", 0.3, true, Color(0.6, 0.6, 0.62))
	Geo.solid_box(self, Vector3(44, 0.2, 22), Vector3(5.5, -0.12, 25.0), ground)
	Geo.solid_box(self, Vector3(6.0, 0.12, 2.0), Vector3(6.0, -0.06, 15.0), Mats.concrete())
	# fasáda nad vchodem s nápisem
	Geo.box(self, Vector3(17.4, 1.0, 0.3), Vector3(5.5, H + 0.5, 14.0), Mats.outside_wall())
	Geo.label(self, "NEMOCNICE SV. ANNY", Vector3(6.0, H + 0.5, 14.16), Vector3.ZERO, 120, 0.0035, Color(0.75, 0.75, 0.72))
	Geo.box(self, Vector3(4.0, 0.12, 2.2), Vector3(6.0, 2.95, 15.1), Mats.outside_wall())
	# pouliční lampa
	Geo.cyl(self, 0.06, 4.2, Vector3(10.5, 2.1, 19.0), Mats.dark_metal())
	Geo.box(self, Vector3(0.7, 0.08, 0.2), Vector3(10.2, 4.2, 19.0), Mats.dark_metal())
	var sl := Geo.omni(self, Vector3(9.95, 4.0, 19.0), Color(1.0, 0.62, 0.3), 0.9, 11.0, true)
	sl.name = "StreetLamp"
	for x in [2.0, 4.0, 8.0, 10.0]:
		Geo.cyl(self, 0.09, 0.8, Vector3(x, 0.4, 16.5), Mats.solid(Color(0.4, 0.4, 0.38), 0.8))
	# zpětná zeď, aby nebyl vidět konec světa
	Geo.box(self, Vector3(44, 3.0, 0.4), Vector3(5.5, 1.5, 36.0), Mats.outside_wall())


func _decals() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	# špína na podlahách
	var floor_spots := [Vector3(2, 0, 8), Vector3(9, 0, 12), Vector3(5.5, 0, 0), Vector3(6.5, 0, -8), Vector3(0, 0, -3), Vector3(11, 0, 0),
		Vector3(11, 0, -8), Vector3(-1, 0, 12.5), Vector3(13, 0, 5), Vector3(6, 0, 9.5)]
	for p: Vector3 in floor_spots:
		var s := rng.randf_range(1.5, 3.0)
		Geo.decal(self, "decal_grime.png", p, Vector3(s, 0.4, s), Vector3(0, rng.randf_range(0, 360), 0), Color(1, 1, 1, 0.85))
	for p: Vector3 in drip_positions:
		Geo.decal(self, "decal_puddle.png", Vector3(p.x, 0.0, p.z), Vector3(1.2, 0.3, 1.0), Vector3(0, rng.randf_range(0, 360), 0))
	# zatékání ze stropu
	Geo.wall_decal(self, "decal_leak.png", Vector3(4.4, 2.1, 6.0), Vector3(0, 0, 1), 1.0, 1.8)
	Geo.wall_decal(self, "decal_leak.png", Vector3(-2.9, 2.0, -2.5), Vector3(1, 0, 0), 1.2, 2.0)
	Geo.wall_decal(self, "decal_leak.png", Vector3(7.4, 2.0, -9.5), Vector3(-1, 0, 0), 0.9, 2.0)
	Geo.wall_decal(self, "decal_leak.png", Vector3(13.9, 2.0, -0.5), Vector3(-1, 0, 0), 1.0, 1.6)
	Geo.wall_decal(self, "decal_leak.png", Vector3(9.0, 2.0, 13.9), Vector3(0, 0, -1), 1.4, 1.8)
	Geo.wall_decal(self, "decal_grime.png", Vector3(4.6, 1.0, -5.0), Vector3(1, 0, 0), 1.5, 1.2)
	Geo.wall_decal(self, "decal_grime.png", Vector3(-2.9, 1.0, 8.0), Vector3(1, 0, 0), 2.0, 1.5)
	# stopy bot vedoucí ke dveřím sesterny
	Geo.decal(self, "decal_footprints.png", Vector3(6.6, 0, -1.0), Vector3(0.7, 0.3, 1.6), Vector3(0, 70, 0), Color(1, 1, 1, 0.8))
	Geo.decal(self, "decal_footprints.png", Vector3(5.7, 0, 1.8), Vector3(0.7, 0.3, 1.6), Vector3(0, 15, 0), Color(1, 1, 1, 0.7))


func _zones() -> void:
	var defs := {
		"lobby": [Vector3(17, 2.5, 10), Vector3(5.5, 1.25, 9.0)],
		"lobby_inner": [Vector3(17, 2.5, 6.8), Vector3(5.5, 1.25, 7.4)],
		"corridor": [Vector3(3, 2.5, 16), Vector3(6.0, 1.25, -4.0)],
		"corridor_south": [Vector3(3, 2.5, 6), Vector3(6.0, 1.25, 1.0)],
		"patient": [Vector3(7.5, 2.5, 11), Vector3(0.75, 1.25, -1.5)],
		"nurse": [Vector3(6.5, 2.5, 9), Vector3(10.75, 1.25, -0.5)],
		"exam": [Vector3(6.5, 2.5, 7), Vector3(10.75, 1.25, -8.5)],
		"exit": [Vector3(3.0, 2.5, 2.0), Vector3(6.0, 1.25, 15.6)],
	}
	for zname: String in defs:
		var z := TriggerZone.new().setup(defs[zname][0])
		z.name = "Zone_" + zname
		z.position = defs[zname][1]
		add_child(z)
		zones[zname] = z
