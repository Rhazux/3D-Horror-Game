extends Node3D
const Unit = preload("res://scripts/cases/recovery_scene.gd")
var review:=preload("res://scripts/cases/unit_wall.gd").new()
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
	Geo.box(self, Vector3(12,.15,9), Vector3.UP*3.86, Mats.solid(Color("#898575"),.95))
	for side in [-1,1]:
		if side==1:
			Geo.solid_box(self, Vector3(12,3.8,.18), Vector3(0,1.9,4.5), Mats.solid(Color("#abb5aa"),.92))
		Geo.solid_box(self, Vector3(.18,3.8,9), Vector3(side*6,1.9,0), Mats.solid(Color("#abb5aa"),.92))

func rear_windows() -> void:
	var wall:=Mats.solid(Color("#abb5aa"),.92)
	var steel:=Mats.metal_green()
	var sill:=1.86
	var top:=2.94
	Geo.solid_box(self,Vector3(12,sill,.30),Vector3(0,sill*.5,-4.5),wall)
	Geo.solid_box(self,Vector3(12,3.8-top,.30),Vector3(0,(3.8+top)*.5,-4.5),wall)
	var edge:=-6.0
	for x: float in [-4.6,4.6]:
		var left:=x-.95
		Geo.solid_box(self,Vector3(left-edge,top-sill,.30),Vector3((left+edge)*.5,2.4,-4.5),wall)
		edge=x+.95
		var bay:=Geo.node(self,Vector3(x,sill,-4.55))
		Geo.box(bay,Vector3(2.07,.043,.384),Vector3(0,-.021,.18),Mats.wood())
		for edge_x in [-.984,.984]:
			Geo.box(bay,Vector3(.069,1.14,.075),Vector3(edge_x,.54,.22),steel)
		Geo.box(bay,Vector3(2.01,.082,.099),Vector3(0,1.089,.234),steel)
		var slats:=MultiMesh.new()
		var blade:=BoxMesh.new()
		blade.size=Vector3(1.92,.005,.056)
		blade.material=Mats.metal_cream()
		slats.transform_format=MultiMesh.TRANSFORM_3D
		slats.mesh=blade
		slats.instance_count=13
		for i in 13:slats.set_instance_transform(i,Transform3D(Basis(Vector3.RIGHT,-.39+.024*sin(i)),Vector3(0,1.05-.049*i,.253)))
		var shades:=MultiMeshInstance3D.new()
		shades.multimesh=slats
		bay.add_child(shades)
		for a in [-.67,.67]:Geo.box(bay,Vector3(.007,.67,.003),Vector3(a,.755,.287),Mats.skirting())
		Geo.box(bay,Vector3(1.98,.058,.38),Vector3(0,0,.042),Mats.metal_cream())
		Geo.box(bay,Vector3(1.90,1.08,.018),Vector3(0,.54,-.055),Mats.glass())
		for j in 4:
			Geo.box(bay,Vector3(.034,1.08,.083),Vector3(-.93+j*.62,.54,0),steel)
		for y in [.022,.55,1.056]:
			Geo.box(bay,Vector3(1.90,.041,.08),Vector3(0,y,0),steel)
	Geo.solid_box(self,Vector3(6-edge,top-sill,.30),Vector3((edge+6)*.5,2.4,-4.5),wall)
	Geo.box(self,Vector3(20,9,.2),Vector3(0,3,-12),Mats.emissive(Color("#425968"),.31))
	for x in [-5,-1,3]:
		Geo.box(self,Vector3(.24,4.2,.28),Vector3(x,2.1,-8.6),steel)
	Geo.box(self,Vector3(14,.18,.38),Vector3(0,3.30,-8.6),steel)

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
	env.ambient_light_color=Color("#8297ad")
	env.ambient_light_energy=0.174*GameState.brightness
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.ssao_enabled=GameState.high_quality
	env.ssao_radius=.52
	env.ssao_intensity=2.24
	env.ssao_power=1.38
	var we:=WorldEnvironment.new()
	we.environment=env
	add_child(we)

	density=GPUParticles3D.new()
	density.amount=10
	density.lifetime=5
	density.preprocess=3
	density.visibility_aabb=AABB(Vector3(-4,-2,-4),Vector3(8,5,8))
	var particles:=ParticleProcessMaterial.new()
	particles.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	particles.emission_box_extents=Vector3(3.2,1.3,3.2)
	particles.gravity=Vector3(.001,-.004,.001)
	particles.initial_velocity_min=.004
	particles.initial_velocity_max=.029
	particles.spread=180.
	particles.turbulence_enabled=true
	particles.turbulence_noise_strength=.31
	particles.turbulence_influence_min=.012
	particles.turbulence_influence_max=.037
	particles.scale_min=.45;particles.scale_max=1.0
	density.process_material=particles
	var fleck:=QuadMesh.new();fleck.size=Vector2(.004,.004)
	var dust:=StandardMaterial3D.new();dust.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	dust.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;dust.albedo_color=Color(.75,.72,.63,.36)
	dust.albedo_texture=Player.soft_fleck()
	dust.roughness=1.
	density.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
	Geo.omni(self,p-Vector3.UP*.19,colour,.68,radius,false)

func desk(p: Vector3, width:=2.25) -> void:
	var piece:=preload("res://scripts/cases/workshop.gd").attach(self,"issue",p)
	piece.scale.x=width/2.25
	Geo.collider(self,Vector3(width,.085,.72),p+Vector3.UP*.85)


const BOARD_SIZE := Vector2(2.80,1.575)
const BOARD_CENTER := Vector3(-1.61,2.0,-3.76)
const ORDER_CENTER := Vector3(1.42,2.0,-4.15)
var case_tools: Dictionary = {}
var board_frames: Array[Node3D] = []
var board_meshes: Array[MeshInstance3D] = []
var shelf_player: Node3D
var kit_player: Node3D

