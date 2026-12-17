extends RefCounted
## Fixtures measured in metres. Origin is the centre of the floor footprint, +Z faces the operator.
const Finish = preload("res://scripts/cases/address_finishes.gd")
const Fit = preload("res://scripts/cases/pavilion_fittings.gd")
const WING = {
	"porch":["hymns","votive"], "font":["votive","linen"], "choir":["harmonium","hymns","score"],
	"register":["parish","hymns"], "entry":["hymns","votive"], "robes":["vestments","linen","parish"],
	"counter":["weighing","mail","roller"], "pigeon":["mail","sacks"], "claims":["weighing","mail","wrap"],
	"cage":["cage","wrap"], "pallet":["freight","roller","sacks"], "lockers":["sacks","bench"],
	"foyer":["poster","tickets"], "coat":["cloakroom","bench","poster"], "ticket":["tickets","poster"],
	"lounge":["poster","bench"], "cans":["films","films"], "rewind":["splicer","films","rectifier"], "ushers":["tickets","films"]
}
const SERVICE = {
	"hudba":{"V":["hymns","votive"],"R":["vestments","linen","parish","votive"],"S":["harmonium","score","hymns","score"],"O":["votive","hymns"],"L":["vestments","linen","votive","parish"],"A":["parish","parish"],"T":["score","harmonium","hymns"],"X":["votive","hymns"]},
	"provoz":{"V":["poster","bench"],"R":["tickets","poster","bench"],"S":["projector","splicer","rectifier","films","projector"],"O":["poster","tickets"],"L":["splicer","films"],"A":["films","films"],"T":["rectifier","splicer","films","rectifier"],"X":["poster","bench"]},
	"zasobovani":{"V":["bench","sacks"],"R":["roller","mail"],"S":["dispatch","mail","weighing","wrap"],"O":["mail","roller","sacks","weighing"],"L":["cage","mail"],"A":["mail","wrap"],"T":["controls","wrap","cage"],"X":["cage","roller","sacks","cage","freight"]},
	"prijem":{"V":["records"],"S":["medical"],"O":["medical"],"X":["medical"],"A":["records"],"T":["medical"]}
}
var timber := Finish.surface("oak_wood_planks",1.32,Color("#936847"))
var rail := Finish.surface("rusty_painted_metal",1.9,Color("#81908a"),.35)
var felt := Finish.surface("quatrefoil_jacquard_fabric",.55,Color("#783e38"))
var brass := Mats.solid(Color("#a48750"),.38,.62)
var black := Mats.dark_metal()
var tin := Mats.solid(Color("#929999"),.44,.57)
var ink := Mats.solid(Color("#2c3634"))
var old_page := Mats.solid(Color("#dac9a4"),.94)
var canvas := Mats.fabric_double(Color("#908166"))
var enamel := Mats.metal_cream()
var vellum := Mats.sheet()
var rng := RandomNumberGenerator.new()

func install(parent: Node3D, at: Vector3, yaw: float, style: String, seed_value: int) -> Node3D:
	rng.seed = seed_value
	var n := Geo.node(parent,at,yaw,"Station_"+style)
	n.set_meta("station",style)
	var h := 1.95
	match style:
		"station0","station1","station2","station3":
			preload("res://scripts/cases/workshop.gd").attach(n,style)
			if style=="station2":preload("res://scripts/cases/workshop.gd").route_cards(n)
			h=1.77
		"choir_set":choir_set(n);return n
		"projection":projection(n);return n
		"filmcart":filmcart(n);h=1.14
		"cope_chest":chest(n);h=.90
		"reading":bookstand(n);h=1.13
		"kneeler":bench(n);h=.86
		"cloakroom","vestments":rail_store(n,style=="vestments");h=2.11
		"score":score(n);h=1.42
		"freight":freight(n);h=1.025
		"controls","rectifier":technical(n,style=="controls");h=1.89
		"weighing":weighing(n);h=1.61
		"dispatch":dispatch_board(n)
		"projector": projector(n)
		"splicer": splicer(n); h = 1.19
		"films","mail","parish","records","hymns":
			storage(n,style)
			h=1.19 if style=="hymns" else 1.915
		"sacks": sacks(n); h = .92
		"cage": cage(n); h = 1.6
		"wrap": packing(n); h = 1.22
		"roller": conveyor(n); h = 1.09
		"harmonium": harmonium(n); h = 1.42
		"linen": linen(n); h = 1.19
		"votive": candles(n); h = 1.12
		"tickets": tickets(n); h = 1.29
		"poster": poster(n)
		"bench": bench(n); h = .86
		"medical": trolley(n); h = 1.1
	Geo.collider(n,Vector3(1.48,h,.66),Vector3.UP*h*.5)
	return n

func pipe(n: Node3D, a: Vector3, b: Vector3, radius: float, mat: Material) -> void:
	var tube := Geo.cyl(n,radius,a.distance_to(b),(a+b)*.5,mat,Vector3.ZERO,10)
	tube.quaternion = Quaternion(Vector3.UP,(b-a).normalized())

func cable(n: Node3D, a: Vector3, b: Vector3, slack: float) -> void:
	var prev := a
	for i in range(1,10):
		var t := i/9.0
		var p := a.lerp(b,t) - Vector3.UP*(4*t*(1-t)*slack)
		pipe(n,prev,p,.007,black)
		prev = p

func rounded(n: Node3D, dims: Vector3, pos: Vector3, mat: Material) -> void:
	Geo.mesh(n,Fit.cushion(),mat,pos).scale = dims

func tag(n: Node3D, pos: Vector3, width: float, mat: Material) -> void:
	Geo.box(n,Vector3(width,.053,.008),pos,mat)
	Geo.box(n,Vector3(width-.015,.038,.002),pos+Vector3.BACK*.005,old_page)
	for i in 2:
		Geo.box(n,Vector3((width-.03)*(.95-.32*i),.003,.001),pos+Vector3(0,.007-i*.012,.0065),ink)

func table(n: Node3D, top: Material) -> void:
	for x in [-.66,.66]:
		for z in [-.264,.264]:
			Geo.box(n,Vector3(.063,.83,.063),Vector3(x,.415,z),rail)
			Geo.cyl(n,.048,.026,Vector3(x,.013,z),black)
		Geo.box(n,Vector3(.042,.05,.53),Vector3(x,.21,0),rail)
	Geo.box(n,Vector3(1.38,.068,.039),Vector3(0,.21,-.26),rail)
	Geo.box(n,Vector3(1.53,.055,.70),Vector3(0,.8525,0),top)
	Geo.box(n,Vector3(1.53,.02,.018),Vector3(0,.849,.354),black)

func book(n: Node3D, at: Vector3, yaw: float, cover: Material) -> void:
	var b := Geo.node(n,at,yaw)
	for y in [.003,.04]:
		Geo.box(b,Vector3(.18,.006,.235),Vector3.UP*y,cover)
	Geo.box(b,Vector3(.17,.031,.222),Vector3(0,.0215,0),old_page)
	Geo.cyl(b,.021,.234,Vector3(-.084,.021,0),cover,Vector3(90,0,0),12)
	Geo.box(b,Vector3(.065,.001,.006),Vector3(.008,.0436,0),brass)
	Geo.box(b,Vector3(.006,.001,.085),Vector3(.008,.0436,.014),brass)

