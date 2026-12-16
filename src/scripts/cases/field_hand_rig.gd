extends Node3D
## Local coordinates in millimetres, X toward the thumb, Y wrist to knuckles,
## Z out of the palm. All bones use their unbent mesh axes at rest.
const MESH:=preload("res://assets/models/field_hand.res")
const TOOLS:=preload("res://scripts/cases/pavilion_fittings.gd")
const SOLIDS:={"handset":preload("res://assets/models/field_equipment/handset.glb"),"photo":preload("res://assets/models/field_equipment/photo.glb"),"torch":preload("res://assets/models/field_equipment/torch.glb"),"camera":preload("res://assets/models/field_equipment/camera.glb"),"cassette":preload("res://assets/models/field_equipment/cassette.glb"),"folio":preload("res://assets/models/field_equipment/folio.glb"),"key":preload("res://assets/models/field_equipment/key.glb")}
const TORCH_LENS := Vector3(0,0.10565,0)
var torch_origin := Vector3(.085,-.110,-.30)
var warm:Dictionary={}
var inscription:=""
var abstract:=""
var action_age:=0.
var thumb_switch:=0.
var turning_key:=false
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

var camera:Camera3D
var jaw_pressure:=0.



func build(lighting:=true)->void:
	if lighting:
		var env:=WorldEnvironment.new()
		env.environment=Environment.new()
		env.environment.background_mode=Environment.BG_COLOR
		env.environment.background_color=Color(0,0,0,0)
		env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
		env.environment.ambient_light_color=Color(.77,.82,.90)
		env.environment.ambient_light_energy=.143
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
	skin_mat=ShaderMaterial.new()
	skin_mat.shader=preload("res://assets/shaders/field_skin.gdshader")
	for prop in ["diffuse","NRM","SPEC"]:skin_mat.set_shader_parameter("map_"+prop,MESH.get_meta(prop))
	var active:=get_tree().current_scene
	skin_mat.set_shader_parameter("gloved",active!=null and active.get("file")!=null)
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

var skin_mat:ShaderMaterial
var sleeve:MeshInstance3D

func _sleeve()->void:
	var body:=SurfaceTool.new()
	body.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings:=[[6.,22.],[6.,31.],[5.,35.],[1.,37.],[-6.,37.],[-8.,36.],[-9.,37.],[-16.,38.],[-20.,38.],[-21.,36.],[-25.,39.],[-32.,42.],[-41.,44.],[-45.,43.],[-57.,46.],[-78.,49.],[-85.,46.],[-106.,51.],[-123.,52.],[-136.,55.],[-144.,53.],[-161.,57.],[-172.,58.],[-187.,57.],[-202.,60.],[-216.,56.],[-222.,61.],[-229.,56.],[-236.,60.],[-244.,58.],[-252.,58.],[-260.,60.],[-268.,61.],[-276.,62.],[-288.,63.],[-302.,60.],[-325.,66.],[-380.,65.],[-461.,72.],[-540.,77.],[-576.,76.]]

	for i in rings.size():
		var y:float=rings[i][0]+11.*smoothstep(-105.,-4.,rings[i][0])
		for j in 65:
			var a:=TAU*j/64.
			var r:float=rings[i][1]+(.5 if i<9 else 2.)*(sin(a*6.+y*.04)+.42*sin(a*11.-y*.11))
			body.set_uv(Vector2(j/64.,-y*.005))
			body.add_vertex(Vector3(r*cos(a)-y*.05,y,9.-y*.18+r*.82*sin(a))*.001)
			if i>0 and j>0:
				var ix:=i*65+j
				for v in [ix-66,ix-1,ix,ix,ix-65,ix-66]:body.add_index(v)
	body.generate_normals()
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://assets/shaders/coat_weave.gdshader")
	coat=mat
	sleeve=Geo.mesh(hand,body.commit(),mat,Vector3.ZERO,Vector3.ZERO,false)
	sleeve.custom_aabb=AABB(Vector3(-.64,-.64,-.64),Vector3.ONE*1.28)

const Finishes := preload("res://scripts/cases/kit_finishes.gd")
var issued_finishes:Dictionary={}


