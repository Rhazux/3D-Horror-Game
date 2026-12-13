extends Node
## Windows export review. Autoload only in an isolated copy of the EXE and PCK.
const CODES = ["N113-AAA8T-A","N213-AD4CK-A","N313-AD885-A","N413-AED43-A"]
var out := ""
var game: Node
var cam: Camera3D
var torch: Node3D
var shots: Array = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="): out = arg.trim_prefix("--out=")
	if out != "": run.call_deferred()

func frames(n: int) -> void:
	for i in n: await get_tree().process_frame

func shot(id: String, at: Vector3, to: Vector3, lit := true) -> void:
	cam.global_position = at
	cam.look_at(to)
	torch.global_transform = cam.global_transform.translated_local(Vector3(.12,-.13,-.06))
	torch.visible = lit
	await frames(16)
	var samples: Array=[]
	for j in 17:
		await get_tree().process_frame
		samples.append(RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()))
	samples.sort()
	print("VIEW ",id," ",samples[8]," ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)," ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME))
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var file := id + ".jpg"
	if img.save_jpg(out.path_join(file),.93) != OK:
		push_error("Cannot save "+file)
		get_tree().quit(1)
		return
	shots.append({"file":file,"eye":str(at),"target":str(to),"fov":cam.fov,"torch":lit})
	print("SHOT ",file)

func room(prefix: String, title: String, origin: Node3D, r: Rect2, detail: Vector3) -> void:
	var margin := Vector2(.21,.21)
	var c := r.get_center()
	var d := r.size * (Vector2(.5,.5) - margin)
	var a := origin.to_global(Vector3(c.x + d.x,1.61,c.y + d.y))
	var b := origin.to_global(Vector3(c.x - d.x,1.61,c.y - d.y))
	var middle := origin.to_global(Vector3(c.x,1.15,c.y))
	print("ROOM ",prefix," ",title," ",r)
	await shot(prefix+"-a",a,middle)
	await shot(prefix+"-b",b,middle)
	var target := origin.to_global(detail)
	var n:=0
	for station in origin.find_children("*","Node3D",true,false):
		if not station.has_meta("station"): continue
		var pos:Vector3 = origin.to_local(station.global_position)
		if not r.has_point(Vector2(pos.x,pos.z)): continue
		var subject:Vector3 = station.global_position+Vector3.UP*1.02
		print("STATION ",prefix," ",station.get_meta("station")," ",station.global_position)
		n+=1
		var suffix:="" if n==1 else str(n)
		var eye:Vector3=subject+station.global_basis.z*1.85+station.global_basis.x*.51+Vector3.UP*.38
		if prefix in ["2-V","2-R"]: eye=subject+station.global_basis.z*1.12-station.global_basis.x*.22+Vector3.UP*.31
		await shot(prefix+"-station"+suffix,eye,subject)
	var dir := (middle-target).slide(Vector3.UP).normalized()
	if dir.is_zero_approx(): dir = origin.global_basis.z
	if prefix=="3-V":
		await shot(prefix+"-detail",Vector3(10.04754,1.3905,30.62911),Vector3(8.650001,.9105,31.68238))
	else:
		await shot(prefix+"-detail",target+dir*minf(1.75,minf(r.size.x,r.size.y)*.34)+Vector3.UP*.48,target)
	if prefix=="0-r104":await shot("0-r104-bed",Vector3(1.2,1.65,-.6),Vector3(-1.81,.93,-1.62))
	if prefix=="0-r103":await shot("0-r103-bed",Vector3(.9,1.63,-11),Vector3(-1.61,.8,-9))
	if prefix=="0-or":await shot("0-or-theatre",Vector3(26.2,1.64,5.2),Vector3(23.95,1.12,3.18))
	if prefix=="1-coat":await shot("1-coat-tags",origin.to_global(Vector3(10.6,1.62,4.32)),origin.to_global(Vector3(10.3,1.55,2.44)))
	if prefix.ends_with("-hall"):await shot(prefix+"-aisle",origin.to_global(Vector3(.08,1.6,r.end.y-2.55)),origin.to_global(Vector3(-.55,1.55,3.6)))

