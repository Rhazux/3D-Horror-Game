class_name LevelDetails
extends RefCounted
## Drobné detaily, které dělají z místností skutečnou nemocnici: zásuvky, vypínače,
## hasicí přístroje, dávkovače dezinfekce, nouzová světla, nástěnky, větrací mřížky,
## hlásiče kouře, sprinklery, praskliny, plíseň, zatečené skvrny, šmouhy, suť a střepy.
##
## Každý předmět se před vložením změří (osa zarovnaný kvádr) a porovná se se vším, co
## už v místnosti je (nábytek, cedulky, rámy dveří, okna, madla, světla). Když by se
## čímkoli prolnul, nevloží se. Výsledek kontroluje i tests/clip_audit.py.

const H := HospitalLevel.H
const FACE := HospitalLevel.T * 0.5   # vzdálenost povrchu zdi od osy zdi
const MARGIN := 0.006

var level: HospitalLevel
# Dvoumetrové buňky na podlaze omezí test na nejbližší vybavení. Přesný test je stále 3D.
const GRID_CELL := 2.0
var occupied := {}
var rng := RandomNumberGenerator.new()
var placed := 0
var skipped := 0


func _init(l: HospitalLevel) -> void:
	level = l
	rng.seed = 2026


var glows := 0
## Volitelně jiné místnosti a otvory (samostatné případy staví mapu z mřížky).
var rooms_override: Dictionary = {}
var openings_override: Array = []
var corridors: Array = ["corrA", "corrB", "lobby"]
## Výzdoba zdí podle role místnosti spisu: [model, výška středu, šířka, výška, hloubka, počet].
var role_decor := {}
const DECOR := {
	"V": [["tv_wall", 2.15, 0.6, 0.49, 0.64, 1], ["wall_clock", 2.1, 0.34, 0.34, 0.06, 1], ["cork_board", 1.55, 1.0, 0.7, 0.04, 1], ["photo_frame", 1.6, 0.2, 0.26, 0.03, 2]],
	"R": [["wall_clock", 2.1, 0.34, 0.34, 0.06, 1], ["cork_board", 1.55, 1.0, 0.7, 0.04, 2], ["whiteboard", 1.45, 1.4, 0.95, 0.07, 1], ["photo_frame", 1.6, 0.2, 0.26, 0.03, 2]],
	"O": [["photo_frame", 1.6, 0.2, 0.26, 0.03, 3], ["wall_clock", 2.1, 0.34, 0.34, 0.06, 1], ["cork_board", 1.55, 1.0, 0.7, 0.04, 1]],
	"S": [["whiteboard", 1.45, 1.4, 0.95, 0.07, 1], ["cork_board", 1.55, 1.0, 0.7, 0.04, 2], ["wall_clock", 2.1, 0.34, 0.34, 0.06, 1], ["photo_frame", 1.6, 0.2, 0.26, 0.03, 3], ["crucifix", 1.9, 0.17, 0.3, 0.02, 1]],
	"L": [["whiteboard", 1.45, 1.4, 0.95, 0.07, 1], ["wall_clock", 2.1, 0.34, 0.34, 0.06, 1], ["cork_board", 1.55, 1.0, 0.7, 0.04, 1]],
	"A": [["cork_board", 1.55, 1.0, 0.7, 0.04, 1], ["wall_clock", 2.1, 0.34, 0.34, 0.06, 1], ["photo_frame", 1.6, 0.2, 0.26, 0.03, 2]],
	"T": [["cork_board", 1.55, 1.0, 0.7, 0.04, 1], ["wall_clock", 2.1, 0.34, 0.34, 0.06, 1]],
	"X": [["whiteboard", 1.45, 1.4, 0.95, 0.07, 1], ["wall_clock", 2.1, 0.34, 0.34, 0.06, 1], ["photo_frame", 1.6, 0.2, 0.26, 0.03, 4], ["crucifix", 1.9, 0.17, 0.3, 0.02, 1]],
}


