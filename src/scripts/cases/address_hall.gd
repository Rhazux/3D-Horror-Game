extends Node3D
## Street entrance and public working floor. Local -Z leads back into the service rooms.
const Finish = preload("res://scripts/cases/address_finishes.gd")
const Wing = preload("res://scripts/cases/address_wing.gd")
var wing := Wing.new()
var width := 0.0
var depth := 0.0
var exit_point := Vector3.ZERO
var door_point := Vector3.ZERO     # street door in the wall line (exit_point is 17 cm inside)
const PASSAGE_X := 2.64
const WORK_POINT := Vector3(-2.87, 0, 3.05)
const Fittings = preload("res://scripts/cases/pavilion_fittings.gd")
const WORKBENCHES := {
	"hudba": preload("res://assets/models/vestry_press.glb"),
	"zasobovani": preload("res://assets/models/ramp_scale.glb"),
	"provoz": preload("res://assets/models/splicing_bench.glb")
}
var file_point := Vector3.ZERO

func build(address: String) -> void:
	var chapel := address == "hudba"
	var cinema := address == "provoz"
	var height := 4.65 if chapel else (5.0 if cinema else 4.10)
	width = 12.4 if chapel else (14.4 if cinema else 14.2)
	depth = 19.5 if chapel else (19.8 if cinema else 17.6)
	var wall := Finish.surface("plaster_stone_wall_02",3.1,Color("#d6cbb9"))
	var floor_mat := Finish.surface("monastery_stone_floor",3.0)
	if cinema:
		wall = Finish.surface("plastered_wall_02",2.20,Color("#96857a"))
		floor_mat = Finish.surface("oak_wood_planks",2.7,Color("#91806c"))
	elif not chapel:
		wall = Finish.surface("brick_wall_005",2.7,Color("#d4c8ad"))
		floor_mat = Finish.surface("worn_concrete_floor",3.2)
	var slab := Geo.solid_box(self, Vector3(width,.16,depth), Vector3(0,-.08,depth/2), floor_mat)
	var floor_body := slab.get_child(0)
	floor_body.set_meta("surface", "wood" if cinema else ("tile" if chapel else "concrete"))
	if cinema:
		floor_body.set_meta("runner",Rect2(-.585,.5-depth/2,1.17,depth-1))
	for sign_side in [-1,1]:
		side_wall(sign_side,height,wall,chapel,cinema)
	# At z=0 the service building supplies the wall and the actual opening below 3 m.
	Geo.box(self,Vector3(width,height-3.0,.16),Vector3(0,(height+3)/2,0),wall)
	for side in [-1,1]:
		var extension := (width-8.25)/2.0
		_opaque(Vector3(extension,3,.18),Vector3(side*(4.125+extension/2),1.5,0),wall)
	# Bring the interior finish up to the stone/steel jamb of the service opening.
	for ends in [[-width/2,PASSAGE_X-.77],[PASSAGE_X+.77,width/2]]:
		Geo.box(self,Vector3(ends[1]-ends[0],3.05,.05),Vector3((ends[1]+ends[0])/2,1.525,.134),wall)
	Geo.box(self,Vector3(1.54,.70,.05),Vector3(PASSAGE_X,2.70,.134),wall)
	var mouth := float(Wing.LINKS[address][0][2])
	for ends in [[-width/2,mouth-.87],[mouth+.87,width/2]]:
		var span:float=ends[1]-ends[0]
		if cinema and ends[0]<-1.40:
			var cursor:float=ends[0]
			for px in [-.91,.79]:
				_opaque(Vector3(px-.35-cursor,height,.12),Vector3((px-.35+cursor)*.5,height*.5,depth-.08),wall)
				_opaque(Vector3(.70,3.67,.12),Vector3(px,1.835,depth-.08),wall)
				_opaque(Vector3(.70,height-4.13,.12),Vector3(px,(4.13+height)*.5,depth-.08),wall)
				cursor=px+.35
			_opaque(Vector3(ends[1]-cursor,height,.12),Vector3((ends[1]+cursor)*.5,height*.5,depth-.08),wall)
		else:
			_opaque(Vector3(span,height,.12),Vector3((ends[1]+ends[0])/2,height/2,depth-.08),wall)
	_opaque(Vector3(1.74,height-2.41,.12),Vector3(mouth,(height+2.41)/2,depth-.08),wall)
	if not _indices.is_empty() and not "--qa-no-hall-occlusion" in OS.get_cmdline_user_args():
		var skin := ArrayOccluder3D.new()
		skin.set_arrays(_points,_indices)
		var shield := OccluderInstance3D.new()
		shield.occluder=skin
		shield.name="SolidHallWalls"
		add_child(shield)
	add_child(wing)
	wing.position.z = depth
	wing.build(address,wall)
	# the hall finish is cut 1.54 m wide here; the timber case closes it right up to that edge
	wing.fit_door(Geo.node(self,Vector3(PASSAGE_X,0,0)),1.54,2.35,"service_hall")
	Geo.sign_plate(self,"STAFF ONLY  /  "+{"hudba":"PORCH","zasobovani":"STAFF ENTRANCE","provoz":"STAFF ENTRANCE"}[address],Vector3(PASSAGE_X+1.39,1.55,.168),0,.91,.16,Color("#e8e1d0"),Color("#28231f"),58)
	var street:Vector2=Wing.STREET[address]
	exit_point = Vector3(street.x,0,depth+street.y-.17)
	door_point = Vector3(street.x,0,depth+street.y)
	if not chapel:
		Geo.box(self,Vector3(width+.18,.18,depth+.20),Vector3(0,height+.09,depth/2),
			Mats.pbr("concrete",.54,true,Color("#64605b")) if cinema else Mats.metal_cream())
	# The exit is on the outside wall. Its two cheeks and lintel are flush with the door lining.
	# The street door stands in a real opening of the outer wall. Its 1.296 x 2.281 m leaf
	# closes on a timber case (cheeks, lintel, sill) with a 3 mm joint; outside is a step.
	for x in [-.696,.696]:
		Geo.solid_box(self,Vector3(.09,2.384,.26),door_point+Vector3(x,1.192,0),Mats.wood())
	Geo.solid_box(self,Vector3(1.482,.10,.26),door_point+Vector3(0,2.334,0),Mats.wood())
	Geo.box(self,Vector3(1.482,.02,.30),door_point+Vector3(0,.0,.0),Mats.solid(Color("#6d6258"),.8))
	Geo.box(self,Vector3(2.6,.14,1.4),door_point+Vector3(0,-.07,.85),Mats.pbr("concrete",.5,true,Color(.55,.55,.55)))
	Geo.box(self,Vector3(9.0,.1,6.0),door_point+Vector3(0,-.19,4.5),Mats.pbr("concrete",.3,true,Color(.42,.42,.43)))
	match address:
		"hudba": chapel_interior()
		"zasobovani": sorting_floor()
		"provoz": auditorium()
	var bench: Node3D = WORKBENCHES[address].instantiate()
	Props.remap_materials(bench,{"Oak":Finish.surface("oak_wood_planks",1.85,Color("#98734e")),"Green enamel":Finish.surface("rusty_painted_metal",2.15,Color("#809380"),.24),"Brass":Mats.solid(Color("#987343"),.44,.72),"Gunmetal":Mats.solid(Color("#515656"),.55,.65)})
	bench.position = WORK_POINT
	bench.rotation.y = PI / 2
	add_child(bench)
	if address=="zasobovani":
		var dial:=Geo.node(bench,Vector3(.325,1.225,-.079))
		for i in 25:
			var theta:=deg_to_rad(-125.0+i*250.0/24)
			var radial:=Vector3(sin(theta),cos(theta),0)
			Geo.box(dial,Vector3(.002,.013 if i%4==0 else .006,.002),radial*.074,Mats.dark_metal(),Vector3(0,0,-rad_to_deg(theta)))
			if i%4==0:
				Geo.label(dial,str(i/2),radial*.052+Vector3.BACK*.003,Vector3.ZERO,20,.00042)
		Geo.box(dial,Vector3(.003,.060,.003),Vector3(-.022,-.019,.005),Mats.dark_metal(),Vector3(0,0,-50))
		Geo.cyl(dial,.008,.007,Vector3.BACK*.006,Mats.chrome(),Vector3(90,0,0),12)
	if address=="provoz":
		Fittings.reel_guides(bench)
	Geo.collider(bench,Vector3(1.25,.87,.69),Vector3(0,.435,0))
	# A clear extension for the case folder, separate from the machine's moving parts.
	Geo.box(bench,Vector3(.56,.045,.58),Vector3(.88,.85,0),Finish.surface("oak_wood_planks",1.8))
	Geo.box(bench,Vector3(.045,.83,.045),Vector3(1.08,.416,.20),Mats.dark_metal())
	Geo.collider(bench,Vector3(.56,.86,.54),Vector3(.88,.43,0))
	file_point = to_local(bench.to_global(Vector3(.88,.873,0)))

