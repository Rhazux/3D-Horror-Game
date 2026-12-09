extends SceneTree
func _initialize(): run.call_deferred()

func material_signature(mat: StandardMaterial3D) -> Array:
	var properties := []
	for prop in mat.get_property_list():
		if (int(prop.usage) & PROPERTY_USAGE_STORAGE)==0: continue
		var key := String(prop.name)
		if key in ["resource_scene_unique_id","resource_local_to_scene","script"]: continue
		var value = mat.get(key)
		if value is Texture2D:
			properties.append([key,value.get_class(),value.resource_path,value.get_size()])
		elif value is Resource:
			properties.append([key,value.get_class(),value.resource_path])
		else:
			properties.append([key,value])
	return properties

func run():
	var props = load("res://scripts/level/props.gd")
	var kinds:=PackedStringArray(["chair","gurney","desk","filing_cabinet","office_chair","records_shelf","bed","nightstand"])
	var count := 160
	var full := "--all-models" in OS.get_cmdline_user_args()
	if full:
		kinds.clear()
		for path in ResourceLoader.list_directory("res://assets/models"):
			if path.ends_with(".glb"): kinds.append(path.get_basename())
		kinds.sort()
		count = kinds.size()
		if count < 8:
			print("Empty model library")
			quit(3)
			return
	for pass_index in (1 if full else 3):
		var level := Node3D.new()
		root.add_child(level)
		var unique_shapes := {}
		var refs: Array[WeakRef] = []
		var piece_count := 0
		var surfaces := 0
		var vertices := 0
		var bodies := 0
		var hash_ctx := HashingContext.new()
		hash_ctx.start(HashingContext.HASH_SHA256)
		var build_us := 0
		var looks := {}
		var look_hash := HashingContext.new()
		look_hash.start(HashingContext.HASH_SHA256)
		for i in count:
			var kind: String = kinds[i%kinds.size()]
			var begin := Time.get_ticks_usec()
			var model: Node3D = props.spawn(level,kind,Vector3(i%16,0,floori(i/16.0)),90.0*(i%4))
			build_us += Time.get_ticks_usec()-begin
			for c: CollisionShape3D in model.find_children("*","CollisionShape3D",true,false):
				var rid = c.shape.get_rid()
				if not unique_shapes.has(rid):
					unique_shapes[rid] = true
					refs.append(weakref(c.shape))
				bodies += 1
				hash_ctx.update(var_to_bytes([kind,c.global_transform,(c.shape as BoxShape3D).size]))
			for mesh_node: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
				piece_count += 1
				hash_ctx.update(var_to_bytes([mesh_node.global_transform,mesh_node.mesh.get_aabb()]))
				var mesh := mesh_node.mesh
				for s in mesh.get_surface_count():
					surfaces += 1
					var points: PackedVector3Array = mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
					vertices += points.size()
					hash_ctx.update(var_to_bytes(mesh.surface_get_arrays(s)))
					look_hash.update(var_to_bytes([mesh_node.cast_shadow,mesh_node.layers,mesh_node.gi_mode,mesh_node.visibility_range_end]))
					var mat=mesh_node.get_active_material(s)
					if mat:
						hash_ctx.update(var_to_bytes([mat.resource_path,mat.resource_name]))
						if not looks.has(mat):
							looks[mat] = var_to_bytes(material_signature(mat) if mat is StandardMaterial3D else [mat.get_class(),mat.resource_path])
						look_hash.update(looks[mat])
		var fingerprint := hash_ctx.finish().hex_encode()
		print("PROPS ",JSON.stringify({"pass":pass_index,"models":count,"meshes":piece_count,"surfaces":surfaces,"vertices":vertices,"collision_nodes":bodies,"unique_shapes":unique_shapes.size(),"spawn_ms":build_us/1000.0,"geometry_and_collisions":fingerprint,"materials_and_render_state":look_hash.finish().hex_encode()}))
		level.free()
		await physics_frame
		await process_frame
		var alive := 0
		for w in refs:
			if w.get_ref() != null:alive+=1
		print("SHAPES AFTER SCENE ",alive)
	quit()
