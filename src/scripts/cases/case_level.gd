class_name CaseLevel
extends HospitalLevel
## Nemocnice sestavená pro konkrétní spis. Dispozice (osový trakt, dvě křídla, okruh,
## centrální hala) je ručně navržená mřížka místností; spis určuje, které místnosti
## jsou aktivní, jakou mají funkci a kde leží jeho stopy. Zdi, dveře, okna, světla,
## materiály a modely jsou stejné jako v příběhové nemocnici.

const Lib := preload("res://scripts/cases/case_library.gd")
const Fittings := preload("res://scripts/cases/pavilion_fittings.gd")
const AddressHall = preload("res://scripts/cases/address_hall.gd")
var public_hall: AddressHall
var joinery=preload("res://scripts/cases/premise_detail.gd").new()
var hall_record := ""

const Evidence := preload("res://scripts/cases/case_evidence.gd")
const C := preload("res://scripts/cases/night_travel.gd").PITCH                 # rozměr buňky (místnosti) v metrech
const DOOR_W := 1.2
const BACK := 0.13              # odstup zadní strany nábytku od osy zdi
const DOOR_SWING := 90.0        # otevřené křídlo stojí kolmo ke zdi; jeho místo se počítá do průchodnosti

var case_data: Dictionary
const Terms := preload("res://scripts/cases/case_terms.gd")

var room_rects := {}            # role -> Rect2 (x, z)
var room_doors := {}            # role -> Array[Vector3] (středy dveří u podlahy)
var evidence_nodes := {}        # id evidence -> CaseEvidence
var pickup_nodes := {}          # id předmětu -> Pickup
var seat_target := Vector3.ZERO
var seat_eye := Transform3D.IDENTITY
var spawn_look := Vector3.ZERO
var landmark_eye := Vector3.INF   # záběr na poznávací znak pavilonu (karta obtížnosti, snímky)
var landmark_focus := Vector3.ZERO
var build_log: Array[String] = []
var _blocked := {}              # role -> Array[Rect2] obsazená půda
var _surfaces := {}             # role -> Array[Dictionary] {pos, rot, free}
var _stands := {}               # role -> Array[Array[Rect2]]: místa, odkud hráč na stopu dosáhne (stačí jedno z nich)
var _pad_extra := {}            # Rect2 -> o kolik je zábor větší než skutečná kolize (pro kontrolu průchodnosti)
var _placed := {}               # role -> Array[[Rect2, Node3D]]: nábytek, který lze kvůli průchodnosti odebrat
var _rng := RandomNumberGenerator.new()


func setup_case(c: Dictionary) -> void:
	case_data = c
	_rng.seed = int(c["seed"]) * 31 + int(c["attempt"])


func build_async(progress: Callable, menu_mode: bool = false) -> void:
	add_to_group("quality_listeners")
	_fog_built = true
	var steps := [["Osvětlení a ovzduší", _environment], ["Zdi a podlahy traktu", _case_shell],
		["Dveře a značení", _case_doors], ["Okna", _case_windows], ["Světla", _case_lights],
		["Místa stop", _case_spots], ["Vybavení místností", _case_furnish], ["Orientační body pavilonu", _case_landmarks], ["Rozmístění stop", _case_evidence], ["Zařízení místností", _case_dress], ["Kontrola průchodnosti", _case_access],
		["Drobnosti na stolech", _case_tabletop], ["Nepořádek a stopy času", _case_clutter], ["Kontrola průchodnosti", _case_access], ["Detaily", _case_decals], ["Vybavení stěn a stropů", _case_details],
		["Zařízení místností", _finish_pavilions], ["Sloučení geometrie", _case_batch]]
	for i in steps.size():
		progress.call(float(i) / steps.size(), steps[i][0])
		(steps[i][1] as Callable).call()
		if is_inside_tree():
			await get_tree().process_frame
	apply_quality(GameState.high_quality)
	progress.call(1.0, "Hotovo")


func room_name_at(p: Vector3) -> String:
	if public_hall and public_hall.contains(p):
		var room := public_hall.public_room(p)
		return room if room!="" else String({"hudba":"Public sanctuary","provoz":"Public cinema","zasobovani":"Parcel concourse"}[case_data.pavilion])
	for r: String in room_rects:
		var rect: Rect2 = room_rects[r]
		if rect.has_point(Vector2(p.x, p.z)):
			return Terms.room(case_data, r)
	return ""


func role_at(p: Vector3) -> String:
	if public_hall and public_hall.contains(p):return "V"
	for r: String in room_rects:
		if (room_rects[r] as Rect2).has_point(Vector2(p.x, p.z)):
			return r
	return ""


# ================================================================ kostra
func _plan() -> Dictionary:
	return Lib.plan(case_data["layout"])


func _active(role: String) -> bool:
	return role in case_data["roles"]


func _cell(role: String) -> Vector2i:
	var p: Array = _plan()["points"][role]
	return Vector2i(int(p[0]), int(p[1]))


func _role_at_cell(cell: Vector2i) -> String:
	for r: String in case_data["roles"]:
		if _cell(r) == cell:
			return r
	return ""


func _link(a: String, b: String) -> Array:
	for lk: Array in _plan()["links"]:
		if (lk[0] == a and lk[1] == b) or (lk[0] == b and lk[1] == a):
			return lk
	return []


func _room_wall_mat(role: String) -> Material:
	if role != "" and case_data.pavilion in AddressHall.WORKBENCHES:
		if case_data.pavilion=="zasobovani" and role in ["T","R","L","X","O","S","V"]:
			return AddressHall.Finish.surface("brick_wall_005",2.7)
		if case_data.pavilion=="hudba" and role in ["V","O","X","T","R","L","S"]:
			return AddressHall.Finish.surface("plaster_stone_wall_02",2.85,Color("#c8bba6"))
		if case_data.pavilion=="provoz" and role in ["X","R","V","S","A","T","O","L"]:
			return AddressHall.Finish.surface("plastered_wall_02",2.65,Color("#be9278"))
		return AddressHall.Finish.surface("plastered_wall_02",2.25,Color("#c1c2b2") if role in ["S","L"] else Color("#cec4ac"))
	match role:
		"":
			return Mats.outside_wall()
		"L":
			return Mats.pbr("wall_tiles", 1.6667, true, Color(1.0, 1.0, 0.94), 1.0, 0.8)
		"T":
			return Mats.pbr("concrete", 0.45, true, Color(0.85, 0.85, 0.85))
		"R", "S":
			return Mats.wall_green()
	return Mats.wall_cream()


func _floor_surface(role: String) -> String:
	match case_data.pavilion:
		"provoz":
			if role in ["T","L"]: return "concrete"
			if role in ["O","X"]: return "carpet"
			return "wood"
		"zasobovani": return "concrete"
		"hudba": return "tile" if role in ["V","R","L","X"] else "wood"
	if role in ["L","R","V"]: return "tile"
	if role == "T": return "concrete"
	if role in ["O","X"] and case_data.family in ["prazdne_misto","jmeno_pod_sklem","posledni_policko"]: return "wood"
	return "lino"


func _floor_mat(role: String) -> Material:
	if case_data.pavilion in AddressHall.WORKBENCHES:
		match _floor_surface(role):
			"concrete": return AddressHall.Finish.surface("worn_concrete_floor",5.72,Color("#aba79f"))
			"tile": return AddressHall.Finish.surface("monastery_stone_floor",2.8)
			"carpet": return AddressHall.Finish.surface("dirty_carpet",2.65)
			_: return AddressHall.Finish.surface("oak_wood_planks",2.65)
	match role:
		"L":
			return Mats.pbr("floor_tiles", 0.5, true, Color(1.05, 1.08, 1.08), 1.0, 0.8)
		"T":
			return Mats.pbr("concrete", 0.4, true, Color(0.8, 0.8, 0.78))
		"O", "X":
			return Mats.pbr("wood", 0.8, true, Color(0.9, 0.85, 0.8)) if case_data["family"] in ["prazdne_misto", "jmeno_pod_sklem", "posledni_policko"] else Mats.floor_lino()
		"R", "V":
			return Mats.floor_tiles()
	return Mats.floor_lino()


func _case_shell() -> void:
	for r: String in case_data["roles"]:
		var cell := _cell(r)
		var rect := Rect2(cell.x * C, cell.y * C, C, C)
		room_rects[r] = rect
		room_doors[r] = []
		_blocked[r] = []
		_access[r] = []
		_stands[r] = []
		_placed[r] = []
		_surfaces[r] = []
		var center := Vector3(rect.get_center().x, 0, rect.get_center().y)
		var f := Geo.solid_box(self, Vector3(C, 0.1, C), center + Vector3(0, -0.05, 0), _floor_mat(r))
		f.get_child(0).set_meta("surface", _floor_surface(r))
		Geo.box(self, Vector3(C + 0.2, 0.2, C + 0.2), center + Vector3(0, H + 0.1, 0), joinery.ceiling(case_data.pavilion) if case_data.pavilion in AddressHall.WORKBENCHES else Mats.ceiling()).add_to_group("ceiling")
	# hrany mřížky: každá hrana jednou
	var done := {}
	for r: String in case_data["roles"]:
		var cell := _cell(r)
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var other := _role_at_cell(cell + d)
			var key := [r, other] if other != "" else [r, "out%s" % str(d)]
			key.sort()
			var k := "%s|%s" % key
			if other != "" and done.has(k):
				continue
			done[k] = true
			_edge(r, cell, d, other)
	var occ := ArrayOccluder3D.new()
	occ.set_arrays(_wall_vertices, _wall_indices)
	var inst := OccluderInstance3D.new()
	inst.name = "StenyOkluze"
	inst.occluder = occ
	add_child(inst)
	get_viewport().use_occlusion_culling = true


## Jedna hrana mezi buňkou role `r` a sousedem ve směru d.
func _edge(r: String, cell: Vector2i, d: Vector2i, other: String) -> void:
	var along_x := d.y != 0
	var a: Vector2
	var b: Vector2
	if along_x:
		var z := (cell.y + (1 if d.y > 0 else 0)) * C
		a = Vector2(cell.x * C, z)
		b = Vector2(cell.x * C + C, z)
	else:
		var x := (cell.x + (1 if d.x > 0 else 0)) * C
		a = Vector2(x, cell.y * C)
		b = Vector2(x, cell.y * C + C)
	# strana 0 = záporná osa (sever/západ), strana 1 = kladná
	var neg := r if (d.x > 0 or d.y > 0) else other
	var pos := other if (d.x > 0 or d.y > 0) else r
	var openings := []
	var lk := _link(r, other) if other != "" else []
	var axis := "x" if along_x else "z"
	var mid0 := (a + b) * 0.5
	if not lk.is_empty():
		openings.append({"at": C * 0.5, "w": DOOR_W, "top": 2.25})
		case_openings.append([axis, mid0.x, mid0.y, DOOR_W, 0.0, 2.25])
	var exterior := other == ""
	if r == "V" and exterior and case_data.pavilion in AddressHall.WORKBENCHES:
		var outward := _cell("V") - _cell("R")
		if d == outward:
			var normal := Vector3(d.x,0,d.y)
			var basis := Basis.looking_at(-normal,Vector3.UP)
			var passage := Vector3(mid0.x,0,mid0.y) + basis.x * AddressHall.PASSAGE_X
			var offset := passage.x-a.x if along_x else passage.z-a.y
			openings.append({"at":offset,"w":1.45,"top":2.35})
			case_openings.append([axis,passage.x,passage.z,1.45,0.0,2.35])
			room_doors.V.append(passage)
			# Keep the inside landing and its turn towards the central aisle free
			# across furnishing seeds, including both directions of the door swing.
			var landing := passage-normal*2.35
			var aisle := Vector3(mid0.x,0,mid0.y)-normal*2.35
			for ends in [[passage,landing],[landing,aisle]]:
				var from := Vector2(ends[0].x,ends[0].z)
				var to := Vector2(ends[1].x,ends[1].z)
				_access.V.append(Rect2(from.min(to),(to-from).abs()).grow(.63))
			public_hall = AddressHall.new()
			public_hall.name = "PublicHall"
			public_hall.transform = Transform3D(basis,Vector3(mid0.x,0,mid0.y))
			add_child(public_hall)
			public_hall.build(case_data.pavilion)
			doors.merge(public_hall.wing.passage_doors)
			if public_hall.wing.locker_leaf:doors["staff_returns_locker"]=public_hall.wing.locker_leaf
	if exterior:
		# Okno ve vnější zdi (ne ve vestibulu – tam je vstup).
		var win_at := C * 0.5
		if r != "V":
			openings.append({"at": win_at, "w": 1.6, "bottom": 0.95, "top": 2.35, "window": true})
			case_openings.append([axis, mid0.x, mid0.y, 1.6, 0.95, 2.35])
	wall(a, b, openings, [_room_wall_mat(neg), _room_wall_mat(pos)], [false, false])
	var mid := (a + b) * 0.5
	if not lk.is_empty():
		var dp := Vector3(mid.x, 0, mid.y)
		room_doors[r].append(dp)
		room_doors[other].append(dp)
		# otevřené křídlo (podle strany hráče do jedné či druhé místnosti) – pro kontrolu průchodnosti
		var hinge := dp + (Vector3(-0.535, 0, 0) if along_x else Vector3(0, 0, -0.535))
		var leaf_a := Rect2(hinge.x - 0.06, hinge.z, 0.12, 1.12) if along_x else Rect2(hinge.x, hinge.z - 0.06, 1.12, 0.12)
		var leaf_b := Rect2(hinge.x - 0.06, hinge.z - 1.12, 0.12, 1.12) if along_x else Rect2(hinge.x - 1.12, hinge.z - 0.06, 1.12, 0.12)
		for rr: String in [r, other]:
			for lf: Rect2 in [leaf_a, leaf_b]:
				if (room_rects[rr] as Rect2).intersects(lf):
					_blocked[rr].append(lf)
		if case_data.pavilion=="hudba":
			# Preserve both swept sectors of the chapel's return path. Use
			# clearance, not a solid blocker: the player can walk through it.
			var sweep:=Rect2(dp.x-1.74,dp.z-1.29,2.4,2.58) if along_x else Rect2(dp.x-1.29,dp.z-1.74,2.58,2.4)
			for room in [r,other]:
				_access[room].append(sweep)
		_door_record.append([dp, along_x, lk])
	elif exterior and r != "V":
		window_positions.append(Vector3(mid.x, 1.6, mid.y))
		_window_record.append([Vector3(mid.x, 0, mid.y), along_x, r, d])


