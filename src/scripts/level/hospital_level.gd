class_name HospitalLevel
extends Node3D
## Sestavení celé mapy nemocnice (verze 2 – oddělení A, severní část a oddělení B).
##
## Místnosti jsou definované jako obdélníky (ROOMS). Zdi se generují automaticky
## z mřížky 0,5 m: všude, kde spolu sousedí dvě různé místnosti (nebo místnost a venek),
## vznikne zeď. Otvory pro dveře a okna jsou v seznamu OPENINGS.
##
## Půdorys (osa X doprava, osa Z dolů = na jih):
##
##  z=-26 +--------+-SCH-+---------+
##        | DENNÍ  |     | KANCELÁŘ|
##  z=-17 |MÍSTNOST|  C  +--+------+
##        +--------+  H  |ÚD|       (z -17..-12: údržba)
##        | POKOJ  |  O  +--+------+
##  z=-7  |  103   |  D  |VYŠETŘOVNA
##        +--------+  B  +---------+ z=-5
##        | POKOJ  |  A  | SESTERNA|          +--------+---------+--------+
##        |  104   |     |         |          |KARTOTÉKA OPERAČNÍ|TECHNICKÁ
##  z=4   +--------+     +---------+----------+--------+---SÁL---+--------+ z=8.5
##        |       RECEPCE + ČEKÁRNA           =   CHODBA ODDĚLENÍ B      [suť]
##  z=14  +-------------[VÝCHOD]--------------+--------+---------+--------+ z=11.5
##                                            |  SKLAD |     MÁRNICE      |
##                                            +--------+------------------+ z=18
##       x=-3     x=4.5  x=7.5            x=14      x=21               x=34

const H := 3.0
const T := 0.2
const WB := 0.17   # odstup zadní strany nábytku od osy zdi (zeď + madlo)
const CELL := 0.5

## id: [x0, z0, x1, z1, podlaha, stěny, madla, název]
const ROOMS := {
	"lobby": [-3.0, 4.0, 14.0, 14.0, "tiles", "cream", true, "Recepce"],
	"corrA": [4.5, -26.0, 7.5, 4.0, "lino", "cream", true, "Chodba A"],
	"r104": [-3.0, -7.0, 4.5, 4.0, "lino", "green", true, "Pokoj 104"],
	"r103": [-3.0, -17.0, 4.5, -7.0, "lino", "green", true, "Pokoj 103"],
	"staff": [-3.0, -26.0, 4.5, -17.0, "lino", "cream", false, "Denní místnost"],
	"nurse": [7.5, -5.0, 14.0, 4.0, "lino", "green", true, "Sesterna"],
	"exam": [7.5, -12.0, 14.0, -5.0, "tiles", "green", true, "Vyšetřovna"],
	"janitor": [7.5, -17.0, 10.5, -12.0, "concrete", "concrete", false, "Údržba"],
	"office": [7.5, -26.0, 14.0, -17.0, "wood", "cream", false, "Kancelář primáře"],
	"corrB": [14.0, 8.5, 34.0, 11.5, "lino", "cream", true, "Chodba B"],
	"records": [14.0, 1.5, 20.0, 8.5, "lino", "cream", false, "Kartotéka"],
	"or": [20.0, -1.0, 28.0, 8.5, "tiles_white", "or", false, "Operační sál"],
	"tech": [28.0, 2.0, 34.0, 8.5, "concrete", "concrete", false, "Technická místnost"],
	"storage": [14.0, 11.5, 21.0, 18.0, "concrete", "cream", false, "Sklad"],
	"morgue": [21.0, 11.5, 34.0, 18.0, "tiles_white", "morgue", false, "Márnice"],
}

## Otvory: [osa zdi ("x" = zeď podél X, tj. konstantní Z), střed X, střed Z, šířka, spodek, vrch]
const OPENINGS := [
	# dveře
	["x", 6.0, 14.0, 2.6, 0.0, 2.6],      # vstup
	["x", 6.0, 4.0, 3.0, 0.0, 2.7],       # recepce -> chodba A
	["z", 4.5, -2.0, 1.2, 0.0, 2.2],      # pokoj 104
	["z", 7.5, -1.0, 1.2, 0.0, 2.2],      # sesterna
	["x", 11.0, -5.0, 1.2, 0.0, 2.2],     # vyšetřovna
	["z", 4.5, -12.0, 1.2, 0.0, 2.2],     # pokoj 103
	["z", 4.5, -21.5, 1.2, 0.0, 2.2],     # denní místnost
	["z", 7.5, -14.5, 1.2, 0.0, 2.2],     # údržba
	["z", 7.5, -21.5, 1.2, 0.0, 2.2],     # kancelář
	["x", 6.0, -26.0, 1.2, 0.0, 2.2],     # schodiště
	["z", 14.0, 10.0, 2.2, 0.0, 2.4],     # oddělení B
	["x", 17.0, 8.5, 1.2, 0.0, 2.2],      # kartotéka
	["x", 24.0, 8.5, 1.9, 0.0, 2.3],      # operační sál
	["x", 31.0, 8.5, 1.2, 0.0, 2.2],      # technická místnost
	["x", 17.5, 11.5, 1.2, 0.0, 2.2],     # sklad
	["x", 26.5, 11.5, 1.4, 0.0, 2.3],     # márnice
	["z", 34.0, 10.0, 1.6, 0.0, 2.3],     # zasypaný nouzový východ
	# okna
	["x", 1.0, 14.0, 2.4, 0.95, 2.45],
	["x", 11.0, 14.0, 2.4, 0.95, 2.45],
	["z", -3.0, 11.5, 2.0, 0.95, 2.45],
	["z", -3.0, -3.5, 1.4, 0.95, 2.45],
	["z", -3.0, -12.0, 1.6, 0.95, 2.45],
	["z", -3.0, -21.5, 1.6, 0.95, 2.45],
	["z", 14.0, 2.65, 1.8, 0.95, 2.4],
	["z", 14.0, -8.5, 1.8, 0.95, 2.4],
	["z", 14.0, -21.5, 1.6, 0.95, 2.4],
	["x", 17.5, 18.0, 1.2, 1.7, 2.5],
	["x", 25.0, 18.0, 1.4, 1.8, 2.5],
	["x", 31.0, 18.0, 1.4, 1.8, 2.5],
]

## Úseky zdí bez madla (za nábytkem přiraženým ke zdi): [osa, souřadnice čáry, od, do]
const NO_RAIL := [
	["x", 4.0, 2.2, 3.6],      # umyvadlo na pokoji 104
	["z", 14.0, 11.7, 13.5],   # výtah
	["x", 4.0, 11.3, 13.1],    # stůl recepce
	["z", 14.0, 6.0, 7.2],     # regál recepce
	["x", -5.0, 7.7, 9.1],     # skříňky sesterna (sever)
	["x", -5.0, 12.4, 13.4],   # lékárna
	["x", 4.0, 9.4, 11.0],     # stůl sesterny
	["z", 14.0, -0.1, 1.1],    # regál sesterna
	["x", -7.0, 2.9, 4.3],     # skříňky pokoj 104
	["x", -12.0, 8.5, 9.5],    # lékárna vyšetřovna
	["z", 7.5, -8.7, -7.3],    # skříňka vyšetřovna
]

# --- odkazy pro skripty hry (vyplní build)
var exit_door: ExitDoor
var doors := {}            # název -> HingedDoor
var chained: Array[HingedDoor] = []
var chain_node: Node3D
var keypad: KeypadLock
var fuse_box: FuseBox
var generator: GeneratorProp
var phone: PhoneProp
var nurse_bell: NurseBell
var pickups := {}          # id -> Pickup
var lobby_chair: Node3D
var chair_target := Transform3D.IDENTITY
var wheelchair103: Node3D
var morgue_drawer: Node3D
var body_upper: Node3D
var surgical_lamp: Node3D
var lights := {}           # název -> CeilingLight
var light_groups := {"A": [], "B": []}
var zones := {}            # název -> TriggerZone
var window_positions: Array[Vector3] = []
var drip_positions: Array[Vector3] = []
var spawn := Transform3D(Basis.IDENTITY, Vector3(6.0, 0.0, 12.4))
var bang_position := Vector3(11.0, 1.4, -9.0)
var steps_from := Vector3(12.5, 0.3, 2.5)
var steps_to := Vector3(8.6, 0.3, -3.2)
var env: Environment
## Shared horror atmosphere for case addresses lowers the ambient fill (DreadAtmosphere).
var ambient_scale := 1.0
var moon: DirectionalLight3D
var exit_sign_light: OmniLight3D
var exit_sign_mat: StandardMaterial3D
var notes := {}            # id -> NoteItem
var _room_ids: Array = []
var _wall_vertices := PackedVector3Array()
var _wall_indices := PackedInt32Array()
var _forward_plus := false
var _menu_background := false
var _fog_built := false


# ================================================================ stavba
## Postupná stavba (aby mohla běžet načítací obrazovka). progress(0..1, text)
func build_async(progress: Callable, menu_mode: bool = false) -> void:
	await build_original_hospital(progress, menu_mode)


func build_original_hospital(progress: Callable, menu_mode: bool = false) -> void:
	add_to_group("quality_listeners")
	_menu_background = menu_mode
	var steps := [
		["Prostředí", _environment], ["Zdi a podlahy", _shell], ["Okna", _windows], ["Světla", _lights],
		["Recepce", _lobby], ["Chodba A", _corridor_a], ["Pokoje 103 a 104", _patient_rooms],
		["Denní místnost", _staff_room], ["Sesterna", _nurse_station], ["Vyšetřovna", _exam_room],
		["Údržba a kancelář", _janitor_office], ["Oddělení B", _wing_b], ["Operační sál", _or_room],
		["Márnice", _morgue], ["Technická místnost", _tech_room], ["Venku", _outside], ["Detaily", _decals], ["Vybavení stěn a stropů", _details], ["Odrazy světla", _reflection_probes],
	]
	if menu_mode:
		# Kamera hlavní nabídky stojí na recepci a dívá se chodbou A.
		var visible_steps := [_environment, _shell, _windows, _lights, _lobby, _corridor_a,
			_outside, _decals, _details, _reflection_probes]
		steps = steps.filter(func(step: Array) -> bool: return step[1] in visible_steps)
	for i in steps.size():
		if not is_inside_tree() or is_queued_for_deletion():
			return
		progress.call(float(i) / steps.size(), steps[i][0])
		(steps[i][1] as Callable).call()
		if is_inside_tree():
			await get_tree().process_frame
	if not is_inside_tree() or is_queued_for_deletion():
		return
	if not menu_mode:
		_zones()
	apply_quality(GameState.high_quality)
	progress.call(1.0, "Hotovo")


func build(menu_mode: bool = false) -> void:
	await build_async(func(_p: float, _t: String) -> void: pass, menu_mode)


