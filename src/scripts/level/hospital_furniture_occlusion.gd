extends RefCounted
## Only the actual opaque faces of permanently batched furniture can occlude.
## In particular, keep the legroom under desks and the gaps between shelves.
const MODELS := ["reception_counter", "desk", "filing_cabinet", "shelf_binders", "fridge", "vending_machine", "cupboard", "locker_bank", "sideboard", "records_shelf", "sofa"]
const MIN_DOUBLE_AREA := 0.24

static func build(root: Node3D, meshes: Array, inverse: Transform3D) -> int:
	var vertices := PackedVector3Array()
	var indices := PackedInt32Array()
	for node: MeshInstance3D in meshes:
		var parent: Node = node
		while parent != root and not parent.has_meta("prop_root"):
			parent = parent.get_parent()
		if parent == root or not MODELS.has(parent.get_meta("prop_root")):
			continue
		var transform := inverse * node.global_transform
		if transform.basis.determinant() <= 0.0:
			continue
		for surface in node.mesh.get_surface_count():
			var material := node.get_active_material(surface) as StandardMaterial3D
			if not material or material.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED:
				continue
			if not preload("res://scripts/level/room_shadow_batch.gd").accepts(node, material):
				continue
			if node.mesh is ArrayMesh and node.mesh.surface_get_primitive_type(surface) != Mesh.PRIMITIVE_TRIANGLES:
				continue
			var arrays := node.mesh.surface_get_arrays(surface)
			var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var faces: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var count := faces.size() if not faces.is_empty() else points.size()
			for i in range(0, count - 2, 3):
				var a: Vector3 = transform * points[i if faces.is_empty() else faces[i]]
				var b: Vector3 = transform * points[i+1 if faces.is_empty() else faces[i+1]]
				var c: Vector3 = transform * points[i+2 if faces.is_empty() else faces[i+2]]
				if (b-a).cross(c-a).length_squared() < MIN_DOUBLE_AREA * MIN_DOUBLE_AREA:
					continue
				var centre := (a+b+c)/3.0
				for point: Vector3 in [a,b,c]:
					indices.append(vertices.size())
					vertices.append(point.move_toward(centre, 0.003))
	if vertices.is_empty():
		return 0
	var resource := ArrayOccluder3D.new()
	resource.set_arrays(vertices, indices)
	var instance := OccluderInstance3D.new()
	instance.name = "SolidFurnitureFaces"
	instance.occluder = resource
	root.add_child(instance)
	return indices.size() / 3
