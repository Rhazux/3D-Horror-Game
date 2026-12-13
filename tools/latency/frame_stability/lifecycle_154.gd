extends Node
## Technical lifecycle test. No solution inspection or profile reuse outside QA.
func _ready():
	process_mode=PROCESS_MODE_ALWAYS
	run.call_deferred()

func frames(n):
	for i in n:await get_tree().process_frame

func run():
	var gs=get_node("/root/GameState")
	gs.calibrated=true
	var session=load("res://scripts/cases/case_session.gd")
	var gen=load("res://scripts/cases/nc_generator.gd")
	var issues:=0
	var rooms: Array[WeakRef]=[]
	await frames(24)
	for i in 12:
		var code=["N413-AED43-A","N113-AAA8T-A","N413-AED43-A","N213-AD4CK-A","N413-AED43-A","N313-AD885-A"][i%6]
		session.pending_case=gen.from_code(code)
		var start=Time.get_ticks_msec()
		gs.change_scene("res://scenes/case_game.tscn")
		var game
		while true:
			await get_tree().process_frame
			game=get_tree().current_scene
			if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
		game._intro._take()
		await frames(50)
		var voice=game.level._room_ambience
		if code.begins_with("N4") and not is_instance_valid(voice):issues+=1
		if is_instance_valid(voice):
			rooms.append(weakref(voice))
			print("SOURCE ",code," ",voice.stream.resource_path," ",voice.stream.get_instance_id()," playback ",voice.playing)
		var duration=Time.get_ticks_msec()-start
		gs.change_scene("res://scenes/records_office.tscn")
		await get_tree().scene_changed
		await frames(70)
		var office=get_tree().current_scene
		office.open_station("archive")
		await frames(36)
		var live=rooms.filter(func(ref):return ref.get_ref()!=null).size()
		if live or office.page==null:issues+=1
		print("CYCLE ",i," ",code," ",duration," voices ",live," nodes ",Performance.get_monitor(Performance.OBJECT_NODE_COUNT)," resources ",Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)," orphans ",Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)," process ",Performance.get_monitor(Performance.TIME_PROCESS))
		office.close_page()
		await frames(12)
	print("SOAK errors ",issues)
	gs.quit_game(issues)
