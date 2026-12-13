class_name StaticBatcher
extends RefCounted
## Sloučení statické geometrie: tisíce malých MeshInstance3D (zdi, nábytek, detaily)
## se po stavbě mapy spojí do několika sítí na místnost a materiál. Vzhled se nemění –
## vrcholy se jen přepočítají do světových souřadnic a materiály zůstávají tytéž.
## Kolize (StaticBody3D) zůstávají beze změny.
##
## Neslučuje se nic, co se hýbe nebo mění: dveře, sebratelné předměty, stopy,
## svítidla (mění emisi), průhledné materiály a materiály s lokálním triplanárním
## mapováním (posunul by se vzor textury).

const SKIP_TYPES := ["HingedDoor", "Pickup", "CeilingLight", "EmergencyGlow", "ExitDoor", "FuseBox", "GeneratorProp", "KeypadLock", "PhoneProp", "NurseBell", "NoteItem", "Ghost"]


static func _skip_branch(n: Node) -> bool:
	if n.has_meta("no_batch"):
		return true
	var sc: Script = n.get_script()
	if sc != null:
		var gn := sc.get_global_name()
		if gn in SKIP_TYPES:
			return true
		var path: String = sc.resource_path
		if path.ends_with("case_evidence.gd") or path.ends_with("case_exit.gd") or path.ends_with("evidence_spot.gd"):
			return true
	if n is AnimatableBody3D or n is RigidBody3D or n is CharacterBody3D:
		return true
	return false


static func _material_ok(m: Material) -> bool:
	if m == null:
		return false
	if m is StandardMaterial3D:
		var s := m as StandardMaterial3D
		if s.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			return false
		if s.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED:
			return false
		return true
	return false


## Materiál s lokálním triplanárním mapováním: v sloučené síti už „lokální“ prostor neexistuje,
## proto se použije kopie se světovým triplanárním mapováním. Textury jsou šumy a skvrny bez
## směru, takže výsledek vypadá stejně – jen fáze vzoru je jiná pro každý kus.
static var _world_copies := {}


static func _batch_material(m: Material) -> Material:
	var s := m as StandardMaterial3D
	if s == null or not ((s.uv1_triplanar and not s.uv1_world_triplanar) or (s.uv2_triplanar and not s.uv2_world_triplanar)):
		return m
	var id := m.get_instance_id()
	if not _world_copies.has(id):
		var c := s.duplicate() as StandardMaterial3D
		if c.uv1_triplanar:
			c.uv1_world_triplanar = true
		if c.uv2_triplanar:
			c.uv2_world_triplanar = true
		_world_copies[id] = c
	return _world_copies[id]


static func _collect(n: Node, out: Array) -> void:
	if _skip_branch(n):
		return
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		if mi.mesh != null and mi.is_visible_in_tree() and mi.skin == null and mi.visibility_range_end <= 0.0:
			out.append(mi)
	for c in n.get_children():
		_collect(c, out)


