extends RefCounted
## Working notes belong to the officer. A tag, a link or an annotation cannot
## promote itself to a fact, a citation or a laboratory comparison.
const Glass := preload("res://scripts/cases/terminal_palette.gd")
const Tags := ["Person", "Time", "Place", "Question"]
const Ink := Color("#172e44")
const Rust := Color("#792e21")
const Quiet := Color("#493c2d")

var search := ""
var _selected := ""
var _focus := false
var _status: Label
var _editor: TextEdit
var _revision := 0
var _writing := -1
var _stamp := ""
var _error := false
var _retry: Button


func queue_change() -> void:
	_revision += 1
	_show_status("Saving…")


func begin_write() -> void:
	_writing = _revision


func finish_write(ok: bool) -> void:
	if not ok:
		_show_status("Save failed · retry", true)
	elif _writing == _revision and _revision > 0:
		_show_status("Saved")


func _show_status(message: String, bad := false) -> void:
	_stamp = message
	_error = bad
	if is_instance_valid(_retry): _retry.visible = bad
	if is_instance_valid(_status):
		_status.text = message
		_status.add_theme_color_override("font_color", Rust if bad else Ink)


func _changed(desk) -> void:
	queue_change()
	desk.edited.emit()


func _meta(file, id: String) -> Dictionary:
	return file.inquiry.get_or_add("journal_notes", {}).get_or_add(id, {})


func _title(file, id: String) -> String:
	return str(file.display_ev(id).title) if file.has(id) and id != "uvod" else "Opening file"


func _tag_text(desk, data: Dictionary) -> String:
	var name_tag: String = data.get("tag", "")
	if name_tag.is_empty(): return ""
	var value: String = data.get("value", "")
	if name_tag == "Person" and not value.is_empty():
		value = desk.f.person(value).get("name", "")
	return name_tag + ("   /   " + value if not value.is_empty() else "")


func _select(desk, id: String) -> void:
	_selected = id
	desk.f.terminal_view.note_id = id
	_focus = true


func open_for(desk, id: String, back: bool) -> void:
	if not desk.f.has(id): return
	desk._save_record_view()
	_select(desk, id)
	var data := _meta(desk.f, id)
	if not data.has("back") or str(desk.f.notes.get(id, "")).is_empty():
		data.back = back
	desk._navigate("notes")


func _jump(desk, id: String, back: bool) -> void:
	if not desk.f.has(id): return
	desk._faces[id] = back
	desk._read_source(id)


func _entry(desk, box: Control, text: String, action: Callable, strong := false) -> Button:
	var button: Button = desk._ink_button(text, 21)
	button.pressed.connect(action)
	if strong:
		Glass.key(button, true, true)
	box.add_child(button)
	return button


func _edit(desk, box: Control, text: String, save: Callable, height: int, hint: String) -> TextEdit:
	var field := TextEdit.new()
	field.placeholder_text = hint
	field.text = text
	field.custom_minimum_size = Vector2(0, height)
	field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	field.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	field.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	field.add_theme_font_override("font", Glass.TEXT)
	field.add_theme_font_size_override("font_size", desk._sz(25))
	field.add_theme_color_override("font_color", Ink)
	field.add_theme_color_override("font_selected_color", Color.WHITE)
	field.add_theme_color_override("selection_color", Ink)
	field.add_theme_color_override("caret_color", Ink)
	field.add_theme_color_override("font_placeholder_color", Color("#5e4933"))
	field.add_theme_stylebox_override("normal", Glass.panel(Color("#fff4be"), Color("#846333"), 16, 12))
	var rim := Glass.panel(Color.TRANSPARENT, Ink, 16, 12)
	rim.set_border_width_all(3)
	field.add_theme_stylebox_override("focus", rim)
	field.text_changed.connect(func():
		save.call(field.text)
		_changed(desk))
	field.focus_exited.connect(func():
		if _stamp == "Saving…" and desk.visible: desk.edited.emit())
	box.add_child(field)
	return field


