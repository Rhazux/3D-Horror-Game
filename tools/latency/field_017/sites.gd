extends Node
## Gallery only. Staged views at the discovery room and a close-up lens.
var room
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
	for what in OS.get_cmdline_user_args():
		if not what.begins_with("N"):continue
		code=what
		await visit(vp)
		gs.reading_case=false
		get_tree().paused=false
		get_tree().unload_current_scene()
		for n in 6:await get_tree().process_frame
	gs.quit_game()

func visit(vp):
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
		var warm=Time.get_ticks_msec()+230
		while Time.get_ticks_msec()<warm:await get_tree().process_frame
	await shot("brief")
	game._intro._take()
	await get_tree().create_timer(1.3).timeout
	game.dread._rng.seed=14450001
	game.dread.storm._rng.seed=14450002
	game.dread.storm._next=18.
	game.dread._next_event=12.

	var site=game.level
	var exhibit=site.get_node("Discovery")
	var door=exhibit.get_child(0)
	var up:=Vector3.UP
	var aim:Vector3=door.global_position
	var side:Vector3=door.global_transform.basis.z
	print("DISC ",aim,side,exhibit.get_meta("count"))
	await inspect(aim+side*2.15-up*.53,aim-up*.718,"tape")
	await inspect(aim+side*.86-up*.41,aim-up*.10,"web")
	var center:Vector3=Vector3.ZERO
	var plates:Array=exhibit.find_children("Exhibit*","Node3D",false,false)
	for item in plates:center+=item.global_position
	center/=plates.size()
	var eye:Vector3=aim-side*.48-up*.545
	await inspect(eye,center+up*.36,"area")
	room=game
	if "stats" in OS.get_cmdline_user_args():await measure(6000000,"discovery")
	for plate in plates:plate.hide()
	await shot("unmarked")
	for plate in plates:plate.show()
	var last=plates.back()
	var focus:Vector3=last.global_position
	var axis:Vector3=last.global_basis.z

	await inspect(focus+axis*1.41+up*1.54,focus,"floor")
	var lens:=Camera3D.new()
	game.add_child(lens)
	lens.near=.025
	lens.fov=52
	lens.cull_mask=actor.cam.cull_mask
	lens.make_current()
	game.held_model.hide()
	game.hud.hide()
	for plate in plates:
		var record=site.evidence_nodes[plate.get_meta("record")]
		print("EXHIBIT ",plate.name," ",plate.position," subject ",record.position)
		if not record.data.has('counterfoil') and plate!=last and record.kind!="sample" and not record.data.get("supplement",false):continue
		focus=plate.global_position
		axis=plate.global_basis.z
		var point:Vector3=focus.lerp(record.global_position,.5) if focus.distance_to(record.global_position)<.5 else focus
		if record.kind=="sample":point=record.global_position
		if record.position.y>.22:
			axis=record.global_basis.z
			point=record.global_position
		await inspect(point+axis*.84+up*1.12,point,"field-"+str(record.evidence_id))
		lens.global_position=point+axis*.434+up*.422
		lens.look_at(point+up*.037)
		for j in 9:await get_tree().process_frame
		await shot("detail-"+str(record.evidence_id))
	for record in site.evidence_nodes.values():
		if not record.data.has("counterfoil"):continue
		var point:Vector3=record.global_position
		lens.global_position=point+record.global_basis.z*.21+Vector3.UP*.358
		lens.look_at(point)
		for j in 9:await get_tree().process_frame
		await shot("slip")
	var o=game.dread
	var old_pos:Vector3=actor.global_position
	print("STATIONS ",code," ",o._after_hours.size())
	if "fx" in OS.get_cmdline_user_args():
		var ok=await o._play("after_hours")
		print("FX ",code," ",ok," at ",old_pos," origin ",o._last_origin)
	print("SITE OK ",code)
func shot(tag:String):
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(out.path_join(code+"-"+tag+".jpg"),.945)
func inspect(eye:Vector3,target:Vector3,tag:String):
	var point:Vector3=eye-Vector3.UP*actor.head.position.y
	actor.teleport(Transform3D(Basis.IDENTITY,point))
	var delta:Vector3=(target-eye).normalized()
	actor.rotation.y=atan2(-delta.x,-delta.z)
	actor.head.rotation.x=asin(delta.y)
	actor.reset_physics_interpolation()
	for i in 12:await get_tree().process_frame
	await shot(tag)

func measure(started:int,kind:String) -> void:
	var viewport:=get_viewport()
	var handle:=viewport.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(handle,true)
	var buf:=PackedStringArray(["wall_ms,root_gpu_ms,root_render_cpu_ms,physics_ms,process_ms,draws,triangles,vram_bytes,tex_bytes,objects,hand_gpu_ms"])
	var last_us:=Time.get_ticks_usec()
	var begin:=last_us
	print("BEGIN_UNIX ",Time.get_unix_time_from_system())
	var actor_node=room.player
	var origin:float=actor_node.rotation.y
	while last_us-begin<started:
		actor_node.rotation.y=origin+(TAU if kind=="office" else .62)*sin((last_us-begin)*TAU/started)
		await get_tree().process_frame
		var now:=Time.get_ticks_usec()
		buf.append("%.3f,%.3f,%.3f,%.3f,%.3f,%d,%d,%d,%d,%d,0"%[(now-last_us)*.001,RenderingServer.viewport_get_measured_render_time_gpu(handle),RenderingServer.viewport_get_measured_render_time_cpu(handle),Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000,Performance.get_monitor(Performance.TIME_PROCESS)*1000,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)])
		last_us=now
	actor_node.rotation.y=origin
	print("END_UNIX ",Time.get_unix_time_from_system())
	var csv:=FileAccess.open(out.path_join("samples.csv"),FileAccess.WRITE)
	csv.store_string("\n".join(buf))
	csv.close()
	print("BENCH ",kind," ",buf.size()," ",get_viewport().get_texture().get_size())