const Finishes:=preload("res://scripts/cases/kit_finishes.gd")
const Bench:=preload("res://scripts/cases/kit_desk.gd")
const Chassis:=preload("res://scripts/cases/field_terminal_shell.gd")
var fitted_models:Array=[]
var option_parts:={"case":[],"folder":[],"cabinet":[],"plaque":[],"lamp":[]}
var card_balance:Label3D


func office(attempts: Array) -> void:
	environment()
	build_room()
	rear_windows()
	architecture(attempts)
	planning_wall()
	reference_desk()
	issue_counter()
	filing_wall(attempts)
	departure()
	preload("res://scripts/cases/office_interior.gd").furnish(self)
	sound("rain_loop.ogg",Vector3(-4.6,2.4,-4.63),-20)
	sound("light_buzz_loop.ogg",Vector3(.1,3.32,-3.78),-33)

func architecture(attempts) -> void:
	var paint := Mats.wall_green()
	for side in [-1,1]:
		Geo.box(self,Vector3(.045,1.36,8.85),Vector3(side*5.88,.68,0),paint)
		Geo.box(self,Vector3(.065,.105,8.88),Vector3(side*5.85,.068,0),Mats.skirting())
		Geo.box(self,Vector3(.059,.045,8.88),Vector3(side*5.85,1.38,0),Mats.wood())
	for z in [-4.31,4.37]:
		Geo.box(self,Vector3(11.76,1.36,.055),Vector3(0,.68,z),paint)
		Geo.box(self,Vector3(11.76,.11,.08),Vector3(0,.065,z+(.04 if z<0 else -.04)),Mats.skirting())
	for x in [-5.62,5.62]:
		Geo.box(self,Vector3(.05,3.55,.055),Vector3(x,1.8,-4.25),Mats.dark_metal())
		for y in [.42,1.40,2.56]:
			Geo.box(self,Vector3(.09,.035,.075),Vector3(x,y,-4.24),Mats.metal_cream())
	Geo.box(self,Vector3(11.3,.047,.05),Vector3(0,3.53,-4.26),Mats.metal_green())
	for x in [-3.6,.2,3.7]:
		Geo.box(self,Vector3(.14,.20,8.83),Vector3(x,3.72,0),Mats.wood())
	Geo.box(self,Vector3(.55,.65,.08),Vector3(5.41,1.73,-4.22),Mats.metal_green())
	for x in [-4.6,4.6]:
		var wash := Geo.omni(self,Vector3(x,2.4,-4.10),Color("#70acce"),.76,4.2,false)
		wash.light_specular=.22
	prop("radiator",Vector3(-4.6,0,-4.00))
	records_return(attempts)

func records_return(attempts) -> void:
	# Working files behind the spawn. No furniture protrudes into the
	# entrance, board zoom or the standing area beside the issue counter.
	var casework:=Geo.node(self,Vector3(2.73,0,4.01),180)
	var oak:=preload("res://scripts/cases/address_finishes.gd").surface("oak_wood_planks",1.55,Color("#a17e5a"))
	var metal:=Mats.metal_green()
	var dark:=Mats.dark_metal()
	Geo.solid_box(casework,Vector3(3.42,.86,.56),Vector3.UP*.43,metal)
	Geo.box(casework,Vector3(3.5,.049,.64),Vector3.UP*.885,oak)
	for i in 5:
		var x:float=(i-2)*.674
		for y in [.268,.64]:
			Geo.box(casework,Vector3(.65,.346,.023),Vector3(x,y,.29),metal)
			Geo.box(casework,Vector3(.162,.034,.044),Vector3(x,y+.076,.32),dark)
			Geo.box(casework,Vector3(.119,.059,.012),Vector3(x,y-.014,.309),Mats.chrome())
			Geo.box(casework,Vector3(.105,.045,.004),Vector3(x,y-.014,.317),Mats.sheet())
	add_child(review)
	review.build(attempts)
	target("wall","Evidence wall",review.wall.position,Vector3(2.92,1.58,.15),0)
	target("dry","Whiteboard",review.dry.position,Vector3(1.91,1.26,.15),0)
	Unit.prop(casework,"folders",Vector3(.32,.911,0),.15)
	Unit.prop(casework,"box",Vector3(-1.32,.911,0),.06)
	for j in 3:
		var tray:=Geo.node(casework,Vector3(1.272,.912+j*.089,0))
		Geo.box(tray,Vector3(.31,.012,.4),Vector3.ZERO,dark)
		Geo.box(tray,Vector3(.245,.019,.345),Vector3.UP*.016,Mats.sheet())
		for x in [-.15,.15]: Geo.box(tray,Vector3(.01,.088,.394),Vector3(x,.038,0),metal)
	prop("case_folio",casework.to_global(Vector3(-.42,.912,.04)),14)
	work_light(Vector3(2.44,3.24,2.77),review.wall.position,Color("#ffddae"),1.18,61)
	prop("wall_clock",Vector3(-3.78,2.843,4.33),180)

