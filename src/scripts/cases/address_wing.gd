extends Node3D
const Finish = preload("res://scripts/cases/address_finishes.gd")
# [name, floor rectangle in metres, fittings]. Coordinates relative to the main hall's rear wall.
const ROOMS := {
	"hudba":[["Narthex",[-6.2,0,12.4,5],"porch"],["Baptistery",[-11.8,0,5.6,5],"font"],["Choir room",[6.2,0,8.2,5],"choir"],["Parish registry",[-11.8,5,7.8,6],"register"],["West porch",[-4,5,7,6],"entry"],["Robing room",[3,5,7,6],"robes"]],
	"zasobovani":[["Parcel acceptance",[-4,0,10,7],"counter"],["Lost mail",[-11,2,7,5],"pigeon"],["Claims office",[-11,7,7,5],"claims"],["Secure store",[-4,7,6,5],"cage"],["Weighing bay",[6,0,8,7],"pallet"],["Staff entrance",[2,7,7,5],"lockers"]],
	"provoz":[["Foyer",[1,0,7.5,8],"foyer"],["Cloakroom",[8.5,2,4.8,6],"coat"],["Ticket lobby",[1,8,7.5,4.8],"ticket"],["Interval lounge",[-6,0,7,8],"lounge"],["Film store",[-11,0,5,4],"cans"],["Rewind room",[-11,4,5,4],"rewind"],["Usher's office",[-6,8,7,4.8],"ushers"]]
}
# [first room, second room, x, z]. -1 is the main hall.
const LINKS := {
	"hudba":[[-1,0,0,0],[0,1,-6.2,2.4],[0,2,6.2,2.75],[1,3,-8.7,5],[0,4,.2,5],[2,5,8,5],[3,4,-4,8.1]],
	"zasobovani":[[-1,0,-1.7,0],[0,1,-4,4.9],[1,2,-7.2,7],[2,3,-4,9.8],[0,3,-1.4,7],[0,4,6,2.0],[0,5,4.35,7]],
	"provoz":[[-1,0,4.25,0],[0,1,8.5,5.6],[0,2,5.35,8],[0,3,1,2.2],[3,4,-6,1.9],[4,5,-8.55,4],[3,6,-3.15,8]]
}
const STREET := {"hudba":Vector2(.6,11),"zasobovani":Vector2(5.5,12),"provoz":Vector2(5.4,12.8)}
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

func build(id: String, wall_mat: Material) -> void:
	address = id
	wall = wall_mat
	flooring = Finish.surface({"hudba":"monastery_stone_floor","zasobovani":"worn_concrete_floor","provoz":"dirty_carpet"}[id],2.65)
	for index in ROOMS[id].size():
		var a: Array = ROOMS[id][index][1]
		var r := Rect2(a[0],a[1],a[2],a[3])
		var mid := r.get_center()
		Geo.solid_box(self,Vector3(r.size.x,.14,r.size.y),Vector3(mid.x,-.07,mid.y),flooring)
		Geo.box(self,Vector3(r.size.x,.16,r.size.y),Vector3(mid.x,3.54,mid.y),Finish.surface("plastered_wall_02",2.4,Color("#d3ccbd")))
		for axis in [0,1]:
			for far in [false,true]:
				var span := r.size.x if axis==0 else r.size.y
				var begin := r.position.x if axis==0 else r.position.y
				var line := (r.end.y if far else r.position.y) if axis==0 else (r.end.x if far else r.position.x)
				var holes: Array[float] = []
				for link: Array in LINKS[id]:
					if index!=link[0] and index!=link[1]:continue
					if absf(float(link[3 if axis==0 else 2])-line)<.01:
						holes.append(float(link[2 if axis==0 else 3]))
				holes.sort()
				var cursor := begin
				for at: float in holes:
					segment(axis,line,cursor,at-.87,0,3.47,far)
					segment(axis,line,at-.87,at+.87,2.41,3.47,far)
					cursor=at+.87
				segment(axis,line,cursor,begin+span,0,3.47,far)
		dress(index,r,ROOMS[id][index][2])