## chunk_of(world_pos) -> String: klíč oblasti (místnost), aby fungovalo zakrývání.
static func merge(root: Node3D, chunk_of: Callable, roof_cover: Callable = Callable()) -> Dictionary:
	# Bound the cache of material variants to a single merge. The committed
	# surfaces retain the materials they need after the level is unloaded.
	_world_copies.clear()
	var inverse:=root.global_transform.affine_inverse()
	var meshes := []
	_collect(root, meshes)
	if roof_cover.is_valid():
		preload("res://scripts/level/hospital_furniture_occlusion.gd").build(root, meshes, inverse)
	var groups := {}
	var materials := {}
	var shadow_rooms := {}
	var depth_cells := preload("res://scripts/level/hospital_shadow_cells.gd").new() if roof_cover.is_valid() else null
	var cell_sources := 0
	var primitive_costs := {}
	var palette := preload("res://scripts/level/solid_batch_palette.gd").new()
	var use_palette := RenderingServer.get_current_rendering_method() == "forward_plus"
	var planar_variants := {}
	var planar_count := 0
	var bake_axes := root.global_transform.is_equal_approx(Transform3D.IDENTITY)
	var boxes: Array = root.get_meta("merged_boxes", [])
	var merged_nodes := 0
	for mi: MeshInstance3D in meshes:
		var surfaces := mi.mesh.get_surface_count()
		var ok := true
		var mats := []
		for s in surfaces:
			var m := mi.get_active_material(s)
			var prim := Mesh.PRIMITIVE_TRIANGLES
			if mi.mesh is ArrayMesh:
				prim = (mi.mesh as ArrayMesh).surface_get_primitive_type(s)
			if m==null or prim!=Mesh.PRIMITIVE_TRIANGLES:
				ok=false
				break
			if not materials.has(m):
				materials[m]=_batch_material(m) if _material_ok(m) else null
			if materials[m]==null:
				ok = false
				break
			mats.append(materials[m])
		if not ok:
			continue
		var tx:=mi.global_transform
		var bounds:=mi.get_aabb()
		var center := tx * bounds.get_center()
		# One fixture test per mesh, even when it has several materials.
		var world:=tx*bounds
		if world.size.length_squared()<16.0: boxes.append(world)
		var chunk: String = chunk_of.call(center)
		var shadow := mi.cast_shadow
		var under_roof := roof_cover.is_valid() and shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON and bool(roof_cover.call(world))
		for s in surfaces:
			var slot := palette.slot(mats[s]) if use_palette else -1
			var batch_mat: Material = palette.material if slot >= 0 else mats[s]
			var k := [chunk, batch_mat.get_instance_id(), shadow, under_roof]
			# Preserve repeated imported seat meshes instead of baking their vertices
			# together with the other objects using the upholstery atlas.
			if batch_mat.resource_name=="County Workshop" and mi.mesh.resource_name in ["pew","house"]:
				k.append(mi.mesh.get_rid())
			if not groups.has(k):
				groups[k] = {"mat": batch_mat, "palette": slot >= 0, "under_roof": under_roof, "shadow": shadow, "chunk": chunk, "parts": []}
			var triangles := 0
			if depth_cells:
				if mi.mesh is ArrayMesh:
					var mesh := mi.mesh as ArrayMesh
					var count := mesh.surface_get_array_index_len(s)
					triangles = (count if count > 0 else mesh.surface_get_array_len(s)) / 3
				else:
					if not primitive_costs.has(mi.mesh):
						var arrays := mi.mesh.surface_get_arrays(s)
						var indices: Variant = arrays[Mesh.ARRAY_INDEX]
						var n: int = indices.size() if indices != null else arrays[Mesh.ARRAY_VERTEX].size()
						primitive_costs[mi.mesh] = n / 3
					triangles = primitive_costs[mi.mesh]
			groups[k]["parts"].append([mi, s, slot, triangles])
		merged_nodes += 1
	root.set_meta("merged_boxes", boxes)
	palette.apply()
	var created := 0
	var done := {}
	var instanced := 0
	var allow_instances := not "--qa-no-repeat-batch" in OS.get_cmdline_user_args()
	var batch_root := Node3D.new()
	batch_root.name = "SloucenaGeometrie"
	root.add_child(batch_root)
	var batches := []
	for g: Dictionary in groups.values():
		if depth_cells:
			for parts: Array in preload("res://scripts/level/hospital_batch_partition.gd").partition(g.parts, 8500, 2.9):
				var draw := g.duplicate()
				draw.parts = parts
				batches.append(draw)
		else:
			batches.append(g)
	for g: Dictionary in batches:
		var parts: Array = g.parts
		# Within one room/material chunk replace repeated copies of the same
		# opaque mesh with its original vertex buffer and instance transforms.
		# Keep singletons, mirrored bases, multi-surface GLBs and animated objects
		# on the original path. Do not split a batch into many draw calls.
		if allow_instances and not g.palette and (parts.size()>=8 or (g.mat.resource_name=="County Workshop" and parts.size()>=3)):
			var source:Mesh=parts[0][0].mesh
			var same:=source.get_surface_count()==1
			if same:
				for p:Array in parts:
					if p[0].mesh!=source or p[0].global_basis.determinant()<=0:
						same=false
						break
			if same:
				var mm:=MultiMesh.new()
				mm.transform_format=MultiMesh.TRANSFORM_3D
				mm.mesh=source
				mm.instance_count=parts.size()
				for index in parts.size():
					var item:MeshInstance3D=parts[index][0]
					mm.set_instance_transform(index,inverse*item.global_transform)
					done[item]=true
				var repeated:=MultiMeshInstance3D.new()
				repeated.multimesh=mm
				repeated.material_override=g.mat
				repeated.cast_shadow=g.shadow
				repeated.name="Repeat_%d"%created
				batch_root.add_child(repeated)
				created+=1
				instanced+=parts.size()
				continue
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for p: Array in parts:
			var mi: MeshInstance3D = p[0]
			if g.palette:
				st.append_from(palette.indexed_surface(mi.mesh, p[1], p[2]), 0, inverse * mi.global_transform)
			else:
				st.append_from(mi.mesh, p[1], inverse * mi.global_transform)
		st.index()
		st.optimize_indices_for_cache()
		var am := st.commit()
		if am.get_surface_count() == 0:
			continue
		am.surface_set_material(0, g["mat"])
		if bake_axes:
			var projected := preload("res://scripts/level/planar_batch.gd").bake(am, g.mat, planar_variants)
			if projected != am:
				planar_count += 1
				am = projected
		var out := MeshInstance3D.new()
		out.mesh = am
		out.cast_shadow = g["shadow"]
		out.name = "Batch_%s_%d" % [g["chunk"], created]
		batch_root.add_child(out)
		if (g.palette and out.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON) or (not g.palette and preload("res://scripts/level/room_shadow_batch.gd").accepts(out, g.mat)):
			if depth_cells:
				depth_cells.add(parts, g.chunk, g.under_roof, inverse)
				out.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				cell_sources += 1
			else:
				var caster_group := [g.chunk, g.under_roof]
				if not shadow_rooms.has(caster_group):
					shadow_rooms[caster_group] = []
				shadow_rooms[caster_group].append(out)
		created += 1
		for p: Array in parts:
			done[p[0]] = true
	# zdrojové sítě odebrat (uzly zůstávají – mohou nést děti, skripty nebo metadata)
	var shadow_draws_saved := 0
	if depth_cells:
		shadow_draws_saved = cell_sources - depth_cells.finish(batch_root)
	for key: Array in shadow_rooms:
		var layers := preload("res://scripts/level/hospital_roof_shadows.gd").UNDER_ROOF_LAYER if key[1] else 1
		shadow_draws_saved += preload("res://scripts/level/room_shadow_batch.gd").build(batch_root, shadow_rooms[key], layers)
	var removed:=0
	for mi: MeshInstance3D in done:
		mi.mesh = null
		# Only the new stations opt in. Existing node references (including
		# dynamic lamp materials, the evidence and their colliders) stay valid.
		if mi.get_child_count()!=0 or mi.get_script()!=null or mi.has_meta("no_batch"):continue
		var parent:=mi.get_parent()
		while parent!=null and parent!=root:
			if parent.has_meta("station") or parent.has_meta("shop_fitting"):
				# Never invalidate a key during iteration over the merged set.
				mi.queue_free()
				removed+=1
				break
			parent=parent.get_parent()
	_world_copies.clear()
	print_verbose("Merged station mesh nodes released: ",removed)
	return {"source": merged_nodes, "batches": created, "candidates": meshes.size(), "instanced":instanced, "planar":planar_count, "shadow_batches_saved":shadow_draws_saved, "solid_palette":palette.indices.size()}