func run(room_ids: Array) -> void:
	_collect(level)
	for id: String in room_ids:
		var r: Array = rooms_override[id] if not rooms_override.is_empty() else HospitalLevel.ROOMS[id]
		var corridor: bool = id in corridors
		for side in _sides(r):
			_wall_side(id, side, corridor)
		if not rooms_override.is_empty() and DECOR.has(id):
			_room_decor(id, r)
		_notice(id,_sides(r))
		_ceiling(id, r, corridor)
	# These coordinates belong to the historical hospital. Other addresses place their own clutter.
	if rooms_override.is_empty():
		_floor_clutter()


# ------------------------------------------------------------------ obsazený prostor
func _collect(n: Node) -> void:
	for c in n.get_children():
		if c is VisualInstance3D and (c as Node3D).is_visible_in_tree() and not (c is Decal) and not (c is Light3D):
			var a := (c as VisualInstance3D).get_aabb()
			var g: AABB = (c as Node3D).global_transform * a
			var big := 0
			for k in 3:
				if g.size[k] > 1.6:
					big += 1
			# zdi, podlahy a stropy (přímé díly úrovně se 2 velkými rozměry) se neberou – na ně se věci věší
			var structural := c.get_parent() == level and big >= 2
			if not structural and g.size.length() > 0.001:
				_reserve(g)
		_collect(c)


func _free(box: AABB) -> bool:
	var b := box.grow(-MARGIN)
	var first := _cell(b.position)
	var last := _cell(b.end)
	for x in range(first.x, last.x + 1):
		for z in range(first.y, last.y + 1):
			for other: AABB in occupied.get(Vector2i(x, z), []):
				if other.intersects(b):
					return false
	return true


func _reserve(box: AABB) -> void:
	var first := _cell(box.position)
	var last := _cell(box.end)
	for x in range(first.x, last.x + 1):
		for z in range(first.y, last.y + 1):
			var cell := Vector2i(x, z)
			if not occupied.has(cell):
				occupied[cell] = []
			occupied[cell].append(box)


func _cell(point: Vector3) -> Vector2i:
	return Vector2i(floori(point.x / GRID_CELL), floori(point.z / GRID_CELL))


# ------------------------------------------------------------------ zdi
## Vnitřní povrchy zdí místnosti: [počátek, směr podél zdi, normála do místnosti, délka, osa_otvorů, čára]
func _sides(r: Array) -> Array:
	var x0: float = r[0]
	var z0: float = r[1]
	var x1: float = r[2]
	var z1: float = r[3]
	return [
		{"a": Vector3(x0 + FACE, 0, z0 + FACE), "dir": Vector3(1, 0, 0), "n": Vector3(0, 0, 1), "len": x1 - x0 - 2 * FACE, "axis": "x", "line": z0, "from": x0 + FACE},
		{"a": Vector3(x0 + FACE, 0, z1 - FACE), "dir": Vector3(1, 0, 0), "n": Vector3(0, 0, -1), "len": x1 - x0 - 2 * FACE, "axis": "x", "line": z1, "from": x0 + FACE},
		{"a": Vector3(x0 + FACE, 0, z0 + FACE), "dir": Vector3(0, 0, 1), "n": Vector3(1, 0, 0), "len": z1 - z0 - 2 * FACE, "axis": "z", "line": x0, "from": z0 + FACE},
		{"a": Vector3(x1 - FACE, 0, z0 + FACE), "dir": Vector3(0, 0, 1), "n": Vector3(-1, 0, 0), "len": z1 - z0 - 2 * FACE, "axis": "z", "line": x1, "from": z0 + FACE},
	]


func _openings_on(side: Dictionary) -> Array:
	var out := []
	for o: Array in (openings_override if not rooms_override.is_empty() else HospitalLevel.OPENINGS):
		if o[0] != side["axis"]:
			continue
		var oline: float = o[2] if side["axis"] == "x" else o[1]
		var oc: float = o[1] if side["axis"] == "x" else o[2]
		if absf(oline - float(side["line"])) > 0.01:
			continue
		var s: float = oc - float(o[3]) * 0.5 - float(side["from"])
		var e: float = oc + float(o[3]) * 0.5 - float(side["from"])
		if e < 0.0 or s > float(side["len"]):
			continue
		out.append({"s": s, "e": e, "door": float(o[4]) < 0.01, "top": float(o[5])})
	return out