# ================================================================ prostředí
func _environment() -> void:
	_forward_plus = RenderingServer.get_current_rendering_method() == "forward_plus"
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.004, 0.006, 0.01)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.16, 0.19, 0.24)
	env.ambient_light_energy = 0.38
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.3
	env.tonemap_white = 6.0
	env.ssao_radius = 1.2
	env.ssao_intensity = 2.2
	env.ssil_radius = 3.0
	env.ssil_intensity = 0.8
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.1
	env.volumetric_fog_density = 0.022
	env.volumetric_fog_albedo = Color(0.75, 0.8, 0.85)
	env.volumetric_fog_anisotropy = 0.5
	env.volumetric_fog_length = 32.0
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.08
	env.adjustment_saturation = 0.85
	# barevné ladění: stíny do studené modrozelené, světla lehce teplá (jako u filmu)
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.18, 0.5, 0.82, 1.0])
	grad.colors = PackedColorArray([Color(0.0, 0.012, 0.02), Color(0.13, 0.19, 0.21), Color(0.5, 0.51, 0.5), Color(0.85, 0.83, 0.78), Color(1.0, 0.98, 0.94)])
	var gt := GradientTexture1D.new()
	gt.gradient = grad
	gt.width = 256
	env.adjustment_color_correction = gt
	# globální osvětlení: světlo zářivek, baterky i měsíce se odráží od stěn a podlahy
	env.sdfgi_use_occlusion = true
	env.sdfgi_min_cell_size = 0.12
	env.sdfgi_cascades = 4
	env.sdfgi_y_scale = Environment.SDFGI_Y_SCALE_75_PERCENT
	env.sdfgi_energy = 0.9
	env.sdfgi_normal_bias = 1.2
	env.sdfgi_probe_bias = 1.1
	env.sdfgi_bounce_feedback = 0.45
	env.sdfgi_read_sky_light = false
	# odrazy na lesklé podlaze, kovu a kalužích
	env.ssr_max_steps = 72
	env.ssr_fade_in = 0.12
	env.ssr_fade_out = 2.5
	env.ssr_depth_tolerance = 0.25
	var we := WorldEnvironment.new()
	we.environment = env
	# přizpůsobení oka: v tmě se obraz pomalu „rozkouká“, po rozsvícení oslní
	var cam_attr := CameraAttributesPractical.new()
	cam_attr.auto_exposure_enabled = _forward_plus
	cam_attr.auto_exposure_scale = 0.18
	cam_attr.auto_exposure_speed = 0.9
	cam_attr.auto_exposure_min_sensitivity = 100.0
	cam_attr.auto_exposure_max_sensitivity = 800.0
	we.camera_attributes = cam_attr
	add_child(we)
	moon = DirectionalLight3D.new()
	moon.light_color = Color(0.55, 0.66, 0.95)
	moon.light_energy = 0.9
	moon.shadow_enabled = true
	moon.directional_shadow_max_distance = 50.0
	moon.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	moon.light_volumetric_fog_energy = 2.2
	moon.basis = Basis.looking_at(Vector3(-0.42, -0.5, -0.76).normalized(), Vector3.UP)
	add_child(moon)


func apply_quality(hq: bool) -> void:
	if env == null:
		return
	var gi_active := _forward_plus and GameState.gi
	env.volumetric_fog_enabled = _forward_plus and GameState.volume_mist
	if env.volumetric_fog_enabled and not _menu_background and not _fog_built:
		_fog_volumes()
	env.ssao_enabled = _forward_plus and hq
	env.ssil_enabled = _forward_plus and hq and not gi_active
	env.sdfgi_enabled = gi_active
	env.ssr_enabled = _forward_plus and GameState.reflections
	# Levnější cesta si zachová lehký studený opar v hloubce chodby.
	env.fog_enabled = not env.volumetric_fog_enabled
	env.fog_density = 0.007
	env.fog_light_color = Color(0.12, 0.17, 0.23)
	env.fog_light_energy = 0.34
	# vyhlazování a rozlišení 3D řídí PerfGovernor (při FSR 2 je MSAA vypnuté)
	PerfGovernor._applied_msaa = -1
	# s globálním osvětlením je umělé „okolní“ světlo nižší – tmu dělá skutečný odraz světla
	env.ambient_light_energy = (0.22 if gi_active else 0.38) * ambient_scale
	env.adjustment_brightness = GameState.brightness
	for p in _probes:
		p.visible = GameState.reflections
	get_tree().call_group("ceiling_lights", "apply_quality", GameState.local_shadows)


# ================================================================ zdi z mřížky
func _room_at(x: float, z: float) -> int:
	for i in _room_ids.size():
		var r: Array = ROOMS[_room_ids[i]]
		if x > r[0] and x < r[2] and z > r[1] and z < r[3]:
			return i
	return -1


func _wall_mat(room: int) -> Material:
	if room < 0:
		return Mats.outside_wall()
	match String(ROOMS[_room_ids[room]][5]):
		"green": return Mats.wall_green()
		"concrete": return Mats.pbr("concrete", 0.45, true, Color(0.85, 0.85, 0.85))
		"or": return Mats.pbr("wall_tiles", 1.6667, true, Color(1.0, 1.0, 0.94), 1.0, 0.8)
		"morgue": return Mats.pbr("wall_tiles", 1.6667, true, Color(0.95, 0.95, 0.88), 1.0, 0.8)
	return Mats.wall_cream()


func _has_rails(room: int) -> bool:
	return room >= 0 and bool(ROOMS[_room_ids[room]][6])


func _shell() -> void:
	_room_ids = ROOMS.keys()
	# podlahy a stropy
	for id: String in _room_ids:
		var r: Array = ROOMS[id]
		var fm: Material
		var surface := "lino"
		match String(r[4]):
			"tiles":
				fm = Mats.floor_tiles()
				surface = "tile"
			"tiles_white":
				fm = Mats.pbr("floor_tiles", 0.5, true, Color(1.05, 1.08, 1.08), 1.0, 0.8)
				surface = "tile"
			"concrete":
				fm = Mats.pbr("concrete", 0.4, true, Color(0.8, 0.8, 0.78))
				surface = "concrete"
			"wood":
				fm = Mats.pbr("wood", 0.8, true, Color(0.9, 0.85, 0.8))
				surface = "wood"
			_:
				fm = Mats.floor_lino()
		var f := Geo.solid_box(self, Vector3(r[2] - r[0], 0.1, r[3] - r[1]), Vector3((r[0] + r[2]) * 0.5, -0.05, (r[1] + r[3]) * 0.5), fm)
		f.get_child(0).set_meta("surface", surface)
		Geo.box(self, Vector3(r[2] - r[0] + 0.2, 0.2, r[3] - r[1] + 0.2), Vector3((r[0] + r[2]) * 0.5, H + 0.1, (r[1] + r[3]) * 0.5), Mats.ceiling()).add_to_group("ceiling")
	# mřížka
	var x0 := -3.5
	var z0 := -26.5
	var nx := int((34.5 - x0) / CELL)
	var nz := int((18.5 - z0) / CELL)
	var grid := []
	for i in nx:
		var col := []
		for j in nz:
			col.append(_room_at(x0 + (i + 0.5) * CELL, z0 + (j + 0.5) * CELL))
		grid.append(col)
	# zdi podél Z (svislé čáry x = konst.)
	for i in range(1, nx):
		var x := x0 + i * CELL
		var j := 0
		while j < nz:
			var a: int = grid[i - 1][j]
			var b: int = grid[i][j]
			if a == b:
				j += 1
				continue
			var j2 := j
			while j2 < nz and grid[i - 1][j2] == a and grid[i][j2] == b:
				j2 += 1
			_run("z", x, z0 + j * CELL, z0 + j2 * CELL, a, b)
			j = j2
	# zdi podél X (vodorovné čáry z = konst.)
	for j in range(1, nz):
		var z := z0 + j * CELL
		var i := 0
		while i < nx:
			var a: int = grid[i][j - 1]
			var b: int = grid[i][j]
			if a == b:
				i += 1
				continue
			var i2 := i
			while i2 < nx and grid[i2][j - 1] == a and grid[i2][j] == b:
				i2 += 1
			_run("x", z, x0 + i * CELL, x0 + i2 * CELL, a, b)
			i = i2
	# Jedna síť ze skutečně neprůhledných částí zdí. Otvory zůstávají průhledné
	# i po otevření dveří a výhled skrz okna nevyžaduje žádná pravidla pro místnosti.
	var shell_occluder := ArrayOccluder3D.new()
	shell_occluder.set_arrays(_wall_vertices, _wall_indices)
	var instance := OccluderInstance3D.new()
	instance.name = "StenyOkluze"
	instance.occluder = shell_occluder
	add_child(instance)
	get_viewport().use_occlusion_culling = true
	_doors()
	_fit_frames()


## Jeden souvislý úsek zdi na čáře `line` (axis "x": zeď podél X na z=line).
func _run(axis: String, line: float, from: float, to: float, neg: int, pos: int) -> void:
	var ops := []
	for o: Array in OPENINGS:
		if o[0] != axis:
			continue
		var oline: float = o[2] if axis == "x" else o[1]
		var oc: float = o[1] if axis == "x" else o[2]
		if absf(oline - line) < 0.01 and oc > from and oc < to:
			ops.append({"at": oc - from, "w": o[3], "bottom": o[4], "top": o[5]})
	var nr := []
	for n: Array in NO_RAIL:
		if n[0] == axis and absf(float(n[1]) - line) < 0.01:
			nr.append([float(n[2]) - from, float(n[3]) - from])
	var a := Vector2(from, line) if axis == "x" else Vector2(line, from)
	var b := Vector2(to, line) if axis == "x" else Vector2(line, to)
	wall(a, b, ops, [_wall_mat(neg), _wall_mat(pos)], [_has_rails(neg), _has_rails(pos)], nr)


func wall(a: Vector2, b: Vector2, openings: Array, mats: Array, rails: Array = [true, true], norail: Array = []) -> void:
	var along_x := is_equal_approx(a.y, b.y)
	var length := a.distance_to(b)
	var dir := (b - a) / length
	var ext := T * 0.5 - 0.002
	var ops := openings.duplicate()
	ops.sort_custom(func(p: Dictionary, q: Dictionary) -> bool: return p["at"] < q["at"])
	var cursor := -ext
	var rail_cursor := -ext
	var rail_ranges := []
	for o: Dictionary in ops:
		var s: float = o["at"] - o["w"] * 0.5
		var e: float = o["at"] + o["w"] * 0.5
		var bottom: float = o.get("bottom", 0.0)
		var top: float = o.get("top", 2.2)
		# u oken madlo končí kousek před parapetem (parapet je širší než otvor)
		var pad := 0.09 if bottom > 0.001 else 0.0
		if s > cursor + 0.001:
			_wall_piece(a, dir, along_x, cursor, s, 0.0, H, mats)
			rail_ranges.append([rail_cursor, s - pad])
		if bottom > 0.001:
			_wall_piece(a, dir, along_x, s, e, 0.0, bottom, mats)
			if bottom > 1.05:
				rail_ranges.append([s, e])
		if top < H - 0.001:
			_wall_piece(a, dir, along_x, s, e, top, H, mats)
		cursor = e
		rail_cursor = e + pad
		if bottom < 0.01:
			_door_frame(a, dir, along_x, s, e, top)
	if cursor < length + ext - 0.001:
		_wall_piece(a, dir, along_x, cursor, length + ext, 0.0, H, mats)
		rail_ranges.append([rail_cursor, length + ext])
	# madla (bez úseků za nábytkem)
	for rr: Array in rail_ranges:
		var pieces := [[float(rr[0]), float(rr[1])]]
		for n: Array in norail:
			var next := []
			for p: Array in pieces:
				if n[1] <= p[0] or n[0] >= p[1]:
					next.append(p)
				else:
					if n[0] > p[0]:
						next.append([p[0], n[0]])
					if n[1] < p[1]:
						next.append([n[1], p[1]])
			pieces = next
		for p: Array in pieces:
			if p[1] - p[0] < 0.15:
				continue
			_rail(a, dir, along_x, p[0], p[1], rails)