func public_room(point: Vector3) -> String:
	return wing.room_at(wing.to_local(point))

func contains(point: Vector3) -> bool:
	var local := to_local(point)
	return (absf(local.x) <= width/2 and local.z >= 0 and local.z <= depth+.02) or wing.room_at(local-Vector3.BACK*depth)!=""

func beam(parent: Node3D, a: Vector3, b: Vector3, width: float, depth: float, mat: Material) -> void:
	var piece := Geo.box(parent,Vector3(width,a.distance_to(b),depth),(a+b)/2,mat)
	piece.quaternion = Quaternion(Vector3.UP,(b-a).normalized())

var _points := PackedVector3Array()
var _indices := PackedInt32Array()

# Use the same solid segments that build the hall. No proxy can bridge a
# window, projection port or doorway. The plane is inset inside the wall.
func _opaque(dims:Vector3,at:Vector3,material:Material)->void:
	Geo.solid_box(self,dims,at,material)
	if dims.y<=.10 or maxf(dims.x,dims.z)<=.25:return
	var right := Vector3.RIGHT*(dims.x*.5-.04) if dims.z<dims.x else Vector3.BACK*(dims.z*.5-.04)
	var up := Vector3.UP*(dims.y*.5-.04)
	var index:=_points.size()
	_points.append_array(PackedVector3Array([at-right-up,at+right-up,at+right+up,at-right+up]))
	for k in [0,1,2,2,3,0,2,1,0,0,3,2]:_indices.append(index+k)

