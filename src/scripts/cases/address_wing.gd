extends Node3D
const Finish = preload("res://scripts/cases/address_finishes.gd")
# [name, floor rectangle in metres, fittings]. Coordinates relative to the main hall's rear wall.
const ROOMS := {
	"hudba":[["Narthex",[-6.2,0,12.4,5],"porch"],["Baptistery",[-11.8,0,5.6,5],"font"],["Choir rehearsal room",[6.2,0,8.2,5],"choir"],["Parish registry",[-11.8,5,7.8,6],"register"],["West porch",[-4,5,7,6],"entry"],["Robing room",[3,5,7,6],"robes"]],
	"zasobovani":[["Parcel acceptance",[-4,0,10,7],"counter"],["Lost mail",[-11,2,7,5],"pigeon"],["Claims office",[-11,7,7,5],"claims"],["Secure store",[-4,7,6,5],"cage"],["Weighing bay",[6,0,8,7],"pallet"],["Street entrance",[2,7,7,5],"lockers"]],
	"provoz":[["Foyer",[1,0,7.5,8],"foyer"],["Cloakroom",[8.5,2,4.8,6],"coat"],["Ticket lobby",[1,8,7.5,4.8],"ticket"],["Interval lounge",[-6,0,7,8],"lounge"],["Public film library",[-11,0,5,4],"cans"],["Preview room",[-11,4,5,4],"rewind"],["Usher's office",[-6,8,7,4.8],"ushers"]]
}
# [first room, second room, x, z]. -1 is the main hall.
const LINKS := {
	"hudba":[[-1,0,0,0],[0,1,-6.2,2.4],[0,2,6.2,2.75],[1,3,-8.7,5],[0,4,.2,5],[2,5,8,5],[3,4,-4,8.1]],
	"zasobovani":[[-1,0,-1.7,0],[0,1,-4,4.9],[1,2,-7.2,7],[2,3,-4,9.8],[0,3,-1.4,7],[0,4,6,2.0],[0,5,4.35,7]],
	"provoz":[[-1,0,4.25,0],[0,1,8.5,5.6],[0,2,5.35,8],[0,3,1,2.2],[3,4,-6,1.9],[4,5,-8.55,4],[3,6,-3.15,8]]
}
const STREET_HALF := .741      # half width of the street door case (1.296 leaf + joints + cheeks)
const STREET_HEAD := 2.384     # top of its lintel
const STREET := {"hudba":Vector2(.6,11),"zasobovani":Vector2(5.5,12),"provoz":Vector2(5.4,12.8)}
# Passage types follow the same room pairs as LINKS; the postal handling lanes stay cart-width.
const OPEN_LINKS := {"hudba":[[-1,0],[0,1],[0,4]], "zasobovani":[[-1,0],[0,4]], "provoz":[[0,2],[0,3]]}
var passage_doors: Dictionary = {}
var occlusion_points:=PackedVector3Array()
var occlusion_faces:=PackedInt32Array()
var locker_leaf: HingedDoor
var address := ""
var wall: Material
var flooring: Material

func room_at(local: Vector3) -> String:
	for row: Array in ROOMS[address]:
		var a: Array = row[1]
		if Rect2(a[0],a[1],a[2],a[3]).has_point(Vector2(local.x,local.z)):return row[0]
	return ""

func area() -> float:
	var sum := 0.0
	for r: Array in ROOMS[address]:sum += float(r[1][2])*float(r[1][3])
	return sum

var joinery=preload("res://scripts/cases/premise_detail.gd").new()

