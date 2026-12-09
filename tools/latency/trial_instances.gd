extends "res://scripts/level/static_batcher.gd"

static func _collect_trial(n: Node, out: Array, inert_only := false) -> void:
	if _skip_branch(n) or (inert_only and n.get_script() != null):
		return
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		if mi.mesh != null and mi.is_visible_in_tree() and mi.skin == null and mi.visibility_range_end <= 0.0:
			out.append(mi)
	for c in n.get_children():
		_collect_trial(c, out, inert_only)


## Keep per-instance transforms and local texture projections intact. Restrict
## bounds to nearby copies so a small prop behind a wall can still be culled.
static func instance_repeats(root: Node3D, room_at: Callable) -> Dictionary:
	var meshes := []
	for child in root.get_children():
		_collect_trial(child, meshes, true)
	var groups := {}
	for item: MeshInstance3D in meshes:
		if not item.mesh is PrimitiveMesh or item.mesh.get_surface_count() != 1:
			continue
		var material := item.get_active_material(0)
		if not _material_ok(material) or material.next_pass or item.material_overlay:
			continue
		if item.layers != 1 or item.transparency != 0 or item.visibility_range_begin != 0 or item.visibility_parent != NodePath():
			continue
		if item.gi_mode != GeometryInstance3D.GI_MODE_STATIC or item.custom_aabb.has_volume() or item.extra_cull_margin != 0:
			continue
		var center := item.global_transform * item.get_aabb().get_center()
		var cell := Vector3i((center / 3.0).floor())
		var key := [room_at.call(center), cell, item.mesh.get_rid(), material.get_rid(), item.cast_shadow]
		if not groups.has(key):
			groups[key] = []
		groups[key].append(item)
	var sources := 0
	var batches := 0
	for copies: Array in groups.values():
		if copies.size() < 4:
			continue
		var first: MeshInstance3D = copies[0]
		var instances := MultiMesh.new()
		instances.transform_format = MultiMesh.TRANSFORM_3D
		instances.mesh = first.mesh
		instances.instance_count = copies.size()
		var batch := MultiMeshInstance3D.new()
		batch.multimesh = instances
		batch.material_override = first.get_active_material(0)
		batch.cast_shadow = first.cast_shadow
		root.add_child(batch)
		var inverse := root.global_transform.affine_inverse()
		for i in copies.size():
			var item: MeshInstance3D = copies[i]
			instances.set_instance_transform(i, inverse * item.global_transform)
			item.mesh = null
		sources += copies.size()
		batches += 1
	return {"source": sources, "batches": batches, "candidates": meshes.size()}
