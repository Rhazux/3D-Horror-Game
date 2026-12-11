extends SceneTree
# Run with --headless --path src --script <this file> -- <scratch> [pack]
func _initialize():
	var args:=OS.get_cmdline_user_args()
	var folder:=args[0]
	for kind in ["print","sample","lift_tape","tweezers"]:
		var path:=folder.path_join(kind)
		if args.size()==1:
			var data:=glove_data(kind)
			var points:=[]
			for p in data[0]:points.append([p.x*1000,p.y*1000,p.z*1000])
			var file:=FileAccess.open(path+".json",FileAccess.WRITE)
			file.store_string(JSON.stringify([points,data[3]]))
			file.close()
		else:
			var data=JSON.parse_string(FileAccess.get_file_as_string(path+".baked"))
			var arrays:=[]
			arrays.resize(Mesh.ARRAY_MAX)
			var pts:=PackedVector3Array()
			var ns:=PackedVector3Array()
			var colours:=PackedColorArray()
			for xyz in data[0]:
				var p:=Vector3(xyz[0],xyz[1],xyz[2])
				pts.append(p*.001)
				var cuff:=p.y+.46*(p.x-54.)+.25*(p.z-23.)
				var hue:=Color("#527775").lerp(Color("#799693"),smoothstep(-13.,23.,p.z))
				if cuff < -91.:hue=Color("#283033") if cuff < -100. else Color("#384247")
				colours.append(hue)
			for n in data[1]:ns.append(Vector3(n[0],n[1],n[2]))
			arrays[Mesh.ARRAY_VERTEX]=pts
			arrays[Mesh.ARRAY_COLOR]=colours
			arrays[Mesh.ARRAY_NORMAL]=ns
			arrays[Mesh.ARRAY_INDEX]=PackedInt32Array(data[2])
			var mesh:=ArrayMesh.new()
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
			var err:=ResourceSaver.save(mesh,"res://assets/models/grip_"+kind+".res",ResourceSaver.FLAG_COMPRESS)
			if err!=OK:quit(1);return
			print("MESH ",kind," ",pts.size())
	quit()

static func _loft(v: Array, path: Array, shade: Color, oval := 1.0) -> void:
	var edge := Vector3.FORWARD
	var start: int=v[0].size()
	var sides:=24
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

static func glove_data(kind:String)->Array:
	var gap:float={"print":8.2,"sample":3.5,"tweezers":4.2,"lift_tape":.48}.get(kind,5.0)
	if true:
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
		_loft(buffers,[Vector4(45,-68,8,6),Vector4(37,-58,15,15),Vector4(30,-47,19,16),Vector4(22,-38,18,13),Vector4(16,-33,16,11.6),Vector4(12,-30,15,12),Vector4(8,-26,gap+11.7,11.5),Vector4(4,-23,gap+10,10.3),Vector4(-2,-20,gap+9.5,9.5),Vector4(-7,-17,gap+8.6,7.4),Vector4(-10,-15,gap+8,4.3),Vector4(-11,-14,gap+8,.2)],nitrile,.88)
		return buffers
	return []
