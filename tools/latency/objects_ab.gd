extends Node
var batches: Array[MultiMeshInstance3D] = []
var individual := Node3D.new()
var file: FileAccess
var output := ""
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	run.call_deferred()

func settle(n: int) -> void:
	for i in n: await RenderingServer.frame_post_draw

func run() -> void:
	var gs = get_node("/root/GameState")
	gs.calibrated=true
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):output=arg.trim_prefix("--out=")
	var game
	for i in 2000:
		await get_tree().process_frame
		game=get_tree().current_scene
		if game and game.has_method("_on_intro_taken") and game._ready_done and game._intro.visible and not game._intro._locked:break
	if not game or not game.has_method("_on_intro_taken"):
		print("NO MAP");get_tree().quit(4);return
	game._intro._take()
	await settle(150)
	var root := get_tree().root
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	root.size=Vector2i(1920,1080)
	for i in 4:
		await settle(8)
		var rendered:=Vector2(root.get_texture().get_size())
		if Vector2i(rendered)==Vector2i(1920,1080):break
		root.size=Vector2i((Vector2(root.size)*Vector2(1920,1080)/rendered).round())
	var trial = load(get_script().resource_path.get_base_dir().path_join("trial_instances.gd"))
	trial.instance_repeats(game.level,func(p: Vector3): return game.level._room_at(p.x,p.z))
	game.level.add_child(individual)
	var total := 0
	for child in game.level.get_children():
		if not child is MultiMeshInstance3D:continue
		batches.append(child)
		for i in child.multimesh.instance_count:
			var copy:=MeshInstance3D.new()
			copy.mesh=child.multimesh.mesh
			copy.material_override=child.material_override
			copy.cast_shadow=child.cast_shadow
			copy.transform=child.transform*child.multimesh.get_instance_transform(i)
			individual.add_child(copy)
			total+=1
	if total==0 or root.get_texture().get_size()!=Vector2(1920,1080):
		print("INVALID COMPARISON ",total," ",root.get_texture().get_size());get_tree().quit(5);return
	print("MODELS ",total," groups ",batches.size()," render ",root.get_texture().get_size()," scale ",root.scaling_3d_scale)
	var camera:=Camera3D.new()
	game.add_child(camera)
	camera.fov=game.player.cam.fov
	camera.make_current()
	get_tree().paused=true
	var rid:=root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid,true)
	var csv:=PackedStringArray(["view,pair,mode,frame_ms,gpu_ms,render_cpu_ms,draw_calls,objects"])
	for pose in [["reception",Vector3(6,1.63,12.4),Vector3(6,1.45,0)],["corridor",Vector3(6,1.63,2.1),Vector3(6,1.4,-12)],["trolley",Vector3(6.02,1.63,-6.47),Vector3(7.0,.8,-7.61)]]:
		camera.position=pose[1]
		camera.look_at(pose[2])
		for pair in 3:
			var order := [false,true] if pair%2==0 else [true,false]
			for active in order:
				individual.visible=not active
				for batch in batches:batch.visible=active
				await settle(16)
				var last:=Time.get_ticks_usec()
				var mode:="instances" if active else "separate"
				for i in 40:
					await RenderingServer.frame_post_draw
					var now:=Time.get_ticks_usec()
					csv.append("%s,%d,%s,%.3f,%.3f,%.3f,%d,%d"%[pose[0],pair,mode,(now-last)/1000.0,RenderingServer.viewport_get_measured_render_time_gpu(rid),RenderingServer.viewport_get_measured_render_time_cpu(rid),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)])
					last=now
				if pair==1:
					root.get_texture().get_image().save_jpg(output.path_join(str(pose[0])+"-"+mode+".jpg"),.96)
	file=FileAccess.open(output.path_join("objects.csv"),FileAccess.WRITE)
	file.store_string("\n".join(csv)+"\n")
	file.close()
	print("OBJECT COMPARISON PASS")
	get_tree().paused=false
	batches.clear()
	individual.queue_free()
	camera.queue_free()
	game = null
	await get_tree().process_frame
	gs.quit_game()