var _door_record := []
var _room_plates: Array[Dictionary] = []
var case_openings := []
var _window_record := []
var _access := {}   # role -> Array[Rect2]: místa před deskami a stopami, která musí zůstat volná


func _case_doors() -> void:
	var i := 0
	for rec: Array in _door_record:
		var dp: Vector3 = rec[0]
		var along_x: bool = rec[1]
		var lk: Array = rec[2]
		var need: String = lk[2]
		var locked := need != ""
		var msg := tr("door.key_required").format({"item": GameState.item_name(need)}) if locked else tr("door.locked")
		if locked and Lib.PICKUP_ROOM.has(need) and GameState.field_hints:
			var station := Terms.room(case_data,Lib.PICKUP_ROOM[need])
			msg+="  "+tr("Check the work surfaces in %s.  [%s] Map") % [station,preload("res://scripts/cases/case_brief.gd").key_name("field_map")]
		var dname := "%s_%s" % [lk[0], lk[1]]
		var hd: HingedDoor
		if along_x:
			hd = _door(dname, dp + Vector3(-0.548, 0, 0), 0, DOOR_SWING if i % 2 == 0 else -DOOR_SWING, locked, need, msg)
		else:
			hd = _door(dname, dp + Vector3(0, 0, -0.548), -90, -DOOR_SWING if i % 2 == 0 else DOOR_SWING, locked, need, msg)
		if public_hall:
			joinery.door(hd,case_data.pavilion)
			for destination: String in [lk[0],lk[1]]:
				var center: Vector2 = room_rects[destination].get_center()
				var face := (dp - Vector3(center.x,0,center.y)).normalized()
				var tangent := Vector3.RIGHT if along_x else Vector3.BACK
				var plate := Geo.sign_plate(self,Terms.room(case_data,destination).to_upper(),dp+face*.108+tangent*1.14+Vector3.UP*1.55,rad_to_deg(atan2(face.x,face.z)),.57,.138,Color("#e8e1d0"),Color("#1e201c"),52)
				var from_role: String = lk[1] if destination == lk[0] else lk[0]
				_room_plates.append({"node":plate, "door":dp, "face":face, "axis":tangent, "room":from_role})
		hd.consume_key = false
		hd.swing_away = true
		if case_data.pavilion=="hudba":
			hd.wide_throw = true
			hd.open_angle = signf(hd.open_angle)*HingedDoor.PARK_ANGLE
		if locked:
			# zámek s kartou nebo klíčem: malá čtečka vedle dveří (z obou stran)
			for s in [-1.0, 1.0]:
				var off := Vector3(0.82, 1.25, s * 0.13) if along_x else Vector3(s * 0.13, 1.25, 0.82)
				Geo.box(self, Vector3(0.09, 0.14, 0.03) if along_x else Vector3(0.03, 0.14, 0.09), dp + off, Mats.solid(Color(0.15, 0.16, 0.15), 0.4, 0.3))
				Geo.box(self, Vector3(0.03, 0.02, 0.035) if along_x else Vector3(0.035, 0.02, 0.03), dp + off + Vector3(0, 0.04, 0), Mats.emissive(Color(0.9, 0.2, 0.15), 1.5))
		i += 1
	_fit_frames((joinery.oak if case_data.pavilion=="hudba" else (joinery.walnut if case_data.pavilion=="provoz" else joinery.iron)) if public_hall else Mats.metal_white())
	# vstup do vestibulu (venkovní dveře – zavřené, zpět do auta) a orientační cedule
	var vr: Rect2 = room_rects["V"]
	var rr: Rect2 = room_rects["R"]
	var to_r := Vector3(rr.get_center().x - vr.get_center().x, 0, rr.get_center().y - vr.get_center().y).normalized()
	var vc := Vector3(vr.get_center().x, 0, vr.get_center().y)
	var door_to_r := vc + to_r * (C * 0.5)
	spawn = Transform3D(Basis.looking_at(to_r, Vector3.UP), vc - to_r * 2.2)
	spawn_look = door_to_r + Vector3(0, 1.4, 0)
	# venkovní dveře na protější straně (zavřené – cesta zpět k autu)
	var back := vc - to_r * (C * 0.5 - 0.19)
	var tan := Vector3(-to_r.z, 0, to_r.x)
	var leaf := Props.spawn(self, "door_leaf_wide", back - tan * 0.65, rad_to_deg(atan2(-tan.z, tan.x)), false)
	leaf.name = "VchodZvenku"
	leaf.set_meta("door_glazing", true)
	if public_hall:
		# the leaf sits in the wall line of the street opening, its inner face towards the hall
		var hx: Vector3 = public_hall.global_basis.x.normalized()
		leaf.basis = public_hall.global_basis * Basis(Vector3.UP, PI)
		leaf.position = public_hall.to_global(public_hall.door_point) + hx*.648
		Geo.collider(leaf,Vector3(1.296,2.28,.05),Vector3(.648,1.14,0))
		spawn = Transform3D(public_hall.global_basis,public_hall.to_global(public_hall.exit_point+Vector3(.03,.02,-1.30)))
		spawn_look = spawn.origin + public_hall.global_basis*Vector3(0,1.49,-4)
	# místo před venkovními dveřmi zůstane volné (nábytek by se prolnul s křídlem)
	var lp := back - tan * 0.65 + to_r * 0.5
	_blocked["V"].append(Rect2(lp.x - 1.3, lp.z - 1.3, 2.6, 2.6))
	# The public addresses already have a destination plate on each face.
	if not public_hall:
		Geo.sign_plate(self, "→ " + Terms.room(case_data, "R").to_upper(), door_to_r - to_r * 0.12 + Vector3(0, 1.62, 0) + to_r.cross(Vector3.UP) * 1.75, rad_to_deg(atan2(-to_r.x, -to_r.z)), 1.6, 0.24, Color(0.2, 0.36, 0.42), Color(0.92, 0.92, 0.88), 60)


func _case_windows() -> void:
	for w: Array in _window_record:
		var c: Vector3 = w[0]
		var d: Vector2i = w[3]
		var inward := -1.0 if (d.x > 0 or d.y > 0) else 1.0
		if public_hall:joinery.window(self,c,w[1],inward,case_data.pavilion)
		else:_window(c, w[1], 1.6, 0.95, 2.35, inward)
	if public_hall:
		for key:String in room_rects:
			joinery.overhead(self,room_rects[key],H,case_data.pavilion,key)
			joinery.wall_bays(self,key,room_rects[key],case_data.pavilion)


func _case_lights() -> void:
	var lit_rooms := ["R", "L"]
	for r: String in case_data["roles"]:
		var rect: Rect2 = room_rects[r]
		var cx := rect.get_center().x
		var cz := rect.get_center().y
		for k in 2:
			var p := Vector3(cx + (k * 2 - 1) * 2.1, H, cz)
			var broken := (r=="X" and (k==1 or not public_hall)) or (r=="O" and k==1)
			var flick := r in ["S", "A","X"] and k == 0
			var l := _light("%s_%d" % [r, k], p, "A", broken, flick, false, r in lit_rooms and k == 0)
			if public_hall and k==0:
				l.energy*=.73 if r in ["S","A","L","T"] else .54
			if r in lit_rooms or flick or (public_hall and k==0):
				l.power_on(0.4 + k * 0.3)
		if r == "V":
			EmergencyGlow.attach(self, Vector3(cx, 2.4, cz) + Vector3(0, 0, 0), false, EmergencyGlow.lens_material())


# ================================================================ vybavení
## Volné místo na podlaze místnosti (osa XZ). Vrací false, pokud koliduje.
func _free(role: String, rect: Rect2) -> bool:
	var room: Rect2 = room_rects[role].grow(-0.1)
	if not room.encloses(rect):
		return false
	for b: Rect2 in _blocked[role]:
		if b.intersects(rect):
			return false
	for b: Rect2 in _access[role]:
		if b.intersects(rect):
			return false
	# průchod u dveří (1,1 m do místnosti) a pás podél zdi, kam se křídlo otevírá
	for dp: Vector3 in room_doors[role]:
		if Rect2(dp.x - 1.1, dp.z - 1.1, 2.2, 2.2).intersects(rect):
			return false
	if role == "V":
		var sp := Rect2(spawn.origin.x - 1.0, spawn.origin.z - 1.0, 2.0, 2.0)
		if sp.intersects(rect):
			return false
	return true


## Na zeď (telefon): stačí, aby nebyl u dveří ani v okně.
func _free_wall(role: String, rect: Rect2) -> bool:
	if case_data.pavilion=="hudba":
		for clearance: Rect2 in _access[role]:
			if clearance.intersects(rect):return false
	for dp: Vector3 in room_doors[role]:
		if Rect2(dp.x - 1.1, dp.z - 1.1, 2.2, 2.2).intersects(rect):
			return false
	return room_rects[role].grow(-0.05).encloses(rect)


## Modely, jejichž skutečný půdorys je větší než kolizní krabice (pult do L).
const FOOT_OVERRIDE := {"radiator":[Vector3(1.145,.635,.10),Vector3(.0525,.4225,.05)],"filing_cabinet":[Vector3(.50,1.35,.88),Vector3(0,.675,.13)],"cardboard_box":[Vector3(.50,.37,.500),Vector3(0,.185,.07)],"reception_counter": [Vector3(3.7, 1.1, 2.35), Vector3(0, 0, -0.8)],
	"iv_stand": [Vector3(0.7, 1.9, 0.7), Vector3.ZERO], "wheelchair": [Vector3(0.7, 1.0, 1.1), Vector3.ZERO]}


func _footprint(model: String, pos: Vector3, rot: float, pad := 0.02) -> Rect2:
	var info: Array = FOOT_OVERRIDE.get(model, Props.INFO.get(model, []))
	var sz := Vector3(0.6, 1.0, 0.6) if info.size() < 2 else info[0] as Vector3
	var c := pos
	if model in FOOT_OVERRIDE:
		c += Basis(Vector3.UP, deg_to_rad(rot)) * (info[1] as Vector3)
	var w := sz.x
	var dpt := sz.z
	if absf(fposmod(rot, 180.0) - 90.0) < 1.0:
		var t := w
		w = dpt
		dpt = t
	return Rect2(c.x - w * 0.5 - pad, c.z - dpt * 0.5 - pad, w + 2 * pad, dpt + 2 * pad)