func planning_wall() -> void:
	for side in 2:
		var frame := Geo.node(self,BOARD_CENTER if side == 0 else ORDER_CENTER)
		frame.rotation_degrees.y = 11.0 if side == 0 else 0.0
		board_frames.append(frame)
		var trim := Mats.wood()
		Geo.box(frame,Vector3(BOARD_SIZE.x+.10,BOARD_SIZE.y+.10,.095),Vector3(0,0,-.055),Mats.wood())
		for x in [-1,1]:
			var edge: float = x*(BOARD_SIZE.x*.5+.024)
			Geo.box(frame,Vector3(.048,BOARD_SIZE.y+.096,.097),Vector3(edge,0,0),trim)
			for y in [-1,1]:
				Geo.cyl(frame,.009,.006,Vector3(edge,y*(BOARD_SIZE.y*.5-.026),.053),Mats.chrome(),Vector3(90,0,0),12)
		for y in [-1,1]:
			Geo.box(frame,Vector3(BOARD_SIZE.x,.048,.097),Vector3(0,y*(BOARD_SIZE.y*.5+.024),0),trim)
		var detail:=Geo.node(frame,Vector3.ZERO)
		_joinery(detail,BOARD_SIZE,.046)
		var clip:=Mats.solid(Color("#987343"),.43,.67)
		for edge in [-1,1]:
			for y in [-1,1]:
				for offset in [.056,.122]:
					var anchor:=Vector3(edge*(BOARD_SIZE.x*.5-offset),y*(BOARD_SIZE.y*.5+.016),.081)
					Geo.cyl(detail,.0085,.007,anchor,clip,Vector3(90,0,0),16)
		# Rounded enamel pins aligned with the printed photograph margins.
		if side==0:
			for slot in 4:
				var pos:=Vector3(((430.+740.*(slot%2))/1600.-.5)*BOARD_SIZE.x,(.5-(126.+330.*floori(slot/2.))/900.)*BOARD_SIZE.y,.016)
				Geo.cyl(detail,.012,.026,pos,clip,Vector3(90,0,0),16)
				Geo.cyl(detail,.019,.012,pos+Vector3.BACK*.015,Mats.solid(Color("#892f20"),.32),Vector3(90,0,0),24)
				Geo.cyl(detail,.006,.003,pos+Vector3.BACK*.022,clip,Vector3(90,0,0),16)
		else:
			for x in [-.71,.66]:
				Geo.box(detail,Vector3(.195,.033,.014),Vector3(x,.556,.021),clip)
				Geo.cyl(detail,.009,.181,Vector3(x,.57,.033),Mats.chrome(),Vector3(0,0,90),20)
		StaticBatcher.merge(detail,func(_p:Vector3)->String:return "joinery")
		var front := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = BOARD_SIZE
		front.mesh = quad
		front.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		frame.add_child(front)
		board_meshes.append(front)
		var label := "Location photographs" if side == 0 else "Dispatch order"
		target("locations" if side == 0 else "dispatch",label,frame.position,Vector3(BOARD_SIZE.x,BOARD_SIZE.y,.13),0)
		get_child(-1).rotation.y = frame.rotation.y
		if side == 0:
			for x in [-1.12,1.12]:
				Geo.box(frame,Vector3(.047,1.06,.055),Vector3(x,-1.47,-.07),trim)
				Geo.box(frame,Vector3(.09,.042,.49),Vector3(x,-1.98,-.055),trim)
			Geo.collider(frame,Vector3(BOARD_SIZE.x+.1,BOARD_SIZE.y+.1,.105),Vector3(0,0,-.054))
		else:
			for s in [-1,1]:
				for y in [-.59,.59]:
					Geo.box(frame,Vector3(.095,.12,.112),Vector3(1.19*s,y,-.15),Mats.dark_metal())
			Geo.box(frame,Vector3(BOARD_SIZE.x,.043,.15),Vector3(0,-BOARD_SIZE.y*.5-.061,.02),trim)
	lamp(Vector3(1.33,3.39,-3.56),true,4.7)
	work_light(Vector3(.34,3.37,-2.66),Vector3(.05,1.9,-4.0),Color("#ffddae"),1.76,64)

func set_board_texture(texture:Texture2D) -> void:
	for side in 2:
		var material := StandardMaterial3D.new()
		material.albedo_texture = texture
		material.uv1_scale = Vector3(.5,1,1)
		material.uv1_offset = Vector3(.5*side,0,0)
		material.roughness = .94
		material.metallic_specular = .06
		material.emission_enabled = true
		material.emission_texture = texture
		material.emission_energy_multiplier = .27 if side==1 else .33
		material.albedo_color=Color("#a3a09c") if side==1 else Color("#c1bfba")
		board_meshes[side].material_override = material

func work_light(at: Vector3, aim: Vector3, col: Color, energy: float, cone: float) -> void:
	var light:=SpotLight3D.new()
	add_child(light)
	light.position=at
	light.look_at(aim)
	light.light_color=col
	light.light_energy=energy
	light.spot_range=6.0
	light.spot_angle=cone
	light.spot_attenuation=.75
	light.shadow_enabled=GameState.high_quality
	light.light_specular=.34

