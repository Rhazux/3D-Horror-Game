extends SceneTree
## Conservative coverage across adjacent roof slabs, openings and roof edges.
func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	var light := DirectionalLight3D.new()
	root.add_child(light)
	light.rotation.x = -PI / 2.0
	var rooms := {"west":[0,0,5,10], "east":[5,0,10,10], "beyond_gap":[12,0,20,10]}
	var roof := preload("res://scripts/level/hospital_roof_shadows.gd").new(rooms, 3.0, light)
	var checks := [
		[Vector3(2,0,2), true], [Vector3(4.5,0,2), true],
		[Vector3(9.5,0,2), false], [Vector3(10,0,2), false],
		[Vector3(12.8,0,2), true], [Vector3(2,2.9,2), false],
		[Vector3(-0.2,0,4), false]]
	var failed := 0
	for item: Array in checks:
		var result := roof.covered(AABB(item[0], Vector3(1,.2,1)))
		if result != item[1]:
			push_error("Unexpected shadow coverage at %s" % item[0])
			failed += 1
	light.rotation = Vector3.ZERO
	var horizontal := preload("res://scripts/level/hospital_roof_shadows.gd").new(rooms, 3.0, light)
	if horizontal.covered(AABB(Vector3(2,0,2), Vector3.ONE)):
		failed += 1
	print("ROOF COVERAGE ", checks.size() + 1, " cases, failures ", failed)
	quit(failed)