func can(n: Node3D, at: Vector3, r := .17) -> void:
	Geo.cyl(n,r,.061,at+Vector3.UP*.0305,tin,Vector3.ZERO,28)
	Geo.cyl(n,r+.004,.018,at+Vector3.UP*.053,rail,Vector3.ZERO,28)
	Geo.torus(n,r*.72,r*.75,at+Vector3.UP*.062,tin)
	Geo.box(n,Vector3(.118,.031,.003),at+Vector3(0,.028,r),old_page)
	var stock:=int(absf(at.y)*1000)%3
	Geo.box(n,Vector3(.011,.026,.0009),at+Vector3(-.05,.028,r+.0019),[felt,ink,brass][stock])
	Geo.box(n,Vector3(.066,.0025,.001),at+Vector3(.003,.033,r+.002),ink)

func reel(n: Node3D, at: Vector3, radius: float, angle: float) -> void:
	var hub := Geo.node(n,at)
	hub.rotation.z=angle
	Geo.cyl(hub,radius*.74,.049,Vector3.ZERO,ink,Vector3(90,0,0),32)
	for z in [-.028,.028]:
		Geo.torus(hub,radius*.91,radius,Vector3(0,0,z),tin,Vector3(90,0,0))
		for i in 6:
			var angle_i:=i*TAU/6
			var p:=Vector3(sin(angle_i),cos(angle_i),0)
			Geo.box(hub,Vector3(.032,radius*.93,.009),p*radius*.49+Vector3.BACK*z,tin,Vector3(0,0,-i*60))
	Geo.cyl(hub,radius*.23,.082,Vector3.ZERO,brass,Vector3(90,0,0),16)
	Geo.cyl(hub,.015,.092,Vector3.ZERO,black,Vector3(90,0,0))

func projector(n: Node3D) -> void:
	rounded(n,Vector3(.88,.12,.62),Vector3(0,.06,0),black)
	Geo.cyl(n,.165,.76,Vector3(-.02,.49,0),rail,Vector3.ZERO,8,.275)
	rounded(n,Vector3(1.02,.14,.46),Vector3(0,.89,0),black)
	rounded(n,Vector3(.55,.42,.42),Vector3(.21,1.16,0),rail)
	for i in 9:
		Geo.box(n,Vector3(.017,.205,.016),Vector3(.015+i*.045,1.18,.212),ink,Vector3(0,0,-8))
	Geo.cyl(n,.089,.19,Vector3(.28,1.445,0),black)
	Geo.cyl(n,.128,.032,Vector3(.28,1.55,0),rail)
	rounded(n,Vector3(.288,.5,.31),Vector3(-.235,1.17,0),ink)
	for i in 3:
		Geo.cyl(n,.12-i*.015,.11,Vector3(-.414-i*.099,1.21,0),brass if i==1 else black,Vector3(0,0,90),28)
	Geo.cyl(n,.079,.014,Vector3(-.672,1.21,0),Mats.clear_glass(),Vector3(0,0,90),32)
	for y in [.634,1.695]:
		pipe(n,Vector3(-.18,1.15,.12),Vector3(-.28,y,.18),.036,rail)
		pipe(n,Vector3(-.28,y,.13),Vector3(-.28,y,.25),.025,black)
		reel(n,Vector3(-.28,y,.253),.236,y)
	for y in [1.02,1.18,1.35]:
		Geo.cyl(n,.049,.11,Vector3(-.174,y,.211),brass,Vector3(90,0,0))
	Geo.box(n,Vector3(.005,.98,.033),Vector3(-.118,1.16,.249),ink)
	cable(n,Vector3(.41,1.02,.17),Vector3(.11,.34,.17),.265)
	cable(n,Vector3(.02,.82,.24),Vector3(-.18,1.15,.23),.16)
	tag(n,Vector3(.24,1.017,.212),.20,black)

func splicer(n: Node3D) -> void:
	table(n,timber)
	for side in [-1,1]:
		var x:float=side*.485
		rounded(n,Vector3(.26,.05,.27),Vector3(x,.905,0),black)
		pipe(n,Vector3(x,.93,-.07),Vector3(x,1.11,-.07),.026,rail)
		pipe(n,Vector3(x,1.11,-.08),Vector3(x,1.11,.034),.023,brass)
		reel(n,Vector3(x,1.11,.043),.16,side*.19)
	Geo.box(n,Vector3(.98,.003,.037),Vector3(0,.991,.043),black)
	rounded(n,Vector3(.37,.105,.23),Vector3(0,.9325,.037),rail)
	Geo.box(n,Vector3(.24,.006,.083),Vector3(0,.988,.037),Mats.emissive(Color("#ffdfa5"),.84))
	Geo.paper(n,Vector3(.06,.881,-.211),5,"paper_b.png",.128)

func parcel(n: Node3D, at: Vector3, size: Vector3, turn := 0.0) -> void:
	var b := Geo.node(n,at,turn)
	Geo.box(b,size,Vector3.UP*size.y*.5,canvas)
	Geo.box(b,Vector3(.035,size.y+.002,size.z+.002),Vector3.UP*size.y*.5,old_page)
	Geo.box(b,Vector3(size.x+.002,size.y+.003,.009),Vector3.UP*size.y*.5,timber)
	Geo.box(b,Vector3(.11,.048,.002),Vector3(size.x*.23,size.y*.6,size.z*.5+.002),vellum)

