extends Node3D
## Camera-relative portable work surface. Geometry and tweens belong to this node;
## the desk owns evidence and saves, so cancelling a pose never creates evidence.
const Hand=preload("res://shelved/support_hand.gd")
var left:=Hand.new()
var right:=Hand.new()
var surface:=Node3D.new()
var lid:Node3D
var moving:Node3D
var overlay:MeshInstance3D
var motion:Tween
var stand_light:=OmniLight3D.new()
var quiet:=false

func setup() -> void:
	position=Vector3(-.29,-.035,-.56)
	quiet=GameState.calm_motion
	add_child(surface)
	for hand in [left,right]:
		add_child(hand)
		hand.build(hand==left)
	left.position=Vector3(-.096,-.071,.025)
	right.position=Vector3(.111,-.085,.030)
	left.rotation.z=-.22
	right.rotation.z=.24
	# A visible folding examination lamp lights the work whenever the torch is stowed.
	Geo.box(surface,Vector3(.033,.015,.045),Vector3(-.157,-.103,-.026),Mats.dark_metal())
	Geo.cyl(surface,.004,.213,Vector3(-.157,.006,-.026),Mats.chrome(),Vector3.ZERO,10)
	Geo.box(surface,Vector3(.009,.009,.202),Vector3(-.157,.112,.071),Mats.chrome())
	Geo.box(surface,Vector3(.057,.014,.027),Vector3(-.137,.113,.171),Mats.dark_metal())
	Geo.box(surface,Vector3(.047,.004,.020),Vector3(-.137,.104,.171),Mats.solid(Color("#fff0c8")))
	surface.add_child(stand_light)
	stand_light.position=Vector3(-.130,.097,.171)
	stand_light.omni_range=.55
	stand_light.light_energy=.22
	stand_light.light_color=Color("#fff0cc")
	stand_light.shadow_enabled=false

func stop() -> void:
	if motion:motion.kill()

func timing() -> Tween:
	stop()
	motion=create_tween()
	motion.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return motion

func duration(seconds:float) -> float:
	return .001 if quiet else seconds

func carry(hand:Node3D,child:Node3D) -> void:
	hand.grip.add_child(child)

func ticket(parent:Node3D,words:String,at:Vector3,w:float) -> void:
	var label:=Label3D.new()
	label.text=words
	label.font=preload("res://assets/fonts/LiberationSans-Regular.ttf")
	label.font_size=24
	label.pixel_size=.00018
	label.width=w/label.pixel_size
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.outline_size=0
	label.modulate=Color("#24251f")
	label.position=at
	label.double_sided=false
	parent.add_child(label)

func sample(id:String,sealed:bool=false) -> void:
	var vial:=Node3D.new()
	carry(left,vial)
	var applicator:=Node3D.new()
	carry(right,applicator)
	if id=="blood":
		Geo.cyl(vial,.018,.060,Vector3(0,.007,0),Mats.clear_glass(),Vector3.ZERO,18)
		Geo.cyl(vial,.012,.020,Vector3(0,-.010,0),Mats.solid(Color("#744335")),Vector3.ZERO,14)
		Geo.cyl(applicator,.002,.108,Vector3(0,.001,-.014),Mats.wood(),Vector3(0,0,30),10)
		Geo.cyl(applicator,.004,.016,Vector3(.027,-.048,-.014),Mats.sheet(),Vector3(0,0,30),10)
		Geo.box(surface,Vector3(.075,.026,.008),Vector3(.091,-.08,-.053),Mats.wood())
		Geo.box(surface,Vector3(.032,.014,.002),Vector3(.09,-.08,-.048),Mats.solid(Color("#713e32")))
	else:
		Geo.box(vial,Vector3(.073,.064,.004),Vector3.ZERO,Mats.sheet())
		Geo.box(applicator,Vector3(.040,.027,.0015),Vector3(.007,.017,0),Mats.clear_glass())
		Geo.box(surface,Vector3(.082,.035,.020),Vector3(.082,-.071,-.046),Mats.dark_metal())
	Geo.box(vial,Vector3(.049,.021,.002),Vector3(0,-.004,.020),Mats.sheet())
	ticket(vial,"B-09" if id=="blood" else "T-17",Vector3(0,-.004,.022),.045)
	if sealed:
		if id=="blood":
			Geo.cyl(vial,.019,.014,Vector3(0,.045,0),Mats.rubber(),Vector3.ZERO,14)
		else:
			Geo.box(vial,Vector3(.066,.010,.003),Vector3(0,.030,.003),Mats.solid(Color("#9a5c4c")))
		right.hide()
		return
	var t:=timing()
	t.tween_property(right,"position",Vector3(.063,-.060,-.042),duration(.23))
	t.parallel().tween_method(right.set_grip,.82,.38,duration(.23))
	t.tween_property(right,"position",Vector3(.076,-.055,-.042),duration(.13))
	t.parallel().tween_method(right.set_grip,.38,.84,duration(.13))
	t.tween_property(right,"position",Vector3(-.075,.026,.014),duration(.27))
	t.tween_property(right,"position",Vector3(-.084,-.014,.016),duration(.15))
	t.tween_property(right,"position",Vector3(.071,-.019,.05),duration(.17))

