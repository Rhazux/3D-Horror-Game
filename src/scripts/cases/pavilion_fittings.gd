extends RefCounted

## Fittings share the footprint of their host furniture so evidence surfaces and door approaches stay usable.
static func reception(parent: Node3D, centre: Vector3, width: float) -> void:
	var bay := Geo.node(parent, centre)
	var timber := Mats.pbr("wood", 1.7, true, Color(0.55,0.39,0.25))
	var enamel := Mats.solid(Color(0.22,0.33,0.29),0.72)
	for side: int in [-1,1]:
		var x := side * width * 0.32
		Geo.box(bay, Vector3(width*0.305,1.05,0.10),Vector3(x,0.53,0),timber)
		for slat in 7:
			Geo.box(bay,Vector3(0.023,0.83,0.035),Vector3(x+(slat-3)*0.135,0.54,0.063),enamel)
		Geo.box(bay,Vector3(width*0.32,0.072,0.73),Vector3(x,1.075,-0.13),timber)
		Geo.box(bay,Vector3(width*0.31,0.035,0.045),Vector3(x,0.13,0.075),Mats.chrome())
		for shelf in 2:
			Geo.box(bay,Vector3(width*0.28,0.032,0.35),Vector3(x,0.38+0.29*shelf,-0.25),timber)
		Geo.cyl(bay,0.012,0.67,Vector3(x,2.52,-0.03),Mats.dark_metal())
		Geo.cyl(bay,0.205,0.09,Vector3(x,2.165,-0.03),enamel,Vector3.ZERO,20,0.075)
		Geo.cyl(bay,0.15,0.012,Vector3(x,2.115,-0.03),Mats.emissive(Color(1.0,0.81,0.53),0.9))
	# Worn rubber queue runner ends just before the transaction slot.
	var mat := Mats.solid(Color(0.19,0.12,0.09),0.94)
	Geo.box(bay,Vector3(1.05,0.009,3.8),Vector3(-0.74,0.0105,2.14),mat,Vector3.ZERO,false)
	for rib in 19:
		Geo.box(bay,Vector3(0.97,0.003,0.012),Vector3(-0.74,0.016,0.39+rib*0.19),Mats.rubber(),Vector3.ZERO,false)
	var tray := Geo.node(bay,Vector3(-width*0.33,1.12,-0.07),-8)
	Geo.box(tray,Vector3(0.32,0.035,0.24),Vector3.ZERO,Mats.dark_metal())
	Geo.box(tray,Vector3(0.25,0.02,0.19),Vector3(0,0.03,0),Mats.sheet())
	Geo.omni(bay,Vector3(0,1.92,-0.45),Color(1.0,0.80,0.58),0.85,3.8)
	for k in 4:
		Geo.decal(bay,"decal_scuff.png",Vector3((k%2-0.5)*0.45,0.018,0.8+k*0.52),Vector3(0.8,0.20,1.18),Vector3(0,k*19,0),Color(0.48,0.38,0.31,0.68))

static func operator(patch: Node3D) -> void:
	var steel := Mats.dark_metal()
	var paint := Mats.metal_green()
	# The canopy is fixed to the switchboard itself. A side shelf keeps the log clear of the patch leads.
	Geo.box(patch,Vector3(1.65,0.08,0.42),Vector3(0,1.98,0.09),paint)
	Geo.box(patch,Vector3(1.19,0.027,0.07),Vector3(0,1.928,0.22),Mats.emissive(Color(1.0,0.80,0.49),1.0))
	Geo.omni(patch,Vector3(0,1.72,0.45),Color(1.0,0.78,0.48),1.1,3.4)
	Geo.box(patch,Vector3(0.59,0.07,0.48),Vector3(0.52,0.79,0.37),Mats.wood())
	Geo.box(patch,Vector3(0.38,0.034,0.24),Vector3(0.54,0.844,0.38),Mats.leather(Color(0.21,0.11,0.08)),Vector3(0,-7,0))
	Geo.paper(patch,Vector3(0.54,0.864,0.38),-7,"paper_a.png",0.17)
	Geo.box(patch,Vector3(0.38,0.065,0.16),Vector3(-0.49,0.86,0.14),steel)
	Geo.cyl(patch,0.038,0.30,Vector3(-0.49,0.94,0.14),Mats.rubber(),Vector3(0,0,90))
	for x in [-0.64,-0.34]:
		Geo.cyl(patch,0.058,0.075,Vector3(x,0.933,0.14),Mats.rubber(),Vector3(0,0,18))
	for i in 12:
		Geo.torus(patch,0.011,0.022,Vector3(-0.68,0.89-i*0.029,0.21),Mats.rubber())
	for side in [-1,1]:
		Geo.box(patch,Vector3(0.075,0.67,0.10),Vector3(0.71*side,2.40,-0.11),paint)

