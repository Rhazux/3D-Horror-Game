extends Node
## GPU cost of each render feature, measured A/B/A/B at fixed camera poses so that
## thermal drift cancels out (autoload via override.cfg).
## Odlozene-spisy.exe --resolution 1920x1080 -- --fixed-res --data-dir=... --cost=D:/x/cost.txt
const CODES := ["N113-AAA8T-A", "N213-AD4CK-A", "N313-AD885-A", "N413-AED43-A"]
var ROUNDS := 3
var quick := false
var out := ""
var lines := PackedStringArray()
var game: Node
var env: Environment

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--cost="): out = a.substr(7)
		if a == "--cost-quick": quick = true
	if out == "":
		return
	_run.call_deferred()

func _save() -> void:
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string("\n".join(lines))
	f.close()

func _gpu_avg(warm: int, n: int) -> float:
	var vp := get_viewport().get_viewport_rid()
	for i in warm:
		await get_tree().process_frame
	var s := 0.0
	for i in n:
		await get_tree().process_frame
		s += RenderingServer.viewport_get_measured_render_time_gpu(vp)
	return s / n

func _positional_lights() -> Array:
	var res := []
	for n in game.find_children("*", "Light3D", true, false):
		if n is OmniLight3D or n is SpotLight3D:
			res.append(n)
	return res

func _variants() -> Array:
	var vp := get_viewport()
	var vprid := vp.get_viewport_rid()
	var lights := _positional_lights()
	var shadowed := lights.filter(func(l): return l.shadow_enabled)
	var storm: Node = game.dread.storm
	var v := []
	v.append(["sdfgi", func(on): env.sdfgi_enabled = on, 120])
	v.append(["sdfgi 4->3 cascades", func(on): env.sdfgi_cascades = 4 if on else 3, 120])
	v.append(["sdfgi rays 16->8", func(on): RenderingServer.environment_set_sdfgi_ray_count(RenderingServer.ENV_SDFGI_RAY_COUNT_16 if on else RenderingServer.ENV_SDFGI_RAY_COUNT_8), 40])
	v.append(["sdfgi update light 1->2 frames", func(on): RenderingServer.environment_set_sdfgi_frames_to_update_light(RenderingServer.ENV_SDFGI_UPDATE_LIGHT_IN_1_FRAME if on else RenderingServer.ENV_SDFGI_UPDATE_LIGHT_IN_2_FRAMES), 40])
	v.append(["ssr", func(on): env.ssr_enabled = on, 25])
	v.append(["ssr steps 72->40", func(on): env.ssr_max_steps = 72 if on else 40, 25])
	v.append(["volumetric fog", func(on):
		env.volumetric_fog_enabled = on
		env.fog_enabled = not on, 40])
	v.append(["vfog 96x48 -> 64x48", func(on): RenderingServer.environment_set_volumetric_fog_volume_size(96 if on else 64, 48), 40])
	v.append(["ssao", func(on): env.ssao_enabled = on, 25])
	v.append(["glow", func(on): env.glow_enabled = on, 25])
	v.append(["msaa 2x", func(on): vp.msaa_3d = Viewport.MSAA_2X if on else Viewport.MSAA_DISABLED, 25])
	v.append(["positional shadows (%d)" % shadowed.size(), func(on):
		for l in shadowed: l.shadow_enabled = on, 25])
	v.append(["shadow filter q3->q2", func(on): RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM if on else RenderingServer.SHADOW_QUALITY_SOFT_LOW), 25])
	v.append(["all positional lights (%d)" % lights.size(), func(on):
		for l in lights: l.visible = on, 25])
	v.append(["storm rain + glass", func(on): storm.visible = on, 25])
	v.append(["reflection probes", func(on):
		for p in game.level._probes: p.visible = on, 25])
	return v

func _run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await get_tree().create_timer(1.0).timeout
	lines.append("GPU %s · %s · %s" % [RenderingServer.get_video_adapter_name(), DisplayServer.window_get_size(), Engine.get_version_info().string])
	lines.append("delta = GPU ms saved by switching the feature off (mean of %d A/B pairs per pose, 3 poses)" % ROUNDS)
	if quick: ROUNDS = 1
	for code in (CODES.slice(0, 1) if quick else CODES):
		var nc: Dictionary = preload("res://scripts/cases/nc_generator.gd").from_code(code)
		CaseSession.pending_case = nc
		get_tree().change_scene_to_file("res://scenes/case_game.tscn")
		while true:
			await get_tree().process_frame
			game = get_tree().current_scene
			if game and game.get("_ready_done"): break
		for i in 600:
			if game._intro.visible and not game._intro.get("_locked"): break
			await get_tree().process_frame
		await get_tree().create_timer(1.0).timeout
		if game._intro.visible: game._intro._take()
		await get_tree().create_timer(2.0).timeout
		env = game.level.env
		game.dread.set_process(false)
		game.dread.storm.set_process(false)
		var pl: Node3D = game.player
		pl.set_flashlight(true)
		# poses: spawn plus the two largest rooms, each looking along the room
		var poses: Array[Transform3D] = [pl.global_transform]
		var rects: Array = game.level.room_rects.values()
		rects.sort_custom(func(a: Rect2, b: Rect2): return a.get_area() > b.get_area())
		for r: Rect2 in rects.slice(0, 2):
			var c := Vector3(r.get_center().x, pl.global_position.y, r.get_center().y)
			var along := Vector3(1, 0, 0) if r.size.x > r.size.y else Vector3(0, 0, 1)
			poses.append(Transform3D(Basis.looking_at(along), c - along * (maxf(r.size.x, r.size.y) * 0.35)))
		lines.append("")
		print("COST map ", code)
		lines.append("%s %s · draw calls %d" % [code, nc.get("pav_name", ""), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
		var base := 0.0
		var results := {}
		if quick: poses = poses.slice(0, 1)
		for pose in poses:
			pl.teleport(pose)
			await get_tree().create_timer(0.6).timeout
			base += await _gpu_avg(20, 60) / poses.size()
			for var_def in _variants():
				var name: String = var_def[0]
				var setter: Callable = var_def[1]
				var warm: int = var_def[2]
				if not results.has(name): results[name] = []
				print("COST %s pose %s" % [name, pose.origin])
				var nm := 3 if quick else 40
				var wm := 2 if quick else warm
				for r in ROUNDS:
					setter.call(false)
					var off: float = await _gpu_avg(wm, nm)
					setter.call(true)
					var on: float = await _gpu_avg(wm, nm)
					results[name].append(on - off)
		lines.append("  baseline GPU %.2f ms" % base)
		for name in results:
			var ds: Array = results[name]
			var m := 0.0
			for d in ds: m += d
			m /= ds.size()
			var sd := 0.0
			for d in ds: sd += (d - m) * (d - m)
			sd = sqrt(sd / ds.size())
			lines.append("  %-34s %+.3f ms  (±%.3f, %.0f %%)" % [name, m, sd, 100.0 * m / maxf(base, 0.001)])
		_save()
	lines.append("done")
	_save()
	get_tree().quit()
