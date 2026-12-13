extends RefCounted
## Only the fixed hospital moon uses this shadow-caster layer. Flashlights,
## point lights, reflection probes and dynamic objects keep their original masks.
const UNDER_ROOF_LAYER := 1 << 19
const EDGE_MARGIN := 0.6
var roof_height: float
var towards_light: Vector3
var roofs: Array[Rect2] = []

# Only the fixed directional source can reuse the projection. Every opaque
# slab is real static geometry from this build, not a room or portal estimate.
var projections: Array[Transform3D] = []
var screens: Array[Rect2] = []
var panel_hits := 0

func _init(rooms: Dictionary, height: float, light: DirectionalLight3D) -> void:
	roof_height = height + 0.1
	towards_light = light.global_basis.z.normalized()
	for data: Array in rooms.values():
		roofs.append(Rect2(data[0], data[1], data[2] - data[0], data[3] - data[1]))

func covered(bounds: AABB) -> bool:
	if towards_light.y <= 0.05 or bounds.end.y > roof_height - 0.15:
		return false
	var ray := Vector2(towards_light.x, towards_light.z) / towards_light.y
	var first := ray * (roof_height - bounds.position.y)
	var last := ray * (roof_height - bounds.end.y)
	var low := Vector2(bounds.position.x, bounds.position.z) + first.min(last)
	var high := Vector2(bounds.end.x, bounds.end.z) + first.max(last)
	var remaining: Array[Rect2] = [Rect2(low, high - low).grow(EDGE_MARGIN)]
	# Subtract the union of the solid ceiling slabs from the entire projection.
	# An uncovered strip, corner or courtyard keeps all its original casters.
	for slab in roofs:
		var next: Array[Rect2] = []
		for piece in remaining:
			var overlap := piece.intersection(slab)
			if not overlap.has_area():
				next.append(piece)
				continue
			_append(next, piece.position, Vector2(overlap.position.x, piece.end.y))
			_append(next, Vector2(overlap.end.x, piece.position.y), piece.end)
			_append(next, Vector2(overlap.position.x, piece.position.y), Vector2(overlap.end.x, overlap.position.y))
			_append(next, Vector2(overlap.position.x, overlap.end.y), Vector2(overlap.end.x, piece.end.y))
		remaining = next
		if remaining.is_empty():
			return true
	return false

static func _append(result: Array[Rect2], low: Vector2, high: Vector2) -> void:
	if high.x > low.x and high.y > low.y:
		result.append(Rect2(low, high - low))

func register_slab(node: MeshInstance3D) -> void:
	if not node.mesh is BoxMesh or node.material_overlay or node.transparency > 0.0:
		return
	if node.mesh.flip_faces or node.skin or node.visibility_range_begin > 0.0 or node.visibility_range_end > 0.0:
		return
	var xf := node.global_transform
	if not xf.basis.is_conformal() or xf.basis.determinant() <= 0.0:
		return
	var size := node.get_aabb().size
	var axis := size.min_axis_index()
	var u := (axis + 1) % 3
	var v := (axis + 2) % 3
	if size[axis] < .05 or size[axis] > .45 or minf(size[u], size[v]) < 1.5 or size[u] * size[v] < 6.0:
		return
	var mat := node.get_active_material(0) as StandardMaterial3D
	if not mat or mat.no_depth_test or mat.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED:
		return
	if not preload("res://scripts/level/room_shadow_batch.gd").accepts(node, mat):
		return
	var basis := xf.basis.orthonormalized()
	var n := basis[axis]
	var incidence := towards_light.dot(n)
	if absf(incidence) < .35:
		return
	# The first two rows project along the moon ray to the slab midplane.
	# The last row measures depth towards the source. Transform the complete
	# world AABB, including all eight corners, rather than testing its centre.
	var a := basis[u]
	var b := basis[v]
	var rows := Basis(a - n * (a.dot(towards_light) / incidence),
			b - n * (b.dot(towards_light) / incidence), n * signf(incidence)).transposed()
	size *= xf.basis.x.length()
	var inset := EDGE_MARGIN + size[axis] * .5 / absf(incidence)
	var half_span := Vector2(size[u], size[v]) * .5 - Vector2.ONE * inset
	if minf(half_span.x, half_span.y) <= 0.0:
		return
	var offset := rows * (-xf.origin)
	offset.z += size[axis] * .5 + .18
	projections.append(Transform3D(rows, offset))
	screens.append(Rect2(-half_span, half_span * 2.0))

func behind_slab(bounds: AABB) -> bool:
	for i in projections.size():
		var extent := projections[i] * bounds
		if extent.end.z >= 0.0:
			continue
		var face := Rect2(extent.position.x, extent.position.y, extent.size.x, extent.size.y)
		if screens[i].encloses(face):
			panel_hits += 1
			return true
	return false
