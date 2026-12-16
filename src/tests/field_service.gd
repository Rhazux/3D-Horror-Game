extends Node
const G:=preload("res://scripts/cases/nc_gen_v8.gd")
var dest:=""
var scene
func _ready():
	if DataDir.is_default():get_tree().quit(4);return
	process_mode=Node.PROCESS_MODE_ALWAYS
	var map:=1
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--dest="):dest=arg.trim_prefix("--dest=")
		if arg.begins_with("--map="):map=int(arg.trim_prefix("--map="))
	var c:=G.generate_new(map,0,0)
	c._new_dispatch=true
	CaseSession.pending_case=c
	get_tree().create_timer(100).timeout.connect(get_tree().quit.bind(4))
	call_deferred("test")

func snap(tag:String):
	await get_tree().create_timer(.47).timeout
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(dest+"/"+tag+".jpg",.96)

func test():
	var stage=load("res://scenes/case_game.tscn").instantiate()
	get_tree().root.add_child(stage)
	get_tree().current_scene=stage
	while not stage._ready_done or not stage._intro.visible:await get_tree().process_frame
	print("STAGE ",stage.file.c.code," ",stage.file.field_lead()," / ",stage.level.evidence_nodes.size())
	await snap("intro")
	stage._intro.taken.emit()
	stage._intro.hide()
	await get_tree().create_timer(.8).timeout
	for id in ["entry","service_audio","station_O","station_X"]:
		if not stage.file.c.route_graph.has(id):continue
		if not stage.level.evidence_nodes.has(id):print("MISSING ",id);get_tree().quit(8);return
		if id.begins_with("station"):stage.player.flashlight_on=true
		print("USE ",id," ",stage.level.evidence_nodes[id].global_position)
		stage._on_used(id)
		for frame in 1600:
			if stage.file.has(id) and (stage.desk.visible or stage._player_ui.visible):break
			await get_tree().process_frame
		print("OPEN ",id," ",stage.file.has(id)," ",stage.desk.visible," ",stage._player_ui.visible)
		if not stage.file.has(id):get_tree().quit(5);return
		if id=="service_audio":
			var panel=stage._player_ui.conversation
			panel.seek(14900,true)
			await get_tree().create_timer(2.35).timeout
			await snap(id)
			panel.transcript(true)
			panel.choose(7 if stage.file.c.record_scene=="intercom" else 2)
			panel.quote()
			panel.save_note("What changed?")
			stage._player_ui.close_player()
		else:
			await snap(id)
			stage.file.mark_read(id)
			stage.file.note_reverse(id)
			stage._desk_closed()
			stage.desk.hide()
		await get_tree().create_timer(.67).timeout
	print("STAGE PASSED ",stage.file.c.code)
	get_tree().quit(0)
