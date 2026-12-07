extends Node3D

var rotation_tween:Tween
var sheet:=Node3D.new()

func build(record:Dictionary, reverse:bool, close:bool, image:Texture2D=null) -> void:
	var paper:=StandardMaterial3D.new()
	paper.albedo_color=Color("#e7ddbf")
	paper.roughness=.92
	add_child(sheet)
	Geo.box(sheet,Vector3(.32,.23,.002),Vector3.ZERO,paper)
	for side in 2:
		var face:=Node3D.new()
		sheet.add_child(face)
		face.rotation.y=PI*side
		if side==0 and image:
			var print_face:=StandardMaterial3D.new()
			print_face.albedo_texture=image
			print_face.roughness=.76
			var mount:=MeshInstance3D.new()
			var photo:=QuadMesh.new()
			photo.size=Vector2(.287,.159)
			mount.mesh=photo
			mount.material_override=print_face
			face.add_child(mount)
			mount.position=Vector3(0,.019,.0017)
			inscription(face,record.title,-.072,15)
			continue
		inscription(face,record.title if side==0 else "Reverse · "+record.title,.083,23)
		inscription(face,record.source,.055,14)
		inscription(face,record.front if side==0 else record.back,.028,17)
	sheet.rotation.y=PI if reverse else 0.0
	rotation.z=.024
	adjust_distance(close)
	var leather:=Mats.leather(Color("#49382c"))
	var wrist:=Geo.node(self,Vector3(-.144,-.118,-.012))
	Geo.cyl(wrist,.030,.12,Vector3(-.021,-.050,.019),Mats.pbr("sheet",2.4,false,Color("#344944")),Vector3(0,0,-18),14,.044)
	Geo.box(wrist,Vector3(.054,.065,.028),Vector3(-.004,.003,.001),leather,Vector3(0,0,-15))
	Geo.cyl(wrist,.010,.054,Vector3(.020,.028,.021),leather,Vector3(0,0,-30),12,.008)
	for digit in 3:
		Geo.cyl(wrist,.008,.040,Vector3(-.011+digit*.013,.035,-.005),leather,Vector3(15,0,-8),10,.006)

func tilt(angles:Vector2) -> void:
	rotation.x=-angles.y
	rotation.y=angles.x

func inscription(face:Node3D, words:String, top:float, font_size_px:int) -> void:
	var label:=Label3D.new()
	face.add_child(label)
	label.font=preload("res://assets/fonts/LiberationSans-Regular.ttf")
	label.text=words
	label.font_size=font_size_px
	label.pixel_size=.00050
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.width=560
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
	label.vertical_alignment=VERTICAL_ALIGNMENT_TOP
	label.position=Vector3(-.14,top,.0016)
	label.outline_size=0
	label.modulate=Color("#272421")
	label.shaded=false
	label.double_sided=false

func adjust_distance(close:bool) -> void:
	position=Vector3(-.025,.012,-.205 if close else -.265)

func turn(reverse:bool) -> void:
	if rotation_tween:
		rotation_tween.kill()
	var angle:=PI if reverse else 0.0
	if GameState.calm_motion:
		sheet.rotation.y=angle
		return
	rotation_tween=create_tween()
	rotation_tween.tween_property(sheet,"rotation:y",angle,.23).set_trans(Tween.TRANS_SINE)
