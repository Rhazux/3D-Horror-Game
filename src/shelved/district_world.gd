extends Node3D
const Files=preload("res://shelved/district_case.gd")
const Fittings=preload("res://scripts/cases/pavilion_fittings.gd")
var targets: Dictionary={}
var centres: Array[Vector3]=[]
var room_names: Array=[]
const WORKSTATIONS=["exchange_tray","vestry_press","ramp_scale","gauge_stand","splicing_bench"]
var pin_positions:Array[Vector3]=[]
var board_camera:=Transform3D.IDENTITY
var span:=Vector2(9,8)
var address_index:=-1
var target_rooms: Dictionary={}
var route_door:Node3D
var route_open:=false
var latch_slide:=Vector3.RIGHT
var density:GPUParticles3D
var props: Dictionary={}
var originals:Dictionary={}

func target(id: String, title: String, point: Vector3, size: Vector3, room: int) -> void:
	var body:=Geo.collider(self,size,point,Vector3.ZERO,2)
	body.set_meta("action",id)
	body.set_meta("caption",title)
	targets[id]=body
	target_rooms[id]=room

func prop(id: String, at: Vector3, angle:=0.0, s:=1.0) -> Node3D:
	if not props.has(id):
		var path:="res://assets/models/"+id+".glb" if id not in ["field_case","light_frame","comparison_folio"] and id not in WORKSTATIONS else "res://shelved/art/"+id+".glb"
		props[id]=load(path)
	var n: Node3D=props[id].instantiate()
	add_child(n)
	n.position=at
	n.rotation_degrees.y=angle
	n.scale*=s
	return n

func environment() -> void:
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("#262e31")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("#bbc9cc")
	env.ambient_light_energy=0.59*GameState.brightness
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	var we:=WorldEnvironment.new()
	we.environment=env
	add_child(we)

	density=GPUParticles3D.new()
	density.amount=36
	density.lifetime=5
	density.preprocess=3
	density.visibility_aabb=AABB(Vector3(-4,-2,-4),Vector3(8,5,8))
	var particles:=ParticleProcessMaterial.new()
	particles.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	particles.emission_box_extents=Vector3(3.2,1.3,3.2)
	particles.gravity=Vector3(.007,-.009,.002)
	particles.scale_min=.45;particles.scale_max=1.0
	density.process_material=particles
	var fleck:=QuadMesh.new();fleck.size=Vector2(.009,.009)
	var dust:=StandardMaterial3D.new();dust.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	dust.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;dust.albedo_color=Color(.75,.72,.63,.36)
	fleck.material=dust;density.draw_pass_1=fleck;density.position=Vector3(0,1.7,-1)
	density.emitting=GameState.dust;add_child(density)

func sound(path: String, at: Vector3, level: float) -> void:
	var player:=AudioStreamPlayer3D.new()
	var stream=load("res://assets/sounds/"+path)
	if stream is AudioStreamWAV:
		stream=stream.duplicate()
		stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	player.stream=stream
	player.bus="Ambient"
	player.volume_db=level
	player.set_meta("room_volume",level)
	player.max_distance=18
	player.position=at
	add_child(player)
	player.play()

func lamp(p: Vector3, warm: bool, radius: float=7.0) -> void:
	var colour:=Color("#ffe6bb") if warm else Color("#c4deec")
	Geo.box(self,Vector3(1.05,.08,.19),p,Mats.dark_metal())
	var diffuser:=Geo.box(self,Vector3(.92,.03,.13),p-Vector3.UP*.052,Mats.emissive(colour,1.8))
	var light:=Geo.omni(self,p-Vector3.UP*.19,colour,1.25,radius,GameState.high_quality)
	light.set_meta("diffuser",diffuser)

func desk(p: Vector3, width:=1.3) -> void:
	Geo.solid_box(self,Vector3(width,.085,.72),p+Vector3.UP*.85,Mats.wood())
	for x in [-1,1]:
		for z in [-1,1]:
			Geo.box(self,Vector3(.065,.82,.075),p+Vector3(x*(width/2-.08),.41,z*.28),Mats.metal_green())