func _service_card(book:Node3D) -> void:
	var p:=Career.load_profile()
	var level:=Career.progress(p)
	var card:=Geo.node(book,Vector3(-.127,.0293,0))
	card.name="ServiceCard"
	card.rotation_degrees.z=-2
	var ink:=Color("#1a3b36")
	var green:=Mats.solid(ink,.52)
	var brass:=Mats.solid(Color("#bb8344"),.42,.58)
	var plane:=Vector3(-90,0,0)
	Geo.box(card,Vector3(.228,.0008,.297),Vector3.ZERO,green)
	Geo.box(card,Vector3(.224,.0007,.293),Vector3.UP*.00072,Mats.sheet())
	Geo.cyl(card,.027,.002,Vector3(0,.002,-.109),brass,Vector3.ZERO,8)
	Geo.cyl(card,.023,.002,Vector3(0,.003,-.109),green,Vector3.ZERO,8)
	Geo.label(card,"CCU",Vector3(0,.0044,-.109),plane,50,.00039,Color("#f8dea0"),STATION_FACE)
	Geo.label(card,"SERVICE RECORD",Vector3(0,.0016,-.064),plane,43,.00051,ink,INDEX_FACE)
	Geo.label(card,"%s   /   Level %d"%[level.rank,level.level],Vector3(0,.0016,-.029),plane,39,.00041,ink,INDEX_FACE)
	Geo.box(card,Vector3(.186,.0004,.007),Vector3(0,.0014,-.003),green)
	var bar:float=.186*level.ratio
	if bar>.00001:Geo.box(card,Vector3(bar,.0004,.007),Vector3(-.093+bar*.5,.0019,-.003),brass)
	Geo.label(card,"%d / %d XP    ·    %d to go"%[level.current,level.needed,level.remaining],Vector3(0,.0016,.021),plane,38,.00039,ink,INDEX_FACE)
	Geo.label(card,"%d XP total"%level.xp,Vector3(0,.0016,.045),plane,38,.00041,ink,INDEX_FACE)
	Geo.label(card,"%d cases proved"%p.get("closures",{}).size(),Vector3(0,.0016,.074),plane,41,.00043,ink,INDEX_FACE)
	var right:=Geo.node(book,Vector3(.127,.0293,0))
	right.name="ServiceMethods"
	Geo.box(right,Vector3(.227,.0009,.297),Vector3.ZERO,Mats.sheet())
	Geo.box(right,Vector3(.195,.0006,.002),Vector3(0,.0007,-.085),green)
	Geo.label(right,"FIELD METHODS",Vector3(0,.0016,-.113),plane,46,.0005,ink,STATION_FACE)
	var lines:=["Every address is open","Field kit   /   1 to 6","Journal   /   J","Return with your report"]
	if level.level>=2:lines=["R   /   Raking light","[   ]    Adjust angle","AP-2   /   Dual deck","K   /   Workshop"]
	if level.level>=3:lines[3]="G   /   Trace a frame"
	for k in lines.size():Geo.label(right,lines[k],Vector3(0,.0016,-.059+k*.03),plane,36,.00042,ink,INDEX_FACE)
	Geo.box(right,Vector3(.195,.0006,.002),Vector3(0,.0007,.057),brass)
	Geo.label(right,"NEXT   /   LEVEL %d"%(level.level+1),Vector3(0,.0016,.081),plane,36,.00046,ink,STATION_FACE)
	Geo.label(right,Career.milestone(level.level+1),Vector3(0,.0016,.108),plane,36,.00034,ink,INDEX_FACE)
	card_balance=Geo.label(card,"%d Coins"%Career.credits(p),Vector3(0,.0016,.106),plane,49,.0005,ink,STATION_FACE)

func reference_desk() -> void:
	var at:=Vector3(-3.48,0,-.58)
	Unit.prop(self,"bureau",at,PI*.5)
	Geo.collider(self,Vector3(.82,.8,1.80),at+Vector3.UP*.40)
	preload("res://scripts/cases/workshop.gd").attach(self,"office_chair",at+Vector3(-1.04,0,.20),deg_to_rad(-74))
	var reading:=Unit.prop(self,"lamp",at+Vector3(-.17,.794,-.69),-.34)
	option_parts.lamp.append(reading)
	Geo.cyl(reading,.111,.004,Vector3(.15,.303,.14),Mats.emissive(Color("#ffd28d"),2.21))
	Geo.omni(self,at+Vector3(-.076,1.073,-.513),Color("#ffce88"),.215,1.034,false)
	Unit.prop(self,"telephone",at+Vector3(-.19,.794,.68),PI*.45)
	Unit.prop(self,"mug",at+Vector3(-.22,.801,-.35),1.14)
	work_light(at+Vector3(-.08,1.073,-.515),at+Vector3(.01,.805,-.27),Color("#ffd7a3"),1.24,49)
	var book:=Geo.node(self,at+Vector3(.02,.818,.08))
	book.rotation_degrees.y=78
	option_parts.folder.append(Geo.box(book,Vector3(.53,.033,.34),Vector3.ZERO,Mats.leather(Color("#4b3428"))))
	for side in [-1,1]:
		Geo.box(book,Vector3(.246,.013,.316),Vector3(side*.127,.022,0),Mats.sheet(),Vector3(0,0,side*2))
	_service_card(book)
	var ink := Color("#43352b")
	for i in 3:
		var note := ["RECORD THE TIME","CHECK THE SOURCE","VERIFY THE ALIBI"][i] as String
		Geo.label(book,note,Vector3(.127,.036,-.074+i*.063),Vector3(-90,0,0),23,.00044,ink)
		Geo.box(book,Vector3(.176,.001,.001),Vector3(.127,.035,-.054+i*.063),Mats.dark_metal())
	# Bookmark, elastic band and brass clips on the field manual.
	Geo.box(book,Vector3(.012,.001,.383),Vector3(.016,.033,.025),Mats.leather(Color("#823c35")))
	for z in [-.093,.093]:
		Geo.cyl(book,.003,.032,Vector3(-.006,.035,z),Mats.chrome(),Vector3(90,0,0),10)
	var tray:=Geo.node(self,at+Vector3(.265,.803,-.39),-7)
	Geo.box(tray,Vector3(.135,.012,.274),Vector3.UP*.006,Mats.wood())
	for side in [-1,1]:
		Geo.box(tray,Vector3(.009,.027,.27),Vector3(side*.063,.014,0),Mats.wood())
		Geo.box(tray,Vector3(.13,.027,.008),Vector3(0,.014,side*.132),Mats.wood())
		var pen:=Geo.node(tray,Vector3(side*.024,.020,.016),side*7)
		Geo.cyl(pen,.007,.145,Vector3.ZERO,Mats.dark_metal(),Vector3(90,0,0),12)
		Geo.cyl(pen,.008,.032,Vector3(0,0,-.059),Mats.chrome(),Vector3(90,0,0),12)
		Geo.box(pen,Vector3(.003,.004,.043),Vector3(0,.008,-.049),Mats.chrome())
	Unit.prop(self,"folders",at+Vector3(.174,.794,.667),1.52)
	Unit.prop(self,"calendar",at+Vector3(.25,.794,.411),-1.42)
	Unit.prop(self,"pending",at+Vector3(.052,.794,-.603),1.48)
	Unit.prop(self,"box",at+Vector3(-.01,0,-1.235),.16)
	Geo.collider(self,Vector3(.54,.34,.43),at+Vector3(-.01,.17,-1.235))
	target("service","Service record",at+Vector3(.02,.954,.08),Vector3(.64,.27,.39),0)
	target("practice","Investigation book",at+Vector3(.04,.987,.58),Vector3(.66,.36,.53),0)