func segment(axis: int, line: float, a: float, b: float, bottom: float, top: float, far: bool) -> void:
	if b-a<.015:return
	# Offset each leaf towards its own room to avoid coplanar adjoining finishes.
	line += -.053 if far else .053
	var t := (a+b)/2.0
	var y := (top+bottom)/2.0
	var at := Vector3(t,y,line) if axis==0 else Vector3(line,y,t)
	var size := Vector3(b-a,top-bottom,.103) if axis==0 else Vector3(.103,top-bottom,b-a)
	Geo.solid_box(self,size,at,wall)
	if bottom>0:return
	var inset := -.064 if far else .064
	at.y=.084
	at += Vector3(0,0,inset) if axis==0 else Vector3(inset,0,0)
	Geo.box(self,Vector3(size.x,.165,size.z),at,Finish.surface("oak_wood_planks",1.25,Color("#735944")))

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
			Geo.cyl(self,.364,.014,p+Vector3.UP*.975,Mats.dark_metal(),Vector3.ZERO,32)
			Geo.collider(self,Vector3(.96,.96,.96),p+Vector3.UP*.48)
		"choir","robes","coat":
			for i in 6:
				var at := Vector3(x+i*.49,1.64,z-.54)
				Geo.box(self,Vector3(.49,.12,.06),at,timber)
				Geo.cyl(self,.013,.105,at+Vector3(0,-.013,.065),iron,Vector3(65,0,0))
				if i%2==0:
					Geo.box(self,Vector3(.31,.77,.13),at+Vector3(0,-.43,.10),Finish.surface("quatrefoil_jacquard_fabric",.84,Color("#6a6361")),Vector3(0,0,i-2))
			Props.spawn(self,"sideboard",p+Vector3(.6,0,.53),0)
		"register","claims","ushers","rewind":
			Props.spawn(self,"desk",p,0)
			Props.spawn(self,"desk_lamp",p+Vector3(-.26,.81,0),25,false)
			Geo.paper(self,p+Vector3(.31,.819,.13),-13)
			Props.spawn(self,"filing_cabinet",Vector3(rect.end.x-.61,0,rect.end.y-.55),180)
		"counter","ticket":
			var stand := Geo.node(self,Vector3(rect.position.x+.67,0,rect.get_center().y),90) if use=="ticket" else Geo.node(self,Vector3(rect.end.x-2.12,0,rect.position.y+.62))
			Geo.solid_box(stand,Vector3(2.42,1.06,.64),Vector3(0,.53,0),timber)
			Geo.box(stand,Vector3(2.55,.064,.80),Vector3(0,1.09,0),Mats.metal_cream())
			for side in [-1,1]:
				Geo.box(stand,Vector3(.04,.90,.04),Vector3(side*1.14,1.58,-.16),iron)
			Geo.box(stand,Vector3(2.22,.73,.01),Vector3(0,1.67,-.16),Mats.clear_glass())
			Geo.paper(stand,Vector3(-.48,1.13,.14),4)
		"cage","pallet","pigeon":
			Props.spawn(self,"janitor_shelf",p,0)
			for i in 3:
				Props.spawn(self,"cardboard_box",Vector3(rect.end.x-1.08-(i%2)*.69,(i/2)*.46,rect.end.y-.87),11*i)
		"cans":
			Props.spawn(self,"workbench",p+Vector3(.33,0,0),0)
			for i in 6:
				Geo.cyl(self,.188,.052,p+Vector3(.24+(i%2)*.42,.96+(i/2)*.058,0),iron,Vector3.ZERO,32)
		"lounge","foyer":
			var couch := Vector3(rect.end.x-1.6,0,rect.end.y-.53)
			Props.spawn(self,"sofa",couch,180)
			Props.spawn(self,"table_low",couch+Vector3(0,0,-.94),174)
		"lockers":Props.spawn(self,"locker_bank",Vector3(rect.end.x-.52,0,rect.get_center().y),-90)
		_:
			Props.spawn(self,"radiator",p+Vector3(.35,.15,-.47),0,false)
			Props.spawn(self,"chair",p+Vector3(1.71,0,.30),-13)
	var lamp := CeilingLight.new()
	lamp.energy = .91 if index==0 else .65
	lamp.cast_shadows = index==0
	lamp.position=Vector3(centre.x,3.45,centre.y)
	add_child(lamp)
	if index in [0,3,4]:lamp.power_on(.2)