func office(attempts: Array) -> void:
	environment()
	span=Vector2(12,9)
	room_names=["County Records Office"]
	centres=[Vector3.ZERO]
	shell(Vector3.ZERO,Vector2i.ZERO,[],0,3.8)
	for i in 5:
		var x:float=-4.5+i*2.15
		Geo.box(self,Vector3(1.9,1.05,.05),Vector3(x,2.4,-4.36),Mats.emissive(Color("#b6c4ac"),.9))
		for y in 4:
			Geo.box(self,Vector3(1.9,.012,.08),Vector3(x,1.94+y*.28,-4.31),Mats.dark_metal())
		for j in 6:
			Geo.box(self,Vector3(.013,1.05,.07),Vector3(x-.85+j*.34,2.4,-4.30),Mats.dark_metal())
	# A folded county survey with a river, railway, boundary and five pinned properties.
	var board:=Geo.node(self,Vector3(-1.35,1.8,-3.93))
	Geo.box(board,Vector3(3.85,1.95,.11),Vector3.ZERO,Mats.wood())
	Geo.box(board,Vector3(3.70,1.82,.024),Vector3(0,0,.074),Mats.solid(Color("#c8c0a2")))
	var survey:=StandardMaterial3D.new()
	survey.albedo_texture=load("res://shelved/art/county_survey.svg")
	survey.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var quad:=QuadMesh.new();quad.size=Vector2(3.68,1.79)
	Geo.mesh(board,quad,survey,Vector3(0,0,.104))
	for i in 5:
		var pin:=Vector3(-1.42+i*.69,[-.10,.33,-.43,.10,-.18][i],.13)
		pin_positions.append(board.position+pin+Vector3(0,0,.026))
		if Files.addresses()[i].id not in Files.CURRENT_ADDRESSES:continue
		Geo.box(board,Vector3(.51,.21,.019),pin,Mats.sheet(),Vector3(0,0,2-i))
		Geo.label(board,["ST ANNE’S","BLACKTHORN","NORTH QUAY","CINDER BECK","GREYWICK"][i],pin+Vector3(0,0,.018),Vector3.ZERO,25,.00082)
		Geo.cyl(board,.022,.025,pin+Vector3(0,.096,.018),Mats.solid(Color("#a33b2c")),Vector3(90,0,0))
	prop("records_shelf",Vector3(-5.3,0,-3.6))
	prop("shelf_binders",Vector3(4.35,0,-3.6))
	prop("office_chair",Vector3(-4.4,0,-.8),25)
	Geo.sign_plate(self,"COUNTY RECORDS  /  SHELVED FILES",Vector3(-1.35,3.04,-4.05),0,3.26,.27)
	var stamp:=Vector3(-3.3,.98,-1.62)
	Geo.box(self,Vector3(.14,.04,.10),stamp,Mats.dark_metal())
	Geo.cyl(self,.031,.13,stamp+Vector3.UP*.075,Mats.wood())
	Geo.box(self,Vector3(3.95,.09,.38),board.position+Vector3(0,-1,.12),Mats.wood())
	target("board","Planning Board",board.position,Vector3(3.8,1.9,.3),0)
	board_camera=Transform3D(Basis.IDENTITY,board.position+Vector3(1.40,0,2.70))
	desk(Vector3(2.3,0,-2.9),2.1)
	prop("field_case",Vector3(2.3,.91,-2.9),-8,1.55)
	target("kit","Equipment Counter",Vector3(2.3,1.13,-2.9),Vector3(1.5,.7,.95),0)
	desk(Vector3(-3.9,0,-1.7),1.85)
	prop("desk_lamp",Vector3(-4.45,.90,-1.75))
	Geo.box(self,Vector3(.73,.009,.40),Vector3(-3.76,.900,-1.64),Mats.leather(Color("#795c46")))
	prop("case_folio",Vector3(-3.7,.91,-1.65))
	var lenses:=Vector3(-3.36,.910,-1.48)
	for side in [-1,1]:
		Geo.torus(self,.028,.032,lenses+Vector3(side*.037,0,0),Mats.dark_metal())
		Geo.box(self,Vector3(.004,.004,.094),lenses+Vector3(side*.066,0,-.044),Mats.dark_metal())
	Geo.box(self,Vector3(.022,.005,.006),lenses,Mats.dark_metal())
	Geo.box(self,Vector3(.26,.007,.13),Vector3(3.03,.9,-2.61),Mats.sheet(),Vector3(0,-9,0))
	target("practice","Reference Desk",Vector3(-3.9,1,-1.65),Vector3(1.85,.56,.9),0)
	for i in 3:
		prop("filing_cabinet",Vector3(-4.05-i*.61,0,1.0),0)
	Geo.box(self,Vector3(.50,.21,.54),Vector3(-4.05,.89,1.35),Mats.metal_green())
	for i in mini(9,attempts.size()):
		Geo.box(self,Vector3(.40,.16,.03),Vector3(-4.05,1.00,1.2+i*.045),Mats.sheet())
	target("archive","Case Archive",Vector3(-4.9,.95,1.25),Vector3(1.05,1.5,.85),0)
	if not attempts.is_empty():
		var tab:=Vector3(-4.05,1.17,1.79)
		Geo.sign_plate(self,attempts[0].code,tab,0,.42,.095)
		target("folder","Filed attempt · "+str(attempts[0].code),tab,Vector3(.51,.32,.38),0)
	Geo.sign_plate(self,"CASE ARCHIVE",Vector3(-4.65,1.9,1.05),0,1.15,.22)
	lamp(Vector3(-1.3,3.05,-2.7),true)
	lamp(Vector3(2.3,2.85,-2.8),true)
	sound("light_buzz_loop.ogg",Vector3(0,3,-2),-25)
	sound("rain_loop.ogg",Vector3(-3.3,2.45,-4.41),-26)

