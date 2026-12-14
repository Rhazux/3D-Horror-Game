extends Node
## Technical lifecycle test, not a player route. Runs exclusively with a scratch profile.
func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	drive.call_deferred()

func frames(n):
	for i in n:await get_tree().process_frame

func drive():
	var gs=get_node("/root/GameState")
	gs.calibrated=true
	gs.set_preset(2)
	gs.auto_resolution=false
	gs.apply_settings()
	Engine.max_fps=36
	var session=load("res://scripts/cases/case_session.gd")
	var gen=load("res://scripts/cases/nc_generator.gd")
	var base:=-1
	var streams:=[]
	var target:=0
	var last_epoch:=0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--duration="):target=int(arg.trim_prefix("--duration="))*1000
	if not Array(OS.get_cmdline_user_args()).any(func(x):return x.begins_with("--data-dir=")):
		get_tree().quit(4)
		return
	var started:=Time.get_ticks_msec()
	for i in 512:
		await frames(32)
		var room=get_tree().current_scene
		if room==null or not room.get("world"):push_error("No office");get_tree().quit(4);return
		var active:=0
		for type in ["AudioStreamPlayer","AudioStreamPlayer3D"]:
			for player in get_tree().root.find_children("*",type,true,false):
				if player.playing and player.stream:active+=1
		streams.append(active)
		print("USAGE ",i," viewports ",get_tree().root.find_children("*","Viewport",true,false).size()," vram ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)," tex ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)," draws ",int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		print("CYCLE ",i," office streams ",active," nodes ",get_tree().get_node_count()," resources ",Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))
		if base<0:base=active
		if active>base+1:push_error("Lingering sound");get_tree().quit(5);return
		var entries:Array=session.archive()
		print("ARCHIVE ",entries.size()," age ",Time.get_ticks_msec()-started," ms, fps ",Engine.get_frames_per_second())
		if entries.size()!=i:push_error("archive size");get_tree().quit(6);return
		if i>=32 and Time.get_ticks_msec()-started>=target:break
		if i>32:
			while Time.get_ticks_msec()-last_epoch<70000:
				await frames(24)
		last_epoch=Time.get_ticks_msec()
		for page in ["dry","wall","board","practice","archive"]:
			room.open_station(page)
			await frames(3)
			room.close_page()
			await frames(3)
		session.pending_case=gen.from_code(["N114-AFUXB-A", "N124-AFUXC-A", "N134-AFUXD-A", "N144-AFUXE-A", "N214-AFUXF-A", "N224-AFUXG-A", "N234-AFUXH-A", "N244-AFUXJ-A", "N314-AFUXK-A", "N324-AFUXL-A", "N334-AFUXM-A", "N344-AFUXN-A", "N414-AFUXP-A", "N424-AFUXQ-A", "N434-AFUXR-A", "N444-AFUXS-A"][(i%4)*4+(i/4)%4])
		gs.change_scene("res://scenes/case_game.tscn")
		var game
		for tick in 2400:
			await frames(1)
			game=get_tree().current_scene
			if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
		game._intro._take()
		await frames(36)
		for page in game.desk.BOOK_PAGES:
			game.desk.open_desk("journal","")
			game.desk._tab=page
			game.desk._redraw()
			await frames(4)
			game.desk.close_desk()
			await frames(4)
		print("RETURN ",i)
		await game.store_photo("")
		if game.file.field_photos.is_empty():push_error("no photo");get_tree().quit(8);return
		game._submit()
		await frames(20)
		if not game.report.get("archive_ok",false):push_error("archive error");get_tree().quit(9);return
		game._on_result_action("menu")
		for tick in 1200:
			await frames(1)
			var r=get_tree().current_scene
			if r and r.get("world"):break
	if streams.size()<33 or Time.get_ticks_msec()-started<target:push_error("insufficient duration");get_tree().quit(10);return
	print("LIFECYCLE PASS ",streams)
	gs.quit_game()