static func dispatch(hatch: Node3D) -> void:
	var yellow := Mats.solid(Color(0.68,0.40,0.10),0.87)
	for x in [-0.70,0.70]:
		Geo.box(hatch,Vector3(0.075,2.40,0.12),Vector3(x,1.20,0.10),yellow)
	Geo.box(hatch,Vector3(1.65,0.09,0.61),Vector3(0,2.25,0.17),Mats.dark_metal())
	Geo.box(hatch,Vector3(1.02,0.028,0.09),Vector3(0,2.197,0.34),Mats.emissive(Color(0.75,0.88,1.0),1.1))
	Geo.omni(hatch,Vector3(0,1.82,0.49),Color(0.71,0.85,1.0),0.98,4.0)
	for i in 9:
		Geo.cyl(hatch,0.034,1.16,Vector3(0,1.007,0.16+i*0.052),Mats.dark_metal(),Vector3(0,0,90),10)
	for side in [-1,1]:
		Geo.box(hatch,Vector3(0.047,0.09,0.6),Vector3(0.61*side,0.98,0.33),yellow)

static func rack(parent: Node3D) -> void:
	var steel := Mats.solid(Color(0.11,0.21,0.23),0.67,0.44)
	for x in [-0.72,0.72]:
		for z in [-0.25,0.25]:
			Geo.box(parent,Vector3(0.052,2.34,0.052),Vector3(x,1.17,z),steel)
	for level in 3:
		var y := 0.20+0.78*level
		Geo.box(parent,Vector3(1.48,0.085,0.58),Vector3(0,y,0),steel)
		for k in (1 if level == 2 else 2):
			var x := -0.34 + 0.67*k
			var h := 0.30+0.12*((k+level)%2)
			var wood := Mats.pbr("wood",2.5,true,Color(0.73,0.61,0.43))
			Geo.box(parent,Vector3(0.59,h,0.43),Vector3(x,y+0.045+h*0.5,0),wood)
			for offset in [-0.21,0.21]:
				Geo.box(parent,Vector3(0.042,h+0.008,0.44),Vector3(x+offset,y+0.045+h*0.5,0),Mats.dark_metal())

static func overhead_stock(parent: Node3D) -> void:
	var steel := Mats.dark_metal()
	for x in [-0.75,0.75]:
		Geo.box(parent,Vector3(0.061,0.67,0.061),Vector3(x,2.74,0.37),steel)
		Geo.box(parent,Vector3(0.061,0.67,0.061),Vector3(x,2.74,-0.05),steel)
	Geo.box(parent,Vector3(1.66,0.065,0.60),Vector3(0,2.46,0.15),steel)
	for i in 3:
		var x := (i-1)*0.51
		Geo.box(parent,Vector3(0.42,0.36,0.39),Vector3(x,2.68,0.15),Mats.pbr("wood",2.3,true,Color(0.69,0.53,0.35)))
		for off in [-0.14,0.14]:
			Geo.box(parent,Vector3(0.028,0.365,0.402),Vector3(x+off,2.68,0.15),steel)