func storage(n: Node3D, kind: String) -> void:
	var metal := kind in ["films","records"]
	var boards := rail if metal else timber
	var rows := 5 if kind!="hymns" else 3
	var height := .13+rows*.357
	for x in [-.731,.731]:
		Geo.box(n,Vector3(.043,height,.55),Vector3(x,height*.5,0),boards)
	Geo.box(n,Vector3(1.42,height-.06,.027),Vector3(0,height*.5+.03,-.257),ink if metal else timber)
	for row in rows+1:
		var y:=.094+row*.357
		Geo.box(n,Vector3(1.46,.036,.55),Vector3(0,y,0),boards)
		if row==rows:break
		for j in 4:
			var x:float=(j-1.5)*.353
			var slot:=Vector3(x,y+.018,.02)
			if kind=="films":
				for k in rng.randi_range(0,4):
					can(n,slot+Vector3(0,k*.063,0),.148)
			elif kind in ["mail","records"]:
				if j<3:Geo.box(n,Vector3(.016,.321,.49),slot+Vector3(.177,.1605,-.01),boards)
				if kind=="records":
					var pull:=.108 if j==1 and row==3 else 0.0
					if pull>0:
						Geo.box(n,Vector3(.326,.019,.457),slot+Vector3(0,.011,pull),enamel)
						Geo.box(n,Vector3(.326,.235,.018),slot+Vector3(0,.125,pull+.221),enamel)
						for s in [-1,1]:Geo.box(n,Vector3(.012,.206,.443),slot+Vector3(s*.154,.119,pull),tin)
						for k in 9:Geo.box(n,Vector3(.279,.259+.012*sin(k),.029),slot+Vector3(0,.151,pull-.16+k*.043),old_page if k%3 else canvas,Vector3(4,0,0))
					else:Geo.box(n,Vector3(.326,.297,.462),slot+Vector3(0,.155,pull),enamel)
					tag(n,slot+Vector3(0,.205,.234+pull),.157,black)
					var band:=felt if row>2 else canvas
					Geo.box(n,Vector3(.013,.041,.002),slot+Vector3(.115,.21,.233+pull),band)
					for side in [-1.,1.]:
						Geo.cyl(n,.008,.024,slot+Vector3(side*.059,.109,.239+pull),tin,Vector3(90,0,0),8)
					pipe(n,slot+Vector3(-.06,.109,.248+pull),slot+Vector3(.06,.109,.248+pull),.011,tin)
				else:
					if rng.randf()>.17:
						var count:=rng.randi_range(1,5)
						for k in count:
							Geo.box(n,Vector3(.252,.035,.189),slot+Vector3(rng.randf_range(-.019,.019),.0175+.035*k,.08),old_page if k%2 else vellum,Vector3(0,rng.randf_range(-6,6),0))
						Geo.box(n,Vector3(.014,.035*count+.002,.204),slot+Vector3(0,.0175*count,.08),felt)
					tag(n,slot+Vector3(0,.267,-.229),.171,brass)
					Geo.box(n,Vector3(.158,.039,.009),slot+Vector3(0,.004,.26),brass)
					Geo.box(n,Vector3(.144,.031,.004),slot+Vector3(0,.004,.267),vellum)
					# Pressed retaining corners protect the slotted route label.
					for side in [-1.,1.]:
						Geo.box(n,Vector3(.009,.037,.008),slot+Vector3(side*.073,.004,.267),brass)
					var route: String=["QUAY","WHARF","PIER","DOCK"][j]
					Geo.label(n,"%s %02d" % [route,row+1],slot+Vector3(0,.004,.270),Vector3.ZERO,20,.00069,ink.albedo_color)
			else:
				var count:=rng.randi_range(2,5)
				for k in count:
					var pos:=slot+Vector3(-.133+k*.064,0,.084+rng.randf_range(-.012,.012))
					var h:=rng.randf_range(.227,.305)
					var cover:Material=[ink,felt,timber,canvas][rng.randi_range(0,3)]
					Geo.box(n,Vector3(.059,h,.201),pos+Vector3.UP*h*.5,cover)
					for band in [.033,h-.036]:
						Geo.box(n,Vector3(.057,.006,.003),pos+Vector3(0,band,.102),brass)
	if kind=="hymns":
		for i in 3:book(n,Vector3(-.39, height-.018+i*.044,0),i*5,felt)

func packing(n: Node3D) -> void:
	table(n,timber)
	parcel(n,Vector3(-.36,.88,-.015),Vector3(.54,.30,.43),-6)
	Geo.paper(n,Vector3(.21,.881,.024),-11)
	for i in 2:Geo.torus(n,.04,.074,Vector3(.53,.898+i*.036,.117),old_page)
	Geo.cyl(n,.061,.13,Vector3(.51,.945,-.183),canvas)
	Geo.cyl(n,.029,.018,Vector3(.51,1.019,-.183),ink)

func conveyor(n: Node3D) -> void:
	for z in [-.307,.307]:
		Geo.box(n,Vector3(1.53,.115,.037),Vector3(0,.77,z),rail)
		for x in [-.616,.616]:
			Geo.box(n,Vector3(.059,.754,.052),Vector3(x,.377,z),rail)
			Geo.cyl(n,.055,.019,Vector3(x,.01,z),black)
	for i in 16:
		var x:=i*.092-.69
		Geo.cyl(n,.042,.586,Vector3(x,.80,0),tin,Vector3(90,0,0),16)
		Geo.cyl(n,.014,.666,Vector3(x,.80,0),black,Vector3(90,0,0),8)
		for side in [-1.,1.]:
			Geo.cyl(n,.021,.006,Vector3(x,.80,.328*side),brass,Vector3(90,0,0),10)
	for x in [-.616,.616]:
		pipe(n,Vector3(x,.18,-.291),Vector3(x,.18,.291),.018,tin)
		for side in [-1.,1.]:
			Geo.box(n,Vector3(.069,.07,.057),Vector3(x,.061,.307*side),black)
	parcel(n,Vector3(-.31,.842,0),Vector3(.46,.245,.34),-3)
	parcel(n,Vector3(.39,.842,.015),Vector3(.37,.19,.29),7)

func wheel(n: Node3D, x: float, z: float) -> void:
	var pos:=Vector3(x,.073,z)
	Geo.torus(n,.037,.072,pos,black,Vector3(90,0,0))
	Geo.cyl(n,.043,.047,pos,tin,Vector3(90,0,0))
	Geo.box(n,Vector3(.032,.094,.025),pos+Vector3(0,.044,.037),rail)

func cage(n: Node3D) -> void:
	for x in [-.615,.615]:
		for z in [-.24,.24]:
			wheel(n,x,z)
			pipe(n,Vector3(x,.147,z),Vector3(x,1.65,z),.022,rail)
		for i in 9:
			pipe(n,Vector3(x,.27+i*.17,-.24),Vector3(x,.27+i*.17,.24),.009,tin)
		for z in [-.12,0,.12]:pipe(n,Vector3(x,.18,z),Vector3(x,1.63,z),.008,tin)
	Geo.box(n,Vector3(1.31,.05,.572),Vector3(0,.176,0),rail)
	for i in 9:pipe(n,Vector3(-.62,.28+i*.17,-.24),Vector3(.62,.28+i*.17,-.24),.01,tin)
	for i in 10:pipe(n,Vector3(-.576+i*.128,.18,-.24),Vector3(-.576+i*.128,1.64,-.24),.008,tin)
	for i in 4:parcel(n,Vector3(-.25,.201+i*.225,0),Vector3(.48,.225,.35),i*3)
	parcel(n,Vector3(.29,.201,0),Vector3(.45,.361,.38),-8)
	cable(n,Vector3(-.611,1.31,.24),Vector3(.611,1.31,.24),.23)

func sacks(n: Node3D) -> void:
	for x in [-.64,0,.64]:Geo.box(n,Vector3(.084,.09,.655),Vector3(x,.045,0),timber)
	for i in 6:Geo.box(n,Vector3(1.49,.036,.094),Vector3(0,.108,-.27+i*.108),timber)
	for x in [-.46,0,.46]:
		var height:=rng.randf_range(.485,.67)
		var bag:=Geo.node(n,Vector3(x,.126,0),rng.randf_range(-8,8))
		rounded(bag,Vector3(.423,height,.493),Vector3.UP*height*.5,canvas)
		Geo.cyl(bag,.084,.135,Vector3.UP*(height+.042),canvas,Vector3.ZERO,16,.197)
		Geo.cyl(bag,.124,.103,Vector3.UP*(height+.152),canvas,Vector3.ZERO,12,.078)
		Geo.torus(bag,.079,.097,Vector3.UP*(height+.105),black)
		Geo.box(bag,Vector3(.11,.155,.004),Vector3(.017,height*.6,.248),old_page,Vector3(0,0,-9))