## Postaví model ke zdi (side: 0 sever, 1 jih, 2 západ, 3 východ) na pozici t (0..1).
func _against_wall(role: String, model: String, side: int, t: float, surface := false) -> Node3D:
	var rect: Rect2 = room_rects[role]
	var info: Array = Props.INFO.get(model, [])
	var sz := Vector3(0.6, 1.0, 0.4) if info.size() < 2 else info[0] as Vector3
	var off := BACK + sz.z * 0.5 + float(EXTRA_BACK.get(model, 0.0))
	var pos: Vector3
	var rot := 0.0
	match side:
		0:
			pos = Vector3(lerpf(rect.position.x + 0.8, rect.end.x - 0.8, t), 0, rect.position.y + off)
			rot = 0.0
		1:
			pos = Vector3(lerpf(rect.position.x + 0.8, rect.end.x - 0.8, t), 0, rect.end.y - off)
			rot = 180.0
		2:
			pos = Vector3(rect.position.x + off, 0, lerpf(rect.position.y + 0.8, rect.end.y - 0.8, t))
			rot = 90.0
		_:
			pos = Vector3(rect.end.x - off, 0, lerpf(rect.position.y + 0.8, rect.end.y - 0.8, t))
			rot = -90.0
	var fp := _footprint(model, pos, rot)
	if not _free(role, fp) or _window_hit(role, fp, sz.y):
		return null
	_blocked[role].append(fp)
	var n := Props.spawn(self, model, pos, rot)
	if public_hall and case_data.pavilion!="zasobovani":
		var wood:Material=joinery.oak if case_data.pavilion=="hudba" else joinery.walnut
		Props.remap_materials(n,{"metal_cream":wood,"metal_white":wood,"metal_green":wood})
	_placed[role].append([fp, n, model])
	if surface:
		_add_surface(role, model, pos, rot, n)
	return n


## Výška desky přesně pod daným bodem: hledá se nejvyšší vodorovná ploška modelu pod bodem,
## ne nejvyšší bod celého modelu (lampa nebo nástavec by jinak zvedly spisy do vzduchu).
static var _faces_cache := {}


func _model_faces(model: String, n: Node3D) -> PackedVector3Array:
	if _faces_cache.has(model):
		return _faces_cache[model]
	var out := PackedVector3Array()
	var inv := n.global_transform.affine_inverse()
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null:
			continue
		var tf := inv * m.global_transform
		for v in m.mesh.get_faces():
			out.append(tf * v)
	_faces_cache[model] = out
	return out


func _surface_y(model: String, n: Node3D, local: Vector2, max_h: float) -> float:
	var f := _model_faces(model, n)
	var best := -1.0
	var i := 0
	while i + 2 < f.size():
		var a := f[i]
		var b := f[i + 1]
		var c := f[i + 2]
		i += 3
		var nrm := (b - a).cross(c - a)
		if nrm.length_squared() < 1e-12 or absf(nrm.normalized().y) < 0.8:
			continue
		var d := (b.x - a.x) * (c.z - a.z) - (c.x - a.x) * (b.z - a.z)
		if absf(d) < 1e-10:
			continue
		var u := ((local.x - a.x) * (c.z - a.z) - (c.x - a.x) * (local.y - a.z)) / d
		var v := ((b.x - a.x) * (local.y - a.z) - (local.x - a.x) * (b.z - a.z)) / d
		if u < -0.001 or v < -0.001 or u + v > 1.002:
			continue
		var y := a.y + u * (b.y - a.y) + v * (c.y - a.y)
		if y <= max_h and y > best:
			best = y
	return best


func _window_hit(role: String, fp: Rect2, h: float) -> bool:
	if h < 0.7:
		return false
	for w: Array in _window_record:
		if w[2] != role:
			continue
		var c: Vector3 = w[0]
		# parapet je 1,7 m široký podél zdi a vystupuje ze zdi do místnosti
		var zone := Rect2(c.x - 1.05, c.z - 0.5, 2.1, 1.0) if w[1] else Rect2(c.x - 0.5, c.z - 1.05, 1.0, 2.1)
		if fp.grow(0.15).has_point(Vector2(c.x, c.z)) or zone.intersects(fp):
			return true
	return false


func _center(role: String, model: String, offset: Vector2, rot: float, surface := false) -> Node3D:
	var rect: Rect2 = room_rects[role]
	var pos := Vector3(rect.get_center().x + offset.x, 0, rect.get_center().y + offset.y)
	var fp := _footprint(model, pos, rot, 0.25)
	if not _free(role, fp):
		return null
	_blocked[role].append(fp)
	_pad_extra[fp] = 0.23
	var n := Props.spawn(self, model, pos, rot)
	if public_hall and case_data.pavilion!="zasobovani":
		var wood:Material=joinery.oak if case_data.pavilion=="hudba" else joinery.walnut
		Props.remap_materials(n,{"metal_cream":wood,"metal_white":wood,"metal_green":wood})
	_placed[role].append([fp, n, model])
	if surface:
		_add_surface(role, model, pos, rot, n)
	return n


const EXTRA_BACK := {"plant_dead": 0.3, "sofa": 0.02, "vending_machine": 0.02}
const SURFACE_H := {"desk": 0.75, "table_dining": 0.76, "workbench": 0.92, "sideboard": 0.91, "reception_counter": 1.1,
	"nightstand": 0.75, "table_low": 0.465, "kitchen_counter": 0.9, "instrument_trolley": 0.91}


# Positions are in furniture coordinates. Each patch encloses the final folio
## and overlay with clearance; the bake subtracts raised objects and holes.
const DOCUMENT_PATCHES := {
	"desk": [Vector4(-0.61, 0.75, 0.0, 0), Vector4(-0.31, 0.75, 0.0, 0), Vector4(-0.01, 0.75, 0.0, 0), Vector4(0.29, 0.75, 0.0, 0), Vector4(0.59, 0.75, 0.0, 0)],
	"table_dining": [Vector4(-0.42, 0.76, 0.25, 90), Vector4(-0.03, 0.76, 0.22, 90), Vector4(0.02, 0.76, -0.13, 0), Vector4(0.38, 0.76, -0.01, 0)],
	"workbench": [Vector4(0.42, 0.905, 0.0, 0)],
	"sideboard": [Vector4(-0.02, 0.91, 0.01, 0)],
	"reception_counter": [Vector4(-1.53, 1.09, 0.15, 0), Vector4(-1.23, 1.09, 0.15, 0), Vector4(-0.93, 1.09, 0.15, 0), Vector4(-0.63, 1.09, 0.15, 0), Vector4(-0.33, 1.09, 0.15, 0), Vector4(-0.03, 1.09, 0.15, 0), Vector4(0.27, 1.09, 0.15, 0), Vector4(0.57, 1.09, 0.15, 0), Vector4(0.87, 1.09, 0.15, 0), Vector4(1.17, 1.09, 0.15, 0), Vector4(1.47, 1.09, 0.15, 0)],
	"nightstand": [Vector4(-0.11, 0.7475, 0.0, 0)],
	"table_low": [Vector4(-0.36, 0.44, 0.0, 0)],
	"kitchen_counter": [Vector4(-0.3, 0.9, -0.11, 0), Vector4(0.0, 0.9, -0.11, 0), Vector4(0.38, 0.905, 0.06, 90)],
	"instrument_trolley": [Vector4(0, 0.966, 0, 0)],
	"gurney": [Vector4(-0.15, 0.79, -0.74, 0), Vector4(-0.11, 0.801, -0.01, 0), Vector4(-0.11, 0.801, 0.35, 0), Vector4(-0.11, 0.801, -0.37, 0), Vector4(-0.07, 0.801, 0.67, 90), Vector4(0.15, 0.79, -0.74, 0)],
}

func _add_surface(role: String, model: String, pos: Vector3, rot: float, n: Node3D) -> void:
	var sz: Vector3 = Props.INFO[model][0]
	var basis := Basis(Vector3.UP, deg_to_rad(rot))
	if model == "instrument_trolley":
		# A removable metal chart board clips onto the two existing rails.
		for dx in [-.24,.24]:
			Geo.box(n,Vector3(.028,.052,.26),Vector3(dx,.930,0),Mats.chrome())
		Geo.box(n,Vector3(.56,.012,.39),Vector3(0,.960,0),Mats.metal_cream())
	for patch: Vector4 in DOCUMENT_PATCHES[model]:
		var lx := patch.x
		var p := pos + basis * Vector3(lx,patch.y+.0005,patch.z)
		# před deskou musí zůstat místo, odkud na ni hráč dosáhne
		var front := pos + basis * Vector3(lx, 0, sz.z * 0.5 + 0.45)
		if model != "reception_counter":
			var fr := Rect2(front.x - 0.4, front.z - 0.4, 0.8, 0.8)
			var own: Rect2 = _blocked[role][-1] if not _blocked[role].is_empty() else Rect2()
			var taken: bool = not (room_rects[role] as Rect2).grow(-0.1).encloses(fr)
			for b: Rect2 in _blocked[role]:
				if b != own and b.intersects(fr):
					taken = true
					break
			if taken:
				continue   # k desce se nedá přistoupit – zůstane jen jako vybavení
		_surfaces[role].append({"pos": p, "rot": rot + patch.w, "free": true, "model": model, "node": n})
		_access[role].append(Rect2(front.x - 0.4, front.z - 0.4, 0.8, 0.8))
		if model == "reception_counter":
			# pult (do L) je přístupný z několika stran – stačí kterákoli
			var cf := _footprint(model, pos, rot, 0.0)
			_stands[role].append([Rect2(cf.get_center().x - 0.4, cf.end.y + 0.15, 0.8, 0.6), Rect2(cf.get_center().x - 0.4, cf.position.y - 0.75, 0.8, 0.6),
				Rect2(cf.position.x - 0.75, cf.get_center().y - 0.4, 0.6, 0.8), Rect2(cf.end.x + 0.15, cf.get_center().y - 0.4, 0.6, 0.8)])
		else:
			_stands[role].append([Rect2(front.x - 0.4, front.z - 0.4, 0.8, 0.8), n])


## Povrch pro stopu – když v místnosti chybí, přidá se malý stolek.
func take_surface(role: String) -> Dictionary:
	for s: Dictionary in _surfaces[role]:
		if s["free"]:
			s["free"] = false
			s["keep"] = true
			return s
	for tries in 60:
		var side := tries % 4
		if _against_wall(role, ["sideboard", "table_dining", "desk", "table_low"][tries % 4], side, _rng.randf_range(0.05, 0.95), true) != null:
			return take_surface(role)
	# u zdí není místo: volně stojící stolek v prostoru místnosti
	var rect: Rect2 = room_rects[role]
	for tries in 60:
		var off := Vector2(_rng.randf_range(-rect.size.x * 0.5 + 1.2, rect.size.x * 0.5 - 1.2), _rng.randf_range(-rect.size.y * 0.5 + 1.2, rect.size.y * 0.5 - 1.2))
		if _center(role, ["table_low", "table_dining"][tries % 2], off, [0.0, 90.0][(tries / 2) % 2], true) != null:
			return take_surface(role)
	build_log.append("Nedosažitelné: v místnosti %s chybí místo na stopu." % role)
	return {"pos": Vector3(rect.get_center().x, 0.02, rect.get_center().y + 1.5), "rot": 0.0, "free": false}


func _floor_spot(role: String, size := 0.6, solid := true) -> Vector3:
	var rect: Rect2 = room_rects[role]
	for tries in 60:
		var p := Vector3(_rng.randf_range(rect.position.x + 1.0, rect.end.x - 1.0), 0, _rng.randf_range(rect.position.y + 1.0, rect.end.y - 1.0))
		var fp := Rect2(p.x - size * 0.5, p.z - size * 0.5, size, size)
		if _free(role, fp):
			# Flat set dressing reserves placement space but has no physics body.
			# Do not seal a doorway or evict furniture in the accessibility pass.
			if solid:
				_blocked[role].append(fp)
			else:
				_access[role].append(fp)
			return p
	return Vector3.INF