## AABB předmětu na zdi: t = poloha podél zdi, y = střed, w/h = rozměry, d = hloubka od zdi.
func _wall_box(side: Dictionary, t: float, y: float, w: float, h: float, d: float) -> AABB:
	var p: Vector3 = side["a"] + side["dir"] * t + side["n"] * 0.001
	var along: Vector3 = side["dir"] * w
	var out: Vector3 = side["n"] * d
	var a := AABB(p - along * 0.5 + Vector3(0, y - h * 0.5, 0), Vector3.ZERO)
	a = a.expand(p + along * 0.5 + Vector3(0, y + h * 0.5, 0))
	a = a.expand(p - along * 0.5 + out + Vector3(0, y - h * 0.5, 0))
	a = a.expand(p + along * 0.5 + out + Vector3(0, y + h * 0.5, 0))
	return a


func _rot_for(side: Dictionary) -> float:
	var n: Vector3 = side["n"]
	return rad_to_deg(atan2(n.x, n.z))


## Vloží model na zeď, pokud je místo volné. Model má záda v z = 0 a míří do +Z.
const NOTICE_ROLES:=["V","R","S","O","L","A","T","X"]
const WARD_NOTICES:={"lobby":"V","nurse":"S","exam":"O","or":"L","records":"A","storage":"T","r104":"X"}
var _notice_mat:StandardMaterial3D

func _notice(id:String,sides:Array)->void:
	var hospital:=rooms_override.is_empty()
	if hospital and not WARD_NOTICES.has(id):return
	var address:=0 if hospital else int(level.case_data.map)
	var role:String=WARD_NOTICES[id] if hospital else id
	var index:=NOTICE_ROLES.find(role)
	if index<0:return
	var w:float=[.78,1.19,1.24,.94][address]
	var h:=w*.5
	var y:=1.725 if index%3 else 1.94
	# Keep room plates, exits, windows, furniture and the player's working space clear.
	# This pass has no consumption of the placement RNG.
	for fraction in [.50,.33,.67,.21,.79,.42,.58]:
		for t in 4:
			var side:Dictionary=sides[(t+index+address)%4]
			var along:float=float(side.len)*fraction
			if along<w*.5+.37 or side.len-along<w*.5+.37:continue
			if not _clear_of_openings(_openings_on(side),along,w*.5+.58):continue
			var volume:=_wall_box(side,along,y,w+.12,h+.18,.165)
			if not _free(volume):continue
			var pos:Vector3=side.a+side.dir*along+side.n*.003
			pos.y=y
			var mount:=Geo.node(level,pos,_rot_for(side))
			mount.name="ShiftPrint_"+role
			var trim:=Mats.metal_green() if address in [0,2] else Mats.wood()
			Geo.box(mount,Vector3(w+.065,h+.065,.034),Vector3(0,0,.017),trim)
			Geo.box(mount,Vector3(w+.016,h+.016,.005),Vector3(0,0,.0365),Mats.dark_metal())
			if not _notice_mat:
				_notice_mat=StandardMaterial3D.new()
				_notice_mat.albedo_texture=preload("res://assets/unit16/notice17.png")
				_notice_mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
				_notice_mat.roughness=.84
			var tri:=SurfaceTool.new()
			tri.begin(Mesh.PRIMITIVE_TRIANGLES)
			for k:Vector2 in [Vector2(0,0),Vector2(1,0),Vector2(0,1),Vector2(0,1),Vector2(1,0),Vector2(1,1)]:
				tri.set_normal(Vector3.BACK)
				tri.set_uv((Vector2(index%4,address*2+index/4)+k*.98+Vector2.ONE*.01)/Vector2(4,8))
				tri.add_vertex(Vector3((k.x-.5)*w,(.5-k.y)*h,.0394))
			Geo.mesh(mount,tri.commit(),_notice_mat,Vector3.ZERO)
			for x in [-1,1]:
				for z in [-1,1]:
					Geo.cyl(mount,.006,.003,Vector3(x*(w*.5+.018),z*(h*.5+.018),.035),Mats.chrome(),Vector3(90,0,0),8)
			_reserve(volume)
			placed+=1
			return

