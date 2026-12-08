class_name Benchmark
extends RefCounted
## Opakovatelné měření výkonu ve hře (release export).
##   Odlozene-spisy.exe -- --benchmark                 (příběhová nemocnice)
##   Odlozene-spisy.exe -- --case-code=S33-AAAAZ-A --benchmark
## Hráč postupně stojí na pevných místech a za 6 s se otočí dokola. Zapisuje se délka
## snímku, čas CPU (skripty + fyzika), čas GPU, vykreslovací volání a primitiva.
## Výsledek: user://benchmark_<název>.txt (+ .csv se všemi snímky).


class BufferProbe extends CompositorEffect:
	var captured := false
	var dimensions := ""

	func _render_callback(_kind: int, data: RenderData) -> void:
		if captured: return
		var buffers := data.get_render_scene_buffers() as RenderSceneBuffersRD
		if buffers:
			captured = true
			var report := "3D internal %s, 3D target %s, scaling mode %d" % [buffers.get_internal_size(), buffers.get_target_size(), buffers.get_scaling_3d_mode()]
			set_deferred("dimensions", report)

static func run(tree: SceneTree, player: Node3D, stops: Array, label: String, extra := "") -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var vp := tree.root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	await tree.create_timer(3.0).timeout
	var rows := []
	var csv := PackedStringArray(["misto;ms_snimek;ms_cpu_skripty;ms_fyzika;ms_gpu;draw_calls;primitiva;objekty"])
	for s: Array in stops:
		player.global_position = s[1]
		var t := 0.0
		var start: float = player.rotation.y
		while t < 6.0:
			await tree.process_frame
			var d := tree.root.get_process_delta_time()
			t += d
			player.rotation.y = start + TAU * t / 6.0
			var gpu := RenderingServer.viewport_get_measured_render_time_gpu(vp)
			var r := {"place": s[0], "ms": d * 1000.0, "cpu": Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
				"phys": Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, "gpu": gpu,
				"dc": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
				"prim": Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
				"obj": Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)}
			rows.append(r)
			csv.append("%s;%.2f;%.2f;%.2f;%.2f;%d;%d;%d" % [r["place"], r["ms"], r["cpu"], r["phys"], r["gpu"], r["dc"], r["prim"], r["obj"]])
	var ms := rows.map(func(r: Dictionary) -> float: return r["ms"])
	ms.sort()
	var n := ms.size()
	var worst: Dictionary = rows[0]
	var per := {}
	for r: Dictionary in rows:
		if r["ms"] > worst["ms"]:
			worst = r
		var p: Dictionary = per.get(r["place"], {"n": 0, "ms": 0.0, "gpu": 0.0, "cpu": 0.0, "dc": 0.0, "prim": 0.0})
		p["n"] += 1
		p["ms"] += r["ms"]
		p["gpu"] += r["gpu"]
		p["cpu"] += r["cpu"]
		p["dc"] += r["dc"]
		p["prim"] += r["prim"]
		per[r["place"]] = p
	var size := tree.root.get_visible_rect().size
	var pixels := DisplayServer.window_get_size()
	var render_size := tree.root.get_texture().get_size()
	var txt := "Benchmark %s – %s %s\n" % [label, Time.get_datetime_string_from_system(), extra]
	txt += "okno %dx%d, renderer %s, GPU %s\n" % [size.x, size.y, RenderingServer.get_current_rendering_method(), RenderingServer.get_video_adapter_name()]
	txt += "Godot window %dx%d px, root viewport texture %dx%d px, 3D scale %.2f, MSAA %d, FPS cap %d\n" % [pixels.x, pixels.y, render_size.x, render_size.y, tree.root.scaling_3d_scale, tree.root.msaa_3d, Engine.max_fps]
	txt += "vysoká kvalita %s, GI %s, odrazy %s, prach %s\n" % [GameState.high_quality, GameState.gi, GameState.reflections, GameState.dust]
	txt += "snímků %d | medián %.2f ms | p95 %.2f ms | p99 %.2f ms | nad 33,3 ms: %d | nejhorší %.2f ms (%s) | průměr FPS %.1f\n" % [
		n, ms[n / 2], ms[int(n * 0.95)], ms[int(n * 0.99)], ms.filter(func(x: float) -> bool: return x > 33.3).size(),
		worst["ms"], worst["place"], 1000.0 * n / ms.reduce(func(a: float, b: float) -> float: return a + b, 0.0)]
	txt += "místo; ms snímek; ms GPU; ms skripty; draw calls; primitiva\n"
	for k: String in per:
		var p: Dictionary = per[k]
		var c := float(p["n"])
		txt += "%s; %.2f; %.2f; %.2f; %d; %d\n" % [k, p["ms"] / c, p["gpu"] / c, p["cpu"] / c, p["dc"] / c, p["prim"] / c]
	var f := FileAccess.open(DataDir.p("benchmark_%s.txt" % label), FileAccess.WRITE)
	f.store_string(txt)
	var f2 := FileAccess.open(DataDir.p("benchmark_%s.csv" % label), FileAccess.WRITE)
	f2.store_string("\n".join(csv))
	f2.close()
	f.close()
	print(txt)
	GameState.quit_game()


