extends Node
## External QA autoload. Use only with --out and a fresh --data-dir.
const CODES = ["N113-AAA8T-A","N213-AD4CK-A","N313-AD885-A","N413-AED43-A"]
var out := ""
var lines := PackedStringArray(["code,phase,frame_ms,process_ms,render_gpu_ms,draws,triangles,static_bytes,vram_bytes,x,z"])
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out=a.substr(6)
	if not out.is_empty(): run.call_deferred()

func run() -> void:
	await get_tree().create_timer(.6).timeout
	var gs=get_node("/root/GameState")
	gs.calibrated=true
	gs.set_preset(2)
	gs.auto_resolution=false
	gs.vsync=false
	gs.frame_limit=0
	gs.fullscreen=false
	gs.window_resolution=Vector2i(1920,1080)
	gs.apply_settings()
	get_window().content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS,true)
	await get_tree().process_frame
	get_window().size=Vector2i(1920,1080)
	await get_tree().process_frame
	get_window().position=Vector2i(0,0)
	await get_tree().create_timer(.3).timeout
	get_window().size=Vector2i(1920,1080)
	var vp:=get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp,true)
	get_viewport().scaling_3d_scale=1.0
	print("BENCH ",RenderingServer.get_video_adapter_name()," ",Engine.get_version_info().string," ",OS.get_processor_name())
	for code in CODES:
		var begin:=Time.get_ticks_usec()
		var session=load("res://scripts/cases/case_session.gd")
		session.pending_case=load("res://scripts/cases/nc_generator.gd").from_code(code)
		get_tree().change_scene_to_file("res://scenes/case_game.tscn")
		var game: Node
		while true:
			await get_tree().process_frame
			game=get_tree().current_scene
			if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked: break
		print("LOADED ",code," ",(Time.get_ticks_usec()-begin)/1000.0," ms ",get_viewport().get_texture().get_size()," scale ",get_viewport().scaling_3d_scale," High ",gs.preset_index())
		if get_viewport().get_texture().get_size()!=Vector2(1920,1080):
			print("BAD VIEWPORT ",get_window().size)
			get_tree().quit(9)
			return
		if game._intro.visible: game._intro._take()
		await get_tree().create_timer(1.3).timeout
		var pl:Node3D=game.player
		pl.set_flashlight(true)
		var prev:=Time.get_ticks_usec()
		var start:=prev
		var phase:=""
		var opened:=false
		var initial:=pl.rotation.y
		var travelled:=0.0
		var pos:=pl.position
		while true:
			await get_tree().process_frame
			var now:=Time.get_ticks_usec()
			var t:=(now-start)*.000001
			if t>=13:break
			var section:="forward" if t<2 else ("scan" if t<6 else ("back" if t<8 else ("terminal" if t<10 else "return")))
			if section!=phase:
				Input.action_release("move_forward")
				Input.action_release("move_back")
				if section=="forward":Input.action_press("move_forward")
				if section=="back":Input.action_press("move_back")
				if section in ["terminal","return"]:
					var ev:=InputEventAction.new()
					ev.action="journal" if section=="terminal" else "ui_cancel"
					ev.pressed=true
					get_tree().root.push_input(ev,true)
					var up:=ev.duplicate()
					up.pressed=false
					get_tree().root.push_input(up,true)
				phase=section
			if phase=="scan":pl.rotation.y=initial+TAU*(t-2.0)/4.0
			if phase=="back":pl.rotation.y=initial
			if phase=="return":pl.rotation.y=initial+sin((t-10)*1.7)*1.2
			travelled+=pos.distance_to(pl.position)
			pos=pl.position
			lines.append("%s,%s,%.3f,%.3f,%.3f,%d,%d,%d,%d,%.3f,%.3f" % [code,phase,(now-prev)*.001,Performance.get_monitor(Performance.TIME_PROCESS)*1000,RenderingServer.viewport_get_measured_render_time_gpu(vp),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),OS.get_static_memory_usage(),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED),pos.x,pos.z])
			if game.desk.visible: opened=true
			prev=now
		print("ROUTE ",code," walked ",travelled, " m; opened ",opened," closed ",not game.desk.visible," scale ",get_viewport().scaling_3d_scale)
		var f:=FileAccess.open(out.path_join("frames.csv"),FileAccess.WRITE)
		f.store_string("\n".join(lines)+"\n")
		f.close()
	print("BENCH DONE")
	gs.quit_game()