func issue_counter() -> void:
	var at:=Vector3(3.44,0,-1.45)
	desk(at,2.25)
	Geo.box(self,Vector3(1.96,.14,.56),at+Vector3.UP*.72,Mats.wood())
	for x in [-.48,.48]:
		Geo.box(self,Vector3(.90,.23,.04),at+Vector3(x,.64,.34),Mats.metal_green())
		Geo.box(self,Vector3(.17,.024,.044),at+Vector3(x,.65,.381),Mats.chrome())
	var kit:=Geo.node(self,at+Vector3(-.14,.939,0))
	Unit.prop(kit,"latches",Vector3.ZERO)
	option_parts.case.append(Geo.box(kit,Vector3(.91,.093,.51),Vector3.ZERO,Mats.leather(Color("#433b30"))))
	Geo.box(kit,Vector3(.84,.018,.45),Vector3(0,.05,0),Mats.rubber())
	var lid:=Geo.node(kit,Vector3(0,.072,-.23))
	lid.rotation_degrees.x=-14
	Unit.prop(lid,"refills",Vector3(0,0,.037))
	for s in [-1,1]:
		Geo.box(lid,Vector3(.013,.459,.011),Vector3(.451*s,.21,.023),Mats.chrome())
	Geo.box(lid,Vector3(.91,.011,.012),Vector3(0,.438,.023),Mats.chrome())
	Geo.label(lid,"FIELD SERVICES    /    SAMPLE STOCK     ·     04",Vector3(0,.36,.038),Vector3.ZERO,26,.00079,Color("#eee5c5"))
	option_parts.case.append(Geo.box(lid,Vector3(.91,.46,.046),Vector3(0,.21,0),Mats.leather(Color("#403a32"))))
	Geo.box(lid,Vector3(.85,.396,.012),Vector3(0,.21,.03),Mats.rubber())
	for side in [-1,1]:
		Geo.cyl(kit,.018,.12,Vector3(side*.31,.049,-.23),Mats.chrome(),Vector3(0,0,90))
		Geo.box(kit,Vector3(.065,.059,.02),Vector3(side*.31,0,.257),Mats.chrome())
	for x in [-.414,-.272,-.166,-.063,.132,.259,.414]:
		Geo.box(kit,Vector3(.018,.041,.44),Vector3(x,.073,0),Mats.rubber())
	var holder:=Geo.node(kit,Vector3(-.343,.084,0))
	holder.rotation_degrees.x=-90
	_display_body(holder,"torch")
	Geo.box(kit,Vector3(.059,.004,.161),Vector3(-.343,.059,0),Mats.rubber())
	Geo.box(kit,Vector3(.1,.001,.022),Vector3(-.343,.060,.159),Mats.sheet())
	Geo.label(kit,"LIGHT",Vector3(-.343,.0613,.159),Vector3(-90,0,0),24,.00048,Color("#29322e"))
	var cradle:=Geo.node(kit,Vector3(.034,.096,0))
	cradle.rotation_degrees.x=-90
	var lens_body:=_display_body(cradle,"camera",false)
	var lens_bounds:Vector3=lens_body.get_meta("bounds")
	cradle.position.y=.059+lens_bounds.z*.5
	Geo.box(kit,Vector3(.10,.001,.022),Vector3(.034,.060,.159),Mats.sheet())
	Geo.label(kit,"CAMERA",Vector3(.034,.0613,.159),Vector3(-90,0,0),24,.00048,Color("#29322e"))
	for id in ["print","sample","lift_tape","tweezers"]:
		var x:float={"print":-.115,"sample":-.219,"lift_tape":.337,"tweezers":.195}[id]
		var y:float={"print":.080,"sample":.069,"lift_tape":.064,"tweezers":.067}[id]
		var tool:=Geo.node(kit,Vector3(x,y,.038))
		tool.rotation_degrees.x=-90
		tool.set_meta("rest",y)
		if id in ["print","sample"]:case_tools[id]=tool
		Instruments.tool_body(tool,id)
		_register_model(tool,id)
		for z in [-.002,.062]:
			var h:float=y-.059-(.007 if id=="print" else .003)
			Geo.box(kit,Vector3(.039,h,.01),Vector3(x,.059+h*.5,z),Mats.rubber())
		var tag:=Vector3(x,.060,.159)
		Geo.box(kit,Vector3(.069 if id in ["print","sample"] else .081,.001,.022),tag,Mats.sheet())
		var title:String={"print":"PRINT","sample":"SWAB","lift_tape":"LIFT","tweezers":"FORCEPS"}[id]
		Geo.label(kit,title,tag+Vector3.UP*.0013,Vector3(-90,0,0),24,.00048,Color("#29322e"))
	for device:String in ["ap2","ls3"]:
		var seat:=Geo.node(self,at+Vector3(.675,.911,.148 if device=="ap2" else -.148))
		seat.name=device.to_upper()
		seat.rotation_degrees.x=-90
		var body:Node3D=(Chassis.AP2 if device=="ap2" else Chassis.LS3).instantiate()
		seat.add_child(body)
		_register_model(body,device)
		Geo.label(seat,"AP-2    ARCHIVE RECORDER" if device=="ap2" else "COUNTY RECORDS    /    FIELD WORKSTATION LS-3",Vector3(-.059,.094,.0197) if device=="ap2" else Vector3(-.055,-.095,.0197),Vector3.ZERO,42,.000106)
		if device=="ap2":kit_player=seat
	# One open tin. The previous stack put the upper boxes through the
	# lids below. Three unopened rolls now sit on the felt insert.
	var tin:=prop("tin_box",at+Vector3(-.862,.8925,-.043),-8,.74)
	var film:=Geo.node(tin,Vector3(0,.01,0))
	film.scale=Vector3.ONE/.74
	Geo.box(film,Vector3(.170,.007,.098),Vector3.UP*.0035,Mats.rubber())
	var ochre:=Mats.solid(Color("#dbac4d"),.56)
	var cap:=Mats.solid(Color("#26282a"),.43)
	for x in [-.049,0.,.049]:
		var roll:=Geo.node(film,Vector3(x,.007,0))
		Geo.cyl(roll,.015,.048,Vector3.UP*.024,cap,Vector3.ZERO,20)
		Geo.cyl(roll,.0154,.029,Vector3.UP*.024,ochre,Vector3.ZERO,20)
		Geo.cyl(roll,.0168,.005,Vector3.UP*.047,cap,Vector3.ZERO,20)
		Geo.cyl(roll,.011,.0006,Vector3.UP*.0498,Mats.sheet(),Vector3.ZERO,20)
		Geo.label(roll,"36",Vector3.UP*.0503,Vector3(-90,0,0),27,.00038,Color("#213030"),INDEX_FACE)
	StaticBatcher.merge(film,func(_p:Vector3)->String:return "film")
	var slip:=Geo.node(self,at+Vector3(-.876,.894,.147),-5)
	Geo.box(slip,Vector3(.194,.003,.11),Vector3.ZERO,Mats.sheet())
	Geo.box(slip,Vector3(.164,.0003,.0016),Vector3(0,.00185,-.004),cap)
	Geo.label(slip,"FILM STOCK   /   35 mm",Vector3(0,.002,-.027),Vector3(-90,0,0),32,.00053,Color("#24352c"),INDEX_FACE)
	Geo.label(slip,"ISO 400    ·    36 EXP.",Vector3(0,.002,.021),Vector3(-90,0,0),28,.00045,Color("#67331c"),INDEX_FACE)
	_equipment_wall()
	prop("field_case",Vector3(3.36,.02,-3.64),-5,.84)
	Unit.prop(self,"stacks1",Vector3(5.197,0,-3.647),-.015)
	Geo.box(self,Vector3(.42,.075,.009),at+Vector3(0,.614,.382),Mats.solid(Color("#bb9554"),.43,.57))
	Geo.label(self,"K    EQUIPMENT",at+Vector3(0,.614,.388),Vector3.ZERO,52,.00071,Color("#1a2622"),STATION_FACE)
	target("kit","K   Equipment",at+Vector3(0,1.04,0),Vector3(2.2,.72,.76),0)
	lamp(Vector3(3.38,2.70,-1.93),true,3.6)
	work_light(Vector3(3.40,2.59,-1.98),at+Vector3.UP*.96,Color("#ffdda1"),1.45,46)

