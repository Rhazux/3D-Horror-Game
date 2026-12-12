extends Node3D
## Local coordinates in millimetres, X toward the thumb, Y wrist to knuckles,
## Z out of the palm. All bones use their unbent mesh axes at rest.
const MESH:=preload("res://assets/models/field_hand.res")
const TOOLS:=preload("res://scripts/cases/pavilion_fittings.gd")
const SOLIDS:={"handset":preload("res://assets/models/field_equipment/handset.glb"),"photo":preload("res://assets/models/field_equipment/photo.glb"),"torch":preload("res://assets/models/field_equipment/torch.glb"),"camera":preload("res://assets/models/field_equipment/camera.glb"),"cassette":preload("res://assets/models/field_equipment/cassette.glb"),"folio":preload("res://assets/models/field_equipment/folio.glb"),"key":preload("res://assets/models/field_equipment/key.glb")}
const THUMB:={"lift_tape":Vector3(-6.47,8.,-4.),"tweezers":Vector3(-10.,5.,-2.),"sample":Vector3(-8.0,5.,-2.),"print":Vector3(-6.48,5.,-2.)}
const INDEX:={"lift_tape":Vector3(4.38,1.,-.5),"tweezers":Vector3(8.2,4.,0.),"sample":Vector3(5.75,2.,0.),"print":Vector3(5.4,4.,1.)}
const RESPONSE:={"lift_tape":1.,"print":.65,"sample":.70,"tweezers":1.15}
const LINK_BLEND:=[.22,.42,.55]
const FLEX_WORK:=[1.25,-.72,-.64]
const CLOSED_RANGES:=[[51.,76.,49.],[55.,78.,49.],[62.,78.,49.]]
const RADIUS:={"sample":2.4,"tweezers":3.8,"print":7.8,"lift_tape":.48}
const TORCH_LENS := Vector3(0,0.08365,0)
var torch_origin := Vector3(.085,-.110,-.30)
var warm:Dictionary={}
var inscription:=""
var abstract:=""
var action_age:=0.
var thumb_switch:=0.
var turning_key:=false
const CARRY_RADIUS:={"key":1.5,"cassette":5.5,"folio":1.8,"photo":.65}
const SUPPORT:={"key":Vector3(9,8,7),"photo":Vector3(-8,-5,-3),"folio":Vector3(-13,-12,-6),"cassette":Vector3(-6,-3,1)}
var wall:=0.
var sprint:=0.
var skeleton:=Skeleton3D.new()
var joints:Array[Vector3]=[]
var rest:Array[Vector3]=[]
var hand:=Node3D.new()
var handle:=Node3D.new()
var tip:=Vector3.ZERO
var jaw_l:Node3D
var jaw_r:Node3D
var kind:=""
var tool_root:Node3D
var current_angles:=PackedFloat32Array()
var key_light:DirectionalLight3D
var fill_light:DirectionalLight3D
var grip_radius:=0.
var camera:Camera3D
var jaw_pressure:=0.
var button_rest: Array[Quaternion] = []
var button_pressed: Array[Quaternion] = []

func build(lighting:=true)->void:
	if lighting:
		var env:=WorldEnvironment.new()
		env.environment=Environment.new()
		env.environment.background_mode=Environment.BG_COLOR
		env.environment.background_color=Color(0,0,0,0)
		env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
		env.environment.ambient_light_color=Color(.77,.82,.90)
		env.environment.ambient_light_energy=.235
		env.environment.tonemap_mode=Environment.TONE_MAPPER_FILMIC
		add_child(env)
		camera=Camera3D.new()
		camera.projection=Camera3D.PROJECTION_ORTHOGONAL
		camera.size=.365
		camera.near=.025
		camera.far=1.2
		camera.position=Vector3(.065,-.1225,.56)
		add_child(camera)
		camera.current=true
		key_light=_light(Vector3(.36,-.63,-.71),1.32,Color(1.,.9,.80),true)
		fill_light=_light(Vector3(-.9,-.2,.45),1.54,Color(.76,.86,1.),false)
	add_child(hand)
	hand.add_child(skeleton)
	skeleton.name="HandSkeleton"
	var skin:=Skin.new()
	var source:Dictionary=MESH.get_meta("joints")
	var names:Array=MESH.get_meta("names")
	for k in names.size():
		var n:String=names[k]
		var a:Array=source[n][0]
		var b:Array=source[n][1]
		var p:=Vector3(a[0],a[1],a[2])
		joints.append(p)
		rest.append(Vector3(b[0],b[1],b[2])-p)
		skeleton.add_bone(n)
		var parent:= -1 if k==0 else (0 if k%3==1 else k-1)
		if parent>=0:skeleton.set_bone_parent(k,parent)
		var ofs:Vector3=p-joints[parent] if parent>=0 else p
		skeleton.set_bone_rest(k,Transform3D(Basis.IDENTITY,ofs*.001))
		skin.add_bind(k,Transform3D(Basis.IDENTITY,-p*.001))
	skeleton.reset_bone_poses()
	current_angles.resize(16)
	var mesh:=MeshInstance3D.new()
	mesh.mesh=MESH
	mesh.name="Skin"
	mesh.skin=skin
	mesh.skeleton=NodePath("..")
	mesh.custom_aabb=AABB(Vector3(-.14,-.12,-.14),Vector3(.30,.36,.33))
	skeleton.add_child(mesh)
	var skin_mat:=ShaderMaterial.new()
	skin_mat.shader=preload("res://assets/shaders/field_skin.gdshader")
	for prop in ["diffuse","NRM","SPEC"]:skin_mat.set_shader_parameter("map_"+prop,MESH.get_meta(prop))
	mesh.material_override=skin_mat
	_sleeve()
	hand.add_child(handle)
	handle.name="Instrument"