func _wall_piece(a: Vector2, dir: Vector2, along_x: bool, s: float, e: float, y0: float, y1: float, mats: Array) -> void:
	var l := e - s
	var mid := a + dir * ((s + e) * 0.5)
	var h := y1 - y0
	# O centimetr menší obrys uvnitř zdi chrání tenké hrany a rámy dveří.
	var inset := 0.01
	if e - s > 2.0 * inset and h > 2.0 * inset:
		var start := a + dir * (s + inset)
		var end := a + dir * (e - inset)
		var base := _wall_vertices.size()
		_wall_vertices.append_array(PackedVector3Array([
			Vector3(start.x, y0 + inset, start.y), Vector3(end.x, y0 + inset, end.y),
			Vector3(end.x, y1 - inset, end.y), Vector3(start.x, y1 - inset, start.y)]))
		for index: int in [0, 1, 2, 0, 2, 3, 2, 1, 0, 3, 2, 0]:
			_wall_indices.append(base + index)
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


func _rail(a: Vector2, dir: Vector2, along_x: bool, s: float, e: float, rails: Array) -> void:
	var l := e - s
	var mid := a + dir * ((s + e) * 0.5)
	for side in 2:
		if not rails[side]:
			continue
		var off := (-1.0 if side == 0 else 1.0) * (T * 0.5 + 0.025)
		var rs := Vector3(l, 0.11, 0.05) if along_x else Vector3(0.05, 0.11, l)
		var rp := Vector3(mid.x, 0.92, mid.y + off) if along_x else Vector3(mid.x + off, 0.92, mid.y)
		Geo.box(self, rs, rp, Mats.wood())


func _door_frame(a: Vector2, dir: Vector2, along_x: bool, s: float, e: float, top: float) -> void:
	var fm := Mats.metal_white()
	var d := T + 0.06
	var nodes: Array[Node] = []
	for edge in [s, e]:
		var p := a + dir * float(edge)
		var size := Vector3(0.07, top, d) if along_x else Vector3(d, top, 0.07)
		nodes.append(Geo.box(self, size, Vector3(p.x, top * 0.5, p.y), fm))
	var mid := a + dir * ((s + e) * 0.5)
	var ts := Vector3(e - s + 0.07, 0.08, d) if along_x else Vector3(d, 0.08, e - s + 0.07)
	nodes.append(Geo.box(self, ts, Vector3(mid.x, top + 0.04, mid.y), fm))
	_frames.append({"a": a, "dir": dir, "s": s, "e": e, "top": top, "nodes": nodes})


var _frames: Array[Dictionary] = []

## Zárubně s dveřmi se přestaví na míru křídlu: křídlo je uprostřed otvoru, kolem má 3 mm
## spáru a u jednosměrných dveří dosedá na polodrážku (doraz), takže skrz zavřené dveře
## není nikde vidět. Průchody bez dveří si ponechají obyčejné ostění.
func _fit_frames(fm:Material=Mats.metal_white()) -> void:
	var depth := T + 0.06
	for f: Dictionary in _frames:
		if f.get("fitted", false):
			continue
		var a: Vector2 = f.a
		var dir: Vector2 = f.dir
		var nrm := Vector2(-dir.y, dir.x)
		var s: float = f.s
		var e: float = f.e
		var leaves: Array[HingedDoor] = []
		var foreign := false
		for c: Node in find_children("*", "HingedDoor", true, false):
			var hd := c as HingedDoor
			if hd == null or not SLAB_OK(hd):
				continue
			var mid3: Vector3 = global_transform.affine_inverse() * (hd.global_transform * Vector3(hd.slab().x * 0.5, 0, 0))
			var rel := Vector2(mid3.x, mid3.z) - a
			if absf(rel.dot(nrm)) < 0.12 and rel.dot(dir) > s and rel.dot(dir) < e:
				if hd.get_parent() == self:
					leaves.append(hd)
				else:
					foreign = true
		if foreign:
			# a door fitted by another builder (public hall) brings its own lining
			f["fitted"] = true
			for n: Node in f.nodes:
				n.queue_free()
			continue
		if leaves.is_empty():
			continue
		f["fitted"] = true
		# span of the closed leaves along the wall, then centre them in the opening
		var u0 := INF
		var u1 := -INF
		var leaf_top := 0.0
		for hd in leaves:
			var p0 := Vector2(hd.position.x, hd.position.z) - a
			var p1v: Vector3 = hd.transform * Vector3(hd.slab().x, 0, 0)
			var p1 := Vector2(p1v.x, p1v.z) - a
			u0 = minf(u0, minf(p0.dot(dir), p1.dot(dir)))
			u1 = maxf(u1, maxf(p0.dot(dir), p1.dot(dir)))
			leaf_top = maxf(leaf_top, hd.slab().y)
		var shift := (s + e) * 0.5 - (u0 + u1) * 0.5
		if absf(shift) < 0.06:
			for hd in leaves:
				hd.position += Vector3(dir.x, 0, dir.y) * shift
			u0 += shift
			u1 += shift
		for n: Node in f.nodes:
			n.queue_free()
		var gap := 0.003
		var head_y := leaf_top + gap
		var top: float = maxf(f.top, head_y + 0.04)
		var along_x := absf(dir.x) > 0.5
		var box := func(u_from: float, u_to: float, y0: float, y1: float, z_from: float, z_to: float) -> void:
			var c2 := a + dir * ((u_from + u_to) * 0.5) + nrm * ((z_from + z_to) * 0.5)
			var size := Vector3(u_to - u_from, y1 - y0, z_to - z_from) if along_x else Vector3(z_to - z_from, y1 - y0, u_to - u_from)
			Geo.box(self, size, Vector3(c2.x, (y0 + y1) * 0.5, c2.y), fm)
		# jambs from the wall cut to the leaf edges, head from the leaf top to the wall above
		box.call(s - 0.035, u0 - gap, 0.0, top + 0.08, -depth * 0.5, depth * 0.5)
		box.call(u1 + gap, e + 0.035, 0.0, top + 0.08, -depth * 0.5, depth * 0.5)
		box.call(u0 - gap, u1 + gap, head_y, top + 0.08, -depth * 0.5, depth * 0.5)
		# stops on the side the leaves close against (single-swing doors only)
		for hd in leaves:
			if hd.swing_away:
				continue
			var swing_n: Vector3 = hd.transform.basis * Vector3(0, 0, -signf(hd.open_angle))
			var side := signf(Vector2(swing_n.x, swing_n.z).dot(nrm))   # +1: opens towards +nrm
			var z0 := -side * HingedDoor.HALF_THICK
			var z1 := z0 - side * 0.016
			var zf := minf(z0, z1)
			var zt := maxf(z0, z1)
			var p0 := (Vector2(hd.position.x, hd.position.z) - a).dot(dir)
			var p1v: Vector3 = hd.transform * Vector3(hd.slab().x, 0, 0)
			var p1 := (Vector2(p1v.x, p1v.z) - a).dot(dir)
			var lo := minf(p0, p1)
			var hi := maxf(p0, p1)
			# hinge knuckles sit on the turning axis, on the face the leaf opens to
			var axis: Vector3 = hd.transform * Vector3(-0.0015, 0, -HingedDoor.HALF_THICK * signf(hd.open_angle))
			for k in [0.13, 0.5, 0.87]:
				Geo.cyl(self, 0.0105, 0.105, axis + Vector3(0, hd.slab().y * k, 0), Mats.dark_metal(), Vector3.ZERO, 10)
			if lo - u0 < 0.01:
				box.call(lo - gap, lo + 0.014, 0.0, head_y, zf, zt)
			if u1 - hi < 0.01:
				box.call(hi - 0.014, hi + gap, 0.0, head_y, zf, zt)
			box.call(lo - gap, hi + gap, head_y - 0.014, head_y, zf, zt)


static func SLAB_OK(hd: HingedDoor) -> bool:
	return HingedDoor.SLAB.has(hd.model)


# ================================================================ dveře
func _door(dname: String, hinge: Vector3, base_rot: float, open_angle: float, locked: bool = false, key: String = "", msg: String = "Zamčeno.", model: String = "door_leaf", width: float = 1.1, height: float = 2.19) -> HingedDoor:
	var d := HingedDoor.new()
	d.name = "Door_" + dname
	d.position = hinge
	d.rotation_degrees.y = base_rot
	d.open_angle = open_angle
	d.locked = locked
	d.key_item = key
	d.locked_message = msg
	d.model = model
	d.width = width
	d.height = height
	add_child(d)
	doors[dname] = d
	return d


func _doors() -> void:
	# pant, základní natočení (křídlo míří do +X lokálně), úhel otevření
	_door("r104", Vector3(4.5, 0, -2.535), -90, -90)
	_door("nurse", Vector3(7.5, 0, -1.535), -90, 90, true, "key", "Sesterna je zamčená. Potřebuješ klíč.")
	_door("exam", Vector3(10.465, 0, -5.0), 0, 90, true, "", "Vyšetřovna je zamčená. Dveře mají číselný zámek.")
	_door("r103", Vector3(4.5, 0, -12.535), -90, -90)
	_door("staff", Vector3(4.5, 0, -22.035), -90, -90)
	_door("janitor", Vector3(7.5, 0, -15.035), -90, 90)
	_door("office", Vector3(7.5, 0, -22.035), -90, 90)
	_door("stairs", Vector3(5.465, 0, -26.0), 0, -90, true, "", "Zamčeno. Za dveřmi je slyšet jen kapání vody – schodiště je zatopené.")
	_door("records", Vector3(16.465, 0, 8.5), 0, 90)
	_door("tech", Vector3(30.465, 0, 8.5), 0, 90, true, "tech_key", "Technická místnost je zamčená. Na dveřích je štítek: klíč u správce.")
	_door("storage", Vector3(16.965, 0, 11.5), 0, -90)
	_door("morgue", Vector3(25.865, 0, 11.5), 0, -90, false, "", "", "door_leaf_wide", 1.295, 2.28)
	# operační sál – dvě nerezová křídla
	_door("or_l", Vector3(23.115, 0, 8.5), 0, 90, false, "", "", "or_door_leaf", 0.885, 2.28)
	_door("or_r", Vector3(24.885, 0, 8.5), 180, -90, false, "", "", "or_door_leaf", 0.885, 2.28)
	# oddělení B – dvoukřídlé dveře s řetězem
	# křídla 1.06 m od pantů v z 8.94 / 11.06 (kousek od zárubně) se potkají přesně uprostřed (z = 10)
	var l := _door("b_left", Vector3(14.0, 0, 8.965), -90, 90, true, "", "", "ward_door_leaf", 1.035, 2.38)
	var r := _door("b_right", Vector3(14.0, 0, 11.035), 90, -90, true, "", "", "ward_door_leaf", 1.035, 2.38)
	chained = [l, r]
	# řetěz kolem madel (madla 5,5 cm před plochou dveří, 12 cm od středu)
	chain_node = Props.spawn(self, "chain_lock", Vector3(13.92, 1.12, 10.0), -90, false)
	exit_door = ExitDoor.new()
	exit_door.position = Vector3(6.0, 0, 14.0)
	add_child(exit_door)
	# kódový zámek vyšetřovny (ze strany sesterny)
	keypad = KeypadLock.new()
	keypad.code = "0317"
	keypad.position = Vector3(11.9, 1.35, -4.89)
	add_child(keypad)
	keypad.door = doors["exam"]


# ================================================================ okna
func _windows() -> void:
	for o: Array in OPENINGS:
		if float(o[4]) <= 0.0:
			continue
		var along_x: bool = o[0] == "x"
		var c := Vector3(o[1], 0, o[2])
		# směr dovnitř: podle toho, na které straně je místnost
		var probe := 0.6
		var inward := 1.0
		if along_x:
			inward = 1.0 if _room_at(c.x, c.z + probe) >= 0 else -1.0
		else:
			inward = 1.0 if _room_at(c.x + probe, c.z) >= 0 else -1.0
		_window(c, along_x, o[3], o[4], o[5], inward)
	var sp := SpotLight3D.new()
	sp.light_color = Color(0.5, 0.6, 0.9)
	sp.light_energy = 1.4
	sp.spot_range = 9.0
	sp.spot_angle = 32.0
	sp.shadow_enabled = true
	sp.light_volumetric_fog_energy = 2.0
	add_child(sp)
	sp.position = Vector3(-5.0, 3.4, -12.0)
	sp.look_at(Vector3(0.0, 0.0, -11.0))