func harmonium(n: Node3D) -> void:
	for x in [-.665,.665]:
		Geo.box(n,Vector3(.11,.9,.6),Vector3(x,.45,0),timber)
		Geo.cyl(n,.036,.19,Vector3(x,.97,.25),brass)
	Geo.box(n,Vector3(1.31,.84,.17),Vector3(0,.46,-.22),timber)
	Geo.box(n,Vector3(1.41,.095,.64),Vector3(0,.736,0),timber)
	Geo.box(n,Vector3(1.34,.625,.23),Vector3(0,1.097,-.166),timber)
	Geo.box(n,Vector3(1.42,.063,.29),Vector3(0,1.418,-.16),timber)
	Geo.box(n,Vector3(1.21,.356,.028),Vector3(0,1.18,-.047),felt)
	for i in 23:
		var x:= (i-11)*.051
		Geo.cyl(n,.009,.34,Vector3(x,1.18,-.02),brass)
	for i in 35:
		var x:float=(i-17)*.034
		Geo.box(n,Vector3(.032,.037,.258),Vector3(x,.802,.136),old_page if i%11 else canvas)
		if i%7 in [0,1,3,4,5]:
			Geo.box(n,Vector3(.019,.028,.16),Vector3(x+.017,.834,.083),ink)
	for i in 11:
		var pos:=Vector3((i-5)*.108,.933,-.01)
		Geo.cyl(n,.025,.09,pos,black,Vector3(90,0,0))
		Geo.cyl(n,.019,.01,pos+Vector3.BACK*.05,enamel,Vector3(90,0,0))
	for x in [-.166,.166]:
		Geo.box(n,Vector3(.272,.036,.327),Vector3(x,.103,.027),timber,Vector3(27,0,0))
		Geo.box(n,Vector3(.24,.009,.29),Vector3(x,.125,.033),felt,Vector3(27,0,0))

func linen(n: Node3D) -> void:
	Geo.box(n,Vector3(1.47,.92,.51),Vector3(0,.46,-.06),timber)
	for i in 5:
		var pull := .097 if i==3 else 0.0
		var y := .141+i*.167
		Geo.box(n,Vector3(1.398,.154,.043+pull),Vector3(0,y,.216+pull*.5),timber)
		for x in [-.45,.45]:
			Geo.cyl(n,.036,.032,Vector3(x,y,.25+pull),brass,Vector3(90,0,0))
			Geo.torus(n,.026,.033,Vector3(x,y-.025,.267+pull),brass,Vector3(90,0,0))
	Geo.box(n,Vector3(1.53,.044,.652),Vector3(0,.942,-.02),timber)
	for side in [-1,1]:
		for i in (3 if side==1 else 2):
			var pile:=Geo.node(n,Vector3(side*.361,.964+i*.069,0),i*2*side)
			rounded(pile,Vector3(.493,.069,.327),Vector3.UP*.0345,canvas if i==1 else felt)
			var binding:=old_page if i==1 else canvas
			Geo.box(pile,Vector3(.426,.004,.009),Vector3(.003,.027,.161),binding)
			Geo.box(pile,Vector3(.024,.002,.32),Vector3(.158,.069,0),brass)

func candles(n: Node3D) -> void:
	table(n,timber)
	for i in 9:
		var x := (i-4)*.149
		var height := rng.randf_range(.052,.207)
		var p := Vector3(x,.88,.025*sin(i*5.0))
		Geo.cyl(n,.064,.022,p+Vector3.UP*.011,brass)
		Geo.cyl(n,.032,height,p+Vector3.UP*(height*.5+.022),old_page)
		Geo.cyl(n,.002,.019,p+Vector3.UP*(height+.028),ink)
		Geo.torus(n,.020,.030,p+Vector3.UP*(height+.022),vellum)
		Geo.cyl(n,.014,.004,p+Vector3(.024,.024,.021),old_page,Vector3.ZERO,10)
		Geo.cyl(n,.005,height*.57,p+Vector3(.012,height*.71+.016,.03),old_page,Vector3.ZERO,8,.008)
	book(n,Vector3(.35,.88,.211),-4,felt)

func bench(n: Node3D) -> void:
	for x in [-.616,.616]:
		for z in [-.17,.17]:pipe(n,Vector3(x,0,z),Vector3(x,.42,z),.024,black)
		pipe(n,Vector3(x,.38,-.18),Vector3(x,.87,-.26),.022,black)
		pipe(n,Vector3(x,.395,-.219),Vector3(x,.395,.222),.025,black)
	for i in 5:Geo.box(n,Vector3(1.44,.037,.082),Vector3(0,.437,(i-2)*.09),timber)
	for i in 2:Geo.box(n,Vector3(1.44,.117,.031),Vector3(0,.663+i*.137,-.202-i*.024),timber,Vector3(-10,0,0))
	Geo.cyl(n,.054,.262,Vector3(.37,.587,0),rail)
	Geo.cyl(n,.05,.048,Vector3(.37,.742,0),tin)
	Geo.paper(n,Vector3(-.32,.457,0),11,"paper_b.png",.166)

func poster(n: Node3D) -> void:
	var name_index := rng.randi_range(0,2)
	var title: String = ["THE TIDELINE","NIGHT FERRY","THE LAST LOCAL"][name_index]
	var mount := Geo.node(n,Vector3(0,1.13,0))
	for x in [-.5,.5]:
		Geo.box(n,Vector3(.066,2.082,.078),Vector3(x,1.041,0),timber)
		Geo.box(n,Vector3(.177,.062,.634),Vector3(x,.031,0),timber)
	for y in [-.827,.827]:Geo.box(mount,Vector3(1.08,.067,.078),Vector3(0,y,0),timber)
	Geo.box(mount,Vector3(.945,1.6,.03),Vector3.ZERO,old_page)
	Geo.box(mount,Vector3(.84,1.12,.011),Vector3(0,.046,.019),[felt,ink,rail][name_index])
	Geo.cyl(mount,.237,.005,Vector3(.106,.274,.028),old_page,Vector3(90,0,0),48)
	for i in 7:
		var x:float=(i-3)*.105
		var h:=.38+.146*sin(i*1.66+name_index)
		Geo.box(mount,Vector3(.104,h,.014),Vector3(x,h*.5-.513,.031),black)
		for j in 3:
			Geo.box(mount,Vector3(.036,.026,.003),Vector3(x,h-.61-j*.072,.04),brass)
	Geo.label(mount,title,Vector3(0,.702,.019),Vector3.ZERO,40,.00217,Color("#2c3634"))
	Geo.label(mount,"A  GREYWICK  PRESENTATION",Vector3(0,-.617,.022),Vector3.ZERO,23,.00191)
	Geo.label(mount,"SATURDAY    •    7.30",Vector3(0,-.716,.022),Vector3.ZERO,24,.00175)

