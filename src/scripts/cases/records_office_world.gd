extends Node3D
signal station_selected(id: String)
var props: Dictionary = {}
var board_camera := Transform3D.IDENTITY
var density: GPUParticles3D

class Station extends StaticBody3D:
	var title: String
	var use: Callable

	func get_prompt() -> String:
		return title

	func interact(_player: Node) -> void:
		use.call()

func target(id: String, title: String, point: Vector3, size: Vector3, _room: int) -> void:
	var station := Station.new()
	var bounds := BoxShape3D.new()
	bounds.size = size
	var shape := CollisionShape3D.new()
	shape.shape = bounds
	station.add_child(shape)
	station.title = title
	station.use = station_selected.emit.bind(id)
	station.collision_layer = 2
	station.collision_mask = 0
	station.position = point
	add_child(station)

func build_room() -> void:
	Geo.solid_box(self, Vector3(12,.20,9), Vector3.DOWN*.1, Mats.floor_lino())
	Geo.box(self, Vector3(12,.15,9), Vector3.UP*3.86, Mats.solid(Color("#aaa79c"),.95))
	for side in [-1,1]:
		if side==1:
			Geo.solid_box(self, Vector3(12,3.8,.18), Vector3(0,1.9,4.5), Mats.wall_cream())
		Geo.solid_box(self, Vector3(.18,3.8,9), Vector3(side*6,1.9,0), Mats.wall_cream())

func rear_windows() -> void:
	var wall:=Mats.wall_cream()
	var steel:=Mats.metal_green()
	var sill:=1.86
	var top:=2.94
	Geo.solid_box(self,Vector3(12,sill,.30),Vector3(0,sill*.5,-4.5),wall)
	Geo.solid_box(self,Vector3(12,3.8-top,.30),Vector3(0,(3.8+top)*.5,-4.5),wall)
	var edge:=-6.0
	for i in 5:
		var x:float=-4.5+i*2.15
		var left:=x-.95
		Geo.solid_box(self,Vector3(left-edge,top-sill,.30),Vector3((left+edge)*.5,2.4,-4.5),wall)
		edge=x+.95
		var bay:=Geo.node(self,Vector3(x,sill,-4.55))
		Geo.box(bay,Vector3(1.98,.058,.38),Vector3(0,0,.042),Mats.metal_cream())
		Geo.box(bay,Vector3(1.90,1.08,.018),Vector3(0,.54,-.055),Mats.glass())
		for j in 4:
			Geo.box(bay,Vector3(.034,1.08,.083),Vector3(-.93+j*.62,.54,0),steel)
		for y in [.022,.55,1.056]:
			Geo.box(bay,Vector3(1.90,.041,.08),Vector3(0,y,0),steel)
	Geo.solid_box(self,Vector3(6-edge,top-sill,.30),Vector3((edge+6)*.5,2.4,-4.5),wall)
	Geo.box(self,Vector3(20,9,.2),Vector3(0,3,-12),Mats.emissive(Color("#596a72"),.48))
	for x in [-5,-1,3]:
		Geo.box(self,Vector3(.24,4.2,.28),Vector3(x,2.1,-8.6),steel)
	Geo.box(self,Vector3(14,.18,.38),Vector3(0,3.30,-8.6),steel)

func add_photograph(board: Node3D, at: Vector3, index: int) -> void:
	var addresses := ["prijem","hudba","zasobovani","provoz"]
	var paper := StandardMaterial3D.new()
	paper.albedo_texture = load("res://assets/ui/pavilon_%s.jpg" % addresses[index])
	paper.roughness=1
	paper.metallic_specular=0
	var photo := QuadMesh.new()
	photo.size = Vector2(.64,.36)
	Geo.mesh(board, photo, paper, at)

func prop(id: String, at: Vector3, angle:=0.0, s:=1.0) -> Node3D:
	if not props.has(id):
		var path:="res://assets/models/"+id+".glb"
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
	env.ambient_light_energy=0.39*GameState.brightness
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
	for dx in [-.39,.39]:
		var h:=3.785-p.y
		Geo.cyl(self,.009,h,Vector3(p.x+dx,p.y+h*.5,p.z),Mats.dark_metal())
		Geo.cyl(self,.046,.017,Vector3(p.x+dx,3.776,p.z),Mats.metal_cream())
	Geo.box(self,Vector3(1.05,.08,.19),p,Mats.dark_metal())
	Geo.box(self,Vector3(.92,.03,.13),p-Vector3.UP*.052,Mats.emissive(colour,.85))
	Geo.omni(self,p-Vector3.UP*.19,colour,.79,radius,GameState.high_quality)