## Realistická procházka: hráč jde rychlostí chůze místnost po místnosti přes dveře, v každé se
## rozhlédne, nakonec otevře deník na všech záložkách. Zapisuje každý zásek (snímek > 25 ms)
## s místem a činností, protože právě záseky hráč vnímá jako „sekání“, ne průměrné FPS.
static var moments: Array = []   # [název, první snímek ms, nejhorší z 12 snímků ms]


static func walk(tree: SceneTree, player: Node3D, route: Array, label: String, extra := "", journal: Callable = Callable(), passes := 1) -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	player.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var probe := BufferProbe.new()
	probe.effect_callback_type = CompositorEffect.EFFECT_CALLBACK_TYPE_POST_OPAQUE
	var comp := Compositor.new()
	comp.compositor_effects = [probe]
	player.get_viewport().get_camera_3d().compositor = comp
	var vp := tree.root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	var rows := []
	var spikes := PackedStringArray()
	var t0 := Time.get_ticks_msec()
	var rec := func(place: String, what: String) -> void:
		var d := tree.root.get_process_delta_time() * 1000.0
		rows.append(d)
		if d > 25.0:
			spikes.append("%6.1f s  %6.1f ms  %s – %s (gpu %.1f ms, objekty %d)" % [(Time.get_ticks_msec() - t0) / 1000.0, d, place, what,
				RenderingServer.viewport_get_measured_render_time_gpu(vp), Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)])
	# první 3 s po načtení zvlášť (sestavení shaderů, SDFGI) – i ty hráč vidí
	var t := 0.0
	while t < 3.0:
		await tree.process_frame
		t += tree.root.get_process_delta_time()
		rec.call("start", "po načtení")
	var load_frames := rows.size()
	var pass_ranges := []
	for pi in passes:
		var p0 := rows.size()
		player.global_position = route[0][1]
		for i in range(route.size() - 1):
			var a: Vector3 = route[i][1]
			var b: Vector3 = route[i + 1][1]
			var place: String = route[i + 1][0]
			var dist := a.distance_to(b)
			var yaw := atan2(-(b.x - a.x), -(b.z - a.z))
			var s := 0.0
			while s < dist:
				await tree.process_frame
				var d := tree.root.get_process_delta_time()
				s += d * 3.2
				player.global_position = a.lerp(b, minf(s / dist, 1.0))
				player.rotation.y = lerp_angle(player.rotation.y, yaw, minf(d * 8.0, 1.0))
				rec.call("%d. průchod · %s" % [pi + 1, place], "chůze")
			if route[i + 1].size() > 2:   # střed místnosti: rozhlédnout se
				var st: float = player.rotation.y
				var u := 0.0
				while u < 3.0:
					await tree.process_frame
					u += tree.root.get_process_delta_time()
					player.rotation.y = st + TAU * u / 3.0
					rec.call("%d. průchod · %s" % [pi + 1, place], "rozhlížení")
		pass_ranges.append([p0, rows.size()])
	var walk_frames := rows.size()
	if journal.is_valid():
		await journal.call(rec)
	var ms := rows.slice(load_frames, walk_frames)
	ms.sort()
	var n := ms.size()
	var total := 0.0
	for x: float in ms:
		total += x
	var size := tree.root.get_visible_rect().size
	var pixels := DisplayServer.window_get_size()
	var render_size := tree.root.get_texture().get_size()
	var txt := "Procházka %s – %s %s\n" % [label, Time.get_datetime_string_from_system(), extra]
	txt += "okno %dx%d, renderer %s, GPU %s\n" % [size.x, size.y, RenderingServer.get_current_rendering_method(), RenderingServer.get_video_adapter_name()]
	txt += "Godot window %dx%d px, root viewport texture %dx%d px, 3D scale %.2f, MSAA %d, FPS cap %d\n" % [pixels.x, pixels.y, render_size.x, render_size.y, tree.root.scaling_3d_scale, tree.root.msaa_3d, Engine.max_fps]
	txt += "%s, logical viewport %s, canvas stretch mode %d\n" % [probe.dimensions, tree.root.get_visible_rect().size, tree.root.content_scale_mode]
	txt += "vysoká kvalita %s, GI %s, odrazy %s, prach %s\n" % [GameState.high_quality, GameState.gi, GameState.reflections, GameState.dust]
	txt += "chůze: snímků %d | medián %.2f ms | p95 %.2f | p99 %.2f | p99.9 %.2f | nad 25 ms: %d | nad 50 ms: %d | max %.1f | průměr FPS %.1f\n" % [
		n, ms[n / 2], ms[int(n * 0.95)], ms[int(n * 0.99)], ms[mini(n - 1, int(n * 0.999))],
		ms.filter(func(x: float) -> bool: return x > 25.0).size(), ms.filter(func(x: float) -> bool: return x > 50.0).size(),
		ms[n - 1], 1000.0 * n / total]
	for percentile: float in [0.01, 0.001]:
		var count := maxi(1, ceili(n * percentile))
		var tail_ms := 0.0
		for i in range(n - count, n):
			tail_ms += float(ms[i])
		txt += "slowest %.1f%% mean: %.1f FPS (%d frames)\n" % [100.0 * percentile, 1000.0 * count / tail_ms, count]
	txt += "Godot static memory: %.1f MiB, rendering video memory: %.1f MiB (end of route)\n" % [
		OS.get_static_memory_usage() / 1048576.0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0]
	if passes > 1:
		for pi in pass_ranges.size():
			var pm: Array = rows.slice(pass_ranges[pi][0], pass_ranges[pi][1])
			pm.sort()
			var pn := pm.size()
			txt += "  %d. průchod%s: snímků %d | medián %.2f | p95 %.2f | p99 %.2f | max %.1f ms\n" % [pi + 1, " (první po spuštění)" if pi == 0 else " (zahřátý)", pn,
				pm[pn / 2], pm[int(pn * 0.95)], pm[int(pn * 0.99)], pm[pn - 1]]
	if not moments.is_empty():
		txt += "okamžiky rozhraní (první snímek / nejhorší z 12 snímků):\n"
		for m: Array in moments:
			txt += "  %-34s %6.1f ms / %6.1f ms\n" % [m[0], m[1], m[2]]
	txt += "záseky (> 25 ms):\n" + "\n".join(spikes) + "\n"
	var f := FileAccess.open(DataDir.p("benchmark_%s.txt" % label), FileAccess.WRITE)
	f.store_string(txt)
	f.close()
	print(txt)
	var camera := player.get_viewport().get_camera_3d()
	if camera: camera.compositor = null
	if DisplayServer.get_name() != "headless": await RenderingServer.frame_post_draw
	GameState.quit_game()