func equip(value:String, preview:String="")->void:
	var finish:="default"
	if value in Finishes.IDS:
		if preview.is_empty() and issued_finishes.is_empty():
			issued_finishes=Finishes.issued()
		finish=issued_finishes.get(value,"default") if preview.is_empty() else preview
	if kind==value:
		if warm.has(value):Finishes.fit(warm[value][0],value,finish)
		return
	if is_instance_valid(tool_root):tool_root.hide()
	jaw_l=null
	jaw_r=null
	kind=value
	if kind.is_empty():return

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
	Finishes.fit(tool_root,kind,finish)
	tool_root.show()
	var body:Node3D=warm[kind][1]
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
				body.rotation.y=PI
				body.position.x=-.076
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
	_seat(kind)
	tip=handle.transform*Vector3(0,TOOLS.working_length(kind),0)
	if kind=="lift_tape":tip+=handle.basis*Vector3(.003,0,-.012)
	if kind=="key":tip=handle.transform*Vector3(0,.043,0)

const CONTACTS=preload("res://scripts/cases/field_contacts.gd")
var seat:=Transform3D.IDENTITY
var rotations:Array=[]
var variant:=0:
	set(value):
		variant=clampi(value,0,2)
		if kind=="torch":_seat(kind)
var incidence:=Vector3.FORWARD

func _seat(id:String)->void:
	if id=="torch":id=["torch_forward","torch","torch_low"][variant]
	var data:Array=CONTACTS.poses[id]
	seat=data[0]
	rotations=data[1]
	handle.transform=seat.affine_inverse()

func _close(curl:float,use:float)->void:
	# Approach the seat in sequence. Never let a held instrument drift off its pads.
	skin_mat.set_shader_parameter("grasp",clampf(.55*curl+.45*maxf(use,jaw_pressure),0.,1.))
	for i in 15:
		var finger:=int(i/3)
		var segment:=i%3
		var q:Quaternion=rotations[i]
		var settle:=smoothstep(.0,.84,curl-.028*(4-finger)-.022*segment)
		var flex:=(settle-1.)*(.055 if finger<2 else .16)
		if kind=="tweezers":
			q=q.slerp(CONTACTS.poses.tweezers_press[1][i],jaw_pressure)
		elif kind=="torch" and finger==0:
			flex+=thumb_switch*(.024 if segment==1 else .014)
		elif kind=="camera" and finger==1:
			flex+=use*(.026 if segment==1 else .011)
		elif kind=="print" and finger<3:
			flex+=use*.009
		elif kind=="sample" and finger==2:
			flex+=use*.041
		elif kind=="lift_tape" and finger<2:
			flex+=use*(.026 if segment==1 else .014)
		elif finger>=2:
			flex+=use*.006*float(finger-1)
		var delta:=q*Quaternion(Vector3.RIGHT,flex)
		skeleton.set_bone_pose_rotation(i+1,delta)
		current_angles[i+1]=delta.get_angle()

func _carry(closed:float,use:float,clock:float,sway:Vector2,light:float)->void:
	if kind.is_empty():return
	key_light.light_energy=light*.82
	fill_light.light_energy=light*.61
	_close(closed,use)
	if kind=="tweezers":
		var bite:=lerpf(.058,.012,jaw_pressure)
		jaw_l.rotation.z=-bite
		jaw_r.rotation.z=bite
		seat=CONTACTS.poses.tweezers[0].interpolate_with(CONTACTS.poses.tweezers_press[0],jaw_pressure)
		handle.transform=seat.affine_inverse()
		tip=handle.transform*Vector3(0,.102,0)
	var pitch:=-.42
	var bank:=.23
	var yaw:=.21
	var draw:=1.-closed
	var origin:=Vector3.ZERO
	match kind:
		"torch":
			var axis:=Vector3(-.134+sway.x*.46,.088-.83*wall-.32*sprint+sway.y*.46-.27*draw,-1).normalized()
			var roll:float=[.99,1.19,1.47][variant]
			var grip:=Basis(Quaternion(Vector3.UP,axis)).rotated(axis,roll+.14*sprint+.09*draw+.15*wall)
			hand.transform=Transform3D(grip,torch_origin)*seat
			return
		"camera":
			pitch=-.14+.15*use
			bank=-.058+.052*use
			yaw=.12-.11*use
		"handset":
			var listen:=smoothstep(.08,.44,action_age)
			bank=-.17-.33*listen
			yaw=.14-.18*listen
			pitch=-.10+.20*listen
		"print":
			bank=1.00+use*.065*sweep
			yaw=-1.60+use*.032*sweep
			pitch=-.55+use*.018*sweep*sweep
		"sample":
			bank=.96-use*.17
			pitch=-.49
			yaw=-1.68
		"tweezers":
			bank=1.06
			pitch=-.51
			yaw=.12
		"lift_tape":
			bank=1.14-.12*use
			yaw=-.79
			pitch=-.53
		"key":
			bank=1.14
			pitch=-.42
			yaw=-1.48+.97*use
		"photo":
			bank=.096
			pitch=-.17
			yaw=-.2-.17*draw
		"folio":
			bank=.07
			pitch=-.17-.16*draw
			yaw=-.14
		"cassette":
			bank=.17-.15*smoothstep(.09,.40,action_age)
			pitch=-.24
			yaw=-.16
	var aim:=Basis(Vector3.UP,yaw).rotated(Vector3.RIGHT,pitch-.22*draw+sway.y)
	aim=aim.rotated(Vector3.BACK,bank-.15*draw).rotated(Vector3.UP,sway.x*1.35)
	aim=aim.rotated(Vector3.RIGHT,-.49*wall-.15*sprint)
	if kind in ["sample","print","lift_tape","tweezers","key"] and use>0.:
		# Approach from the right shoulder, keeping the bristles visible across the surface.
		var approach:=(incidence+Vector3(-.72,.19,0)).normalized()
		if kind=="key":approach=incidence
		if kind=="print":approach=(approach+Vector3(.074*sweep,.014*sweep*sweep,0)).normalized()
		var arc:=Quaternion(aim.y,approach)
		aim=Basis(Quaternion.IDENTITY.slerp(arc,use*minf(1.,1.84/maxf(.01,arc.get_angle()))))*aim
	hand.transform=Transform3D(aim,origin)*seat
	if kind not in ["handset","camera"]:hand.position=-(hand.basis*tip)