func shell(centre: Vector3, cell: Vector2i, cells: Array, style: int, height: float) -> void:
	var floor_mat=[Mats.floor_lino(),Mats.wood(),Mats.concrete(),Mats.concrete(),Mats.pbr("wood",.8,true,Color("#6b5144"))][style]
	Geo.solid_box(self,Vector3(span.x,.2,span.y),centre-Vector3.UP*.1,floor_mat)
	if not (style==1 and cell==Vector2i(1,0) or style==2 and cell==Vector2i(1,-2)):
		var lid:Material=Mats.ceiling() if style==0 else Mats.pbr("wood",.48,true,Color("#62594c")) if style in [1,4] else Mats.pbr("concrete",.3,true,Color("#818887"))
		Geo.box(self,Vector3(span.x,.14,span.y),centre+Vector3.UP*(height+.08),lid)
	for side in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
		var horizontal:bool=side.y!=0
		var length:float=span.x if horizontal else span.y
		var normal:=Vector3(side.x,0,side.y)
		var tangent:=Vector3.RIGHT if horizontal else Vector3.BACK
		var mid:=centre+normal*(span.y/2 if horizontal else span.x/2)
		var open:bool=cell+side in cells
		if open and side in [Vector2i.LEFT,Vector2i.UP]:continue
		var pieces:Array=[[-(length+2.25)/4,(length-2.25)/2],[(length+2.25)/4,(length-2.25)/2]] if open else [[0,length]]
		var wall_mats: Array=[Mats.wall_cream(),Mats.pbr("concrete",.42,true,Color("#ad9b7e")),Mats.wall_green(),Mats.concrete(),Mats.solid(Color("#633f42"))]
		for piece in pieces:
			var size:=Vector3(piece[1],height,.18) if horizontal else Vector3(.18,height,piece[1])
			var loc:=mid+tangent*float(piece[0])
			if address_index in [3,4] and cell==Vector2i(0,-1) and side==Vector2i.RIGHT and float(piece[0])>0:
				Geo.solid_box(self,Vector3(.18,1.55,size.z),loc+Vector3.UP*.775,wall_mats[style])
				Geo.solid_box(self,Vector3(.18,height-2.67,size.z),loc+Vector3.UP*((height+2.67)/2),wall_mats[style])
				Geo.solid_box(self,Vector3(.07,1.12,size.z),loc+Vector3.UP*2.11,Mats.clear_glass())
				Geo.box(self,Vector3(.24,.09,size.z),loc+Vector3.UP*1.56,Mats.wood())
			else:Geo.solid_box(self,size,loc+Vector3.UP*height/2,wall_mats[style])
		if open:
			Geo.box(self,Vector3(2.26,.28,.2) if horizontal else Vector3(.2,.28,2.26),mid+Vector3.UP*2.63,Mats.wood())
		for beam in [-1,1]:
			Geo.box(self,Vector3(.13,height,.13),mid+tangent*(length*.42)*beam+Vector3.UP*height/2,Mats.wood() if style in [1,4] else Mats.metal_green())