func _try_wall(side: Dictionary, model: String, t: float, y: float, w: float, h: float, d: float, origin_y := 0.0, collide := false, overrides: Dictionary = {}) -> bool:
	if t - w * 0.5 < 0.05 or t + w * 0.5 > float(side["len"]) - 0.05:
		skipped += 1
		return false
	var box := _wall_box(side, t, y, w, h, d)
	if not _free(box):
		skipped += 1
		return false
	var pos: Vector3 = side["a"] + side["dir"] * t + side["n"] * 0.001
	pos.y = y - h * 0.5 + origin_y
	var venue:=str(level.get("case_data").get("pavilion","")) if level.get("public_hall") else ""
	if venue!="" and model in ["whiteboard","tv_wall","crucifix"]:
		if model=="crucifix" and venue!="hudba":return false
		if model!="crucifix":
			var panel:=Geo.node(level,pos,_rot_for(side))
			var frame:=Mats.wood()
			Geo.box(panel,Vector3(w,h,.043),Vector3(0,h*.5,.0215),frame)
			Geo.box(panel,Vector3(w-.068,h-.07,.012),Vector3(0,h*.5,.049),Mats.solid(Color("#28372f")))
			var text: String={"hudba":"SUNDAY    ·    EVENSONG","provoz":"GREYWICK    /    REEL LOG","zasobovani":"NORTH QUAY    ·    DISPATCH"}[venue]
			Geo.label(panel,text,Vector3(0,h*.79,.058),Vector3.ZERO,26,w*.00182,Color("#e0cd9b"))
			for i in 4:
				Geo.box(panel,Vector3(w*.78,.005,.003),Vector3(0,h*(.63-i*.128),.058),Mats.metal_cream())
				Geo.box(panel,Vector3(w*.104,h*.074,.003),Vector3(w*(.21-i*.08),h*(.579-i*.128),.06),Mats.sheet())
		else:Props.spawn(level,model,pos,_rot_for(side),collide,overrides)
	else:Props.spawn(level, model, pos, _rot_for(side), collide, overrides)
	_reserve(box)
	placed += 1
	return true