static func organ(board: Node3D) -> void:
	var walnut := Mats.pbr("wood",1.3,true,Color(0.45,0.31,0.22))
	var metal := Mats.solid(Color(0.53,0.48,0.40),0.42,0.65)
	for x in [-0.51,0.51]:
		Geo.box(board,Vector3(0.16,1.15,0.21),Vector3(x,0.575,0.032),walnut)
	Geo.box(board,Vector3(1.13,0.38,0.13),Vector3(0,0.37,0.013),walnut)
	for i in 12:
		Geo.box(board,Vector3(0.042,0.06,0.21),Vector3((i-5.5)*0.075,0.10,0.09),walnut)
	Geo.box(board,Vector3(1.30,1.54,0.12),Vector3(0,1.97,-0.005),walnut)
	for i in 15:
		var x := (i-7)*0.075
		var h := 0.51+0.060*absf(i-7)
		Geo.cyl(board,0.033,h,Vector3(x,1.82+h*0.5,0.092),metal,Vector3.ZERO,12)
		Geo.box(board,Vector3(0.034,0.033,0.008),Vector3(x,1.90,0.123),Mats.dark_metal())
	Geo.box(board,Vector3(1.39,0.082,0.35),Vector3(0,1.17,0.10),walnut)
	for i in 24:
		var x := (i-11.5)*0.049
		Geo.box(board,Vector3(0.046,0.024,0.15),Vector3(x,1.225,0.18),Mats.sheet())
		if i%7 not in [2,6]:
			Geo.box(board,Vector3(0.027,0.032,0.093),Vector3(x+0.025,1.25,0.15),Mats.dark_metal())
	Geo.box(board,Vector3(0.78,0.30,0.04),Vector3(0,1.53,0.10),walnut,Vector3(-12,0,0))
	Geo.box(board,Vector3(0.46,0.24,0.012),Vector3(0,1.55,0.134),Mats.sheet(),Vector3(-12,0,0))
	for stave in 2:
		for line in 5:
			Geo.box(board,Vector3(0.37,0.002,0.004),Vector3(0,1.48+stave*0.093+line*0.009,0.151-(stave*0.093+line*0.009)*0.21),Mats.dark_metal())
	Geo.omni(board,Vector3(0,2.14,0.56),Color(1.0,0.80,0.56),0.68,3.0)

static func music_stand(parent: Node3D, origin: Vector3, turn: float) -> void:
	var stand := Geo.node(parent,origin,turn)
	Geo.cyl(stand,0.014,0.91,Vector3(0,0.47,0),Mats.dark_metal())
	for i in 3:
		var leg := Geo.node(stand,Vector3.ZERO,i*120)
		Geo.box(leg,Vector3(0.028,0.025,0.26),Vector3(0,0.018,0.10),Mats.dark_metal())
	Geo.box(stand,Vector3(0.48,0.32,0.026),Vector3(0,1.01,0),Mats.dark_metal(),Vector3(-17,0,0))
	Geo.box(stand,Vector3(0.37,0.25,0.009),Vector3(0,1.023,0.021),Mats.sheet(),Vector3(-17,0,0))


static func sorting_frames(rack:Node3D) -> void:
	var brass:=Mats.solid(Color("#857453"),.52,.62)
	var card:=Mats.solid(Color("#cdbe99"),.93)
	var towns:=["North Quay","Station Road","Market Street","Harbour Lane","Bridge End","Mill Yard"]
	for row in 2:
		for col in 3:
			var x:float=(col-1)*.46
			var y:float=.93+row*.78
			Geo.box(rack,Vector3(.028,.65,.52),Vector3(x-.22,y-.30,0),Mats.wood())
			Geo.box(rack,Vector3(.25,.095,.013),Vector3(x,y-.01,.302),brass)
			Geo.box(rack,Vector3(.224,.064,.005),Vector3(x,y-.01,.310),card)
			Geo.label(rack,towns[row*3+col],Vector3(x,y-.01,.315),Vector3.ZERO,24,.00070)

static var cushion_mesh: ArrayMesh

# A rounded upholstery shell is shared by the seats in every row.
static func cushion() -> ArrayMesh:
	if cushion_mesh:return cushion_mesh
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stops:=[-.5,-.478,-.434,-.40,.40,.434,.478,.5]
	for axis in 3:
		for side in [-1,1]:
			for i in range(stops.size()-1):
				for j in range(stops.size()-1):
					var corners:=[[i,j],[i+1,j],[i+1,j+1],[i,j+1]]
					for k in ([0,2,1,0,3,2] if side==1 else [0,1,2,0,2,3]):
						var v:=Vector3.ZERO
						v[axis]=side*.5
						v[(axis+1)%3]=stops[corners[k][0]]
						v[(axis+2)%3]=stops[corners[k][1]]
						var inner:=v.clamp(Vector3.ONE*-.40,Vector3.ONE*.40)
						var normal:=(v-inner).normalized()
						surface.set_normal(normal)
						surface.set_uv(Vector2(v[(axis+1)%3]+.5,v[(axis+2)%3]+.5))
						surface.add_vertex(inner+.10*normal)
	surface.index()
	cushion_mesh=surface.commit()
	return cushion_mesh

