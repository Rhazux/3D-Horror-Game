extends RefCounted
## Precompute the single nonzero projection of world triplanar PBR surfaces.
## This operates on finished static batches, whose transforms are fixed at identity.
static func bake(mesh: ArrayMesh, material: Material, variants: Dictionary) -> ArrayMesh:
	var source := material as StandardMaterial3D
	if not source or not source.get_meta("axis_projection", false):
		return mesh
	if not source.uv1_world_triplanar or not source.uv1_triplanar or source.uv2_triplanar:
		return mesh
	var arrays := mesh.surface_get_arrays(0)
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	if normals.size() != vertices.size() or vertices.is_empty():
		return mesh
	var uv := PackedVector2Array()
	var tangents := PackedFloat32Array()
	uv.resize(vertices.size())
	tangents.resize(vertices.size() * 4)
	for index in vertices.size():
		var normal := normals[index]
		var weights := normal.abs()
		var axis := weights.max_axis_index()
		# Compressed axial normals may differ from a unit axis by one quantization step.
		if weights[(axis + 1) % 3] > 0.00006 or weights[(axis + 2) % 3] > 0.00006:
			return mesh
		var point := vertices[index] * source.uv1_scale + source.uv1_offset
		var tangent := Vector3.RIGHT
		var bitangent := Vector3.UP
		match axis:
			Vector3.AXIS_X:
				uv[index] = Vector2(-point.z, -point.y)
				tangent = Vector3.FORWARD
			Vector3.AXIS_Y:
				uv[index] = Vector2(point.x, point.z)
				bitangent = Vector3.FORWARD
			Vector3.AXIS_Z:
				uv[index] = Vector2(point.x, -point.y)
		tangents[index * 4] = tangent.x
		tangents[index * 4 + 1] = tangent.y
		tangents[index * 4 + 2] = tangent.z
		tangents[index * 4 + 3] = signf(normal.cross(tangent).dot(bitangent))
	# Smooth corners interpolate projection weights, even if each corner normal happens
	# to be axial. Only flat-faced triangles may take this path.
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	var count := indices.size() if not indices.is_empty() else vertices.size()
	for corner in range(0, count, 3):
		var a := indices[corner] if not indices.is_empty() else corner
		var b := indices[corner + 1] if not indices.is_empty() else corner + 1
		var c := indices[corner + 2] if not indices.is_empty() else corner + 2
		if normals[a].dot(normals[b]) < 0.99999 or normals[a].dot(normals[c]) < 0.99999:
			return mesh
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_TANGENT] = tangents
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	if not variants.has(source):
		var planar := source.duplicate() as StandardMaterial3D
		planar.uv1_triplanar = false
		planar.uv1_world_triplanar = false
		planar.uv1_scale = Vector3.ONE
		planar.uv1_offset = Vector3.ZERO
		variants[source] = planar
	result.surface_set_material(0, variants[source])
	return result
