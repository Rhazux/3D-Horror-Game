extends Node

var samples := PackedStringArray(["frame,section,frame_ms,process_ms,physics_ms,gpu_ms,render_cpu_ms,draw_calls,objects"])
var phase := ""
var last := 0

func _ready() -> void:
	run.call_deferred()

func frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame

func draw() -> void:
	var now := Time.get_ticks_usec()
	if not phase.is_empty() and last != 0:
		var rid := get_viewport().get_viewport_rid()
		samples.append("%d,%s,%.3f,%.3f,%.3f,%.3f,%.3f,%d,%d" % [Engine.get_frames_drawn(), phase,(now-last)/1000.0,Performance.get_monitor(Performance.TIME_PROCESS)*1000.0,Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000.0,RenderingServer.viewport_get_measured_render_time_gpu(rid),RenderingServer.viewport_get_measured_render_time_cpu(rid),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)])
	last = now

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var gs = get_node("/root/GameState")
	gs.fullscreen = false
	gs.auto_resolution = false
	gs.window_resolution = Vector2i(1920,1080)
	gs.calibrated = true
	gs.set_preset(2)
	gs.apply_settings()
	var vp := get_window()
	vp.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	vp.size = Vector2i(1920,1080)
	vp.scaling_3d_scale = 1.0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	RenderingServer.viewport_set_measure_render_time(vp.get_viewport_rid(),true)
	var game
	var actor
	var start := Vector3(0,0,2.4)
	var target := Vector3(0,0,-1.8)
	for i in 2000:
		await frames(1)
		game = get_tree().current_scene
		if "office" in args:
			if game and game.has_method("open_station") and game.player.is_inside_tree(): break
		elif game and game.has_method("_on_intro_taken") and game._ready_done and game._intro.visible and not game._intro._locked: break
	if not "office" in args:
		game._intro._take()
		await frames(75)
		var hall = game.level.public_hall
		start = hall.to_global(Vector3(0,0,hall.depth-2.5))
		target = hall.to_global(Vector3(0,0,4))
	actor = game.player
	actor.teleport(Transform3D(Basis.IDENTITY,start))
	actor.set_flashlight(not "office" in args)
	await frames(45)
	if Vector2i(vp.get_texture().get_size()) != Vector2i(1920,1080):
		push_error("Unexpected render target")
		get_tree().quit(4)
		return
	print("DISPLAY ",vp.get_texture().get_size()," scale ",vp.scaling_3d_scale," high ",gs.high_quality," GPU ",RenderingServer.get_video_adapter_name())
	RenderingServer.frame_post_draw.connect(draw)
	phase = "walk"
	var section_begin := Time.get_ticks_usec()
	var distance := 0.0
	for destination: Vector3 in [target,start,target,start]:
		var entered := Time.get_ticks_msec()
		while Time.get_ticks_msec()-entered < 12000:
			var before: Vector3 = actor.global_position
			var heading: Vector3 = destination-before
			heading.y = 0
			if heading.length()<.24: break
			var seconds := (Time.get_ticks_usec()-section_begin)/1000000.0
			var yaw := atan2(-heading.x,-heading.z)+.17*sin(seconds*1.7)
			actor.rotation.y = lerp_angle(actor.rotation.y,yaw,.20)
			actor.head.rotation.x = .055*sin(seconds*1.1)
			Input.action_press("move_forward")
			await get_tree().physics_frame
			distance += before.distance_to(actor.global_position)
		Input.action_release("move_forward")
		if Time.get_ticks_msec()-entered >= 12000:
			push_error("Walk blocked")
			get_tree().quit(6)
			return
	phase = ""
	var output := FileAccess.open(args[0].path_join("frames.csv"),FileAccess.WRITE)
	output.store_string("\n".join(samples)+"\n")
	output.close()
	print("WALK COMPLETE metres ",distance," s ",(Time.get_ticks_usec()-section_begin)/1000000.0," frames ",samples.size()-1)
	gs.quit_game()