func tickets(n: Node3D) -> void:
	table(n,timber)
	rounded(n,Vector3(.581,.107,.412),Vector3(-.238,.934,0),rail)
	rounded(n,Vector3(.514,.272,.27),Vector3(-.238,1.099,-.061),black)
	Geo.box(n,Vector3(.365,.081,.015),Vector3(-.238,1.153,.079),old_page)
	Geo.label(n,"0  2   •   5  0",Vector3(-.238,1.152,.088),Vector3.ZERO,32,.00191)
	for row in 3:
		for i in 7:
			var p:=Vector3(-.417+i*.06,1.019+row*.028,.191-row*.045)
			Geo.cyl(n,.018,.06,p-Vector3.UP*.03,brass)
			Geo.cyl(n,.024,.013,p,old_page if i<5 else felt)
	Geo.cyl(n,.11,.047,Vector3(.287,.994,-.081),old_page,Vector3(90,0,0),32)
	Geo.cyl(n,.034,.05,Vector3(.287,.994,-.081),ink,Vector3(90,0,0))
	for i in 8:
		Geo.box(n,Vector3(.105,.001,.058),Vector3(.284+i*.031,.881+i*.0013,.16),old_page,Vector3(0,i*4,0))

func trolley(n: Node3D) -> void:
	for x in [-.533,.533]:
		for z in [-.24,.24]:
			wheel(n,x,z)
			pipe(n,Vector3(x,.157,z),Vector3(x,1.03,z),.018,tin)
		pipe(n,Vector3(x,1.03,-.24),Vector3(x,1.03,.24),.018,tin)
	for y in [.239,.592,.91]:
		Geo.box(n,Vector3(1.082,.026,.486),Vector3(0,y,0),enamel)
		Geo.box(n,Vector3(1.07,.079,.013),Vector3(0,y+.039,-.233),tin)
	for i in 3:
		rounded(n,Vector3(.44,.059,.33),Vector3(-.217,.2815+.06*i,.026),vellum)
		Geo.box(n,Vector3(.221,.11,.261),Vector3(-.371+i*.275,.66,0),canvas)
	for i in 4:
		Geo.cyl(n,.044,.142,Vector3(.154+i*.098,.994,0),ink)
		Geo.cyl(n,.046,.072,Vector3(.154+i*.098,1.001,0),old_page)
		Geo.cyl(n,.031,.035,Vector3(.154+i*.098,1.081,0),tin)
		Geo.cyl(n,.0465,.011,Vector3(.154+i*.098,1.022,0),felt if i%2 else canvas)
	Geo.box(n,Vector3(.31,.006,.173),Vector3(-.23,.926,0),tin)
	Geo.paper(n,Vector3(-.23,.930,0),-7)

func service(level: Node3D) -> void:
	var address:String = level.case_data.pavilion
	# S cases predate numbered maps. The pavilion ID is stable across both formats.
	var map_id := ["prijem","provoz","zasobovani","hudba"].find(address)
	if map_id < 0: return
	for role: String in level.room_rects:
		var pieces:Array = SERVICE[address].get(role,[]).duplicate()
		if role in [["A","T","S"],["L","T","S","A"],["S","R","A","V","O"],["L","V","O","R"]][map_id]:
			pieces.push_front("station"+str(map_id))
		for i in pieces.size():
			var key:String = pieces[i]
			var rect:Rect2 = level.room_rects[role]
			var placed := false
			for t in [.5,.24,.76,.36,.64,.17,.83]:
				for side in 4:
					var yaw:float=[0,180,90,-90][(side+i)%4]
					var axis:= Basis(Vector3.UP,deg_to_rad(yaw))
					var inward:=axis.z
					var span:=rect.size.x if absf(inward.z)>.5 else rect.size.y
					var depth:=rect.size.y if absf(inward.z)>.5 else rect.size.x
					var centre:=rect.get_center()
					var pos:=Vector3(centre.x,0,centre.y)-inward*(depth*.5-.603)+axis.x*span*(float(t)-.5)
					var half:=Vector2(.814,.424) if absf(inward.z)>.5 else Vector2(.424,.814)
					var fp:=Rect2(Vector2(pos.x,pos.z)-half,half*2)
					if not level._free(role,fp) or level._window_hit(role,fp,2.11):continue
					level._blocked[role].append(fp)
					if not level._unreachable(role).is_empty():
						level._blocked[role].pop_back()
						continue
					var station:=install(level,pos,yaw,key,hash([address,role,i]))
					level._placed[role].append([fp,station,key])
					placed=true
					break
				if placed:break

func wing(rooms: Node3D, index: int, rect: Rect2, use: String) -> void:
	var pieces:Array = WING[use].duplicate()
	if use in ["pigeon","claims","counter","choir","entry","register","rewind","cans","ushers"]:
		pieces.push_front("station"+str({"provoz":1,"zasobovani":2,"hudba":3}[rooms.address]))
	var occupied: Array[Rect2] = []
	# Keep the original working corner, the window-side furniture and both
	# approaches to each door clear. Slots are local to this particular wing.
	occupied.append(Rect2(rect.position,Vector2(4.37 if use=="choir" else 3.16,2.45)))
	occupied.append(Rect2(rect.end-Vector2(2.85,1.96),Vector2(2.85,1.96)))
	var centre:=rect.get_center()
	if use=="counter":occupied.append(Rect2(rect.end.x-3.7,rect.position.y,3.7,1.55))
	if use=="ticket":occupied.append(Rect2(rect.position.x,centre.y-1.7,1.4,3.4))
	if use in ["coat","lockers"]:occupied.append(Rect2(rect.end.x-2.6,centre.y-1.84,2.6,3.68))
	for link in rooms.LINKS[rooms.address]:
		if index in [link[0],link[1]]:
			occupied.append(Rect2(Vector2(link[2],link[3])-Vector2(1.45,1.45),Vector2(2.9,2.9)))
	occupied.append(Rect2(rooms.STREET[rooms.address]-Vector2(1.34,1.34),Vector2(2.68,2.68)))
	for i in pieces.size():
		var installed:=false
		for fraction in [.50,.26,.74,.36,.64,.18,.82]:
			for side in 4:
				var yaw:float=[-90,180,90,0][(i+side)%4]
				var axis:=Basis(Vector3.UP,deg_to_rad(yaw))
				var horizontal:=absf(axis.z.z)>.5
				var span:=rect.size.x if horizontal else rect.size.y
				var depth:=rect.size.y if horizontal else rect.size.x
				var at:=Vector3(centre.x,0,centre.y)-axis.z*(depth*.5-.575)+axis.x*(float(fraction)-.5)*span
				var half:=Vector2(.81,.4) if horizontal else Vector2(.4,.81)
				var footprint:=Rect2(Vector2(at.x,at.z)-half,2*half)
				if not rect.grow(-.13).encloses(footprint):continue
				if occupied.any(func(area:Rect2):return area.intersects(footprint)):continue
				install(rooms,at,yaw,pieces[i],hash([use,index,i]))
				occupied.append(footprint.grow(.063))
				installed=true
				break
			if installed:break