func build(id: String, wall_mat: Material) -> void:
	address = id
	wall = wall_mat
	flooring = Finish.surface({"hudba":"monastery_stone_floor","zasobovani":"worn_concrete_floor","provoz":"dirty_carpet"}[id],2.65)
	var stations := preload("res://scripts/cases/period_stations.gd").new()
	for index in ROOMS[id].size():
		var a: Array = ROOMS[id][index][1]
		var r := Rect2(a[0],a[1],a[2],a[3])
		var mid := r.get_center()
		var slab := Geo.solid_box(self,Vector3(r.size.x,.14,r.size.y),Vector3(mid.x,-.07,mid.y),flooring)
		slab.get_child(0).set_meta("surface",{"hudba":"tile","zasobovani":"concrete","provoz":"carpet"}[id])
		Geo.box(self,Vector3(r.size.x,.16,r.size.y),Vector3(mid.x,3.54,mid.y),joinery.ceiling(id))
		joinery.overhead(self,r,3.46,id,ROOMS[id][index][2])
		for axis in [0,1]:
			for far in [false,true]:
				var span := r.size.x if axis==0 else r.size.y
				var begin := r.position.x if axis==0 else r.position.y
				var line := (r.end.y if far else r.position.y) if axis==0 else (r.end.x if far else r.position.x)
				# [centre, half width, head] of every opening on this wall line
				var holes: Array = []
				for link: Array in LINKS[id]:
					if index!=link[0] and index!=link[1]:continue
					if absf(float(link[3 if axis==0 else 2])-line)<.01:
						holes.append([float(link[2 if axis==0 else 3]),.87,2.41])
				# the street door is a real opening, cut exactly to its timber case
				var street: Vector2 = STREET[id]
				if axis==0 and far and absf(street.y-line)<.01 and street.x>begin and street.x<begin+span:
					holes.append([street.x,STREET_HALF,STREET_HEAD])
				holes.sort_custom(func(p: Array, q: Array) -> bool: return p[0]<q[0])
				var cursor := begin
				for h: Array in holes:
					var at: float = h[0]
					var half: float = h[1]
					# Continuous backing at the two full-height construction joints.
					for edge:float in [at-half,at+half]:
						var core:=Vector3(edge,1.735,line) if axis==0 else Vector3(line,1.735,edge)
						Geo.box(self,Vector3(.018,3.47,.032) if axis==0 else Vector3(.032,3.47,.018),core,wall,Vector3.ZERO,false)
					segment(axis,line,cursor,at-half,0,3.47,far)
					segment(axis,line,at-half,at+half,h[2],3.47,far)
					cursor=at+half
				segment(axis,line,cursor,begin+span,0,3.47,far)
		dress(index,r,ROOMS[id][index][2])
		stations.wing(self,index,r,ROOMS[id][index][2])

	# Single local occluder per wing. Only opaque wall segments contribute.
	# Keep the complete door opening visible, including the jamb.
	if not occlusion_faces.is_empty() and not "--qa-no-wing-occlusion" in OS.get_cmdline_user_args():
		var mesh:=ArrayOccluder3D.new()
		mesh.set_arrays(occlusion_points,occlusion_faces)
		var inst:=OccluderInstance3D.new()
		inst.occluder=mesh
		inst.name="WingPartitions"
		add_child(inst)

	for link: Array in LINKS[id]:
		var a: Array = ROOMS[id][link[1]][1]
		var side_wall := is_equal_approx(float(link[2]),float(a[0])) or is_equal_approx(float(link[2]),float(a[0]+a[2]))
		var frame := Geo.node(self,Vector3(link[2],0,link[3]),90.0 if side_wall else 0.0)
		var pair := [link[0],link[1]]
		var normal := Vector3.RIGHT if side_wall else Vector3.BACK
		var tangent := Vector3.BACK if side_wall else Vector3.RIGHT
		if float(link[2 if side_wall else 3]) == float(a[0 if side_wall else 1]): normal = -normal
		var other := String(ROOMS[id][link[0]][0]) if link[0] >= 0 else {"hudba":"Public sanctuary","provoz":"Public cinema","zasobovani":"Parcel concourse"}[id] as String
		for side: float in [1.0,-1.0]:
			var face := normal*side
			var where := frame.position+Vector3.UP*1.55+tangent*1.245+face*(.147 if link[0]==-1 and side>0 else .111)
			Geo.sign_plate(self, String(ROOMS[id][link[1]][0] if side>0 else other).to_upper(),where,rad_to_deg(atan2(face.x,face.z)),.58,.135,Color("#e8e1d0"),Color("#25241c"),52)
		if address=="provoz" and link[0]==-1:
			frame.rotate_y(PI)
		if pair in OPEN_LINKS[id]:
			var casing := wall if address=="hudba" else Mats.dark_metal()
			for side in [-1,1]:
				Geo.box(frame,Vector3(.09,2.41,.31),Vector3(side*.84,1.205,0),casing)
			Geo.box(frame,Vector3(1.75,.10,.31),Vector3(0,2.37,0),casing)
		else:
			fit_door(frame,1.74,2.41,"wing_%s_%s" % pair,wall)

