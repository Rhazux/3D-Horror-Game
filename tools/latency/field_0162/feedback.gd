extends Node
## Technical route recorded from walks through production colliders and interactions.
## Only movement, aim, use and normal field menus are replayed. Never reposition the player.
var gs
var game
var actor
var code: String
var out: String
var track: Array
var changes := 0
var count := 0
var rows := PackedStringArray(["draw_frame,wall_usec,frame,tick,wall_ms,root_gpu_ms,root_render_cpu_ms,physics_ms,process_ms,draws,triangles,vram_bytes,static_bytes,pipeline_total,assets,journal,tool,storm,action,metres,hand_gpu_ms,terminal_gpu_ms,x,y,z,yaw,pitch,room,objects,tex_bytes"])
var last := 0
var rendered_count := 0
var active := false
var action := "walk"
var metres := 0.
var previous := Vector3.ZERO
var last_room := ""
var last_fire := -1000

var rid: RID
var trace_gpu := RID()
var shell_gpu := RID()

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	process_physics_priority=-100
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.substr(6)
		if arg.begins_with("--solve="):code=arg.substr(8)
	go.call_deferred()

func go():
	gs=get_node("/root/GameState")
	seed(154)
	gs.calibrated=true
	gs.set_preset(2)
	gs.auto_resolution=false
	gs.vsync=false
	gs.frame_limit=0
	gs.fullscreen=false
	gs.window_resolution=Vector2i(1920,1080)
	gs.apply_settings()
	var vp=get_viewport()
	vp.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	if DisplayServer.get_name()!="headless":DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS,true)
	for j in 3:
		get_window().size=Vector2i(1920,1080)
		await get_tree().process_frame
	vp.scaling_3d_scale=1.0
	Engine.physics_ticks_per_second=60
	rid=vp.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid,true)
	var t=Time.get_ticks_msec()
	var ses=load("res://scripts/cases/case_session.gd")
	ses.pending_case=load("res://scripts/cases/nc_generator.gd").from_code(code)
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	while true:
		await get_tree().process_frame
		game=get_tree().current_scene
		if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
	print("READY ",Time.get_ticks_msec()-t," ",vp.get_visible_rect().size," scale ",vp.scaling_3d_scale," preset ",gs.preset_index())
	actor=game.player
	RenderingServer.viewport_set_measure_render_time(rid,true)
	if DisplayServer.get_name()!="headless":
		var warm=Time.get_ticks_msec()+6000
		while Time.get_ticks_msec()<warm:await get_tree().process_frame
	game._intro._take()
	await get_tree().create_timer(1.0).timeout
	game.dread._rng.seed=14450001
	game.dread.storm._rng.seed=14450002
	game.dread.storm._next=18.
	game.dread._next_event=12.
	track=JSON.parse_string(FileAccess.get_file_as_string(out.path_join("walk.json")))
	assert(track.size() == 7800)
	trace_gpu=game.held_model.view.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(trace_gpu,true)
	for tick in 12: await get_tree().physics_frame
	previous=actor.global_position
	last=Time.get_ticks_usec()

	print("SETTINGS native ",get_viewport().get_visible_rect().size," ratio ",get_viewport().scaling_3d_scale," FOV ",actor.cam.fov," vsync ",gs.vsync," cap ",gs.frame_limit," MSAA ",get_viewport().msaa_3d," fog ",game.level.env.volumetric_fog_enabled," SSR ",game.level.env.ssr_enabled," SDFGI ",game.level.env.sdfgi_enabled)
	print("CAMERA_START ",get_viewport().get_camera_3d()==actor.cam," ",get_viewport().get_camera_3d().get_path())
	print("BEGIN_UNIX ",Time.get_unix_time_from_system())
	active=true

func stop_walk():
	for a in ["move_forward","move_back","move_left","move_right","sprint"]:Input.action_release(a)

func _physics_process(_dt:float):
	if not active:return
	count+=1
	metres+=actor.global_position.distance_to(previous)
	previous=actor.global_position
	var room:String=game.level.room_name_at(previous)
	if last_room!=room:
		print("ROOM ",count," ",room)
		last_room=room
	if count > (3120 if code.begins_with("N1") else 1380):
		active=false
		stop_walk()
		finish.call_deferred()
		return
	if count==2400:game.dread._drop_prop.call_deferred()
	var row:Array=track[count-1]
	action=row[5]
	if row[6]:
		last_fire=count
		game.dread.storm.strike(1.)
	# Recorded yaw/pitch are absolute view angles, never world positions.
	actor.rotation.y=row[0]
	actor.head.rotation.x=row[1]
	set_key("move_forward",row[2])
	set_key("sprint",row[3])
	for event in row[4]:
		if event[0]=="recorder":
			var key:=InputEventKey.new()
			key.keycode=KEY_X
			key.pressed=event[1]
			get_viewport().push_input.call_deferred(key,true)
		else:
			var ev:=InputEventAction.new()
			ev.action=event[0]
			ev.pressed=event[1]
			get_viewport().push_input.call_deferred(ev,true)
			if ev.pressed:changes+=1
			if ev.pressed and ev.action in ["journal","interact"] and not game.desk.visible and not game._player_ui.visible:
				measure_open(Time.get_ticks_usec(),ev.action,count)

