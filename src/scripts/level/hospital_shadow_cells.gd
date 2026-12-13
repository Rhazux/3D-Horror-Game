extends RefCounted
## Group only depth geometry. Colour batches still follow the hospital rooms.
## Each static surface is included exactly once with its original transform.
const LARGE_PIECE := 5.25
var surfaces := {}
var cells := {}
const Cover = preload("res://scripts/level/hospital_roof_shadows.gd")
var cover: Cover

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
		var xf := node.global_transform
		var local_bounds := node.get_aabb()
		var bounds := (inverse * xf) * local_bounds
		# Alter only the depth partition. Visible triangles and their order stay unchanged.
		var sheltered := covered or (cover != null and cover.behind_slab(xf * local_bounds))
		var key := [room, sheltered, bounds.get_longest_axis_size() > LARGE_PIECE]
		if not cells.has(key):
			cells[key] = []
		cells[key].append(part)

func finish(parent: Node3D) -> int:
	var inverse := parent.global_transform.affine_inverse()
	var count := 0
	for key: Array in cells:
		for parts: Array in preload("res://scripts/level/hospital_batch_partition.gd").partition(cells[key], 2800, 1.8):
			var builder := SurfaceTool.new()
			builder.begin(Mesh.PRIMITIVE_TRIANGLES)
			for part: Array in parts:
				var node: MeshInstance3D = part[0]
				builder.append_from(_depth_surface(node.mesh, part[1]), 0, inverse * node.global_transform)
			var caster := MeshInstance3D.new()
			caster.name = "ShadowCell_%d" % count
			caster.mesh = builder.commit()
			caster.layers = preload("res://scripts/level/hospital_roof_shadows.gd").UNDER_ROOF_LAYER if key[1] else 1
			caster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			caster.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			parent.add_child(caster)
			count += 1
	return count
