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
	lamp.top_level=true
	game.hud.hide()
	if is_instance_valid(game.held_model):game.held_model.hide()
	game.player.set_controls(false)
	get_tree().paused=true
	var base:=Vector3(8.781,1.58,7.265)
	var target:=Vector3(12.527,1.42,-2.007)
	cam.global_position=base
	cam.look_at(target)
	lamp.global_transform=cam.global_transform
	for i in 60:await get_tree().process_frame
	await still("counter-before")
	game.dread.storm._rng.seed=470071
	game.dread.storm.strike(1.,game.dread.storm._window_near_camera())
	if not game.dread.storm._busy:push_error("Missing lightning");return
	await still("counter-flash")
	get_tree().paused=false
	while game.dread.storm._busy:await get_tree().process_frame
	get_tree().paused=true
	await still("counter-after")
	for i in 40:
		cam.global_position=base.lerp(Vector3(11.075,1.58,11.352),i/39.)
		cam.look_at(target.lerp(Vector3(9.442,1.42,1.486),i/39.))
		cam.rotate_y(.32*sin(TAU*i/39.))
		lamp.global_transform=cam.global_transform
		for j in 2:await get_tree().process_frame
		await frame_record("pan",i)
	var doors=game.level.doors.values().filter(func(d):return not d.locked and not d.is_open and not d.interact_override.is_valid())
	doors.sort_custom(func(a,b):return a.handle_pos().distance_squared_to(base)<b.handle_pos().distance_squared_to(base))
	var door=doors[0]
	var tf:Transform3D=door.global_transform
	var mid:Vector3=tf*Vector3(door.slab().x*.5,1.22,0)
	var nz:=tf.basis.z.normalized()
	var nx:=tf.basis.x.normalized()
	var sign_side=1. if (base-mid).dot(nz)>0. else -1.
	cam.global_position=mid+nz*2.35*sign_side+nx*.40+Vector3.UP*.35
	cam.look_at(mid)
	lamp.global_transform=cam.global_transform
	await still("door-closed")
	get_tree().paused=false
	door.interact(cam)
	for i in 40:
		for j in 2:await get_tree().process_frame
		await frame_record("door",i)
	get_tree().paused=true
	await still("door-open")
	print("DOOR_RECORDED ",door.name," ",door.is_open," ",door._pivot.rotation_degrees.y," ",cam.global_position)
	get_tree().paused=false
	gs.quit_game()

func still(tag:String):
	for i in 45:await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img:=get_viewport().get_texture().get_image()
	if img.save_png(out.path_join(tag+".png"))!=OK:push_error("PNG "+tag)
	print("CAPTURE ",tag," ",img.get_size())

func frame_record(tag:String,i:int):
	await RenderingServer.frame_post_draw
	var img:=get_viewport().get_texture().get_image()
	img.resize(960,540,Image.INTERPOLATE_LANCZOS)
	if img.save_jpg(out.path_join("%s-%03d.jpg"%[tag,i]),.94)!=OK:push_error("JPG "+tag)