func filing_wall(attempts: Array) -> void:
	for i in 3:
		var at:=Vector3(-4.80+i*.64,0,-3.55)
		option_parts.cabinet.append(Unit.prop(self,"cabinet",at))
		if i<2:Unit.prop(self,"box",at+Vector3.UP*1.32,.04*i)
		Geo.collider(self,Vector3(.51,1.32,.60),at+Vector3.UP*.66)
		for j in 3:
			Geo.sign_plate(self,["A – H","I – P","Q – Z"][j],at+Vector3(0,.32+j*.35,.32),0,.22,.07)
	var tray:=Vector3(-3.52,.83,-3.09)
	Geo.box(self,Vector3(.48,.033,.57),tray,Mats.metal_green())
	for dx in [-.234,.234]:
		Geo.box(self,Vector3(.018,.19,.56),tray+Vector3(dx,.085,0),Mats.metal_green())
		Geo.box(self,Vector3(.015,.028,.52),tray+Vector3(dx,.01,0),Mats.chrome())
	Geo.box(self,Vector3(.48,.21,.035),tray+Vector3(0,.1,.275),Mats.metal_green())
	Geo.box(self,Vector3(.18,.025,.052),tray+Vector3(0,.12,.305),Mats.chrome())
	Unit.prop(self,"hangers",tray+Vector3(0,.017,.05))
	if not attempts.is_empty():
		Geo.sign_plate(self,str(attempts[0].code),tray+Vector3(0,.213,.297),0,.37,.075)
	Unit.prop(self,"box",Vector3(-4.52,0,-2.962),.14)
	Geo.sign_plate(self,"CASE ARCHIVE",Vector3(-4.14,1.75,-3.73),0,1.12,.15)
	target("archive","Case archive",Vector3(-4.15,.88,-3.27),Vector3(2.02,1.58,.85),0)
	work_light(Vector3(-3.48,2.79,-2.61),tray,Color("#efd6aa"),1.4,48)

func departure() -> void:
	var at:=Vector3(5.84,0,.98)
	var entrance:=Geo.node(self,at)
	entrance.rotation_degrees.y=-90
	Geo.box(entrance,Vector3(1.25,2.30,.09),Vector3(0,1.15,0),Mats.dark_metal())
	Geo.box(entrance,Vector3(1.11,2.19,.08),Vector3(0,1.105,.082),Mats.wood())
	Geo.box(entrance,Vector3(.38,.47,.026),Vector3(0,1.63,.133),Mats.glass())
	Geo.box(entrance,Vector3(.155,.028,.065),Vector3(.39,.99,.157),Mats.chrome())
	Geo.sign_plate(entrance,"DISPATCH",Vector3(0,2.42,.09),0,.82,.16)
	target("dispatch","Prepare departure",at+Vector3(-.17,1.0,0),Vector3(.32,1.85,1.16),0)