func staff_details(p:Vector3,room:int) -> void:
	var ink:=Color("#263334")
	var ivory:=Mats.solid(Color("#dbceaa"),.87)
	match address_index:
		0:
			if room==1:
				var patch:=p+Vector3(-2,0,2)
				Geo.box(self,Vector3(.020,.60,.024),patch+Vector3(.58,.36,-.18),Mats.dark_metal())
				Geo.box(self,Vector3(1.34,.024,.024),patch+Vector3(-.08,.075,-.18),Mats.dark_metal())
			if room==3:
				var keys:=p+Vector3(1.8,1.51,-span.y*.5+.14)
				Geo.box(self,Vector3(.79,.43,.075),keys,Mats.wood())
				for i in 3:
					var hook:=keys+Vector3((i-1)*.20,.04,.06)
					Geo.torus(self,.024,.034,hook,Mats.chrome(),Vector3(90,0,0))
					Geo.box(self,Vector3(.018,.1,.018),hook-Vector3.UP*.075,Mats.chrome())
				Geo.label(self,"PORTERS   /   SERVICE KEYS",keys+Vector3(0,.15,.043),Vector3.ZERO,24,.0008,Color("#eee6cd"))
		1:
			if room==1:
				for x in [-.47,.47]:
					Geo.box(self,Vector3(.62,.003,2.9),p+Vector3(x,.004,1.05),Mats.pbr("wood",.9,true,Color("#978572")))
				var book:=p+Vector3(-2.41,1.01,-4.04)
				Geo.box(self,Vector3(.40,.052,.25),book,Mats.leather(Color("#583c32")),Vector3(0,7,0))
				Geo.box(self,Vector3(.32,.021,.22),book+Vector3(.003,.033,0),ivory,Vector3(0,7,0))
				Geo.box(self,Vector3(.021,.006,.28),book+Vector3(.065,.049,.025),Mats.fabric_double(Color("#703a37")),Vector3(0,7,0))
		2:
			if room==0:
				var counter:=p+Vector3(-3.4,1.06,-.3)
				for side in [-1,1]:
					Geo.box(self,Vector3(.052,1.08,.062),counter+Vector3(side*.92,.55,-.15),Mats.wood())
				Geo.box(self,Vector3(1.90,.075,.11),counter+Vector3(0,1.05,-.15),Mats.wood())
				var glass:=StandardMaterial3D.new()
				glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
				glass.albedo_color=Color(.64,.77,.71,.22);glass.roughness=.38
				Geo.box(self,Vector3(1.78,.57,.016),counter+Vector3(0,.73,-.15),glass)
				Geo.box(self,Vector3(.29,.012,.17),counter+Vector3(.55,.05,.22),ivory,Vector3(0,-12,0))
			if room==2:
				for i in 4:
					var tab:=p+Vector3(-3.4-.67+i*.45,1.09,.5+.606)
					Geo.box(self,Vector3(.21,.084,.013),tab,ivory)
					Geo.label(self,"R"+str(i+3),tab+Vector3(0,0,.009),Vector3.ZERO,22,.002,ink)
			if room==4:
				var trolley:=p+Vector3(3.21,0,2.40)
				Geo.box(self,Vector3(1.1,.10,.65),trolley+Vector3.UP*.35,Mats.wood())
				for x in [-.42,.42]:
					for z in [-.24,.24]:Geo.cyl(self,.12,.07,trolley+Vector3(x,.16,z),Mats.dark_metal(),Vector3(0,0,90),12)
				Geo.box(self,Vector3(.05,.70,.05),trolley+Vector3(.48,.72,0),Mats.metal_green())
		3:
			if room==2:
				var mark:=p+Vector3(1.8,1.24,-span.y*.5+.13)
				Geo.box(self,Vector3(.78,.037,.016),mark,Mats.solid(Color("#9c674b")))
				Geo.label(self,"SPRING HIGH WATER",mark+Vector3(0,.12,.012),Vector3.ZERO,30,.0013,Color("#e4d7ba"))
				for k in 5:Geo.box(self,Vector3(.09,.012,.014),mark+Vector3(.49,-.23+k*.11,.013),ivory)
			if room==1:
				for side in [-1,1]:
					var pipe:=p+Vector3(side*2.7,.58,1.38)
					Geo.cyl(self,.11,.86,pipe,Mats.metal_green(),Vector3(0,0,0),14)
					Geo.torus(self,.139,.17,pipe+Vector3.UP*.37,Mats.dark_metal())
		4:
			if room==0:
				var poster:=p+Vector3(2.78,1.86,-span.y*.5+.13)
				Geo.box(self,Vector3(.79,1.05,.023),poster,Mats.wood())
				Geo.box(self,Vector3(.71,.95,.011),poster+Vector3(0,0,.018),Mats.solid(Color("#c5ae86")))
				Geo.box(self,Vector3(.43,.45,.009),poster+Vector3(-.02,.049,.031),Mats.solid(Color("#6d4b52")),Vector3(0,0,-12))
				Geo.label(self,"LAST TRAIN",poster+Vector3(0,-.29,.043),Vector3.ZERO,36,.0026,ink)
				Geo.label(self,"SATURDAY  /  LATE SHOW",poster+Vector3(0,-.38,.043),Vector3.ZERO,26,.0013,ink)
			if room==4:
				for i in 2:
					var crate:=p+Vector3(2.9-i*.65,0,2.4)
					prop("cardboard_box",crate,i*6,.83)
					Geo.sign_plate(self,"REEL 17   /   "+("A" if i==0 else "B"),crate+Vector3(0,.25,.32),0,.41,.09)

