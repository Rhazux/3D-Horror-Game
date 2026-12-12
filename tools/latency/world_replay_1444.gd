extends Node
## External input replay only. No navigation, coordinates or solution lookup.
var game
var actor
var tape:Array
var i:=-1
var out:=""
var code:=""
var phase:=""
var last:=0
var start:=0
var sample:=PackedStringArray(["tick,phase,frame_ms,process_ms,gpu_ms,draws,triangles,vram,metres"])
var route_trace := false
var route_samples := PackedStringArray(["tick,position_x,position_y,position_z,yaw_deg,room"])
var frametimes_only := false
var frame_ticks := PackedInt32Array()
var frame_intervals := PackedInt32Array()
var frame_count := 0
var vp:RID
var old:Vector3
var metres:=0.0
var held:=""
var turn_left:=0
var around:=false
var previous_room:=""
var eyes:=0.0
var neck:=0.0
var live:=false
var seen:=0
var close_after:=0
var film:=false
var actions:=["move_forward","move_back","move_left","move_right"]

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	process_physics_priority=-100
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):out=a.substr(6)
		if a.begins_with("--solve="):code=a.substr(8)
		if a=="--route-trace":route_trace=true
		if a=="--film":film=true
		if a=="--frametimes-only":frametimes_only=true
	if out!="" and code!="":run.call_deferred()

func run():
	tape=JSON.parse_string(FileAccess.get_file_as_string(out.path_join("input.json")))
	var gs=get_node("/root/GameState")
	gs.calibrated=true
	gs.set_preset(2)
	gs.auto_resolution=false
	gs.vsync=false
	gs.frame_limit=0
	gs.fullscreen=false
	var size:=Vector2i(1600,900) if film else Vector2i(1920,1080)
	gs.window_resolution=size
	gs.apply_settings()
	get_window().content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS,true)
	await get_tree().process_frame
	get_window().size=size
	await get_tree().process_frame
	get_window().position=Vector2i.ZERO
	await get_tree().create_timer(.45).timeout
	get_window().size=size
	vp=get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp,not frametimes_only)
	get_viewport().scaling_3d_scale=1.0
	Engine.physics_ticks_per_second=144
	var t:=Time.get_ticks_usec()
	var session=load("res://scripts/cases/case_session.gd")
	session.pending_case=load("res://scripts/cases/nc_generator.gd").from_code(code)
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	while true:
		await get_tree().process_frame
		game=get_tree().current_scene
		if is_instance_valid(game) and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
	print("READY ",code," ",(Time.get_ticks_usec()-t)*.001," ",get_viewport().get_texture().get_size()," scale ",get_viewport().scaling_3d_scale," preset ",gs.preset_index())
	if "--warm-gpu" in OS.get_cmdline_user_args():
		await _warm_gpu()
	game._intro._take()
	await get_tree().create_timer(1.1).timeout
	actor=game.player
	Engine.physics_ticks_per_second=144
	old=actor.global_position
	eyes=actor.rotation.y
	neck=actor.head.rotation.x
	game.desk.visibility_changed.connect(desk_event)
	if frametimes_only:
		# Reserve space outside the timed interval. Avoid renderer queries and CSV formatting during play.
		frame_ticks.resize(tape.size() * 4)
		frame_intervals.resize(frame_ticks.size())
		game.dread._rng.seed = 14450001
		game.dread.storm._rng.seed = 14450002
	if "--controlled-weather" in OS.get_cmdline_user_args():
		game.dread._rng.seed = 14450001
		game.dread.storm._rng.seed = 14450002
		game.dread.storm._next = 18.0
		game.dread._next_event = 12.0
	print("START ",Time.get_ticks_msec()," ",game.file.found.size())
	last=Time.get_ticks_usec()
	start=last
	print("RATE ",Engine.physics_ticks_per_second)
	live=true

func desk_event():
	if game.desk.visible:seen+=1
	print("DESK ",i," ",game.desk.visible," ",game.file.found.size())

func send(a:String,press:bool):
	var e:=InputEventAction.new()
	e.action=a
	e.pressed=press
	get_tree().root.push_input(e,true)