func _window(c: Vector3, along_x: bool, w: float, bottom: float, top: float, inward: float) -> void:
	var n := Node3D.new()
	add_child(n)
	n.position = c
	if not along_x:
		n.rotation_degrees.y = 90.0
	var dz := inward
	var fm := Mats.metal_white()
	var h := top - bottom
	var cy := (bottom + top) * 0.5
	# Continuous insulated reveal behind the stop. Bridge the masonry joint
	# above and below the frame without adding a coplanar face to the glass.
	for side in [-1.,1.]:
		Geo.box(n,Vector3(.024,h+.28,.066),Vector3(side*w*.5,cy,0),fm,Vector3.ZERO,false)
	Geo.box(n, Vector3(w, 0.06, 0.12), Vector3(0, bottom + 0.03, 0), fm)
	Geo.box(n, Vector3(w, 0.06, 0.12), Vector3(0, top - 0.03, 0), fm)
	Geo.box(n, Vector3(0.06, h, 0.12), Vector3(-w * 0.5 + 0.03, cy, 0), fm)
	Geo.box(n, Vector3(0.06, h, 0.12), Vector3(w * 0.5 - 0.03, cy, 0), fm)
	if w > 1.3:
		Geo.box(n, Vector3(0.05, h, 0.1), Vector3(0, cy, 0), fm)
	# Glass stops hands but still transmits light. Keep the existing movement
	# hulls and random placement inputs independent of the interaction mask.
	var pane := Geo.collider(n,Vector3(w,h,.024),Vector3(0,cy,0),Vector3.ZERO,2)
	pane.set_meta("sealed_pane",true)
	Geo.box(n, Vector3(w - 0.08, h - 0.08, 0.012), Vector3(0, cy, 0), Mats.glass(), Vector3.ZERO, false)
	Geo.box(n, Vector3(w + 0.1, 0.04, 0.22), Vector3(0, bottom - 0.015, dz * 0.1), Mats.metal_cream())
	if h > 1.0:
		var rng := RandomNumberGenerator.new()
		rng.seed = int(c.x * 13.0 + c.z * 7.0)
		var bz := dz * 0.15
		Geo.box(n, Vector3(w + 0.04, 0.06, 0.06), Vector3(0, top + 0.02, bz), fm)
		var slat_mat := Mats.solid(Color(0.68, 0.67, 0.6), 0.6)
		var y := top - 0.06
		var stop_y := bottom + h * rng.randf_range(0.25, 0.5)
		while y > stop_y:
			if rng.randf() < 0.1:
				y -= 0.05
				continue
			var roll := 0.0
			if rng.randf() < 0.08:
				roll = rng.randf_range(-12.0, 12.0)
			Geo.box(n, Vector3(w - 0.06, 0.004, 0.045), Vector3(0, y, bz), slat_mat, Vector3(50.0 * dz, 0, roll), true)
			y -= 0.05
		Geo.box(n, Vector3(w - 0.06, 0.03, 0.05), Vector3(0, y, bz), fm)
	window_positions.append(c + Vector3(0, cy, 0))


# ================================================================ světla
func _light(lname: String, pos: Vector3, group: String, broken := false, flicker := false, hanging := false, shadows := false) -> CeilingLight:
	var l := CeilingLight.new()
	l.name = lname
	l.broken = broken
	l.flicker = flicker
	l.hanging = hanging
	l.cast_shadows = shadows
	l.position = pos
	add_child(l)
	lights[lname] = l
	light_groups[group].append(lname)
	return l


func _lights() -> void:
	_light("lobby_a", Vector3(0.5, H, 7.5), "A")
	_light("lobby_b", Vector3(0.5, H, 11.5), "A", true)
	_light("lobby_c", Vector3(6.0, H, 7.0), "A", false, false, false, true)
	_light("lobby_d", Vector3(6.0, H, 11.5), "A", false, false, false, true)
	_light("lobby_e", Vector3(11.0, H, 10.5), "A", true, false, true)
	_light("lobby_f", Vector3(11.0, H, 6.0), "A")
	for i in 7:
		var z := 1.5 - i * 4.0
		_light("corrA_%d" % i, Vector3(6.0, H, z), "A", i == 5, i == 2, false, i % 3 == 0)
	_light("corrA_7", Vector3(6.0, H, -24.8), "A", false, true)
	_light("r104_a", Vector3(0.75, H, -4.5), "A", false, false, false, true)
	_light("r104_b", Vector3(0.75, H, 1.0), "A", true, false, true)
	_light("r103_a", Vector3(0.75, H, -9.5), "A", false, true)
	_light("r103_b", Vector3(0.75, H, -14.5), "A", true)
	_light("staff_a", Vector3(0.75, H, -21.5), "A", false, false, false, true)
	_light("nurse_a", Vector3(10.75, H, -2.0), "A", false, false, false, true)
	_light("nurse_b", Vector3(10.75, H, 2.0), "A")
	_light("exam_a", Vector3(10.75, H, -8.5), "A", false, true, false, true)
	_light("janitor_a", Vector3(9.0, H, -14.5), "A", true)
	_light("office_a", Vector3(10.75, H, -21.5), "A", false, false, false, true)
	for i in 5:
		_light("corrB_%d" % i, Vector3(16.0 + i * 4.0, H, 10.0), "B", false, i == 3, false, i % 2 == 0)
	_light("records_a", Vector3(17.0, H, 5.0), "B")
	_light("or_a", Vector3(22.0, H, 6.0), "B")
	_light("or_b", Vector3(26.0, H, 6.0), "B", true)
	_light("tech_a", Vector3(31.0, H, 5.0), "B", false, false, false, true)
	_light("storage_a", Vector3(17.5, H, 14.75), "B", true)
	_light("morgue_a", Vector3(24.5, H, 14.75), "B", false, true, false, true)
	_light("morgue_b", Vector3(30.5, H, 14.75), "B")


# ================================================================ pomocné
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


func _note(id: String, pos: Vector3, rot_y: float, title: String, text: String) -> NoteItem:
	var n := NoteItem.new()
	n.note_id = id
	n.title = title
	n.text = text
	n.position = pos
	n.rotation_degrees.y = rot_y
	add_child(n)
	notes[id] = n
	return n


func _pickup(id: String, model: String, pos: Vector3, rot_y: float = 0.0, scale_v: float = 1.0, tint: Color = Color(0, 0, 0, 0)) -> Pickup:
	var p := Pickup.new()
	p.item_id = id
	p.model = model
	p.model_scale = scale_v
	p.tag_color = tint
	p.position = pos
	p.rotation_degrees.y = rot_y
	add_child(p)
	pickups[id] = p
	return p


## Nemocniční dveřní tabulka; čelo směřuje do chodby.
func _room_plate(caption: String, wall_xz: Vector2, facing: float) -> void:
	const WIDTH := 0.32
	const HEIGHT := 0.115
	const TYPE_SIZE := 72
	if TranslationServer.get_locale().begins_with("en"):
		caption = {"POKOJ 104": "ROOM 104", "POKOJ 103": "ROOM 103", "SESTERNA": "NURSES’ STATION", "ÚDRŽBA": "MAINTENANCE", "DENNÍ MÍSTNOST": "DAY ROOM", "PRIMÁŘ": "CONSULTANT", "VYŠETŘOVNA": "EXAMINATION ROOM", "KARTOTÉKA": "MEDICAL RECORDS", "OPERAČNÍ SÁL": "THEATRE ANNEXE", "TECHNICKÁ MÍSTNOST": "PLANT ROOM", "SKLAD": "LINEN STORE", "PATOLOGIE": "PATHOLOGY"}.get(caption,caption)
	var holder := Geo.node(self, Vector3(wall_xz.x, 1.55, wall_xz.y), facing)
	holder.name = "RoomPlate_" + caption
	# Černě lakovaný ocelový držák přesahuje bílý smaltovaný plech po obvodu o 5 mm.
	var rim := Mats.solid(Color("#161616"), 0.53, 0.12)
	var enamel := Mats.solid(Color("#f1f1f1"), 0.64, 0.02)
	var steel := Mats.solid(Color("#717270"), 0.52, 0.72)
	Geo.box(holder, Vector3(WIDTH, HEIGHT, 0.009), Vector3.ZERO, rim)
	Geo.box(holder, Vector3(WIDTH - 0.010, HEIGHT - 0.010, 0.002), Vector3(0, 0, 0.0048), enamel)
	for side in [-1, 1]:
		Geo.cyl(holder, 0.0025, 0.0015, Vector3(side * 0.148, 0, 0.0062), steel, Vector3(90, 0, 0), 8)
	var pitch := Geo.fit_pixel(caption, TYPE_SIZE, WIDTH - 0.044, HEIGHT - 0.038, 0.00076)
	Geo.label(holder, caption, Vector3(0, 0, 0.0069), Vector3.ZERO, TYPE_SIZE, pitch, Color("#101010"))


# ================================================================ recepce
func _lobby() -> void:
	Props.spawn(self, "reception_counter", Vector3(11.2, 0, 8.0), 0)
	Props.spawn(self, "desk", Vector3(12.2, 0, 4.0 + WB + 0.37), 0)
	Props.spawn(self, "crt_monitor", Vector3(12.0, 0.75, 4.5), 0, false)
	Props.spawn(self, "office_chair", Vector3(12.2, 0, 5.55), 200)
	Props.spawn(self, "shelf_binders", Vector3(14.0 - WB - 0.19, 0, 6.6), -90)
	Props.spawn(self, "wall_clock", Vector3(11.0, 2.35, 4.11), 0, false)
	Geo.sign_plate(self, "RECEPTION" if TranslationServer.get_locale().begins_with("en") else "RECEPCE", Vector3(11.2, 2.5, 8.2), 0, 1.3, 0.2)
	_papers(Vector3(11.8, 0, 9.5), 5, 0.9, 11)
	_papers(Vector3(12.6, 0.772, 4.5), 3, 0.15, 3)
	Props.spawn(self, "chair_row", Vector3(-3.0 + WB + 0.31, 0, 9.0), 90)
	Props.spawn(self, "chair_row", Vector3(0.7, 0, 9.0), -90)
	Props.spawn(self, "table_low", Vector3(-0.9, 0, 9.0), 90)
	Props.spawn(self, "plant_dead", Vector3(-2.45, 0, 4.65), 0)
	Props.spawn(self, "plant_dead", Vector3(13.06, 0, 13.51), 70)
	Props.spawn(self, "trash_bin", Vector3(3.3, 0, 13.55), 0)
	Props.spawn(self, "wheelchair", Vector3(2.8, 0, 6.6), 140)
	Props.spawn(self, "cardboard_box", Vector3(8.6, 0, 4.6), 20)
	Props.spawn(self, "cardboard_box", Vector3(8.62, 0.37, 4.6), -5, true)
	Props.spawn(self, "radiator", Vector3(1.0, 0, 13.88), 180)
	Props.spawn(self, "radiator", Vector3(11.0, 0, 13.88), 180)
	Props.spawn(self, "radiator", Vector3(-2.88, 0, 11.5), 90)
	Props.spawn(self, "vending_machine", Vector3(-3.0 + WB + 0.42, 0, 13.3), 90)
	_papers(Vector3(-0.9, 0, 10.6), 4, 0.8, 21)
	lobby_chair = Props.spawn(self, "chair", Vector3(8.4, 0, 10.4), -35)
	chair_target = Transform3D(Basis.from_euler(Vector3(0, PI, 0)), Vector3(6.0, 0, 5.3))
	Props.spawn(self, "elevator", Vector3(13.883, 0, 12.6), -90, false)
	var el := MessageSpot.new().setup(Vector3(0.4, 2.4, 1.6), "Přivolat výtah", "Tlačítko nereaguje. Na dveřích je cedule: MIMO PROVOZ.", "flashlight_click")
	add_child(el)
	el.position = Vector3(13.85, 1.2, 12.6)
	Geo.label(self, "MIMO\nPROVOZ", Vector3(13.82, 1.35, 12.6), Vector3(0, -90, -6), 34, 0.0016, Color(0.6, 0.05, 0.04))
	# Continuous header bridges the two sidelights and the central entrance.
	Geo.box(self,Vector3(4.98,.047,.115),Vector3(6,2.536,13.81),Mats.metal_green())
	exit_sign_mat = Mats.emissive_unique(Color(0.15, 1.0, 0.4), 1.6)
	Geo.box(self, Vector3(0.13, 0.065, 0.045), Vector3(7.5, 2.55, 13.88), exit_sign_mat)
	exit_sign_light = Geo.omni(self, Vector3(7.5, 2.55, 13.5), Color(0.2, 1.0, 0.45), 0.35, 3.5)
	_poster(Vector3(1.4, 1.55, 4.11), 0, "poster_hands.png")
	_poster(Vector3(2.25, 1.5, 4.11), 0, "poster_quiet.png")
	_poster(Vector3(8.6, 1.55, 4.11), 0, "poster_hands.png", 0.4, 0.56)
	drip_positions.append(Vector3(4.0, 2.95, 6.2))