func side_wall(side: int, height: float, wall: Material, chapel: bool, cinema: bool) -> void:
	var x := side * width / 2.0
	var openings: Array = [3.0,6.45,9.85,13.2,16.75] if chapel else ([4.6,8.0,11.4] if not cinema and side == 1 else [])
	var sill := .88 if chapel else 1.68
	var head := 3.52 if chapel else 3.37
	var opening_width := 1.29 if chapel else 2.10
	var edge := -.09
	for z: float in openings:
		var start := z - opening_width / 2.0
		_opaque(Vector3(.20,height,start-edge),Vector3(x,height/2.0,(edge+start)/2.0),wall)
		_opaque(Vector3(.20,sill,opening_width),Vector3(x,sill/2.0,z),wall)
		_opaque(Vector3(.20,height-head,opening_width),Vector3(x,(height+head)/2.0,z),wall)
		Geo.collider(self,Vector3(.06,head-sill,opening_width),Vector3(x,(head+sill)/2.0,z))
		if chapel:
			var bay := Geo.node(self,Vector3(x,sill,z),-90.0*side)
			lancet(bay,wall)
		else:
			var sash := Geo.node(self,Vector3(side*(width/2-.08),sill,z),-90.0*side)
			var steel := Mats.metal_green()
			for col in [-1,0,1]:
				Geo.box(sash,Vector3(.048,head-sill,.09),Vector3(col*1.024,(head-sill)/2.0,0),steel)
			for y in [.027,.91,1.665]:
				Geo.box(sash,Vector3(opening_width,.054,.09),Vector3(0,y,0),steel)
			Geo.box(sash,Vector3(opening_width,head-sill,.01),Vector3(0,(head-sill)/2.0,-.013),Mats.glass(),Vector3.ZERO,false)
			Geo.box(sash,Vector3(opening_width+.10,.07,.29),Vector3(0,-.028,.07),wall)
			Geo.box(sash,Vector3(.14,.032,.069),Vector3(.12,.95,.078),Mats.dark_metal())
			if z == 8.0:
				for slat in 13:
					Geo.box(sash,Vector3(opening_width-.085,.012,.06),Vector3(0,1.61-slat*.052,.102),steel,Vector3(33,0,0))
		edge = z + opening_width/2.0
	var end := depth+.09
	_opaque(Vector3(.20,height,end-edge),Vector3(x,height/2.0,(end+edge)/2.0),wall)
	if openings.is_empty():return
	# A courtyard with two separate depth planes, seen through the panes while moving.
	var offset := 13.15 if chapel else 11.6
	Geo.box(self,Vector3(.38,3.8,depth-.45),Vector3(side*offset,1.90,depth/2),Mats.outside_wall())
	Geo.box(self,Vector3(.55,.14,depth-.45),Vector3(side*offset,3.84,depth/2),Mats.metal_cream())
	for z in [1.2,6.7,12.2,17.7]:
		Geo.box(self,Vector3(.45,3.9,.38),Vector3(side*(offset-.14),1.95,z),wall)
	Geo.box(self,Vector3(12,.15,depth-.50),Vector3(side*9.5,-.09,depth/2),Mats.outside_wall())
	# Dim overcast night beyond the roofline. Glass retains reflections of the hand lamp.
	# The yard begins at the public hall. Extending the sky backwards by
	# 17.5 m used to put a blue plane THROUGH the sorting office loading bay.
	var sky:=Geo.box(self,Vector3(.24,16,depth+17.4),Vector3(side*20,7.9,depth/2+8.8),Mats.emissive(Color("#53677c"),.42))
	sky.name="CourtyardBackdrop"
	sky.set_meta("sky_extent",true)
	sky.set_meta("bounds",sky.get_aabb())

func gable(z: float, mat: Material) -> void:
	# A solid gable closes both faces of the roof; the triangular masonry has real depth.
	var body:=CSGPolygon3D.new()
	body.polygon=PackedVector2Array([Vector2(-width*.5-.07,4.59),Vector2(width*.5+.07,4.59),Vector2(0,7.70)])
	body.depth=.23
	body.position.z=z+.115
	body.material=mat
	add_child(body)
	for face in [-1,1]:
		var surface_z:float=z+float(face)*.125
		Geo.box(self,Vector3(width,.13,.06),Vector3(0,4.70,surface_z),Mats.wood())
		for x in [-3.1,-1.55,0,1.55,3.1]:
			var h:=2.88*(1.0-absf(x)/(width*.5))
			Geo.box(self,Vector3(.095,h,.06),Vector3(x,4.72+h*.5,surface_z),Mats.wood())