func _wall_side(id: String, side: Dictionary, corridor: bool) -> void:
	var ops := _openings_on(side)
	var length: float = side["len"]
	# vypínač vedle každých dveří (z obou stran zdi – každá místnost svou stranu)
	for o: Dictionary in ops:
		if not o["door"]:
			continue
		for t in [float(o["e"]) + 0.22, float(o["s"]) - 0.22]:
			if _try_wall(side, "light_switch", t, 1.12, 0.08, 0.08, 0.025, 0.04):
				break
		if corridor:
			# dezinfekce na druhé straně dveří, nouzové světlo nad dveřmi
			for t in [float(o["s"]) - 0.3, float(o["e"]) + 0.42]:
				if _try_wall(side, "sanitizer", t, 1.35, 0.12, 0.26, 0.12, 0.13):
					break
			var mid := (float(o["s"]) + float(o["e"])) * 0.5
			# každé druhé nouzové světlo ještě svítí (na baterii), každé páté z nich dodělává
			var lit := glows % 2 == 0 and glows < 28
			var lens := EmergencyGlow.lens_material() if lit else null
			if _try_wall(side, "emergency_light", mid, float(o["top"]) + 0.2, 0.32, 0.16, 0.13, 0.08, false, {"lamp_glass": lens} if lit else {}):
				if lit:
					var gp: Vector3 = side["a"] + side["dir"] * mid + side["n"] * 0.17
					gp.y = float(o["top"]) + 0.2 - 0.07
					EmergencyGlow.attach(level, gp, glows % 5 == 4, lens)
				glows += 1
	# zásuvky po ~2,4 m
	var t := 0.6 + rng.randf_range(0.0, 0.8)
	while t < length - 0.4:
		if _clear_of_openings(ops, t, 0.3):
			_try_wall(side, "wall_outlet", t, 0.32, 0.08, 0.08, 0.02, 0.04)
		t += rng.randf_range(2.0, 2.9)
	# hasicí přístroje na chodbách po ~8 m (s cedulkou nad sebou)
	if corridor and length > 5.0:
		t = 2.0 + rng.randf_range(0.0, 1.5)
		while t < length - 1.0:
			if _clear_of_openings(ops, t, 0.5):
				if _try_wall(side, "fire_extinguisher", t, 1.33, 0.2, 0.62, 0.2):
					var sbox := _wall_box(side, t, 1.86, 0.3, 0.15, 0.03)
					if _free(sbox):
						var sp: Vector3 = side["a"] + side["dir"] * t + side["n"] * 0.012
						sp.y = 1.86
						Geo.sign_plate(level, TranslationServer.translate("sign.fire_extinguisher"), sp, _rot_for(side), 0.28, 0.12, Color(0.72, 0.08, 0.06), Color(0.97, 0.95, 0.9), 40)
						_reserve(sbox)
					t += 7.0
					continue
			t += 1.2
	# nástěnka v kancelářských místnostech a na sesterně
	if id in ["nurse", "staff", "office", "records"] and length > 3.0:
		for k in 6:
			var tt := rng.randf_range(1.0, length - 1.0)
			if _clear_of_openings(ops, tt, 0.7) and _try_wall(side, "cork_board", tt, 1.55, 1.0, 0.7, 0.04, 0.35):
				break
	# větrací mřížka u stropu
	if rng.randf() < 0.45 and length > 2.0:
		var tv := rng.randf_range(0.6, length - 0.6)
		if _clear_of_openings(ops, tv, 0.4):
			_try_wall(side, "wall_vent", tv, H - 0.35, 0.42, 0.26, 0.04, 0.13)
	_wall_decals(id, side, ops)


## Obrazy, hodiny, nástěnky a tabule rozmístěné po zdech místnosti spisu (s kontrolou
## kolizí proti nábytku, oknům a dveřím jako každý jiný detail).
func _room_decor(id: String, r: Array) -> void:
	var sides := _sides(r)
	for item: Array in DECOR[id]:
		var want: int = item[5]
		var done := 0
		for tries in 24:
			if done >= want:
				break
			var side: Dictionary = sides[rng.randi() % 4]
			var length: float = side["len"]
			var w: float = item[2]
			if length < w + 1.0:
				continue
			var t := rng.randf_range(w * 0.5 + 0.4, length - w * 0.5 - 0.4)
			if not _clear_of_openings(_openings_on(side), t, w * 0.5 + 0.35):
				continue
			if _try_wall(side, item[0], t, item[1], w, item[3], item[4], item[3] * 0.5):
				done += 1


func _clear_of_openings(ops: Array, t: float, pad: float) -> bool:
	for o: Dictionary in ops:
		if t > float(o["s"]) - pad and t < float(o["e"]) + pad:
			return false
	return true


