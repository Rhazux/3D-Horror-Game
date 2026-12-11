extends Node
# White-box UI regression; intentionally separate from player-only attempts.
var log_dir: String
var code: String
var window
var recordFile
var desk
var fails:=0
var gui:bool
func _ready():
	process_mode=PROCESS_MODE_ALWAYS
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):log_dir=arg.substr(6)
		if arg.begins_with("--solve="):code=arg.substr(8)
	gui=DisplayServer.get_name()!="headless"
	run.call_deferred()
func expect(yes,what):
	if not yes:
		print("FAIL ",what)
		fails+=1
func wait_ticks(n):
	for i in n:await get_tree().process_frame
func snap(name):
	await wait_ticks(5)
	if gui:
		await get_tree().create_timer(.38).timeout
		if gui:get_viewport().get_texture().get_image().save_jpg(log_dir.path_join(name+".jpg"),.92)
func key(code_):
	for down in [true,false]:
		var ev:=InputEventKey.new()
		ev.device=0
		ev.keycode=code_
		ev.physical_keycode=code_
		ev.pressed=down
		get_tree().root.push_input(ev,true)
		await wait_ticks(2)
func press(id):
	for b in desk._crt_body.find_children("*","Button",true,false):
		if b.get_meta("report_action","")==id:
			b.grab_focus()
			for down in [true,false]:
				var event:=InputEventAction.new()
				event.action="ui_accept"
				event.pressed=down
				get_tree().root.push_input(event,true)
				await wait_ticks(2)
			await wait_ticks(3)
			return true
	expect(false,"missing action "+id)
	return false
func run():
	await wait_ticks(4)
	var state=get_node("/root/GameState")
	state.calibrated=true
	state.text_large="--large" in OS.get_cmdline_user_args()
	state.set_preset(2)
	state.auto_resolution=false
	state.fullscreen=false
	state.window_resolution=Vector2i(1600,900)
	state.apply_settings()
	var session=load("res://scripts/cases/case_session.gd")
	session.pending_case=load("res://scripts/cases/nc_generator.gd").from_code(code)
	var level_scene=load("res://scenes/case_game.tscn").instantiate()
	get_tree().root.add_child(level_scene)
	get_tree().current_scene=level_scene
	var ticks:=0
	while true:
		ticks+=1
		if ticks==900:print("TIMEOUT ",get_tree().current_scene);state.quit_game();return
		await get_tree().process_frame
		window=get_tree().current_scene
		if window and window.get("_ready_done") and window._intro.visible and not window._intro._locked:break
	recordFile=window.file
	desk=window.desk
	window._intro._take()
	window.dread._next_event=999.0
	await wait_ticks(6)
	for tool in ["print","sample","tweezers","lift_tape"]:
		window._equip(tool)
		await shot(tool)
	window._equip("")
	window._open("terminal")
	await get_tree().create_timer(.4).timeout
	await shot("terminal")
	await key(KEY_J)
	await get_tree().create_timer(.3).timeout
	await key(KEY_J)
	await get_tree().create_timer(.36).timeout
	await shot("book")
	print("REOPEN ",desk.mode," ",desk._tab)
	desk.close_desk()
	var cam:=Camera3D.new()
	window.add_child(cam)
	cam.fov=61
	cam.current=true
	var light:=SpotLight3D.new()
	cam.add_child(light)
	light.light_energy=2.5
	light.spot_range=6
	light.spot_angle=42
	for pair in [["drums",Vector3(31.0,1.57,4.45),Vector3(32.92,.53,2.67)],["plant",Vector3(11.1,1.53,12.05),Vector3(13.48,1.0,13.18)]]:
		cam.global_position=pair[1]
		cam.look_at(pair[2])
		await shot(pair[0])
	print("VIEWS COMPLETE")
	state.quit_game()
func shot(n):
	await wait_ticks(6)
	if gui:await RenderingServer.frame_post_draw
	if gui:get_viewport().get_texture().get_image().save_jpg(log_dir.path_join(n+".jpg"),.95)
