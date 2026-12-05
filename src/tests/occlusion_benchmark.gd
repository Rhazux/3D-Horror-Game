extends Node3D
## Srovnání stejné kamery s okluzí a bez ní. Spouštět s grafickým ovladačem.
## godot --path src res://tests/occlusion_benchmark.tscn

func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Měření potřebuje grafický ovladač.")
		get_tree().quit(2)
		return
	seed(317)
	GameState.high_quality = false
	GameState.gi = false
	GameState.reflections = false
	var level := HospitalLevel.new()
	add_child(level)
	await level.build()
	var camera := Camera3D.new()
	add_child(camera)
	camera.current = true
	var views := [
		["recepce", Vector3(5.8, 1.6, 12.7), Vector3(6.0, 1.4, -12)],
		["pokoj104", Vector3(-1.9, 1.6, 2.5), Vector3(4.5, 1.3, -2.0)],
		["chodbaB", Vector3(15.0, 1.6, 10.2), Vector3(32.0, 1.4, 10.0)],
	]
	var saved_draws := 0
	for view in views:
		camera.position = view[1]
		camera.look_at(view[2], Vector3.UP)
		var original := 0
		for enabled: bool in [false, true]:
			get_viewport().use_occlusion_culling = enabled
			for frame in 8:
				await RenderingServer.frame_post_draw
			var draws := get_viewport().get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
			var primitives := get_viewport().get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)
			print("OCCLUSION camera=%s enabled=%s draws=%d primitives=%d" % [view[0], enabled, draws, primitives])
			if enabled:
				saved_draws += original - draws
			else:
				original = draws
	if saved_draws <= 0:
		push_error("Okluze nesnížila počet vykreslovacích volání na trase.")
		get_tree().quit(1)
		return
	get_tree().quit()
