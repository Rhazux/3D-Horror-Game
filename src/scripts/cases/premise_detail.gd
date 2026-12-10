extends RefCounted
## Architectural joinery shared by the public wing and the service rooms.
## All dimensions are metres. Local +Z points into the room.
const Finish=preload("res://scripts/cases/address_finishes.gd")
var oak:=Finish.surface("oak_wood_planks",1.35,Color("#89684c"))
var walnut:=Finish.surface("oak_wood_planks",1.78,Color("#6a4735"))
var limestone:=Finish.surface("monastery_stone_floor",1.92,Color("#c5bda7"))
var iron:=Finish.surface("rusty_painted_metal",1.23,Color("#757975"),.47)
var accent:=Mats.solid(Color("#bd985d"),.44,.51)
var tar:=Mats.dark_metal()
var oxblood:=Finish.surface("quatrefoil_jacquard_fabric",.84,Color("#743737"))
var ochre:=Mats.solid(Color("#cc942d"),.74,.12)
var soot:=Mats.solid(Color("#292928"),.86)
var pale:=Mats.solid(Color("#b3a786"),.86)
var baize:=Finish.surface("quatrefoil_jacquard_fabric",.62,Color("#344f4d"))
var plaster:=Finish.surface("plastered_wall_02",2.07,Color("#c1b696"))
var zinc:=Mats.solid(Color("#878779"),.51,.45)

func ceiling(id:String)->Material:
	if id=="hudba":return Finish.surface("oak_wood_planks",2.05,Color("#b09875"))
	if id=="zasobovani":return Finish.surface("worn_concrete_floor",3.12,Color("#aea99a"))
	return plaster

func overhead(parent:Node3D,r:Rect2,h:float,id:String,key:String)->void:
	var c:=r.get_center()
	var n:=Geo.node(parent,Vector3(c.x,h,c.y),0,"Roof_"+key)
	var w:=r.size.x-.23
	var d:=r.size.y-.23
	var a:=id=="hudba"
	var b:=id=="zasobovani"
	var core:Material=oak if a else (iron if b else walnut)
	# Avoid the two fixture positions on the central transom.
	var count:=maxi(2,roundi(d/2.0))
	if count%2:count+=1
	for i in count:
		var z:=((i+.5)/count-.5)*d
		if a:
			Geo.box(n,Vector3(w,.172,.152),Vector3(0,-.084,z),oak)
			for sign_x in [-1,1]:
				var edge:float=sign_x*(w*.5-.19)
				Geo.box(n,Vector3(.35,.12,.168),Vector3(edge,-.224,z),walnut)
				Geo.box(n,Vector3(.168,.13,.164),Vector3(edge+.079*sign_x,-.34,z),oak)
				Geo.box(n,Vector3(.034,.183,.16),Vector3(edge-.18*sign_x,-.087,z),tar)
		elif b:
			Geo.box(n,Vector3(w,.188,.024),Vector3(0,-.09,z),iron)
			for y in [-.015,-.187]:Geo.box(n,Vector3(w,.019,.15),Vector3(0,y,z),iron)
			for side in [-1,1]:
				Geo.box(n,Vector3(.024,.23,.26),Vector3(side*(w*.5-.01),-.116,z),tar)
		else:
			Geo.box(n,Vector3(w,.062,.127),Vector3(0,-.03,z),walnut)
			Geo.box(n,Vector3(w,.012,.022),Vector3(0,-.065,z),accent)
	for j in 4:
		var along:=j<2
		var wall:=Geo.node(n,Vector3(0,0,(-1 if j==0 else 1)*d*.5) if along else Vector3((-1 if j==2 else 1)*w*.5,0,0),[0,180,90,-90][j])
		var span:=w if along else d
		Geo.box(wall,Vector3(span,.135,.065),Vector3(0,-.073,.024),core)
		if not a and not b:
			for k in 3:
				Geo.box(wall,Vector3(span,.028,.073+k*.028),Vector3(0,-.145+k*.034,.033+k*.014),accent if k==0 else walnut)
	if b:
		var offset:=w*.5-.29
		for i in 3:
			var x:=offset-i*.125
			Geo.cyl(n,.037 if i==0 else .021,d,Vector3(x,-.302,0),ochre if i==0 else iron,Vector3(90,0,0),10)
			for sign_z in [-1,1]:
				Geo.cyl(n,.048,.065,Vector3(x,-.302,sign_z*d*.37),tar,Vector3(90,0,0),10)
		for z in [-d*.31,0.0,d*.31]:
			Geo.box(n,Vector3(.52,.035,.052),Vector3(offset-.04,-.362,z),tar)
			Geo.box(n,Vector3(.025,.25,.047),Vector3(offset-.289,-.24,z),tar)
	elif not a:
		for x in [-w*.36,w*.36]:
			Geo.box(n,Vector3(.092,.062,d),Vector3(x,-.031,0),walnut)
			Geo.box(n,Vector3(.018,.013,d),Vector3(x,-.066,0),accent)