func place_low_or_shelved(id:String, title:String, base:Vector3, room:int) -> void:
	var surface:=base
	var slant:=0.0
	match id:
		"blood":
			# The medical tin rests on the floor beside a fallen, stained packing strip.
			surface+=Vector3(.17,.11,.21)
			Geo.solid_box(self,Vector3(.83,.075,.46),base+Vector3(.14,.042,.20),Mats.wood(),Vector3(0,0,4))
			Geo.box(self,Vector3(.30,.007,.16),base+Vector3(.33,.096,.29),Mats.solid(Color("#633831")))
		"trace":
			desk(base,1.08)
			Geo.box(self,Vector3(.64,.07,.45),base+Vector3(.16,.94,.10),Mats.wood(),Vector3(11,0,0))
			surface+=Vector3(.15,1.00,.12)
			slant=11
		"letter":
			desk(base,1.18)
			# Open drawer with a front lip, unpainted runners and a loose letter.
			surface+=Vector3(0,.63,.49)
			for side in [-1,1]:
				Geo.box(self,Vector3(.032,.13,.43),base+Vector3(side*.31,.63,.44),Mats.wood())
			Geo.box(self,Vector3(.65,.035,.43),base+Vector3(0,.60,.44),Mats.wood())
			Geo.box(self,Vector3(.66,.09,.028),base+Vector3(0,.65,.665),Mats.wood())
			Geo.box(self,Vector3(.15,.021,.022),base+Vector3(0,.65,.69),Mats.dark_metal())
		"alternate":
			desk(base,1.15)
			for side in [-1,1]:
				Geo.box(self,Vector3(.035,.48,.35),base+Vector3(side*.49,1.13,-.10),Mats.metal_green())
			Geo.solid_box(self,Vector3(1.02,.04,.45),base+Vector3(0,1.36,-.10),Mats.wood())
			surface+=Vector3(.10,1.39,-.02)
	var sample:=id in ["blood","trace"]
	originals[id]=prop("tin_box" if sample else "case_folio",surface)
	originals[id].rotation_degrees.x=slant
	var hit_size:=Vector3(.55,.18,.39) if sample else Vector3(.54,.12,.32)
	target(id,title,surface+Vector3.UP*(.08 if sample else .035),hit_size,room)
	targets[id].rotation_degrees.x=slant