# ================================================================ chodba A
func _corridor_a() -> void:
	Props.spawn(self, "linen_cart", Vector3(4.5 + WB + 0.3, 0, 1.9), 90)
	Props.spawn(self, "bio_bin", Vector3(7.5 - WB - 0.16, 0, 2.7), -90)
	Props.spawn(self, "iv_stand", Vector3(7.05, 0, -3.3), 0)
	Props.spawn(self, "gurney", Vector3(7.5 - WB - 0.34, 0, -7.6), 0)
	Props.spawn(self, "chair", Vector3(4.5 + WB + 0.27, 0, -4.4), 90)
	Props.spawn(self, "wheelchair", Vector3(5.3, 0, -17.6), 35)
	Props.spawn(self, "ceiling_tile_fallen", Vector3(6.2, 0.022, -16.2), 0, false)
	Props.spawn(self, "wall_clock", Vector3(7.39, 2.35, -9.0), -90, false)
	Props.spawn(self, "trash_bin", Vector3(7.5 - WB - 0.19, 0, -19.6), 0)
	_room_plate("POKOJ 104", Vector2(4.606, -0.95), 90)
	_room_plate("SESTERNA", Vector2(7.394, -0.05), -90)
	_room_plate("POKOJ 103", Vector2(4.606, -10.95), 90)
	_room_plate("ÚDRŽBA", Vector2(7.394, -13.45), -90)
	_room_plate("DENNÍ MÍSTNOST", Vector2(4.606, -20.4), 90)
	_room_plate("PRIMÁŘ", Vector2(7.394, -20.45), -90)
	_poster(Vector3(4.61, 1.5, -8.6), 90, "poster_quiet.png", 0.42, 0.6)
	_papers(Vector3(6.0, 0, -5.5), 6, 1.0, 31)
	_papers(Vector3(5.8, 0, -18.5), 5, 0.9, 32)
	drip_positions.append(Vector3(5.5, 2.95, -4.6))
	drip_positions.append(Vector3(6.5, 2.95, -23.0))


# ================================================================ pokoje 103 a 104
func _bed_set(bx: float, bz: float, model: String, stand_dz: float, rot: float = 90.0) -> void:
	Props.spawn(self, model, Vector3(bx, 0, bz), rot)
	Props.spawn(self, "nightstand", Vector3(-3.0 + WB + 0.24, 0, bz + stand_dz), 90)


func _patient_rooms() -> void:
	var bx := -3.0 + WB + 1.06
	# --- pokoj 104
	_bed_set(bx, -5.3, "bed_lump", -0.8)
	_bed_set(bx, -1.6, "bed_bare", 1.0)
	_bed_set(bx, 2.2, "bed", 1.0)
	Props.spawn(self, "iv_stand", Vector3(-0.1, 0, -6.4), 0)
	Props.spawn(self, "chair", Vector3(-0.3, 0, -0.5), -70)
	Props.spawn(self, "chair", Vector3(1.6, 0.22, 2.4), 30, true, {}, Vector3(90, 0, 0))
	Props.spawn(self, "tv_wall", Vector3(4.4, 2.25, -4.6), -90, false)
	Props.spawn(self, "sink_mirror", Vector3(2.9, 0, 4.0 - 0.1), 180)
	Props.spawn(self, "locker_bank", Vector3(3.6, 0, -7.0 + WB + 0.25), 0)
	Props.spawn(self, "radiator", Vector3(-2.88, 0, -3.5), 90)
	Props.spawn(self, "wall_clock", Vector3(0.5, 2.35, 3.89), 180, false)
	Props.spawn(self, "trash_bin", Vector3(1.4, 0, 3.55), 0)
	Props.spawn(self, "crucifix", Vector3(-2.89, 1.95, -1.6), 90, false)
	var ns_top := Vector3(-3.0 + WB + 0.24, 0.75, -6.1)
	Props.spawn(self, "photo_frame", ns_top + Vector3(-0.1, 0.13, -0.12), 70, false, {}, Vector3(-12, 0, 0))
	Geo.cyl(self, 0.035, 0.1, ns_top + Vector3(0.1, 0.05, -0.12), Mats.clear_glass(), Vector3.ZERO, 12)
	Geo.cyl(self, 0.018, 0.06, ns_top + Vector3(0.05, 0.03, 0.15), Mats.solid(Color(0.55, 0.32, 0.1), 0.3), Vector3.ZERO, 10)
	_pickup("key", "key", ns_top + Vector3(0.0, 0.005, 0.0), 35, 1.4)
	nurse_bell = NurseBell.new()
	nurse_bell.position = Vector3(-2.89, 1.45, -4.85)
	nurse_bell.rotation_degrees.y = 90
	add_child(nurse_bell)
	_curtain(Vector3(-2.8, 0, -4.4), Vector3(-0.35, 0, -4.4), 0.0)
	_curtain(Vector3(-0.4, 0, -6.85), Vector3(-0.4, 0, -5.0), 1.0)
	_curtain(Vector3(-2.8, 0, 0.45), Vector3(-1.6, 0, 0.45), 2.0)
	_note("chart", Vector3(-1.55, 0.705, -1.4), 80, "Karta pacienta – pokoj 104",
		"Pacient: Josef Novák, 81 let\nPokoj 104, lůžko u okna\nPřijat 2. listopadu\n\nVýpis z uzavřeného spisu\n13. listopadu, 03:17\nPříčina uvedená v prvotním hlášení: selhání srdce.\n\nPoslední žádost pacienta, zapsaná při příjmu: „Až pro mě přijde dcera, dejte jí tu obálku.“\n\nTelefon pokoje sdílí hodiny s ústřednou.")
	_papers(Vector3(0.5, 0, -2.0), 4, 1.0, 41)
	drip_positions.append(Vector3(-0.2, 2.95, -6.4))
	# --- pokoj 103
	_bed_set(bx, -9.0, "bed", -1.0)
	_bed_set(bx, -15.2, "bed_bare", 1.0)
	Props.spawn(self, "iv_stand", Vector3(-0.45, 0, -9.9), 0)
	Props.spawn(self, "tv_wall", Vector3(4.4, 2.25, -9.5), -90, false)
	Props.spawn(self, "cardboard_box", Vector3(3.7, 0, -16.45), 10)
	Props.spawn(self, "crucifix", Vector3(-2.89, 1.95, -15.2), 90, false)
	Props.spawn(self, "radiator", Vector3(-2.88, 0, -12.0), 90)
	Props.spawn(self, "wall_clock", Vector3(0.5, 2.35, -7.1), 180, false)
	wheelchair103 = Props.spawn(self, "wheelchair", Vector3(2.6, 0, -15.8), -20)
	_curtain(Vector3(-2.8, 0, -12.9), Vector3(-1.2, 0, -12.9), 3.0)
	_note("diary103", Vector3(-2.59, 0.755, -14.2), 100, "Útržek z deníku pacienta (pokoj 103)",
		"12. listopadu\n\nPán odvedle si ode mě půjčil tužku. Prý celý život pouštěl lidi do práce a dneska si ještě vzpomíná, kdo kterou noc nepřišel.\n\n13. listopadu\n\nPo třetí zvonili. Na chodbě jsem slyšel jen jedny boty. Vozík na převoz má uražené kolečko, jeho rachot poznám i přes zavřené dveře. Ten jsem neslyšel.")
	_papers(Vector3(1.0, 0, -12.5), 4, 1.0, 42)


func _curtain(a: Vector3, b: Vector3, seed_v: float) -> void:
	var length := a.distance_to(b)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := int(length * 25.0)
	var top := 2.85
	var bottom := 0.35
	for i in segs:
		var x0 := float(i) / segs * length
		var x1 := float(i + 1) / segs * length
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
	var n := Node3D.new()
	add_child(n)
	n.position = a
	var d := b - a
	n.rotation.y = atan2(-d.z, d.x)
	var shades:=[Color("#92b6af"),Color("#acc5ba"),Color("#8faca6"),Color("#b5c3c4")]
	Geo.mesh(n, st.commit(), Mats.fabric_double(shades[int(seed_v)%4]), Vector3.ZERO)
	# Track runners suspend the gathered header. Preserve collision width.
	var count:=ceili(length/.185)
	for j in count:
		var x:float=(float(j)+.5)*length/count
		var depth:=sin(x*9.+seed_v)*.05+sin(x*3.1)*.03
		var joint:=Vector3(x,top-.009,depth)
		var pin:=Vector3(x,H-.10,0)
		var hook:=Geo.cyl(n,.0044,pin.distance_to(joint),pin.lerp(joint,.5),Mats.chrome(),Vector3.ZERO,8)
		hook.basis=Basis(Quaternion(Vector3.UP,joint.direction_to(pin)))
		Geo.box(n,Vector3(.028,.019,.028),pin,Mats.plastic(Color("#c5c4ad")))
		Geo.cyl(n,.013,.008,joint,Mats.chrome(),Vector3(90,0,0),10)
	for side in [0.,length]:
		Geo.box(n,Vector3(.034,.083,.045),Vector3(side,H-.04,0),Mats.metal_white())
	Geo.box(n, Vector3(length + 0.1, 0.03, 0.04), Vector3(length * 0.5, H - 0.08, 0), Mats.chrome())
	Geo.collider(n, Vector3(length, 2.4, 0.08), Vector3(length * 0.5, 1.6, 0))