func _index(desk, box: Control, entries: Control) -> void:
	var file = desk.f
	desk._clear(entries)
	var groups: Array = [[], []]
	var tags: Dictionary = file.inquiry.get("journal_notes", {})
	for id: String in file.notes:
		if not file.has(id): continue
		var text := str(file.notes[id]).strip_edges()
		if text.is_empty(): continue
		var meta: Dictionary = tags.get(id, {})
		var title := _title(file,id)
		var tag := _tag_text(desk,meta)
		if not search.is_empty() and not (title+" "+text+" "+tag).to_lower().contains(search): continue
		var pinned: bool = meta.get("pinned",false)
		groups[0 if pinned else 1].append([id, title, tag, text, pinned])
	for e: Array in groups[0] + groups[1]:
		var source: String = e[0]
		var note := _entry(desk, entries, ("PIN   /   " if e[4] else "") + e[1] + ("\n"+e[2] if e[2] else "") + "\n"+e[3].replace("\n"," ").left(96), func():
			_select(desk, source)
			desk._redraw(), source == _selected)
		note.alignment = HORIZONTAL_ALIGNMENT_LEFT
		note.set_meta("note_id",source)
	if entries.get_child_count() == 0:
		entries.add_child(desk._para("No notes match this search." if not search.is_empty() else "Open a record or a laboratory sample and choose Add note. Your words stay with that source.",23,Ink))
	for row: Dictionary in file.timeline_notes:
		if not row.has("text") or not str(row.text).to_lower().contains(search): continue
		var origin: String = row.get("source_id","")
		var title := "Timeline   /   "+str(row.text).left(96)
		if file.has(origin):
			_entry(desk,entries,title,_jump.bind(desk,origin,row.get("reverse",false)))
		else:
			_entry(desk,entries,title,desk._navigate.bind("osa"))
	for pid: String in file.pins:
		for pin: Dictionary in file.pins[pid]:
			if not file.has(pin.ev): continue
			var title := str(file.person(pid).get("name",""))+"   /   "+str(pin.get("reason",""))
			if not title.to_lower().contains(search): continue
			_entry(desk,entries,title,_jump.bind(desk,pin.ev,false))


func _delete(desk, id: String) -> void:
	var file = desk.f
	if str(file.notes.get(id, "")).is_empty(): return
	file.inquiry.journal_removed = {"id":id, "text":file.notes[id], "data":_meta(file,id).duplicate(true)}
	file.notes.erase(id)
	file.inquiry.journal_notes.erase(id)
	_changed(desk)
	desk._redraw()


func _undo(desk) -> void:
	var file = desk.f
	var old: Dictionary = file.inquiry.journal_removed
	var id: String = old.id
	if not file.has(id): return
	var current := str(file.notes.get(id,""))
	# Do not discard text typed after the deletion.
	file.notes[id] = old.text + ("\n"+current if not current.is_empty() else "")
	if current.is_empty():
		file.inquiry.journal_notes[id] = old.data
	file.inquiry.erase("journal_removed")
	_select(desk,id)
	_changed(desk)
	desk._redraw()


func _tags(desk, meta: Dictionary, box: Control) -> void:
	var file = desk.f
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation",10)
	box.add_child(bar)
	var kind := OptionButton.new()
	kind.fit_to_longest_item = false
	kind.custom_minimum_size.x = 202
	kind.add_item("No tag")
	for title: String in Tags: kind.add_item(title)
	kind.select(Tags.find(meta.get("tag",""))+1)
	bar.add_child(kind)
	var target := HBoxContainer.new()
	target.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(target)
	var make_value := func():
		desk._clear(target)
		var label: String = meta.get("tag","")
		if label.is_empty():
			var optional: Label = desk._para("Optional link",21,Quiet)
			optional.custom_minimum_size.x = 0
			target.add_child(optional)
		elif label == "Person":
			var people := OptionButton.new()
			people.fit_to_longest_item = false
			people.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			people.add_item("Choose a person")
			people.set_item_metadata(0,"")
			for p: Dictionary in file.known_persons():
				people.add_item(p.name)
				people.set_item_metadata(people.item_count-1,p.id)
				if meta.get("value","") == p.id: people.select(people.item_count-1)
			people.item_selected.connect(func(i):
				meta.value = people.get_item_metadata(i)
				_changed(desk))
			target.add_child(people)
			people.name = "NotePerson"
		else:
			var field := LineEdit.new()
			field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			field.text = meta.get("value","")
			field.placeholder_text = {"Time":"Time or interval", "Place":"Location", "Question":"What needs checking?"}.get(label,"")
			field.text_changed.connect(func(value):
				meta.value = value
				_changed(desk))
			target.add_child(field)
	kind.item_selected.connect(func(idx):
		meta.tag = Tags[idx-1] if idx else ""
		meta.value = ""
		make_value.call()
		_changed(desk))
	kind.name = "NoteTag"
	make_value.call()


func _note_index_refresh(desk, entries: Control, filter: LineEdit) -> void:
	if not is_instance_valid(entries) or not entries.is_inside_tree() or not is_instance_valid(filter): return
	search = filter.text.strip_edges().to_lower()
	_index(desk,desk._left,entries)