# Workshop furniture. The placement planner reserves the footprint and the
# operating side before anything is built. +Z is the side used by staff.
func habit(parent:Node3D,at:Vector3,w:float,height:float,cloth:Material,vestment:bool)->void:
	var n:=Geo.node(parent,at)
	# A closed pleated cut with shaped shoulders. The hem curls and hangs unevenly.
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings:Array=[]
	for k in 12:
		var t:=k/11.0
		var ring:=PackedVector3Array()
		var width:=w*(.28 if k==0 else (.48 if k==1 else .38+.115*t))
		for j in 40:
			var a:=TAU*j/40
			var pleat:=cos(10*a+.35*t)*.019*(.3+t)
			ring.append(Vector3((width+pleat)*cos(a),-height*t+.018*sin(a*3)*t,.056*sin(a)+pleat*signf(sin(a))+.022*t*t))
		rings.append(ring)
	for k in 11:
		for j in 40:
			var b:=(j+1)%40
			for p:Vector3 in [rings[k][j],rings[k+1][j],rings[k+1][b],rings[k][j],rings[k+1][b],rings[k][b]]:
				st.set_uv(Vector2(p.x/w+.5,-p.y/height))
				st.add_vertex(p)
	st.generate_normals()
	st.index()
	Geo.mesh(n,st.commit(),cloth,Vector3.ZERO)
	for side in [-1,1]:
		pipe(n,Vector3(0,.056,0),Vector3(side*w*.45,-.084,0),.012,timber)
		pipe(n,Vector3(.012*side,-.18,.079),Vector3(side*w*.214,-.028,.061),.013,old_page if vestment else black)
	pipe(n,Vector3(0,.054,0),Vector3(0,.115,0),.007,tin)
	Geo.torus(n,.026,.033,Vector3(0,.135,0),tin,Vector3(0,0,90))
	if vestment:
		Geo.box(n,Vector3(.044,height*.77,.008),Vector3(0,-height*.53,.083),brass)
		Geo.box(n,Vector3(.147,.024,.008),Vector3(0,-height*.29,.087),brass)
	else:
		for i in 4:Geo.cyl(n,.012,.018,Vector3(.014,-.22-i*.107,.081),brass,Vector3(90,0,0),10)

func rail_store(n:Node3D,sacred:bool)->void:
	for s in [-1,1]:
		Geo.box(n,Vector3(.074,2.046,.54),Vector3(.691*s,1.023,0),timber)
		Geo.box(n,Vector3(.09,.142,.58),Vector3(.691*s,.071,0),black)
	Geo.box(n,Vector3(1.316,1.937,.031),Vector3(0,1.034,-.251),timber)
	Geo.box(n,Vector3(1.50,.062,.57),Vector3(0,2.073,0),timber)
	Geo.box(n,Vector3(1.35,.053,.54),Vector3(0,.234,0),timber)
	pipe(n,Vector3(-.68,1.913,.027),Vector3(.68,1.913,.027),.021,brass)
	for i in 3:
		var x:float=(i-1)*.414
		var cloth:Material=[felt,Mats.fabric_double(Color("#405147")),canvas][i]
		if i!=1 or sacred:habit(n,Vector3(x,1.775,.028),.36,1.30 if sacred else 1.08,cloth,sacred)
		if not sacred:
			tag(n,Vector3(x,2.074,.287),.11,brass)
			Geo.label(n,str(38+i),Vector3(x,2.074,.295),Vector3.ZERO,18,.0014)
	for i in 3:rounded(n,Vector3(.43,.064,.329),Vector3(-.312,.293+i*.064,.041),canvas if sacred else felt)
	if not sacred:
		Geo.cyl(n,.178,.019,Vector3(.344,.27,0),black)
		Geo.cyl(n,.122,.117,Vector3(.344,.331,0),ink,Vector3.ZERO,24,.137)

func score(n:Node3D)->void:
	for i in 2:
		var m:=Geo.node(n,Vector3((i-.5)*.69,0,0),-9 if i else 14)
		for k in 3:
			var a:=k*TAU/3
			pipe(m,Vector3(0,.235,0),Vector3(.22*sin(a),.012,.22*cos(a)),.012,black)
		pipe(m,Vector3(0,.071,0),Vector3(0,1.17,0),.015,black)
		Geo.cyl(m,.029,.047,Vector3.UP*.81,brass)
		var face:=Geo.node(m,Vector3(0,1.245,0))
		face.rotation_degrees.x=-24
		Geo.box(face,Vector3(.52,.35,.022),Vector3.ZERO,black)
		Geo.box(face,Vector3(.524,.023,.079),Vector3(0,-.17,.035),timber)
		for j in 2:
			var sheet:=Geo.node(face,Vector3((j-.5)*.209,-.001,.019),0)
			Geo.box(sheet,Vector3(.208,.315,.005),Vector3.ZERO,old_page)
			for row in 5:
				var y:=.096-row*.05
				for u in 5:Geo.box(sheet,Vector3(.163,.001,.001),Vector3(0,y-u*.004,.003),ink)
				for v in 5:
					var x:float=-.067+v*.031
					var pitch:=y-rng.randi_range(0,4)*.004
					Geo.box(sheet,Vector3(.006,.004,.001),Vector3(x,pitch,.004),ink)
					Geo.box(sheet,Vector3(.001,.015,.001),Vector3(x+.003,pitch+.007,.004),ink)

func torn_box(n:Node3D,at:Vector3)->void:
	var b:=Geo.node(n,at,-4)
	var card:=Mats.fabric_double(Color("#976943"))
	for s in [-1,1]:
		Geo.box(b,Vector3(.46,.313,.009),Vector3(0,.156,s*.171),card)
		Geo.box(b,Vector3(.009,.313,.339),Vector3(s*.225,.156,0),card)
		Geo.box(b,Vector3(.17,.009,.337),Vector3(s*.258,.391,0),card,Vector3(0,0,67*s))
		Geo.box(b,Vector3(.443,.009,.115),Vector3(0,.356,s*.205),card,Vector3(-s*55,0,0))
	for i in 7:
		Geo.box(b,Vector3(.042,.275+rng.randf_range(.0,.085),.226),Vector3((i-3)*.05,.168,.01),old_page if i%3 else vellum,Vector3(0,0,3))
	tag(b,Vector3(.022,.208,.181),.217,old_page)

