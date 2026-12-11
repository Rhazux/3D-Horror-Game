extends Node
## Exports the actual visible triangles of independently placed furniture.
## Bounding boxes only select candidate pairs. Blender tests the triangles.
func _ready():run.call_deferred()
func run():
	var code:=""
	var out:=""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--solve="):code=a.substr(8)
		if a.begins_with("--out="):out=a.substr(6)
	if code=="":return
	var gs=get_node("/root/GameState")
	gs.calibrated=true
	load("res://scripts/cases/case_session.gd").pending_case=load("res://scripts/cases/nc_generator.gd").from_code(code)
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	var game
	while true:
		await get_tree().process_frame
		game=get_tree().current_scene
		if game and game.get("_ready_done"):break
	var pieces=[]
	var models={}
	var props=load("res://scripts/level/props.gd")
	for root in game.level.find_children("*","Node3D",true,false):
		if not root.is_visible_in_tree():continue
		var id:=""
		if root.has_meta("station"):id="station/"+str(root.get_meta("station"))
		elif root.has_meta("prop_root"):
			id=str(root.get_meta("prop_root"))
			if props.INFO.get(id,[]).size()!=2:continue
		else:continue
		var bounds:AABB
		var meshes=[]
		for mi:MeshInstance3D in root.find_children("*","MeshInstance3D",true,false):
			if not mi.mesh or not mi.is_visible_in_tree():continue
			var bb:AABB=mi.global_transform*mi.get_aabb()
			bounds=bb if meshes.is_empty() else bounds.merge(bb)
			meshes.append(mi)
		if meshes.size():pieces.append([root,id,bounds,meshes])
	var rows=[]
	var candidates=[]
	for i in pieces.size():
		var pair=pieces[i]
		var xf:Transform3D=pair[0].global_transform
		rows.append([pair[1],[xf.origin.x,xf.origin.y,xf.origin.z],str(pair[0].get_path())])
		for j in range(i):
			if pair[0].is_ancestor_of(pieces[j][0]) or pieces[j][0].is_ancestor_of(pair[0]):continue
			var overlap:AABB=pair[2].intersection(pieces[j][2])
			if minf(overlap.size.x,minf(overlap.size.y,overlap.size.z))<.002:continue
			candidates.append([i,j])
			models[i]=true
			models[j]=true
	var data=FileAccess.open(out.path_join("visible.bin"),FileAccess.WRITE)
	for i in models:
		var points:=PackedVector3Array()
		for mi in pieces[i][3]:
			var v:PackedVector3Array=mi.global_transform*mi.mesh.get_faces()
			points.append_array(v)
		data.store_32(i)
		data.store_32(points.size())
		data.store_buffer(points.to_byte_array())
	data.close()
	var f=FileAccess.open(out.path_join("pairs.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"case":code,"rows":rows,"pairs":candidates}))
	f.close()
	print("VISIBLE ",pieces.size()," props, ",candidates.size()," candidate intersections")
	gs.quit_game()
