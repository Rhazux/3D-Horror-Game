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
		get_viewport().get_texture().get_image().save_jpg(log_dir.path_join(name+".jpg"),.92)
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
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	while true:
		await get_tree().process_frame
		window=get_tree().current_scene
		if window and window.get("_ready_done") and window._intro.visible and not window._intro._locked:break
	recordFile=window.file
	desk=window.desk
	# An existing save may point straight at the old terminal.
	window._intro._take()
	await wait_ticks(12)
	await key(KEY_J)
	await get_tree().create_timer(.45).timeout
	expect(desk.visible,"J opens")
	await click("Field tools")
	await click("Laboratory")
	expect(desk.mode=="terminal" and desk._tab=="lab","laboratory")
	await snap("empty")
	await click("Back to journal")
	expect(desk.mode=="journal" and desk._tab=="tools","mouse back to field tools")
	await click("Laboratory")
	await key(KEY_BACKSPACE)
	expect(desk.mode=="journal" and desk._tab=="tools","key back to field tools")
	await click("Laboratory")
	await key(KEY_J)
	await get_tree().create_timer(.36).timeout
	expect(not desk.visible and not window.pause.is_open,"closed without pause")
	await key(KEY_J)
	await get_tree().create_timer(.42).timeout
	expect(desk.visible and desk.mode=="journal" and desk._tab=="tools","J returns to book")
	await click("Evidence")
	await snap("book")
	await click("Final Report")
	expect(desk._tab=="zaver","report")
	recordFile.set_draft("who",recordFile.c.persons[0].id)
	var draft=recordFile.draft.duplicate(true)
	await wait_ticks(4)
	await click("Back to journal")
	expect(recordFile.draft==draft and desk._tab=="dukazy","draft retained")
	await click("Field tools")
	await click("Laboratory")
	await click("Open field guide")
	expect(desk._tab=="help","guide")
	await click("Field tools")
	await click("Laboratory")
	await click("Review evidence")
	expect(desk._tab=="dukazy","evidence")
	for e in recordFile.c.evidence:
		if e.kind in ["sample","print","doc","tape"]:recordFile.collect(e.id,e.room,0)
	await wait_ticks(6)
	await click("Field tools")
	await click("Laboratory")
	var samples=recordFile.display_evidence().filter(func(e):return e.kind in ["sample","print"])
	if samples.size()>0:
		await click(tr("journal.process"))
		expect(recordFile.processed.has(desk._trace),"processed")
		await click(tr("journal.compare"))
		expect(recordFile.lab_results.size()>0,"compared")
		await snap("comparison")
		await click("Cite pair")
		expect(recordFile.draft.support.size()==2 and desk._trace in recordFile.draft.support,"pair cited")
		await snap("pair")
		await key(KEY_BACKSPACE)
		expect(desk.mode=="journal","back after cite")
		await click("Final Report")
		await press("page/2")
		await snap("review")
		await key(KEY_BACKSPACE)
	var player=window._player_ui
	var tapes=player.recordings()
	if tapes.size()>1:
		player.open_player(tapes[0].id)
		var clocks=[]
		for tape in tapes:
			player._load_deck(0,tape.id)
			var deck=player._decks[0]
			clocks.append(deck.rec.start-tape.recording.start)
			for i in tape.recording.events.size():
				expect(deck.rec.start+deck.rec.events[i].t==tape.recording.start+tape.recording.events[i].t,"absolute time")
			for i in deck.rec.events.size():
				player._next_change(deck)
				if deck.ui.sound.text!="":break
			await wait_ticks(3)
			await click("Add Time",player)
		expect(clocks[0]!=clocks[1],"unrelated tape starts")
		await snap("recorder")
		player.close_player()
	print("NAV144 failures ",fails," samples ",samples.size()," comparisons ",recordFile.lab_results.size()," tapes ",tapes.size())
	if fails>0:get_tree().quit(1)
	else:state.quit_game()

func click(text:String, panel=null):
	await wait_ticks(5)
	if panel==null:panel=desk
	for b in panel.find_children("*","Button",true,false):
		if not b.is_visible_in_tree() or not b.text.contains(text):continue
		if text==tr("journal.compare") and b.text!=text:continue
		var at=b.get_global_rect().get_center()
		print("INPUT ",text," at ",at," on ",b.text)
		var motion=InputEventMouseMotion.new()
		motion.position=at
		get_tree().root.push_input(motion,true)
		await wait_ticks(2)
		if not is_instance_valid(b): print("REBUILT ",text);return
		print("HOVER ",get_viewport().gui_get_hovered_control()," wanted ",b)
		for down in [true,false]:
			var ev=InputEventMouseButton.new()
			ev.pressed=down
			ev.button_index=MOUSE_BUTTON_LEFT
			ev.position=at
			ev.global_position=at
			get_tree().root.push_input(ev,true)
			await wait_ticks(2)
		await wait_ticks(4)
		return
	expect(false,"missing "+text)
