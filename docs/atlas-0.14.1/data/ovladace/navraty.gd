extends Node
## One Windows process; isolated user data and actual transitions to/from the office.
const CODES=["N113-AAA8T-A","N213-AD4CK-A","N313-AD885-A","N413-AED43-A"]
func _ready()->void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	if not OS.get_cmdline_user_args().has("--loop-qa"):return
	test.call_deferred()

func frames(n:int)->void:
	for i in n:await get_tree().process_frame

func sample(stage:String,n:int)->void:
	print("SAMPLE ",stage," ",n," ",int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))," ",int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))," ",int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))," ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED))

func test()->void:
	var state=get_node("/root/GameState")
	state.calibrated=true
	state.auto_resolution=false
	var session=load("res://scripts/cases/case_session.gd")
	await frames(15)
	for i in 12:
		var code:String=CODES[i%4]
		session.pending_case=load("res://scripts/cases/nc_generator.gd").from_code(code)
		get_tree().change_scene_to_file("res://scenes/case_game.tscn")
		var game:Node
		while true:
			await get_tree().process_frame
			game=get_tree().current_scene
			if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
		game._intro._take()
		await frames(24)
		game.player.set_flashlight(true)
		game.desk.open_desk("journal")
		await frames(14)
		game.desk.close_desk()
		await frames(8)
		game._autosave()
		sample("field",i)
		get_tree().paused=false
		get_tree().change_scene_to_file("res://scenes/records_office.tscn")
		await frames(48)
		if not get_tree().current_scene.get("world"):
			push_error("Office failed to load")
			get_tree().quit(1)
			return
		sample("office",i)
	print("LOOP PASS")
	state.quit_game()
