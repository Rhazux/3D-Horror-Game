class_name Benchmark
extends RefCounted
## Opakovatelné měření výkonu ve hře (release export).
##   Posledni-sluzba.exe -- --benchmark                 (příběhová nemocnice)
##   Posledni-sluzba.exe -- --case-code=S33-AAAAZ-A --benchmark
## Hráč postupně stojí na pevných místech a za 6 s se otočí dokola. Zapisuje se délka
## snímku, čas CPU (skripty + fyzika), čas GPU, vykreslovací volání a primitiva.
## Výsledek: user://benchmark_<název>.txt (+ .csv se všemi snímky).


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
	var txt := "Benchmark %s – %s %s\n" % [label, Time.get_datetime_string_from_system(), extra]
	txt += "okno %dx%d, renderer %s, GPU %s\n" % [size.x, size.y, RenderingServer.get_current_rendering_method(), RenderingServer.get_video_adapter_name()]
	txt += "vysoká kvalita %s, GI %s, odrazy %s, prach %s\n" % [GameState.high_quality, GameState.gi, GameState.reflections, GameState.dust]
	txt += "snímků %d | medián %.2f ms | p95 %.2f ms | p99 %.2f ms | nad 33,3 ms: %d | nejhorší %.2f ms (%s) | průměr FPS %.1f\n" % [
		n, ms[n / 2], ms[int(n * 0.95)], ms[int(n * 0.99)], ms.filter(func(x: float) -> bool: return x > 33.3).size(),
		worst["ms"], worst["place"], 1000.0 * n / ms.reduce(func(a: float, b: float) -> float: return a + b, 0.0)]
	txt += "místo; ms snímek; ms GPU; ms skripty; draw calls; primitiva\n"
	for k: String in per:
		var p: Dictionary = per[k]
		var c := float(p["n"])
		txt += "%s; %.2f; %.2f; %.2f; %d; %d\n" % [k, p["ms"] / c, p["gpu"] / c, p["cpu"] / c, p["dc"] / c, p["prim"] / c]
	var f := FileAccess.open("user://benchmark_%s.txt" % label, FileAccess.WRITE)
	f.store_string(txt)
	var f2 := FileAccess.open("user://benchmark_%s.csv" % label, FileAccess.WRITE)
	f2.store_string("\n".join(csv))
	print(txt)
	tree.quit()