# Palm-local line through the original skin rings at the wrist and 65 mm back.
# The binding point is the centre of the cuff. No screen-space angle is used.
const FOREARM:=Vector3(.05,-1.,.18)
const WRIST_LIMIT:=12.0
const PIVOT:=Vector3(0,0,.009)
var wrist_angle:=0.

# All points live in the first-person camera frame, in metres.
# The same chain is used for the mirrored terminal grips.
const UPPER:=.318
const LOWER:=.268
var shoulder:=Vector3.ZERO
var elbow:=Vector3.ZERO
var wrist:=Vector3.ZERO
var reach_error:=0.
var sweep:=0.
var field_chain:=false
var coat:ShaderMaterial
var flexion:=0.

func solve_arm(work:float,hold_tip:bool=false)->void:
	var neutral:Vector3=(hand.basis*FOREARM).normalized()
	var hub:=hand.transform*PIVOT
	var origin:=Vector3(.191,-.189,.068)
	if kind=="terminal":origin=Vector3(.158,-.408,.24)
	if hold_tip:origin+=Vector3(-.042,.045,-.098)*work
	# Wrist and shoulder define the intersection circle of two spheres.
	# Pick the outside/down solution nearest to the palm axis. A small
	# translation of the clavicle accommodates different grip heights.
	var hint:=Vector3(.44,-.84,.29)
	var axis:Vector3=(hub-origin).normalized()
	var dist:=maxf(.001,hub.distance_to(origin))
	var d:=clampf(dist,absf(UPPER-LOWER)+.001,UPPER+LOWER-.004)
	var along:float=(LOWER*LOWER-UPPER*UPPER+d*d)/(2.*d)
	var radius:=sqrt(maxf(0.,LOWER*LOWER-along*along))
	var pole:=neutral.lerp(hint,.34).slide(axis)
	if pole.length_squared()<.0001:pole=Vector3.RIGHT.slide(axis)
	var aim:=(-axis*along+pole.normalized()*radius).normalized()
	if kind=="terminal":aim=Vector3(.14,-.65,.78).normalized()
	var max_arc:=deg_to_rad(11.6)
	var gap:=neutral.angle_to(aim)
	# Transfer the constraint to the working end without a one-frame
	# pivot change on the first or last fraction of the reach.
	var pin:=smoothstep(.0,.56,work) if hold_tip else 0.
	var anchor:Vector3=PIVOT.lerp(tip,pin)
	if gap>max_arc-.045 and kind!="torch" and kind!="terminal":
		var old:=hand.transform*anchor
		var relief:=gap-max_arc
		if field_chain and kind in ["sample","print","lift_tape","tweezers"]:
			# Round both corners of the correction curve. A hard clamp on
			# pronation changes velocity mid-stroke even when the tip is smooth.
			if relief<.045:
				relief=.09*pow((relief+.045)/.09,2.)*.5
			elif relief>.30:
				relief=.47-.17*pow(1.-clampf((relief-.30)/.34,0.,1.),2.)
		else:
			relief=clampf(relief,0.,.47)
		var correction:=Basis(Quaternion.IDENTITY.slerp(Quaternion(neutral,aim),relief/gap))
		hand.basis=correction*hand.basis
		hand.position=old-hand.basis*anchor
		neutral=correction*neutral
		hub=hand.transform*PIVOT
		gap=neutral.angle_to(aim)
	var swivel:=Basis(Quaternion.IDENTITY.slerp(Quaternion(neutral,aim),minf(1.,max_arc/maxf(gap,.0001))))
	var direction:=swivel*neutral
	var candidate:=hub+direction*LOWER
	var slide:Vector3=(candidate-origin).normalized()*(candidate.distance_to(origin)-UPPER)
	reach_error=maxf(0.,slide.length()-.128)
	# If the hand is being stowed it can pass below the view. Limit the
	# shoulder excursion there as well, without scaling either bone.
	if reach_error>0. and pin<1. and kind!="terminal":
		var adjust:Vector3=slide.normalized()*reach_error*(1.-pin)
		hub-=adjust
		hand.position-=adjust
		candidate-=adjust
		slide-=adjust
	wrist=hub
	elbow=candidate
	shoulder=origin+slide
	var upper:Vector3=(shoulder-elbow).normalized()
	flexion=direction.angle_to(upper)
	var b:=hand.basis.transposed()*swivel*hand.basis
	wrist_angle=rad_to_deg(neutral.angle_to(direction))
	sleeve.transform=Transform3D(b,PIVOT-b*PIVOT)
	skin_mat.set_shader_parameter("wrist_frame",b)
	var back:Vector3=(hand.basis*b).transposed()*upper
	# LS-3 is a close orthographic insert. Keep the off-screen upper arm outside its projection.
	coat.set_shader_parameter("upper",Basis.IDENTITY if kind=="terminal" else Basis(Quaternion(FOREARM.normalized(),back.normalized())))
	coat.set_shader_parameter("fold",clampf(flexion/2.5,0.,1.))

