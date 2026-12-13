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
	print("DIAG ",vp.size," occ ",vp.use_occlusion_culling," shadow atlas ",vp.positional_shadow_atlas_size," lights ",game.level.find_children("*","Light3D",true,false).size()," meshes ",game.level.find_children("*","MeshInstance3D",true,false).size()," MM ",game.level.find_children("*","MultiMeshInstance3D",true,false).size())
	var base_yaw=game.player.rotation.y
	for place in positions:
		cam.global_position=positions[place]
		for mode in ["baseline","sdfgi_enabled","volumetric_fog_enabled","ssr_enabled","ssao_enabled","glow_enabled","baseline_mid","lights","pbr_maps","static_casters","lamp_shadows","moon","probes","no_occlusion","alpha","baseline_end"]:
			var undo:Array[Callable]=[]
			if mode.ends_with("_enabled"):
				if not game.level.env.get(mode):continue
				game.level.env.set(mode,false)
				undo.append(func():game.level.env.set(mode,true))
			if mode=="alpha":
				for obj in game.level.find_children("*","MeshInstance3D",true,false):
					if not obj.visible or not obj.mesh or obj.mesh.get_surface_count()==0:continue
					var mat=obj.get_active_material(0)
					if mat is BaseMaterial3D and mat.transparency==BaseMaterial3D.TRANSPARENCY_ALPHA:
						obj.hide()
						undo.append(obj.show)
			if mode=="lights":
				for obj in game.level.find_children("*","Light3D",true,false):
					if obj is DirectionalLight3D or not obj.is_visible_in_tree():continue
					obj.hide()
					undo.append(obj.show)
			if mode=="no_occlusion":
				var active=vp.use_occlusion_culling
				vp.use_occlusion_culling=false
				undo.append(func():vp.use_occlusion_culling=active)
			if mode=="pbr_maps" and batch:
				var copies:={}
				for o in batch.get_children():
					if not o is MeshInstance3D or not o.mesh or o.mesh.get_surface_count()==0:continue
					var mat=o.get_active_material(0) as StandardMaterial3D
					if not mat or not mat.albedo_texture:continue
					if not copies.has(mat):
						var simple=mat.duplicate()
						simple.normal_enabled=false
						simple.roughness_texture=null
						copies[mat]=simple
					var old=o.material_override
					o.material_override=copies[mat]
					undo.append(func():o.material_override=old)
			if mode=="static_casters" and batch:
				for o in batch.get_children():
					if o is GeometryInstance3D and o.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
						o.hide()
						undo.append(o.show)
			if mode=="lamp_shadows":
				for o in game.find_children("*","Light3D",true,false):
					if o is DirectionalLight3D or not o.shadow_enabled or not o.is_visible_in_tree():continue
					o.shadow_enabled=false
					undo.append(func():o.shadow_enabled=true)
			if mode=="moon" and game.level.moon:
				game.level.moon.hide()
				undo.append(game.level.moon.show)
			if mode=="probes":
				for o in game.level.find_children("*","ReflectionProbe",true,false):
					if o.visible:
						o.hide()
						undo.append(o.show)
			for i in 145:
				cam.rotation.y=(-.384 if place=="counter" else (base_yaw if not code.begins_with("N1") else 0.0))+.20*sin(TAU*i/80.0)
				lamp.global_transform=cam.global_transform
				cam.reset_physics_interpolation()
				await get_tree().process_frame
				if i>=65:csv.store_line("%s,%s,%d,%.4f,%.4f,%d,%d"%[place,mode,i,RenderingServer.viewport_get_measured_render_time_gpu(rid),RenderingServer.viewport_get_measured_render_time_cpu(rid),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
			for f:Callable in undo:f.call()
			csv.flush()
		print("DONE ",place)
	lamp.global_transform=orig
	csv.close()
	get_tree().paused=false
	gs.quit_game()