func _case_furnish() -> void:
	var fam: String = case_data["family"]
	if case_data["mechanism"] == "vyhled":
		_sight_setup(case_data["truth"]["place"])
	for r: String in case_data["roles"]:
		match r:
			"V":
				_against_wall(r, "chair_row", 2 if _rng.randf() < 0.5 else 3, 0.5)
				_against_wall(r, "trash_bin", 0, 0.15)
				_against_wall(r, "plant_dead", 1, 0.85)
				_against_wall(r, "sideboard" if case_data.pavilion=="hudba" else "vending_machine", 3, 0.2)
			"R":
				_center(r, "reception_counter", Vector2(0, -1.2), 0.0, true)
				_against_wall(r, "filing_cabinet", 0, 0.1)
				_against_wall(r, "filing_cabinet", 0, 0.9)
				_against_wall(r, "chair_row", 2, 0.5)
				_against_wall(r, "desk", 3, 0.5, true)
				_against_wall(r, "plant_dead", 1, 0.1)
			"O":
				_furnish_scene(r, fam)
			"S":
				_against_wall(r, "desk", 0, 0.3, true)
				_against_wall(r, "office_chair", 0, 0.62)
				_against_wall(r, "shelf_binders", 1, 0.2)
				_against_wall(r, "shelf_binders", 1, 0.8)
				_against_wall(r, "sofa", 2, 0.5)
				_against_wall(r, "sideboard", 3, 0.3, true)
			"L":
				var venue:String=case_data.pavilion
				if venue!="hudba":_against_wall(r, "records_shelf" if venue=="zasobovani" else "locker_bank", 0, 0.15)
				if venue!="hudba":_against_wall(r,"filing_cabinet",0,.85)
				_against_wall(r, "sideboard" if venue=="hudba" else "kitchen_counter", 1, 0.3, true)
				_against_wall(r, "sideboard" if venue=="hudba" else "cardboard_box", 1, 0.9)
				_against_wall(r, "instrument_trolley" if venue=="prijem" else "sideboard", 2, 0.75, true)
				_center(r, "workbench" if venue=="provoz" else "table_dining", Vector2(1.3, 0.0), 90.0)
			"A":
				for t in [0.15, 0.5, 0.85]:
					_against_wall(r, "records_shelf", 0, t)
				_against_wall(r, "filing_cabinet", 1, 0.1)
				_against_wall(r, "filing_cabinet", 1, 0.25)
				_center(r, "table_dining", Vector2(0, 1.2), 0.0, true)
				_against_wall(r, "cardboard_box", 3, 0.7)
			"T":
				_against_wall(r, "electric_panel", 0, 0.3)
				_against_wall(r, "workbench", 1, 0.4, true)
				_against_wall(r, "janitor_shelf_tools", 2, 0.5)
				_against_wall(r, "oil_drum", 3, 0.15)
				_against_wall(r, "oil_drum", 3, 0.3)
			"X":
				if case_data.pavilion=="zasobovani":continue
				_center(r, "table_dining", Vector2(-0.65, 0), 90.0, true)
				_center(r, "table_dining", Vector2(0.65, 0), 90.0, true)
				for z in [-1.0, 0.0, 1.0]:
					_center(r, "chair", Vector2(-1.6, z), 90.0)
					_center(r, "chair", Vector2(1.6, z), -90.0)
				_against_wall(r, "sideboard", 0, 0.5, true)


## Doplňkové vybavení podle role místnosti – aby místnosti nepůsobily prázdně.
## Každý kus se staví jen na volné místo u zdi (kontrola půdorysu, dveří a oken).
const DRESS := {
	"V": ["radiator", "chair_row", "plant_dead", "trash_bin", "wheelchair", "sideboard", "bio_bin", "cardboard_box"],
	"R": ["radiator", "shelf_binders", "filing_cabinet", "office_chair", "trash_bin", "plant_dead", "cardboard_box", "table_low"],
	"O": ["radiator", "filing_cabinet", "shelf_binders", "trash_bin", "plant_dead", "cardboard_box", "chair", "iv_stand"],
	"S": ["radiator", "locker_bank", "table_dining", "chair", "chair", "fridge", "trash_bin", "plant_dead", "iv_stand"],
	"L": ["radiator", "bio_bin", "scale_weight", "iv_stand", "filing_cabinet", "trash_bin", "office_chair", "shelf_binders"],
	"A": ["records_shelf", "records_shelf", "cardboard_box", "cardboard_box", "filing_cabinet", "chair", "trash_bin"],
	"T": ["janitor_shelf", "janitor_shelf_note", "oil_drum_blue", "mop_bucket", "cardboard_box", "cardboard_box", "workbench"],
	"X": ["radiator", "chair_row", "sideboard", "plant_dead", "trash_bin", "shelf_binders", "table_low"],
}
const DRESS_SURFACE := ["sideboard", "table_low", "table_dining", "workbench", "desk"]


func _case_dress() -> void:
	var stations=preload("res://scripts/cases/period_stations.gd").new()
	stations.service(self)
	if public_hall:stations.islands(self)
	for r: String in case_data["roles"]:
		var list: Array = DRESS.get(r, [])
		for model: String in list:
			if case_data.pavilion=="hudba" and model in ["locker_bank","fridge","filing_cabinet","scale_weight","office_chair","bio_bin","trash_bin"]:continue
			if case_data.pavilion=="provoz" and model in ["fridge","locker_bank","plant_dead"]:continue
			if case_data.pavilion=="zasobovani" and r=="X" and model in ["chair_row","plant_dead","table_low"]:continue
			if model in ["bio_bin","wheelchair","iv_stand","scale_weight"] and case_data.pavilion!="prijem":
				continue
			for tries in 10:
				if _against_wall(r, model, _rng.randi() % 4, _rng.randf_range(0.05, 0.95), model in DRESS_SURFACE) != null:
					break


## Drobnosti na stolech, které zůstaly po stopách volné: lampa, monitor, krabička, papíry.
## Plochy se berou ze stejného seznamu jako stopy, takže leží přesně na desce.
func _case_tabletop() -> void:
	# Leave measured work surfaces available for portable finds.
	var scene_role:String=case_data.get("find_place","")
	var remaining:=2
	for s:Dictionary in _surfaces.get(scene_role,[]):
		if s.free and remaining>0 and s.model in ["desk","workbench","sideboard","nightstand","instrument_trolley","table_dining","gurney","kitchen_counter","table_low"]:
			s.site_reserved=true
			s.free=false
			s.keep=true
			remaining-=1
	for r: String in case_data["roles"]:
		for sfc: Dictionary in _surfaces[r]:
			if not sfc.free:
				continue
			var p: Vector3 = sfc.pos
			var angle: float = sfc.rot
			if r=="X" and case_data.pavilion=="zasobovani":
				var loading:=Geo.node(self,p,angle)
				var h:=.14+.022*posmod(hash(p),4)
				Geo.box(loading,Vector3(.21,h,.168),Vector3.UP*h*.5,Mats.wood())
				Geo.box(loading,Vector3(.054,.002,.17),Vector3(.031,h+.001,0),Mats.sheet())
				Geo.box(loading,Vector3(.087,.046,.003),Vector3(-.051,h*.58,.085),Mats.sheet())
				sfc.free=false
				sfc.keep=true
				continue
			match _rng.randi_range(0,4):
				0:
					Props.spawn(self,"tin_box",p,angle,false)
				1:
					var lamp := Props.spawn(self,"desk_lamp",p,angle+90,false)
					lamp.scale = Vector3.ONE*.66
				_:
					# Each sheet stays inside this verified patch, even after its
					# individual rotation and offset. The stack rests on its base sheet.
					var stack := Geo.node(self,p,angle)
					for k in _rng.randi_range(2,4):
						var width := .218 if k==0 else .19
						var offset := Vector3.ZERO if k==0 else Vector3(_rng.randf_range(-.004,.004),0,_rng.randf_range(-.004,.004))
						var turn := 0.0 if k==0 else _rng.randf_range(-2.0,2.0)
						Geo.paper(stack,offset+Vector3.UP*(.00035+k*.00035),turn,["paper_a.png","paper_b.png"][k%2],width)
						stack.set_meta("paper_count",k+1)
					stack.add_to_group("decorative_paper_stacks")
			sfc.free=false
			sfc.keep=true


## Místo ohledání podle rodiny případu (fotopokoj, dílna, kaple, salon, trakt, redakce).
func _furnish_scene(r: String, fam: String) -> void:
	match fam:
		"prazdne_misto":
			# dva bloky lavic se středovou uličkou (1,3 m) a uličkami u zdí
			for z in [-1.9, -0.5, 0.9]:
				for side in [-1,1]:
					var row := _center(r, "chair_row", Vector2(1.75*side, z), 0.0)
					if row:
						Fittings.music_stand(row,Vector3(0.77*side,0,0.24),8.0*side)
			_against_wall(r, "crucifix", 0, 0.5)
			_against_wall(r, "sideboard", 1, 0.2, true)
		"hlas_po_zaviraci_dobe":
			_against_wall(r, "workbench", 0, 0.25, true)
			_against_wall(r, "workbench", 0, 0.75, true)
			_against_wall(r, "janitor_shelf_tools", 1, 0.5)
			_against_wall(r, "locker_bank", 2, 0.4)
		"dve_cesty_voziku":
			_center(r, "linen_cart", Vector2(-1.0, 0.5), 20.0)
			_against_wall(r, "linen_cart", 0, 0.7)
			_against_wall(r, "gurney", 1, 0.3)
			_against_wall(r, "sideboard", 3, 0.5, true)
		"nedelni_vydani":
			_against_wall(r, "desk", 0, 0.3, true)
			_against_wall(r, "desk", 0, 0.75, true)
			_against_wall(r, "shelf_binders", 1, 0.5)
			_against_wall(r, "office_chair", 2, 0.5)
		_:
			_against_wall(r, "sofa", 0, 0.4)
			_against_wall(r, "table_low", 2, 0.5, true)
			_against_wall(r, "sideboard", 1, 0.6, true)
			_center(r, "chair", Vector2(1.2, -0.8), 200.0)


## Místo svědka: židle, cíl (výklenek) a paraván, který výhled skutečně zakrývá.
func _sight_setup(r: String) -> void:
	var rect: Rect2 = room_rects[r]
	var cx := rect.get_center().x
	var cz := rect.get_center().y
	var seat := Vector3(cx - 2.5, 0, cz + 2.2)
	var target := Vector3(cx + 2.2, 0, cz - 2.0)
	var dir := (target - seat).normalized()
	var mid := seat.lerp(target, 0.55)
	# odstranit blokace, které by kolidovaly (sedačka svědka má přednost)
	_blocked[r].append(Rect2(seat.x - 0.4, seat.z - 0.4, 0.8, 0.8))
	var ring := []
	for d: Vector2 in [Vector2(0.85, 0), Vector2(-0.85, 0), Vector2(0, 0.85), Vector2(0, -0.85)]:
		ring.append(Rect2(seat.x + d.x - 0.3, seat.z + d.y - 0.3, 0.6, 0.6))
	_stands[r].append(ring)
	Props.spawn(self, "chair", seat, rad_to_deg(atan2(dir.x, dir.z)))
	var screen_rot := rad_to_deg(atan2(dir.x, dir.z))
	if case_data.get("blocker", "") == "column":
		# sloup kůru: neprůhledný, s kolizí, od podlahy ke stropu
		_column(mid, 0.32)
		var crect := Rect2(mid.x - 0.55, mid.z - 0.55, 1.1, 1.1)
		_blocked[r].append(crect)
		_pad_extra[crect] = 0.2
	else:
		Props.spawn(self, "folding_screen", mid, screen_rot)
		_blocked[r].append(_footprint("folding_screen", mid, screen_rot, 0.2))
	seat_target = target + Vector3(0, 1.0, 0)
	seat_eye = Transform3D(Basis.looking_at(dir, Vector3.UP), seat + Vector3(0, 1.18, 0))
	# výklenek označí stará lampa na stojanu a stopy po nábytku
	Geo.decal(self, "decal_scuff.png", target + Vector3(0, 0.01, 0), Vector3(1.4, 0.4, 1.4))


# ================================================================ místa stop (nové spisy)
var _spot_nodes := {}   # id stopy -> uzel nábytku, na kterém leží


## Nábytek pro každé losované místo stopy se staví jako první (pevná stěna a poloha),
## takže „stejné místo“ ve dvou spisech je opravdu stejné fyzické místo.
func _case_spots() -> void:
	if String(case_data.get("type", "")) != "nove":
		return
	for e: Dictionary in case_data["evidence"]:
		if not e.has("spot_side"):
			continue
		if int(case_data.get("gen_version",0)) in [6,7,8,9] and public_hall and e.id=="entry":continue
		var n := _against_wall(e["room"], e["spot_model"], int(e["spot_side"]), float(e["spot_t"]), true)
		if not n and int(case_data.get("gen_version",0)) in [6,7,8,9]:
			# Check the same wall first. Never move a branch to another room.
			for i in 4:
				var side:=(int(e.spot_side)+i)%4
				for shift in [.12,-.12,.25,-.25,.4,-.4,.62,-.62]:
					var at:=float(e.spot_t)+float(shift)
					if at<.06 or at>.94:continue
					n=_against_wall(e.room,e.spot_model,side,at,true)
					if n:
						e.field_side=side
						break
				if n:break
		if n == null:
			build_log.append("Místo stopy %s (%s) se nepodařilo postavit" % [e["id"], e.get("spot_label", "")])
			continue
		_spot_nodes[e["id"]] = n


