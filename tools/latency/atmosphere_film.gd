extends Node
## Filmed in a QA copy of the Windows export. No post-dubbed effects.
## Timed inputs, camera positions and cue points are scripted.
var code:=""
var game:Node
var out:=""
func _ready() -> void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--showcase="):code=a.substr(11)
		if a.begins_with("--out="):out=a.substr(6)
	if not code.is_empty():run.call_deferred()

func frames(n:int) -> void:
	for i in n:await get_tree().process_frame

func action(key:String) -> void:
	for down in [true,false]:
		var e:=InputEventAction.new()
		e.action=key
		e.pressed=down
		get_tree().root.push_input(e,true)
		await frames(2)

func stand(at:Vector3,target:Vector3) -> void:
	var p=game.player
	p.teleport(Transform3D(Basis.IDENTITY,Vector3(at.x,.03,at.z)))
	var dir:Vector3=(target-p.head.global_position).normalized()
	p.rotation.y=atan2(-dir.x,-dir.z)
	p.head.rotation.x=asin(clampf(dir.y,-1,1))
	p.reset_physics_interpolation()
	await frames(4)

func shot(label:String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(out.path_join(label+".jpg"),.95)

func run() -> void:
	await frames(5)
	var gs=get_node("/root/GameState")
	gs.calibrated=true
	gs.auto_resolution=false
	gs.set_preset(2)
	var session=load("res://scripts/cases/case_session.gd")
	session.pending_case=load("res://scripts/cases/nc_generator.gd").from_code(code)
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	while true:
		await get_tree().process_frame
		game=get_tree().current_scene
		if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
	await frames(15)
	game._intro._take()
	await frames(16)
	var p=game.player
	var d=game.dread
	d._next_event=1e9
	d.storm._next=1e9
	p.set_flashlight(true)
	print("BEGIN FILM ",code," ",Engine.get_frames_drawn()," ",get_viewport().get_texture().get_size())
	var start:Vector3=p.position
	var initial:float=p.rotation.y
	Input.action_press("move_forward")
	for i in 66:
		p.rotation.y=initial+.13*sin(PI*i/66.0)
		await get_tree().process_frame
	Input.action_release("move_forward")
	print("WALK ",start.distance_to(p.position))
	for i in 48:
		p.rotation.y=initial+.43*sin(PI*i/48.0)
		await get_tree().process_frame
	await action("journal")
	await frames(39)
	print("COMPUTER ",game.desk.visible)
	await shot("computer")
	await frames(15)
	await action("ui_cancel")
	await frames(13)
	if game.file.c.pavilion!="prijem":
		var h=game.level.public_hall
		await stand(h.to_global(Vector3(.05,0,h.depth-2.42)),h.to_global(Vector3(-.66,1.55,3.8)))
	else:
		await stand(Vector3(8.7,0,11.9),Vector3(5.9,1.52,1.9))
	initial=p.rotation.y
	Input.action_press("move_forward")
	for i in 82:
		p.rotation.y=initial+.105*sin(PI*i/82.0)
		await get_tree().process_frame
	Input.action_release("move_forward")
	for i in 42:
		p.rotation.y=initial-.39*(1.0-cos(PI*i/42.0))
		await get_tree().process_frame
	var window:Dictionary={}
	for candidate in d.storm.windows:
		if game.file.c.pavilion=="hudba" and not candidate.has("glazing"):continue
		var c:Vector3=candidate.centre
		var o:Vector3=candidate.outward
		if d.storm._inside(c-o*2.4) and (window.is_empty() or c.distance_to(p.position)<p.position.distance_to(window.centre)):
			window=candidate
	if not window.is_empty():
		var centre:Vector3=window.centre
		var normal:Vector3=window.outward
		await stand(centre-normal*2.55+normal.cross(Vector3.UP)*1.18,centre-Vector3.UP*.19)
		await frames(18)
		p.set_flashlight(false)
		await frames(30)
		await shot("window-unlit")
		d.storm.strike(1.0,window)
		await shot("flash")
		await frames(104)
		p.set_flashlight(true)
		await frames(11)
		print("LIGHTNING ",centre)
	var props:Array=d._props.duplicate()
	props.reverse()
	for b in props:
		if not b.has_meta("away"):continue
		var pos:Vector3=b.global_position
		var away:Vector3=b.get_meta("away")
		await stand(pos+away*2.5+away.cross(Vector3.UP)*.38,pos+away*.35)
		await frames(29)
		await shot("standing")
		d._drop_prop(b)
		await frames(12)
		await shot("fall")
		await frames(137)
		await shot("settled")
		print("IMPACT ",b.get_meta("impacts",0)," at ",b.global_position)
		await frames(27)
		break
	print("FILM END ",Engine.get_frames_drawn())
	gs.quit_game()
