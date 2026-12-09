extends "res://scripts/dev/verify_hospital_route.gd"

var started:=Time.get_ticks_usec()
var last:=0
var walk_samples:Array[float]=[]
var walking:=false
var full_samples:Array[float]=[]
var phase := "office"
var csv := PackedStringArray(["frame,section,frame_ms,process_ms,physics_ms,gpu_ms,render_cpu_ms,draw_calls,objects"])
var csv_path := ""
func on_draw():
	var now:=Time.get_ticks_usec()
	if last:
		full_samples.append((now-last)/1000.0)
		if walking:walk_samples.append((now-last)/1000.0)
		var rid := get_viewport().get_viewport_rid()
		csv.append("%d,%s,%.3f,%.3f,%.3f,%.3f,%.3f,%d,%d" % [Engine.get_frames_drawn(),phase,(now-last)/1000.0,Performance.get_monitor(Performance.TIME_PROCESS)*1000.0,Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000.0,RenderingServer.viewport_get_measured_render_time_gpu(rid),RenderingServer.viewport_get_measured_render_time_cpu(rid),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)])
	last=now
func summary(arr:Array[float])->Array:
	arr.sort()
	var result:=[]
	for p in [.5,.95,.99,1.0]:
		result.append(arr[clampi(ceili(arr.size()*p)-1,0,arr.size()-1)])
	return result
func moment(tag:String,fn:Callable):
	var prev:=phase
	phase=tag
	var t:=Time.get_ticks_usec()
	fn.call()
	var returned:=Time.get_ticks_usec()
	await RenderingServer.frame_post_draw
	phase=prev
	print("MOMENT ",tag," ",(returned-t)/1000.0," ",(Time.get_ticks_usec()-t)/1000.0)