func freight(n:Node3D)->void:
	for i in 3:
		Geo.box(n,Vector3(.091,.107,.612),Vector3((i-1)*.604,.0535,0),timber)
	for i in 6:
		Geo.box(n,Vector3(1.445,.029,.086),Vector3(0,.1215,(i-2.5)*.106),timber)
	var y:=.136
	for i in 3:
		var h:=.297 if i!=1 else .271
		parcel(n,Vector3(-.354,y,.003),Vector3(.634-i*.034,h,.483),rng.randf_range(-4,4))
		y+=h
	parcel(n,Vector3(.338,.136,0),Vector3(.643,.33,.537),-2)
	torn_box(n,Vector3(.337,.466,0))
	Geo.box(n,Vector3(.021,y-.136,.015),Vector3(-.272,(y+.136)*.5,.257),ink)
	Geo.box(n,Vector3(.021,.004,.502),Vector3(-.272,y+.003,.009),ink)

func technical(n:Node3D,postal:bool)->void:
	table(n,timber)
	Geo.box(n,Vector3(1.425,.922,.048),Vector3(0,1.34,-.289),rail)
	for x in [-.61,.61]:Geo.box(n,Vector3(.054,1.078,.071),Vector3(x,1.352,-.265),black)
	for i in 2:
		var x:=(-.35 if i==0 else .324)
		Geo.box(n,Vector3(.53,.41,.127),Vector3(x,1.514,-.207),ink)
		Geo.box(n,Vector3(.48,.358,.029),Vector3(x,1.514,-.131),rail)
		for j in 3:
			var pos:=Vector3(x+(j-1)*.145,1.566,-.105)
			Geo.cyl(n,.061,.032,pos,black,Vector3(90,0,0),24)
			Geo.cyl(n,.05,.005,pos+Vector3.BACK*.018,old_page,Vector3(90,0,0),24)
			Geo.box(n,Vector3(.003,.047,.004),pos+Vector3(0,.005,.022),ink,Vector3(0,0,rng.randf_range(-67,67)))
			Geo.cyl(n,.022,.03,pos+Vector3(0,-.129,0),brass,Vector3(90,0,0),12)
		cable(n,Vector3(x,1.316,-.193),Vector3(x+.163,1.317,-.218),.278)
	Geo.label(n,"CONVEYOR   /   ISOLATION" if postal else "RECTIFIER   ·   LAMPHOUSE",Vector3(0,1.754,-.257),Vector3.ZERO,26,.0019,old_page.albedo_color)
	if not postal:reel(n,Vector3(.39,1.094,.103),.212,.14)
	else:parcel(n,Vector3(.39,.88,.057),Vector3(.355,.272,.327))
	Geo.paper(n,Vector3(-.338,.881,.074),-9,"paper_a.png",.221)
	for k in 3:
		Geo.cyl(n,.03,.25,Vector3(-.09+k*.067,.911,.07),brass if k==1 else tin,Vector3(90,0,0),12)
	Geo.box(n,Vector3(.447,.19,.346),Vector3(-.296,.095,.005),rail)

func weighing(n:Node3D)->void:
	table(n,rail)
	rounded(n,Vector3(.51,.111,.422),Vector3(-.314,.935,0),ink)
	Geo.box(n,Vector3(.49,.035,.405),Vector3(-.314,1.009,0),tin)
	pipe(n,Vector3(-.314,.974,-.227),Vector3(-.314,1.429,-.227),.035,rail)
	var f:=Geo.node(n,Vector3(-.314,1.413,-.218))
	Geo.cyl(f,.181,.084,Vector3.ZERO,ink,Vector3(90,0,0),32)
	Geo.cyl(f,.159,.01,Vector3.BACK*.047,old_page,Vector3(90,0,0),32)
	for i in 23:
		var a:=deg_to_rad(-135+i*270.0/22)
		Geo.box(f,Vector3(.005,.022,.003),Vector3(.134*sin(a),.134*cos(a),.054),black,Vector3(0,0,-rad_to_deg(a)))
	pipe(f,Vector3.BACK*.057,Vector3(.064,.117,.057),.004,felt)
	parcel(n,Vector3(-.319,1.027,.033),Vector3(.343,.182,.284),-4)
	torn_box(n,Vector3(.363,.88,0))

func dispatch_board(n:Node3D)->void:
	table(n,timber)
	Geo.box(n,Vector3(1.426,1.076,.053),Vector3(0,1.404,-.277),timber)
	Geo.box(n,Vector3(1.347,.984,.018),Vector3(0,1.405,-.243),ink)
	Geo.label(n,"NORTH  QUAY     /     OUTBOUND",Vector3(0,1.801,-.227),Vector3.ZERO,27,.0023,old_page.albedo_color)
	for i in 5:
		Geo.box(n,Vector3(1.271,.008,.008),Vector3(0,1.067+.151*i,-.228),tin)
		if i==4:break
		var line:String=["EAST PIER       07.10       14","STATION         08.25       22","WHARF           10.50       09","LAKESIDE        12.15       17"][i]
		Geo.label(n,line,Vector3(0,1.598-i*.151,-.219),Vector3.ZERO,25,.00217,old_page.albedo_color)
	for i in 3:
		Geo.paper(n,Vector3(-.365+i*.312,.881,.03),-5+i*6,"paper_b.png",.215)
	Geo.cyl(n,.051,.123,Vector3(.56,.941,-.094),enamel)
	for j in 4:Geo.cyl(n,.005,.221,Vector3(.541+j*.012,1.012,-.101),timber,Vector3(0,0,5-j*3),6)

# Freestanding work groups. Reserve the same walk grid used by the case builder.
const GROUPS={
	"hudba":{"L":["cope_chest","kneeler"],"R":["reading","kneeler"],"S":["choir_set","choir_set","score"],"A":["reading"],"T":["choir_set"],"X":["kneeler"]},
	"provoz":{"S":["projection","films","splicer"],"T":["splicer","filmcart","filmcart"],"A":["filmcart"],"L":["filmcart"]},
	"zasobovani":{"X":["roller","cage","freight","sacks","freight"],"S":["weighing","sacks"],"T":["freight","controls"],"L":["cage","freight"],"R":["freight"],"O":["roller","sacks"]}
}
func islands(level:Node3D)->void:
	var id:String=level.case_data.pavilion
	if not GROUPS.has(id):return
	for role:String in GROUPS[id]:
		if not level.room_rects.has(role):continue
		var r:Rect2=level.room_rects[role]
		var group:Array=GROUPS[id][role]
		for j in group.size():
			var style:String=group[j]
			var done:=false
			var offsets:=[Vector2(-1.64,-1.57),Vector2(1.64,-1.57),Vector2(-1.64,1.42),Vector2(1.64,1.42),Vector2(0,-1.91),Vector2(0,1.88),Vector2(2.42,0),Vector2(-2.42,0),Vector2(0,0),Vector2(-2.47,-1.87),Vector2(2.47,1.93)]
			if id=="zasobovani" and role=="X":
				for dx in [-2.75,-1.85,-.93,0.0,.93,1.85,2.75]:
					for dz in [-2.62,-1.65,-.66,.5,1.54,2.49]:offsets.append(Vector2(dx,dz))
			var broad:=style in ["choir_set","projection"]
			for k in offsets.size():
				var p:Vector2=r.get_center()+offsets[(j+k)%offsets.size()]
				for turn in [0,90]:
					var half:=Vector2(.855,.712 if broad else .453)
					if turn==90:half=Vector2(half.y,half.x)
					var fp:=Rect2(p-half,half*2)
					if not level._free(role,fp):continue
					level._blocked[role].append(fp)
					if not level._unreachable(role).is_empty():
						level._blocked[role].pop_back()
						continue
					var at:=Vector3(p.x,0,p.y)
					var n:=install(level,at,turn,style,hash([id,role,j,"work"]))
					level._placed[role].append([fp,n,style])
					done=true
					break
				if done:break