## infill: wall finish that closes the rest of a wide structural opening (both sides
## share it inside the wing); without it the timber/steel case itself fills the opening.
func fit_door(frame: Node3D, opening: float, top: float, key: String, infill: Material = null) -> void:
	var casing := Mats.metal_green() if address=="zasobovani" else Mats.wood()
	# The leaf (1.096 x 2.191 m slab) sits centred with a 3 mm joint on every side; the lining
	# runs from the wall cut to that joint, so a closed door leaves no daylight anywhere.
	var slab := Vector2(HingedDoor.SLAB.door_leaf)
	# Widen the cinema passage inside the existing structural opening.
	# Keep the latch clearance, casing and the moving collision on the same axis.
	var original_width := slab.x
	if address == "provoz": slab.x += .12
	var half_clear := slab.x*.5+.003
	var head := slab.y+.003
	var jamb := opening*.5-half_clear
	if infill == null:
		for side in [-1,1]:
			Geo.solid_box(frame,Vector3(jamb,top,.24),Vector3(side*(half_clear+jamb*.5),top*.5,0),casing)
		Geo.solid_box(frame,Vector3(half_clear*2,top-head,.24),Vector3(0,(top+head)*.5,0),casing)
	else:
		# walled-in reveal: plaster/brick/stone flush with both wall faces, skirting carried on
		var thick := .209
		for side in [-1,1]:
			var w := jamb-.02
			var cx: float = side*(half_clear+.02+w*.5)
			Geo.solid_box(frame,Vector3(w,top,thick),Vector3(cx,top*.5,0),infill)
			# skirting carried from the wall up to the architrave
			var sk0 := half_clear+.065
			var sk1 := opening*.5
			for face in [-1,1]:
				Geo.box(frame,Vector3(sk1-sk0,.165,.103),Vector3(side*(sk0+sk1)*.5,.084,face*.117),Finish.surface("oak_wood_planks",1.25,Color("#735944")))
		Geo.solid_box(frame,Vector3(half_clear*2+.04,top-head-.02,thick),Vector3(0,(top+head+.02)*.5,0),infill)
		# the lining itself: a 2 cm board round the leaf, through the full wall
		for side in [-1,1]:
			Geo.solid_box(frame,Vector3(.02,head+.02,.24),Vector3(side*(half_clear+.01),(head+.02)*.5,0),casing)
		Geo.solid_box(frame,Vector3(half_clear*2+.04,.02,.24),Vector3(0,head+.01,0),casing)
	for side in [-1,1]:
		# planted architrave, 3 cm proud of the wall face on both sides
		Geo.box(frame,Vector3(.065,head+.065,.30),Vector3(side*(half_clear+.0325),(head+.065)*.5,0),casing)
	Geo.box(frame,Vector3(half_clear*2+.13,.065,.30),Vector3(0,head+.0325,0),casing)
	# A flexible brush strip closes the 3 mm expansion joint. It sits in
	# the centre of the rebate so both directions of swing remain usable.
	for side in [-1,1]:
		Geo.box(frame,Vector3(.0036,head,.016),Vector3(side*(half_clear-.0016),head*.5,0),Mats.rubber())
	Geo.box(frame,Vector3(half_clear*2,.0036,.016),Vector3(0,head-.0016,0),Mats.rubber())
	var leaf := HingedDoor.new()
	leaf.name=key
	leaf.position.x=-slab.x*.5
	leaf.width=slab.x+.004
	leaf.swing_away=true
	leaf.brush_joint=true
	leaf.hinge_material="metal" if address=="zasobovani" else "wood"
	frame.add_child(leaf)
	var paint: Material
	match address:
		"hudba":paint=Finish.surface("oak_wood_planks",1.82,Color("#846e57"))
		"provoz":paint=Finish.surface("oak_wood_planks",1.55,Color("#795849"))
		_:paint=Mats.metal_green()
	Props.remap_materials(leaf,{"metal_cream":paint})
	joinery.door(leaf,address)
	if slab.x != original_width:
		for part in leaf._body.get_children():
			if part is Node3D and not part is CollisionShape3D:
				part.scale.x *= slab.x / original_width
				part.position.x *= slab.x / original_width
	passage_doors[key]=leaf

