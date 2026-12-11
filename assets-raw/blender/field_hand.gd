extends SceneTree
# Godot --headless --path src --script ../assets-raw/blender/field_hand.gd -- <work folder>
func _initialize():
	var base:=OS.get_cmdline_user_args()[0]+"/"
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(base+"skin.json"))
	var verts:=PackedVector3Array()
	var normals:=PackedVector3Array()
	var tangents:=PackedFloat32Array()
	var uvs:=PackedVector2Array()
	var ids:=PackedInt32Array()
	var weights:=PackedFloat32Array()
	var colors:=PackedColorArray()
	for r:Array in data.verts:
		# Sleeve takes over below the wrist. Keep the covered forearm inside the fabric.
		var sleeve:=smoothstep(6.,30.,-float(r[1]))
		var forearm:=Vector3(r[0],r[1],r[2]).lerp(Vector3(r[0]*.64-r[1]*.095,r[1],9.+r[1]*.44+r[2]*.35),sleeve)
		verts.append(forearm*.001)
		normals.append(Vector3(r[3],r[4],r[5]))
		tangents.append_array(r.slice(6,10))
		var p:=Vector2(r[10],r[11])*2048.
		if p.y>1024.:p-=Vector2(716,1620)
		else:p+=Vector2(424,-258)
		uvs.append(p/Vector2(528,428))
		ids.append_array(r.slice(12,16))
		weights.append_array(r.slice(16,20))
		var distal:=float(r[12]>0 and int(r[12])%3==0)
		colors.append(Color(distal,clampf(r[1]/120.,0.,1.),float(r[12]==3),1))
	var ar:=[]
	ar.resize(Mesh.ARRAY_MAX)
	ar[Mesh.ARRAY_VERTEX]=verts
	ar[Mesh.ARRAY_NORMAL]=normals
	ar[Mesh.ARRAY_TANGENT]=tangents
	ar[Mesh.ARRAY_TEX_UV]=uvs
	ar[Mesh.ARRAY_BONES]=ids
	ar[Mesh.ARRAY_WEIGHTS]=weights
	ar[Mesh.ARRAY_COLOR]=colors
	ar[Mesh.ARRAY_INDEX]=PackedInt32Array(data.indices)
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,ar)
	mesh.set_meta("joints",data.joints)
	mesh.set_meta("names",data.bones)
	for n in ["diffuse","NRM","SPEC"]:
		var im:=Image.load_from_file(base+"Aksel_Skin_"+n+".png")
		im.convert(Image.FORMAT_RGB8)
		var tx:=Image.create(528,428,false,Image.FORMAT_RGB8)
		tx.blit_rect(im,Rect2i(716,1620,424,428),Vector2i.ZERO)
		tx.blit_rect(im,Rect2i(0,258,104,190),Vector2i(424,0))
		tx.generate_mipmaps()
		mesh.set_meta(n,ImageTexture.create_from_image(tx))
	print("HAND ",mesh.get_surface_count()," ",verts.size()," ",ResourceSaver.save(mesh,"res://assets/models/field_hand.res",ResourceSaver.FLAG_COMPRESS))
	quit()