func film_plane(parent:Node3D,texture:Texture2D,size_xy:Vector2,at:Vector3) -> MeshInstance3D:
	var mesh:=QuadMesh.new()
	mesh.size=size_xy
	var image:=MeshInstance3D.new()
	image.mesh=mesh
	var emulsion:=StandardMaterial3D.new()
	emulsion.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	emulsion.albedo_texture=texture
	emulsion.roughness=.78
	image.material_override=emulsion
	image.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	image.position=at
	parent.add_child(image)
	return image

func case_view(packed:Array,selected:String="") -> void:
	# The lid pivots about the long rear hinge. Compartments match the issued loadout.
	var base:=Geo.node(surface,Vector3(0,-.025,-.030))
	Geo.box(base,Vector3(.314,.172,.028),Vector3.ZERO,Mats.metal_green())
	Geo.box(base,Vector3(.295,.153,.008),Vector3(0,0,.020),Mats.rubber())
	for x in [-.080,.025,.085]:
		Geo.box(base,Vector3(.006,.145,.017),Vector3(x,0,.026),Mats.metal_green())
	lid=Geo.node(base,Vector3(0,.085,.014))
	Geo.box(lid,Vector3(.313,.171,.010),Vector3(0,-.085,.017),Mats.metal_green())
	Geo.box(lid,Vector3(.282,.132,.002),Vector3(0,-.083,.011),Mats.rubber())
	Geo.box(base,Vector3(.041,.060,.009),Vector3(-.113,-.010,.029),Mats.sheet())
	Geo.cyl(base,.011,.068,Vector3(.052,-.014,.039),Mats.clear_glass(),Vector3.ZERO,14)
	Geo.cyl(base,.012,.013,Vector3(.052,.026,.039),Mats.rubber(),Vector3.ZERO,14)
	for i in packed.size():
		if str(packed[i])==selected:continue
		var art:Node3D=load("res://shelved/art/"+("light_frame" if packed[i]=="Light frame" else "comparison_folio")+".glb").instantiate()
		base.add_child(art)
		art.scale=Vector3.ONE*.18
		art.rotation.x=PI*.5
		art.position=Vector3(-.029+i*.132,.018,.033)
	left.position=Vector3(-.14,-.111,.039)
	right.position=Vector3(.098,-.098,.029)
	var t:=timing()
	t.tween_property(lid,"rotation:x",-2.48,duration(.30))
	t.parallel().tween_property(right,"position",Vector3(.087,.075,-.028),duration(.28))

func close_case(done:Callable) -> void:
	var t:=timing()
	t.tween_property(lid,"rotation:x",0.0,duration(.19))
	t.tween_callback(done)

