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
	await frames(7)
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
	state.vsync=false
	state.frame_limit=0
	state.auto_resolution=false
	state.fullscreen=false
	state.window_resolution=Vector2i(1920,1080)
	state.apply_settings()
	get_window().size=Vector2i(1920,1080)
	get_viewport().scaling_3d_scale=1.
	await frames(24)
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
		print("DISPLAY ",get_viewport().get_visible_rect().size," ",state.high_quality, " ",cam.fov)
		var d
		if m==0:d=level.doors.r104
		else:
			for leaf in level.find_children("*","HingedDoor",true,false):
				if leaf.name=="Door_V_R":
					d=leaf
					break
		if d==null:
			print("DOOR NOT FOUND ",m)
			continue
		d.restore_closed()
		var target:Vector3=d.to_global(Vector3(d.width*.5,1.37,0))
		var at:Vector3=target+d.global_basis.z*1.95+Vector3.UP*.23
		var vp:=get_viewport()
		var mode:=vp.use_occlusion_culling
		for stage in ["shut","open","turn","back"]:
			var towards:Vector3=target
			if stage=="open":d.restore_open(90.)
			if stage=="turn":towards=at-d.global_basis.x*2.18
			if stage=="back":d.restore_closed()
			cam.global_position=at
			cam.look_at(towards)
			torch.global_transform=cam.global_transform.translated_local(Vector3(.12,-.13,-.06))
			await frames(2)
			print("TURN ",m," ",stage," ",vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
			for occ in [true,false]:
				vp.use_occlusion_culling=occ
				await frames(12)
				var name_:String="depth-"+str(m)+"-"+stage+("-on" if occ else "-off")
				await shot(name_,at,towards)
				print("OCC ",name_," ",vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_OBJECTS_IN_FRAME)," ",vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)," ",vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)," default ",mode)
			vp.use_occlusion_culling=mode
			if stage in ["open","shut"] and "depth" in OS.get_cmdline_user_args():
				vp.debug_draw=Viewport.DEBUG_DRAW_OCCLUDERS
				await shot("depth-"+str(m)+"-"+stage+"-z",at,towards)
				vp.debug_draw=Viewport.DEBUG_DRAW_DISABLED
		if m==0:
			var library=load("res://scripts/level/props.gd")
			var stand:=Node3D.new()
			level.add_child(stand)
			stand.global_position=Vector3(6,0,10.35)
			for kind in ["chair","chair_row","office_chair","desk","table_dining","table_low","workbench","sideboard","filing_cabinet","locker_bank","sofa","plant_dead","lamp","radiator"]:
				if not library.has_model(kind):continue
				var item:Node3D=library.spawn(stand,kind,Vector3.ZERO,0.,false)
				var box:=AABB()
				for mesh:MeshInstance3D in item.find_children("*","MeshInstance3D",true,false):
					if mesh.mesh:
						var b:AABB=mesh.global_transform*mesh.get_aabb()
						box=b if not box.has_volume() else box.merge(b)
				if box.has_volume():
					var focal:=box.get_center()
					var eye:=focal+Vector3(.51,.42,1.11)*maxf(.61,box.size.length()*.77)
					await shot("specimen-"+kind,eye,focal)
				item.queue_free()
				await frames(2)
			stand.queue_free()
	print("OCC END")
	state.quit_game()