func service_light(at: Vector3, yaw: float) -> void:
	var tube := CeilingLight.new()
	tube.name = "ServiceFluorescent"
	tube.position = at
	tube.rotation.y = deg_to_rad(yaw)
	tube.energy = .86
	tube.cast_shadows = true
	tube.flicker = true
	add_child(tube)
	tube.power_on(.45)

func wall_light(at: Vector3) -> void:
	var iron := Mats.dark_metal()
	for dx in [-.42,.42]:
		Geo.box(self,Vector3(.095,.20,.045),Vector3(at.x+dx,at.y+.12,.166),iron)
		Geo.box(self,Vector3(.044,.045,at.z-.14),Vector3(at.x+dx,at.y+.14,(at.z+.14)*.5),iron)
		Geo.box(self,Vector3(.044,.14,.044),at+Vector3(dx,.085,0),iron)
	service_light(at,90)

func chapel_interior() -> void:
	var oak := Finish.surface("oak_wood_planks",2.2,Color("#9c8060"))
	var stone := Finish.surface("plastered_wall_02",1.3,Color("#c1bbaf"))
	var iron := Mats.dark_metal()
	for z in [0.0,depth]:gable(z,stone)
	wall_light(Vector3(2.52,2.91,.37))
	# Two pitched roof planes, continuous ties, king posts and pegged braces.
	for side in [-1,1]:
		var slope := Geo.box(self,Vector3(6.96,.15,depth+.20),Vector3(side*3.10,6.14,depth/2),oak)
		slope.rotation.z = -side*atan2(2.0,4.07)
	for z in [1.0,4.40,7.80,11.20,14.60,18.3]:
		for side in [-1,1]:
			var foot := Vector3(side*6.02,4.46,z)
			beam(self,foot,Vector3(0,7.47,z),.18,.21,oak)
			beam(self,Vector3(side*5.96,3.54,z),Vector3(side*4.68,4.48,z),.13,.14,oak)
			Geo.box(self,Vector3(.28,.91,.26),Vector3(side*5.94,4.0,z),oak)
			Geo.box(self,Vector3(.39,.14,.35),Vector3(side*5.90,3.53,z),stone)
		Geo.box(self,Vector3(12.22,.19,.22),Vector3(0,4.43,z),oak)
		Geo.box(self,Vector3(.15,2.96,.16),Vector3(0,5.98,z),oak)
		for side in [-1,1]:
			beam(self,Vector3(0,4.51,z),Vector3(side*2.84,6.02,z),.11,.13,oak)
	var books:=preload("res://scripts/cases/period_stations.gd").new()
	var hymn_cover:=Mats.leather(Color("#47332b"))
	for z in [5.0,6.65,8.3,9.95,11.60,13.25,14.90]:
		for side in [-1,1]:
			for distance in [1.73,3.34]:
				var pew:=Geo.node(self,Vector3(side*distance,0,z),180)
				Fittings.prayer_bench(pew,Vector3.ZERO,oak)
				var index:=roundi((z-5.0)/1.65)*4+(2 if side>0 else 0)+(1 if distance>2 else 0)
				if index in [0,3,6,9,15,16,22,24,27]:
					books.book(pew,Vector3(.42*sin(index*4.1),.501,.04),sin(index*2.7)*12,hymn_cover)
				if index in [1,6,14,21]:
					Geo.paper(pew,Vector3(-.48,.002,.57),index*5.3,"paper_a.png",.155)
	# Shallow step, linen and carved front. The right-hand aisle leads into the sacristy.
	Geo.solid_box(self,Vector3(3.66,.14,1.25),Vector3(-.36,.07,.87),stone).get_child(0).set_meta("surface","tile")
	Geo.solid_box(self,Vector3(2.12,.96,.72),Vector3(-.36,.62,.86),oak)
	for i in 4:
		var x := -.36+(i-1.5)*.49
		Geo.box(self,Vector3(.39,.56,.035),Vector3(x,.66,1.236),Mats.pbr("wood",1.25,true,Color("#5a4432")))
	Geo.box(self,Vector3(2.32,.065,.89),Vector3(-.36,1.13,.86),stone)
	Geo.box(self,Vector3(.58,.018,.90),Vector3(-.36,1.174,.86),Mats.fabric_double(Color("#bdb9ac")))
	Geo.box(self,Vector3(.135,1.50,.095),Vector3(-.36,2.54,.255),oak)
	Geo.box(self,Vector3(.87,.13,.085),Vector3(-.36,2.86,.267),oak)
	for side in [-1,1]:
		Geo.box(self,Vector3(.25,.55,depth-.30),Vector3(side*(width/2-.17),.275,depth/2),Finish.surface("monastery_stone_floor",1.85))
		Geo.box(self,Vector3(.30,.063,depth-.30),Vector3(side*(width/2-.17),.58,depth/2),stone)
		for z in [4.5,8,11.55,15,18.3]:
			Geo.box(self,Vector3(.21,3.25,.25),Vector3(side*(width/2-.20),2.19,z),stone)
			Geo.box(self,Vector3(.38,.09,.43),Vector3(side*(width/2-.23),3.83,z),stone)
	for x in [-1.12,.40]:
		Geo.cyl(self,.11,.08,Vector3(x,1.21,.84),iron)
		Geo.cyl(self,.025,.32,Vector3(x,1.40,.84),iron)
		Geo.cyl(self,.045,.23,Vector3(x,1.67,.84),Mats.solid(Color("#dbd3b6")))
	for z in [3.0,9.85]:
		Geo.omni(self,Vector3(-5.6,2.85,z),Color("#adc7d8"),1.30,7.0,true)
	Geo.omni(self,Vector3(5.62,2.80,6.45),Color("#c8b188"),.39,4.2)
	Props.spawn(self,"desk_lamp",WORK_POINT+Vector3(-.16,.90,.38),60,false)
	Geo.omni(self,WORK_POINT+Vector3(.15,1.35,.35),Color("#e9be87"),.57,2.4)
	Geo.decal(self,"decal_scuff.png",Vector3(.03,.012,12.6),Vector3(1.18,.18,3.1),Vector3.ZERO,Color(.51,.43,.32,.72))

