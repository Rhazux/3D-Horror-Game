extends SceneTree
## Static moon occlusion must be conservative at seams, windows and doorways.
const Cover = preload("res://scripts/level/hospital_roof_shadows.gd")
var failures := 0
var checks := 0

func _initialize() -> void:
	run.call_deferred()

func verify(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(label)

func run() -> void:
	var moon := DirectionalLight3D.new()
	root.add_child(moon)
	moon.rotation.x = -PI / 2.0
	var panel := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(6, .16, 8)
	var mat := StandardMaterial3D.new()
	panel.mesh = box
	panel.material_override = mat
	panel.position = Vector3(4, 5, -2)
	root.add_child(panel)
	var cover := Cover.new({}, 3, moon)
	cover.register_slab(panel)
	verify(cover.projections.size() == 1, "Opaque roof not registered")
	verify(cover.behind_slab(AABB(Vector3(3, 1, -3), Vector3.ONE)), "Furniture under a continuous roof")
	verify(not cover.behind_slab(AABB(Vector3(3, 6, -3), Vector3.ONE)), "On the roof")
	verify(not cover.behind_slab(AABB(Vector3(3, 4, -3), Vector3.ONE)), "Touches the slab")
	verify(not cover.behind_slab(AABB(Vector3(6, 1, -3), Vector3.ONE)), "Overhang at edge")
	verify(not cover.behind_slab(AABB(Vector3(2, 1, -3), Vector3(6,1,1))), "Centre under roof, corner outside")
	var skipped := Cover.new({}, 3, moon)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	skipped.register_slab(panel)
	verify(skipped.projections.is_empty(), "Glass must never cover")
	mat.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
	panel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	skipped.register_slab(panel)
	verify(skipped.projections.is_empty(), "Non-caster used as cover")
	panel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	panel.rotation.z = PI / 2.0
	skipped.register_slab(panel)
	verify(skipped.projections.is_empty(), "Grazing ray")
	moon.rotation.x = -PI/4
	panel.rotation.z = -.45
	var slope := Cover.new({}, 3, moon)
	slope.register_slab(panel)
	var foot := panel.position - moon.basis.z * 4.0
	verify(slope.behind_slab(AABB(foot-Vector3.ONE*.15,Vector3.ONE*.3)), "Sloping nave")
	verify(not slope.behind_slab(AABB(foot+Vector3.RIGHT*3.1, Vector3.ONE*.3)), "Outside nave")
	moon.rotation = Vector3.ZERO
	panel.rotation.x = PI/2.0
	panel.rotation.z = 0.0
	var wall := Cover.new({}, 3, moon)
	for side in [-1,1]:
		panel.position = Vector3(3.8*side, 2, 1)
		wall.register_slab(panel)
	verify(wall.behind_slab(AABB(Vector3(3,1,-1),Vector3.ONE)), "Opaque wall")
	verify(not wall.behind_slab(AABB(Vector3(-.25,1,-1),Vector3.ONE*.5)), "Open doorway")
	verify(not wall.behind_slab(AABB(Vector3(3,1,2),Vector3.ONE)), "Light-facing side")
	verify(not wall.behind_slab(AABB(Vector3(-3,1,-1),Vector3(6,1,1))), "Across doorway")
	check_rays(panel, moon)
	print("STATIC SHADOW COVER ", checks, " checks, failures ", failures)
	quit(failures)

func check_rays(panel: MeshInstance3D, moon: DirectionalLight3D) -> void:
	# A second implementation, independent of the shear used by the game.
	# Every corner of a rejected caster must hit the physical slab along a ray.
	var rng := RandomNumberGenerator.new()
	rng.seed = 154
	var blocked := 0
	var hits := 0
	var misses := 0
	var box := panel.mesh as BoxMesh
	for i in 4096:
		var axis := i % 3
		var size := Vector3(6, 8, 7)
		size[axis] = rng.randf_range(.06, .4)
		box.size = size
		var half_size := size * .5
		panel.rotation = Vector3(rng.randf_range(-PI, PI), rng.randf_range(-PI, PI), rng.randf_range(-PI, PI))
		panel.scale = Vector3.ONE * rng.randf_range(.75, 1.4)
		moon.rotation = Vector3(rng.randf_range(-PI, PI), rng.randf_range(-PI, PI), 0)
		var protection := Cover.new({}, 3, moon)
		protection.register_slab(panel)
		var dir := moon.global_basis.z.normalized()
		var target := Vector3(rng.randf_range(-5, 5), rng.randf_range(-5, 5), rng.randf_range(-5, 5))
		target[axis] = 0
		var span := Vector3(rng.randf_range(.02, 2), rng.randf_range(.02, 2), rng.randf_range(.02, 2))
		var centre := panel.to_global(target) - dir * rng.randf_range(-2, 14)
		var bounds := AABB(centre - span * .5, span)
		if not protection.behind_slab(bounds):
			continue
		blocked += 1
		var local_ray := panel.global_basis.inverse() * dir
		for j in 8:
			var start := panel.to_local(bounds.get_endpoint(j))
			var distance := -start[axis] / local_ray[axis]
			var p := start + local_ray * distance
			if distance <= 0 or absf(start[axis]) <= half_size[axis] or not AABB(-half_size, size).has_point(p):
				misses += 1
			else:
				hits += 1
	print("Slab trials 4096, blocked ", blocked, ", corner hits ", hits, ", misses ", misses)
	verify(blocked > 100, "Non-trivial coverage")
	verify(misses == 0, "A sheltered corner has a path to the moon")