func wall_bays(level:Node3D,role:String,r:Rect2,id:String)->void:
	var mid:=r.get_center()
	var hatch:=false
	for j in 4:
		var yaw:float=[0.0,180.0,90.0,-90.0][j]
		var inward:=Basis(Vector3.UP,deg_to_rad(yaw)).z
		var span:=r.size.x if j<2 else r.size.y
		var depth:=r.size.y if j<2 else r.size.x
		var p:=Vector3(mid.x,0,mid.y)-inward*(depth*.5-.101)
		var wall:=Geo.node(level,p,yaw,"Joinery_"+role)
		var gaps:Array=[]
		for dp:Vector3 in level.room_doors[role]:
			var v:=wall.to_local(dp)
			if absf(v.z)<.42:gaps.append(Vector2(v.x-.78,v.x+.78))
		for item:Array in level._window_record:
			if item[2]!=role:continue
			var v:=wall.to_local(item[0])
			if absf(v.z)<.42:gaps.append(Vector2(v.x-.97,v.x+.97))
		gaps.sort_custom(func(l,rhs):return l.x<rhs.x)
		var start:float=-span*.5+.12
		gaps.append(Vector2(span*.5-.12,span*.5))
		for g:Vector2 in gaps:
			var length:=g.x-start
			if length>.24:
				var x:=start+length*.5
				if length>1.22 and posmod(hash([role,j,roundi(x*10)]),4)==0:
					var stain:= "decal_leak.png" if j%2==0 else "decal_crack.png"
					Geo.wall_decal(wall,stain,Vector3(x,2.13,.014),Vector3.BACK,minf(1.85,length-.1),1.70,Color(1,1,1,.58))
				if not hatch and id=="zasobovani" and role=="X" and length>2.06:
					hatch=true
					var bay:=Geo.node(wall,Vector3(x,0,.033))
					var width:=minf(length-.22,2.96)
					Geo.box(bay,Vector3(width,2.56,.027),Vector3(0,1.28,0),soot)
					for rib in 25:
						Geo.box(bay,Vector3(width-.07,.091,.039),Vector3(0,.067+rib*.101,.025),iron,Vector3(-5,0,0))
					for side in [-1,1]:
						Geo.box(bay,Vector3(.095,2.61,.093),Vector3(side*(width*.5-.025),1.305,.04),soot)
						for stripe in 7:
							Geo.box(bay,Vector3(.086,.112,.004),Vector3(side*(width*.5-.025),.17+stripe*.235,.089),ochre,Vector3(0,0,-18*side))
					Geo.box(bay,Vector3(width+.13,.185,.12),Vector3(0,2.559,.054),iron)
					Geo.label(bay,"NORTH QUAY    /    BAY  03",Vector3(0,2.559,.119),Vector3.ZERO,32,.00253,Color("#ead8af"))
					Geo.box(bay,Vector3(.298,.045,.032),Vector3(0,.49,.068),soot)
				if id=="hudba" or id=="provoz":
					var wood:=oak if id=="hudba" else walnut
					var panel:=walnut if id=="hudba" else oxblood
					Geo.box(wall,Vector3(length,.88,.018),Vector3(x,.465,.008),panel)
					var bays:=maxi(1,roundi(length/.74))
					for k in bays+1:
						Geo.box(wall,Vector3(.038,.9,.03),Vector3(start+.019+(length-.038)*k/bays,.47,.015),wood)
					for y in [.09,.882,.958]:
						Geo.box(wall,Vector3(length,.066 if y<.95 else .023,.041),Vector3(x,y,.02),wood if id=="hudba" or y<.95 else accent)
				else:
					Geo.box(wall,Vector3(length,.184,.027),Vector3(x,.092,.013),iron)
					Geo.box(wall,Vector3(length,.047,.006),Vector3(x,1.214,.004),ochre)
					Geo.box(wall,Vector3(length,.013,.006),Vector3(x,1.169,.004),soot)
			start=maxf(g.y,start)

