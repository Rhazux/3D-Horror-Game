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
static func merge(root: Node3D, chunk_of: Callable) -> Dictionary:
	# Bound the cache of material variants to a single merge. The committed
	# surfaces retain the materials they need after the level is unloaded.
	_world_copies.clear()
	var inverse:=root.global_transform.affine_inverse()
	var meshes := []
	_collect(root, meshes)
	var groups := {}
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
			if not _material_ok(m) or prim != Mesh.PRIMITIVE_TRIANGLES:
				ok = false
				break
			mats.append(_batch_material(m))
		if not ok:
			continue
		var center := mi.global_transform * mi.get_aabb().get_center()
		var chunk: String = chunk_of.call(center)
		var shadow := mi.cast_shadow
		for s in surfaces:
			var key := [chunk, mats[s].get_instance_id(), shadow]
			var k := str(key)
			if not groups.has(k):
				groups[k] = {"mat": mats[s], "shadow": shadow, "chunk": chunk, "parts": []}
			groups[k]["parts"].append([mi, s])
		merged_nodes += 1
	# keep where the merged pieces were, so later code can still ask "is there a
	# fitting at this point" after the small meshes have gone into big batches
	var boxes: Array = root.get_meta("merged_boxes", [])
	for g0: String in groups:
		for p0: Array in groups[g0]["parts"]:
			var mi0: MeshInstance3D = p0[0]
			var a0: AABB = mi0.global_transform * mi0.get_aabb()
			if a0.size.length() < 4.0:
				boxes.append(a0)
	root.set_meta("merged_boxes", boxes)
	var created := 0
	var done := {}
	var batch_root := Node3D.new()
	batch_root.name = "SloucenaGeometrie"
	root.add_child(batch_root)
	for k: String in groups:
		var g: Dictionary = groups[k]
		var parts: Array = g["parts"]
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for p: Array in parts:
			var mi: MeshInstance3D = p[0]
			st.append_from(mi.mesh, p[1], inverse * mi.global_transform)
		var am := st.commit()
		if am.get_surface_count() == 0:
			continue
		am.surface_set_material(0, g["mat"])
		var out := MeshInstance3D.new()
		out.mesh = am
		out.cast_shadow = g["shadow"]
		out.name = "Batch_%s_%d" % [g["chunk"], created]
		batch_root.add_child(out)
		created += 1
		for p: Array in parts:
			done[p[0]] = true
	# zdrojové sítě odebrat (uzly zůstávají – mohou nést děti, skripty nebo metadata)
	var removed:=0
	for mi: MeshInstance3D in done:
		mi.mesh = null
		# Only the new stations opt in. Existing node references (including
		# dynamic lamp materials, the evidence and their colliders) stay valid.
		if mi.get_child_count()!=0 or mi.get_script()!=null or mi.has_meta("no_batch"):continue
		var parent:=mi.get_parent()
		while parent!=null and parent!=root:
			if parent.has_meta("station"):
				mi.free()
				removed+=1
				break
			parent=parent.get_parent()
	_world_copies.clear()
	print_verbose("Merged station mesh nodes released: ",removed)
	return {"source": merged_nodes, "batches": created, "candidates": meshes.size()}