# ================================================================ denní místnost
func _staff_room() -> void:
	Props.spawn(self, "sofa", Vector3(0.0, 0, -26.0 + WB + 0.41), 0)
	Props.spawn(self, "table_dining", Vector3(0.5, 0, -21.5), 0)
	Props.spawn(self, "chair", Vector3(0.5, 0, -20.6), 180)
	Props.spawn(self, "chair", Vector3(0.2, 0, -22.45), 10)
	Props.spawn(self, "kitchen_counter", Vector3(1.5, 0, -17.0 - WB - 0.31), 180)
	Props.spawn(self, "fridge", Vector3(3.4, 0, -17.0 - WB - 0.31), 180)
	Props.spawn(self, "vending_machine", Vector3(3.7, 0, -26.0 + WB + 0.42), 0)
	Props.spawn(self, "locker_bank", Vector3(-3.0 + WB + 0.25, 0, -24.4), 90)
	Props.spawn(self, "radiator", Vector3(-2.88, 0, -21.5), 90)
	Props.spawn(self, "wall_clock", Vector3(2.0, 2.35, -17.11), 180, false)
	_note("diary_nurse", Vector3(0.75, 0.762, -21.6), 20, "Deník sestry Evy Malé",
		"13. listopadu\n\nVe tři ráno jsem zkoušela nové spojení ze sálu. Slova jsem četla nahlas, dokud se mi ze strojovny neozval Pavel. Celé to nahrával dispečink.\n\nKdyž se mě pak ptali na podpis pod převozem, ukázali mi jen vrchní list. Kdo má ten druhý?\n\nKód do vyšetřovny jsme nastavili na čas posledního volání. Čtyři číslice.\n\nEva")
	_papers(Vector3(1.5, 0, -23.5), 3, 0.7, 51)


# ================================================================ sesterna
func _nurse_station() -> void:
	_room_plate("VYŠETŘOVNA", Vector2(11.96, -4.894), 0)
	Props.spawn(self, "desk", Vector3(10.2, 0, 4.0 - WB - 0.37), 180)
	Props.spawn(self, "crt_monitor", Vector3(10.0, 0.75, 3.48), 180, false)
	Props.spawn(self, "office_chair", Vector3(10.2, 0, 2.55), 15)
	Props.spawn(self, "locker_bank", Vector3(8.4, 0, -5.0 + WB + 0.25), 0)
	Props.spawn(self, "med_cabinet", Vector3(12.9, 0, -5.0 + WB + 0.21), 0)
	Props.spawn(self, "shelf_binders", Vector3(14.0 - WB - 0.19, 0, 0.5), -90)
	Props.spawn(self, "trash_bin", Vector3(8.05, 0, 3.45), 0)
	Props.spawn(self, "cardboard_box", Vector3(13.35, 0, -3.6), -20)
	Props.spawn(self, "chair", Vector3(9.2, 0.22, 0.2), 120, true, {}, Vector3(90, 0, 0))
	Props.spawn(self, "wall_clock", Vector3(7.61, 2.35, -3.0), 90, false)
	Props.spawn(self, "whiteboard", Vector3(7.61, 1.55, 1.9), 90, false)
	Props.spawn(self, "radiator", Vector3(13.88, 0, 2.5), -90)
	Geo.label(self, "NOVEMBER DUTY ROTA\nMon   E. Mala\nTue   J. Kriz\nWed   E. Mala\nThu   ???\n\nROOM 104 – CALL BELL AGAIN!\nBed 1 is empty…",
		Vector3(7.65, 1.58, 1.9), Vector3(0, 90, 0), 30, 0.0016, Color(0.1, 0.18, 0.55))
	fuse_box = FuseBox.new()
	fuse_box.position = Vector3(13.9, 1.45, -2.4)
	fuse_box.rotation_degrees.y = -90
	add_child(fuse_box)
	Geo.sign_plate(self, tr("FUSE BOX"), Vector3(13.88, 2.05, -2.4), -90, 0.5, 0.12, Color(0.85, 0.7, 0.1), Color(0.1, 0.1, 0.1), 48)
	_note("note", Vector3(10.75, 0.752, 3.3), 165, "Vzkaz pro noční službu",
		"Pro noční službu:\n\nRozvaděč u okna zase vyhodil pojistku.\nBez proudu nejdou otevřít ani vstupní dveře!\n\nNáhradní pojistky jsou ve VYŠETŘOVNĚ\n– plechová krabička na skříňce u zdi.\n\nKód na dveřích vyšetřovny je pořád stejný.\nČas, na který nikdo z nás nezapomene.\n(4 číslice, HHMM)\n\n– sestra E. M.")
	_papers(Vector3(10.0, 0, 0.5), 5, 1.2, 61)


# ================================================================ vyšetřovna
func _exam_room() -> void:
	Props.spawn(self, "exam_table", Vector3(12.0, 0, -9.3), 0)
	var pad:=Geo.node(self,Vector3(12,0,-9.3))
	# Bearing plates and shaft connect the original paper roll to the raised head.
	for side in [-1,1]:
		var x:float=side*.338
		Geo.box(pad,Vector3(.014,.24,.046),Vector3(x,.84,-.9),Mats.chrome(),Vector3.ZERO,false)
		Geo.cyl(pad,.021,.029,Vector3(x,.95,-.9),Mats.metal_cream(),Vector3(0,0,90),14)
		Geo.box(pad,Vector3(.056,.026,.29),Vector3(x*.947,.731,-.789),Mats.chrome(),Vector3.ZERO,false)
	Geo.box(pad,Vector3(.51,.003,.151),Vector3(0,.879,-.786),Mats.solid(Color("#dbd3bc"),.95),Vector3(49,0,0),false)
	Props.spawn(self, "exam_lamp", Vector3(13.1, 0, -10.9), -130)
	Props.spawn(self, "folding_screen", Vector3(9.7, 0, -10.85), 15)
	Props.spawn(self, "sideboard", Vector3(7.5 + WB + 0.26, 0, -8.0), 90)
	Props.spawn(self, "tin_box", Vector3(7.95, 0.91, -8.05), 90, false)
	Props.spawn(self, "med_cabinet", Vector3(9.0, 0, -12.0 + WB + 0.21), 0)
	Props.spawn(self, "instrument_trolley", Vector3(9.0, 0, -6.4), 20)
	Props.spawn(self, "scale_weight", Vector3(13.5, 0, -6.0), -90)
	Props.spawn(self, "bio_bin", Vector3(13.6, 0, -11.55), -45)
	Props.spawn(self, "radiator", Vector3(13.88, 0, -8.5), -90)
	Props.spawn(self, "wall_clock", Vector3(10.0, 2.35, -5.11), 180, false)
	var chart := Geo.node(self, Vector3(11.5, 1.5, -11.89))
	Geo.box(chart, Vector3(0.5, 0.75, 0.01), Vector3.ZERO, Mats.solid(Color(0.82, 0.8, 0.74), 0.8))
	var lines := ["E", "F  P", "T  O  Z", "L  P  E  D", "P  E  C  F  D", "E  D  F  C  Z  P", "F  E  L  O  P  Z  D"]
	var y := 0.28
	for i in lines.size():
		var fs := int(110 - i * 13)
		Geo.label(chart, lines[i], Vector3(0, y, 0.008), Vector3.ZERO, fs, 0.0011, Color(0.05, 0.05, 0.05))
		y -= 0.03 + fs * 0.0011 * 0.75
	_pickup("fuse", "fuse", Vector3(7.95, 0.945, -8.05), 90, 1.3)
	_papers(Vector3(11.0, 0, -7.5), 3, 0.8, 71)


# ================================================================ údržba a kancelář
func _janitor_office() -> void:
	# údržba (x 7.5..10.5, z -17..-12)
	Props.spawn(self, "janitor_shelf_tools", Vector3(10.5 - WB - 0.2, 0, -15.6), -90)
	Props.spawn(self, "janitor_shelf_note", Vector3(9.15, 0, -12.0 - WB - 0.2), 180)
	Props.spawn(self, "mop_bucket", Vector3(9.7, 0, -16.45), 30)
	Props.spawn(self, "cardboard_box", Vector3(8.15, 0, -16.5), 5)
	Props.spawn(self, "cardboard_box", Vector3(8.15, 0.37, -16.48), 20, true)
	_pickup("cutters", "bolt_cutters", Vector3(10.13, 0.556, -15.6), 0, 1.0)
	_note("janitor", Vector3(9.15, 0.988, -12.37), 180, "Lísteček na regálu",
		"Kleště beru s sebou na B,\nten řetěz na dveřích je stejně k ničemu.\n\nKlíč od technické místnosti\nnechávám na patologii u pitevního stolu,\ntam ho nikdo nehledá.\n\n– Pavel Král, údržba")
	# kancelář primáře (x 7.5..14, z -26..-17)
	Props.spawn(self, "desk", Vector3(11.5, 0, -26.0 + WB + 0.37), 0)
	Props.spawn(self, "office_chair", Vector3(11.5, 0, -24.55), 180)
	Props.spawn(self, "desk_lamp", Vector3(10.95, 0.75, -25.6), 30, false)
	Props.spawn(self, "photo_frame", Vector3(12.1, 0.88, -25.7), 200, false, {}, Vector3(-12, 0, 0))
	Props.spawn(self, "filing_cabinet", Vector3(7.5 + WB + 0.32, 0, -18.0), 90)
	Props.spawn(self, "filing_cabinet", Vector3(7.5 + WB + 0.32, 0, -18.55), 90)
	Props.spawn(self, "records_shelf", Vector3(13.2, 0, -26.0 + WB + 0.23), 0)
	Props.spawn(self, "plant_dead", Vector3(13.38, 0, -17.6), 0)
	Props.spawn(self, "radiator", Vector3(13.88, 0, -21.5), -90)
	Props.spawn(self, "wall_clock", Vector3(11.0, 2.35, -17.11), 180, false)
	# odpočinková část: pohovka, stolek, koberec, knihovna, krucifix
	Props.spawn(self, "sofa", Vector3(10.6, 0, -17.0 - WB - 0.42), 180)
	Props.spawn(self, "table_low", Vector3(10.6, 0, -18.75), 0)
	Geo.box(self, Vector3(2.6, 0.008, 1.7), Vector3(10.6, 0.004, -18.6), Mats.pbr("sheet", 0.8, true, Color(0.5, 0.16, 0.12), 0.95))
	Props.spawn(self, "shelf_binders", Vector3(7.5 + WB + 0.17, 0, -24.6), 90)
	Props.spawn(self, "crucifix", Vector3(10.6, 1.95, -17.1), 180, false)
	Props.spawn(self, "photo_frame", Vector3(12.0, 1.7, -17.1), 180, false)
	Props.spawn(self, "trash_bin", Vector3(10.42, 0, -25.55), 0)
	phone = PhoneProp.new()
	phone.position = Vector3(12.0, 0.752, -25.45)
	phone.rotation_degrees.y = 15
	add_child(phone)
	_note("report", Vector3(11.4, 0.752, -25.35), 5, "Interní zpráva primáře (DŮVĚRNÉ)",
		"Kancelář primáře\nEvidence průpisů\n\nBílé listy patří na recepci. Modré zůstávají tady, pod savákem na pravé straně stolu.\n\nPokud se originál a průpis liší, archivujte oba.\n\nOddělení B bude od 1. prosince uzavřeno. V. Havel")