func pose(closed:float,use:float,clock:float,sway:Vector2,light:float)->void:
	_carry(closed,use,clock,sway,light)
	if not field_chain and not kind.is_empty():solve_arm(use)

func setup_terminal()->void:
	kind="terminal"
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
	kind="terminal"
	if rotations.is_empty():_seat("terminal")
	hand.transform=Transform3D(Basis(Vector3.UP,.13),Vector3.ZERO)*seat
	hand.position+=Vector3(.012,-.015,-.006-.012*curl)*(1.-curl)
	hand.position.z-=.009
	_close(curl,0.)
	solve_arm(0.)


# All dimensions in the lens coordinate system of torch.glb.
var rim:Node3D
var brass_stop:MeshInstance3D
var stop_angle:=0.
func fit_shutter(available:bool,stop:bool,degrees:float)->void:
	if not warm.has("torch"):return
	if not available:
		if is_instance_valid(rim):rim.hide()
		return
	if not is_instance_valid(rim):
		rim=Node3D.new()
		rim.name="RotatingShutter"
		warm.torch[0].add_child(rim)
		var band:=MeshInstance3D.new()
		var shell:=CylinderMesh.new()
		shell.height=.006
		shell.top_radius=.0237
		shell.bottom_radius=.0237
		shell.radial_segments=56
		shell.cap_top=false
		shell.cap_bottom=false
		var steel:=StandardMaterial3D.new()
		steel.albedo_color=Color("#555556")
		steel.roughness=.45
		steel.metallic=.67
		band.mesh=shell
		band.material_override=steel
		band.position.y=.095
		rim.add_child(band)
		var notch:=BoxMesh.new()
		notch.size=Vector3(.001,.005,.00055)
		var brass:=StandardMaterial3D.new()
		brass.albedo_color=Color("#e2b76e")
		brass.metallic=.68
		brass.roughness=.37
		for i in range(-4,5):
			var tick:=MeshInstance3D.new()
			tick.mesh=notch
			tick.material_override=brass if i==0 else steel
			tick.rotation.y=i*.16
			tick.position=tick.basis*Vector3(0,.095,.0238)
			tick.scale.y=1. if i%2==0 else .6
			rim.add_child(tick)
		brass_stop=MeshInstance3D.new()
		brass_stop.mesh=notch
		brass_stop.scale=Vector3(4.,1.4,6.)
		brass_stop.material_override=brass
		brass_stop.position=Vector3(0,.095,.0247)
		rim.add_child(brass_stop)
	rim.show()
	brass_stop.visible=stop
	stop_angle=deg_to_rad(degrees)
	rim.rotation.y=stop_angle