func build(desk) -> void:
	var left: Control = desk._left
	var right: Control = desk._right
	var file = desk.f
	left.add_child(desk._heading("My notes",45))
	var field := LineEdit.new()
	field.text = search
	field.placeholder_text = "Find a note, name or tag"
	field.clear_button_enabled = true
	left.add_child(field)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation",10)
	left.add_child(list)
	field.text_changed.connect(func(_value): _note_index_refresh(desk,list,field))
	if _selected.is_empty(): _selected = file.terminal_view.get("note_id","")
	if not file.has(_selected):
		_selected = ""
		for id: String in file.notes:
			if file.has(id) and not str(file.notes[id]).is_empty():
				_selected = id
				break
		if _selected.is_empty() and file.has(desk._sel): _selected = desk._sel
	_index(desk,left,list)
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation",8)
	right.add_child(row)
	if not desk._return_record.is_empty():
		_entry(desk,row,"‹  Back",desk._go_back)
	if file.inquiry.has("journal_removed"):
		_entry(desk,row,"Undo delete",_undo.bind(desk))
	if not file.has(_selected):
		right.add_child(desk._heading("Working hypotheses",35))
		right.add_child(desk._para("Use your own words. Personal notes stay separate from the records you cite in the final report.",24,Ink))
		_entry(desk,right,"Review evidence",desk._navigate.bind("dukazy"))
		_entry(desk,right,"Add to timeline",desk._navigate.bind("osa"))
		return
	var id := _selected
	var meta := _meta(file,id)
	var back: bool = meta.get("back",false)
	var source_title := _title(file,id)
	_entry(desk,row,"Open "+("reverse" if back else "front"),_jump.bind(desk,id,back))
	_entry(desk,row,"Unpin" if meta.get("pinned",false) else "Pin",func():
		meta.pinned = not meta.get("pinned",false)
		_changed(desk)
		desk._redraw())
	right.add_child(desk._heading(source_title,32))
	var band := HBoxContainer.new()
	right.add_child(band)
	var mark: Label = desk._lbl("MY HYPOTHESIS",22,Rust,Glass.BOLD)
	mark.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	band.add_child(mark)
	_status = desk._lbl(_stamp,20,Rust if _error else Ink,Glass.BOLD)
	band.add_child(_status)
	_retry = _entry(desk,right,"Retry save",_changed.bind(desk))
	_retry.visible = _error
	_editor = _edit(desk,right,str(file.notes.get(id,"")),func(value):
		file.notes[id] = value, 235,"What made you reconsider?")
	_editor.name = "EvidenceNote"
	# Update the search index after typing stops, without replacing the editor.
	var refresh := Timer.new()
	refresh.one_shot = true
	refresh.wait_time = .22
	_editor.add_child(refresh)
	refresh.timeout.connect(_note_index_refresh.bind(desk,list,field))
	_editor.text_changed.connect(refresh.start)
	_tags(desk,meta,right)
	var relations := HFlowContainer.new()
	relations.add_theme_constant_override("h_separation",8)
	right.add_child(relations)
	_entry(desk,relations,"Compare",func():
		desk._save_record_view()
		desk._link_a = id
		desk._faces[id] = back
		if desk._link_b == id: desk._link_b = ""
		desk._navigate("souvislosti"))
	_entry(desk,relations,"Timeline",func():
		desk._timeline_source = id
		desk._navigate("osa"))
	_entry(desk,relations,"Delete",_delete.bind(desk,id))
	var claims := PackedStringArray()
	for key: String in file.dims():
		if id in file.cited_for(key): claims.append(desk.CLAIMS.get(key,key))
	if not claims.is_empty():
		right.add_child(desk._para("Cited for   /   "+", ".join(claims),21,Quiet))
	if _focus:
		_focus = false
		_focus_if_current.call_deferred(_editor)
		_editor.set_caret_line(_editor.get_line_count()-1)
		_editor.set_caret_column(_editor.get_line(_editor.get_caret_line()).length())


func _focus_if_current(field:TextEdit) -> void:
	if is_instance_valid(field) and field==_editor and field.is_inside_tree() and field.is_visible_in_tree():
		field.grab_focus()


func edit_reason(desk, box: Control, a: String, b: String) -> void:
	var file = desk.f
	var storage: Dictionary = file.inquiry.get_or_add("journal_reasons",{})
	var key := JSON.stringify([a,b] if a<b else [b,a])
	_edit(desk,box,storage.get(key,""),func(value):
		storage[key] = value,125,"My reason for linking these records")