func compare(packed:Array,item:String,records:Array,images:Array) -> void:
	case_view(packed,item)
	stop()
	lid.rotation.x=-2.48
	moving=Node3D.new()
	surface.add_child(moving)
	var model:Node3D=load("res://shelved/art/"+("light_frame" if item=="Light frame" else "comparison_folio")+".glb").instantiate()
	moving.add_child(model)
	model.scale=Vector3.ONE*(.90 if item=="Light frame" else .62)
	model.rotation.x=PI*.5
	if item=="Light frame" and images.size()==2:
		film_plane(moving,images[0],Vector2(.242,.136),Vector3(0,0,.069))
		overlay=film_plane(moving,images[1],Vector2(.193,.136),Vector3(-.0245,0,.0705))
		overlay.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	elif records.size()==2:
		for i in 2:
			var paper:=StandardMaterial3D.new()
			paper.albedo_color=Color("#e5dbc0")
			paper.roughness=.92
			paper.emission_enabled=true
			paper.emission=Color("#5c5649")
			paper.emission_energy_multiplier=.30
			var page:=Geo.box(moving,Vector3(.128,.165,.002),Vector3(-.069+i*.139,0,.033),paper)
			var print_text:=Label3D.new()
			print_text.font=preload("res://assets/fonts/LiberationSans-Regular.ttf")
			print_text.text=records[i].title+"\n\n"+records[i].source+"\n\n"+records[i].front
			print_text.font_size=19
			print_text.pixel_size=.00018
			print_text.width=620
			print_text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			print_text.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
			print_text.vertical_alignment=VERTICAL_ALIGNMENT_TOP
			print_text.position=Vector3(-.055,.071,.002)
			print_text.modulate=Color("#28251f")
			print_text.outline_size=0
			page.add_child(print_text)
	moving.position=Vector3(.006,-.04,-.030)
	moving.scale=Vector3.ONE*.30
	var t:=timing()
	t.tween_property(moving,"position",Vector3(0,.017,.089),duration(.26))
	t.parallel().tween_property(moving,"scale",Vector3.ONE,duration(.26))
	t.parallel().tween_property(right,"position",Vector3(.123,-.034,.112),duration(.26))
	t.parallel().tween_property(left,"position",Vector3(-.132,-.037,.091),duration(.26))
	t.parallel().tween_method(left.set_grip,.20,.82,duration(.26))

func registration(alpha:float,x:float,y:float) -> void:
	if not is_instance_valid(overlay):return
	overlay.material_override.albedo_color=Color(1,1,1,alpha)
	overlay.position=Vector3(-.0245+x*.00061,-y*.00061,.0705)

func store_tool(done:Callable) -> void:
	var t:=timing()
	t.tween_property(moving,"position",Vector3(.006,-.04,-.030),duration(.20))
	t.parallel().tween_property(moving,"scale",Vector3.ONE*.30,duration(.20))
	t.parallel().tween_property(right,"position",Vector3(.036,-.077,.025),duration(.20))
	t.tween_callback(done)

func cassette(id:String,eject:bool,done:Callable) -> void:
	var player:=Geo.node(surface,Vector3(0,-.015,-.038))
	Geo.box(player,Vector3(.212,.158,.032),Vector3.ZERO,Mats.dark_metal())
	Geo.box(player,Vector3(.107,.063,.003),Vector3(0,.012,.018),Mats.rubber())
	for i in 4:
		Geo.box(player,Vector3(.023,.013,.012),Vector3(-.047+i*.030,-.055,.019),Mats.metal_green())
	var tape:=Node3D.new()
	carry(right,tape)
	Geo.box(tape,Vector3(.088,.054,.009),Vector3.ZERO,Mats.dark_metal())
	Geo.box(tape,Vector3(.079,.042,.002),Vector3(0,0,.006),Mats.sheet())
	for x in [-.023,.023]:
		Geo.cyl(tape,.009,.003,Vector3(x,.007,.008),Mats.rubber(),Vector3(90,0,0),16)
	ticket(tape,"REEL F" if id=="first" else "REEL S",Vector3(0,-.011,.008),.076)
	left.position=Vector3(-.093,-.061,-.013)
	var loaded:=Vector3(.011,-.042,-.011)
	var ready:=Vector3(.100,.057,.091)
	right.position=loaded if eject else ready
	var t:=timing()
	t.tween_property(right,"position",ready if eject else loaded,duration(.33))
	t.parallel().tween_method(right.set_grip,.28 if eject else .80,.80 if eject else .28,duration(.33))
	t.tween_callback(done)

func file_sheet(original:Node3D,done:Callable) -> void:
	left.hide()
	var folder:=Geo.node(surface,Vector3(.262,-.137,.220))
	Geo.box(folder,Vector3(.34,.17,.003),Vector3(0,.015,-.017),Mats.sheet())
	Geo.box(folder,Vector3(.34,.129,.003),Vector3(0,-.006,.010),Mats.wood())
	ticket(folder,"DISTRICT ARCHIVE",Vector3(0,-.018,.012),.21)
	right.position=Vector3(.405,-.145,.24)
	var t:=timing()
	t.tween_property(original,"position",Vector3(-.027,-.126,-.345),duration(.25))
	t.parallel().tween_property(original,"rotation:z",-.04,duration(.25))
	t.tween_callback(done)
