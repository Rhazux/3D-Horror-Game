extends RefCounted
## Model the traces of a specific job. Flat repeated details share one mesh per room.
static func strips(parent:Node3D, centre:Vector3, pieces:Array, material:Material) -> void:
	var box:=BoxMesh.new()
	box.size=Vector3.ONE
	box.material=material
	var batch:=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.mesh=box
	batch.instance_count=pieces.size()
	for i in pieces.size():
		var piece:Array=pieces[i]
		batch.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(piece[1]),piece[0]))
	var node:=MultiMeshInstance3D.new()
	node.multimesh=batch
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	node.position=centre

static func furnish(world, c:Dictionary) -> void:
	var plaster:=Mats.pbr("concrete",.65,true,Color("#a59d89"))
	var brass:=Mats.solid(Color("#987e51"),.46,.63)
	for room in 5:
		var at:Vector3=world.centres[room]
		var side:=Vector3(-world.span.x*.5+.14,0,-world.span.y*.27)
		var marks:Array=[]
		match int(c.site):
			0:
				for wheel in [-.46,.46]:
					for i in 7:marks.append([Vector3(wheel+.04*sin(i),.004,i*.93-3),Vector3(.048,.004,.76)])
				strips(world,at,marks,Mats.pbr("floor_lino",.8,true,Color("#8d826c")))
				if room==1:
					Geo.box(world,Vector3(.032,.38,1.08),at+side+Vector3.UP*1.72,plaster)
					Geo.sign_plate(world,"OLD EXCHANGE   /   SERVICE LINES",at+side+Vector3(.031,1.70,0),90,.82,.16)
			1:
				for i in 6:marks.append([Vector3(side.x+.16,.018,-2.25+i*.12),Vector3(.14,.012,.030)])
				strips(world,at,marks,brass)
				if room==4:
					var mount:=at+Vector3(2.4,.48,2.1)
					for x in [-.33,.33]:
						Geo.box(world,Vector3(.065,.018,.28),mount+Vector3(x,.067,0),brass)
						for z in [-.10,.10]:Geo.cyl(world,.013,.012,mount+Vector3(x,.082,z),Mats.dark_metal())
			2:
				for side_x in [-.55,.55]:
					for i in 9:marks.append([Vector3(side_x,.006,i*.77-3.1),Vector3(.075,.006,.56)])
				strips(world,at,marks,Mats.pbr("concrete",.75,true,Color("#817b72")))
				if room==2:
					for i in 4:
						Geo.sign_plate(world,"R"+str(i+3),at+side+Vector3(.04,1.26,i*.43),90,.30,.15)
			4:
				for i in 7:
					marks.append([Vector3(-.69,.006,i*.63-2.1),Vector3(.039,.008,.44)])
					marks.append([Vector3(.69,.006,i*.63-2.1),Vector3(.039,.008,.44)])
				strips(world,at,marks,brass)
				if room==0:
					Geo.box(world,Vector3(.025,.99,.67),at+side+Vector3.UP*1.62,plaster)
					for z in [-.27,.27]:
						Geo.box(world,Vector3(.035,.05,.05),at+side+Vector3(.03,2.05,z),brass)