func run() -> void:
	await frames(5)
	var state = get_node("/root/GameState")
	state.calibrated = true
	state.set_preset(2)
	state.auto_resolution=false
	state.vsync=false
	state.frame_limit=0
	state.fullscreen=false
	state.window_resolution=Vector2i(1920,1080)
	state.apply_settings()
	get_window().size=Vector2i(1920,1080)
	get_viewport().content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	get_viewport().scaling_3d_scale=1.
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(),true)
	var session = load("res://scripts/cases/case_session.gd")
	for m in 4:
		session.pending_case = load("res://scripts/cases/nc_generator.gd").from_code(CODES[m])
		get_tree().change_scene_to_file("res://scenes/case_game.tscn")
		while true:
			await get_tree().process_frame
			game = get_tree().current_scene
			if game and game.get("_ready_done"): break
		await get_tree().create_timer(.75).timeout
		game._intro.hide()
		game.file.intro_seen = true
		game._resume()
		await frames(15)
		for cl in game.find_children("*","CanvasLayer",true,false): cl.visible=false
		game.dread.set_process(false)
		game.dread.storm.set_process(false)
		game.player.set_process(false)
		game.player.set_physics_process(false)
		cam=game.player.cam
		torch=game.player._flash_pivot
		game.player.set_flashlight(true)
		var level = game.level
		print("BATCH ",level.batch_stats)
		RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(),true)
		print("DISPLAY ",get_viewport().get_visible_rect().size," ",state.high_quality, " ",cam.fov)
		if "--plates" in OS.get_cmdline_user_args():
			var at:=Vector3(8.7,1.62,11.9)
			var aim:=Vector3(5.9,1.52,1.9)
			if m!=0:
				var hall:Node3D=level.public_hall
				at=hall.to_global(Vector3(.1,1.62,hall.depth-2.42))
				aim=hall.to_global(Vector3(-.66,1.66,3.8))
				if m==2:
					at=hall.to_global(Vector3(-3.9,1.62,10.05))
					aim=hall.to_global(Vector3(-hall.width*.5+.52,1.52,7.50))
			cam.global_position=at
			cam.look_at(aim)
			torch.global_transform=cam.global_transform.translated_local(Vector3(.12,-.13,-.06))
			await frames(48)
			await shot("pavilon_"+game.file.c.pavilion,at,aim)
			continue
		if m==0:
			for key in level.ROOMS:
				var a: Array=level.ROOMS[key]
				var r:=Rect2(a[0],a[1],a[2]-a[0],a[3]-a[1])
				await room("0-"+key,a[7],level,r,Vector3(r.position.x+.74,1.05,r.position.y+1.25))
		else:
			var h = level.public_hall
			await room(str(m)+"-hall",level.room_name_at(h.to_global(Vector3(0,0,5))),h,Rect2(-h.width*.5,0,h.width,h.depth),Vector3(-2.87,1.05,3.05))
			for row in h.wing.ROOMS[h.wing.address]:
				var a: Array=row[1]
				await room(str(m)+"-"+row[2],row[0],h.wing,Rect2(a[0],a[1],a[2],a[3]),Vector3(a[0]+1.1,1.08,a[1]+.8))
			for key in level.room_rects:
				var r:Rect2=level.room_rects[key]
				var centre:=r.get_center()
				var target:=Vector3(r.position.x+.55,1.14,centre.y)
				if not level._surfaces[key].is_empty(): target=level._surfaces[key][0].pos
				await room(str(m)+"-"+key,level.room_name_at(Vector3(centre.x,0,centre.y)),level,r,target)
			if m==3:
				var eye_pos:Vector3=h.to_global(Vector3(-3.45,1.61,8.10))
				var centre:Vector3=h.to_global(Vector3(-h.width/2.0,2.15,9.85))
				await shot("3-lancet",eye_pos,centre)
				await shot("3-dark",eye_pos,centre,false)
				for win in game.dread.storm.windows:
					if win.centre.distance_to(centre)<.4:
						game.dread.storm.strike(1.0,win)
						await RenderingServer.frame_post_draw
						get_viewport().get_texture().get_image().save_jpg(out.path_join("3-flash.jpg"),.96)
						break
		var file:=FileAccess.open(out.path_join("poses.json"),FileAccess.WRITE)
		file.store_string(JSON.stringify(shots,"  "))
		file.close()
	print("ATLAS PASS ",shots.size())
	state.quit_game()
