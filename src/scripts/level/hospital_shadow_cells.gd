extends RefCounted
## Group only depth geometry. Colour batches still follow the hospital rooms.
## Each static surface is included exactly once with its original transform.
const CELL_SIZE := 3.5
var surfaces := {}
var cells := {}

func _depth_surface(mesh: Mesh, surface: int) -> ArrayMesh:
	var key := [mesh.get_rid(), surface]
	if surfaces.has(key):
		return surfaces[key]
	var original := mesh.surface_get_arrays(surface)
	var depth := []
	depth.resize(Mesh.ARRAY_MAX)
	depth[Mesh.ARRAY_VERTEX] = original[Mesh.ARRAY_VERTEX]
	depth[Mesh.ARRAY_INDEX] = original[Mesh.ARRAY_INDEX]
	var bare := ArrayMesh.new()
	bare.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, depth)
	var weld := SurfaceTool.new()
	weld.create_from(bare, 0)
	weld.deindex()
	weld.index()
	weld.optimize_indices_for_cache()
	var result := weld.commit()
	surfaces[key] = result
	return result

func add(parts: Array, room: String, covered: bool, inverse: Transform3D) -> void:
	for part: Array in parts:
		var node: MeshInstance3D = part[0]
		var transform := inverse * node.global_transform
		var bounds := transform * node.get_aabb()
		var centre := bounds.get_center()
		var cell := Vector2i(floori(centre.x / CELL_SIZE), floori(centre.z / CELL_SIZE))
		var key := [room, covered, cell, bounds.get_longest_axis_size() > CELL_SIZE * 1.5]
		if not cells.has(key):
			var builder := SurfaceTool.new()
			builder.begin(Mesh.PRIMITIVE_TRIANGLES)
			cells[key] = builder
		var builder: SurfaceTool = cells[key]
		builder.append_from(_depth_surface(node.mesh, part[1]), 0, transform)

func finish(parent: Node3D) -> int:
	for key: Array in cells:
		var caster := MeshInstance3D.new()
		caster.name = "ShadowCell_%d" % parent.get_child_count()
		caster.mesh = (cells[key] as SurfaceTool).commit()
		caster.layers = preload("res://scripts/level/hospital_roof_shadows.gd").UNDER_ROOF_LAYER if key[1] else 1
		caster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		caster.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		parent.add_child(caster)
	return cells.size()
