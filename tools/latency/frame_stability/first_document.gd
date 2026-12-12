extends Node
## Identical side views of the intersections found by the triangle audit.
## Fixed camera and inspection light, real game scene in the Windows export.
var code:=""
var out:=""
var is_recording:=false
var frames_out:PackedStringArray=["frame,ms,root_gpu_ms,pipelines,resources,ui,held,inscription"]
var last_us:=0
var scene_ref
var ready_us:=0
var start_us:=0

func _ready():
	process_mode=PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):out=a.substr(6)
		if a.begins_with("--solve="):code=a.substr(8)
	go.call_deferred()
func go():
	start_us=Time.get_ticks_usec()
	seed(14450001)
	var gs=get_node("/root/GameState")
	gs.calibrated=true;gs.frame_limit=0;gs.vsync=false;gs.set_preset(2);gs.auto_resolution=false;gs.fullscreen=false;gs.window_resolution=Vector2i(1920,1080);gs.apply_settings()
	var session=load("res://scripts/cases/case_session.gd")
	session.pending_case=load("res://scripts/cases/nc_generator.gd").from_code(code)
	await get_tree().process_frame
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	var game
	while true:
		await get_tree().process_frame
		game=get_tree().current_scene
		if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
	scene_ref=game
	ready_us=Time.get_ticks_usec()-start_us
	game._intro._take()
	var vp=get_viewport()
	vp.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	get_window().size=Vector2i(1920,1080)
	vp.scaling_3d_scale=1.0
	RenderingServer.viewport_set_measure_render_time(vp.get_viewport_rid(),true)
	game.dread._next_event=9999
	game.dread.storm._next=9999
	var first_grip=game.held_model
	var initial_stored_tool=game.file.held_tool
	if first_grip.rig.kind!=first_grip.tool or first_grip.rig.kind=="folio" or not first_grip.rig.inscription.is_empty():
		push_error("First displayed hand state changed")
		return
	print("FIRST HAND ",first_grip.rig.kind," file ",initial_stored_tool)
	if DisplayServer.get_name()!="headless":
		for i in 12:await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var initial_picture=first_grip.view.get_texture().get_image()
		initial_picture.save_png(out.path_join("first-hand.png"))
	game._equip("print")
	await get_tree().create_timer(1.0).timeout
	var grip=game.held_model
	var initial_found=game.file.found.duplicate()
	if grip.rig.kind!="print" or not grip.rig.inscription.is_empty():
		push_error("Tool/title changed during loading")
		return
	var initial_tool=game.file.held_tool
	print("WARM STATE ",ready_us," original ",grip.rig.kind," recorded ",game.file.held_tool," findings ",game.file.found.size()," cached ",grip.rig.warm.keys())
	if "folio" in grip.rig.warm and grip.rig.warm.folio[0].visible:
		push_error("Prewarmed folio still visible at spawn")
		return
	var record=game.file.display_ev("serizeni")
	print("BEGIN_UNIX ",Time.get_unix_time_from_system())
	last_us=Time.get_ticks_usec()
	is_recording=true
	game._on_used("serizeni")
	var saw_title:=false
	for i in 900:
		await get_tree().process_frame
		if grip.rig.kind=="folio":
			var body=grip.rig.warm.folio[1]
			var title=body.get_node("Inscription").text
			var excerpt=body.get_node("Excerpt").text
			if title!=record.title or excerpt!=str(record.get("front","")).strip_edges():
				push_error("Visible paper text mismatch: "+title)
				return
			saw_title=true
		if saw_title and game.desk.visible:break
	if not saw_title or not game.desk.visible:
		push_error("Production document did not open")
		return
	await get_tree().create_timer(.35).timeout
	is_recording=false
	if game.file.held_tool!=initial_tool or not game.file.has("serizeni") or game.file.found.size()!=initial_found.size()+1:
		push_error("Document gameplay state mismatch")
		return
	var f=FileAccess.open(out.path_join("folio.csv"),FileAccess.WRITE)
	f.store_string("\n".join(frames_out)+"\n")
	f.close()
	print("PAPER VERIFIED ",record.title," profile ",game.file.held_tool," ready_us ",ready_us)
	gs.quit_game()

func _process(_delta):
	if not is_recording:return
	var now:=Time.get_ticks_usec()
	var pipelines:=0
	for k in range(Performance.PIPELINE_COMPILATIONS_CANVAS,Performance.PIPELINE_COMPILATIONS_SPECIALIZATION+1):
		pipelines+=int(Performance.get_monitor(k))
	var g=scene_ref
	var held=g.held_model.rig.kind
	var title=g.held_model.rig.inscription
	frames_out.append("%d,%.3f,%.3f,%d,%d,%d,%s,%s"%[Engine.get_frames_drawn(),(now-last_us)*.001,RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()),pipelines,int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),int(g.desk.visible),held,title.replace(","," ")])
	last_us=now
