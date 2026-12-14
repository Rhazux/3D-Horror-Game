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
	await frames(15)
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
		game.held_model.hide()
		game.player.set_flashlight(false)
		cam.fov=65
		var spot:=SpotLight3D.new()
		cam.add_child(spot)
		spot.light_color=Color("#ffe6c5")
		spot.spot_angle=56
		spot.spot_range=23
		spot.spot_attenuation=1.5
		spot.shadow_enabled=true
		var bounce:=OmniLight3D.new()
		cam.add_child(bounce)
		bounce.omni_range=10.
		bounce.light_color=Color("#e0eefc")
		bounce.position=Vector3(-1.,1.4,-3.3)
		spot.position=Vector3(.32,.08,.08)
		for take in 3:
			var at:=Vector3(8.7,1.56,11.9)
			var aim:=Vector3(5.9,1.48,1.9)
			if not m:
				if take==1:at=Vector3(5.1,1.55,11.85);aim=Vector3(9.5,1.40,5.25)
				if take==2:at=Vector3(9.97,1.6,6.42);aim=Vector3(5.5,1.38,4.2)
			else:
				var h:Node3D=level.public_hall
				var local:=Vector3(.1,1.5,h.depth-2.42)
				if take==1:local=Vector3(-h.width*.31,1.98,h.depth-1.8)
				if take==2:local=Vector3(h.width*.28,1.42,h.depth*.64)
				at=h.to_global(local)
				aim=h.to_global(Vector3(-.12,1.55,3.8))
				if m==2:
					at=h.to_global([Vector3(-3.9,1.62,10.05),Vector3(-1.9,1.6,12.25),Vector3(-h.width*.5+2.86,1.74,5.45)][take])
					aim=h.to_global(Vector3(-h.width*.5+.52,1.36,7.50))
			cam.global_position=at
			cam.look_at(aim)
			spot.light_energy=[4.5,6.8,1.35,8.0][m]
			spot.light_volumetric_fog_energy=.12
			bounce.light_energy=[.64,.72,.48,1.0][m]
			bounce.light_volumetric_fog_energy=.22
			await frames(15)
			await shot("print%d%d"%[m,take],at,aim,false)
		gs_clear()
	get_node("/root/GameState").quit_game()

func gs_clear():
	get_node("/root/GameState").reading_case=false
	get_tree().paused=false