func _spot_surface(e: Dictionary) -> Dictionary:
	var n: Node3D = _spot_nodes.get(e["id"])
	if n == null:
		return {}
	for sfc: Dictionary in _surfaces[e["room"]]:
		if sfc.get("node") == n and sfc["free"]:
			sfc["free"] = false
			sfc["keep"] = true
			return sfc
	return {}


func _floor_at(role: String, frac: Array, size := 0.7) -> Vector3:
	var rect: Rect2 = room_rects[role]
	var p0 := Vector2(rect.position.x + rect.size.x * float(frac[0]), rect.position.y + rect.size.y * float(frac[1]))
	for rad in [0.0, 0.4, 0.8, 1.2, 1.6]:
		for k in 8:
			var p: Vector2 = p0 + Vector2(cos(k * TAU / 8.0), sin(k * TAU / 8.0)) * float(rad)
			var fp := Rect2(p.x - size * 0.5, p.y - size * 0.5, size, size)
			if _free(role, fp):
				_blocked[role].append(fp)
				return Vector3(p.x, 0, p.y)
			if rad == 0.0:
				break
	return Vector3.INF


# ================================================================ průchodnost
## Ověří, že se hráč od dveří dostane ke každé stopě a pracovní ploše. Kde ne,
## odebere nejbližší ozdobný kus nábytku (nikdy ne ten, na kterém leží stopa).
func _case_access() -> void:
	for r: String in case_data["roles"]:
		var removed := 0
		for pass_i in 40:
			var bad := _unreachable(r)
			if bad.is_empty():
				break
			var target: Vector2 = (bad[0] as Array)[0].get_center()
			var best := -1
			# deska bez stopy, ke které se nedá přistoupit, se raději odebere celá
			var owner: Variant = (bad[0] as Array)[-1]
			if owner is Node3D and is_instance_valid(owner) and not _holds_something(r, owner):
				for i in _placed[r].size():
					if _placed[r][i][1] == owner:
						best = i
				_stands[r].erase(bad[0])
				if best < 0:
					continue
			var best_d := INF
			for i in (_placed[r].size() if best < 0 else 0):
				var it: Array = _placed[r][i]
				if not is_instance_valid(it[1]) or _holds_something(r, it[1]) or it[2] in KEEP_MODELS:
					continue
				var d: float = (it[0] as Rect2).get_center().distance_to(target)
				if d < best_d:
					best_d = d
					best = i
			if best < 0:
				break
			var it2: Array = _placed[r][best]
			_blocked[r].erase(it2[0])
			for sfc: Dictionary in _surfaces[r].duplicate():
				if sfc.get("node") == it2[1]:
					_surfaces[r].erase(sfc)
			(it2[1] as Node3D).queue_free()
			_placed[r].remove_at(best)
			removed += 1
		if removed > 0:
			build_log.append("Průchodnost %s: odebráno %d kusů nábytku" % [r, removed])
		if not _unreachable(r).is_empty():
			_raster_dump = OS.get_environment("RASTER_DEBUG") != ""
			_unreachable(r)
			_raster_dump = false
			push_warning("Nedosažitelné místo v %s: %s (místnost %s)" % [r, str(_unreachable(r)), room_rects[r]])
			build_log.append("Nedosažitelné místo v %s" % r)


const KEEP_MODELS := ["reception_counter", "exam_table"]
var _raster_dump := false


func _holds_something(r: String, n: Node3D) -> bool:
	for sfc: Dictionary in _surfaces[r]:
		if sfc.get("node") == n and sfc.get("keep", false):
			return true
	return false


## Seznam míst (skupin obdélníků), na která se z dveří místnosti nedá dojít.
func _unreachable(r: String) -> Array:
	var g := 0.2
	var rect: Rect2 = room_rects[r]
	var inner := rect.grow(-0.4)
	var stand_rects := {}
	for grp: Array in _stands[r]:
		for sr: Variant in grp:
			if sr is Rect2:
				stand_rects[sr] = true
	var blockers := []
	for b: Rect2 in _blocked[r]:
		if not stand_rects.has(b):
			blockers.append(b.grow(0.28 - float(_pad_extra.get(b, 0.0))))
	var nx := int(inner.size.x / g) + 1
	var nz := int(inner.size.y / g) + 1
	var free := PackedByteArray()
	free.resize(nx * nz)
	# Rasterise obstacles only within their own row spans. Keep Rect2.has_point
	# at the edges so half-open bounds agree even on a float32 grid line.
	free.fill(1)
	for b:Rect2 in blockers:
		var lo:=Vector2i(((b.position-inner.position)/g).floor())-Vector2i.ONE
		var hi:=Vector2i(((b.end-inner.position)/g).ceil())+Vector2i.ONE
		for zi in range(maxi(lo.y,0),mini(hi.y,nz)):
			for xi in range(maxi(lo.x,0),mini(hi.x,nx)):
				if b.has_point(inner.position+Vector2(xi*g,zi*g)):free[zi*nx+xi]=0
	var seen:=PackedByteArray()
	seen.resize(nx*nz)
	var queue:Array[int]=[]
	for dp:Vector3 in room_doors[r]:
		var centre:=Vector2(dp.x,dp.z)
		var cell:=Vector2i((centre-inner.position)/g)
		for zi in range(maxi(cell.y-5,0),mini(cell.y+6,nz)):
			for xi in range(maxi(cell.x-5,0),mini(cell.x+6,nx)):
				var k:=zi*nx+xi
				if free[k] and not seen[k] and (inner.position+Vector2(xi*g,zi*g)).distance_to(centre)<.75:
					seen[k]=1
					queue.append(k)
	if r == "V":
		var sp := Vector2(spawn.origin.x, spawn.origin.z)
		var si := Vector2i(roundi((sp.x - inner.position.x) / g), roundi((sp.y - inner.position.y) / g))
		if si.x >= 0 and si.y >= 0 and si.x < nx and si.y < nz:
			seen[si.y * nx + si.x] = 1
			queue.append(si.y * nx + si.x)
	var qi := 0
	while qi < queue.size():
		var c := queue[qi]
		qi += 1
		# Queue flattened neighbours directly. No four-element Array allocation per cell.
		var col:=c % nx
		if col>0 and free[c-1] and not seen[c-1]:
			seen[c-1]=1
			queue.append(c-1)
		if col+1<nx and free[c+1] and not seen[c+1]:
			seen[c+1]=1
			queue.append(c+1)
		if c>=nx and free[c-nx] and not seen[c-nx]:
			seen[c-nx]=1
			queue.append(c-nx)
		if c+nx<free.size() and free[c+nx] and not seen[c+nx]:
			seen[c+nx]=1
			queue.append(c+nx)
	if _raster_dump:
		var txt := ""
		for zi in nz:
			var row := ""
			for xi in nx:
				var pt := inner.position + Vector2(xi * g, zi * g)
				var ch := "#" if free[zi * nx + xi] == 0 else ("o" if seen[zi * nx + xi] == 1 else ".")
				for grp: Array in _stands[r]:
					for sr: Variant in grp:
						if sr is Rect2 and sr.has_point(pt):
							ch = "S" if ch != "#" else "X"
				row += ch
			txt += row + "\n"
		print("RASTER %s\n%s" % [r, txt])
		for dp: Vector3 in room_doors[r]:
			print("dveře ", dp)
	var bad := []
	for grp: Array in _stands[r]:
		var ok := false
		for sr: Variant in grp:
			if not sr is Rect2:
				continue
			for zi in nz:
				for xi in nx:
					if seen[zi * nx + xi] == 1 and sr.has_point(inner.position + Vector2(xi * g, zi * g)):
						ok = true
						break
				if ok:
					break
			if ok:
				break
		if not ok:
			if _raster_dump:
				for sr: Variant in grp:
					if sr is Rect2:
						var inside := 0
						var seen_n := 0
						for zi in nz:
							for xi in nx:
								if sr.has_point(inner.position + Vector2(xi * g, zi * g)):
									print("   buňka x%d z%d free %d seen %d" % [xi, zi, free[zi * nx + xi], seen[zi * nx + xi]])
									inside += 1
									seen_n += int(seen[zi * nx + xi])
						print("stání %s: buněk %d, dosažených %d" % [sr, inside, seen_n])
			bad.append(grp)
	return bad


# ================================================================ orientační body
## Každý pavilon má vlastní poznávací znaky, aby si hráč mapy nepletl:
## příjem = skleněná přepážka a výstava fotografií, provoz = ústředna a kabelové lávky,
## zásobování = výdejní okno, značené trasy a regály, hudba = lavice, kůr a sloupy.
## Each loop is environmental room tone. Investigative recordings use a separate player.
var _room_ambience: AudioStreamPlayer3D

func _exit_tree() -> void:
	# Leave the reusable WAV in GameState, never its position-dependent voice.
	if is_instance_valid(_room_ambience):
		_room_ambience.stop()
		_room_ambience.stream = null
		_room_ambience = null

func _pavilion_sound(role: String, sound_name: String, height: float) -> void:
	if not room_rects.has(role):
		return
	var rect: Rect2 = room_rects[role]
	var source := AudioStreamPlayer3D.new()
	var stream := GameState.sound(sound_name) as AudioStreamWAV
	if not stream:
		source.free()
		return
	_room_ambience = source
	source.stream = stream
	source.bus = "Ambient"
	source.unit_size = 1.5
	source.max_distance = 13.0
	source.volume_db = -12.0
	source.position = Vector3(rect.get_center().x, height, rect.position.y + 0.3)
	add_child(source)
	source.play()

func _case_landmarks() -> void:
	match String(case_data.get("pavilion", "")):
		"prijem":
			_glass_partition("R")
			_pavilion_sound("R", "admissions_clock", 1.9)
			for r: String in ["V", "R", "S"]:
				if _active(r):
					_exhibition(r, 2 if r == "V" else 1)
		"provoz":
			var booth := _switchboard("S" if _active("S") else "R")
			_pavilion_sound(booth, "exchange_fan", 1.1)
			for r: String in ["V", "R", "S", "O"]:
				if _active(r):
					_cable_tray(r)
		"zasobovani":
			var hatch_room := _handover_window("R")
			_pavilion_sound(hatch_room, "stores_vent", 2.3)
			for r: String in ["V", "R", "S"]:
				if _active(r):
					_route_stripes(r)
			for r: String in ["S", "T", "A"]:
				if _active(r):
					_against_wall(r, "linen_cart", _rng.randi() % 4, _rng.randf_range(0.2, 0.8))
					_against_wall(r, "records_shelf", _rng.randi() % 4, _rng.randf_range(0.15, 0.85))
		"hudba":
			_choir("O")
			_chapel_notice("X")
			_pavilion_sound("X", "chapel_air", 2.5)
			for r: String in ["V", "R"]:
				if _active(r):
					for t in [0.3, 0.7]:
						_against_wall(r, "chair_row", 2 + (_rng.randi() % 2), t)


var _localized_signs := {}

func _localized_sign(parent: Node, key: String, pos: Vector3, rot: Vector3, size: int, pixel := 0.0022, tint := Color(0.08, 0.08, 0.08)) -> void:
	var label := Geo.label(parent, tr(key), pos, rot, size, pixel, tint)
	_localized_signs[label] = key

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		for label: Label3D in _localized_signs:
			if is_instance_valid(label):
				label.text = tr(_localized_signs[label])

func _column(p: Vector3, radius: float) -> void:
	var stone := Mats.pbr("concrete", 0.6, true, Color(0.86, 0.83, 0.76))
	Geo.cyl(self, radius, H, Vector3(p.x, H * 0.5, p.z), stone, Vector3.ZERO, 16)
	Geo.box(self, Vector3(radius * 2.6, 0.18, radius * 2.6), Vector3(p.x, 0.09, p.z), stone)
	Geo.box(self, Vector3(radius * 2.6, 0.22, radius * 2.6), Vector3(p.x, H - 0.11, p.z), stone)
	Geo.collider(self, Vector3(radius * 2.0, H, radius * 2.0), Vector3(p.x, H * 0.5, p.z))


