extends RefCounted
## Split large static draws by position. Keep the original surface, transform,
## material and triangle order within each resulting draw.
static func partition(parts: Array, budget: int, min_span: float) -> Array:
	var result := []
	var pending := [parts]
	while not pending.is_empty():
		var group: Array = pending.pop_back()
		var triangles := 0
		var centres := AABB()
		for i in group.size():
			var part: Array = group[i]
			var node: MeshInstance3D = part[0]
			var centre: Vector3 = node.global_transform * node.get_aabb().get_center()
			centres = AABB(centre, Vector3.ZERO) if i == 0 else centres.expand(centre)
			triangles += part[-1]
		var axis := centres.get_longest_axis_index()
		if triangles <= budget or centres.size[axis] <= min_span or group.size() < 2:
			result.append(group)
			continue
		var cut := centres.get_center()[axis]
		var lo := []
		var hi := []
		for part: Array in group:
			var node: MeshInstance3D = part[0]
			var centre: Vector3 = node.global_transform * node.get_aabb().get_center()
			if centre[axis] < cut:
				lo.append(part)
			else:
				hi.append(part)
		if lo.is_empty() or hi.is_empty():
			result.append(group)
		else:
			pending.append(hi)
			pending.append(lo)
	return result
