extends RefCounted
## Only the fixed hospital moon uses this shadow-caster layer. Flashlights,
## point lights, reflection probes and dynamic objects keep their original masks.
const UNDER_ROOF_LAYER := 1 << 19
const EDGE_MARGIN := 0.6
var roof_height: float
var towards_light: Vector3
var roofs: Array[Rect2] = []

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