func _light(direction:Vector3,energy:float,tint:Color,shadows:bool)->DirectionalLight3D:
	var lamp:=DirectionalLight3D.new()
	add_child(lamp)
	lamp.look_at(direction)
	lamp.light_energy=energy
	lamp.light_color=tint
	lamp.shadow_enabled=shadows
	lamp.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	lamp.directional_shadow_max_distance=.92
	lamp.shadow_bias=.025
	lamp.shadow_normal_bias=.35
	return lamp

func _sleeve()->void:
	var body:=SurfaceTool.new()
	body.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings:=[[6.,22.],[6.,31.],[5.,35.],[1.,37.],[-6.,37.],[-8.,36.],[-9.,37.],[-16.,38.],[-20.,38.],[-21.,36.],[-25.,39.],[-32.,42.],[-41.,44.],[-45.,43.],[-57.,46.],[-78.,49.],[-85.,46.],[-106.,51.],[-185.,58.],[-300.,65.]]
	if camera: rings.append_array([[-400.,70.],[-520.,72.]])
	for i in rings.size():
		var y:float=rings[i][0]
		for j in 65:
			var a:=TAU*j/64.
			var r:float=rings[i][1]+(.5 if i<9 else 2.)*(sin(a*6.+y*.04)+.42*sin(a*11.-y*.11))
			body.set_uv(Vector2(j/64.,-y*.005))
			body.add_vertex(Vector3(r*cos(a)-y*.095,y,9.+y*.44+r*.82*sin(a))*.001)
			if i>0 and j>0:
				var ix:=i*65+j
				for v in [ix-66,ix-1,ix,ix,ix-65,ix-66]:body.add_index(v)
	body.generate_normals()
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://assets/shaders/coat_weave.gdshader")
	Geo.mesh(hand,body.commit(),mat,Vector3.ZERO,Vector3.ZERO,false)

