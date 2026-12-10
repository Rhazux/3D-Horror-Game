extends Node
## Frame-time benchmark on the four addresses (autoload via override.cfg).
## Odlozene-spisy.exe --resolution 1920x1080 -- --fixed-res --data-dir=... --perf=D:/x/perf.txt
## Vsync off, no frame cap, auto resolution off: full quality, every frame measured.
const CODES := ["N113-AAA8T-A", "N213-AD4CK-A", "N313-AD885-A", "N413-AED43-A"]
var out := ""
var lines := PackedStringArray()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--perf="): out = a.substr(7)
	if out == "":
		return
	_run.call_deferred()

func _pct(v: Array, p: float) -> float:
	var s := v.duplicate()
	s.sort()
	return s[clampi(int(s.size() * p), 0, s.size() - 1)]

func _run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await get_tree().create_timer(1.0).timeout
	lines.append("GPU %s · %s · %s" % [RenderingServer.get_video_adapter_name(), DisplayServer.window_get_size(), Engine.get_version_info().string])
	for code in CODES:
		var nc: Dictionary = preload("res://scripts/cases/nc_generator.gd").from_code(code)
		if nc.is_empty() or nc.has("error"):
			lines.append("%s: invalid code" % code)
			continue
		CaseSession.pending_case = nc
		get_tree().change_scene_to_file("res://scenes/case_game.tscn")
		var game: Node
		while true:
			await get_tree().process_frame
			game = get_tree().current_scene
			if game and game.get("_ready_done"): break
		for i in 600:
			if game._intro.visible and not game._intro.get("_locked"): break
			await get_tree().process_frame
		await get_tree().create_timer(1.0).timeout
		if game._intro.visible: game._intro._take()
		await get_tree().create_timer(2.0).timeout      # shaders warm, title gone
		var pl: Node3D = game.player
		pl.set_flashlight(true)
		var rects: Array = game.level.room_rects.values()
		var cpu := []
		var gpu := []
		var frames := []
		var vp := get_viewport().get_viewport_rid()
		var t := 0.0
		var leg := 0
		var target := Vector3.ZERO
		while t < 16.0:
			await get_tree().process_frame
			var d := get_process_delta_time()
			t += d
			frames.append(d * 1000.0)
			cpu.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
			gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(vp))
			# route: turn on the spot, then walk room to room
			if t < 4.0:
				pl.rotate_y(d * 1.6)
			else:
				if leg < rects.size() and (target == Vector3.ZERO or Vector2(pl.global_position.x, pl.global_position.z).distance_to(Vector2(target.x, target.z)) < 0.6):
					var r: Rect2 = rects[leg]
					target = Vector3(r.get_center().x, pl.global_position.y, r.get_center().y)
					leg += 1
					pl.teleport(Transform3D(Basis.IDENTITY, target - Vector3(2, 0, 0)))
				var dir := (target - pl.global_position)
				dir.y = 0
				if dir.length() > 0.1:
					pl.look_at(pl.global_position + dir, Vector3.UP)
					pl.global_position += dir.normalized() * d * 1.4
		frames = frames.slice(10)
		gpu = gpu.slice(10)
		cpu = cpu.slice(10)
		var avg := 0.0
		for f in frames: avg += f
		avg /= frames.size()
		var gavg := 0.0
		for g in gpu: gavg += g
		gavg /= gpu.size()
		lines.append("%s %s: frames %d · frame avg %.2f ms (%.0f fps) p95 %.2f p99 %.2f · GPU avg %.2f p95 %.2f · CPU process p95 %.2f · draw calls %d · objects %d" % [
			code, nc.get("pav_name", ""), frames.size(), avg, 1000.0 / avg, _pct(frames, 0.95), _pct(frames, 0.99), gavg, _pct(gpu, 0.95), _pct(cpu, 0.95),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)])
		var f := FileAccess.open(out, FileAccess.WRITE)
		f.store_string("\n".join(lines))
		f.close()
	get_tree().quit()