func _photo_mat(i: int) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://assets/ui/vystava_%d.png" % (i % 6 + 1))
	m.roughness = 0.6
	return m


## Výstava: řada zarámovaných sépiových fotografií se štítkem na zdi.
func _exhibition(r: String, count: int) -> void:
	for k in count:
		var spot := _wall_spot(r, 1.9, 0.06, true)
		var pos: Vector3 = spot[0]
		var rot: float = spot[1]
		var b := Basis(Vector3.UP, deg_to_rad(rot))
		var fwd := b * Vector3(0, 0, 1)
		var right := b * Vector3(1, 0, 0)
		var wall_p := pos - fwd * 0.03
		for j in 3:
			var c := wall_p + right * ((j - 1) * 0.62) + Vector3(0, 1.55, 0)
			Geo.box(self, Vector3(0.52, 0.42, 0.03), c, Mats.dark_metal(), Vector3(0, rot, 0), false)
			Geo.box(self, Vector3(0.46, 0.345, 0.006), c + fwd * 0.016, _photo_mat(k * 3 + j), Vector3(0, rot, 0), false)
		_localized_sign(self, "sign.exhibition", wall_p + Vector3(0, 1.98, 0) + fwd * 0.02, Vector3(0, rot, 0), 44)


## Skleněná přepážka nad recepčním pultem (Prosklená čekárna i Výstavní chodba).
func _glass_partition(r: String) -> void:
	if not _active(r):
		return
	var rect: Rect2 = room_rects[r]
	var c := Vector3(rect.get_center().x, 0, rect.get_center().y - 1.2)
	var fp := _footprint("reception_counter", c, 0.0, 0.0)
	var z := fp.position.y + fp.size.y - 0.12
	var w := fp.size.x - 0.2
	var cx := fp.get_center().x
	Fittings.reception(self, Vector3(cx,0,z), w)
	# Two fixed panes flank the shorter central pane above the document slot.
	for x in [-w / 3.0, w / 3.0]:
		Geo.collider(self, Vector3(w / 3.0, .86, .024), Vector3(cx+x, 1.56, z), Vector3.ZERO, 2)
		Geo.box(self, Vector3(w / 3.0 - 0.018, 0.86, 0.012), Vector3(cx + x, 1.56, z), Mats.glass(), Vector3.ZERO, false)
	Geo.collider(self,Vector3(w / 3.0, .61, .024),Vector3(cx, 1.685, z),Vector3.ZERO,2)
	Geo.box(self, Vector3(w / 3.0 - 0.018, 0.61, 0.012), Vector3(cx, 1.685, z), Mats.glass(), Vector3.ZERO, false)
	Geo.box(self, Vector3(w / 3.0, 0.017, 0.023), Vector3(cx, 1.373, z), Mats.chrome(), Vector3.ZERO, false)
	Geo.box(self, Vector3(0.56, 0.018, 0.31), Vector3(cx, 1.116, z), Mats.dark_metal(), Vector3.ZERO, false)
	Geo.sign_plate(self, tr("sign.records_slot"), Vector3(cx + w / 3.0, 1.56, z + 0.018), 0.0, 0.60, 0.106)
	for x in [-w * 0.5, -w / 6.0, w / 6.0, w * 0.5]:
		Geo.box(self, Vector3(0.04, 0.9, 0.05), Vector3(fp.get_center().x + x, 1.56, z), Mats.chrome())
	Geo.box(self, Vector3(w + 0.04, 0.05, 0.06), Vector3(fp.get_center().x, 2.0, z), Mats.chrome())
	_localized_sign(self, "sign.admissions", Vector3(fp.get_center().x, 2.16, z + 0.03), Vector3.ZERO, 52)
	landmark_focus = Vector3(fp.get_center().x, 1.3, z)
	landmark_eye = Vector3(fp.get_center().x + 1.6, 1.65, minf(z + 3.6, rect.end.y - 0.6))


## Telefonní ústředna: skříň s polem zdířek, šňůry a cedulka.
func _switchboard(r: String) -> String:
	if not _active(r):
		return r
	var spot := _wall_spot(r, 1.6, 0.5, false, true)
	if spot.is_empty():
		# Crowded projection room. Keep doors clear and move the fan with the console.
		var state := _rng.state
		for option: String in ["R","O","V"]:
			if option == r or not _active(option):continue
			spot = _wall_spot(option, 1.6, 0.5, false, true)
			if not spot.is_empty():
				r = option
				break
		_rng.state = state
		if spot.is_empty():
			push_warning("No clear wall for the exchange in "+r)
			return r
	var pos: Vector3 = spot[0]
	var rot: float = spot[1]
	var b := Basis(Vector3.UP, deg_to_rad(rot))
	var fwd := b * Vector3(0, 0, 1)
	var right := b * Vector3(1, 0, 0)
	Props.spawn(self, "switchboard", pos, rot, false)
	var patch := Geo.node(self, pos, rot)
	Fittings.operator(patch)
	var cord_materials := [Mats.rubber(), Mats.solid(Color(0.30, 0.095, 0.065), 0.68)]
	for k in 6:
		# Use the original three random draws per cord to preserve the room decoration seed.
		var col := roundi((_rng.randf_range(-0.6, 0.6) + 0.6) / 0.133)
		var row := roundi((_rng.randf_range(-0.36, 0.36) + 0.36) / 0.18)
		var socket := Vector3(-0.60 + col * 0.133, 1.04 + row * 0.18, -0.035)
		var jack := Vector3(_rng.randf_range(-0.7, 0.7), 0.822, 0.10)
		var cord: Material = cord_materials[k % 2]
		Geo.cyl(patch, 0.013, 0.065, socket + Vector3(0, 0, 0.015), cord, Vector3(90, 0, 0), 10)
		var a := socket + Vector3(0, 0, 0.048)
		var bend := Vector3(a.x, minf(a.y, jack.y) - 0.04, 0.31)
		var previous := a
		for step in range(1, 7):
			var t := step / 6.0
			var point := a.bezier_interpolate(a + Vector3(0, -0.06, 0.10), bend, jack, t)
			var direction := point - previous
			var segment := Geo.cyl(patch, 0.0045, direction.length(), (point + previous) * 0.5, cord, Vector3.ZERO, 7)
			segment.quaternion = Quaternion(Vector3.UP, direction.normalized())
			previous = point
	_localized_sign(self, "sign.exchange", pos - fwd * 0.09 + Vector3(0, 2.07, 0), Vector3(0, rot, 0), 60)
	landmark_focus = pos + Vector3(0, 1.3, 0)
	landmark_eye = pos + fwd * 3.0 + right * 1.3 + Vector3(0, 1.65, 0)
	Geo.collider(self, Vector3(1.6, 2.0, 0.5), pos + Vector3(0, 1.0, 0), Vector3(0, rot, 0))
	_add_access(r, pos + fwd * 0.75)
	return r


func _add_access(r: String, p: Vector3) -> void:
	_access[r].append(Rect2(p.x - 0.4, p.z - 0.4, 0.8, 0.8))


## Kabelová lávka pod stropem podél delší osy místnosti.
func _cable_tray(r: String) -> void:
	var rect: Rect2 = room_rects[r]
	var along_x := rect.size.x >= rect.size.y
	var off := _rng.randf_range(-1.2, 1.2)
	var y := H - 0.32
	var len := (rect.size.x if along_x else rect.size.y) - 0.4
	var c := Vector3(rect.get_center().x + (0.0 if along_x else off), y, rect.get_center().y + (off if along_x else 0.0))
	var rot := Vector3(0, 0 if along_x else 90, 0)
	var metal := Mats.metal_cream()
	Geo.box(self, Vector3(len, 0.02, 0.32), c, metal, rot, false)
	for s in [-1, 1]:
		var side := Vector3(0, 0.04, 0.16 * s) if along_x else Vector3(0.16 * s, 0.04, 0)
		Geo.box(self, Vector3(len, 0.08, 0.012), c + side, metal, rot, false)
	for k in 3:
		var cs := Vector3(0, 0.025, -0.1 + k * 0.1) if along_x else Vector3(-0.1 + k * 0.1, 0.025, 0)
		Geo.cyl(self, 0.022, len, c + cs, Mats.solid([Color(0.12, 0.12, 0.12), Color(0.35, 0.1, 0.08), Color(0.15, 0.2, 0.3)][k]), Vector3(0, 0, 90) if along_x else Vector3(90, 0, 0), 6)


## Výdejní okno: zeď s otvorem, pultík a cedule „VÝDEJ“.
func _handover_window(r: String) -> String:
	if not _active(r):
		return r
	# A wall fixture must never turn into a freestanding obstacle on a busy floor.
	var spot := _wall_spot(r, 1.5, 0.45, false, true)
	if spot.is_empty():
		var state := _rng.state
		for option: String in ["S", "L", "V", "T"]:
			if not _active(option):continue
			spot = _wall_spot(option, 1.5, 0.45, false, true)
			if not spot.is_empty():
				r = option
				break
		_rng.state = state
		if spot.is_empty():
			push_warning("No clear wall for the dispatch hatch")
			build_log.append("No clear wall for the dispatch hatch")
			return r
	var pos: Vector3 = spot[0]
	var rot: float = spot[1]
	var b := Basis(Vector3.UP, deg_to_rad(rot))
	var fwd := b * Vector3(0, 0, 1)
	var wall := pos - fwd * 0.12
	var wm := Mats.metal_cream()
	Geo.box(self, Vector3(1.5, 0.95, 0.12), wall + Vector3(0, 0.475, 0), wm, Vector3(0, rot, 0))
	Geo.box(self, Vector3(1.5, 0.55, 0.12), wall + Vector3(0, 2.2, 0), wm, Vector3(0, rot, 0))
	Geo.box(self, Vector3(0.12, 1.0, 0.12), wall + b * Vector3(-0.69, 1.45, 0), wm, Vector3(0, rot, 0))
	Geo.box(self, Vector3(0.12, 1.0, 0.12), wall + b * Vector3(0.69, 1.45, 0), wm, Vector3(0, rot, 0))
	Geo.box(self, Vector3(1.4, 0.04, 0.42), pos + Vector3(0, 0.97, 0), Mats.wood(), Vector3(0, rot, 0))
	Geo.box(self, Vector3(1.26, 0.92, 0.04), wall + Vector3(0, 1.45, 0) - fwd * 0.05, Mats.dark_metal(), Vector3(0, rot, 0), false)
	var hatch := Geo.node(self, wall, rot)
	Fittings.dispatch(hatch)
	Fittings.overhead_stock(hatch)
	var painted_steel := Mats.pbr("metal_green", 1.2, false, Color(0.60, 0.70, 0.64), 0.76)
	for i in 12:
		Geo.box(hatch, Vector3(1.23, 0.055, 0.024), Vector3(0, 1.24 + i * 0.058, -0.02), painted_steel, Vector3(-12, 0, 0), false)
	for x in [-0.62, 0.62]:
		Geo.box(hatch, Vector3(0.035, 0.88, 0.047), Vector3(x, 1.48, 0.016), Mats.dark_metal())
	Geo.box(hatch, Vector3(0.19, 0.029, 0.033), Vector3(0, 1.265, 0.023), Mats.chrome())
	Geo.sign_plate(hatch, tr("sign.delivery_book"), Vector3(0, 0.69, 0.072), 0.0, 0.87, 0.14)
	_localized_sign(self, "sign.goods", wall + Vector3(0, 2.3, 0) + fwd * 0.07, Vector3(0, rot, 0), 46)
	landmark_focus = pos + Vector3(0, 1.3, 0)
	landmark_eye = pos + fwd * 3.2 + b * Vector3(1.4, 0, 0) + Vector3(0, 1.65, 0)
	Geo.collider(self, Vector3(1.5, 2.5, 0.45), pos + Vector3(0, 1.25, 0), Vector3(0, rot, 0))
	_add_access(r, pos + fwd * 0.7)
	return r