func window_section(bay: Node3D, outline: PackedVector2Array, front: float, thickness: float, material: Material) -> void:
	var section := CSGPolygon3D.new()
	section.polygon = outline
	section.depth = thickness
	section.position.z = front
	section.material = material
	bay.add_child(section)

func lancet(bay: Node3D, stone: Material) -> void:
	# Positive local Z faces the nave on both walls. The reveal ends at the
	# same two faces as the wall. Only the sill projects into the room.
	var lead := Mats.dark_metal()
	# Both arches share one weather source. Build the visible pane and
	# its wet exterior from the same outline, including the pointed heads.
	var panes := SurfaceTool.new()
	panes.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half_opening := .645
	var crown := 2.64
	var spring := 2.15
	var radius := .52
	var sill := .055
	Geo.box(bay,Vector3(1.34,.075,.25),Vector3(0,sill-.0375,.017),stone)
	# One uninterrupted mullion between the two glazed arches.
	Geo.box(bay,Vector3(.09,crown,.20),Vector3(0,crown*.5,0),stone)
	for side: int in [-1,1]:
		var centre := side * .305
		var left := centre - radius * .5
		var right := centre + radius * .5
		var frame_left := -half_opening if side<0 else 0.0
		var frame_right := 0.0 if side<0 else half_opening
		# The two uprights meet the sides of each lancet, including the centre mullion.
		for interval: Vector2 in [Vector2(frame_left,left) if side<0 else Vector2(right,frame_right)]:
			Geo.box(bay,Vector3(interval.y-interval.x,crown,.20),Vector3((interval.x+interval.y)*.5,crown*.5,0),stone)
		var arc := PackedVector2Array()
		for j in 17:
			var x := lerpf(left,right,j/16.0)
			var dx := maxf(x-left,right-x)
			arc.append(Vector2(x,spring+sqrt(maxf(0.0,radius*radius-dx*dx))))
		var spandrel := arc.duplicate()
		spandrel.append(Vector2(right,crown))
		spandrel.append(Vector2(left,crown))
		window_section(bay,spandrel,.10,.20,stone)
		var pane := PackedVector2Array([Vector2(left,sill),Vector2(right,sill)])
		for j in range(arc.size()-1,-1,-1):pane.append(arc[j])
		# A lead came grips the glass edges in the stone rebate.
		for i in pane.size():
			var a := pane[i]
			var b := pane[(i+1)%pane.size()]
			beam(bay, Vector3(a.x,a.y,-.036),Vector3(b.x,b.y,-.036),.022,.025,lead)
		var indices := Geometry2D.triangulate_polygon(pane)
		indices.reverse()
		for index in indices:
			var point := pane[index]
			panes.set_normal(Vector3.BACK)
			panes.set_uv(Vector2(point.x + half_opening, crown - point.y) / Vector2(2.0 * half_opening, crown))
			# The glass extends into the groove behind the came.
			var rebate := Vector2(signf(point.x-centre)*.004, -.004 if point.y == sill else .004)
			panes.add_vertex(Vector3(point.x + rebate.x, point.y + rebate.y, 0))
		# The lead is attached to the glazing, below the springing line.
		for j in 5:
			var y := .12+j*.405
			beam(bay,Vector3(left,y,-.031),Vector3(right,y+.39,-.031),.012,.008,lead)
			beam(bay,Vector3(right,y,-.031),Vector3(left,y+.39,-.031),.012,.008,lead)

	var glazing := MeshInstance3D.new()
	glazing.name = "LancetGlass"
	glazing.mesh = panes.commit()
	glazing.material_override = Mats.glass()
	glazing.position.z = -.038
	glazing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glazing.set_meta("weather_pane", true)
	bay.add_child(glazing)