func _physics_process(_dt:float):
	if not live:return
	if held!="":send(held,false);held=""
	i+=1
	if i>=tape.size():
		live=false
		for a in actions:Input.action_release(a)
		end.call_deferred()
		return
	var row:Array=tape[i]
	if i==10:game._equip("print")
	if i==155:
		around=true
		turn_left=65
	if i==166 or i==198:actor.rotation.y+=PI
	if turn_left>0:turn_left-=1
	if around and turn_left==0:around=false
	var room:String=game.level.room_name_at(actor.global_position)

	if room!=previous_room:print("ENTER ",i," ",room);previous_room=room
	phase="rapid_turn" if around else row[4]
	if "--qa-grips" in OS.get_cmdline_user_args():
		phase=["lift_tape","tweezers","print","sample"][i/576%4]
		if i%576==0:game._equip(phase)
	var yaw:=float(row[0])
	var pitch:=float(row[1])
	# Rotate continuously while retaining the recorded movement vector in world space.
	var delta:=angle_difference(eyes,yaw)
	eyes+=clampf(delta,-.039,.039)
	neck=move_toward(neck,pitch,.022)
	if row[3]=="interact" or (i+5<tape.size() and tape[i+5][3]=="interact"):eyes=yaw;neck=pitch
	actor.rotation.y=eyes+(PI if i>=166 and i<198 else 0.)
	actor.head.rotation.x=neck
	if route_trace and (i % 36 == 0 or i in [155,166,198,219]):
		route_samples.append("%d,%.3f,%.3f,%.3f,%.1f,%s" % [i,actor.global_position.x,actor.global_position.y,actor.global_position.z,rad_to_deg(actor.rotation.y),room])
	for a in actions:Input.action_release(a)
	if row[2]>0:
		var df:=yaw-eyes
		Input.action_press("move_forward" if cos(df)>0 else "move_back",absf(cos(df)))
		Input.action_press("move_left" if sin(df)>0 else "move_right",absf(sin(df)))
	metres+=actor.global_position.distance_to(old)
	old=actor.global_position
	if row[3]!="":
		held=row[3]
		if held=="ui_cancel" and not (game.desk.visible or game._player_ui.visible):held="";return
		if held=="interact":print("INPUT ",i," ",actor._focus.get_class() if is_instance_valid(actor._focus) else "-"," ",metres)
		send(held,true)
	if i==280 or i==tape.size()-850:game.dread.storm.strike(1.0)
	if i==tape.size()-1290:game.dread._drop_prop()

func _process(_delta:float):
	if not live:return
	var now:=Time.get_ticks_usec()
	if frametimes_only:
		if frame_count == frame_ticks.size():
			frame_ticks.resize(frame_ticks.size() * 2)
			frame_intervals.resize(frame_ticks.size())
		frame_ticks[frame_count] = i
		frame_intervals[frame_count] = now-last
		frame_count += 1
		last = now
		return
	sample.append("%d,%s,%.3f,%.3f,%.3f,%d,%d,%d,%.3f"%[i,phase,(now-last)*.001,Performance.get_monitor(Performance.TIME_PROCESS)*1000,RenderingServer.viewport_get_measured_render_time_gpu(vp),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED),metres])
	last=now

func end():
	if route_trace:
		var route_file := FileAccess.open(out.path_join("route.csv"),FileAccess.WRITE)
		route_file.store_string("\n".join(route_samples)+"\n")
		route_file.close()
	var cells=game.level.get_node_or_null("DetailCells")
	if cells:print("STREAM END ",cells.created,"/",cells.total," max us ",cells.max_us)
	var f:=FileAccess.open(out.path_join("samples.csv"),FileAccess.WRITE)
	if frametimes_only:
		f.store_line("tick,frame_us")
		for index in frame_count:
			f.store_csv_line(PackedStringArray([str(frame_ticks[index]), str(frame_intervals[index])]))
	else:
		f.store_string("\n".join(sample)+"\n")
	f.close()
	print("FINISH ",code," ",i," ",metres," m, panels ",seen," found ",game.file.found.size()," pause ",game.pause.is_open," time ",(Time.get_ticks_usec()-start)*.001)
	get_node("/root/GameState").quit_game()


func _warm_gpu() -> void:
	# Equal sustained load before either version is timed; the case remains paused.
	var old_pause := get_tree().paused
	get_tree().paused = true
	var warm_cam := Camera3D.new()
	game.add_child(warm_cam)
	warm_cam.fov = game.player.cam.fov
	var original: Transform3D = game.player.cam.global_transform
	warm_cam.global_transform = original
	warm_cam.make_current()
	var deadline := Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < deadline:
		var phase_seconds := Time.get_ticks_msec() * 0.001
		warm_cam.global_transform = original
		warm_cam.rotate_object_local(Vector3.UP, sin(phase_seconds) * 0.45)
		await get_tree().process_frame
	game.player.cam.make_current()
	warm_cam.queue_free()
	get_tree().paused = old_pause
