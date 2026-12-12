extends Node
## Identical side views of the intersections found by the triangle audit.
## Fixed camera and inspection light, real game scene in the Windows export.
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
		positions={"counter":Vector3(8.781,1.58,7.265),"corridor":Vector3(6.03,1.62,2.1),"ward":Vector3(2.58,1.53,1.81)}
	else:
		positions={"entry":game.player.cam.global_position,"nave":game.player.cam.global_position+game.player.cam.global_basis*Vector3(0,0,-3.)}
	var batch=game.level.get_node_or_null("SloucenaGeometrie")
	var base_yaw=game.player.rotation.y
	for place in positions:
		if place=="corridor":continue
		cam.global_position=positions[place]
		var pool:Array=[]
		for source in game.find_children("*","Light3D",true,false):
			if source is DirectionalLight3D or source==lamp or not source.is_visible_in_tree() or not source.shadow_enabled:continue
			pool.append(source)
		pool.sort_custom(func(a,b):return a.global_position.distance_squared_to(cam.global_position)<b.global_position.distance_squared_to(cam.global_position))
		var tests:Dictionary={"flashlight_shadow":lamp}
		for which in mini(3,pool.size()):
			var lum=pool[which]
			var loc:Vector3=lum.global_position
			tests["%s_%.1f_%.1f_%.1f" % [lum.get_class(),loc.x,loc.y,loc.z]]=lum
		var families:Dictionary={}
		for o in batch.get_children():
			if not o is MeshInstance3D or o.mesh==null or o.mesh.get_surface_count()==0:continue
			if o.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:continue
			var mat=o.get_active_material(0) as StandardMaterial3D
			if not mat or not mat.albedo_texture:continue
			var key:String=mat.albedo_texture.resource_path.get_file()
			if key not in families:families[key]=[]
			families[key].append(o)
		var sorted_families=families.keys()
		sorted_families.sort_custom(func(a,b):return families[a].size()>families[b].size())
		for j in mini(5,sorted_families.size()):
			var k=sorted_families[j]
			tests[k]=families[k]
		var order:Array=tests.keys()
		for q in order:
			for pass_id in [0,1,2]:
				var mode=("%s_reference_%d" % [q,pass_id]) if pass_id!=1 else q
				var undo:Array[Callable]=[]
				if pass_id==1:
					if tests[q] is Light3D:
						var l=tests[q]
						l.shadow_enabled=false
						undo.append(func():l.shadow_enabled=true)
					else:
						var copies:Dictionary={}
						for o in tests[q]:
							var old=o.material_override
							var orig_mat=o.get_active_material(0)
							if orig_mat not in copies:
								var sm=orig_mat.duplicate()
								sm.normal_enabled=false
								sm.roughness_texture=null
								copies[orig_mat]=sm
							o.material_override=copies[orig_mat]
							undo.append(func():o.material_override=old)
				for i in 112:
					cam.rotation.y=(-.384 if place=="counter" else (base_yaw if not code.begins_with("N1") else 0.0))+.20*sin(TAU*i/64.0)
					lamp.global_transform=cam.global_transform
					cam.reset_physics_interpolation()
					await get_tree().process_frame
					if i>=48:csv.store_line("%s,%s,%d,%.4f,%.4f,%d,%d"%[place,mode,i,RenderingServer.viewport_get_measured_render_time_gpu(rid),RenderingServer.viewport_get_measured_render_time_cpu(rid),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
				for f:Callable in undo:f.call()
				csv.flush()
		print("DONE ",place)
	lamp.global_transform=orig
	csv.close()
	get_tree().paused=false
	gs.quit_game()