func _wall_decals(id: String, side: Dictionary, ops: Array) -> void:
	var length: float = side["len"]
	var n: Vector3 = side["n"]
	# šmouhy od nábytku a vozíků v pásu u podlahy
	var t := rng.randf_range(0.3, 2.0)
	while t < length - 0.5:
		var w := rng.randf_range(0.8, 2.2)
		if _clear_of_openings(ops, t, w * 0.5) and _decal_free(side, t, 0.35, w, 0.4):
			_wall_decal("decal_scuff.png", side, t, rng.randf_range(0.25, 0.45), w, 0.4, Color(1, 1, 1, rng.randf_range(0.5, 0.9)))
		t += rng.randf_range(2.5, 5.0)
	# praskliny
	if rng.randf() < 0.55:
		var tc := rng.randf_range(0.6, length - 0.6)
		if _clear_of_openings(ops, tc, 0.6) and _decal_free(side, tc, 2.2, 1.0, 1.4):
			_wall_decal("decal_crack.png", side, tc, rng.randf_range(1.6, 2.4), 1.0, 1.4, Color.WHITE)
	# plíseň v rozích u stropu
	for corner in [0.35, length - 0.35]:
		if rng.randf() < 0.4 and _decal_free(side, corner, H - 0.35, 0.9, 0.7):
			_wall_decal("decal_mold.png", side, corner, H - 0.35, 0.9, 0.7, Color(1, 1, 1, 0.9))
	# hororové stopy u pokoje 104
	if id == "r104" or (id == "corrA" and n.x < 0.0):
		if rng.randf() < 0.6:
			var th := rng.randf_range(0.8, length - 0.8)
			if _clear_of_openings(ops, th, 0.4) and _decal_free(side, th, 1.3, 0.3, 0.45):
				_wall_decal("decal_handprint.png", side, th, rng.randf_range(1.1, 1.5), 0.28, 0.4, Color(1, 1, 1, 0.8))
	if id == "r104" and n.x < 0.0:
		var ts := length * 0.5
		if _decal_free(side, ts, 0.9, 0.5, 0.6):
			_wall_decal("decal_scratches.png", side, ts, 0.85, 0.45, 0.6, Color.WHITE)


## Obtisk na zdi smí ležet jen tam, kde u zdi nic nestojí (jinak by se promítl i na nábytek).
func _decal_free(side: Dictionary, t: float, y: float, w: float, h: float) -> bool:
	if t - w * 0.5 < 0.02 or t + w * 0.5 > float(side["len"]) - 0.02:
		return false
	return _free(_wall_box(side, t, y, w, h, 0.18))


func _wall_decal(file: String, side: Dictionary, t: float, y: float, w: float, h: float, mod: Color) -> void:
	var p: Vector3 = side["a"] + side["dir"] * t
	p.y = y
	Geo.wall_decal(level,file,p,side["n"],w,h,mod,.16)


# ------------------------------------------------------------------ strop
func _ceiling(id: String, r: Array, corridor: bool) -> void:
	var x0: float = r[0] + 0.4
	var x1: float = r[2] - 0.4
	var z0: float = r[1] + 0.4
	var z1: float = r[3] - 0.4
	var c := Vector3((x0 + x1) * 0.5, H, (z0 + z1) * 0.5)
	# hlásič kouře poblíž středu
	for k in 8:
		var p := c + Vector3(rng.randf_range(-1.2, 1.2), 0, rng.randf_range(-1.2, 1.2))
		if _try_ceiling("smoke_detector", p, 0.13, 0.05):
			break
	# sprinklery v mřížce 3 m
	var x := x0 + 0.8
	while x < x1:
		var z := z0 + 0.8
		while z < z1:
			_try_ceiling("sprinkler", Vector3(x, H, z), 0.07, 0.055)
			z += 3.0
		x += 3.0
	# větrací mřížka ve stropě
	if not corridor:
		for k in 6:
			var p := Vector3(rng.randf_range(x0, x1), H, rng.randf_range(z0, z1))
			if _try_ceiling("wall_vent", p, 0.45, 0.04, true):
				break
	# chybějící deska podhledu (díra zarovnaná do rastru 0,6 m) s visícím kabelem
	var holes := [Vector3(6.2, H, -16.2), Vector3(22.5, H, 9.6)] if id in ["corrA", "corrB"] else []
	if rng.randf() < 0.3:
		holes.append(Vector3(rng.randf_range(x0, x1), H, rng.randf_range(z0, z1)))
	for hp: Vector3 in holes:
		if hp.x < x0 - 0.3 or hp.x > x1 + 0.3 or hp.z < z0 - 0.3 or hp.z > z1 + 0.3:
			continue
		var gp := Vector3((floorf(hp.x / 0.6) + 0.5) * 0.6, H, (floorf(hp.z / 0.6) + 0.5) * 0.6)
		var hb := AABB(gp - Vector3(0.35, 0.75, 0.35), Vector3(0.7, 0.75, 0.7))
		if _free(hb):
			Geo.decal(level, "decal_ceiling_hole.png", gp, Vector3(0.72, 0.12, 0.72), Vector3(180, 0, 0))
			var cl := rng.randf_range(0.35, 0.65)
			Geo.cyl(level, 0.006, cl, gp + Vector3(rng.randf_range(-0.15, 0.15), -cl * 0.5, rng.randf_range(-0.15, 0.15)), Mats.plastic(Color(0.05, 0.05, 0.05)), Vector3(rng.randf_range(-12, 12), 0, rng.randf_range(-12, 12)), 6)
			_reserve(hb)
	# zatečené skvrny na podhledu
	var count := 2 if corridor else 1
	for k in count:
		if rng.randf() < 0.7:
			var p := Vector3(rng.randf_range(x0, x1), H, rng.randf_range(z0, z1))
			var s := rng.randf_range(0.8, 1.8)
			if _free(AABB(p - Vector3(s * 0.5, 0.12, s * 0.5), Vector3(s, 0.12, s))):
				Geo.decal(level, "decal_ceiling_stain.png", p, Vector3(s, 0.2, s), Vector3(180, rng.randf_range(0, 360), 0), Color(1, 1, 1, 0.85),.1)


