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
	var cfg={
		"N113-AAA8T-A":[Vector3(11.57,1.05,-6.47),Vector3(13.71,.41,-7.95)],
		"N113-AAG6L-A":[Vector3(17.42,1.05,5.63),Vector3(19.49,.34,4.0)],
		"N213-AAG6Q-A":[Vector3(4.72,1.02,6.65),Vector3(6.34,.73,8.48)]}
	var gs=get_node("/root/GameState")
	gs.calibrated=true;gs.set_preset(2);gs.fullscreen=false;gs.window_resolution=Vector2i(1280,720);gs.apply_settings()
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
	var cam=Camera3D.new();game.add_child(cam);cam.fov=65;cam.current=true
	var light=SpotLight3D.new();cam.add_child(light);light.light_energy=3.0;light.spot_range=9.;light.spot_angle=40.;light.shadow_enabled=true
	var pair:Array=cfg[code];cam.global_position=pair[0];cam.look_at(pair[1])
	for i in 45:await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(out.path_join("view.jpg"),.96)
	print("FIXED VIEW ",code," ",cam.global_position," -> ",pair[1])
	gs.quit_game()
