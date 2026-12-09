extends "res://scripts/cases/case_menu.gd"
## Both faces share one off-screen canvas, addressed in board-local coordinates.
signal face_requested(side: int)
const STOCK := Color("#f0e5c9")
const TYPE := Color("#302c24")
const SEAL := Color("#813a2d")
const FACE := preload("res://assets/fonts/Anton-Regular.ttf")
const TYPEWRITER := preload("res://assets/fonts/texgyrecursor-bold.otf")
const BODY := preload("res://assets/fonts/CrimsonText-SemiBold.ttf")
const WIDTH := 1600
var map_buttons: Array[Button] = []
var diff_buttons: Array[Button] = []
var modes: Array[Button] = []
var stamps: Array[Label] = []
var summary: Label
var tool_note: Label
var depart: Button
var resume: Button
signal continue_requested
var current_large := false
var upgraded := false
var active_side := 0
var controls := [[], []]
var mode_note: Label
var detail_title: Label
var detail_text: Label
var detail_rows: Array[Label] = []
var depart_line: Label
var toggles: Array[Button] = []
var summary_line: Label
signal relayout_requested
var card_labels := []   # [title, count, line, state] per difficulty
const ROWS := ["People involved", "Time of attack", "Scene of attack", "Investigation", "Guidance", "Equipment"]
## Public rules of the version 3 generator (nc_gen_v3.gd DIFFS). No case is read here.
const DIFF_TEXT := [
	{"line": "Time and place on record.", "para": "The time and place of the attack are established. Follow clear leads and make straightforward comparisons.",
		"rows": ["6 of the 20 profiles", "On record", "Where the body was found", "Find the three characteristics; check simple alibis", "First lead in the file, hints, Field Guide", "The issued field kit"],
		"note": "The other 14 profiles signed out before the building closed. In People they stay greyed out as Not involved."},
	{"line": "Time on record; more sources.", "para": "The time and place are established. Connect records, objects and independent sources to reconstruct who did what.",
		"rows": ["8 of the 20 profiles", "On record", "Where the body was found", "More alibis to cross-check; some files compare an original with a copy", "First lead in the file, hints, Field Guide", "The issued field kit"],
		"note": "The other 12 profiles were not inside. In People they stay greyed out as Not involved."},
	{"line": "Work out when and where.", "para": "Only the discovery is on record. Establish when the attack happened and whether it happened where the body was found.",
		"rows": ["12 of the 20 profiles", "Reconstruct it; only the discovery is on record", "May differ from where the body was found", "Order events from timed records, then match the characteristics", "First lead in the file, hints, Field Guide", "The issued field kit"],
		"note": "The other 8 profiles were not inside. In People they stay greyed out as Not involved."},
	{"line": "All twenty inside.", "para": "All twenty people were inside. Reconcile records and alibis, sometimes for whole groups at once, and support each conclusion with the records that prove it.",
		"rows": ["All 20 profiles", "Reconstruct it; only the discovery is on record", "May differ from where the body was found", "Groups may share one alibi; reconcile every record", "First lead in the file, hints, Field Guide", "The issued field kit"],
		"note": "Nobody is excluded in advance: every profile was inside the building."},
]
const MODE_TEXT := {"cold": "Lights on their usual circuits. Work at your own pace.",
	"night": "One supply at the entrance: route lamps or work lights. J works on either."}

func rect(parent:Control, at:Rect2, color:Color) -> ColorRect:
	var paper := ColorRect.new()
	paper.position = at.position
	paper.size = at.size
	paper.color = color
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(paper)
	return paper

