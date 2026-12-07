extends SceneTree

class BufferProbe extends CompositorEffect:
	var done := false
	func _render_callback(_kind: int, data: RenderData) -> void:
		if done: return
		var b := data.get_render_scene_buffers() as RenderSceneBuffersRD
		if b:
			print("BUFFERS ", b.get_internal_size(), " -> ", b.get_target_size(), " scaling mode ", b.get_scaling_3d_mode())
			done = true

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game_state = root.get_node("GameState")
	game_state.calibrated = true
	if "--large" in OS.get_cmdline_user_args(): game_state.text_large = true
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var session = load("res://scripts/cases/case_session.gd")
	var g = load("res://scripts/cases/nc_generator.gd")
	session.pending_case = g.from_code("N242-AAAA4-A")
	var game = load("res://scenes/case_game.tscn").instantiate()
	root.add_child(game)
	while not game._ready_done or not game._intro or not game._intro.visible: await process_frame
	while game._intro._locked: await process_frame
	game._intro._take()
	assert(not paused and not game._intro.visible)
	var fx := BufferProbe.new()
	fx.effect_callback_type = CompositorEffect.EFFECT_CALLBACK_TYPE_POST_OPAQUE
	var comp := Compositor.new()
	comp.compositor_effects = [fx]
	game.player.cam.compositor = comp
	if "--native" in OS.get_cmdline_user_args():
		root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
		root.scaling_3d_scale = 1.0
	for k in 45: await process_frame
	print("DISPLAY ", root.size," logical ",root.get_visible_rect().size," texture ",root.get_texture().get_size()," scale ",root.scaling_3d_scale," canvas ",root.content_scale_mode," dpi ",DisplayServer.screen_get_dpi()," hwnd ",DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE)," ms to ready ",game._t_ready-game._t_scene)
	var d = game.desk
	var f = game.file
	var timed: bool = "profile_redraw" in d
	if timed: d.profile_redraw = true
	for e: Dictionary in f.c.evidence:
		if e.kind not in ["terminal","phone","intro"]: f.collect(e.id,e.room,0)
	var traces: Array = f.found_evidence().filter(func(x: Dictionary) -> bool: return x.kind in ["sample","print"])
	for j in 4:
		for kind in ["People","Document","Lab"]:
			d.open_desk("journal","")
			d._tab = "spis"
			d._redraw()
			for k in 10: await process_frame
			var start := Time.get_ticks_usec()
			match kind:
				"People":
					d._tab = "podezreli"
					d._redraw()
				"Document": d.open_desk("journal","soupis")
				"Lab":
					d.open_desk("terminal")
					d._tab = "lab"
					d._trace = traces[0].id
					if j == 0:
						for id: String in f.references(f.trace_kind(d._trace)):
							f.lab_compare_ref(d._trace,id)
					d._redraw()
			var built := Time.get_ticks_usec()
			await RenderingServer.frame_pre_draw
			var prepared := Time.get_ticks_usec()
			await RenderingServer.frame_post_draw
			var drawn := Time.get_ticks_usec()
			await process_frame
			print("UI ",JSON.stringify({"phases":d.redraw_times.duplicate() if timed else {}, "layout_and_idle":(prepared-built)/1000.0, "render_submit":(drawn-prepared)/1000.0, "page":kind,"repeat":j,"build":(built-start)/1000.0,"to_draw":(drawn-start)/1000.0,"frame":root.get_process_delta_time()*1000.0}))
			d.close_desk()
	game.queue_free()
	for k in 8: await process_frame
	quit()