func sorting_floor() -> void:
	var steel := Finish.surface("rusty_painted_metal",2.65,Color("#a9aea0"),.30)
	var iron := Mats.dark_metal()
	var oak := Finish.surface("oak_wood_planks",2.05,Color("#af9878"))
	var carton := Mats.solid(Color("#986f48"),.91)
	for side in [-1,1]:
		Geo.box(self,Vector3(.048,1.22,depth),Vector3(side*(width/2-.12),.61,depth/2),steel)
		Geo.box(self,Vector3(.10,.09,depth),Vector3(side*(width/2-.16),.26,depth/2),Mats.rubber())
	for z in [2.4,6.1,9.8,13.5]:
		Geo.box(self,Vector3(width-.16,.081,.22),Vector3(0,3.82,z),iron)
		Geo.box(self,Vector3(width-.16,.27,.055),Vector3(0,3.66,z),steel)
		Geo.box(self,Vector3(width-.16,.07,.21),Vector3(0,3.50,z),iron)
		if z == 9.8:
			service_light(Vector3(0,3.48,z),90)
			continue
		Geo.cyl(self,.009,.38,Vector3(0,3.30,z),iron)
		Geo.cyl(self,.30,.15,Vector3(0,3.05,z),steel,Vector3.ZERO,24,.12)
		Geo.cyl(self,.24,.016,Vector3(0,2.974,z),Mats.emissive(Color("#e8e3cc"),1.15) if z == 2.4 else Mats.metal_cream())
		if z == 2.4:Geo.omni(self,Vector3(0,2.78,z),Color("#e2dbc0"),1.2,6,true)
	for z in [5.8,8.1,10.4]:
		var rack := Geo.node(self,Vector3(-width/2+.48,0,z),90)
		Geo.solid_box(rack,Vector3(2.16,.77,.58),Vector3(0,.385,0),steel)
		Geo.box(rack,Vector3(2.18,.05,.80),Vector3(0,.80,.08),oak)
		Geo.box(rack,Vector3(2.12,1.50,.055),Vector3(0,1.56,-.24),Mats.pbr("wood",1.2,true,Color("#5d5141")))
		for row in 4:
			var y := .84+row*.38
			Geo.box(rack,Vector3(2.14,.033,.52),Vector3(0,y,0),oak)
			for col in 5:
				var x := (col-2)*.416
				Geo.box(rack,Vector3(.024,.37,.52),Vector3(x-.208,y+.20,0),oak)
				var route: int=(col*7+row*11+roundi(z*10))%9
				if route>2:
					for k in 1+(route%4):
						var bundle:=Geo.node(rack,Vector3(x+.022*sin(k+route),y+.0165+k*.029,.043+k*.013),sin(route*5.7+k)*6)
						Geo.box(bundle,Vector3(.275,.027,.193),Vector3.UP*.0135,Mats.sheet() if k%2==0 else carton)
						Geo.box(bundle,Vector3(.014,.028,.194),Vector3(.049,.014,0),Mats.fabric_double(Color("#967c58")))
						Geo.box(bundle,Vector3(.037,.001,.029),Vector3(-.10,.0275,-.062),Mats.solid(Color("#76493b")))
				var brass := Mats.solid(Color("#86714c"),.57,.62)
				Geo.box(rack,Vector3(.31,.084,.013),Vector3(x,y+.019,.268),brass)
				Geo.box(rack,Vector3(.275,.059,.006),Vector3(x,y+.019,.278),Mats.sheet())
				Geo.label(rack,["NORTH QUAY","MARKET ST.","BRIDGE END","STATION RD.","MILL YARD"][col],Vector3(x,y+.019,.283),Vector3.ZERO,26,.00069)
		Geo.box(rack,Vector3(2.14,.05,.53),Vector3(0,2.35,0),oak)
		Geo.collider(rack,Vector3(2.16,2.34,.53),Vector3(0,1.17,0))
	for x in [-1.11,-.52]:
		for z in [3.4,6.0,8.6,11.2,13.8]:
			Geo.decal(self,"decal_scuff.png",Vector3(x,.01,z),Vector3(.24,.18,2.55),Vector3.ZERO,Color(.34,.32,.29,.86))
	# Steel shutter and rubber dock bumpers face the parcel staging area.
	var dock := Geo.node(self,Vector3(.05,0,.16))
	Geo.box(dock,Vector3(3.40,2.85,.13),Vector3(0,1.46,0),iron)
	for i in 22:
		Geo.box(dock,Vector3(3.12,.115,.045),Vector3(0,.14+i*.119,.10),Mats.solid(Color("#878b86"),.71,.36))
	for x in [-1.65,1.65]:
		Geo.box(dock,Vector3(.09,2.92,.17),Vector3(x,1.48,.10),steel)
		Geo.box(dock,Vector3(.33,.22,.21),Vector3(x,.27,.14),Mats.rubber())
	for z in [3.3,6.8,10.5]:
		var table := Geo.node(self,Vector3(2.56,0,z))
		for x in [-.71,.71]:
			for dz in [-.46,.46]:
				Geo.box(table,Vector3(.065,.87,.065),Vector3(x,.435,dz),steel)
		Geo.box(table,Vector3(1.62,.08,1.06),Vector3(0,.91,0),oak)
		Geo.collider(table,Vector3(1.62,.94,1.06),Vector3(0,.47,0))
		for j in 2:
			var parcel := Geo.node(table,Vector3(-.37+j*.67,.953,.04-j*.12),-8+j*12)
			Geo.box(parcel,Vector3(.57,.30,.41),Vector3(0,.15,0),carton)
			Geo.box(parcel,Vector3(.055,.302,.412),Vector3(.04,.151,0),Mats.solid(Color("#b59a72"),.78))
			Geo.paper(parcel,Vector3(-.125,.303,.055),3,"paper_a.png",.14)
	for z in [5.0,12.85]:
		var cart := Geo.node(self,Vector3(-4.75,0,z),-6.0 if z<10 else 4.0)
		Geo.solid_box(cart,Vector3(1.15,.095,.64),Vector3(0,.255,0),oak)
		for sx in [-.48,.48]:
			for sz in [-.24,.24]:
				Geo.cyl(cart,.106,.065,Vector3(sx,.11,sz),Mats.rubber(),Vector3(90,0,0))
		for sx in [-.48,.48]:
			Geo.cyl(cart,.024,.51,Vector3(sx,.11,0),iron,Vector3(90,0,0))
		for y in [.41,.82]:
			Geo.box(cart,Vector3(.93,.048,.045),Vector3(0,y,-.31),steel)
		for x in [-.47,.47]:
			Geo.box(cart,Vector3(.044,.69,.044),Vector3(x,.59,-.31),steel)
		Props.spawn(cart,"cardboard_box",Vector3(-.18,.306,.02),-8,false)
	Geo.omni(self,Vector3(2.55,2.6,.65),Color("#9dbfcd"),1.1,4.6)