func equip(value:String)->void:
	if kind==value:return
	if is_instance_valid(tool_root):tool_root.hide()
	jaw_l=null
	jaw_r=null
	kind=value
	if kind.is_empty():return
	grip_radius=RADIUS.get(kind,CARRY_RADIUS.get(kind,.5))
	if not warm.has(kind):
		var root:=Node3D.new()
		handle.add_child(root)
		var assembly:Node3D
		if SOLIDS.has(kind):
			assembly=SOLIDS[kind].instantiate()
			root.add_child(assembly)
		else:
			assembly=TOOLS.tool_body(root,kind)
		warm[kind]=[root,assembly]
	tool_root=warm[kind][0]
	tool_root.show()
	var body:Node3D=warm[kind][1]
	if kind=="camera" or kind=="torch":
		grip_terminal(1.0)
		if kind=="torch": hand.position.y+=.012
		var first:=4 if kind=="camera" else 1
		var button:=Vector3(.005,.039,0) if kind=="camera" else Vector3(0,.036,.0145)
		var normal:=Vector3.UP if kind=="camera" else Vector3.BACK
		button_rest=_button_contact(first,button+normal*.007)
		button_pressed=_button_contact(first,button+normal*.004)
	if kind in ["folio","photo","cassette"]:
		var ink:=body.get_node_or_null("Inscription") as Label3D
		if not ink:
			ink=Label3D.new()
			ink.name="Inscription"
			ink.font=preload("res://assets/fonts/LiberationSans-Bold.ttf")
			ink.font_size=35
			ink.pixel_size=.000067
			ink.width=1270
			ink.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			ink.modulate=Color(.10,.09,.07)
			ink.shaded=true
			body.add_child(ink)
			if kind=="photo":
				ink.position=Vector3(-.038,.037,-.00095)
				ink.rotation.y=PI
			else:ink.position=Vector3(0,.039,.0064 if kind=="cassette" else .0032)
		ink.text=inscription
		if kind=="folio":
			ink.font_size=47
			ink.pixel_size=.000082
			ink.position=Vector3(0,.098,.00338)
			var typed:=body.get_node_or_null("Excerpt") as Label3D
			if not typed:
				typed=Label3D.new()
				typed.name="Excerpt"
				typed.font=preload("res://assets/fonts/LiberationSans-Bold.ttf")
				typed.font_size=33
				typed.pixel_size=.000077
				typed.width=1420
				typed.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
				typed.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
				typed.vertical_alignment=VERTICAL_ALIGNMENT_TOP
				typed.position=Vector3(-.0545,.077,.00338)
				typed.modulate=Color(.13,.12,.10)
				body.add_child(typed)
			typed.text=abstract.left(350)
	if kind=="tweezers":
		jaw_l=body.get_node("JawLeft")
		jaw_r=body.get_node("JawRight")
	# The thin film sits between the pads. The brush extends further past the fist.
	var axis:=Vector3(.17,.62,.766).normalized()
	var forward:=Vector3(1.,-.16,-.14)
	var side:=axis.cross(forward).normalized()
	handle.basis=Basis(side,axis,side.cross(axis)).rotated(axis,-.12)
	if kind=="tweezers":handle.basis=handle.basis.rotated(axis,.80)
	handle.position=Vector3(.033,.099,.049)
	if kind=="print":handle.position-=axis*.014
	if kind=="sample":handle.position-=axis*.009
	if kind in ["folio","cassette","photo"]:handle.position-=handle.basis*Vector3(.034,.009,0)
	if kind=="key":handle.position+=axis*.01
	if kind=="photo":handle.basis=handle.basis.rotated(axis,PI)
	tip=handle.transform*Vector3(0,TOOLS.working_length(kind),0)
	if kind=="lift_tape":tip+=handle.basis*Vector3(.003,0,-.012)

# Solve the finger in the instrument frame. The first two knuckles pass
# around the body and the distal pad approaches the face of the control.
func _button_contact(first:int, tip_goal:Vector3)->Array[Quaternion]:
	var base:=hand.transform*(joints[first]*.001)
	var p:=PackedVector3Array([base,Vector3(.034,.036,-.006),Vector3(.017,.059,-.003),tip_goal])
	if first==1:
		p[1]=Vector3(.020,-.006,.032)
		p[2]=Vector3(.012,.019,.027)
	var lengths:=PackedFloat32Array()
	for i in 3:lengths.append(rest[first+i].length()*.001)
	for iteration in 16:
		p[3]=tip_goal
		for i in range(2,-1,-1):p[i]=p[i+1]+p[i+1].direction_to(p[i])*lengths[i]
		p[0]=base
		for i in 3:p[i+1]=p[i]+p[i].direction_to(p[i+1])*lengths[i]
		if p[3].distance_squared_to(tip_goal)<.000000001:break
	var previous:=Quaternion.IDENTITY
	var local_rotations:Array[Quaternion]=[]
	for i in 3:
		var direction:=hand.basis.inverse()*p[i].direction_to(p[i+1])
		var rotation:=Quaternion(rest[first+i].normalized(),direction.normalized())
		local_rotations.append(previous.inverse()*rotation)
		previous=rotation
	return local_rotations

func _press_button(first:int, closed:float, pressure:float)->void:
	for segment in 3:
		var grip:=skeleton.get_bone_pose_rotation(first+segment)
		var target:=button_rest[segment].slerp(button_pressed[segment],pressure)
		_segment(first+segment,grip.slerp(target,smoothstep(.15,.92,closed)))

func _segment(i:int,delta:Quaternion)->void:
	skeleton.set_bone_pose_rotation(i,delta)
	current_angles[i]=delta.get_angle()