## Barevné trasy na podlaze (žlutá příjem, modrá výdej) ke dveřím místnosti.
func _route_stripes(r: String) -> void:
	var rect: Rect2 = room_rects[r]
	var c := Vector3(rect.get_center().x, 0.004, rect.get_center().y)
	var cols := [Color(0.85, 0.7, 0.12), Color(0.15, 0.35, 0.7)]
	for k in 2:
		var dp: Vector3 = room_doors[r][k % room_doors[r].size()]
		var a := c + Vector3((k - 0.5) * 0.5, 0, (k - 0.5) * 0.5)
		var bp := Vector3(dp.x, 0.004, dp.z) + Vector3((k - 0.5) * 0.4, 0, (k - 0.5) * 0.4)
		var m := Mats.solid(cols[k], 0.9)
		# dva pravoúhlé úseky
		var mid := Vector3(bp.x, 0.004 + k * 0.001, a.z)
		for seg in [[a, mid], [mid, bp]]:
			var s0: Vector3 = seg[0]
			var s1: Vector3 = seg[1]
			var l := s0.distance_to(s1)
			if l < 0.1:
				continue
			var rot := Vector3(0, 0 if absf(s1.x - s0.x) > absf(s1.z - s0.z) else 90, 0)
			if k == 0:
				var across := Vector3.FORWARD if rot.y == 0 else Vector3.RIGHT
				for track in [-0.28, 0.28]:
					Geo.box(self,Vector3(l,0.0015,0.039),(s0+s1)*0.5+across*track,Mats.solid(Color(0.19,0.18,0.15),0.94),rot,false)
			Geo.box(self, Vector3(l + 0.12, 0.003, 0.12), (s0 + s1) * 0.5 + Vector3(0, k * 0.001, 0), m, rot, false)


## Kůr: dřevěné stupně u zdi, lavice a dva sloupy.
func _choir(r: String) -> void:
	if not _active(r):
		return
	var rect: Rect2 = room_rects[r]
	for side in [0, 1, 2, 3]:
		var w := 3.2
		var d := 1.3
		var pos: Vector3
		var rot := 0.0
		match side:
			0: pos = Vector3(rect.get_center().x, 0, rect.position.y + BACK + d * 0.5)
			1:
				pos = Vector3(rect.get_center().x, 0, rect.end.y - BACK - d * 0.5)
				rot = 180.0
			2:
				pos = Vector3(rect.position.x + BACK + d * 0.5, 0, rect.get_center().y)
				rot = 90.0
			3:
				pos = Vector3(rect.end.x - BACK - d * 0.5, 0, rect.get_center().y)
				rot = -90.0
		var fw := w if side < 2 else d
		var fd := d if side < 2 else w
		var fp := Rect2(pos.x - fw * 0.5, pos.z - fd * 0.5, fw, fd)
		if not _free(r, fp) or _window_hit(r, fp, 0.5):
			continue
		var b := Basis(Vector3.UP, deg_to_rad(rot))
		var wood := Mats.wood()
		Geo.box(self, Vector3(w, 0.22, d), pos + Vector3(0, 0.11, 0), wood, Vector3(0, rot, 0))
		Geo.box(self, Vector3(w, 0.22, d * 0.5), pos + b * Vector3(0, 0.33, -d * 0.25), wood, Vector3(0, rot, 0))
		Geo.collider(self, Vector3(w, 0.44, d), pos + Vector3(0, 0.22, 0), Vector3(0, rot, 0))
		Geo.box(self, Vector3(0.05, 0.9, 0.05), pos + b * Vector3(w * 0.5 - 0.1, 0.89, d * 0.45), Mats.dark_metal(), Vector3(0, rot, 0))
		for x in [-0.85, 0.65]:
			Fittings.music_stand(self, pos + b * Vector3(x,0.22,0.26), rot)
		_blocked[r].append(fp.grow(0.1))
		landmark_focus = pos + Vector3(0, 0.9, 0)
		landmark_eye = pos + b * Vector3(-1.9, 0, 3.6) + Vector3(0, 1.75, 0)
		break


## A wall-mounted hymn board gives the chapel a landmark even on plans with no space for a dais.
func _chapel_notice(role: String) -> void:
	if not _active(role):
		return
	var rect: Rect2 = room_rects[role]
	for side in 4:
		for fraction in [0.26, 0.74]:
			var pos := Vector3.ZERO
			var turn := [0, 180, 90, -90][side] as int
			if side < 2:
				pos = Vector3(rect.position.x + rect.size.x * fraction, 0, rect.position.y + 0.16 if side == 0 else rect.end.y - 0.16)
			else:
				pos = Vector3(rect.position.x + 0.16 if side == 2 else rect.end.x - 0.16, 0, rect.position.y + rect.size.y * fraction)
			var footprint := Rect2(Vector2(pos.x, pos.z) - Vector2(0.35, 0.07) if side < 2 else Vector2(pos.x, pos.z) - Vector2(0.07, 0.35), Vector2(0.7, 0.14) if side < 2 else Vector2(0.14, 0.7))
			if not _free_wall(role, footprint) or _window_hit(role, footprint, 0.12):
				continue
			var board := Geo.node(self, pos, turn)
			Fittings.organ(board)
			if not landmark_eye.is_finite():
				landmark_eye = board.to_global(Vector3(0.52, 1.65, 2.35))
				landmark_focus = board.to_global(Vector3(0, 1.83, 0))
			return


# ================================================================ stopy
func _case_evidence() -> void:
	if public_hall:
		# A physical register or original already belonging to this file.
		var pool:Array = case_data.evidence.filter(func(e):return e.room in ["V","R"] and e.kind == "doc" and e.id != "soupis" and e.id not in ["duty_copy","returns"])
		if int(case_data.get("gen_version",0)) in [6,7,8,9]:pool=pool.filter(func(e):return e.id=="entry")
		if pool.size():
			var candidate:Dictionary=pool[int(case_data.get("layout_seed",0))%pool.size()]
			hall_record = candidate.id
			candidate.field_location = "hall.record."+case_data.pavilion
	var manifest := preload("res://scripts/cases/scene_manifest.gd").build(case_data)
	for e: Dictionary in case_data["evidence"]:
		var role: String = e["room"]
		# Old saves may retain the display annotation from a prior hall layout.
		if e.id!=hall_record and String(e.get("field_location","")).begins_with("hall.record."):
			e.erase("field_location")
		var node := Evidence.new()
		node.configure(preload("res://scripts/cases/evidence_text.gd").view(case_data, e))
		match String(e["kind"]):
			"terminal":
				var t := _wall_spot(role, 0.69, 0.49)
				node.position = t[0]
				node.rotation_degrees.y = t[1]
			"phone":
				var t := _wall_spot(role, 0.4, 0.1, true)
				var facing := Vector3(sin(deg_to_rad(t[1])), 0, cos(deg_to_rad(t[1])))
				node.position = t[0] - facing * 0.075 + Vector3(0, 1.35, 0)
				node.rotation_degrees.y = t[1]
			"sample" when e.has("floor_pos"):
				var sp := _floor_at(role, e["floor_pos"])
				if sp == Vector3.INF:
					build_log.append("Nedosažitelné: krevní stopa %s nemá volnou podlahu" % e["id"])
					if case_data.has("layout_seed"): sp = _floor_spot(role,.57)
					if sp == Vector3.INF: sp = Vector3(room_rects[role].get_center().x, 0, room_rects[role].get_center().y)
				node.position = sp
				var ring2 := []
				for d: Vector2 in [Vector2(0.75, 0), Vector2(-0.75, 0), Vector2(0, 0.75), Vector2(0, -0.75)]:
					ring2.append(Rect2(sp.x + d.x - 0.3, sp.z + d.y - 0.3, 0.6, 0.6))
				_stands[role].append(ring2)
			"intro":
				node.queue_free()
				continue
			"sample":
				var sp := _floor_spot(role, 0.7)
				if sp == Vector3.INF:
					sp = _floor_spot(role, 0.45)
				if sp == Vector3.INF:
					var rc: Rect2 = room_rects[role]
					sp = Vector3(rc.get_center().x + 1.2, 0, rc.end.y - 1.1)
				node.position = sp
				var ring := []
				for d: Vector2 in [Vector2(0.75, 0), Vector2(-0.75, 0), Vector2(0, 0.75), Vector2(0, -0.75)]:
					ring.append(Rect2(sp.x + d.x - 0.3, sp.z + d.y - 0.3, 0.6, 0.6))
				_stands[role].append(ring)
			"seat":
				node.position = seat_eye.origin - Vector3(0, 1.18, 0)
			_:
				var s := _spot_surface(e) if e.has("spot_side") else {}
				if public_hall and e.id==hall_record and int(case_data.get("gen_version",0)) in [6,7,8,9]:
					s={"pos":public_hall.to_global(public_hall.file_point),"rot":0.0,"model":"desk"}
				if s.is_empty():
					if e.has("spot_side"):
						build_log.append("Stopa %s leží jinde než na svém místě (%s)" % [e["id"], e.get("spot_label", "")])
					s = take_surface(role)
				node.position = s["pos"]
				node.rotation_degrees.y = s["rot"]
				e.field_model=s.get("model","floor")
		if public_hall and e.id == hall_record:
			node.position = public_hall.to_global(public_hall.file_point)
			node.rotation.y = public_hall.rotation.y + PI * .5
		if String(case_data.get("lang",""))=="en" and (e.has("spot_side") or e.has("floor_pos")):
			var bounds:Rect2=room_rects[role]
			var relative:Vector2=(Vector2(node.position.x,node.position.z)-bounds.position)/bounds.size
			var ns: String = "north" if relative.y<.35 else ("south" if relative.y>.65 else "")
			var ew: String = "west" if relative.x<.35 else ("east" if relative.x>.65 else "")
			e.field_sector=ns+ew if ns+ew!="" else "centre"
			node.data=preload("res://scripts/cases/evidence_text.gd").view(case_data,e)
		var sheet=preload("res://scripts/cases/scene_manifest.gd")
		if e.kind=="sample":
			node.data=node.data.duplicate()
			node.data.variant=sheet.sequence(case_data,e.id)
			node.data.support=_floor_surface(role) if case_data.get("pavilion","")!="prijem" else "tile"
			node.data.site=int(case_data.get("map",0))
		if e.id=="predmet" and case_data.has("layout_seed"):
			for fact: Dictionary in e.facts:
				if fact.t=="recovered_tag":
					node.data=node.data.duplicate()
					node.data.counterfoil=fact.tag
					node.data.site=case_data.map
		if role==case_data.get("find_place",""):
			var marks:Dictionary=manifest.get("marks",{})
			if marks.has(e.id):
				node.data=node.data.duplicate()
				node.data.plate=marks[e.id]
		add_child(node)
		evidence_nodes[e["id"]] = node
	# klíčové předměty dispozice
	for it: String in Lib.PICKUP_ROOM:
		var role: String = Lib.PICKUP_ROOM[it]
		var needed := false
		for lk: Array in _plan()["links"]:
			if lk[2] == it and _active(lk[0]) and _active(lk[1]):
				needed = true
		if not needed:
			continue
		var s := take_surface(role)
		var pk := Pickup.new()
		pk.item_id = it
		pk.add_to_group("field_records")
		pk.set_meta(&"focus_radius",.085)
		pk.model = "key"
		pk.tag_color = Color(0.2, 0.45, 0.8) if it == "karta" else Color(0.85, 0.7, 0.2)
		pk.position = s["pos"]
		if OS.get_environment("SURF_DEBUG") == "1": print("PICK ", it, " ", s)
		pk.rotation_degrees.y = s["rot"]
		add_child(pk)
		pickup_nodes[it] = pk


