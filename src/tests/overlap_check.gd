extends Node
## Kontrola prolínání: pro každý kus nábytku zjistí, jestli jeho kolize (zmenšená o 4 cm)
## nezasahuje do zdí nebo jiného nábytku. Vypíše seznam problémů.

var level: HospitalLevel


func _ready() -> void:
	level = HospitalLevel.new()
	add_child(level)
	await level.build()
	for i in 5:
		await get_tree().physics_frame
	_check()
	get_tree().quit()


func _check() -> void:
	var space := level.get_world_3d().direct_space_state
	var problems := 0
	var seen := {}
	for body in _bodies(level):
		if not body.has_meta("prop"):
			continue
		var cs := body.get_child(0) as CollisionShape3D
		var box := cs.shape as BoxShape3D
		var shrunk := BoxShape3D.new()
		shrunk.size = (box.size - Vector3(0.08, 0.08, 0.08)).max(Vector3(0.02, 0.02, 0.02))
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = shrunk
		q.transform = cs.global_transform
		q.collision_mask = 1
		q.exclude = [body.get_rid()]
		for hit in space.intersect_shape(q, 16):
			var other: Object = hit["collider"]
			var oname := "ZEĎ/PODLAHA"
			if other is Node and (other as Node).has_meta("prop"):
				oname = String((other as Node).get_meta("prop"))
			elif other is Node:
				oname = (other as Node).get_parent().name if (other as Node).get_parent() else "?"
			var key := "%s@%s|%s" % [body.get_meta("prop"), _fmt(body.global_position), oname]
			if seen.has(key):
				continue
			seen[key] = true
			problems += 1
			print("PROLÍNÁNÍ: %s %s  x  %s (%s)" % [body.get_meta("prop"), _fmt(body.global_position), oname, _fmt((other as Node3D).global_position) if other is Node3D else ""])
	print("CELKEM PROBLÉMŮ: ", problems)


func _fmt(v: Vector3) -> String:
	return "(%.2f, %.2f, %.2f)" % [v.x, v.y, v.z]


func _bodies(n: Node) -> Array:
	var out := []
	for c in n.get_children():
		if c is StaticBody3D:
			out.append(c)
		out.append_array(_bodies(c))
	return out