func set_key(id:String,down:bool)->void:
	if Input.is_action_pressed(id)==down:return
	if down:Input.action_press(id)
	else:Input.action_release(id)


var composition := PackedInt32Array([0,0,0,0,0,0])
var wrong_camera_frames := 0
var wrong_camera_terrain := 0
func _process(_dt:float):
	if not active:return
	# Observe layout only. No viewport reads, visibility changes or composition diagnostics in timed runs.
	if game.desk.visible:
		var shell = game.desk.shell
		if is_instance_valid(shell.view) and shell.is_visible_in_tree():
			composition[3]+=1
			if not shell_gpu.is_valid():
				shell_gpu=shell.view.get_viewport_rid()
				RenderingServer.viewport_set_measure_render_time(shell_gpu,true)
			var surround:Control=shell.view.get_parent()
			if surround.size.x<=0.0 or surround.size.y<=0.0:composition[4]+=1
			if shell.view.render_target_update_mode==SubViewport.UPDATE_DISABLED:composition[5]+=1
	else:
		var grip=game.held_model
		if is_instance_valid(grip) and grip.art.is_visible_in_tree():
			composition[0]+=1
			if grip.panel.size.x<=0.0 or grip.panel.size.y<=0.0:composition[1]+=1
			if grip.view.render_target_update_mode==SubViewport.UPDATE_DISABLED:composition[2]+=1
	if get_viewport().get_camera_3d() != actor.cam:
		wrong_camera_frames+=1
		if not game.desk.visible:wrong_camera_terrain+=1
	var now=Time.get_ticks_usec()
	var pipelines=0
	for k in range(Performance.PIPELINE_COMPILATIONS_CANVAS, Performance.PIPELINE_COMPILATIONS_SPECIALIZATION+1):pipelines+=int(Performance.get_monitor(k))
	var tag="storm" if game.dread.storm._busy else ("post_storm" if count-last_fire<150 else "")
	rows.append("%d,%d,%d,%d,%.3f,%.3f,%.3f,%.3f,%.3f,%d,%d,%d,%d,%d,%d,%d,%s,%s,%s,%.2f,%.3f,%.3f,%.5f,%.5f,%.5f,%.5f,%.5f,%s,%d,%d"%[Engine.get_frames_drawn(),now,rendered_count,count,(now-last)*.001,RenderingServer.viewport_get_measured_render_time_gpu(rid),RenderingServer.viewport_get_measured_render_time_cpu(rid),Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000,Performance.get_monitor(Performance.TIME_PROCESS)*1000,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED),int(Performance.get_monitor(Performance.MEMORY_STATIC)),pipelines,int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),int(game.desk.visible),game.file.held_tool,tag,action,metres,RenderingServer.viewport_get_measured_render_time_gpu(trace_gpu) if game.held_model.art.is_visible_in_tree() else 0.,RenderingServer.viewport_get_measured_render_time_gpu(shell_gpu) if shell_gpu.is_valid() and game.desk.visible and game.desk.shell.is_processing() else 0.,actor.global_position.x,actor.global_position.y,actor.global_position.z,actor.cam.global_rotation.y,actor.cam.global_rotation.x,last_room.replace(","," "),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)])
	rendered_count+=1
	last=now

func finish():
	await get_tree().physics_frame
	var fp=FileAccess.open(out.path_join("samples.csv"),FileAccess.WRITE)
	fp.store_string("\n".join(rows)+"\n")
	fp.close()
	print("LAYOUT_END ",JSON.stringify(Array(composition)))
	print("CAMERA_END ",wrong_camera_frames," ",wrong_camera_terrain)
	print("END_UNIX ",Time.get_unix_time_from_system())
	print("END ",count," rendered_count ",rendered_count," m ",metres," events ",changes," collected ",game.file.found.size())
	get_node("/root/GameState").quit_game()

# Separate pass, from queued input to a drawn page with active cursor,
# then to the end of the opening animation. Doors need not open a page.
func measure_open(start:int,which:String,tick:int) -> void:
	var first:=-1.
	while active and Time.get_ticks_usec()-start<2100000:
		await RenderingServer.frame_post_draw
		if not active or not is_instance_valid(game):return
		if game.item_transition or Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:continue
		var clock:=(Time.get_ticks_usec()-start)*.001
		if game._player_ui.visible:
			print("LATENCY ",tick," ",which," audio ",clock," ",clock)
			return
		if game.desk.visible and not game.desk.stowing:
			if first<0:first=clock
			if absf(game.desk.carrier.position.y)<.8:
				print("LATENCY ",tick," ",which," book ",first," ",clock)
				return