func field(c: Dictionary,packed:Array=[]) -> void:
	environment()
	address_index=c.site
	var address: Dictionary=Files.addresses()[address_index]
	room_names=address.rooms.duplicate()
	span=[Vector2(8,8),Vector2(7.5,10),Vector2(10,8),Vector2(10,9),Vector2(9,10)][address_index]
	var cells:Array=address.cells.map(func(x):return Vector2i(x[0],x[1]))
	var spare:Vector2i=[Vector2i(-1,0),Vector2i(1,-2),Vector2i(1,0),Vector2i(-1,0),Vector2i(1,0)][address_index]
	cells.append(spare)
	room_names.append(["Staff corridor","Vestry passage","Parcel passage","Inspection passage","Service passage"][address_index])
	for i in cells.size():
		var origin:=Vector3(cells[i].x*span.x,0,cells[i].y*span.y)
		if address_index in [3,4] and i==2:origin.y=.90
		centres.append(origin)
		var h:float=[3.5,5.7,4.2,5.0,5.8][address_index]
		shell(origin,cells[i],cells,address_index,h)
		lamp(origin+Vector3(-1.7,3.0,.6),address_index in [1,4],9)
		Geo.sign_plate(self,room_names[i],origin+Vector3(-2,1.85,-span.y/2+.18),0,2.05,.32)
		if i<5:
			dress(origin,i)
			architecture(origin,i)
			if c.version>=2:staff_details(origin,i)
		else:
			var adjacent:Vector2i=cells[0] if (cells[0]-spare).length_squared()==1 else cells[2]
			var axis:Vector2i=adjacent-spare
			var dp:=origin+Vector3(axis.x*span.x/2,0,axis.y*span.y/2)
			route_door=Geo.node(self,dp,90.0 if axis.x!=0 else 0.0)
			latch_slide=route_door.basis.x
			Geo.solid_box(route_door,Vector3(2.17,2.38,.10),Vector3.UP*1.19,Mats.metal_green())
			Geo.sign_plate(route_door,"SERVICE RELEASE",Vector3(0,1.43,.08),0,.8,.16)
			Geo.sign_plate(route_door,"SERVICE RELEASE",Vector3(0,1.43,-.08),180,.8,.16)
			target("latch","Service door · release latch",dp+Vector3.UP*1.1,Vector3(2.18,2.2,.38) if axis.x==0 else Vector3(.38,2.2,2.18),i)

	if address_index in [3,4]:
		var crossing:Vector3=centres[1]+Vector3(span.x/2-1.42,.40,0)
		Geo.solid_box(self,Vector3(3.00,.15,1.74),crossing,Mats.pbr("wood",.65),Vector3(0,0,17.4))
		# A second ramp approaches the raised booth from the service passage in the cinema.
		if address_index==4:
			Geo.solid_box(self,Vector3(1.7,.15,3.00),centres[3]+Vector3(0,.40,span.y/2-1.42),Mats.wood(),Vector3(-17.4,0,0))
			Geo.solid_box(self,Vector3(1.7,.15,3.00),centres[5]+Vector3(0,.40,-span.y/2+1.42),Mats.wood(),Vector3(17.4,0,0))

	var counts: Dictionary={}
	for id: String in c.records:
		var record: Dictionary=c.records[id]
		if id=="context" and address_index==1:
			var seat:=centres[4]+Vector3(2.4,0,2.1)
			Geo.solid_box(self,Vector3(1,.14,.42),seat+Vector3.UP*.46,Mats.wood())
			Geo.box(self,Vector3(1,.39,.09),seat+Vector3(0,.66,.23),Mats.wood())
			var screen:=Geo.solid_box(self,Vector3(1.7,1.78,.09),seat+Vector3(.0,.89,-1.9),Mats.wood())
			if c.version>=2:
				screen.get_child(0).set_meta("witness_screen",true)
				Geo.box(self,Vector3(1.04,2.62,.08),seat+Vector3(0,1.31,-3.44),Mats.wood())
				Geo.box(self,Vector3(1.17,.085,.15),seat+Vector3(0,2.65,-3.46),Mats.dark_metal())
				var ring_finish:=Mats.solid(Color("#bb9849"),.32,.72) if c.variant==0 else Mats.solid(Color("#e1ded1"),.30,.16)
				Geo.box(self,Vector3(.22,.075,.025),seat+Vector3(0,2.50,-3.37),ring_finish)
				Geo.torus(self,.052,.079,seat+Vector3(0,2.46,-3.34),ring_finish,Vector3(90,0,0))
				Geo.box(self,Vector3(.49,.29,.02),seat+Vector3(0,1.58,-3.38),Mats.dark_metal())
				Geo.box(self,Vector3(.39,.20,.021),seat+Vector3(0,1.58,-3.365),Mats.solid(Color("#171813")))
				Geo.box(self,Vector3(1.04,2.62,.08),seat+Vector3(-1.36,1.31,-3.44),Mats.wood())
				Geo.box(self,Vector3(1.17,.085,.15),seat+Vector3(-1.36,2.65,-3.46),Mats.dark_metal())
			target(id,"Check the marked witness position",seat+Vector3.UP*.74,Vector3(1,.63,.54),4)
			continue
		var room:int=record.room
		var index:int=counts.get(room,0)
		counts[room]=index+1
		var p:Vector3=centres[room]+Vector3([-2.15,2.25,-2.35,2.5,-1.7][index],0,[-span.y*.28,-span.y*.28,.95,1.30,span.y*.34][index])
		if c.version>=2 and id in ["blood","trace","letter","alternate"]:
			place_low_or_shelved(id,record.title,p,room)
			continue
		var work_surface:bool=c.version>=2 and id in ["context","period","transfer","original"]
		if work_surface:
			prop(WORKSTATIONS[address_index],p)
			Geo.collider(self,Vector3(1.24,.85,.67),p+Vector3.UP*.43,Vector3.ZERO,1)
		else:desk(p,1.28)
		if id in ["trace","blood"]:
			originals[id]=prop("tin_box",p+Vector3.UP*.91)
		elif id in ["first","second"]:
			originals[id]=prop("case_recorder",p+Vector3.UP*.91)
		else:
			originals[id]=prop("case_folio",p+Vector3.UP*.91)
		if not work_surface:
			Geo.sign_plate(self,record.title,p+Vector3(0,.88,.36),0,1.17,.155)
		else:
			var station_label:String=["EXCHANGE","PARISH RECORDS","REGISTERED POST","GAUGE OFFICE","FILM SERVICE"][address_index]
			Geo.sign_plate(self,station_label,p+Vector3(-.25,.84,.354),0,.41,.071)
		target(id,record.title,p+Vector3(0,1.03,0),Vector3(1.02,.37,.65),room)
	if c.version>=3:preload("res://shelved/building_traces.gd").furnish(self,c)
	var base:=centres[0]+Vector3(span.x*.29,0,span.y*.23)
	desk(base,1.65)
	prop("field_case",base+Vector3.UP*.9,0,1.25)
	for item_index in packed.size():
		var equipment_id: String="light_frame" if packed[item_index]=="Light frame" else "comparison_folio"
		prop(equipment_id,base+Vector3(-.6+item_index*1.17,.92,.19),6,1)
	target("lab","Field kit · portable laboratory",base+Vector3.UP*1.03,Vector3(1.5,.55,.88),0)
	var exit_pos:=centres[0]+Vector3(-2,0,span.y/2-.20)
	prop("door_leaf",exit_pos,180)
	target("exit","Return to the records office",exit_pos+Vector3.UP*1.1,Vector3(1.5,2.2,.5),0)
	Geo.sign_plate(self,"FIELD EXIT",exit_pos+Vector3(0,2.48,-.22),180,1.1,.22)
	sound(["admissions_clock.wav","chapel_air.wav","stores_vent.wav","power_hum_loop.ogg","light_buzz_loop.ogg"][address_index],centres[4]+Vector3(-1,2,-1),-26)
	sound(["exchange_fan.wav","rain_loop.ogg","wind_loop.ogg","generator_loop.ogg","chapel_air.wav"][address_index],centres[1]+Vector3(2,2,1),-19)