func segment(axis: int, line: float, a: float, b: float, bottom: float, top: float, far: bool) -> void:
	if b-a<.015:return
	# Offset each leaf towards its own room to avoid coplanar adjoining finishes.
	line += -.053 if far else .053
	var t := (a+b)/2.0
	var y := (top+bottom)/2.0
	var at := Vector3(t,y,line) if axis==0 else Vector3(line,y,t)
	var size := Vector3(b-a,top-bottom,.103) if axis==0 else Vector3(.103,top-bottom,b-a)
	Geo.solid_box(self,size,at,wall)
	if b-a>.06 and top-bottom>.06:
		var right:Vector3=(Vector3.RIGHT if axis==0 else Vector3.BACK)*((b-a)*.5-.025)
		var up:=Vector3.UP*((top-bottom)*.5-.025)
		var start:=occlusion_points.size()
		occlusion_points.append_array(PackedVector3Array([at-right-up,at+right-up,at+right+up,at-right+up]))
		for k in [0,1,2,0,2,3,2,1,0,3,2,0]:occlusion_faces.append(start+k)
	if bottom>0:return
	var inset := -.064 if far else .064
	at.y=.084
	at += Vector3(0,0,inset) if axis==0 else Vector3(inset,0,0)
	var oak:=Finish.surface("oak_wood_planks",1.25,Color("#735944"))
	var protection:=Mats.metal_green() if address=="zasobovani" else oak
	Geo.box(self,Vector3(size.x,.165,size.z),at,protection)
	# The same cuts as the partition keep trim out of the door reveals.
	var rail:=Vector3(size.x,.063,.031) if axis==0 else Vector3(.031,.063,size.z)
	if address=="provoz":
		at.y=1.018
		Geo.box(self,rail,at,oak)
		at.y=1.064
		Geo.box(self,rail*Vector3(1,.16,1),at,Mats.solid(Color("#a68a5b"),.44,.5))
	elif address=="zasobovani":
		for h in [.32,.66]:
			at.y=h
			Geo.box(self,rail,at,Mats.rubber())
	else:
		at.y=3.28
		Geo.box(self,rail,at,oak)
		at.y=3.349
		Geo.box(self,rail*Vector3(1,.64,1),at,oak)

func work_shelf(at: Vector3, width: float, wood: Material, brackets: Material) -> void:
	Geo.box(self,Vector3(width,.042,.32),at,wood)
	for dx in [-width*.37,width*.37]:
		Geo.box(self,Vector3(.028,.22,.035),at+Vector3(dx,-.12,-.125),brackets)
		Geo.box(self,Vector3(.028,.035,.28),at+Vector3(dx,-.044,0),brackets)

func registry_supplies(at: Vector3, wood: Material, iron: Material) -> void:
	work_shelf(at,1.42,wood,iron)
	for i in 8:
		var t:float=.064+.016*(i%3)
		var height:float=.25+.024*(i%4)
		var cover:=Mats.solid([Color("#574337"),Color("#3a4640"),Color("#6a5046")][i%3],.94)
		var position:=at+Vector3(-.57+i*.127,.021+height/2,0)
		Geo.box(self,Vector3(t,height,.214),position,cover)
		Geo.box(self,Vector3(t*.74,.047,.003),position+Vector3(0,.043,.108),Mats.sheet())
		Geo.box(self,Vector3(t*.60,.004,.003),position+Vector3(0,.043,.110),iron)

