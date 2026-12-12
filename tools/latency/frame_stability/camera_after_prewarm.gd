extends Node
## Verify the production first-person camera and portable journal after graphical prewarming.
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
	var checks := {}
	var vp=get_viewport()
	checks["intro"]=vp.get_camera_3d()==game.player.cam
	checks["intro_camera"]=str(vp.get_camera_3d().get_path())
	game._intro._take()
	for i in 12:await get_tree().process_frame
	checks["after_accept"]=vp.get_camera_3d()==game.player.cam
	checks["accept_camera"]=str(vp.get_camera_3d().get_path())
	checks["desk_hidden"]=not game.desk.visible
	checks["restored"]=game.desk.mode=="journal" and not game.desk._opened
	var keep:float=game.player.rotation.y
	game.player.rotation.y+=0.7
	await get_tree().physics_frame
	for i in 3:await get_tree().process_frame
	checks["turn_delta_rad"]=absf(angle_difference(keep,game.player.rotation.y))
	checks["after_turn"]=vp.get_camera_3d()==game.player.cam
	game.desk.open_desk("journal")
	for i in 3:await get_tree().process_frame
	checks["book_visible"]=game.desk.visible and game.desk.mode=="journal"
	game.desk.open_desk("terminal")
	for i in 3:await get_tree().process_frame
	checks["lab_visible"]=game.desk.visible and game.desk.mode=="terminal" and game.desk._tab=="lab"
	game.desk._return_to_book()
	for i in 3:await get_tree().process_frame
	checks["back_to_book"]=game.desk.visible and game.desk.mode=="journal"
	game.desk.close_desk()
	for i in 3:await get_tree().process_frame
	checks["after_stow"]=vp.get_camera_3d()==game.player.cam
	checks["after_stow_camera"]=str(vp.get_camera_3d().get_path())
	print("WARM_CAMERA_QA ", JSON.stringify(checks))
	gs.quit_game()
