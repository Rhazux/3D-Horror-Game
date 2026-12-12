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
	var views:Dictionary
	if code.begins_with("N1"):
		views={"counter":[Vector3(8.781,1.58,7.265),Vector3(12.527,1.42,-2.007)],"corridor":[Vector3(6.03,1.62,2.1),Vector3(5.95,1.46,-18.0)],"ward":[Vector3(2.58,1.53,1.81),Vector3(-1.5,.72,-3.91)]}
	else:
		var start:Vector3=game.player.cam.global_position
		var forward:Vector3=-game.player.cam.global_basis.z
		views={"chapel":[start,start+forward*4.],"nave":[start+forward*3.,start+forward*7.]}
	for name in views:
		cam.global_position=views[name][0]
		cam.look_at(views[name][1])
		lamp.global_transform=cam.global_transform
		for mode in ["high","overdraw","occluders"]:
			vp.debug_draw=Viewport.DEBUG_DRAW_OVERDRAW if mode=="overdraw" else (Viewport.DEBUG_DRAW_OCCLUDERS if mode=="occluders" else Viewport.DEBUG_DRAW_DISABLED)
			for i in 12:await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var img:Image=vp.get_texture().get_image()
			if img.save_png(out.path_join(name+"-"+mode+".png"))!=OK:push_error("Unable to capture "+mode)
	vp.debug_draw=Viewport.DEBUG_DRAW_DISABLED
	for _cleanup in 4:await get_tree().process_frame
	get_tree().paused=false
	gs.quit_game()
