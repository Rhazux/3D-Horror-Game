extends Node
## The same equipment, route and wall in baseline and candidate Windows builds.
var failed := false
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
	get_window().size=Vector2i(1280,720)
	await get_tree().create_timer(1.0).timeout
	game.dread._next_event=999.
	game.dread.storm._next=999.
	game.hud._title_bg.hide()
	game.hud._title.hide()
	game.hud._msg.hide()
	await snap("arrival")
	for id in [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_1]:
		keypress(id)
		for frame in 26:await get_tree().process_frame
		await snap("slot-"+str(id-KEY_1+1))
	keypress(KEY_TAB)
	for frame in 5:await get_tree().process_frame
	await snap("open-tray")
	keypress(KEY_TAB)
	for frame in 165:await get_tree().process_frame
	await snap("idle")
	for aspect:Vector2i in [Vector2i(1024,768),Vector2i(1920,1080)]:
		get_window().size=aspect
		keypress(KEY_2)
		for i in 12:await get_tree().process_frame
		keypress(KEY_1)
		for i in 28:await get_tree().process_frame
		await snap("tray-%dx%d"%[aspect.x,aspect.y])
		keypress(KEY_TAB)
		for i in 8:await get_tree().process_frame
		await snap("open-%dx%d"%[aspect.x,aspect.y])
		keypress(KEY_TAB)
	print("TRAY COMPLETE errors ",int(failed))
	gs.quit_game(1 if failed else 0)
func keypress(code:int)->void:
	for down in [true,false]:
		var ev:=InputEventKey.new()
		ev.physical_keycode=code
		ev.keycode=code
		ev.pressed=down
		get_viewport().push_input(ev,true)
func snap(id:String)->void:
	await RenderingServer.frame_post_draw
	var game=get_tree().current_scene
	var grip=game.held_model
	var pixel=get_viewport().get_texture().get_image()
	pixel.save_jpg(out.path_join(id+".jpg"),.93)
	var label:Label=game.hud._case_status
	var font:=label.get_theme_font("font")
	var text_size:=font.get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size"))
	var ink:=Rect2(label.global_position,text_size)
	if ink.intersects(game.kit.get_global_rect()):
		failed=true
		print("FAIL STATUS OVERLAP ",id," ",ink," ",game.kit.get_global_rect())
	print("SLOT ",id," ",grip.tool," ",game.kit.active," dashboard ",game.kit.size," viewport ",get_viewport().get_visible_rect().size)