func desk(p: Vector3, width:=1.3) -> void:
	Geo.solid_box(self,Vector3(width,.085,.72),p+Vector3.UP*.85,Mats.wood())
	for x in [-1,1]:
		for z in [-1,1]:
			Geo.box(self,Vector3(.065,.82,.075),p+Vector3(x*(width/2-.08),.41,z*.28),Mats.metal_green())

func office(attempts: Array) -> void:
	environment()
	build_room()
	rear_windows()
	# Four field photographs share the board with the county survey.
	var board:=Geo.node(self,Vector3(-1.35,1.8,-3.93))
	Geo.box(board,Vector3(3.85,1.95,.11),Vector3.ZERO,Mats.wood())
	Geo.box(board,Vector3(3.70,1.82,.024),Vector3(0,0,.074),Mats.solid(Color("#c8c0a2")))
	var survey:=StandardMaterial3D.new()
	survey.albedo_texture=load("res://assets/ui/county_survey.svg")
	survey.roughness=1
	survey.metallic_specular=0
	survey.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var quad:=QuadMesh.new();quad.size=Vector2(3.68,1.79)
	Geo.mesh(board,quad,survey,Vector3(0,0,.104))
	for i in 4:
		var pin:=Vector3(-1.36+i*.90,[-.10,.33,-.43,.10,-.18][i],.13)
		add_photograph(board, pin+Vector3(0,.29,-.006), i)
		Geo.box(board,Vector3(.51,.21,.019),pin,Mats.sheet(),Vector3(0,0,2-i))
		Geo.label(board,["ST ANNE’S","BLACKTHORN","NORTH QUAY","GREYWICK"][i],pin+Vector3(0,0,.018),Vector3.ZERO,25,.00082)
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
	var kit:=prop("field_case",Vector3(2.3,.91,-2.9),-8,1.55)
	for dx in [-.26,.26]:
		Geo.cyl(kit,.016,.11,Vector3(dx,.105,-.229),Mats.chrome(),Vector3(0,0,90))
	for dz in [-.195,.191]:
		Geo.box(kit,Vector3(.71,.019,.018),Vector3(0,.103,dz),Mats.rubber())
	for dx in [-.339,-.121,.147,.339]:
		Geo.box(kit,Vector3(.021,.048,.37),Vector3(dx,.124,0),Mats.rubber())
	prop("tin_box",Vector3(3.12,.91,-3.04),-12,.52)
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
	for i in 4:
		Geo.box(self,Vector3(.21,.001,.003),Vector3(-3.76,.942,-1.69+i*.027),Mats.dark_metal())
	Geo.box(self,Vector3(.085,.012,.029),Vector3(-3.76,.944,-1.73),Mats.chrome())
	# Intake along the south wall leaves the central aisle clear.
	prop("chair_row",Vector3(-3.80,0,3.74),180,.78)
	Geo.collider(self,Vector3(1.98,.82,.59),Vector3(-3.80,.41,3.74))
	prop("cork_board",Vector3(-3.60,1.67,4.39),180,.84)
	prop("trash_bin",Vector3(-5.14,0,3.62))
	target("practice","Reference Desk",Vector3(-3.9,1,-1.65),Vector3(1.85,.56,.9),0)
	for i in 3:
		prop("filing_cabinet",Vector3(4.05+i*.61,0,1.0),0)
	Geo.box(self,Vector3(.50,.21,.54),Vector3(4.05,.89,1.35),Mats.metal_green())
	for dx in [-.23,.23]:
		Geo.box(self,Vector3(.016,.040,.34),Vector3(4.05+dx,.83,1.27),Mats.chrome())
	Geo.box(self,Vector3(.18,.024,.044),Vector3(4.05,.91,1.635),Mats.dark_metal())
	for i in mini(9,attempts.size()):
		Geo.box(self,Vector3(.40,.16,.03),Vector3(4.05,1.00,1.2+i*.045),Mats.sheet())
	target("archive","Case Archive",Vector3(4.9,.95,1.25),Vector3(1.05,1.5,.85),0)
	if not attempts.is_empty():
		var tab:=Vector3(4.05,1.17,1.79)
		Geo.sign_plate(self,attempts[0].code,tab,0,.42,.095)
		target("folder","Filed attempt · "+str(attempts[0].code),tab,Vector3(.51,.32,.38),0)
	Geo.sign_plate(self,"CASE ARCHIVE",Vector3(4.65,1.9,1.05),0,.73,.13)
	lamp(Vector3(-1.3,3.18,-2.47),true)
	lamp(Vector3(2.3,2.85,-2.8),true)
	sound("light_buzz_loop.ogg",Vector3(0,3,-2),-25)
	sound("rain_loop.ogg",Vector3(-3,2,-4.4),-25)
