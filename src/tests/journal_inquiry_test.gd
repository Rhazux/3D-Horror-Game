extends SceneTree
# Run with -- --data-dir=... in its own APPDATA. This never writes the user's case.
var desk
var file
var failed := 0
var folder: String

func _initialize() -> void:
	run.call_deferred()

func check(ok:bool, title:String) -> void:
	if not ok:
		failed+=1
		push_error(title)

func shot(title:String) -> void:
	for i in 4:await process_frame
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	var ratio:float=minf(image.get_width()/root.get_visible_rect().size.x,image.get_height()/root.get_visible_rect().size.y)
	if desk.mode=="journal":
		check(desk._right.get_parent().size.x<=680 and desk._left.get_parent().size.x<=680, "Page wider than paper · "+title)
	var body:Array[float]=[]
	var button_sizes:Array[float]=[]
	for control:Control in desk._root.find_children("*","Control",true,false):
		if not control.is_visible_in_tree() or not (control is Label or control is Button) or control.text.is_empty():continue
		var px:float=control.get_theme_font_size("font_size")*control.get_global_transform_with_canvas().get_scale().y*ratio
		if control is Label: body.append(px)
		else:button_sizes.append(px)
	body.sort()
	button_sizes.sort()
	if not body.is_empty() and not button_sizes.is_empty():
		print("FONT ",title," effective label min / median ; button min / median : %.1f / %.1f ; %.1f / %.1f"%[body[0],body[body.size()/2],button_sizes[0],button_sizes[button_sizes.size()/2]])
	print("DESK ", title," ",image.get_size()," ",desk._root.scale)
	image.save_jpg(folder+title+".jpg",.96)

func activate(key:String,value:String) -> bool:
	for button:Button in desk.find_children("*","Button",true,false):
		if button.is_visible_in_tree() and button.get_meta(key,"")==value:
			button.pressed.emit()
			return true
	return false

func map_key() -> void:
	var event:=InputEventAction.new()
	event.action="field_map"
	event.pressed=true
	desk._unhandled_input(event)