func _try_ceiling(model: String, p: Vector3, size: float, depth: float, vent := false) -> bool:
	var box := AABB(p - Vector3(size * 0.5, depth + 0.002, size * 0.5), Vector3(size, depth, size))
	# odstup od svítidel a všeho, co visí ze stropu
	if not _free(box.grow(0.12)):
		skipped += 1
		return false
	if vent:
		Props.spawn(level, model, p, rng.randf_range(0, 1) * 90.0, false, {}, Vector3(90, 0, 0))
	else:
		Props.spawn(level, model, p, 0.0, false)
	_reserve(box)
	placed += 1
	return true


# ------------------------------------------------------------------ podlaha
func _floor_clutter() -> void:
	# suť pod spadlými podhledy, střepy pod rozbitými okny, převrácené židle
	var spots := [
		["debris_pile", Vector3(6.6, 0.0, -16.0)], ["debris_pile", Vector3(22.9, 0.0, 9.9)],
		["debris_pile", Vector3(31.3, 0.0, 9.3)], ["broken_glass", Vector3(-2.3, 0.0, -3.4)],
		["broken_glass", Vector3(13.4, 0.0, -8.6)], ["broken_glass", Vector3(1.0, 0.0, 13.3)],
		["broken_glass", Vector3(24.9, 0.0, 17.3)], ["debris_pile", Vector3(19.2, 0.0, 13.0)],
	]
	# převrácené židle (leží na opěradle)
	for c: Array in [[Vector3(2.3, 0.28, 11.2), 35.0], [Vector3(-0.6, 0.28, -23.2), -60.0], [Vector3(1.6, 0.28, -9.4), 120.0]]:
		var cp: Vector3 = c[0]
		var cb := AABB(cp - Vector3(0.55, 0.28, 0.55) + Vector3(0, 0.002, 0), Vector3(1.1, 0.5, 1.1))
		if _free(cb):
			Props.spawn(level, "chair", cp-Vector3.UP*.0048, c[1], true, {}, Vector3(-90, 0, 0))
			_reserve(cb)
			placed += 1
	for s: Array in spots:
		var p: Vector3 = s[1]
		var box := AABB(p - Vector3(0.45, 0.0, 0.45) + Vector3(0, 0.001, 0), Vector3(0.9, 0.1, 0.9))
		if _free(box):
			Props.spawn(level, s[0], p+(Vector3.UP*.0138 if s[0]=="debris_pile" else Vector3.ZERO), rng.randf_range(0, 360), false)
			_reserve(box)
			placed += 1
		else:
			skipped += 1