static func cinema_seat(parent:Node3D, at:Vector3, cover:Material=null, wood:Material=null) -> void:
	var iron:=Mats.dark_metal()
	var cloth:=cover if cover else Mats.fabric_double(Color("#583838"))
	var foot:=Geo.node(parent,at)
	for side in [-1,1]:
		Geo.box(foot,Vector3(.094,.026,.29),Vector3(side*.248,.014,0),iron)
		Geo.box(foot,Vector3(.041,.51,.083),Vector3(side*.248,.255,0),iron,Vector3(-10,0,0))
		Geo.cyl(foot,.046,.060,Vector3(side*.242,.43,-.11),iron,Vector3(0,0,90),12)
		Geo.box(foot,Vector3(.072,.048,.42),Vector3(side*.248,.57,.03),wood if wood else Mats.wood())
	Geo.mesh(foot,cushion(),cloth,Vector3(0,.43,.01),Vector3(-4,0,0)).scale=Vector3(.45,.105,.42)
	Geo.mesh(foot,cushion(),cloth,Vector3(0,.70,-.19),Vector3(-8,0,0)).scale=Vector3(.46,.51,.115)
	Geo.collider(foot,Vector3(.56,.86,.54),Vector3(0,.43,0))

static func prayer_bench(parent:Node3D, at:Vector3, timber:Material=null) -> void:
	var pew:=Geo.node(parent,at)
	var oak:=timber if timber else Mats.pbr("wood",1.3,true,Color("#8d7458"))
	for side in [-1,1]:
		Geo.box(pew,Vector3(.085,.78,.42),Vector3(side*.76,.39,0),oak)
	Geo.box(pew,Vector3(1.56,.082,.39),Vector3(0,.46,.015),oak)
	Geo.box(pew,Vector3(1.54,.34,.06),Vector3(0,.70,-.16),oak,Vector3(-8,0,0))
	Geo.box(pew,Vector3(1.34,.075,.19),Vector3(0,.12,.27),Mats.leather(Color("#493d32")))
	Geo.collider(pew,Vector3(1.60,.84,.50),Vector3(0,.42,0))


static func reel_guides(bench:Node3D) -> void:
	var iron:=Mats.dark_metal()
	var film:=Mats.solid(Color("#39332c"),.39)
	for side in [-1,1]:
		var reel:=Geo.node(bench,Vector3(side*.42,1.18,-.066))
		Geo.torus(reel,.092,.099,Vector3.ZERO,iron,Vector3(90,0,0))
		for spoke in 5:
			var t:=TAU*spoke/5
			Geo.box(reel,Vector3(.012,.065,.008),Vector3(sin(t),cos(t),0)*.061,iron,Vector3(0,0,-rad_to_deg(t)))
		Geo.cyl(bench,.024,.080,Vector3(side*.19,1.084,-.12),Mats.chrome(),Vector3(90,0,0))
		Geo.box(bench,Vector3(.25,.003,.026),Vector3(side*.306,1.119,-.128),film,Vector3(0,0,side*16))
	Geo.box(bench,Vector3(.38,.003,.026),Vector3(0,1.107,-.128),film)
	Geo.box(bench,Vector3(.075,.013,.012),Vector3(.453,1.183,-.05),iron)
	Geo.cyl(bench,.011,.043,Vector3(.488,1.183,-.025),Mats.wood(),Vector3(90,0,0))

# Swept oval sections in millimetres. One indexed mesh for palm, cuff and digits.
static var grip_meshes := {}
static func _loft(v: Array, path: Array, shade: Color, oval := 1.0) -> void:
	var edge := Vector3.FORWARD
	var start: int=v[0].size()
	var sides:=16
	var rings: Array[Vector4]=[]
	for i in range(path.size()-1):
		var a:Vector4=path[maxi(0,i-1)]
		var b:Vector4=path[i]
		var c:Vector4=path[i+1]
		var d:Vector4=path[mini(i+2,path.size()-1)]
		for k in 3:
			var t:=float(k)/3.0
			rings.append((b*2.0+(c-a)*t+(a*2.0-b*5.0+c*4.0-d)*t*t+(-a+b*3.0-c*3.0+d)*t*t*t)*.5)
	rings.append(path.back())
	for i in rings.size():
		var r:=rings[i]
		var dif:=rings[mini(i+1,rings.size()-1)]-rings[maxi(i-1,0)]
		var axis:=Vector3(dif.x,dif.y,dif.z).normalized()
		if absf(edge.dot(axis))>.994:edge=Vector3.UP
		edge=(edge-axis*edge.dot(axis)).normalized()
		var cross:=axis.cross(edge)
		for j in sides:
			var rad:=TAU*float(j)/sides
			var off:=edge*cos(rad)*oval+cross*sin(rad)
			v[0].append((Vector3(r.x,r.y,r.z)+off*maxf(.1,r.w))*.001)
			var slope:=dif.w/maxf(.01,Vector3(dif.x,dif.y,dif.z).length())
			v[1].append((edge*cos(rad)/oval+cross*sin(rad)-axis*slope).normalized())
			v[2].append(shade)
			if i==0:continue
			var u:=start+i*sides+j
			var z:=start+i*sides+(j+1)%sides
			v[3].append_array([u-sides,u,z,z,z-sides,u-sides])