func pose(closed:float,use:float,clock:float,sway:Vector2,light:float)->void:
	if kind.is_empty():return
	if SOLIDS.has(kind) and kind not in ["key","folio","cassette","photo"]:
		grip_terminal(closed)
		# Wrap the three supporting fingers to the thickness and surface of each grip.
		var support:=Vector3(-4.,-5.,-6.) if kind=="handset" else (Vector3(2.,2.,3.) if kind=="torch" else Vector3(-3.,-4.,-2.))
		for f in 3:
			for seg in 2:
				var joint:=7+3*f+seg
				_segment(joint,skeleton.get_bone_pose_rotation(joint)*Quaternion(Vector3.RIGHT,deg_to_rad(support[f])*(.55 if seg==0 else .8)))
		if kind=="torch":
			hand.position.y+=.012
			_press_button(1,closed,thumb_switch)
		elif kind=="camera":
			_press_button(4,closed,use)
		elif kind=="handset":
			_segment(1,skeleton.get_bone_pose_rotation(1)*Quaternion(Vector3.BACK,.065*closed))
		var relative:=hand.transform
		if kind=="torch":
			# Match the finite size of the handle and keep the elbow below the wrist.
			# Positive model Y passes through the front glass. Both cameras share axes.
			var axis:=Vector3(-.052+sway.x*.34,.068-.62*wall-.27*sprint+sway.y*.34,-1).normalized()
			var align:=Basis(Quaternion(Vector3.UP,axis))
			var elbow:=align*relative.basis*Vector3(.095,-1.,-.44)
			var low:=Vector3(.18,-1.,.32)
			var roll:=elbow.slide(axis).normalized().signed_angle_to(low.slide(axis).normalized(),axis)
			var grip:=align.rotated(axis,roll)
			handle.transform=relative.affine_inverse()
			hand.transform=Transform3D(grip,torch_origin)*relative
			key_light.light_energy=light*.93
			fill_light.light_energy=light*.77
			return
		var aim:=Basis(Vector3.RIGHT,-.12)
		aim=aim.rotated(Vector3.BACK,-.24+.17*wall).rotated(Vector3.UP,sway.x*2.7+.12)
		if kind=="camera":
			# Keep the film plane nearly level. Tip the lens down at a wall
			# and bring it back towards eye level when the shutter is pressed.
			aim=Basis(Vector3.UP,.055+sway.x).rotated(Vector3.RIGHT,-.09-.36*wall-.17*sprint+.10*use)
			aim=aim.rotated(Vector3.BACK,-.045+sway.y)
		if kind=="handset":aim=aim.rotated(Vector3.BACK,-.24*closed).rotated(Vector3.UP,-.22*smoothstep(.15,.55,action_age))
		if kind!="camera":aim=aim.rotated(Vector3.RIGHT,.32*wall+.13*sprint+.03*use)
		handle.transform=relative.affine_inverse()
		hand.transform=Transform3D(aim,Vector3(0,-.028,0))*relative
		key_light.light_energy=light*.93
		fill_light.light_energy=light*.77
		return
	var squeeze:=use*use*(3.-2.*use)
	var work:=squeeze*(.72+.28*sin(clock*24.)) if kind=="print" else (jaw_pressure if kind=="tweezers" else squeeze)
	var precision:=kind if RADIUS.has(kind) else "lift_tape"
	var curl:=clampf(closed,0.,1.)
	var r:=grip_radius
	if kind=="tweezers":
		var bite:=lerpf(.058,.012,jaw_pressure)
		jaw_l.rotation.z=-bite
		jaw_r.rotation.z=bite
		r-=jaw_pressure*.36
	# Opposition differs from flexion. Solve three successive local rotations
	# from the resting phalanges, keeping the segment lengths unchanged.
	var thumb:=[Vector3(17,13,16),Vector3(9,27,21),Vector3(-7.+r*.48,21,5.-r*.24)]
	var index:=[Vector3(-2.-.32*r,21,14),Vector3(.25,-1,22.5),Vector3(1.-r*.4,-17.,15.)]
	for f in 2:
		var prev:=Quaternion.IDENTITY
		for seg in 3:
			var i:=1+f*3+seg
			var dir:Vector3=thumb[seg] if f==0 else index[seg]
			if f==0:dir.x+=r*.28-work*.085
			else:dir.x+=work*.075-r*.14
			var correction:Vector3
			if f==0:
				correction=THUMB[precision]
			else:
				correction=INDEX[precision]
			dir+=correction*LINK_BLEND[seg]
			# Curl at contact without letting the fingertips slide down the instrument.
			var response:float=RESPONSE[precision]
			dir.z+=work*response*FLEX_WORK[seg]
			var q:=Quaternion(rest[i].normalized(),dir.normalized())
			var factor:=smoothstep(0.,1.,clampf(curl*1.17-.055*seg-.036*(1-f),0.,1.))
			_segment(i,Quaternion.IDENTITY.slerp(prev.inverse()*q,.74+.26*factor))
			prev=q
	for f in 3:
		for seg in 3:
			var i:=7+f*3+seg
			var phase:=smoothstep(0.,1.,clampf(curl*1.32-.09*(2-f)-.046*seg,0.,1.))
			var bend:float=CLOSED_RANGES[f][seg]*(.57+.43*phase)+work*(4.9-.66*f)+sin(clock*2.3+f)*.55
			if kind=="print":bend-=3.5-f
			if kind=="sample":bend+=1.5
			if SUPPORT.has(kind):bend+=SUPPORT[kind][f]*phase
			var roll:=float(f+1)*-.101 if seg==0 else .0
			_segment(i,Quaternion(Vector3.RIGHT,deg_to_rad(bend))*Quaternion(Vector3.BACK,roll))
	var x:=Vector3(.17,.37,.91).normalized()
	var z:=x.cross(Vector3(.45,.79,-.4)).normalized()
	var rot:=Basis(x,z.cross(x),z).rotated(Vector3.BACK,.19)
	rot=rot.rotated(Vector3.UP,.14*sin(clock*1.5)*.12+sway.x*2.2+.14*work)
	rot=rot.rotated(Vector3.RIGHT,-.08+work*.19+sway.y*2.5)
	rot=rot.rotated(Vector3.BACK,.035*sin(clock*2.1)+.28*(1.-curl)+(.085*sin(clock*23.) if kind=="print" else -.06)*work)
	rot=rot.rotated(Vector3.UP,.12).rotated(Vector3.RIGHT,wall*.35+sprint*.09)
	match kind:
		"key":
			var turn:=smoothstep(.10,.30,action_age)*(1.-smoothstep(.32,.54,action_age)) if turning_key else .19*smoothstep(.05,.34,action_age)
			rot=rot.rotated(Vector3.FORWARD,.59*turn)
		"photo":rot=rot.rotated(Vector3.UP,-.16*(1.-smoothstep(.04,.40,action_age)))
		"folio":rot=rot.rotated(Vector3.RIGHT,.12*(1.-smoothstep(.08,.38,action_age)))
		"cassette":rot=rot.rotated(Vector3.BACK,-.15*smoothstep(.09,.40,action_age))
	hand.transform=Transform3D(rot,-(rot*tip))
	key_light.light_energy=light*.93
	fill_light.light_energy=light*.77

