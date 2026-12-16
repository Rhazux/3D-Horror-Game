extends RefCounted
const R=preload("res://scripts/cases/recovery_scene.gd")
const Finishes=preload("res://scripts/cases/address_finishes.gd")
const OAK="oak_wood_planks"

static func repeat(n:Node3D,key:String,poses:Array) -> void:
	var model:Node3D=load("res://assets/unit16/"+key+".glb").instantiate()
	var shape:MeshInstance3D=model.find_children("*","MeshInstance3D",true,false)[0]
	var batch:=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.mesh=shape.mesh
	batch.instance_count=poses.size()
	for i in poses.size():batch.set_instance_transform(i,poses[i])
	var cluster:=MultiMeshInstance3D.new()
	cluster.multimesh=batch
	n.add_child(cluster)
	model.free()

static func rug(n:Node3D,at:Vector3,w:float,h:float,dir:float) -> void:
	var runner:=MeshInstance3D.new()
	var weave:=PlaneMesh.new()
	weave.size=Vector2(w,h)
	var wool:=StandardMaterial3D.new()
	wool.albedo_texture=preload("res://assets/unit16/runner.jpg")
	wool.roughness=.97
	wool.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	weave.material=wool
	runner.mesh=weave
	runner.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	runner.position=at+Vector3.UP*.004
	runner.rotation.y=dir
	n.add_child(runner)

