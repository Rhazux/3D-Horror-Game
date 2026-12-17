class_name CaseIntro
extends Control
## Desky s úvodním spisem, které hráč dostane hned po vstupu do mapy (nové spisy).
## Teprve tady se poprvé objeví oběť, hlášení a známé časové údaje.

signal taken

const Brief := preload("res://scripts/cases/case_brief.gd")
const P := preload("res://scripts/cases/case_paper_ui.gd")
const NG := preload("res://scripts/cases/nc_generator.gd")

var _locked := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	hide()


func open(f) -> void:
	for ch in get_children():
		remove_child(ch)
		ch.queue_free()
	var c: Dictionary = Brief.view(f.c)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.78)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var folder := P.panel(Color("#b89a62"), Color("#6e5530"), 26, 3)
	center.add_child(folder)
	var pan := P.panel(P.PAPER, Color("#8a7a5a"), 34)
	pan.custom_minimum_size = Vector2(1080, 0)
	folder.add_child(pan)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	pan.add_child(v)
	var header := tr("brief.header").format({"code": c.code, "pavilion": c.pav_name, "date": c.date})
	if int(c.get("gen_version", 0)) not in [3,4,5,6,7,8,9]:
		header += " · Legacy Case"
	v.add_child(P.lbl(header, 17, P.INK_SOFT, "type"))
	if int(c.get("gen_version", 0)) not in [3,4,5,6,7,8,9]:
		v.add_child(P.lbl("Legacy Case: issued under earlier rules. The people are the original cast of this file, not the twenty-person register, and their names are kept as they were recorded.", 15, P.INK_SOFT, "italic", true))
	v.add_child(P.lbl(String(c["title"]).to_upper(), 46, P.INK, "title"))
	v.add_child(P.rule())
	if f.is_v3():
		v.add_child(P.lbl("%s was found at %s   ·   %s" % [c.victim.name,Brief.Terms.room(c,c.find_place),Brief.clock_text(c.found_time)],26,P.INK,"semi",true))
		v.add_child(P.lbl(String(c.known).trim_prefix("Time of discovery: "+Brief.clock_text(c.found_time)+". "),22,P.INK_BLUE,"body",true))
		v.add_child(P.lbl(c.open,23,P.INK,"body",true))
		v.add_child(P.lbl("FIRST VISIT   /   "+f.Survey.start(f.c),22,P.RED,"semi",true))
		v.add_child(P.lbl("Yellow numbers match entries in Evidence. "+Brief.key_name("journal")+" opens the full file and floor plan.",18,P.INK_SOFT,"italic",true))
	else:
		v.add_child(P.lbl(c["report"], 24, P.INK, "body", true))
		if String(c.get("original", "")) != "":
			v.add_child(P.lbl(String(c["original"]), 21, P.INK_SOFT, "italic", true))
		v.add_child(P.lbl(tr("brief.unit"), 18, P.RED, "type"))
		v.add_child(P.lbl(c["known"], 21, P.INK_BLUE, "body", true))
		v.add_child(P.lbl(tr("brief.ask"), 18, P.RED, "type"))
		v.add_child(P.lbl(c["open"], 26, P.INK, "semi", true))
		var names: Array = (c["persons"] as Array).map(func(p: Dictionary) -> String: return p["name"])
		v.add_child(P.lbl(tr("brief.duty").format({"count": names.size(), "names": ", ".join(names)}), 17, P.INK_SOFT, "italic", true))
	v.add_child(P.rule())
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	var b := P.button(tr("brief.take"), 26, true)
	b.pressed.connect(_take)
	row.add_child(b)
	row.add_child(P.lbl(tr("brief.reopen").format({"key":Brief.key_name("journal")}), 19, P.INK_SOFT, "italic"))
	v.add_child(row)
	show()
	_locked = true
	b.call_deferred("grab_focus")
	await get_tree().create_timer(0.4, true, false, true).timeout
	_locked = false


func _take() -> void:
	if _locked or not visible:
		return
	hide()
	taken.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("ui_accept") or event.is_action_pressed("interact") or event.is_action_pressed("journal")):
		get_viewport().set_input_as_handled()
		_take()
