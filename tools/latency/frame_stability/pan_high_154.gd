extends Node
## Pan across fixed scene points in the hospital and chapel.
## Fixed position, rotating camera and inspection light.
var code:=""
var out:=""
func _ready():
	process_mode=PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):out=a.substr(6)
		if a.begins_with("--solve="):code=a.substr(8)
	go.call_deferred()
func go():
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
	game._intro._take()
	var vp=get_viewport()
	vp.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	get_window().size=Vector2i(1920,1080)
	vp.scaling_3d_scale=1.0
	game.dread._next_event=9999
	game.dread.storm._next=9999
	var cam:=Camera3D.new()
	cam.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
	game.add_child(cam)
	cam.fov=game.player.cam.fov
	cam.make_current()
	var lamp=game.player.flashlight
	var orig=lamp.global_transform
	lamp.top_level=true
	get_tree().paused=true
	var rid=vp.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid,true)
	var csv:=FileAccess.open(out.path_join("cost.csv"),FileAccess.WRITE)
	csv.store_line("place,variant,step,gpu_ms,cpu_render_ms,draws,triangles")
	var positions:Dictionary
	if code.begins_with("N1"):
		positions={"counter":Vector3(8.781,1.58,7.265),"corridor":Vector3(6.03,1.62,2.1),"ward":Vector3(2.58,1.53,1.81),"cross":Vector3(6.56,1.58,2.97),"nurse":Vector3(7.04,1.58,-1.04)}
	else:
		positions={"entry":game.player.cam.global_position,"nave":game.player.cam.global_position+game.player.cam.global_basis*Vector3(0,0,-3.),"pews":Vector3(14.62,1.58,34.07),"aisle":Vector3(11.88,1.58,38.80)}
	print("DIAG ",vp.size," occ ",vp.use_occlusion_culling," shadow atlas ",vp.positional_shadow_atlas_size," lights ",game.level.find_children("*","Light3D",true,false).size()," meshes ",game.level.find_children("*","MeshInstance3D",true,false).size()," MM ",game.level.find_children("*","MultiMeshInstance3D",true,false).size())
	var base_yaw=game.player.rotation.y
	for i in 950:await get_tree().process_frame
	for place in positions:
		cam.global_position=positions[place]
		for mode in ["stable"]:
			print("BATCH ",game.level.batch_stats)
			for i in 420:
				cam.rotation.y=float({"counter":-.384,"cross":-.67,"nurse":-1.36,"pews":.38,"aisle":0.0}.get(place,base_yaw if not code.begins_with("N1") else 0.0))+.20*sin(TAU*i/80.0)
				lamp.global_transform=cam.global_transform
				cam.reset_physics_interpolation()
				await get_tree().process_frame
				if i>=180:csv.store_line("%s,%s,%d,%.4f,%.4f,%d,%d"%[place,mode,i,RenderingServer.viewport_get_measured_render_time_gpu(rid),RenderingServer.viewport_get_measured_render_time_cpu(rid),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])

			csv.flush()
		print("DONE ",place)
	lamp.global_transform=orig
	csv.close()
	get_tree().paused=false
	gs.quit_game()