static func furnish(n) -> void:
	var oak:=Finishes.surface(OAK,1.15,Color("#875f40"))
	for sign in [-1,1]:
		var sections:=[]
		for j in 9:
			sections.append(Transform3D(Basis(Vector3.UP,-sign*PI*.5).scaled(Vector3(1,1,.958)),Vector3(sign*5.828,0,(j-4)*.958)))
		repeat(n,"lining",sections)
		sections=[]
		for j in 12:
			sections.append(Transform3D(Basis(Vector3.UP,PI if sign==1 else 0.).scaled(Vector3(.971,1,1)),Vector3((j-5.5)*.971,0,sign*4.242)))
		repeat(n,"lining",sections)
		Geo.box(n,Vector3(11.8,.17,.22),Vector3(0,3.713,sign*4.218),oak)
		Geo.box(n,Vector3(.24,.17,8.44),Vector3(sign*5.735,3.713,0),oak)
	for z in [-2.57,0.,2.57]:
		Geo.box(n,Vector3(11.6,.089,.125),Vector3(0,3.733,z),oak)
	for x in [-4.75,-1.77,1.9,4.78]:
		for z in [-1.57,1.58]:
			Geo.box(n,Vector3(.047,.036,2.95),Vector3(x,3.748,z),Mats.dark_metal())
	for p:Vector3 in [Vector3(-3.16,3.78,-.31),Vector3(-3.16,3.78,2.127),Vector3(1.81,3.78,1.93)]:
		R.prop(n,"shade",p)
		Geo.cyl(n,.264,.021,p-Vector3.UP*.743,Mats.emissive(Color("#ffd09a"),1.75))
	# Record stacks at both ends of a low returned-mail counter.
	var west:=Geo.node(n,Vector3(-5.726,0,.524),90)
	for i in 2:
		var x:float=-2.008+i*4.016
		R.prop(west,"stacks"+str(i),Vector3(x,0,.226))
		Geo.collider(west,Vector3(1.072,2.55,.47),Vector3(x,1.27,.23))
		R.prop(west,"box",Vector3(x-.18,2.524,.219),.032)
		R.prop(west,"folders",Vector3(x+.203,2.524,.226))
	R.prop(west,"index",Vector3(0,0,.251))
	Geo.collider(west,Vector3(1.52,.83,.5),Vector3(0,.41,.25))
	R.prop(west,"fan",Vector3(-.564,.823,.21),.34)
	R.prop(west,"folders",Vector3(.085,.823,.248),-.155)
	R.prop(west,"telephone",Vector3(.545,.823,.24),-.31)
	R.prop(west,"leaves",Vector3(-1.11,0,.525))
	var district:=Geo.node(west,Vector3(0,2.151,.124))
	R.prop(district,"caseboard",Vector3.ZERO).scale=Vector3(.937,.97,1)
	n.review.image(district,preload("res://assets/ui/pressed_cork.webp"),Vector2(2.69,1.456),Vector3.ZERO)
	n.review.image(district,preload("res://assets/unit16/district.jpg"),Vector2(1.53,.936),Vector3(-.057,.042,.006))
	var locations:=["prijem","provoz","zasobovani","hudba"]
	var labels:=["01  /  ST. ANNE’S","02  /  GREYWICK","03  /  NORTH QUAY","04  /  BLACKTHORN"]
	for i in 4:
		var x:float=-1.071 if i<2 else 1.028
		var point:=Vector3(x,.351-.657*(i%2),.011)
		var clip:=Geo.node(district,point)
		clip.rotation.z=(-.074+i*.045)*(-1 if i%2 else 1)
		Geo.box(clip,Vector3(.494,.388,.004),Vector3.ZERO,Mats.sheet(),Vector3.ZERO,false)
		n.review.image(clip,load("res://assets/ui/pavilon_"+locations[i]+".jpg"),Vector2(.463,.276),Vector3(0,.036,.004))
		Geo.label(clip,labels[i],Vector3(0,-.139,.004),Vector3.ZERO,27,.00082,Color("#302118"))
		var end:Vector3=[Vector3(-.46,.184,.011),Vector3(-.35,-.223,.011),Vector3(.253,-.091,.011),Vector3(.38,.29,.011)][i]
		point.y+=.16
		R.prop(district,"pin",point)
		R.prop(district,"pin",end)
		var a:=point.direction_to(end)
		var wire:=Geo.node(district,(point+end)*.5+Vector3.BACK*.024)
		wire.quaternion=Quaternion(Vector3.UP,a)
		Geo.cyl(wire,.0034,point.distance_to(end),Vector3.ZERO,n.review.thread)
		var tag:=Geo.node(district,Vector3(-.553+i*.37,-.551+.022*sin(i),.012))
		tag.rotation.z=.066*cos(i)
		Geo.box(tag,Vector3(.288,.16,.003),Vector3.ZERO,Mats.solid(Color("#dbb472")),Vector3.ZERO,false)
		Geo.label(tag,["Log the time","Keep originals","Check the clock","Read both sides"][i],Vector3(0,0,.003),Vector3.ZERO,25,.00078,Color("#351918"))
		R.prop(tag,"pin",Vector3(0,.069,.004))
	Geo.sign_plate(west,"COUNTY SURVEY    /    TRAINING",Vector3(0,3.086,.079),0,1.475,.157)
	n.target("practice","District map and training",district.global_position,Vector3(.198,1.50,2.76),0)
	n.work_light(Vector3(-3.98,3.32,.62),district.global_position,Color("#ffcc90"),1.18,61)
	rug(n,Vector3(-3.47,0,-.38),2.34,3.35,.014)
	rug(n,Vector3(0,0,-.41),1.85,4.472,0)
	# Interview corner.
	R.prop(n,"lounge",Vector3(-3.675,0,3.684),PI)
	Geo.collider(n,Vector3(1.96,.97,.72),Vector3(-3.675,.485,3.684))
	R.prop(n,"readinglight",Vector3(-2.328,0,3.78))
	R.prop(n,"leaves",Vector3(-5.132,0,3.78))
	Geo.cyl(n,.233,.015,Vector3(-2.328,1.383,3.78),Mats.emissive(Color("#ffbd6b"),1.85))
	Geo.omni(n,Vector3(-2.37,1.351,3.539),Color("#ffba70"),.86,2.7,false)
	for i in 3:
		var frame:=Geo.node(n,Vector3(-4.413+i*.712,1.997,4.324),180)
		Geo.box(frame,Vector3(.61,.478,.039),Vector3.ZERO,oak)
		Geo.box(frame,Vector3(.55,.418,.01),Vector3(0,0,.022),Mats.sheet())
		n.review.image(frame,load("res://assets/ui/pavilon_"+locations[i+1]+".jpg"),Vector2(.485,.295),Vector3(0,.016,.029))
		Geo.label(frame,"COUNTY RECORDS    /    "+str(1979+i*3),Vector3(0,-.165,.03),Vector3.ZERO,20,.00073,Color("#302118"))
	R.prop(n,"waiting",Vector3(-3.611,0,2.526),PI)
	Geo.collider(n,Vector3(1.24,.461,.52),Vector3(-3.611,.23,2.526))
	rug(n,Vector3(-3.65,.002,2.793),2.63,1.77,0.)
	# Keep the east circulation lane open beside the copy station.
	R.prop(n,"copydesk",Vector3(4.84,0,1.02),-PI*.5)
	Geo.collider(n,Vector3(.641,1.05,1.39),Vector3(4.84,.525,1.02))
	for a in [-1.,1.]:
		for b in [-1.,1.]:
			Geo.box(n,Vector3(.092,3.54,.106),Vector3(5.764*a,1.77,4.174*b),oak)
		for y in [.176,1.434]:
			Geo.box(n,Vector3(.057,.048,8.35),Vector3(5.759*a,y,0),oak)
			Geo.box(n,Vector3(11.57,.048,.057),Vector3(0,y,4.18*a),oak)
		var switch:=Geo.node(n,Vector3(a*5.734,1.186,.0),-90*a)
		Geo.box(switch,Vector3(.122,.108,.022),Vector3.ZERO,Mats.metal_cream())
		Geo.box(switch,Vector3(.04,.054,.021),Vector3.BACK*.015,Mats.rubber(),Vector3(-11,0,0))
	Geo.omni(n,Vector3(-3.16,2.956,2.127),Color("#ffd6aa"),.38,3.6,false)
	# Issue store and examination cabinet near the exit.
	for i in 3:
		var point:=Vector3(5.43,0,-2.712+.612*i)
		R.prop(n,"cabinet",point,-PI*.5)
		R.prop(n,"box" if i!=1 else "folders",point+Vector3.UP*1.32,-1.55)
		Geo.collider(n,Vector3(.611,1.322,.52),point+Vector3.UP*.66)
	R.prop(n,"stacks0",Vector3(5.485,0,2.847),-PI*.5)
	Geo.collider(n,Vector3(.486,2.511,1.068),Vector3(5.485,1.251,2.847))
	R.prop(n,"leaves",Vector3(5.18,0,3.793))
	R.prop(n,"fan",Vector3(-3.52,1.321,-3.56))