static func _glove(grip:Node3D,kind:String)->void:
	var gap:float={"print":8.2,"sample":3.5,"tweezers":4.2,"lift_tape":1.6}.get(kind,5.0)
	if not grip_meshes.has(kind):
		var buffers:=[[],[],[],[]]
		var nitrile:=Color("#698987")
		var fold:=Color("#557471")
		_loft(buffers,[Vector4(137,-195,92,51),Vector4(97,-146,63,48),Vector4(72,-111,39,42),Vector4(60,-96,28,38),Vector4(53,-88,23,39)],Color("#242b2e"),.79)
		_loft(buffers,[Vector4(68,-105,36,40),Vector4(63,-98,31,43),Vector4(57,-91,26,40),Vector4(54,-87,23,36)],Color("#343e42"),.82)
		_loft(buffers,[Vector4(62,-102,30,31),Vector4(53,-90,23,33),Vector4(45,-77,16,31),Vector4(38,-55,8,36),Vector4(33,-37,2,34),Vector4(32,-24,-1,27),Vector4(31,-17,-2,16),Vector4(31,-15,-2,.3)],nitrile,.59)
		for seam in 3:
			var pt:=Vector3(53,-88,23)+Vector3(-1.7,2.4,-1.25)*seam
			var line: Array=[]
			for j in 3:
				var pos:=pt+Vector3(-.65,1,-.45)*j
				line.append(Vector4(pos.x,pos.y,pos.z,33.8+float(j%2)*1.45))
			_loft(buffers,line,fold,.64)
		# Index and thumb meet on opposite faces. The other digits flex into the palm.
		_loft(buffers,[Vector4(42,-28,-6,12),Vector4(31,-19,-13,11),Vector4(17,-15,-gap-11,9.5),Vector4(8,-14,-gap-9,9.3),Vector4(-1,-16,-gap-8,8.2),Vector4(-7,-18,-gap-7,6),Vector4(-10,-19,-gap-7,.4)],nitrile,.93)
		for j in 3:
			var y:float=-37-j*16.5
			var r:float=9.3-j*.68
			var x:float=j*4.2
			_loft(buffers,[Vector4(42,y,-7,r+2),Vector4(24+x,y+2,-18,r+1),Vector4(6+x,y,-17,r),Vector4(-3+x,y-2,-9,r-.5),Vector4(-4+x,y-4,1,r-1),Vector4(4+x,y-6,8,r-1.3),Vector4(11+x,y-6,8,.25)],fold.lightened(.025*j),.95)
		_loft(buffers,[Vector4(44,-63,16,18),Vector4(32,-46,21,16),Vector4(18,-34,18,13),Vector4(9,-28,gap+11,11),Vector4(1,-23,gap+10,10),Vector4(-5,-20,gap+9,8),Vector4(-9,-18,gap+9,.25)],nitrile,.88)
		var arrays:=[]
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX]=PackedVector3Array(buffers[0])
		arrays[Mesh.ARRAY_NORMAL]=PackedVector3Array(buffers[1])
		arrays[Mesh.ARRAY_COLOR]=PackedColorArray(buffers[2])
		arrays[Mesh.ARRAY_INDEX]=PackedInt32Array(buffers[3])
		var mesh:=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		var mat:=StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo=true
		mat.vertex_color_is_srgb=true
		mat.roughness=.56
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		mesh.surface_set_material(0,mat)
		grip_meshes[kind]=mesh
	var hand:=MeshInstance3D.new()
	hand.name="RightGlove"
	hand.mesh=grip_meshes[kind]
	grip.add_child(hand)