func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--data-dir="):folder=arg.substr(11)+"/"
	if folder.is_empty():quit(2);return
	root.get_node("GameState").calibrated=true
	if "--large" in OS.get_cmdline_user_args(): root.get_node("GameState").text_large=true
	if "--small" in OS.get_cmdline_user_args():
		root.mode=Window.MODE_WINDOWED
		root.borderless=true
		root.size=Vector2i(1280,720)
		for i in 4: await process_frame
	var generator=load("res://scripts/cases/nc_generator.gd")
	var cf=load("res://scripts/cases/case_file.gd")
	var journal=load("res://scripts/cases/case_journal.gd")
	var selected_case:="N116-AF3FC-A"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--case="): selected_case=arg.substr(7)
	var c:Dictionary=generator.from_code(selected_case)
	if c.is_empty() or c.has("error") or not journal.can_instantiate():quit(2);return
	file=cf.new(c)
	for entry:Dictionary in c.evidence:
		if entry.kind not in ["terminal","phone"]:file.collect(entry.id,entry.room,50)
	var papers:Array=file.display_evidence().filter(func(e):return e.kind not in ["print","sample","tape"] and e.id!="uvod")
	if papers.size()<2:quit(3);return
	var v6:bool=int(c.gen_version)==6
	var a:String="entry" if v6 else papers[0].id
	var b:String="control" if v6 else papers[1].id
	desk=journal.new()
	desk.setup(file)
	root.add_child(desk)
	desk.open_desk("journal",a)
	for i in 32:await process_frame
	await shot("evidence")
	check(desk._sel==a and a not in file.unread and b in file.unread,"Selected record only")
	check(activate("flip_record",a),"Turn over original")
	check(activate("book_id","quick"),"Add a note directly from reading")
	for i in 4:await process_frame
	var editor:=desk.find_child("EvidenceNote",true,false) as TextEdit
	if editor==null:push_error("No editor");quit(2);return
	check(editor.has_focus(),"Add note must focus the editor")
	editor.insert_text_at_caret("J E M Q 0123\nCould the book have been signed later?")
	await process_frame
	var tag:=desk.find_child("NoteTag",true,false) as OptionButton
	tag.select(1)
	tag.item_selected.emit(1)
	var person:=desk.find_child("NotePerson",true,false) as OptionButton
	if person.item_count>1:
		person.select(1)
		person.item_selected.emit(1)
	check(file.inquiry.journal_notes[a].tag=="Person","Person tag")
	var memo:String=file.notes.get(a,"")
	check(memo.contains("0123") and memo.contains("\n"),"Multi-line editing preserves shortcut characters")
	check(file.draft.support.is_empty(),"A note cannot cite a record")
	desk.save_started()
	desk.save_finished(true)
	for i in 15:await process_frame
	await shot("notes")
	editor.release_focus()
	map_key()
	await process_frame
	check(desk._tab=="help","Open map")
	map_key()
	await process_frame
	check(desk._tab=="notes" and desk._notebook._editor.text==memo,"Map returns to the selected note")
	desk._notebook._delete(desk,a)
	check(not file.notes.has(a),"Delete")
	desk._notebook._undo(desk)
	check(file.notes.get(a)==memo and file.inquiry.journal_notes[a].back,"Undo")
	desk.open_record_pair(a,b)
	file.link(a,b,"odporuje")
	check(activate("flip_record",b),"Turn over compared source")
	desk._cite_sources("who",[a],true)
	desk._cite_sources("who",[a,b],true)
	desk._undo_sources()
	check(a in file.cited_for("who") and b not in file.cited_for("who"),"Undo must preserve earlier citations")
	desk._cite_sources("who",[a,b],true)
	await shot("pair")
	desk.remember()
	var copy=cf.from_dict(JSON.parse_string(JSON.stringify(file.to_dict())))
	check(copy.notes.get(a)==memo and copy.inquiry.journal_notes[a].back,"Notes restored")
	check(copy.terminal_view.comparison_faces[b] and copy.terminal_view.link_a==a,"Two faces restored")
	check(copy.links.size()==1 and a in copy.cited_for("who") and b in copy.cited_for("who"),"Sources and link restored")
	if v6:
		desk.open_record_pair("route_book","issue")
		for id in ["route_book","issue"]:
			check(activate("flip_record",id),"Turn over "+id)
		await shot("routing")
		desk._navigate("dukazy")
		for id:String in c.work_order:
			if file.inquiry.get("backs",{}).has(id):continue
			check(activate("record_id",id),"Open work-order source "+id)
			check(activate("flip_record",id),"Turn work-order source "+id)
		check(file.field_pending().is_empty(),"Only visible reverse sides fulfil the seal checks")
	desk._navigate("lab")
	await shot("lab")
	desk._report_step=1
	desk._navigate("zaver")
	await shot("report")
	for button:Button in desk.find_children("*","Button",true,false):
		if button.is_visible_in_tree() and button.get_meta("report_action","")=="why/"+a:
			button.button_pressed=true
			break
	await process_frame
	var reason:=root.gui_get_focus_owner() as TextEdit
	if reason:
		reason.insert_text_at_caret("My reported theory")
		await process_frame
	check(file.inquiry.get("journal_arguments",{}).get("who",{}).get(a,"")=="My reported theory","Argument linked to cited source")
	desk._report_step=2
	desk._redraw()
	await shot("review")
	desk._navigate("spis")
	await shot("overview")
	for page in ["podezreli","tools","osa","help","vyslech"]:
		desk._navigate(page)
		await shot(page)
	desk._as_cards=true
	desk._navigate("dukazy")
	await shot("cards")
	check(file.hints_used==0,"No unrequested hint")
	for player:Node in root.get_node("GameState").get_children():
		if player is AudioStreamPlayer:
			player.stop()
			player.queue_free()
	desk.queue_free()
	desk=null
	file=null
	for i in 5:await process_frame
	if DisplayServer.get_name()=="headless": OS.delay_msec(140)
	print("JOURNAL PASS" if failed==0 else "JOURNAL FAIL "+str(failed))
	quit(failed)