# ================================================================ oddělení B
func _wing_b() -> void:
	_room_plate("KARTOTÉKA", Vector2(17.95, 8.606), 0)
	_room_plate("OPERAČNÍ SÁL", Vector2(25.28, 8.606), 0)
	_room_plate("TECHNICKÁ MÍSTNOST", Vector2(31.96, 8.606), 0)
	_room_plate("SKLAD", Vector2(18.47, 11.394), 180)
	_room_plate("PATOLOGIE", Vector2(27.54, 11.394), 180)
	Props.spawn(self, "linen_cart", Vector3(20.5, 0, 11.5 - WB - 0.34), 0)
	Props.spawn(self, "iv_stand", Vector3(27.4, 0, 9.0), 0)
	Props.spawn(self, "wheelchair", Vector3(28.8, 0.287, 10.5), 20, true, {}, Vector3(0, 0, 78))
	Props.spawn(self, "ceiling_tile_fallen", Vector3(22.5, 0.022, 9.6), 30, false)
	Props.spawn(self, "rubble", Vector3(33.0, 0, 10.0), 90)
	Props.spawn(self, "gurney", Vector3(19.4, 0, 8.5 + WB + 0.34), 90)
	var blocked := MessageSpot.new().setup(Vector3(0.6, 2.3, 1.8), "Prohlédnout", "Nouzový východ je zavalený sutí. Tudy ven nevede cesta.", "")
	add_child(blocked)
	blocked.position = Vector3(33.6, 1.15, 10.0)
	_papers(Vector3(24.0, 0, 10.0), 6, 1.2, 81)
	_papers(Vector3(30.0, 0, 9.8), 4, 1.0, 82)
	drip_positions.append(Vector3(27.0, 2.95, 10.4))
	# kartotéka (x 14..20, z 1.5..8.5)
	for x in [14.86, 16.08, 17.3, 18.52]:
		Props.spawn(self, "records_shelf", Vector3(x, 0, 1.5 + WB + 0.23), 0)
	Props.spawn(self, "records_shelf", Vector3(15.3, 0, 4.7), 180)
	Props.spawn(self, "records_shelf", Vector3(16.52, 0, 4.7), 180)
	Props.spawn(self, "filing_cabinet", Vector3(14.0 + WB + 0.32, 0, 7.0), 90)
	Props.spawn(self, "filing_cabinet", Vector3(14.0 + WB + 0.32, 0, 7.55), 90)
	Props.spawn(self, "desk", Vector3(18.9, 0, 8.5 - WB - 0.37), 180)
	Props.spawn(self, "desk_lamp", Vector3(19.3, 0.75, 7.95), 200, false)
	Props.spawn(self, "cardboard_box", Vector3(19.4, 0, 3.6), 15)
	_note("records", Vector3(18.6, 0.752, 7.75), 190, "Spis: Novák Josef, nar. 1931",
		"Lůžko 104, oddělení A.\n\nPůvodní závěr převzatý z příjmové knihy: srdeční selhání. Běžný archiv už další listy neobsahuje.\n\nTužkou na obalu: „Složky B mají vlastní číslování. Zásuvka sedmnáct má štítek otočený dozadu.“")
	_papers(Vector3(17.5, 0, 6.0), 7, 1.0, 83)
	# sklad (x 14..21, z 11.5..18)
	Props.spawn(self, "janitor_shelf", Vector3(14.0 + WB + 0.2, 0, 14.0), 90)
	Props.spawn(self, "records_shelf", Vector3(14.0 + WB + 0.23, 0, 16.2), 90)
	Props.spawn(self, "bed_bare", Vector3(19.4, 0, 15.6), 0)
	for i in 5:
		Props.spawn(self, "cardboard_box", Vector3(16.55 + (i % 3) * 0.62, floorf(i / 3.0) * 0.37, 17.55), (i * 7) % 11 - 5)
	Props.spawn(self, "wheelchair", Vector3(17.5, 0, 14.2), 200)
	Props.spawn(self, "iv_stand", Vector3(20.55, 0, 12.1), 0)
	Props.spawn(self, "linen_cart", Vector3(20.45, 0, 17.4), 90)
	Props.spawn(self, "folding_screen", Vector3(15.1, 0, 12.3), 30)
	Geo.box(self, Vector3(0.15, 1.9, 0.9), Vector3(20.71, 0.95, 14.0), Mats.mattress(), Vector3(0, 0, -6))


# ================================================================ operační sál
func _or_room() -> void:
	Props.spawn(self, "or_table", Vector3(24.0, 0, 3.2), 0)
	surgical_lamp = Props.spawn(self, "surgical_lamp", Vector3(23.45, H, 3.2), 0, false, {"lamp_glass": SurgicalLampFx.glass_mat()})
	Props.spawn(self, "anesthesia_machine", Vector3(22.5, 0, 1.0), 45)
	Props.spawn(self, "mayo_stand", Vector3(25.5, 0, 4.4), -90)
	Props.spawn(self, "instrument_trolley", Vector3(25.7, 0, 1.4), -15)
	Props.spawn(self, "med_cabinet", Vector3(20.0 + WB + 0.21, 0, 5.0), 90)
	Props.spawn(self, "med_cabinet", Vector3(20.0 + WB + 0.21, 0, 6.2), 90)
	Props.spawn(self, "sink_mirror", Vector3(27.9, 0, 6.6), -90)
	Props.spawn(self, "iv_stand", Vector3(25.6, 0, -0.2), 0)
	Props.spawn(self, "bio_bin", Vector3(27.55, 0, -0.55), -45)
	Props.spawn(self, "wall_clock", Vector3(24.0, 2.35, -0.89), 0, false)
	_papers(Vector3(24.5, 0, 5.5), 5, 1.2, 91)
	Geo.decal(self, "decal_grime.png", Vector3(24.0, 0, 4.5), Vector3(3.0, 0.4, 3.0), Vector3(0, 40, 0), Color(0.6, 0.2, 0.15, 0.7))


# ================================================================ márnice
func _morgue() -> void:
	var fz := 18.0 - WB - 0.82
	Props.spawn(self, "morgue_fridge", Vector3(28.8, 0, fz), 180)
	morgue_drawer = Props.spawn(self, "morgue_drawer", Vector3(28.8, 0.38, fz), 180, false)
	Props.spawn(self, "autopsy_table", Vector3(25.0, 0, 15.2), 90)
	body_upper = Props.spawn(self, "body_covered_upper", Vector3(25.0, 0.892, 15.2), 90, false)
	Props.spawn(self, "body_covered_lower", Vector3(25.0, 0.892, 15.2), 90, false)
	Props.spawn(self, "instrument_trolley", Vector3(25.4, 0, 13.2), 10)
	Props.spawn(self, "gurney", Vector3(33.0, 0, 14.6), 0)
	Props.spawn(self, "sink_mirror", Vector3(21.1, 0, 15.0), 90)
	Props.spawn(self, "bio_bin", Vector3(21.6, 0, 17.5), 20)
	Props.spawn(self, "scale_weight", Vector3(33.5, 0, 12.3), -90)
	Props.spawn(self, "wall_clock", Vector3(27.5, 2.35, 11.61), 0, false)
	_pickup("tech_key", "key", Vector3(25.4, 0.935, 13.25), 120, 1.4, Color(0.1, 0.25, 0.7))
	Geo.decal(self, "decal_puddle.png", Vector3(25.0, 0, 15.2), Vector3(2.5, 0.3, 1.6), Vector3(0, 90, 0), Color(0.45, 0.25, 0.2, 0.9))


# ================================================================ technická místnost
func _tech_room() -> void:
	generator = GeneratorProp.new()
	generator.position = Vector3(31.0, 0, 4.4)
	add_child(generator)
	Props.spawn(self, "janitor_shelf", Vector3(34.0 - WB - 0.2, 0, 6.8), -90)
	Props.spawn(self, "fuse_box_body", Vector3(28.1, 1.45, 5.3), 90, false)
	Props.spawn(self, "cardboard_box", Vector3(28.6, 0, 2.6), 10)
	Props.spawn(self, "electric_panel", Vector3(30.0, 0, 2.0 + WB - 0.05), 0)
	Props.spawn(self, "workbench", Vector3(28.0 + WB + 0.36, 0, 7.3), 90)
	Props.spawn(self, "oil_drum", Vector3(33.4, 0, 2.6), 0)
	Props.spawn(self, "oil_drum_blue", Vector3(32.62, 0, 2.55), 0)
	Props.spawn(self, "oil_drum", Vector3(33.4, 0, 3.36), 0)
	# ventil na svislém potrubí
	Geo.torus(self, 0.09, 0.12, Vector3(29.16, 1.3, 2.25), Mats.solid(Color(0.55, 0.06, 0.05), 0.5, 0.3), Vector3(0, 0, 90))
	Geo.cyl(self, 0.015, 0.14, Vector3(29.1, 1.3, 2.25), Mats.chrome(), Vector3(0, 0, 90), 8)
	for z in [2.3, 3.5]:
		Geo.cyl(self, 0.06, 6.0, Vector3(31.0, 2.75, z), Mats.dark_metal(), Vector3(0, 0, 90))
	Geo.cyl(self, 0.04, 2.6, Vector3(29.0, 1.4, 2.25), Mats.dark_metal())


# ================================================================ venku
func _outside() -> void:
	var ground := Mats.pbr("concrete", 0.3, true, Color(0.6, 0.6, 0.62))
	Geo.solid_box(self, Vector3(60, 0.2, 30), Vector3(10.0, -0.12, 29.0), ground)
	Geo.solid_box(self, Vector3(6.0, 0.12, 2.0), Vector3(6.0, -0.06, 15.0), Mats.concrete())
	Geo.box(self, Vector3(17.4, 1.0, 0.3), Vector3(5.5, H + 0.5, 14.0), Mats.outside_wall())
	Geo.label(self, "NEMOCNICE SV. ANNY", Vector3(6.0, H + 0.5, 14.16), Vector3.ZERO, 120, 0.0035, Color(0.75, 0.75, 0.72))
	Geo.box(self, Vector3(4.0, 0.12, 2.2), Vector3(6.0, 2.95, 15.1), Mats.outside_wall())
	Geo.cyl(self, 0.06, 4.2, Vector3(10.5, 2.1, 19.0), Mats.dark_metal())
	Geo.box(self, Vector3(0.7, 0.08, 0.2), Vector3(10.2, 4.2, 19.0), Mats.dark_metal())
	var sl := Geo.omni(self, Vector3(9.95, 4.0, 19.0), Color(1.0, 0.62, 0.3), 0.9, 11.0, true)
	sl.name = "StreetLamp"
	for x in [2.0, 4.0, 8.0, 10.0]:
		Geo.cyl(self, 0.09, 0.8, Vector3(x, 0.4, 16.5), Mats.solid(Color(0.4, 0.4, 0.38), 0.8))
	Geo.box(self, Vector3(60, 3.0, 0.4), Vector3(10.0, 1.5, 40.0), Mats.outside_wall())
	_stairwell()