func auditorium() -> void:
	var walnut := Finish.surface("oak_wood_planks",1.7,Color("#967556"))
	var velvet := Finish.surface("quatrefoil_jacquard_fabric",.62,Color("#804343"))
	var iron := Mats.dark_metal()
	wall_light(Vector3(4.85,2.91,.41))
	var carpet := Finish.surface("dirty_carpet",2.65,Color("#a77865"))
	Geo.box(self,Vector3(1.17,.012,depth-1),Vector3(0,.009,depth/2),carpet)
	for side in [-1,1]:
		for z in [2.5,5.1,7.7,10.3,12.9,15.5,18.1]:
			var panel := Geo.node(self,Vector3(side*(width/2-.13),0,z),-90.0*side)
			Geo.box(panel,Vector3(2.48,1.05,.08),Vector3(0,.54,.01),walnut)
			for k in 3:
				Geo.box(panel,Vector3(.68,.76,.032),Vector3((k-1)*.81,.53,.065),Finish.surface("oak_wood_planks",1.72,Color("#876447")))
			Geo.box(panel,Vector3(2.54,.085,.15),Vector3(0,1.09,.04),walnut)
			for k in 7:
				if k==3:continue
				Geo.box(panel,Vector3(.11,1.65,.080),Vector3((k-3)*.255,2.18,.03),Finish.surface("quatrefoil_jacquard_fabric",.72,Color("#806d5d")))
			Geo.box(panel,Vector3(.31,1.65,.16),Vector3(0,2.18,.05),walnut)
			Geo.box(panel,Vector3(.32,.54,.1),Vector3(0,2.30,.17),iron)
			Geo.cyl(panel,.158,.36,Vector3(0,2.32,.23),Mats.emissive(Color("#bba279"),.64) if z in [5.1,12.9] else Mats.solid(Color("#857866")),Vector3.ZERO,20,.112)
			for y in [2.14,2.47]:
				Geo.cyl(panel,.163,.024,Vector3(0,y,.23),iron)
			if z in [5.1,12.9]:
				Geo.omni(panel,Vector3(0,2.36,.41),Color("#e6bc8c"),.58,4.2,true)
	# Upholstery, pivot straps and aisle numbers sit on low stepped side platforms.
	for row in 9:
		var z := 5.0+row*1.32
		var riser := .035+row*.055
		for side in [-1,1]:
			var base := Geo.node(self,Vector3(side*2.75,0,z))
			Geo.solid_box(base,Vector3(4.02,riser,1.32),Vector3(0,riser/2,0),walnut).get_child(0).set_meta("surface","wood")
			for seat in 6:
				var pos := Vector3((seat-2.5)*.64,riser,0)
				var chair := Geo.node(base,pos,180)
				var wear:=posmod(row*13+seat*7+side*3,19)
				var cloth:=velvet
				if wear in [2,5,7]:
					cloth=Finish.surface("quatrefoil_jacquard_fabric",.62,Color("#986151"))
				elif wear in [1,8]:
					cloth=Finish.surface("quatrefoil_jacquard_fabric",.62,Color("#643436"))
				if wear in [1,2,3,5,7,8,16]:
					Fittings.cinema_seat(chair,Vector3.ZERO,cloth,walnut)
				else:
					preload("res://scripts/cases/workshop.gd").attach(chair,"house")
					Geo.collider(chair,Vector3(.56,.86,.54),Vector3(0,.43,0))
				if wear in [3,16]:
					# Split seam, exposed wadding and short parallel repair stitches.
					var seam:=Geo.node(chair,Vector3(-.056,.493,.13),-22 if wear==3 else 33)
					Geo.box(seam,Vector3(.149,.006,.041),Vector3.ZERO,walnut,Vector3(-4,0,0))
					for k in 7:
						var x:float=(k-3)*.019
						var thread:=Mats.solid(Color("#bda98b"))
						Geo.box(seam,Vector3(.007,.005,.042+.013*cos(k)),Vector3(x,.005,.001),thread,Vector3(0,k*5-12,0))
				if wear in [0,2,14]:
					var stub:=Geo.node(chair,Vector3(.15,.001,.43),row*29.0+seat*7.0)
					Geo.box(stub,Vector3(.11,.001,.054),Vector3.ZERO,Mats.sheet())
					Geo.box(stub,Vector3(.008,.0005,.051),Vector3(-.026,.0008,0),Mats.solid(Color("#965548")))
				Geo.box(chair,Vector3(.408,.034,.023),Vector3(0,.93,-.205),walnut,Vector3(-8,0,0))
				var back := Vector3(0,.79,-.245)
				Geo.box(chair,Vector3(.089,.043,.012),back,Mats.solid(Color("#987c50"),.61,.48))
				Geo.label(chair,str(row*12+seat+(0 if side==-1 else 6)+1),back+Vector3.FORWARD*.008,Vector3(0,180,0),22,.0007)
			Geo.box(base,Vector3(.026,.028,.14),Vector3(-side*2.01,riser*.58,.40),
				Mats.emissive(Color("#bd9255"),.52))
	var frame := Geo.node(self,Vector3(-.72,0,.24))
	Geo.solid_box(frame,Vector3(4.75,.41,.92),Vector3(0,.205,.48),walnut)
	Geo.box(frame,Vector3(4.93,2.83,.14),Vector3(0,2.55,.09),iron)
	Geo.box(frame,Vector3(4.68,2.60,.028),Vector3(0,2.55,.17),Mats.solid(Color("#d4d0c3"),.96))
	for side in [-1,1]:
		for fold in 8:
			# gathered clear of the service door casing to the right of the screen
			var x: float = side*(2.0+fold*.06)
			Geo.cyl(frame,.062,3.98,Vector3(x,2.40,.23+sin(fold*1.4)*.058),velvet,Vector3.ZERO,12)
		Geo.box(frame,Vector3(.12,.10,.52),Vector3(side*2.85,4.46,.20),iron)
	Geo.cyl(frame,.043,6.37,Vector3(0,4.45,.29),iron,Vector3(0,0,90))
	for i in 22:
		Geo.box(frame,Vector3(.32,.35,.085),Vector3(-2.87+i*.27,4.21,.23+.039*cos(i*.84)),velvet,Vector3(0,0,3*sin(i)))
	for z in [3.4,6.7,10.0,13.3]:
		Geo.box(self,Vector3(width-.14,.17,.27),Vector3(0,4.88,z),walnut)
		for side in [-1,1]:
			beam(self,Vector3(side*(width/2-.21),4.24,z),Vector3(side*(width/2-.91),4.85,z),.14,.20,walnut)
	# Framed projection port in the rear wall, with a working low-output inspection light.
	for x in [-.91,.79]:
		var port:=Geo.node(self,Vector3(x,3.90,depth-.08))
		for dx in [-.332,.332]:
			Geo.box(port,Vector3(.036,.46,.39),Vector3(dx,0,.112),iron)
		for dy in [-.213,.213]:
			Geo.box(port,Vector3(.67,.034,.39),Vector3(0,dy,.112),iron)
		Geo.box(port,Vector3(.63,.39,.009),Vector3(0,0,.175),Mats.clear_glass())
	Geo.box(self,Vector3(3.12,.88,.13),Vector3(0,3.99,depth+1.15),iron)
	for x in [-1.52,1.52]:
		Geo.box(self,Vector3(.08,.88,1.25),Vector3(x,3.99,depth+.57),iron)
	Geo.box(self,Vector3(3.12,.11,1.28),Vector3(0,4.42,depth+.56),iron)
	Geo.box(self,Vector3(.42,.41,.53),Vector3(-.91,3.90,depth+.65),iron)
	Geo.cyl(self,.112,.23,Vector3(-.91,3.90,depth+.29),iron,Vector3(90,0,0))
	Geo.cyl(self,.084,.013,Vector3(-.91,3.90,depth+.168),Mats.emissive(Color("#b9bca6"),.63),Vector3(90,0,0))
	var projector := SpotLight3D.new()
	add_child(projector)
	projector.position = Vector3(-.91,3.90,depth-.17)
	projector.look_at(to_global(Vector3(-.72,2.55,.44)),Vector3.UP)
	projector.spot_range = depth+1
	projector.spot_angle = 14
	projector.light_color = Color("#d0c6a9")
	projector.light_energy = 1.3
	projector.light_volumetric_fog_energy = .36
	Geo.omni(self,WORK_POINT+Vector3(.29,1.45,.2),Color("#e8bf90"),.79,2.8)
