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
	gs.calibrated=true;gs.set_preset(2);gs.auto_resolution=false;gs.fullscreen=false;gs.window_resolution=Vector2i(1920,1080);gs.apply_settings()
	var session=load("res://scripts/cases/case_session.gd")
	session.pending_case=load("res://scripts/cases/nc_generator.gd").from_code(code)
	await get_tree().process_frame
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	var game
	while true:
		await get_tree().process_frame
		game=get_tree().current_scene
		if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
	game._intro._take();game.hud.hide();game.dread._next_event=999.
	game.player.set_controls(false)
	if is_instance_valid(game.held_model):game.held_model.hide()
	print("BATCH ",game.level.batch_stats)
	if "--mesh-count" in OS.get_cmdline_user_args():
		var group=game.level.get_node("SloucenaGeometrie")
		var visible_triangles:=0
		var shadow_triangles:=0
		for node in group.get_children():
			var mesh:Mesh
			var instances:=1
			if node is MultiMeshInstance3D:
				mesh=node.multimesh.mesh
				instances=node.multimesh.instance_count
			elif node is MeshInstance3D:
				mesh=node.mesh
			if mesh==null:continue
			for surface in mesh.get_surface_count():
				var arrays:=mesh.surface_get_arrays(surface)
				var vertices:int=arrays[Mesh.ARRAY_VERTEX].size()
				if arrays[Mesh.ARRAY_INDEX]!=null:vertices=arrays[Mesh.ARRAY_INDEX].size()
				var triangles:=int(vertices/3)*instances
				if node.cast_shadow!=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
					visible_triangles+=triangles
				if node.cast_shadow!=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
					shadow_triangles+=triangles
		print("TRIANGLES ",visible_triangles," visible ",shadow_triangles," shadow")
	if DisplayServer.get_name()=="headless":
		gs.quit_game()
		return
	var cam:=Camera3D.new()
	game.add_child(cam)
	cam.fov=65
	cam.current=true
	var light:=SpotLight3D.new()
	cam.add_child(light)
	light.light_energy=2.1
	light.spot_range=12.
	light.spot_angle=40.
	light.shadow_enabled=true
	var views:={
		"approach":[Vector3(8.781,1.58,7.265),Vector3(12.527,1.42,-2.007)],
		"return":[Vector3(11.075,1.58,11.352),Vector3(9.442,1.42,1.486)],
		"reception":[Vector3(5.1,1.58,12.7),Vector3(6.7,1.35,2.1)],
		"corridor":[Vector3(6.03,1.62,2.1),Vector3(5.95,1.46,-18.0)],
		"ward":[Vector3(2.58,1.53,1.81),Vector3(-1.50,.72,-3.91)],
		"desk":[Vector3(11.57,1.05,-6.47),Vector3(13.71,.41,-7.95)]}
	# Compare the same physical scene with a stationary inspection light and paused actors.
	get_tree().paused=true
	if "--flash-route" in OS.get_cmdline_user_args():
		await compare_flash(game, cam, views)
		get_tree().paused = false
		gs.quit_game()
		return
	for tag: String in views:
		var pair:Array=views[tag]
		cam.global_position=pair[0]
		cam.look_at(pair[1])
		cam.reset_physics_interpolation()
		for i in 90:await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join(tag+".png"))
		print("VIEW ",tag," ",cam.global_position)
		if "--furniture-control" in OS.get_cmdline_user_args():
			var furniture := game.level.get_node("SolidFurnitureFaces") as OccluderInstance3D
			assert(furniture != null)
			print("SOLID FACES ", furniture.occluder.indices.size() / 3)
			for variant in ["without-occlusion", "repeat"]:
				furniture.visible = variant == "repeat"
				for frame in 45: await get_tree().process_frame
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png(out.path_join(tag + "-" + variant + ".png"))
		if "--shadow-control" in OS.get_cmdline_user_args():
			var original_mask: int = game.level.moon.shadow_caster_mask
			for variant in ["full-casters", "repeat"]:
				game.level.moon.shadow_caster_mask = 0xFFFFF if variant == "full-casters" else original_mask
				for frame in 45: await get_tree().process_frame
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png(out.path_join(tag + "-" + variant + ".png"))
	get_tree().paused=false
	gs.quit_game()

## The two builds illuminate the same window with the same real storm pulses.
func compare_flash(game, cam: Camera3D, views: Dictionary) -> void:
	var storm: StormWindows = game.dread.storm
	storm._next = 600.0
	for tag: String in ["approach", "return"]:
		var pair: Array = views[tag]
		cam.global_position = pair[0]
		cam.look_at(pair[1])
		cam.reset_physics_interpolation()
		await save_flash_view(tag + "-before")
		storm._rng.seed = 470071
		var initial := storm.flashes
		storm.strike(1.0, storm._window_near_camera())
		assert(storm.flashes == initial + 1 and storm._busy)
		var active := 0
		for bolt in storm._bolts:
			if bolt.visible and bolt.shadow_enabled and bolt.light_energy > 0.0:
				active += 1
		assert(active > 0)
		await save_flash_view(tag + "-peak")
		get_tree().paused = false
		while storm._busy: await get_tree().process_frame
		get_tree().paused = true
		for bolt in storm._bolts: assert(not bolt.visible)
		await save_flash_view(tag + "-after")
		print("FLASH COMPLETE ", tag, " shadowed projectors ", active)

func save_flash_view(tag: String) -> void:
	for frame in 45: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var status := get_viewport().get_texture().get_image().save_png(out.path_join(tag + ".png"))
	assert(status == OK)