## Zatopené schodiště za zamčenými dveřmi na konci chodby A. Skrz průhled ve křídle je vidět
## podesta, první stupně mizející pod černou vodou a zábradlí – ne déšť venku.
func _stairwell() -> void:
	var conc := Mats.pbr("concrete", 0.45, true, Color(0.62, 0.62, 0.6))
	var x0 := 4.5
	var x1 := 7.5
	var z_back := -30.0
	var low := -1.7
	# shell: two side walls, the far wall, floor slab under the landing, roof slab
	for x in [x0, x1]:
		Geo.box(self, Vector3(T, H - low, -26.0 - z_back), Vector3(x, (H + low) * 0.5, (-26.0 + z_back) * 0.5), conc)
	Geo.box(self, Vector3(x1 - x0 + T, H - low, T), Vector3((x0 + x1) * 0.5, (H + low) * 0.5, z_back), conc)
	Geo.box(self, Vector3(x1 - x0, 0.2, 1.3), Vector3((x0 + x1) * 0.5, -0.1, -26.75), conc)
	Geo.box(self, Vector3(x1 - x0 + T, 0.2, -26.0 - z_back), Vector3((x0 + x1) * 0.5, H + 0.1, (-26.0 + z_back) * 0.5), conc)
	Geo.box(self, Vector3(x1 - x0, 0.1, -27.4 - z_back), Vector3((x0 + x1) * 0.5, low, (-27.4 + z_back) * 0.5), conc)
	# flight going down away from the door
	for i in 9:
		var top := -0.17 * (i + 1)
		var z := -27.4 - 0.28 * i
		Geo.box(self, Vector3(1.4, top - low, 0.28), Vector3(6.6, (top + low) * 0.5, z - 0.14), conc)
	# steel handrail on the open side of the flight
	var rail := Mats.dark_metal()
	for i in 4:
		var z := -27.45 - 0.7 * i
		var step_top := -0.17 * (floori((-27.4 - z) / 0.28) + 1)
		Geo.cyl(self, 0.02, 0.95, Vector3(5.92, step_top + 0.475, z), rail)
	var a := Vector3(5.92, 0.9 - 0.17, -27.4)
	var b := Vector3(5.92, 0.9 - 0.17 * 9, -27.4 - 0.28 * 9)
	var mid := (a + b) * 0.5
	var rail_len := a.distance_to(b)
	Geo.cyl(self, 0.025, rail_len, mid, rail, Vector3(rad_to_deg(atan2(a.z - b.z, a.y - b.y)), 0, 0))
	# the flood: still, black, reflecting the flashlight
	Geo.box(self, Vector3(x1 - x0 - T, 0.02, -27.55 - z_back - T * 0.5), Vector3((x0 + x1) * 0.5, -0.62, (-27.55 + z_back + T * 0.5) * 0.5), Mats.solid(Color(0.015, 0.02, 0.022), 0.04, 0.0))
	Geo.decal(self, "decal_puddle.png", Vector3(6.0, 0.0, -26.7), Vector3(1.6, 0.3, 1.0), Vector3.ZERO)


func _decals() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var floor_spots := [Vector3(2, 0, 8), Vector3(9, 0, 12), Vector3(5.5, 0, 0), Vector3(6.5, 0, -8), Vector3(0, 0, -3), Vector3(11, 0, 0),
		Vector3(11, 0, -8), Vector3(-1, 0, 12.5), Vector3(13, 0, 5), Vector3(6, 0, 9.5), Vector3(6, 0, -14), Vector3(5.5, 0, -22),
		Vector3(0, 0, -12), Vector3(1, 0, -20), Vector3(10.5, 0, -21), Vector3(18, 0, 10), Vector3(26, 0, 10), Vector3(31, 0, 10.5),
		Vector3(17, 0, 4), Vector3(23, 0, 2), Vector3(29, 0, 14), Vector3(31, 0, 5), Vector3(18, 0, 15)]
	for p: Vector3 in floor_spots:
		var s := rng.randf_range(1.5, 3.0)
		Geo.decal(self, "decal_grime.png", p, Vector3(s, 0.4, s), Vector3(0, rng.randf_range(0, 360), 0), Color(1, 1, 1, 0.85))
	for p: Vector3 in drip_positions:
		Geo.decal(self, "decal_puddle.png", Vector3(p.x, 0.0, p.z), Vector3(1.2, 0.3, 1.0), Vector3(0, rng.randf_range(0, 360), 0))
	Geo.wall_decal(self, "decal_leak.png", Vector3(4.4, 2.1, 6.0), Vector3(0, 0, 1), 1.0, 1.8)
	Geo.wall_decal(self, "decal_leak.png", Vector3(-2.9, 2.0, -2.5), Vector3(1, 0, 0), 1.2, 2.0)
	Geo.wall_decal(self, "decal_leak.png", Vector3(7.4, 2.0, -9.5), Vector3(-1, 0, 0), 0.9, 2.0)
	Geo.wall_decal(self, "decal_leak.png", Vector3(13.9, 2.0, -0.5), Vector3(-1, 0, 0), 1.0, 1.6)
	Geo.wall_decal(self, "decal_leak.png", Vector3(9.0, 2.0, 13.9), Vector3(0, 0, -1), 1.4, 1.8)
	Geo.wall_decal(self, "decal_leak.png", Vector3(4.6, 2.0, -19.0), Vector3(1, 0, 0), 1.4, 2.0)
	Geo.wall_decal(self, "decal_leak.png", Vector3(22.0, 2.0, 8.6), Vector3(0, 0, 1), 1.2, 2.0)
	Geo.wall_decal(self, "decal_leak.png", Vector3(30.0, 2.0, 11.4), Vector3(0, 0, -1), 1.6, 2.0)
	Geo.wall_decal(self, "decal_grime.png", Vector3(4.6, 1.0, -5.0), Vector3(1, 0, 0), 1.5, 1.2)
	Geo.wall_decal(self, "decal_grime.png", Vector3(-2.9, 1.0, 8.0), Vector3(1, 0, 0), 2.0, 1.5)
	Geo.wall_decal(self, "decal_grime.png", Vector3(20.1, 1.2, 2.0), Vector3(1, 0, 0), 2.0, 1.8)
	Geo.decal(self, "decal_footprints.png", Vector3(6.6, 0, -1.0), Vector3(0.7, 0.3, 1.6), Vector3(0, 70, 0), Color(1, 1, 1, 0.8))
	Geo.decal(self, "decal_footprints.png", Vector3(5.7, 0, 1.8), Vector3(0.7, 0.3, 1.6), Vector3(0, 15, 0), Color(1, 1, 1, 0.7))
	Geo.decal(self, "decal_footprints.png", Vector3(25.5, 0, 10.6), Vector3(0.7, 0.3, 1.6), Vector3(0, 180, 0), Color(1, 1, 1, 0.8))


var _probes: Array[ReflectionProbe] = []
var _flashing := false


## Blesk za okny: měsíční světlo několikrát prudce zesílí a zbělá, okny dopadnou ostré stíny
## rámů a žaluzií, pak (podle vzdálenosti bouřky) zahřmí.
func lightning_flash(strength: float = 1.0) -> void:
	if _flashing or moon == null or not is_inside_tree():
		return
	_flashing = true
	var base_e := moon.light_energy
	var base_c := moon.light_color
	var base_fog := moon.light_volumetric_fog_energy
	var base_amb := env.ambient_light_energy
	moon.light_color = Color(0.82, 0.88, 1.0)
	var pulses := randi_range(2, 4)
	for i in pulses:
		var k := strength * randf_range(0.6, 1.0) * (1.0 if i == 0 else 0.75)
		moon.light_energy = base_e + 9.0 * k
		moon.light_volumetric_fog_energy = base_fog + 4.0 * k
		env.ambient_light_energy = base_amb + 0.35 * k
		await get_tree().create_timer(randf_range(0.04, 0.09)).timeout
		moon.light_energy = base_e + 1.2 * k
		env.ambient_light_energy = base_amb + 0.05 * k
		await get_tree().create_timer(randf_range(0.05, 0.16)).timeout
	var tw := create_tween().set_parallel()
	tw.tween_property(moon, "light_energy", base_e, 0.5)
	tw.tween_property(moon, "light_volumetric_fog_energy", base_fog, 0.5)
	tw.tween_property(moon, "light_color", base_c, 0.5)
	tw.tween_property(env, "ambient_light_energy", base_amb, 0.5)
	await tw.finished
	_flashing = false
	# hrom dorazí se zpožděním (zvuk je pomalejší než světlo)
	await get_tree().create_timer(randf_range(0.4, 2.6) / strength).timeout
	var n := 1 if strength > 0.85 else randi_range(2, 3)
	GameState.play_2d("thunder_%d" % n, linear_to_db(clampf(strength, 0.3, 1.0)) - 4.0, randf_range(0.9, 1.05), "Ambient")


## Odrazové sondy – každá místnost si jednou „vyfotí“ své okolí pro odrazy v kovu a dlaždicích.
func _reflection_probes() -> void:
	var room_ids := ["lobby", "corrA"] if _menu_background else ROOMS.keys()
	for id: String in room_ids:
		var r: Array = ROOMS[id]
		var rp := ReflectionProbe.new()
		rp.size = Vector3(r[2] - r[0], H, r[3] - r[1])
		rp.position = Vector3((r[0] + r[2]) * 0.5, H * 0.5, (r[1] + r[3]) * 0.5)
		rp.origin_offset = Vector3(0, -H * 0.5 + 1.5, 0)
		rp.box_projection = true
		rp.interior = true
		rp.ambient_mode = ReflectionProbe.AMBIENT_DISABLED
		rp.update_mode = ReflectionProbe.UPDATE_ONCE
		rp.intensity = 0.7
		rp.max_distance = 30.0
		rp.visible = GameState.reflections
		add_child(rp)
		_probes.append(rp)


## Přízemní mlha – v márnici chlad od chladicích boxů, na zavalené chodbě prach.
func _fog_volumes() -> void:
	_fog_built = true
	# Všechny místnosti používají stejnou jemnou strukturu mlhy.
	var noise := NoiseTexture3D.new()
	var field := FastNoiseLite.new()
	field.frequency = 0.08
	noise.noise = field
	noise.width = 64
	noise.height = 32
	noise.depth = 64
	noise.seamless = true
	for f: Array in [["morgue", 0.05, 0.55, Color(0.75, 0.82, 0.9)], ["corrB", 0.03, 0.5, Color(0.8, 0.78, 0.72)], ["tech", 0.025, 0.9, Color(0.7, 0.68, 0.62)], ["storage", 0.03, 0.7, Color(0.78, 0.76, 0.7)]]:
		var r: Array = ROOMS[f[0]]
		var fv := FogVolume.new()
		fv.size = Vector3(r[2] - r[0], f[2] * 2.0, r[3] - r[1])
		fv.position = Vector3((r[0] + r[2]) * 0.5, 0.0, (r[1] + r[3]) * 0.5)
		fv.shape = RenderingServer.FOG_VOLUME_SHAPE_ELLIPSOID
		var m := FogMaterial.new()
		m.density = f[1]
		m.albedo = f[3]
		m.edge_fade = 0.6
		m.density_texture = noise
		fv.material = m
		add_child(fv)


func _details() -> void:
	var d := LevelDetails.new(self)
	d.run(["lobby", "corrA"] if _menu_background else ROOMS.keys())
	print("Detaily: vloženo %d, přeskočeno (nevešlo se) %d" % [d.placed, d.skipped])


func _zones() -> void:
	for id: String in ROOMS:
		var r: Array = ROOMS[id]
		var z := TriggerZone.new().setup(Vector3(r[2] - r[0] - 0.2, 2.5, r[3] - r[1] - 0.2))
		z.name = "Zone_" + id
		z.position = Vector3((r[0] + r[2]) * 0.5, 1.25, (r[1] + r[3]) * 0.5)
		add_child(z)
		zones[id] = z
	var extra := {
		"lobby_inner": [Vector3(17, 2.5, 6.8), Vector3(5.5, 1.25, 7.4)],
		"corrA_north": [Vector3(3, 2.5, 12), Vector3(6.0, 1.25, -14.0)],
		"corrB_east": [Vector3(6, 2.5, 3), Vector3(30.0, 1.25, 10.0)],
		"exit": [Vector3(3.0, 2.5, 2.0), Vector3(6.0, 1.25, 15.6)],
	}
	for zname: String in extra:
		var z := TriggerZone.new().setup(extra[zname][0])
		z.name = "Zone_" + zname
		z.position = extra[zname][1]
		add_child(z)
		zones[zname] = z


## Název místnosti, ve které je bod (pro ladění a nápovědy).
func room_name_at(p: Vector3) -> String:
	for id: String in ROOMS:
		var r: Array = ROOMS[id]
		if p.x > r[0] and p.x < r[2] and p.z > r[1] and p.z < r[3]:
			return String(r[7])
	return ""