func _register_model(root:Node3D,id:String) -> void:
	fitted_models.append([root,id])
	# Keep the original local coordinate systems on refinishable pieces.
	# Non-changing bristles and fittings may still be batched together.
	if id in ["torch","camera","ap2","ls3"]:
		root.set_meta("no_batch",true)
	else:
		for part:MeshInstance3D in root.find_children("*","MeshInstance3D",true,false):
			if part.has_meta("finish_zone"):part.set_meta("no_batch",true)

func display_loadout(tool: String, upgraded: bool) -> void:
	var p:=Career.load_profile()
	for entry:Array in fitted_models:
		Finishes.fit(entry[0],entry[1],Career.active_skin(p,entry[1]))
	for key:String in option_parts:
		for part:Node3D in option_parts[key]:
			Bench.decorate(part,key,Career.extra_active(p,key))
	if card_balance:card_balance.text="%d Coins"%Career.credits(p)
	for id: String in case_tools:
		case_tools[id].position.y=case_tools[id].get_meta("rest")+(.008 if tool==id else 0.)
	kit_player.set_meta("dual_deck",upgraded)

const Tray = preload("res://scripts/cases/field_kit.gd")
const Instruments = preload("res://scripts/cases/pavilion_fittings.gd")
const Equipment = preload("res://scripts/cases/field_hand_rig.gd")
const INDEX_FACE := "res://assets/fonts/LiberationSansNarrow-Bold.ttf"
const STATION_FACE := "res://assets/fonts/Anton-Regular.ttf"

# Recessed rail, inner bead and slotted screws. Local front is +Z.
func _joinery(parent:Node3D, size:Vector2, depth:float) -> void:
	var brass:=Mats.solid(Color("#987445"),.4,.62)
	var shadow:=Mats.solid(Color("#241914"),.58)
	var rim:=Mats.solid(Color("#603a25"),.55)
	for s in [-1,1]:
		for detail:Array in [[.046,0.,.019,shadow],[.038,.014,.017,rim],[.006,.026,.004,brass],[.006,.018,.019,shadow]]:
			var w:float=detail[0]
			var edge:float=.038 if detail[3]==shadow and w<.01 else .017
			var z:float=depth+detail[1]
			Geo.box(parent,Vector3(w,size.y+edge*2+w,detail[2]),Vector3((size.x*.5+edge)*s,0,z),detail[3])
			Geo.box(parent,Vector3(size.x+edge*2-w,w,detail[2]),Vector3(0,(size.y*.5+edge)*s,z),detail[3])
		for y in [-1,1]:
			var p:=Vector3(s*(size.x*.5+.016),y*(size.y*.5+.016),depth+.033)
			Geo.cyl(parent,.013,.008,p,brass,Vector3(90,0,0),16)
			Geo.box(parent,Vector3(.016,.002,.001),p+Vector3.BACK*.0041,shadow,Vector3(0,0,y*31+s*16))

func _display_body(parent:Node3D, kind:String, to_visitor:=true) -> Node3D:
	var root:=Geo.node(parent,Vector3.ZERO)
	root.name="Model_"+kind
	if Equipment.SOLIDS.has(kind):
		var tool:=Equipment.SOLIDS[kind].instantiate() as Node3D
		root.add_child(tool)
		# The shelf faces the visitor. The view rig normally sees the back.
		if kind=="camera":tool.rotation_degrees.y=163 if to_visitor else 180
	else:
		Instruments.tool_body(root,kind)
	var box:=AABB()
	var first:=true
	for mesh:MeshInstance3D in root.find_children("*","MeshInstance3D",true,false):
		var part:AABB=(parent.global_transform.affine_inverse()*mesh.global_transform)*mesh.get_aabb()
		box=part if first else box.merge(part)
		first=false
	root.position=-box.get_center()
	root.set_meta("bounds",box.size)
	_register_model(root,kind)
	return root