func claims_rack(at: Vector3, wood: Material, iron: Material) -> void:
	work_shelf(at,1.48,wood,iron)
	var parcel:=Geo.node(self,at+Vector3(-.29,.022,0))
	Geo.box(parcel,Vector3(.43,.19,.25),Vector3.UP*.095,Mats.solid(Color("#987950"),.96))
	Geo.box(parcel,Vector3(.063,.003,.24),Vector3(0,.191,0),Mats.sheet())
	Geo.box(self,Vector3(.41,.026,.26),at+Vector3(.35,.035,0),iron)
	for k in 4:
		Geo.paper(self,at+Vector3(.34,.051+k*.0006,-.015),0,"paper_a.png",.153)
	Geo.label(self,"RETURNS",at+Vector3(-.32,0,.165),Vector3.ZERO,36,.001,Color.WHITE)
	Geo.label(self,"PENDING",at+Vector3(.35,0,.165),Vector3.ZERO,36,.001,Color.WHITE)

func reel_library(at: Vector3, wood: Material, iron: Material) -> void:
	for row in 2:
		var shelf:=at+Vector3.UP*row*.33
		work_shelf(shelf,1.48,wood,iron)
		for col in 3:
			for n in (1+(col+row)%3):
				var point:=shelf+Vector3(-.45+.45*col,.046+.051*n,0)
				Geo.cyl(self,.143,.05,point,iron,Vector3.ZERO,24)
				Geo.box(self,Vector3(.105,.022,.005),point+Vector3(0,0,.14),Mats.sheet())
	Geo.label(self,"RETURNS     /     INSPECTED",at+Vector3(0,.33,.166),Vector3.ZERO,30,.00085,Color.WHITE)

