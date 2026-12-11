extends RefCounted
## A shadow map needs positions and winding, independently of the furniture's colour.
## Keep material-dependent silhouettes and movable objects on their own render path.
static func accepts(instance: MeshInstance3D, material: StandardMaterial3D) -> bool:
	return instance.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON \
		and material.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED \
		and material.cull_mode == BaseMaterial3D.CULL_BACK \
		and not material.grow and not material.heightmap_enabled \
		and not material.proximity_fade_enabled and material.next_pass == null \
		and material.distance_fade_mode == BaseMaterial3D.DISTANCE_FADE_DISABLED

static func build(parent: Node3D, room: Array, layers: int) -> int:
	if room.size() < 3 and layers == 1:
		return 0
	var positions := PackedVector3Array()
	var elements := PackedInt32Array()
	for instance: MeshInstance3D in room:
		var arrays := instance.mesh.surface_get_arrays(0)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var offset := positions.size()
		positions.append_array(points)
		var start := elements.size()
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var count := indices.size() if not indices.is_empty() else points.size()
		elements.resize(start + count)
		for index in count:
			elements[start + index] = offset + (indices[index] if not indices.is_empty() else index)
	var faces := []
	faces.resize(Mesh.ARRAY_MAX)
	faces[Mesh.ARRAY_VERTEX] = positions
	faces[Mesh.ARRAY_INDEX] = elements
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, faces)
	# Silhouette and depth require only position. Weld across UV, normal and
	# material seams, then order indices for the GPU post-transform cache.
	var welded := SurfaceTool.new()
	welded.create_from(mesh, 0)
	welded.deindex()
	welded.index()
	welded.optimize_indices_for_cache()
	mesh = welded.commit()
	var caster := MeshInstance3D.new()
	caster.name = "Shadow_" + room[0].name
	caster.mesh = mesh
	caster.layers = layers
	caster.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	caster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	parent.add_child(caster)
	for instance: MeshInstance3D in room:
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return room.size() - 1