func _equipment_wall() -> void:
	var cabinet:=Geo.node(self,Vector3(3.765,1.93,-3.99))
	cabinet.name="EquipmentCabinet"
	var fittings:=Geo.node(cabinet,Vector3.ZERO)
	var brass:=Mats.solid(Color("#b18a52"),.48,.61)
	var iron:=Mats.dark_metal()
	var ink:=Color("#1a2521")
	var bone:=Color("#f4e3b9")
	var felt:=Mats.leather(Color("#26423f")).duplicate() as StandardMaterial3D
	felt.roughness=.97
	felt.metallic_specular=.14
	var enamel:=Mats.solid(Color("#153132"),.4,.12)
	var cotton:=Mats.solid(Color("#d4bd92"),1.)
	cotton.metallic_specular=.04
	var edges:=Mats.solid(Color("#573821"),.83)
	var rubber:=Mats.rubber()
	# Cabinet depth and book-matched support stiles. Attach below the sill.
	Geo.box(fittings,Vector3(1.68,1.033,.067),Vector3.ZERO,Mats.wood())
	Geo.box(fittings,Vector3(1.666,1.00,.119),Vector3(0,0,-.085),edges)
	for s in [-1,1]:
		var post:=Vector3(.754*s,-1.182,-.132)
		Geo.box(fittings,Vector3(.075,1.48,.126),post,Mats.wood())
		Geo.box(fittings,Vector3(.092,.042,.183),Vector3(post.x,-1.901,post.z),iron)
		for y in [-.69,-1.54]:
			Geo.box(fittings,Vector3(.067,.041,.19),Vector3(post.x,y,-.235),iron)
			Geo.cyl(fittings,.011,.008,Vector3(post.x,y,-.066),brass,Vector3(90,0,0),18)
	Geo.box(fittings,Vector3(1.46,.06,.062),Vector3(0,-.575,-.123),edges)
	Geo.box(fittings,Vector3(1.596,.963,.014),Vector3(0,0,.038),felt)
	_joinery(fittings,Vector2(1.594,.958),.05)
	for s in [-1,1]:
		Geo.box(fittings,Vector3(1.676,.039,.127),Vector3(0,s*.508,.087),Mats.wood())
		Geo.box(fittings,Vector3(1.67,.005,.009),Vector3(0,s*.508,.151),brass)
		Geo.box(fittings,Vector3(.03,1.,.112),Vector3(s*.82,0,.091),edges)
	Geo.box(fittings,Vector3(1.554,.144,.012),Vector3(0,.381,.057),brass)
	option_parts.plaque.append(Geo.box(fittings,Vector3(1.538,.129,.006),Vector3(0,.381,.065),enamel))
	option_parts.plaque.back().set_meta("no_batch",true)
	Geo.label(cabinet,"FIELD  EQUIPMENT",Vector3(0,.385,.070),Vector3.ZERO,92,.00073,bone,STATION_FACE)
	for s in [-1,1]:
		Geo.label(cabinet,"COLD CASE UNIT" if s<0 else "ISSUE     /     06",Vector3(.534*s,.381,.070),Vector3.ZERO,56,.00055,bone,INDEX_FACE)
		for y in [.34,.421]:Geo.cyl(fittings,.006,.003,Vector3(.748*s,y,.069),brass,Vector3(90,0,0),16)
	var slots:=Geo.node(cabinet,Vector3.ZERO)
	slots.name="FieldKit"
	for i in Tray.IDS.size():
		var id:String=Tray.IDS[i]
		var x:float=(float(i)-2.5)*.255
		var cell:=Geo.node(slots,Vector3(x,.097,.06))
		cell.name="Slot%d"%(i+1)
		cell.set_meta("tool",id)
		cell.set_meta("caption",Tray.NAMES[i])
		var tool:=_display_body(cell,id)
		var bounds:Vector3=tool.get_meta("bounds")
		# Real metre units. The holder meets the underside, leaving the face free.
		var gap:=bounds.z*.5+.013
		tool.position.z+=gap
		var y:float=cell.position.y-bounds.y*.5
		var w:=maxf(.049,bounds.x+.027)
		var depth:=bounds.z+.025
		Geo.box(fittings,Vector3(w,.009,depth),Vector3(x,y-.006,.06+depth*.5),iron)
		Geo.box(fittings,Vector3(w-.006,.002,depth-.003),Vector3(x,y-.001,.06+depth*.5),rubber)
		Geo.box(fittings,Vector3(w,.006,.006),Vector3(x,y-.004,.061+depth),brass)
		for side in [-1,1]:
			var yy:float=.097+bounds.y*.28*side
			var span:=maxf(bounds.x,.018)
			Geo.box(fittings,Vector3(span+.028,.011,.021),Vector3(x,yy,.053),iron)
			for s in [-1,1]:
				var px:float=x+s*(span*.5+.004)
				Geo.box(fittings,Vector3(.006,.013,gap+.004),Vector3(px,yy,.06+gap*.5),brass)
				Geo.cyl(fittings,.0047,.015,Vector3(px,yy,.065+gap),rubber,Vector3.ZERO,12)
		if i<5:
			Geo.box(fittings,Vector3(.008,.53,.013),Vector3(x+.1275,.035,.053),iron)
			Geo.box(fittings,Vector3(.002,.527,.003),Vector3(x+.1275,.035,.061),brass)
		Geo.box(fittings,Vector3(.237,.09,.014),Vector3(x,-.143,.055),brass)
		Geo.box(fittings,Vector3(.224,.077,.003),Vector3(x,-.143,.064),cotton)
		var text:String=Tray.NAMES[i].to_upper().replace("FINGERPRINT BRUSH","PRINT BRUSH")
		var pixel:=minf(.00055,.206/preload("res://assets/fonts/LiberationSansNarrow-Bold.ttf").get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,64).x)
		Geo.label(cabinet,text,Vector3(x,-.143,.067),Vector3.ZERO,64,pixel,ink,INDEX_FACE)
		Geo.cyl(fittings,.029,.006,Vector3(x,.257,.052),brass,Vector3(90,0,0),28)
		Geo.cyl(fittings,.025,.004,Vector3(x,.257,.057),enamel,Vector3(90,0,0),28)
		Geo.label(cabinet,str(i+1),Vector3(x,.257,.061),Vector3.ZERO,56,.00068,bone,INDEX_FACE)
	Geo.box(fittings,Vector3(1.60,.028,.14),Vector3(0,-.224,.102),Mats.wood())
	for i in 3:
		var x:float=(i-1)*.517
		Geo.box(fittings,Vector3(.504,.198,.063),Vector3(x,-.355,.079),Mats.wood())
		Geo.box(fittings,Vector3(.462,.16,.014),Vector3(x,-.355,.117),edges)
		Geo.box(fittings,Vector3(.227,.061,.008),Vector3(x,-.327,.13),brass)
		Geo.box(fittings,Vector3(.212,.046,.006),Vector3(x,-.327,.137),cotton)
		Geo.label(cabinet,["SEALED SWABS","FILM STOCK","EVIDENCE BAGS"][i],Vector3(x,-.327,.142),Vector3.ZERO,48,.00051,ink,INDEX_FACE)
		for s in [-1,1]:Geo.cyl(fittings,.009,.038,Vector3(x+s*.067,-.395,.14),brass,Vector3(90,0,0),16)
		Geo.cyl(fittings,.009,.15,Vector3(x,-.395,.16),brass,Vector3(0,0,90),20)
	StaticBatcher.merge(fittings,func(_p:Vector3)->String:return "cabinet")
	StaticBatcher.merge(slots,func(_p:Vector3)->String:return "tools")
