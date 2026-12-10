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
	await snap("intro")
	window._intro._take()
	await wait_ticks(8)
	window._open("journal")
	desk.mode="journal"
	desk._tab="help"
	desk._redraw()
	await snap("plan")
	var survey
	for item in desk._right.get_children():
		if item.has_method("survey"):survey=item
	expect(survey!=null,"plan exists")
	if survey:
		var seen:={}
		for title in survey.names:
			expect(not seen.has(title),"duplicate name "+title)
			seen[title]=true
		for idx in survey.names.size():
			var route=survey.directions(idx)
			expect(not survey.route.is_empty(),"route "+survey.names[idx]+" "+route)
		survey.directions(1)
		await snap("route")
		print("PLAN ",code," ",survey.names," DOORS ",survey.openings.size())
		expect(seen.size()>=15,"number of rooms")
	var list: Array=[]
	var refs: Array=[]
	var count:=0
	var first_doc:=""
	var blood:=""
	var fingerprints:=""
	for id in window.level.evidence_nodes:
		var physical=window.level.evidence_nodes[id]
		var e=recordFile.display_ev(id)
		if e.kind in ["terminal","phone","seat"]:continue
		if e.kind=="doc" and first_doc=="":first_doc=id
		if e.kind=="sample":blood=id
		if e.kind=="print":fingerprints=id
		if id=="soupis":expect(not e.has("field_location"),"attendance on duty desk")
		if e.kind in ["doc","sample","print","photo","tape","trait"]:
			expect(physical.ticket!=null,"paper tab "+id)
			expect(physical.get_prompt()!="","has prompt")
			physical.collected=true
			expect(physical.get_prompt()=="Review evidence","filed state")
		recordFile.collect(id,e.room,1+count)
		count+=1
		list.append(id)
		print("FILED ",e.kind," ",desk._where(e)," ",e.get("spot_label",""))
	expect(count>5,"fixture records")
	desk.close_desk()
	await wait_ticks(5)
	var deck=window._player_ui
	var tapes=deck.recordings()
	if not tapes.is_empty():
		var tape=tapes[0].id
		window.open_player(tape)
		await snap("deck")
		expect(not recordFile.unread.has(tape),"tape read")
		var close
		for b in deck.find_children("*","Button",true,false):
			if b.text=="Close (X)":close=b
		expect(close!=null,"close caption")
		if close:close.grab_focus()
		await key(KEY_ESCAPE)
		expect(deck.visible and not window.pause.is_open and get_tree().paused,"Esc consumed")
		await key(KEY_X)
		expect(not deck.visible and not window.pause.is_open and window._can_act(),"X returns to field")
		await key(KEY_ESCAPE)
		expect(window.pause.is_open,"field Esc still works")
		await key(KEY_ESCAPE)
		window._open("journal",tape)
		await wait_ticks(25)
		desk._flip=true
		desk.player_requested.emit(tape)
		await wait_ticks(3)
		await key(KEY_X)
		expect(not deck.visible and desk.visible and not window.pause.is_open and desk._sel==tape and desk._flip,"X restores card")
		desk.close_desk()
		window.open_player(tape)
		await wait_ticks(4)
		for b in deck.find_children("*","Button",true,false):
			if b.text=="Close (X)":b.pressed.emit()
		expect(not deck.visible and window._can_act(),"mouse close")
		print("DECK ",code," X Esc card mouse failures ",fails)
	window._open("journal")
	await wait_ticks(25)
	desk._read_source(first_doc)
	await snap("evidence")
	desk._category="Documents"
	desk._state="Opened"
	desk._filter=desk._where(recordFile.display_ev(first_doc))
	desk._redraw()
	await snap("filtered")
	desk._turned[first_doc]=true
	desk._flip=true
	desk.remember()
	expect(recordFile.terminal_view.turned.has(first_doc),"reverse persisted")
	desk._read_source("soupis")
	desk._turned.soupis=true
	recordFile.toggle_support("soupis")
	desk._state="Cited"
	desk._redraw()
	await snap("citation")
	desk._reset_filters()
	desk._tab="osa"
	desk._timeline_source="soupis"
	var before=recordFile.timeline_notes.size()
	desk._redraw()
	await wait_ticks(3)
	var edits=desk._right.find_children("*","LineEdit",false,false)
	expect(edits.size()==2,"two visible Timeline entries")
	if edits.size()>=2:
		edits[0].text="21:07"
		edits[1].text="Compare the two entries"
		for child in desk._right.get_children():
			if child is Button and not child is OptionButton:
				print("ADD ",child.text," ",desk._timeline_source)
				child.pressed.emit()
				break
	print("NOTES ",recordFile.timeline_notes)
	for child in desk._right.get_children():
		if child is Label:print("NOTE LABEL ",child.text)
	expect(recordFile.timeline_notes.size()==before+1 and recordFile.timeline_notes.back().get("source_id")=="soupis","linked note")
	await snap("timeline")
	desk._tab="podezreli"
	desk._redraw()
	await snap("people")
	for trace in [blood,fingerprints]:
		if trace=="":continue
		var kind=recordFile.trace_kind(trace)
		for who in recordFile.references(kind):
			recordFile.lab_compare_ref(trace,who)
			break
		desk.mode="terminal"
		desk._tab="lab"
		desk._trace=trace
		desk._redraw()
		await snap("sample" if trace==blood else "print")
		var checked_rows:=0
		for row in desk._crt_body.find_children("*","HBoxContainer",true,false):
			if not row.has_meta("reference_row"):continue
			checked_rows+=1
			var outer=row.get_parent().get_parent().get_global_rect()
			for col in row.get_children():
				expect(col.get_global_rect().end.x<=outer.end.x+1,"lab column clipped")
		expect(checked_rows==recordFile.references(kind).size(),"lab reference rows")
		print("LAB ",trace," rows ",checked_rows," failures ",fails)
	desk.mode="terminal"
	desk._tab="zaver"
	desk._redraw()
	await snap("report")
	for dim in recordFile.dims():
		await press("question/"+dim)
		if dim=="item":await snap("objects")
		var candidate:=""
		for b in desk._crt_body.find_children("*","Button",true,false):
			if b.has_meta("answer"):
				expect(not b.text.begins_with("item.") and not b.text.is_empty(),"translated choice")
				if candidate=="":candidate=str(b.get_meta("answer"))
		await press("answer/"+candidate)
		expect(recordFile.draft.get(dim,"")==candidate,"selected "+dim)
		await press("clear")
		expect(recordFile.draft.get(dim,"")=="","clear "+dim)
		await press("answer/"+candidate)
	await press("page/1")
	await snap("exhibits")
	await press("attach/"+first_doc)
	expect(first_doc in recordFile.draft.support,"attached")
	await press("page/2")
	await snap("review")
	print("DRAFT ",code," questions ",recordFile.dims().size()," failures ",fails)
	desk.mode="journal"
	desk._tab="spis"
	desk._redraw()
	await snap("overview")
	print("CHECK ",code," failures ",fails," count ",count," blood ",blood!=""," print ",fingerprints!="")
	desk.close_desk()
	await wait_ticks(15)
	state.quit_game()