## Místo u zdi pro stojící předmět (terminál, telefon). Vrací [pozice, natočení].
func _wall_spot(role: String, w: float, d: float, wall_mounted := false, require_wall := false) -> Array:
	var rect: Rect2 = room_rects[role]
	# Keep every previously successful placement and the RNG stream. For a required
	# fixture try finer offsets only after the old 13 cm steps have all failed.
	const COARSE_END := 160 + 4 * 51
	var fine_steps := ceili((maxf(rect.size.x, rect.size.y) - 1.6) * 100.0) if require_wall else 0
	for tries in COARSE_END + 4 * maxi(0, fine_steps - 1):
		# 1. průchod: střed zdí; 2. průchod: celá délka zdi; 3. průchod: menší volné místo před stopou
		var lo := 0.2 if tries < 40 else 0.04
		var front_d := 1.0 if tries < 110 else 0.6
		var side := tries % 4
		# Scan the remaining narrow gaps deterministically without changing
		# the sequence for other rooms when random sampling missed a valid fit.
		var t := _rng.randf_range(lo, 1.0 - lo) if tries < 160 else floorf((tries-160)*.25)*.02
		if tries >= COARSE_END:
			t = (1.0 + floorf((tries - COARSE_END) * .25)) / fine_steps
		var pos: Vector3
		var rot := 0.0
		var off := BACK + d * 0.5
		match side:
			0:
				pos = Vector3(lerpf(rect.position.x + 0.8, rect.end.x - 0.8, t), 0, rect.position.y + off)
				rot = 0.0
			1:
				pos = Vector3(lerpf(rect.position.x + 0.8, rect.end.x - 0.8, t), 0, rect.end.y - off)
				rot = 180.0
			2:
				pos = Vector3(rect.position.x + off, 0, lerpf(rect.position.y + 0.8, rect.end.y - 0.8, t))
				rot = 90.0
			_:
				pos = Vector3(rect.end.x - off, 0, lerpf(rect.position.y + 0.8, rect.end.y - 0.8, t))
				rot = -90.0
		var fw := w if side < 2 else d
		var fd := d if side < 2 else w
		var fp := Rect2(pos.x - fw * 0.5 - 0.02, pos.z - fd * 0.5 - 0.02, fw + 0.04, fd + 0.04)
		var ok := _free(role, fp) if not wall_mounted else _free_wall(role, fp)
		# před předmětem musí zůstat volné místo, kde hráč stojí (1 m)
		var facing := Vector3(sin(deg_to_rad(rot)), 0, cos(deg_to_rad(rot)))
		var front_c := pos + facing * (d * 0.5 + 0.05 + front_d * 0.5)
		var fw2 := 0.8 if side < 2 else front_d
		var fd2 := front_d if side < 2 else 0.8
		var front := Rect2(front_c.x - fw2 * 0.5, front_c.z - fd2 * 0.5, fw2, fd2)
		ok = ok and _free(role, front)
		if ok and not _window_hit(role, fp, 2.0):
			if not wall_mounted:
				_blocked[role].append(fp)
			_blocked[role].append(front)
			_stands[role].append([front])
			return [pos, rot]
	if require_wall:return []
	push_warning("Málo místa u zdi v %s" % role)
	build_log.append("Málo místa u zdi v %s" % role)
	return [Vector3(rect.get_center().x, 0, rect.get_center().y), 0.0]


## Drobnosti v prostoru: krabice, převržené židle, papíry, suť, střepy.
func _case_clutter() -> void:
	var effects=preload("res://scripts/cases/period_stations.gd").new()
	for r: String in case_data["roles"]:
		var n := 4 if r in ["V", "R"] else 6
		for i in n:
			var kind := _rng.randi() % 6
			if public_hall and (kind==5 or (kind==0 and case_data.pavilion!="zasobovani")):kind=6
			var size: float = [0.6, 1.9, 0.9, 0.8, 0.5, 0.5, 0.56][kind]
			var solid := kind in [0, 1, 5] # box, fallen chair, bin
			var p := _floor_spot(r, size, solid)
			if p == Vector3.INF:
				continue   # místo se nenašlo – raději nic, než aby se kusy prolínaly
			var cl: Node3D = null
			match kind:
				0:
					if public_hall and i%2==0:
						cl=Geo.node(self,p,_rng.randf_range(-20,20))
						effects.torn_box(cl,Vector3.ZERO)
						Geo.collider(cl,Vector3(.46,.33,.34),Vector3.UP*.165)
					else:cl = Props.spawn(self, "cardboard_box", p, _rng.randf_range(0, 360))
				1:
					cl = Props.spawn(self, "chair", p + Vector3(0, 0.2752, 0), _rng.randf_range(0, 360), true, {}, Vector3(-90, 0, 0))
				2:
					Props.spawn(self, "debris_pile", p + Vector3.UP * 0.0138, _rng.randf_range(0, 360), false)
				3:
					Props.spawn(self, "broken_glass", p, _rng.randf_range(0, 360), false)
				4:
					for k in 3:
						Geo.paper(self, p + Vector3(_rng.randf_range(-0.25, 0.25), 0.004 + k * 0.002, _rng.randf_range(-0.25, 0.25)), _rng.randf_range(0, 360), ["paper_a.png", "paper_b.png"][k % 2], 0.22)
				6:
					cl=Geo.node(self,p,_rng.randf_range(0,360))
					effects.floor_loss(cl,case_data.pavilion)
				_:
					cl = Props.spawn(self, "trash_bin", p, _rng.randf_range(0, 360))
			if solid and cl != null:
				_placed[r].append([Rect2(p.x - size * 0.5, p.z - size * 0.5, size, size), cl, "nepořádek"])


## Vypínače, zásuvky, hasicí přístroje, nástěnky, mřížky, hlásiče, skvrny – stejný
## mechanismus jako v příběhové nemocnici (s kontrolou kolizí každého kusu).
func _case_details() -> void:
	var d := LevelDetails.new(self)
	for r: String in case_data["roles"]:
		var rect: Rect2 = room_rects[r]
		d.rooms_override[r] = [rect.position.x, rect.position.y, rect.end.x, rect.end.y]
	d.openings_override = case_openings
	d.corridors = ["V"]
	d.rng.seed = int(case_data["seed"])
	# The last shelving pass can move a plate to either jamb after wall
	# decoration. Reserve the full span of both mounting positions now.
	for plate in _room_plates:
		var normal: Vector3 = plate.face
		var axis: Vector3 = plate.axis
		var size := axis.abs() * .84 + normal.abs() * .12 + Vector3.UP * .22
		for side: float in [-1.0, 1.0]:
			var center: Vector3 = plate.door + normal * .14 + axis * (side * 1.06) + Vector3.UP * 1.55
			d._reserve(AABB(center - size * .5, size))
	d.run(case_data["roles"])
	build_log.append("Detaily: %d vloženo, %d přeskočeno" % [d.placed, d.skipped])


var batch_stats := {}


## Výkon: statická geometrie každé místnosti se sloučí podle materiálu (méně vykreslovacích volání).
func _finish_pavilions() -> void:
	var pavilion: String = case_data.get("pavilion", "")
	if pavilion == "zasobovani":
		for room in ["R","S"]:
			if not _active(room): continue
			var rect: Rect2 = room_rects[room]
			var slots := 0
			for side in 4:
				for fraction in [0.23,0.74,0.51]:
					var turn: float = [0.0,180.0,90.0,-90.0][side]
					var pos := Vector3.ZERO
					if side < 2:
						pos = Vector3(rect.position.x + rect.size.x*fraction,0,rect.position.y+0.53 if side==0 else rect.end.y-0.53)
					else:
						pos = Vector3(rect.position.x+0.53 if side==2 else rect.end.x-0.53,0,rect.position.y + rect.size.y*fraction)
					var size_2d := Vector2(1.60,0.69) if side < 2 else Vector2(0.69,1.60)
					var footprint := Rect2(Vector2(pos.x,pos.z)-size_2d*0.5,size_2d)
					if not _rack_clear(room,footprint): continue
					var rack := Geo.node(self,pos,turn)
					Fittings.rack(rack)
					Fittings.sorting_frames(rack)
					Geo.collider(rack,Vector3(1.49,2.34,0.59),Vector3(0,1.17,0))
					_blocked[room].append(footprint)
					_placed[room].append([footprint,rack,"shipping_rack"])
					slots += 1
					if slots == 3: break
				if slots == 3: break
			# Independent storage bays occupy only floor patches outside the marked door approaches.
		for room in ["V","R"]:
			if not _active(room): continue
			var rect: Rect2 = room_rects[room]
			_free_standing_racks(room,rect)
	elif pavilion == "prijem":
		# Two short bench runs face the transaction windows across an open central aisle.
		for x in [-2.30,2.30]:
			var bench := _center("R","chair_row",Vector2(x,1.45),180.0)
			if not bench:
				for dz in [1.50,0.65,2.30,-0.35]:
					for dx in [x, x*0.72]:
						if _center("R","chair",Vector2(dx,dz),160.0 if x < 0 else 200.0): break
	if pavilion in ["zasobovani","prijem","hudba","provoz"]:
		_case_access()



# Keep a continuous sightline and a trolley lane from the centre to every
# service door. A 1.1 m swing clearance on its own allows racks across the aisle.
func _rack_clear(room: String, fp: Rect2) -> bool:
	if not _free(room,fp) or _window_hit(room,fp,2.4): return false
	var center: Vector2 = room_rects[room].get_center()
	for door: Vector3 in room_doors[room]:
		var end := Vector2(door.x,door.z)
		var approach := Rect2(center,Vector2.ZERO).expand(end).grow(.80)
		if fp.intersects(approach): return false
		if fp.intersects(Rect2(end,Vector2.ZERO).grow(1.32)): return false
	return true


func _free_standing_racks(room: String, rect: Rect2) -> void:
	# Try the original bays first, followed by rotated end bays. Do not touch
	# seeded clue positions, furniture supporting records or the game's RNG.
	var installed := 0
	for yaw in [90,0]:
		var size := Vector2(.76,1.62) if yaw==90 else Vector2(1.62,.76)
		for dx in [-2.4,2.4,-1.7,1.7,-2.98,2.98,-1.28,1.28]:
			for dz in [-2.1,1.75,-2.72,2.72,-1.4,1.4,2.30,-1.9]:
				var centre := rect.get_center()+Vector2(dx,dz)
				var fp := Rect2(centre-size*.5,size)
				if not _rack_clear(room,fp): continue
				var stand := Geo.node(self,Vector3(centre.x,0,centre.y),yaw)
				Fittings.rack(stand)
				Geo.collider(stand,Vector3(1.49,2.34,.59),Vector3(0,1.17,0))
				_blocked[room].append(fp)
				_placed[room].append([fp,stand,"shipping_rack"])
				installed += 1
				if installed==2: return


# The shelf layout is only known at the end of furnishing. Fit the whole
# plaque on the approach side of the doorway, never changing the walkable route.
func _fit_room_plates() -> void:
	for plate in _room_plates:
		var node: Node3D = plate.node
		var face: Vector3 = plate.face
		var tangent: Vector3 = plate.axis
		var origin: Vector3 = plate.door + face*.108 + Vector3.UP*1.55
		var best := INF
		for offset: float in [1.14,.978,-1.14,-.978]:
			var center := origin + tangent*offset
			var score := 0.0
			for block: Rect2 in _blocked[plate.room]:
				var rect := block.grow(.025)
				var volume := AABB(Vector3(rect.position.x,0,rect.position.y),Vector3(rect.size.x,2,rect.size.y))
				for side: float in [-.30,0.0,.30]:
					var end := center+tangent*side
					var start := origin+face*1.7+tangent*(offset*.28)
					if volume.intersects_segment(start,end) != null:
						score += 1.0
					if rect.has_point(Vector2(end.x,end.z)): score += 5.0
			if score < best:
				best = score
				node.position = center
			if is_zero_approx(best): break


func _case_batch() -> void:
	_fit_room_plates()
	if "--no-batch" in OS.get_cmdline_user_args() or OS.get_environment("NO_BATCH") == "1":
		return
	var t0 := Time.get_ticks_msec()
	# Only the solid slabs made in _case_shell are guaranteed to cover
	# their entire footprint. Never assume a roof over the public hall.
	var slabs := {}
	for role: String in room_rects:
		var r: Rect2 = room_rects[role]
		slabs[role] = [r.position.x, r.position.y, r.end.x, r.end.y]
	var roof := preload("res://scripts/level/hospital_roof_shadows.gd").new(slabs, H, moon)
	moon.shadow_caster_mask &= ~roof.UNDER_ROOF_LAYER
	batch_stats = StaticBatcher.merge(self, func(p: Vector3) -> String:
		if public_hall and public_hall.contains(p):
			var room: String = public_hall.public_room(p)
			if room != "": return "wing/" + room
			var local: Vector3 = public_hall.to_local(p)
			return "hall/%d" % floori(local.z/6.0)
		var r := role_at(p)
		return r if r != "" else "venku", roof.covered)
	batch_stats["ms"] = Time.get_ticks_msec() - t0
	build_log.append("Sloučení: %s" % str(batch_stats))


func _case_decals() -> void:
	for r: String in case_data["roles"]:
		var rect: Rect2 = room_rects[r]
		for i in 3:
			var p := Vector3(_rng.randf_range(rect.position.x + 1, rect.end.x - 1), 0.012 + i * 0.001, _rng.randf_range(rect.position.y + 1, rect.end.y - 1))
			Geo.decal(self, ["decal_grime.png", "decal_puddle.png", "decal_footprints.png"][i], p, Vector3(1.6, 0.4, 1.6), Vector3(0, _rng.randf_range(0, 360), 0), Color(1, 1, 1, 0.75))