func choir_set(n:Node3D)->void:
	for x in [-.37,.37]:
		var s:=Geo.node(n,Vector3(x,0,.295))
		for dx in [-.197,.197]:
			for z in [-.184,.184]:Geo.box(s,Vector3(.041,.43,.041),Vector3(dx,.215,z),timber)
			Geo.box(s,Vector3(.039,.49,.042),Vector3(dx,.676,.188),timber,Vector3(6,0,0))
		rounded(s,Vector3(.483,.066,.449),Vector3(0,.463,0),felt)
		Geo.box(s,Vector3(.44,.128,.032),Vector3(0,.82,.2),timber,Vector3(6,0,0))
		Geo.collider(s,Vector3(.49,.905,.46),Vector3(0,.4525,0))
	var stands:=Geo.node(n,Vector3(0,0,-.338))
	score(stands)
	Geo.collider(stands,Vector3(1.29,1.39,.407),Vector3(0,.695,0))
	book(n,Vector3(-.36,.499,.259),-8,felt)

func bookstand(n:Node3D)->void:
	table(n,timber)
	for k in 4:book(n,Vector3(-.484,.88+.044*k,-.04),3*k,canvas if k%2 else felt)
	for side in [-1,1]:
		var sheet:=Geo.node(n,Vector3(.091+side*.134,.911,.051))
		sheet.rotation_degrees.z=-side*8
		Geo.box(sheet,Vector3(.27,.042,.373),Vector3.ZERO,timber)
		Geo.paper(sheet,Vector3(0,.022,0),0,"paper_a.png" if side<0 else "paper_b.png",.235)
	Geo.cyl(n,.067,.092,Vector3(.587,.926,-.149),ink)
	for i in 3:pipe(n,Vector3(.587,.907,-.149),Vector3(.536+i*.057,1.114,-.145),.007,brass)

func chest(n:Node3D)->void:
	Geo.box(n,Vector3(1.429,.574,.618),Vector3(0,.334,0),timber)
	for s in [-1,1]:
		for z in [-.251,.251]:
			Geo.box(n,Vector3(.082,.137,.082),Vector3(.623*s,.0685,z),black)
		Geo.box(n,Vector3(.047,.596,.643),Vector3(.508*s,.334,0),black)
	for i in 3:Geo.box(n,Vector3(1.42,.008,.013),Vector3(0,.193+.122*i,.31),ink)
	Geo.box(n,Vector3(1.482,.068,.656),Vector3(0,.655,0),timber)
	Geo.box(n,Vector3(.092,.169,.032),Vector3(0,.579,.33),brass)
	for k in 3:rounded(n,Vector3(.684,.068,.41),Vector3(-.193,.723+k*.068,-.01),canvas if k%2 else felt)
	book(n,Vector3(.38,.69,.023),-9,ink)

func filmcart(n:Node3D)->void:
	for x in [-.621,.621]:
		for z in [-.248,.248]:
			Geo.cyl(n,.071,.038,Vector3(x,.071,z),black,Vector3(0,0,90))
			pipe(n,Vector3(x,.078,z),Vector3(x,1.055,z),.021,rail)
		pipe(n,Vector3(x,1.055,-.248),Vector3(x,1.055,.248),.023,rail)
	for y in [.162,.566,.97]:
		Geo.box(n,Vector3(1.306,.034,.568),Vector3(0,y,0),rail)
		for i in 3:
			for j in rng.randi_range(1,3):
				can(n,Vector3((i-1)*.399,y+.017+.063*j,.013),.18)
	Geo.box(n,Vector3(.327,.132,.017),Vector3(.347,.871,.27),ink)
	Geo.label(n,"REEL RETURNS",Vector3(.347,.875,.281),Vector3.ZERO,18,.00138,old_page.albedo_color)

func projection(n:Node3D)->void:
	var equipment:=Geo.node(n,Vector3(.141,0,0))
	projector(equipment)
	# Shuttered projection port on its freestanding acoustic partition.
	var shield:=Geo.node(n,Vector3(-.671,0,0),90)
	for s in [-1,1]:
		Geo.box(shield,Vector3(.357,2.321,.102),Vector3(.439*s,1.16,0),rail)
		Geo.box(shield,Vector3(.532,.049,.154),Vector3(0,1.21+s*.187,0),black)
		Geo.box(shield,Vector3(.039,.383,.148),Vector3(s*.242,1.21,0),black)
	Geo.box(shield,Vector3(.538,1.02,.099),Vector3(0,.51,0),rail)
	Geo.box(shield,Vector3(.538,.927,.099),Vector3(0,1.862,0),rail)
	Geo.box(shield,Vector3(.465,.338,.012),Vector3(0,1.21,-.021),Mats.clear_glass())
	for x in [-.42,.42]:
		Geo.box(shield,Vector3(.091,2.35,.15),Vector3(x,1.175,0),black)
		Geo.box(shield,Vector3(.189,.055,.53),Vector3(x,.0275,.132),rail)
	Geo.label(shield,"No.  2",Vector3(0,1.641,.053),Vector3.ZERO,30,.0029,old_page.albedo_color)
	Geo.collider(shield,Vector3(1.23,2.33,.119),Vector3(0,1.165,0))
	Geo.collider(equipment,Vector3(1.256,1.947,.63),Vector3(-.038,.973,0))

func floor_loss(n:Node3D,kind:String)->void:
	# Scuffed book, frayed film leader, parcel tie. No new clue or interaction.
	match kind:
		"hudba":
			book(n,Vector3(0,.002,0),-12,felt)
			Geo.paper(n,Vector3(.067,.047,.032),5,"paper_b.png",.133)
		"provoz":
			Geo.cyl(n,.145,.037,Vector3.UP*.019,black)
			Geo.cyl(n,.078,.042,Vector3.UP*.021,brass)
			Geo.torus(n,.121,.136,Vector3.UP*.043,rail)
			for k in 4:Geo.cyl(n,.017,.004,Vector3(.052*cos(k*PI*.5),.043,.052*sin(k*PI*.5)),ink)
		_:
			for i in 5:
				var slip:=Geo.node(n,Vector3(0,.001+i*.007,0),6*i)
				Geo.box(slip,Vector3(.277,.007,.18),Vector3.UP*.0035,old_page if i%2 else vellum)
			Geo.box(n,Vector3(.014,.004,.181),Vector3(0,.038,0),felt)
