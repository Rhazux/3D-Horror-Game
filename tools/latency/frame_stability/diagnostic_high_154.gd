extends Node
## Diagnostic only. Toggle one effect at a time in the hospital or chapel.
## Rotate at a fixed point while gameplay is paused. Never use as a gameplay FPS test.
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
	var batch=game.level.get_node_or_null("SloucenaGeometrie")
	var positions: Dictionary = {"corridor":Vector3(6.56,1.58,2.97)} if code.begins_with("N1") else {"nave":Vector3(14.62,1.58,34.07)}
	for place in positions:
		cam.global_position=positions[place]
		for mode in ["warm","baseline","offflash","static","spot","omni","caster","moon","omnis_only","baseline2","gi","post","pbr_maps","labels","particles","baseline3"]:
			var undo:Array[Callable]=[]
			if mode=="offflash":
				lamp.hide()
				undo.append(lamp.show)
			if mode=="spot":
				lamp.shadow_enabled=false
				undo.append(func():lamp.shadow_enabled=true)
			if mode=="caster":
				lamp.shadow_caster_mask=0
				undo.append(func():lamp.shadow_caster_mask=1048575)
			if mode=="omni" or mode=="omnis_only":
				for o in game.find_children("*","OmniLight3D",true,false):
					if not o.shadow_enabled or not o.is_visible_in_tree():continue
					if mode=="omni":
						o.shadow_enabled=false
						undo.append(func():o.shadow_enabled=true)
					else:
						o.hide()
						undo.append(o.show)
			if mode=="gi":
				game.level.env.sdfgi_enabled=false
				undo.append(func():game.level.env.sdfgi_enabled=true)
			if mode in ["labels","particles","post"]:
				var kind={"labels":"Label3D","particles":"GPUParticles3D","post":"ColorRect"}[mode]
				for o in game.find_children("*",kind,true,false):
					if o.is_visible_in_tree():
						o.hide()
						undo.append(o.show)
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
			if mode=="moon" and game.level.moon:
				game.level.moon.hide()
				undo.append(game.level.moon.show)
			for i in (490 if mode=="warm" else 189):
				cam.rotation.y=(-.67 if place=="corridor" else .38)+.20*sin(TAU*i/80.0)
				if mode!="static":lamp.global_transform=cam.global_transform
				cam.reset_physics_interpolation()
				await get_tree().process_frame
				if i>=108:csv.store_line("%s,%s,%d,%.4f,%.4f,%d,%d"%[place,mode,i,RenderingServer.viewport_get_measured_render_time_gpu(rid),RenderingServer.viewport_get_measured_render_time_cpu(rid),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
			for f:Callable in undo:f.call()
			csv.flush()
		print("DONE ",place)
	lamp.global_transform=orig
	csv.close()
	get_tree().paused=false
	gs.quit_game()