static func handheld(parent: Node3D, kind: String) -> Node3D:
	var grip:=Geo.node(parent,Vector3(.119,-.092,-.238))
	grip.rotation_degrees=Vector3(-18,-12,16)
	_glove(grip,kind)
	if kind in ["tweezers","lift_tape"]:
		trace_tool(grip,kind)
	elif kind=="sample":
		Geo.cyl(grip,.0023,.148,Vector3(0,.025,0),Mats.solid(Color("#d2be95"),.8),Vector3.ZERO,18)
		Geo.cyl(grip,.0034,.041,Vector3(0,-.016,0),Mats.solid(Color("#c6d7cd"),.52),Vector3.ZERO,20)
		for i in 3:Geo.cyl(grip,.0036,.001,Vector3(0,.003-i*.003,0),Mats.solid(Color("#265751")),Vector3.ZERO,20)
		var cotton:=CapsuleMesh.new()
		cotton.radius=.005
		cotton.height=.025
		var tip:=MeshInstance3D.new()
		tip.mesh=cotton
		tip.material_override=Mats.solid(Color("#efe9d7"),.99)
		grip.add_child(tip)
		tip.position.y=.106
	else:
		Geo.cyl(grip,.008,.095,Vector3.UP*.004,Mats.wood(),Vector3.ZERO,28,.006)
		var band:=Mats.solid(Color("#b5aca0"),.28,.77)
		Geo.cyl(grip,.011,.031,Vector3.UP*.066,band,Vector3.ZERO,32,.0082)
		for y:float in [.053,.057,.079]:
			Geo.cyl(grip,.0114 if y>.07 else .0093,.0014,Vector3.UP*y,band,Vector3.ZERO,32)
		Geo.cyl(grip,.019,.035,Vector3.UP*.098,Mats.solid(Color("#3e342e"),.98),Vector3.ZERO,32,.009)
		for i in 24:
			var angle:=TAU*i/24.0
			var tuft:=Geo.cyl(grip,.0023,.036+.002*sin(7.0*i),Vector3(sin(angle)*.0135,.098,cos(angle)*.0135),Mats.solid(Color("#55463a") if i%3 else Color("#71604e"),.97),Vector3.ZERO,7,.0014)
			tuft.quaternion=Quaternion(Vector3.UP,Vector3(sin(angle)*.28,1,cos(angle)*.28).normalized())
	for n in grip.find_children("*","MeshInstance3D",true,false):n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Camera-space projection keeps the tip inside the character capsule.
	grip.position*=.64
	grip.scale=Vector3.ONE*.64
	return grip


## The same tool is shown at the glove and at the trace. The working edge is
## the origin, so the pickup can land exactly on the strand or fibre tuft.
static func trace_tool(parent: Node3D, kind: String) -> Node3D:
	var tip := Geo.node(parent, Vector3.UP * .102)
	tip.name = "TraceTool"
	if kind == "lift_tape":
		var backing := Mats.solid(Color("#e3dfcc"),.68)
		var film := Mats.solid(Color("#b9cfcb"),.26)
		Geo.box(tip,Vector3(.032,.080,.001),Vector3(0,-.04,0),film)
		Geo.box(tip,Vector3(.032,.039,.002),Vector3(0,-.099,0),backing)
		Geo.box(tip,Vector3(.032,.006,.0026),Vector3(0,-.081,0),Mats.solid(Color("#2a6964"),.6))
		for edge:float in [-1.,1.]:
			Geo.box(tip,Vector3(.0011,.076,.0014),Vector3(.015*edge,-.04,0),backing)
		for j in 9:
			Geo.box(tip,Vector3(.0007 if j%2 else .0013,.006,.0026),Vector3(-.009+j*.002,-.111,0),Mats.solid(Color("#404c4c")))
		for i in 3:
			Geo.box(tip,Vector3(.021,.0008,.0022),Vector3(0,-.09-i*.006,0),Mats.solid(Color("#545a56"),.7))
	else:
		var steel := Mats.solid(Color("#afb6b5"),.39,.84)
		Geo.box(tip,Vector3(.009,.031,.006),Vector3(0,-.126,0),steel)
		for side: float in [-1.,1.]:
			var jaw := Geo.node(tip,Vector3(0,-.113,0))
			jaw.name = "JawLeft" if side<0 else "JawRight"
			jaw.rotation.z = side * .058
			Geo.box(jaw,Vector3(.002,.085,.008),Vector3(0,.0425,0),steel)
			Geo.box(jaw,Vector3(.0014,.028,.003),Vector3(0,.099,0),steel)
			Geo.box(jaw,Vector3(.0019,.009,.004),Vector3(0,.084,0),steel)
			for i in 9:
				Geo.box(jaw,Vector3(.0026,.001,.0082),Vector3(0,.023+i*.0034,0),steel)
	return tip