func run():
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--frames="):film_dir=a.trim_prefix("--frames=")
		if a.begins_with("--csv="):csv_path=a.trim_prefix("--csv=")
		if a.begins_with("--capture="):output_dir=a.trim_prefix("--capture=")
	var gs=get_tree().root.get_node("GameState")
	gs.calibrated=true
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(),true)
	RenderingServer.frame_post_draw.connect(on_draw)
	if not film_dir.is_empty():
		RenderingServer.frame_post_draw.connect(save_frame)
	for i in 1200:
		await get_tree().process_frame
		if get_tree().current_scene and get_tree().current_scene.get("player") and get_tree().current_scene.player.is_inside_tree():break
	print("CONTROL_MS ",Time.get_ticks_msec()," since executable startup")
	await frames(24)
	var vp:=get_tree().root
	var target:=gs.window_resolution as Vector2i
	vp.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	vp.content_scale_factor=1.0
	vp.size=target
	await frames(8)
	for adjust in 4:
		var texture:=Vector2(vp.get_texture().get_size())
		if Vector2i(texture)==target:break
		vp.size=Vector2i((Vector2(vp.size)*Vector2(target)/texture).round())
		await frames(8)
	if Vector2i(vp.get_texture().get_size())!=target:fail("Render resolution "+str(vp.get_texture().get_size())+" wanted "+str(target));return
	print("DISPLAY ",get_viewport().get_texture().get_size()," scale ",get_viewport().scaling_3d_scale," preset ",gs.high_quality," ",gs.gi," ",gs.reflections," ",gs.multisample," GPU ",RenderingServer.get_video_adapter_name())
	recording = not film_dir.is_empty()
	await frames(36)
	await shot("office")
	var event_board:=InputEventAction.new()
	event_board.action="planning_board"
	event_board.pressed=true
	var office=get_tree().current_scene
	var pressed_at := Time.get_ticks_usec()
	await moment("board",func():get_tree().root.push_input(event_board,true))
	if office.get("travel") is Tween and office.travel.is_running():
		await office.travel.finished
	await RenderingServer.frame_post_draw
	print("BOARD_READY_MS ",(Time.get_ticks_usec()-pressed_at)/1000.0)
	await frames(3)
	event_board.pressed=false
	get_tree().root.push_input(event_board,true)
	office.close_page()
	await frames(6)
	await moment("board-repeat",func():office.open_station("board"))
	office.close_page()
	await moment("kit",func():office.open_station("kit"))
	office.close_page()
	await frames(5)
	await moment("kit-repeat",func():office.open_station("kit"))
	office.close_page()
	await frames(5)
	await moment("book",func():office.open_station("practice"))
	office.close_page()
	await frames(5)
	await moment("book-repeat",func():office.open_station("practice"))
	office.close_page()
	office.open_station("board")
	var board=get_tree().current_scene.page
	if not board:fail("Planning board unavailable");return
	if not await choose(board,TranslationServer.translate("pavilion.prijem.name")):fail("Hospital unavailable");return
	await frames(24)
	await shot("board")
	await frames(30)
	if not board.has_method("pick_diff") and not await choose(board,TranslationServer.translate("select.next")):fail("Difficulty unavailable");return
	await frames(16)
	seed(108031)
	phase="map_loading"
	if board.has_signal("face_requested"):
		board.face_requested.emit(1)
		await get_tree().create_timer(.38).timeout
	var departure:=Time.get_ticks_usec()
	if not await choose(board,TranslationServer.translate("select.enter")):fail("Departure unavailable");return
	for i in 1800:
		await get_tree().process_frame
		if get_tree().current_scene and get_tree().current_scene.has_method("_on_intro_taken") and get_tree().current_scene._ready_done and get_tree().current_scene._intro.visible and not get_tree().current_scene._intro._locked:break
	game=get_tree().current_scene
	if not game or not game.has_method("_on_intro_taken") or not is_instance_valid(game._intro) or not game._intro.visible:fail("Arrival failed");return
	print("CASE_READY_MS ",(Time.get_ticks_usec()-departure)/1000.0)
	phase="intro"
	game._intro._take()
	await frames(110)
	actor=game.player
	print("ARRIVAL_MS ",(Time.get_ticks_usec()-departure)/1000.0," case ",game.file.c.code)
	phase="walk"
	walking=true
	for i in 45:
		actor.rotation.y+=.018
		await get_tree().process_frame
	await moment("torch",func():actor.set_flashlight(not actor.flashlight_on))
	actor.set_flashlight(true)
	if game.level.get_script() != load("res://scripts/cases/original_case_hospital.gd") or actor.position.distance_to(Vector3(6,0,12.4))>.45:fail("Wrong hospital or spawn");return
	await shot("reception")
	print("QA SPAWN ",actor.position," ",game.file.c.code)
	# Walk along the near side of the reception counter, then past its west end
	# (on the player's right as the player returns towards Ward A).
	for to in [Vector3(9.60,0,11.50),Vector3(9.00,0,8.4),Vector3(8.35,0,6.45),Vector3(6.10,0,5.25),Vector3(6.08,0,2.1)]:
		if not await walk(to):fail("Route blocked at "+str(actor.position)+" towards "+str(to));return
	await show_room_plate()
	await shot("pokoj-104-chodba")
	if not await walk(Vector3(5.58,0,-.44)):fail("Room 104 approach blocked");return
	await show_room_plate()
	await shot("pokoj-104-detail")
	if not await walk(Vector3(6.02,0,-6.47)):fail("Trolley approach blocked");return
	if not game.level.room_rects.R.has_point(Vector2(actor.position.x,actor.position.z)):fail("Did not enter A");return
	await shot("corridor-a")
	var id:String=game.level.corridor_record
	if id=="" or id in game.file.found:fail("Missing new material on the trolley");return
	var record:Node3D=game.level.evidence_nodes[id]
	for i in 45:
		var dir:Vector3=(record.global_position+Vector3.UP*.025-actor.head.global_position).normalized()
		actor.rotation.y=lerp_angle(actor.rotation.y,atan2(-dir.x,-dir.z),.30)
		actor.head.rotation.x=lerpf(actor.head.rotation.x,asin(dir.y),.30)
		await get_tree().physics_frame
	if actor._focus!=record:
		print("QA AIM ",record.global_position," head ",actor.head.global_position," ray ",actor.ray.global_position," to ",actor.ray.to_global(actor.ray.target_position)," hit ",actor.ray.get_collider()," at ",actor.ray.get_collision_point())
	if actor._focus!=record:fail("Could not aim at "+id+" from "+str(actor.position)+" focus "+str(actor._focus));return
	if not output_dir.is_empty():
		actor.set_flashlight(false)
		await frames(18)
		await shot("trolley-off")
		actor.set_flashlight(true)
		await frames(18)
	await shot("trolley")
	phase="interaction"
	walking=false
	print("WALK_P50_P95_P99_MAX ",summary(walk_samples)," frames ",walk_samples.size())
	var event:=InputEventAction.new()
	event.action="interact"
	event.pressed=true
	game.desk.profile_redraw=true
	await moment("document",func():get_tree().root.push_input(event,true))
	await get_tree().process_frame
	event.pressed=false
	get_tree().root.push_input(event,true)
	await frames(28)
	if not game.file.has(id):fail("Inspection failed for "+id);return
	print("DOCUMENT_PHASES ",game.desk.redraw_times)
	await shot("record")
	await frames(45)
	game.desk.close_desk()
	await frames(6)
	await moment("document-repeat",func():game._on_used(id))
	game.desk.close_desk()
	await frames(6)
	await moment("door",func():game.level.doors.r104.set_open(true))
	await frames(90)
	await moment("door-repeat",func():game.level.doors.r104.set_open(false))
	await moment("journal",func():game._open("journal"))
	game.desk.close_desk()
	await frames(5)
	await moment("journal-repeat",func():game._open("journal"))
	game.desk.close_desk()
	print("JOURNAL_PHASES ",game.desk.redraw_times)
	print("VSYNC ",DisplayServer.window_get_vsync_mode()," FPS limit ",Engine.max_fps," JPEG frames ",sequence)
	var file:=FileAccess.open(csv_path,FileAccess.WRITE)
	file.store_string("\n".join(csv)+"\n")
	file.close()
	print("FULL_P50_P95_P99_MAX ",summary(full_samples)," frames ",full_samples.size())
	recording=false
	print("QA BOARD TO EVIDENCE PASS ",game.file.c.code," ",id," ",actor.position)
	gs.quit_game()