func ink(parent:Control, value:String, at:Rect2, points:int, font:Font, color := TYPE) -> Label:
	var label := Label.new()
	label.position = at.position
	label.size = at.size
	label.text = value
	label.add_theme_font_override("font",font)
	label.add_theme_font_size_override("font_size",points + (3 if GameState.text_large else 0))
	label.add_theme_color_override("font_color",color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label

func button(parent:Control, value:String, at:Rect2, side:int, callback:Callable, dark := false) -> Button:
	var b := Button.new()
	b.text = value
	b.position = at.position
	b.size = at.size
	b.add_theme_font_override("font",TYPEWRITER)
	b.add_theme_font_size_override("font_size",33 + (3 if GameState.text_large else 0))
	for state in ["normal","hover","pressed","focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#594234") if dark else Color("#dcceb0")
		if state == "hover": style.bg_color = style.bg_color.lightened(.13)
		style.border_color = Color("#1f302f") if not dark else STOCK
		style.border_width_bottom = 3
		if state == "focus":
			style.draw_center = false
			style.set_border_width_all(4)
		b.add_theme_stylebox_override(state,style)
	for state in ["font_color","font_hover_color","font_focus_color","font_pressed_color"]:
		b.add_theme_color_override(state,STOCK if dark else TYPE)
	parent.add_child(b)
	controls[side].append(b)
	b.pressed.connect(callback)
	return b

func paper(parent:Control, at:Rect2, angle:float, color:Color) -> Control:
	var sheet := Control.new()
	sheet.position = at.position
	sheet.size = at.size
	sheet.pivot_offset = at.size * .5
	sheet.rotation_degrees = angle
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(sheet)
	rect(sheet, Rect2(Vector2(5,9),at.size+Vector2(3,2)),Color(0.10,0.06,0.03,.60))
	rect(sheet,Rect2(Vector2.ZERO,at.size),color)
	return sheet

func tack(parent:Control, x:float, y:float) -> void:
	for detail in [[3,5,20,Color("#624532")],[0,0,20,Color("#572c22")],[1,-3,17,Color("#9a5142")],[4,-2,7,Color("#d08d76")]]:
		var cap := Panel.new()
		var style := StyleBoxFlat.new()
		style.bg_color = detail[3]
		style.set_corner_radius_all(10)
		cap.add_theme_stylebox_override("panel",style)
		cap.position = Vector2(x+detail[0],y+detail[1])
		cap.size = Vector2.ONE*int(detail[2])
		cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(cap)

func _ready() -> void:
	# CaseMenu owns the shared file-generation logic, but this surface uses no book layout.
	_root.free()
	_left.free()
	_right.free()
	set_process(false)
	size = Vector2(WIDTH*2,900)
	current_large = GameState.text_large
	for side in 2:
		var board := TextureRect.new()
		board.texture = preload("res://assets/ui/office_cork.jpg")
		board.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		board.stretch_mode = TextureRect.STRETCH_TILE
		board.position.x = WIDTH*side
		board.size = Vector2(WIDTH,900)
		board.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(board)
	var title := paper(self,Rect2(86,18,815,76),-.7,Color("#423b30"))
	ink(title,"COLD CASE UNIT   /   FIELD ADDRESSES",Rect2(22,4,782,65),45,FACE,STOCK)
	for slot in 4:
		var idx: int = [0,3,2,1][slot]
		var at := Vector2(108+slot%2*765,111+floori(slot/2.0)*347)
		var card := paper(self,Rect2(at,Vector2(610,318)),[-1.8,1.3,1.1,-1.2][slot],Color("#f4efdf"))
		var photo := TextureRect.new()
		photo.position = Vector2(14,13)
		photo.size = Vector2(582,236)
		photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(photo)
		var key := "pavilon_%s.jpg" % ND.MAPS[idx].id
		if ND.MAPS[idx].id == "zasobovani": key = "sorting_pigeonholes.jpg"
		if _tex.has(key): photo.texture = _tex[key]
		else:
			_photo_slots[key] = photo
			set_process(true)
		var title_text := Terms.pavilion(ND.MAPS[idx].id)
		ink(card,title_text,Rect2(23,251,565,59),43,BODY)
		var stamp := ink(card,"SELECTED",Rect2(391,194,190,49),31,TYPEWRITER,Color.WHITE)
		stamp.add_theme_color_override("font_outline_color",SEAL)
		stamp.add_theme_constant_override("outline_size",10)
		tack(card,291,-4)
		var b := button(card,title_text,Rect2(Vector2.ZERO,card.size),0,pick_map.bind(idx))
		for state in ["normal","pressed","hover","focus"]:
			var outline := StyleBoxFlat.new()
			outline.draw_center = false
			outline.border_color = Color("#835239")
			outline.set_border_width_all(6 if state in ["hover","focus"] else 0)
			b.add_theme_stylebox_override(state,outline)
		for state in ["font_color","font_hover_color","font_focus_color","font_pressed_color"]:
			b.add_theme_color_override(state,Color.TRANSPARENT)
		map_buttons.resize(4)
		stamps.resize(4)
		map_buttons[idx] = b
		stamps[idx] = stamp
	resume = button(self,"Continue Case",Rect2(108,806,600,70),0,func() -> void: continue_requested.emit(),true)
	resume.add_theme_font_size_override("font_size",28 + (3 if GameState.text_large else 0))
	button(self,"Prepare departure  →",Rect2(884,806,570,70),0,face_requested.emit.bind(1),true)
	# Dispatch order: an ochre folder with two sheets, like the earlier selection screen.
	var folder := paper(self,Rect2(WIDTH+46,22,1508,858),0,Color("#a98a4f"))
	var tab := paper(folder,Rect2(40,-14,360,40),0,Color("#c2a466"))
	ink(tab,"COLD CASE UNIT",Rect2(16,2,330,36),24,FACE,Color("#4a3a22"))
	var left := paper(folder,Rect2(22,34,654,800),-.35,Color("#e6dcc4"))
	var right := paper(folder,Rect2(692,26,794,812),.3,Color("#f1ebdc"))
	tack(right,390,-6)
	var lcol := VBoxContainer.new()
	lcol.position = Vector2(44,30)
	lcol.size = Vector2(574,750)
	lcol.add_theme_constant_override("separation",8)
	lcol.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left.add_child(lcol)
	_row_label(lcol,"Dispatch Order",56,FACE,TYPE)
	var rule := ColorRect.new()
	rule.color = Color("#a3241c")
	rule.custom_minimum_size = Vector2(180,4)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	lcol.add_child(rule)
	summary = _row_label(lcol,"",30,FACE,Color("#4a4238"))
	var mrow := HBoxContainer.new()
	mrow.add_theme_constant_override("separation",14)
	lcol.add_child(mrow)
	for i in 2:
		var id: String = ["cold","night"][i]
		var m := button(mrow,tr("mode."+id),Rect2(0,0,0,0),1,pick_mode.bind(id))
		m.custom_minimum_size = Vector2(280,54)
		m.add_theme_font_size_override("font_size",26 + (3 if GameState.text_large else 0))
		modes.append(m)
	mode_note = _row_label(lcol,"",21,BODY,Color("#2f2a23"))
	mode_note.custom_minimum_size = Vector2(574,0)
	for i in ND.DIFFS.size():
		diff_buttons.append(_difficulty_card(lcol,i))
	# right sheet: detail of the chosen difficulty, read from the same state as the cards
	var rcol := VBoxContainer.new()
	rcol.position = Vector2(40,24)
	rcol.size = Vector2(714,770)
	rcol.add_theme_constant_override("separation",6)
	rcol.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.add_child(rcol)
	detail_title = _row_label(rcol,"",58,FACE,TYPE)
	detail_text = _row_label(rcol,"",23,BODY,TYPE)
	detail_text.custom_minimum_size = Vector2(714,0)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation",18)
	grid.add_theme_constant_override("v_separation",2)
	rcol.add_child(grid)
	for r in ROWS.size():
		var k := _row_label(grid,ROWS[r],20,BODY,Color("#4a4238"))
		k.custom_minimum_size = Vector2(152,0)
		var v := _row_label(grid,"",20,BODY,TYPE)
		v.custom_minimum_size = Vector2(544,0)
		detail_rows.append(v)
	depart_line = _row_label(rcol,"",20,BODY,Color("#2f2a23"))   # not-involved note
	depart_line.custom_minimum_size = Vector2(714,0)
	var access := HBoxContainer.new()
	access.add_theme_constant_override("separation",12)
	rcol.add_child(access)
	for t in [["Subtitles","subtitles"],["Large text","text_large"]]:
		var c := button(access,"",Rect2(),1,_toggle.bind(t[1]))
		c.custom_minimum_size = Vector2(250,48)
		c.add_theme_font_override("font",BODY)
		c.add_theme_font_size_override("font_size",23 + (3 if GameState.text_large else 0))
		c.set_meta("label",t[0])
		c.set_meta("key",t[1])
		toggles.append(c)
	tool_note = _row_label(rcol,"",19,BODY,SEAL)
	tool_note.custom_minimum_size = Vector2(714,0)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rcol.add_child(spacer)
	summary_line = _row_label(rcol,"",24,FACE,TYPE)
	summary_line.custom_minimum_size = Vector2(714,0)
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation",16)
	bottom.alignment = BoxContainer.ALIGNMENT_END
	rcol.add_child(bottom)
	var back := button(bottom,"←  Addresses",Rect2(),1,face_requested.emit.bind(0))
	back.custom_minimum_size = Vector2(240,72)
	back.add_theme_font_size_override("font_size",24 + (3 if GameState.text_large else 0))
	depart = button(bottom,"Depart",Rect2(),1,_depart,true)
	depart.custom_minimum_size = Vector2(400,80)
	depart.add_theme_font_override("font",FACE)
	depart.add_theme_font_size_override("font_size",48 + (3 if GameState.text_large else 0))
	for state in ["normal","hover","pressed","disabled"]:
		var red := StyleBoxFlat.new()
		red.bg_color = {"normal":Color("#a3362c"),"hover":Color("#b8443a"),"pressed":Color("#7f2820"),"disabled":Color("#8a776c")}[state]
		red.border_color = Color("#5e1a14")
		red.border_width_bottom = 4
		red.shadow_color = Color(0,0,0,.35)
		red.shadow_size = 4
		red.shadow_offset = Vector2(2,3)
		depart.add_theme_stylebox_override(state,red)
	for state in ["font_color","font_hover_color","font_focus_color","font_pressed_color","font_disabled_color"]:
		depart.add_theme_color_override(state,Color("#fbf3e4"))
	_wire_focus()
	show_maps()

## A label in a container: wraps, never takes the mouse.
func _row_label(parent:Control, value:String, points:int, font:Font, color:Color) -> Label:
	var l := Label.new()
	l.text = value
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_override("font",font)
	l.add_theme_font_size_override("font_size",points + (3 if GameState.text_large else 0))
	l.add_theme_color_override("font_color",color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

## One large card per difficulty: the whole card is the button.
func _difficulty_card(parent:Control, i:int) -> Button:
	var b := Button.new()
	b.text = ""
	b.custom_minimum_size = Vector2(574,100 + (12 if GameState.text_large else 0))
	b.focus_mode = Control.FOCUS_ALL
	parent.add_child(b)
	controls[1].append(b)
	b.pressed.connect(pick_diff.bind(i))
	b.mouse_entered.connect(func() -> void:
		if i != sel_diff: GameState.play_2d("paper", -32.0, 1.35))
	var t := ink(b, Terms.difficulty(i).to_upper(), Rect2(30,4,380,56), 38, FACE)
	var n := ink(b, "%d involved / 20 profiles  ·  %s" % [ND.DIFFS[i].people, DIFF_TEXT[i].line], Rect2(30,58,536,44), 20, BODY, Color("#2f2a23"))
	n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var st := ink(b, "", Rect2(340,12,214,36), 20, TYPEWRITER, Color(LEVEL_COLORS[i]).darkened(.3))
	st.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var edge := _card_edge(i)
	edge.size.y = b.custom_minimum_size.y
	b.add_child(edge)
	card_labels.append([t, n, edge, st])
	return b

func _card_style(i:int, selected:bool, state:String) -> StyleBoxFlat:
	var c: Color = LEVEL_COLORS[i]
	var st := StyleBoxFlat.new()
	if state == "focus":
		# keyboard focus: a dark dashed-looking outline outside the card, distinct from selection
		st.draw_center = false
		st.border_color = TYPE
		st.set_border_width_all(3)
		for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]: st.set_expand_margin(side,6)
		return st
	st.bg_color = Color("#f4eddb").lerp(c, .17) if selected else Color("#efe6cf")
	if state == "hover": st.bg_color = st.bg_color.darkened(.045)
	if state == "pressed": st.bg_color = st.bg_color.darkened(.09)
	st.border_color = c if selected else Color("#b1a48b")
	st.set_border_width_all(3 if selected else 1)
	st.border_width_left = 14 if selected else 8
	if not selected:
		# every level keeps a muted colour edge, so the four read at a glance
		st.border_color = Color("#b1a48b")
		st.border_width_left = 8
		st.bg_color = st.bg_color
	return st

func _card_edge(i:int) -> ColorRect:
	var e := ColorRect.new()
	e.color = Color(LEVEL_COLORS[i], .55)
	e.position = Vector2(0,0)
	e.size = Vector2(8,104)
	e.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return e

## Keyboard: arrows move inside the difficulty and mode groups, Tab goes on to Depart.
func _wire_focus() -> void:
	for i in diff_buttons.size():
		var b := diff_buttons[i]
		b.focus_neighbor_top = b.get_path_to(diff_buttons[i-1] if i > 0 else modes[0])
		b.focus_neighbor_bottom = b.get_path_to(diff_buttons[i+1] if i < 3 else depart)
		b.focus_neighbor_right = b.get_path_to(depart)
	modes[0].focus_neighbor_right = modes[0].get_path_to(modes[1])
	modes[1].focus_neighbor_left = modes[1].get_path_to(modes[0])
	for m in modes:
		m.focus_neighbor_bottom = m.get_path_to(diff_buttons[sel_diff])
	depart.focus_neighbor_top = depart.get_path_to(diff_buttons[3])
	depart.focus_neighbor_left = depart.get_path_to(diff_buttons[sel_diff])

## Depart once: the first press starts the trip, further presses do nothing.
func _depart() -> void:
	if _busy: return
	depart.text = "Departing…"
	depart.disabled = true
	GameState.play_2d("latch_press", -14.0)
	refresh_surface()
	_enter_new()
	if not _busy:
		depart.text = "Depart"
		depart.disabled = false
		refresh_surface()

func pick_map(i:int) -> void:
	sel_map = i
	GameState.play_2d("paper",-21.0)
	show_maps()

## Accessibility from the order itself; large text rebuilds the board at its new size.
func _toggle(key:String) -> void:
	GameState.set(key, not bool(GameState.get(key)))
	GameState.save_settings()
	GameState.play_2d("latch_press", -20.0)
	if key == "text_large": relayout_requested.emit()
	else: show_maps()

func pick_mode(value:String) -> void:
	field_mode = value
	GameState.play_2d("paper", -20.0, 1.1)
	show_maps()

func pick_diff(i:int) -> void:
	sel_diff = i
	GameState.play_2d("paper", -18.0, 0.9)
	show_maps()

func show_maps() -> void:
	if not is_instance_valid(summary): return
	for i in stamps.size(): stamps[i].visible = i == sel_map
	for i in diff_buttons.size():
		var sel := i == sel_diff
		for state in ["normal","hover","pressed","focus"]:
			diff_buttons[i].add_theme_stylebox_override(state, _card_style(i, sel, state))
		card_labels[i][0].add_theme_color_override("font_color", LEVEL_COLORS[i] if sel else TYPE)
		card_labels[i][3].text = "✓ SELECTED" if sel else ""
		card_labels[i][2].visible = not sel
	for i in modes.size():
		var id: String = ["cold","night"][i]
		modes[i].text = ("✓ " if field_mode == id else "") + tr("mode."+id)
		var on := field_mode == id
		var ms := StyleBoxFlat.new()
		ms.bg_color = Color("#594234") if on else Color("#dcceb0")
		ms.border_color = TYPE
		ms.border_width_bottom = 3
		for state in ["normal","hover","pressed"]:
			var x := ms.duplicate() as StyleBoxFlat
			if state == "hover": x.bg_color = x.bg_color.lightened(.1)
			modes[i].add_theme_stylebox_override(state, x)
		for state in ["font_color","font_hover_color","font_focus_color","font_pressed_color"]:
			modes[i].add_theme_color_override(state, STOCK if on else TYPE)
	mode_note.text = MODE_TEXT.get(field_mode, "")
	var d: Dictionary = DIFF_TEXT[sel_diff]
	detail_title.text = Terms.difficulty(sel_diff).to_upper()
	detail_title.add_theme_color_override("font_color", LEVEL_COLORS[sel_diff])
	detail_text.text = d.para
	for r in detail_rows.size(): detail_rows[r].text = d.rows[r]
	summary.text = "%s  ·  Difficulty" % Terms.pavilion(ND.MAPS[sel_map].id)
	depart_line.text = d.note
	summary_line.text = "%s · %s · %s · %d involved" % [Terms.pavilion(ND.MAPS[sel_map].id), tr("mode."+field_mode), Terms.difficulty(sel_diff), ND.DIFFS[sel_diff].people]
	for t: Button in toggles:
		t.text = "%s: %s" % [String(t.get_meta("label")), "On" if bool(GameState.get(String(t.get_meta("key")))) else "Off"]
	detail_rows[5].text = "Issued kit: field computer (J), torch, swab, print brush, camera, " + ("archive tape deck" if upgraded else "tape recorder")
	var save := CaseFileScript.load_save() if CaseFileScript.has_save() else {}
	resume.visible = not save.is_empty()
	var saved_case: Dictionary = save.get("case", {})
	resume.text = "Continue Case  ·  %s" % str(saved_case.get("code", "")) if not save.is_empty() else ""
	tool_note.text = ("Case %s is in progress. Departing shelves it in the Archive; you can reopen it there." % str(saved_case.get("code", ""))) if not save.is_empty() else ""
	if depart and not _busy:
		depart.text = "Depart"
		depart.disabled = false
	refresh_surface()

func _generation_failed() -> void:
	tool_note.text = tr("select.failure")
	depart.text = "Depart"
	depart.disabled = false
	refresh_surface()

func _shelve_failed() -> void:
	super._shelve_failed()
	tool_note.text = "The archive could not be written, so the case in progress was kept. Nothing was replaced."
	depart.text = "Depart"
	depart.disabled = false
	refresh_surface()

func refresh_surface() -> void:
	var viewport := get_viewport() as SubViewport
	if viewport: viewport.render_target_update_mode = SubViewport.UPDATE_ONCE

func _process(delta:float) -> void:
	super._process(delta)
	refresh_surface()

func open_board() -> void:
	for side in 2:
		for b: Button in controls[side]:
			b.focus_mode = Control.FOCUS_ALL if side == active_side else Control.FOCUS_NONE
	if active_side == 0: map_buttons[sel_map].grab_focus()
	else: diff_buttons[sel_diff].grab_focus()
	refresh_surface()

func _unhandled_input(_event:InputEvent) -> void:
	pass