func window(parent:Node3D,at:Vector3,along:bool,side:float,id:String)->void:
	var n:=Geo.node(parent,at,(0 if along else 90)+(180 if side<0 else 0),"OutsideLight")
	var frame:=oak if id=="hudba" else (iron if id=="zasobovani" else walnut)
	var casing:=limestone if id=="hudba" else frame
	Geo.box(n,Vector3(1.53,1.33,.012),Vector3(0,1.65,0),Mats.glass(),Vector3.ZERO,false)
	for s in [-1,1]:
		Geo.box(n,Vector3(.062,1.4,.156),Vector3(s*.771,1.65,0),frame)
		Geo.box(n,Vector3(1.5,.062,.156),Vector3(0,1.65+s*.67,0),frame)
		Geo.box(n,Vector3(.088,1.55,.078),Vector3(s*.839,1.65,.114),casing)
	Geo.box(n,Vector3(1.81,.106,.225),Vector3(0,2.396,.05),casing)
	Geo.box(n,Vector3(1.85,.067,.28),Vector3(0,.92,.074),casing)
	var cols:=4 if id=="zasobovani" else 2
	for i in range(1,cols):
		Geo.box(n,Vector3(.04,1.286,.079),Vector3(-.75+1.5*i/cols,1.65,0),frame)
	for y in [1.46,1.91]:
		Geo.box(n,Vector3(1.5,.028,.059),Vector3(0,y,0),frame)
	if id=="hudba":
		for i in 11:
			for k in [-1,1]:
				var off:=float(i-5)*.248
				var a:=maxf(-.733,off-.628)
				var b:=minf(.733,off+.628)
				if b-a<.04:continue
				Geo.box(n,Vector3((b-a)*1.414,.009,.008),Vector3((a+b)*.5,1.65+k*((a+b)*.5-off),.014),tar,Vector3(0,0,45*k))
	elif id=="provoz":
		Geo.cyl(n,.016,1.9,Vector3(0,2.49,.182),accent,Vector3(0,0,90))
		for s in [-1,1]:
			Geo.box(n,Vector3(.046,.043,.144),Vector3(s*.916,2.49,.138),accent)
			for i in 6:
				var h:=1.38+.04*cos(i*2.4)
				Geo.box(n,Vector3(.076,h,.042),Vector3(s*(.85-i*.044),2.48-h*.5,.188+.028*sin(i*2.9)),oxblood,Vector3(0,i*17,0))
	parent.window_positions.append(at+Vector3.UP*1.65)

# The mouldings, hinges and rivets move as one rigid part of the leaf.
# Cache a material-preserving local mesh per finish, not per world position.
var _skins := {}

func door(leaf:Node3D,id:String)->void:
	if not is_instance_valid(leaf._body):return
	var m:=oak if id=="hudba" else (iron if id=="zasobovani" else walnut)
	leaf.hinge_material="metal" if id=="zasobovani" else "wood"
	Props.remap_materials(leaf._body,{"metal_cream":m,"metal_white":m})
	if "--qa-individual-trim" in OS.get_cmdline_user_args():
		_build_trim(leaf._body,id)
		return
	if not _skins.has(id):
		var source:=Node3D.new()
		_build_trim(source,id)
		var surfaces:={}
		for face:Node3D in source.get_children():
			for part:MeshInstance3D in face.get_children():
				var material:=part.get_active_material(0)
				if not surfaces.has(material):
					var tool:=SurfaceTool.new()
					tool.begin(Mesh.PRIMITIVE_TRIANGLES)
					tool.set_material(material)
					surfaces[material]=tool
				surfaces[material].append_from(part.mesh,0,face.transform*part.transform)
		var combined:=ArrayMesh.new()
		for tool:SurfaceTool in surfaces.values():tool.commit(combined)
		source.free()
		_skins[id]=combined
	var trim:=MeshInstance3D.new()
	trim.name="DoorTrim"
	trim.mesh=_skins[id]
	leaf._body.add_child(trim)

func _build_trim(parent:Node3D,id:String)->void:
	# The skin belongs to the moving body. Preserve the original pivot, seals,
	# lever and collision. Stop short of all four edges and the latch spindle.
	for side in [-1,1]:
		var n:=Geo.node(parent,Vector3(.548,0,side*.0253),0 if side>0 else 180)
		if id=="hudba":
			Geo.box(n,Vector3(.796,1.944,.009),Vector3(0,1.118,.004),oak)
			for x in [-.361,-.18,0,.18,.361]:
				Geo.box(n,Vector3(.009,1.91,.003),Vector3(x,1.118,.009),walnut)
			for y in [.27,1.838]:
				Geo.box(n,Vector3(.762,.06,.013),Vector3(-.134*side,y,.016),tar)
				for i in 5:Geo.cyl(n,.014,.012,Vector3(side*(-.453+i*.151),y,.026),zinc,Vector3(90,0,0),8)
			Geo.box(n,Vector3(.10,.284,.012),Vector3(side*.431,.994,.009),tar)
		elif id=="provoz":
			for y in [.27,.89,2.043]:Geo.box(n,Vector3(.86,.038,.011),Vector3(0,y,.006),walnut)
			for sign_x in [-1,1]:Geo.box(n,Vector3(.026,1.801,.011),Vector3(.42*sign_x,1.152,.006),walnut)
			Geo.box(n,Vector3(.912,.154,.008),Vector3(0,.121,.004),accent)
		else:
			Geo.box(n,Vector3(1.018,.322,.009),Vector3(0,.201,.005),iron)
			for j in 7:Geo.cyl(n,.011,.009,Vector3(-.45+j*.15,.327,.012),zinc,Vector3(90,0,0),8)
			Geo.box(n,Vector3(.076,.34,.008),Vector3(.441*side,1.028,.005),zinc)