func toggle_latch() -> void:
	if not route_door or route_open:return
	route_open=true
	route_door.position+=latch_slide*2.25
	targets.latch.set_meta("caption","Service latch · open")
	GameState.play_3d("door_unlock",route_door.position,-10)

func dress(p: Vector3,i: int) -> void:
	match address_index:
		0:
			if i==1:
				var patch:=prop("switchboard",p+Vector3(-2,0,2))
				Fittings.operator(patch)
			elif i==0: Fittings.reception(self,p+Vector3(2.2,0,-.8),2.0)
			else: prop(["filing_cabinet","records_shelf","desk"][i-2],p+Vector3(-2.5,0,2.6))
		1:
			if i in [1,3]:
				for j in (3 if i==1 else 0):
					for side in [-1,1]:
						var pos:=p+Vector3(side*2.5,0,-.5+j*1.45)
						Geo.solid_box(self,Vector3(1.55,.14,.42),pos+Vector3.UP*.47,Mats.wood())
						Geo.box(self,Vector3(1.55,.48,.09),pos+Vector3(0,.73,.19),Mats.wood())
				for k in 5:
					Geo.box(self,Vector3(4.1,.20,.20),p+Vector3(-1.8,4.55,-4+k*2),Mats.wood(),Vector3(0,0,22))
					Geo.box(self,Vector3(4.1,.20,.20),p+Vector3(1.8,4.55,-4+k*2),Mats.wood(),Vector3(0,0,-22))
			if i==2: prop("folding_screen",p+Vector3(2,0,1))
			if i==4:
				for k in 3:prop("plant_dead",p+Vector3(-2+k*2,0,3.1))
		2:
			if i in [1,2]:
				for j in 2:
					var sp:=p+Vector3(-3.4+j*6.8,0,.5)
					for shelf in 5: Geo.box(self,Vector3(1.8,.045,1.2),sp+Vector3.UP*(.20+shelf*.43),Mats.wood())
					for divider in 5: Geo.box(self,Vector3(.04,1.75,1.2),sp+Vector3(-.89+divider*.45,1.08,0),Mats.wood())
			if i==4:
				for j in 10: Geo.cyl(self,.09,1.48,p+Vector3(-2.0,.85,.2+j*.25),Mats.chrome(),Vector3(0,0,90))
			prop("cardboard_box",p+Vector3(2.7,0,1.8),15,1.2)
		3:
			for k in 3:
				Geo.cyl(self,.15,span.y-.3,p+Vector3(-span.x*.43,1+k*.42,0),Mats.metal_green(),Vector3(90,0,0))
			if i==1:
				for j in 2:
					var pc:=p+Vector3(-2.7+j*5.4,1.1,.8)
					Geo.cyl(self,.74,1.6,pc,Mats.metal_green(),Vector3(90,0,0),24)
					Geo.torus(self,.45,.56,pc+Vector3(0,0,.85),Mats.chrome(),Vector3(90,0,0))
			if i==2:prop("electric_panel",p+Vector3(-2.5,1.2,2))
			if i==3:prop("workbench",p+Vector3(2.5,0,2))
		4:
			if i==1:
				Geo.box(self,Vector3(5.5,2.2,.06),p+Vector3(0,2.65,-4.7),Mats.sheet())
				for row in 3:
					for side in [-1,1]:
						for seat in 2:
							var pos:=p+Vector3(side*(1.28+seat*.82),.43,.3+row*1.22)
							Geo.box(self,Vector3(.64,.16,.53),pos,Mats.leather(Color("#723e43")))
							Geo.box(self,Vector3(.65,.60,.13),pos+Vector3(0,.32,.24),Mats.leather(Color("#723e43")))
				Geo.box(self,Vector3(1.4,.55,.10),p+Vector3(2.4,3.38,4.7),Mats.emissive(Color("#c9aa72"),.8))
			elif i==2:
				var machine:=p+Vector3(2.6,1.35,1.5)
				Geo.box(self,Vector3(.55,.65,.85),machine,Mats.dark_metal())
				for j in [-1,1]:Geo.cyl(self,.41,.13,machine+Vector3(0,.57,j*.35),Mats.chrome(),Vector3(0,0,90),28)
			else: prop("sideboard" if i==4 else "records_shelf",p+Vector3(-2.9,0,2.2))


func window_grid(at:Vector3,w:float,h:float,colour:Color) -> void:
	Geo.box(self,Vector3(w+.16,h+.16,.11),at,Mats.wood())
	Geo.box(self,Vector3(w,h,.10),at+Vector3(0,0,.065),Mats.emissive(colour,.51))
	for j in 4:
		Geo.box(self,Vector3(.035,h,.035),at+Vector3((j-1.5)*w/4,0,.13),Mats.dark_metal())
	Geo.box(self,Vector3(w,.04,.035),at+Vector3(0,.04,.13),Mats.dark_metal())