func dress(index: int, rect: Rect2, use: String) -> void:
	var centre := rect.get_center()
	var x := rect.position.x+.92
	var z := rect.position.y+.80
	var p := Vector3(x,0,z)
	var timber := Finish.surface("oak_wood_planks",2.15,Color("#aa8763"))
	var iron := Mats.dark_metal()
	match use:
		"font":
			var stone := Finish.surface("monastery_stone_floor",1.7,Color("#c1bba8"))
			Geo.cyl(self,.55,.13,p+Vector3.UP*.065,stone,Vector3.ZERO,8)
			Geo.cyl(self,.21,.65,p+Vector3.UP*.41,stone,Vector3.ZERO,8,.31)
			Geo.cyl(self,.48,.28,p+Vector3.UP*.83,stone,Vector3.ZERO,8,.24)
			var bowl:=SurfaceTool.new()
			bowl.begin(Mesh.PRIMITIVE_TRIANGLES)
			for i in 32:
				var a:=TAU*i/32
				var b:=TAU*(i+1)/32
				var outer_a:=Vector3(.447*cos(a),1.004,.447*sin(a))
				var outer_b:=Vector3(.447*cos(b),1.004,.447*sin(b))
				var inner_a:=Vector3(.20*cos(a),.974,.20*sin(a))
				var inner_b:=Vector3(.20*cos(b),.974,.20*sin(b))
				for v:Vector3 in [outer_a,inner_a,inner_b,outer_a,inner_b,outer_b]:
					bowl.set_normal(Vector3.UP)
					bowl.add_vertex(v)
			Geo.mesh(self,bowl.commit(),stone,p)
			Geo.torus(self,.435,.47,p+Vector3.UP*.996,stone)
			Geo.cyl(self,.20,.009,p+Vector3.UP*.974,Mats.clear_glass(),Vector3.ZERO,32)
			Geo.collider(self,Vector3(.96,.96,.96),p+Vector3.UP*.48)
		"choir":
			for i in 3:
				var stand := Geo.node(self,p+Vector3(.3+i*1.1,0,.32),9-i*9)
				Geo.cyl(stand,.21,.045,Vector3.UP*.023,iron)
				Geo.cyl(stand,.017,1.08,Vector3.UP*.56,iron)
				var rest := Geo.node(stand,Vector3.UP*1.15)
				rest.rotation.x=deg_to_rad(-22.0)
				Geo.box(rest,Vector3(.49,.33,.02),Vector3.ZERO,timber)
				Geo.box(rest,Vector3(.49,.018,.065),Vector3(0,-.15,.023),timber)
				Geo.box(rest,Vector3(.35,.235,.012),Vector3(0,-.01,.021),Mats.sheet())
				for staff in 4:
					for line in 5:
						Geo.box(rest,Vector3(.28,.0015,.001),Vector3(0,.075-staff*.052-line*.004,.028),iron)
				Props.spawn(self,"chair",p+Vector3(.3+i*1.1,0,1.03),180.0)
		"robes","coat":
			var rail := Geo.node(self,p+Vector3(1,0,-.51))
			Geo.box(rail,Vector3(2.26,.12,.068),Vector3(0,1.82,0),timber)
			for i in 5:
				var xh := (i-2)*.44
				Geo.cyl(rail,.013,.14,Vector3(xh,1.82,.095),iron,Vector3(90,0,0))
				for side in [-1,1]:
					Geo.box(rail,Vector3(.21,.024,.038),Vector3(xh+side*.09,1.69,.13),timber,Vector3(0,0,-side*18))
				if use=="coat":
					Geo.label(rail,str(21+i),Vector3(xh,1.84,.041),Vector3.ZERO,24,.0008)
				if i in [0,2,3,4]:
					var cloth:Material=[Mats.fabric_double(Color("#434f50")),Mats.fabric_double(Color("#413632")),joinery.oxblood,joinery.baize,joinery.walnut][i]
					preload("res://scripts/cases/period_stations.gd").new().habit(rail,Vector3(xh,1.676,.13),.374,1.23 if use=="robes" else .86+.097*(i%3),cloth,use=="robes")
			if use=="coat":
				Props.spawn(self,"desk",Vector3(rect.end.x-.85,0,centre.y),-90)
				var coat_shop=preload("res://scripts/cases/period_stations.gd").new()
				coat_shop.install(self,Vector3(centre.x,0,rect.end.y-.56),180,"cloakroom",hash(use))
				coat_shop.install(self,Vector3(rect.position.x+1.86,0,rect.position.y+.96),0,"bench",hash("coat_bench"))
				# Numbered claim tokens hang above the return desk. A varnished
				# rail and a framed tariff use the wall next to the lobby door.
				var claims:=Geo.node(self,Vector3(rect.end.x-.15,1.68,centre.y),-90)
				Geo.box(claims,Vector3(1.64,1.17,.062),Vector3.ZERO,timber)
				Geo.box(claims,Vector3(1.53,1.056,.019),Vector3(0,0,.034),joinery.baize)
				Geo.label(claims,"C L O A K R O O M   /   2 d",Vector3(0,.391,.051),Vector3.ZERO,32,.00212,Color("#eed5a3"))
				for slot in 24:
					var hook:=Vector3((slot%8-3.5)*.179,.224-floorf(slot/8.0)*.242,.071)
					Geo.cyl(claims,.012,.058,hook,joinery.accent,Vector3(90,0,0))
					if slot in [0,2,6,9,10,20,22]:continue
					var tag_at:=hook+Vector3(0,-.054,.014)
					Geo.box(claims,Vector3(.103,.141,.008),tag_at,coat_shop.old_page,Vector3(0,0,5*sin(slot)))
					Geo.label(claims,str(slot+1),tag_at+Vector3(0,-.016,.006),Vector3.ZERO,28,.00163,Color("#291f1b"))
				var fare:=Geo.node(self,Vector3(rect.position.x+.156,1.69,rect.position.y+1.83),90)
				Geo.box(fare,Vector3(.866,.689,.043),Vector3.ZERO,timber)
				Geo.box(fare,Vector3(.78,.604,.012),Vector3(0,0,.024),coat_shop.old_page)
				for j in 4:
					Geo.label(fare,["G R E Y W I C K","COATS   •   2d","HATS   •   1d","KEEP YOUR TICKET"][j],Vector3(0,.196-.13*j,.032),Vector3.ZERO,28,.00195,Color("#3a271d"))
				Geo.paper(self,Vector3(rect.end.x-.83,.751,centre.y+.32),-11,"paper_b.png",.181)
				Geo.box(self,Vector3(.337,.071,.218),Vector3(rect.end.x-.85,.786,centre.y-.38),timber)
				for k in 4:Geo.box(self,Vector3(.178,.008,.091),Vector3(rect.end.x-.85,.826+.008*k,centre.y-.381),Mats.sheet(),Vector3(0,k*3,0))
				# Claim checks are fastened to the rail, not loose pickups.
				for i in [0,2,3]:
					var tag:=Vector3((i-2)*.44,1.777,.163)
					Geo.box(rail,Vector3(.072,.091,.004),tag,Mats.sheet())
					Geo.label(rail,str(21+i),tag+Vector3.BACK*.003,Vector3.ZERO,24,.0014)
			else:
				Props.spawn(self,"sideboard",Vector3(rect.end.x-1.42,0,rect.end.y-.55),180)
		"register","claims","ushers":
			Props.spawn(self,"desk",p,0)
			Props.spawn(self,"desk_lamp",p+Vector3(-.26,.7505,0),25,false)
			Props.spawn(self,"chair",p+Vector3(.16,0,1.09),172)
			Geo.paper(self,p+Vector3(.46,.751,.09),-13)
			var store := Vector3(rect.end.x-1.0,0,rect.end.y-.55)
			if use=="register":
				registry_supplies(Vector3(p.x,1.28,rect.position.y+.235),timber,iron)
				Props.spawn(self,"records_shelf",store,180)
				for i in 2:
					Geo.box(self,Vector3(.18,.033,.25),p+Vector3(-.01+i*.18,.767,.055),Mats.sheet(),Vector3(0,0,3-i*6))
			elif use=="claims":
				claims_rack(Vector3(p.x+.15,1.16,rect.position.y+.235),timber,iron)
				Props.spawn(self,"janitor_shelf",store,180)
				Props.spawn(self,"cardboard_box",p+Vector3(.29,.751,-.06),9,false)
			else:
				Props.spawn(self,"filing_cabinet",store,180)
				Props.spawn(self,"case_recorder",p+Vector3(.35,.751,-.10),0,false)
		"rewind":
			reel_library(Vector3(p.x+.15,1.31,rect.position.y+.235),timber,iron)
			var rewind:=Props.spawn(self,"splicing_bench",p+Vector3(.3,0,.05),0)
			preload("res://scripts/cases/pavilion_fittings.gd").reel_guides(rewind)
			Props.spawn(self,"chair",p+Vector3(.36,0,1.05),170)
			for i in 4:
				Geo.cyl(self,.175,.038,p+Vector3(.69,.90+i*.039,.08),iron,Vector3.ZERO,32)
		"counter","ticket":
			var stand := Geo.node(self,Vector3(rect.position.x+.67,0,rect.get_center().y),90) if use=="ticket" else Geo.node(self,Vector3(rect.end.x-2.12,0,rect.position.y+.62))
			Geo.solid_box(stand,Vector3(2.42,1.06,.64),Vector3(0,.53,0),timber)
			Geo.box(stand,Vector3(2.55,.064,.80),Vector3(0,1.09,0),Mats.metal_cream())
			for side in [-1,1]:
				Geo.box(stand,Vector3(.04,.90,.04),Vector3(side*1.14,1.58,-.16),iron)
			Geo.box(stand,Vector3(2.22,.73,.01),Vector3(0,1.67,-.16),Mats.clear_glass())
			Geo.box(stand,Vector3(.52,.018,.31),Vector3(.34,1.134,-.13),iron)
			Geo.box(stand,Vector3(2.30,.034,.045),Vector3(0,2.035,-.16),iron)
			Geo.box(stand,Vector3(2.23,.020,.023),Vector3(0,1.30,-.16),iron)
			Geo.paper(stand,Vector3(-.48,1.13,.14),4)
			for i in 5:
				Geo.box(stand,Vector3(.13,.009,.071),Vector3(.42,1.147+i*.009,-.062),Mats.sheet(),Vector3(0,i*2,0))
		"cage","pallet","pigeon":
			Props.spawn(self,"janitor_shelf",p,0)
			for i in 3:
				Props.spawn(self,"cardboard_box",Vector3(rect.end.x-1.08-(i%2)*.69,(i/2)*.46,rect.end.y-.87),11*i)
		"cans":
			# The 5 x 4 m store is too shallow for the general wall slots.
			# Mount the film stacks on the west wall, away from both exits.
			reel_library(Vector3(rect.position.x+2.88,1.31,rect.position.y+.235),timber,iron)
			preload("res://scripts/cases/period_stations.gd").new().install(self,Vector3(rect.position.x+.52,0,rect.end.y-1.06),90,"films",hash(use))
			Props.spawn(self,"workbench",p+Vector3(.33,0,0),0)
			for i in 6:
				Geo.cyl(self,.188,.052,p+Vector3(.24+(i%2)*.42,.96+(i/2)*.058,0),iron,Vector3.ZERO,32)
		"lounge","foyer":
			var couch := Vector3(rect.end.x-1.6,0,rect.end.y-.53)
			Props.spawn(self,"sofa",couch,180)
			Props.spawn(self,"table_low",couch+Vector3(0,0,-.94),174)
		"lockers":
			Props.spawn(self,"locker_bank",Vector3(rect.end.x-.52,0,rect.get_center().y),-90)
			var cabinet:=Geo.node(self,Vector3(rect.end.x-.50,0,centre.y-1.11),-90)
			for dx in [-.24,.24]:
				Geo.solid_box(cabinet,Vector3(.028,1.66,.44),Vector3(dx,.86,0),iron)
			Geo.solid_box(cabinet,Vector3(.49,1.66,.025),Vector3(0,.86,-.212),iron)
			for y in [.08,.87,1.68]:
				Geo.solid_box(cabinet,Vector3(.48,.028,.44),Vector3(0,y,0),iron)
			Geo.paper(cabinet,Vector3(0,.886,0),0,"paper_a.png",.17)
			Geo.label(cabinet,"STAFF RETURNS",Vector3(0,1.47,-.194),Vector3.ZERO,20,.0012,Color.WHITE)
			locker_leaf=HingedDoor.new()
			locker_leaf.name="ReturnsLocker"
			locker_leaf.model="locker_sheet"
			locker_leaf.width=.46
			locker_leaf.height=1.56
			locker_leaf.open_angle=-95
			locker_leaf.hinge_material="metal"
			locker_leaf.position=Vector3(-.23,.097,.261)
			cabinet.add_child(locker_leaf)
			Geo.box(locker_leaf._body,Vector3(.025,.11,.033),Vector3(.407,.80,.045),Mats.chrome())
			var bench := Geo.node(self,Vector3(rect.end.x-1.95,0,centre.y))
			Geo.solid_box(bench,Vector3(.37,.055,1.65),Vector3.UP*.46,timber)
			for dz in [-.63,.63]:
				Geo.box(bench,Vector3(.29,.43,.042),Vector3(0,.215,dz),iron)
		_:
			Props.spawn(self,"radiator",p+Vector3(.35,.15,-.47),0,false)
			Props.spawn(self,"chair",p+Vector3(1.71,0,.30),-13)
	var lamp := CeilingLight.new()
	lamp.energy = .91 if index==0 else .65
	lamp.cast_shadows = index==0
	lamp.position=Vector3(centre.x,3.45,centre.y)
	add_child(lamp)
	if index in [0,3,4]:lamp.power_on(.2)
