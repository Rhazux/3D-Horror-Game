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
	var session=load("res://scripts/cases/case_session.gd")
	var gen=load("res://scripts/cases/nc_generator.gd")
	var base:=-1
	var streams:=[]
	for i in 5:
		await frames(32)
		var room=get_tree().current_scene
		if room==null or not room.get("world"):push_error("No office");get_tree().quit(4);return
		var active:=0
		for type in ["AudioStreamPlayer","AudioStreamPlayer3D"]:
			for player in get_tree().root.find_children("*",type,true,false):
				if player.playing and player.stream:active+=1
		streams.append(active)
		print("CYCLE ",i," office streams ",active," nodes ",get_tree().get_node_count()," resources ",Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))
		if base<0:base=active
		if active>base+1:push_error("Lingering sound");get_tree().quit(5);return
		if i==4:break
		for page in ["dry","wall","board","practice"]:
			room.open_station(page)
			await frames(3)
			room.close_page()
			await frames(3)
		session.pending_case=gen.from_code(["N113-AFUXB-A","N213-AFUXF-A","N313-AFUXK-A","N413-AFUXP-A"][i])
		gs.change_scene("res://scenes/case_game.tscn")
		var game
		for tick in 2400:
			await frames(1)
			game=get_tree().current_scene
			if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
		game._intro._take()
		await frames(36)
		if i==0:
			var f=game.file
			for id in ["ohledani","soupis"]:
				f.collect(id,f.ev(id).room,1.)
			var tip=game.desk._field_hint(2)
			print("HINT ",tip," TOTAL ",f.record_total())
			if not tip.contains("cassette") or not tip.contains("table") or not tip.contains("southeast") or f.record_total()!=20:
				push_error("Location or count mismatch")
				get_tree().quit(4)
				return
		for page in game.desk.BOOK_PAGES:
			game.desk.open_desk("journal","")
			game.desk._tab=page
			game.desk._redraw()
			await frames(4)
			game.desk.close_desk()
			await frames(4)
		print("RETURN ",i)
		game._shelve()
		for tick in 1200:
			await frames(1)
			var r=get_tree().current_scene
			if r and r.get("world"):break
	print("LIFECYCLE PASS ",streams)
	gs.quit_game()