func architecture(p:Vector3,i:int) -> void:
	match address_index:
		0:
			if i==0:
				window_grid(p+Vector3(-2.25,2.14,-3.82),2.6,.81,Color("#b7c8b3"))
				prop("chair_row",p+Vector3(-3.4,0,1.9),90)
			if i==1:window_grid(p+Vector3(2.4,2.25,-3.82),2.3,.72,Color("#899e9b"))
		1:
			if i in [0,1,3]:
				for side in [-1,1]:
					var anchor:=p+Vector3(side*2.35,2.95,-4.83)
					window_grid(anchor,.87,1.64,Color("#92adb6"))
					for step in 4:
						Geo.box(self,Vector3(.94-step*.18,.17,.1),anchor+Vector3(0,.88+.14*step,0),Mats.emissive(Color("#adbdaf"),.5))
				if i==1:
					var altar:=p+Vector3(-2.45,0,-4.10)
					Geo.solid_box(self,Vector3(2.0,.13,.79),altar+Vector3.UP*.91,Mats.wood())
					for x in [-.78,.78]:Geo.box(self,Vector3(.20,.90,.54),altar+Vector3(x,.45,0),Mats.wood())
					Geo.box(self,Vector3(.11,.91,.10),altar+Vector3(0,1.48,-.1),Mats.wood())
					Geo.box(self,Vector3(.55,.10,.10),altar+Vector3(0,1.62,-.1),Mats.wood())
			if i==4:
				for x in [-3.1,-.8,1.7]:
					Geo.box(self,Vector3(.33,.56,.18),p+Vector3(x,.28,4.35),Mats.concrete())
		2:
			if i in [0,3]:
				window_grid(p+Vector3(-2.9,2.35,-3.8),2.3,1.0,Color("#a1b5b8"))
			if i==2:
				for k in 13:
					Geo.box(self,Vector3(.035,2.5,.04),p+Vector3(-3.8+k*.24,1.25,2.6),Mats.dark_metal())
				for k in 5:Geo.box(self,Vector3(3,.035,.04),p+Vector3(-2.36,.1+k*.57,2.6),Mats.dark_metal())
			if i in [0,1,4]:
				for x in [-.42,.42]:
					Geo.box(self,Vector3(.045,.009,span.y-.3),p+Vector3(x,.012,0),Mats.solid(Color("#393d38")))
				if i==0:
					Geo.box(self,Vector3(2.3,.10,.70),p+Vector3(-3.4,1.04,-.3),Mats.wood())
					Geo.sign_plate(self,"REGISTERED POST",p+Vector3(-3.4,1.38,-.3),0,1.45,.23)
		3:
			if i in [0,1,2]:window_grid(p+Vector3(2.7,2.9,-4.34),2.9,.95,Color("#b3c5a5"))
			if i==4:
				# Walkable sloped access to the inspection gantry; the flat route stays open below.
				var gantry:=p+Vector3(-3.9,.93,.8)
				Geo.solid_box(self,Vector3(1.45,.17,3.8),gantry,Mats.dark_metal())
				Geo.solid_box(self,Vector3(1.45,.14,3.1),gantry+Vector3(0,-.49,-3.31),Mats.metal_green(),Vector3(-18,0,0))
				for end in [-1,1]:
					Geo.box(self,Vector3(.045,.055,3.8),gantry+Vector3(end*.70,1.03,0),Mats.chrome())
					for j in 4:Geo.box(self,Vector3(.045,1,.045),gantry+Vector3(end*.70,.51,-1.7+j*1.1),Mats.chrome())
			if i==4:
				for j in 4:Geo.cyl(self,.23,.09,p+Vector3(-2.7+j*.57,1.82,-4.28),Mats.sheet(),Vector3(90,0,0))
		4:
			if i in [0,4]:
				var kiosk:=p+Vector3(-3.38,0,1.55)
				Geo.solid_box(self,Vector3(1.68,1.04,1.32),kiosk+Vector3.UP*.52,Mats.wood())
				for side in [-1,1]:Geo.box(self,Vector3(.07,.96,.08),kiosk+Vector3(side*.79,1.51,.59),Mats.chrome())
				Geo.box(self,Vector3(1.72,.13,1.37),kiosk+Vector3.UP*2.05,Mats.wood())
				Geo.sign_plate(self,"BOX OFFICE",kiosk+Vector3(0,2.04,.70),0,1.22,.21)
			if i==1:
				for side in [-1,1]:
					for fold in 6:
						Geo.cyl(self,.115,3.8,p+Vector3(side*(2.85+.17*fold),2.15,-4.55),Mats.fabric_double(Color("#672d35")),Vector3.ZERO,10)
			if i==2:
				window_grid(p+Vector3(2.3,2.13,-4.8),1.6,.65,Color("#bba976"))