func setup_terminal()->void:
	camera.size=.204
	skeleton.get_child(0).material_override.set_shader_parameter("on_terminal",true)
	camera.position=Vector3(.00384,-.0134,.56)
	var grip:=Geo.node(self)
	var rubber:=ShaderMaterial.new()
	rubber.shader=preload("res://assets/shaders/ls3_grip.gdshader")
	Geo.cyl(grip,.0144,.134,Vector3.ZERO,rubber,Vector3.ZERO,48)
	for side in [-1.,1.]:
		Geo.cyl(grip,.0149,.004,Vector3(0,side*.067,0),Mats.dark_metal(),Vector3.ZERO,48)
		Geo.cyl(grip,.013,.008,Vector3(0,side*.071,0),Mats.rubber(),Vector3.ZERO,48)
		Geo.cyl(grip,.0025,.002,Vector3(0,side*.059,.0141),Mats.dark_metal(),Vector3(90,0,0),24)
	key_light.light_energy=.66
	fill_light.light_energy=.34

func grip_terminal(curl:float)->void:
	var x:=Vector3(-.09,.47,.88).normalized()
	var z:=x.cross(Vector3(-.09,.84,-.54)).normalized()
	var basis:=Basis(x,z.cross(x),z)
	hand.transform=Transform3D(basis,Vector3(.036+.012*(1.-curl),-.084-.018*(1.-curl),.019))
	var prev:=Quaternion.IDENTITY
	for k in 3:
		var d:Vector3=[Vector3(18,18,12),Vector3(10,32,7),Vector3(-3,22,4)][k]
		var q:=Quaternion(rest[k+1].normalized(),d.normalized())
		_segment(k+1,Quaternion.IDENTITY.slerp(prev.inverse()*q,.4+.6*curl))
		prev=q
	for f in 4:
		for k in 3:
			var i:=4+3*f+k
			var t:=smoothstep(0.,1.,curl*1.34-.085*(3-f)-k*.035)
			var v:float=[59.,72.,33.][k]+f*1.65
			_segment(i,Quaternion(Vector3.RIGHT,deg_to_rad(v*(.50+.5*t)))*Quaternion(Vector3.BACK,-f*.053 if k==0 else 0.))
