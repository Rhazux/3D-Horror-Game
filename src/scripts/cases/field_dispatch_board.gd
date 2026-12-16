extends "res://scripts/cases/case_menu.gd"
## Both faces share one off-screen canvas, addressed in board-local coordinates.
signal face_requested(side: int)
const STOCK := Color("#f0e5c9")
const TYPE := Color("#1c1913")
const SEAL := Color("#6a271b")
const FACE := preload("res://assets/fonts/Anton-Regular.ttf")
const TYPEWRITER := preload("res://assets/fonts/texgyrecursor-bold.otf")
const BODY := preload("res://assets/fonts/CrimsonText-SemiBold.ttf")
const WIDTH := 1600
var map_buttons: Array[Button] = []
var diff_buttons: Array[Button] = []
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
var depart_line: Button
const Service:=preload("res://scripts/cases/field_service.gd")
var toggles: Array[Button] = []
signal relayout_requested
var card_labels := []   # [title, count, line, state] per difficulty
const ROWS := ["People involved", "Time of attack", "Scene of attack", "Investigation", "Guidance", "Equipment"]
## Public rules of the version 3 generator (nc_gen_v3.gd DIFFS). No case is read here.
const DUTIES := [
	"Time and place on record.", "Time on record, more sources.",
	"Work out when and where.", "All twenty in scope."
]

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

const PRINTS := [
	preload("res://assets/ui/dispatch/ward.jpg"),
	preload("res://assets/ui/dispatch/cinema.jpg"),
	preload("res://assets/ui/dispatch/post.jpg"),
	preload("res://assets/ui/dispatch/chapel.jpg")
]
const NARROW := preload("res://assets/fonts/LiberationSansNarrow-Bold.ttf")
const MUSLIN := preload("res://assets/ui/page_plain.png")
const GUM := preload("res://assets/ui/tape.png")
const CLOTH := preload("res://assets/ui/leather.png")
const EVERGREEN := Color("#16302f")
const GOLD := Color("#dcb97b")
const CARD := Color("#f0e2bd")
const PEN := Color("#202823")
const OXBLOOD := Color("#852f21")
const INKS := [Color("#345639"),Color("#234863"),Color("#835014"),Color("#832820")]
var mounts:Array[Panel]=[]
var selection_note:Label

func _print(parent:Control,tex:Texture2D,area:Rect2,tint:Color) -> TextureRect:
	var img:=TextureRect.new()
	img.texture=tex
	img.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode=TextureRect.STRETCH_SCALE
	img.position=area.position
	img.size=area.size
	img.modulate=tint
	img.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(img)
	return img

func _wash(parent:Control,area:Rect2,fill:Color,edge:Color,wide:int,blur:=0) -> Panel:
	var panel:=Panel.new()
	var box:=StyleBoxFlat.new()
	box.bg_color=fill
	box.border_color=edge
	box.set_border_width_all(wide)
	box.set_corner_radius_all(2)
	box.shadow_size=blur
	box.shadow_color=Color(0.048,0.023,0.006,.64)
	box.shadow_offset=Vector2(3,blur*.46)
	panel.add_theme_stylebox_override("panel",box)
	panel.position=area.position
	panel.size=area.size
	panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(panel)
	return panel

func _type(parent:Control,value:String,area:Rect2,points:int,font:Font,color:Color,align:=HORIZONTAL_ALIGNMENT_LEFT)->Label:
	var t:=ink(parent,value,area,points,font,color)
	t.horizontal_alignment=align
	t.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	return t

func _slip(parent:Control,area:Rect2,tint:Color,angle:float) -> Control:
	var sheet:=Control.new()
	sheet.position=area.position
	sheet.size=area.size
	sheet.pivot_offset=area.size*.5
	sheet.rotation_degrees=angle
	sheet.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(sheet)
	var local:=Rect2(Vector2.ZERO,area.size)
	_wash(sheet,local,tint,Color("#f5eace"),2,14)
	_print(sheet,MUSLIN,local,Color(1.,.96,.89,.54))
	return sheet

func _head(side:int,section:String,number:String) -> void:
	var x:=side*WIDTH+42
	_wash(self,Rect2(x,20,1516,74),EVERGREEN,Color("#956a3d"),4,10)
	_wash(self,Rect2(x+9,29,1498,56),Color.TRANSPARENT,Color("#a68859"),1)
	_type(self,number,Rect2(x+26,24,76,62),36,TYPEWRITER,GOLD,HORIZONTAL_ALIGNMENT_CENTER)
	rect(self,Rect2(x+112,37,2,40),GOLD)
	_type(self,section,Rect2(x+143,24,912,62),38,FACE,STOCK)
	_type(self,"COLD CASE UNIT     /     FIELD SERVICES",Rect2(x+802,23,664,64),24,TYPEWRITER,GOLD,HORIZONTAL_ALIGNMENT_RIGHT)

func _key(b:Button,fill:Color,fg:Color,pt:int,font:Font) -> void:
	b.add_theme_font_override("font",font)
	b.add_theme_font_size_override("font_size",pt+(2 if GameState.text_large else 0))
	for state in ["normal","hover","pressed","focus","disabled"]:
		var st:=StyleBoxFlat.new()
		st.bg_color=fill.lightened(.09) if state=="hover" else (fill.darkened(.13) if state=="pressed" else fill)
		st.border_color=Color("#997749") if fg!=PEN else Color("#867457")
		st.set_border_width_all(2)
		st.border_width_bottom=5
		st.set_corner_radius_all(3)
		st.shadow_color=Color(0,0,0,.32)
		st.shadow_size=4
		st.shadow_offset=Vector2(1,3)
		if state=="focus":
			st.draw_center=false
			st.border_color=Color("#dda94d")
			st.set_border_width_all(4)
			for s in [SIDE_BOTTOM,SIDE_LEFT,SIDE_RIGHT,SIDE_TOP]:st.set_expand_margin(s,3)
			st.shadow_size=0
		b.add_theme_stylebox_override(state,st)
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_disabled_color"]:
		b.add_theme_color_override(state,fg)

func _addresses() -> void:
	_head(0,"Field addresses","01")
	map_buttons.resize(4)
	stamps.resize(4)
	mounts.resize(4)
	for slot in 4:
		var idx:int=slot
		var at:=Vector2(84+740*(slot%2),118+330*floori(slot/2.0))
		var card:=_slip(self,Rect2(at,Vector2(692,302)),Color("#fff6e2"),[-.65,.85,.58,-.8][slot])
		var photo:=_print(card,PRINTS[idx],Rect2(14,14,664,214),Color("#fff6e8"))
		photo.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_wash(card,Rect2(14,14,664,214),Color.TRANSPARENT,Color("#382a1e"),3)
		var title_text:=Terms.pavilion(ND.MAPS[idx].id)
		_wash(card,Rect2(25,240,64,48),EVERGREEN,GOLD,2)
		_type(card,"%02d"%(idx+1),Rect2(25,238,64,50),29,TYPEWRITER,STOCK,HORIZONTAL_ALIGNMENT_CENTER)
		_type(card,title_text,Rect2(109,230,556,63),42,BODY,PEN)
		for edge in [-1,1]:
			var corner:=_print(card,GUM,Rect2(346+edge*314-44,10,88,23),Color(.97,.87,.71,.79))
			corner.pivot_offset=Vector2(44,11)
			corner.rotation_degrees=34.*edge
		var seal:=_wash(card,Rect2(467,157,200,58),OXBLOOD,Color("#efc68b"),3,5)
		seal.rotation_degrees=-2.
		var stamp:=_type(seal,"SELECTED",Rect2(1,1,198,54),31,TYPEWRITER,Color("#fff8dc"),HORIZONTAL_ALIGNMENT_CENTER)
		mounts[idx]=seal
		stamps[idx]=stamp
		var b:=button(card,title_text,Rect2(Vector2.ZERO,card.size),0,pick_map.bind(idx))
		for state in ["normal","pressed","hover","focus"]:
			var outline:=StyleBoxFlat.new()
			outline.draw_center=false
			outline.border_color=Color("#e9ad5b")
			outline.set_border_width_all(5 if state in ["hover","focus"] else 0)
			b.add_theme_stylebox_override(state,outline)
		for state in ["font_color","font_hover_color","font_focus_color","font_pressed_color"]:
			b.add_theme_color_override(state,Color.TRANSPARENT)
		map_buttons[idx]=b
	resume=button(self,"Continue Case",Rect2(82,782,744,89),0,func()->void:continue_requested.emit(),true)
	_key(resume,EVERGREEN,STOCK,31,NARROW)
	selection_note=_type(self,"",Rect2(98,792,764,66),34,BODY,STOCK)
	var prepare:=button(self,"Prepare departure  →",Rect2(899,782,619,89),0,face_requested.emit.bind(1),true)
	_key(prepare,OXBLOOD,Color("#fff3d4"),38,FACE)

func _order() -> void:
	_head(1,"Dispatch order","02")
	var x:=WIDTH
	_wash(self,Rect2(x+49,119,1502,743),Color("#8c6843"),Color("#c79d62"),5,14)
	var left:=_slip(self,Rect2(x+68,132,665,711),Color("#eadabd"),-.34)
	var right:=_slip(self,Rect2(x+755,128,775,720),Color("#f7edd1"),.32)
	rect(left,Rect2(27,29,8,90),OXBLOOD)
	summary=_type(left,"",Rect2(56,24,593,66),44,FACE,PEN)
	mode_note=_type(left,"Choose a difficulty",Rect2(56,84,572,45),29,BODY,Color("#514432"))
	for i in ND.DIFFS.size():
		var b:=_difficulty_card(left,i)
		b.position=Vector2(30,151+133*i)
		b.size=Vector2(605,118)
		diff_buttons.append(b)
	rect(right,Rect2(36,105,703,3),Color("#855e3f"))
	detail_title=_type(right,"",Rect2(36,24,696,73),50,FACE,PEN)
	detail_text=_type(right,"",Rect2(36,112,702,89),26,BODY,TYPE)
	detail_text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	for r in ROWS.size():
		var top:int=211+r*42
		rect(right,Rect2(36,top,699,1),Color("#998665"))
		_type(right,ROWS[r],Rect2(37,top,214,41),24,NARROW,Color("#574a34"))
		detail_rows.append(_type(right,"",Rect2(255,top,485,41),24,NARROW,PEN))
	depart_line=button(right,"",Rect2(36,468,700,44),1,_cycle_service)
	_key(depart_line,EVERGREEN,STOCK,23,NARROW)
	for i in 2:
		var c:=button(right,"",Rect2(36+350*i,516,337,58),1,_toggle.bind(["subtitles","text_large"][i]))
		_key(c,Color("#e2d5b6"),PEN,25,NARROW)
		c.set_meta("label",["Subtitles","Large text"][i])
		c.set_meta("key",["subtitles","text_large"][i])
		toggles.append(c)
	tool_note=_type(right,"",Rect2(36,579,707,46),21,NARROW,SEAL)
	tool_note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var back:=button(right,"←  Addresses",Rect2(36,630,278,67),1,face_requested.emit.bind(0))
	_key(back,EVERGREEN,STOCK,26,TYPEWRITER)
	depart=button(right,"Depart",Rect2(334,630,397,67),1,_depart,true)
	_key(depart,OXBLOOD,Color("#fff3d4"),38,FACE)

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
		board.texture = preload("res://assets/ui/pressed_cork.webp")
		board.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		board.stretch_mode = TextureRect.STRETCH_TILE
		board.position.x = WIDTH*side
		board.size = Vector2(WIDTH,900)
		board.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(board)
		board.modulate=Color("#b29880") if side==0 else Color("#9b8166")
		_print(self,CLOTH,Rect2(WIDTH*side,0,WIDTH,900),Color(1.,.96,.79,.18 if side==0 else .44))
	_addresses()
	_order()
	_wire_focus()
	show_maps()

## One large card per difficulty: the whole card is the button.
func _difficulty_card(parent:Control, i:int) -> Button:
	var b := Button.new()
	b.text = ""
	b.custom_minimum_size = Vector2(605,118)
	b.focus_mode = Control.FOCUS_ALL
	parent.add_child(b)
	controls[1].append(b)
	b.pressed.connect(pick_diff.bind(i))
	b.mouse_entered.connect(func() -> void:
		if i != sel_diff: GameState.play_2d("paper", -32.0, 1.35))
	var t := ink(b, Terms.difficulty(i).to_upper(), Rect2(30,8,355,56), 36, FACE)
	var n := ink(b, "%d people  /  %s" % [ND.DIFFS[i].people, DUTIES[i]], Rect2(30,62,561,44), 25, NARROW, Color("#2f2a23"))
	n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var st := ink(b, "", Rect2(376,17,206,36), 24, TYPEWRITER, Color(LEVEL_COLORS[i]).darkened(.3))
	st.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var edge := _card_edge(i)
	edge.size.y = b.custom_minimum_size.y
	b.add_child(edge)
	card_labels.append([t, n, edge, st])
	return b

func _card_style(i:int, selected:bool, state:String) -> StyleBoxFlat:
	var c: Color = INKS[i]
	var st := StyleBoxFlat.new()
	if state == "focus":
		# Keyboard focus is a thin cool-grey ring outside the card with a gap, never a
		# coloured border: the colour, tint and "SELECTED" belong to the chosen level.
		st.draw_center = false
		st.border_color = Color("#5f6b74")
		st.set_border_width_all(3)
		for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]: st.set_expand_margin(side,4)
		st.set_corner_radius_all(4)
		return st
	st.bg_color = Color("#f4eddb").lerp(c, .17) if selected else Color("#efe6cf")
	if state == "hover" and not selected: st.bg_color = st.bg_color.darkened(.035)
	if state == "pressed": st.bg_color = st.bg_color.darkened(.07)
	st.border_color = c if selected else Color("#c9bea7")
	st.set_border_width_all(3 if selected else 1)
	st.border_width_left = 14 if selected else 8
	return st

func _card_edge(i:int) -> ColorRect:
	var e := ColorRect.new()
	e.color = Color(LEVEL_COLORS[i], .55)
	e.position = Vector2(0,0)
	e.size = Vector2(8,104)
	e.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return e

## Keyboard: arrows move inside the difficulty group, Tab goes on to Depart.
func _wire_focus() -> void:
	for i in diff_buttons.size():
		var b := diff_buttons[i]
		b.focus_neighbor_top = b.get_path_to(diff_buttons[i-1] if i > 0 else diff_buttons[0])
		b.focus_neighbor_bottom = b.get_path_to(diff_buttons[i+1] if i < 3 else depart)
		b.focus_neighbor_right = b.get_path_to(depart)
	depart.focus_neighbor_top = depart.get_path_to(diff_buttons[3])
	depart.focus_neighbor_left = depart.get_path_to(diff_buttons[sel_diff])

## Depart once: the first press starts the trip, further presses do nothing.
func _depart() -> void:
	if _busy: return
	if selected_aid!="" and Career.credits(Career.load_profile())<Career.AID_PRICES[selected_aid]:
		tool_note.text="Insufficient Coins. Choose No service for the full free kit."
		refresh_surface()
		return
	depart.text = "Departing…"
	depart.disabled = true
	GameState.play_2d("latch_press", -14.0)
	refresh_surface()
	await _enter_new()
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

func pick_diff(i:int) -> void:
	sel_diff = i
	# Returning left from Depart must land on the last confirmed card.
	if is_instance_valid(depart): depart.focus_neighbor_left = depart.get_path_to(diff_buttons[i])
	# focus follows the confirmed choice, so the ring and the selection never disagree
	if i < diff_buttons.size() and diff_buttons[i].focus_mode != Control.FOCUS_NONE and diff_buttons[i].is_inside_tree():
		diff_buttons[i].grab_focus()
	GameState.play_2d("paper", -18.0, 0.9)
	show_maps()

func show_maps() -> void:
	if not is_instance_valid(summary): return
	for i in stamps.size():
		stamps[i].visible = i == sel_map
		mounts[i].visible = i == sel_map
	for i in diff_buttons.size():
		var sel := i == sel_diff
		for state in ["normal","hover","pressed","focus"]:
			diff_buttons[i].add_theme_stylebox_override(state, _card_style(i, sel, state))
		card_labels[i][0].add_theme_color_override("font_color", INKS[i] if sel else TYPE)
		card_labels[i][3].text = "SELECTED" if sel else ""
		card_labels[i][2].visible = not sel
	detail_title.text = Terms.difficulty(sel_diff).to_upper()
	detail_title.add_theme_color_override("font_color", INKS[sel_diff])
	detail_text.text = [
		"Time and place are known. Compare the dates on records and test each alibi.",
		"Reconstruct who did what. Look for discrepancies between a record and its copy.",
		"Establish the time and place of the attack. The body may have been moved.",
		"Test all twenty accounts. A single record can confirm or contradict a whole group."
	][sel_diff]
	var details:Array=["All 20 profiles" if sel_diff==3 else "%d of the 20 profiles"%ND.DIFFS[sel_diff].people,"On record" if sel_diff<2 else "Reconstruct from the records","Discovery site" if sel_diff<2 else "May differ from discovery site",["Dates and individual alibis","Cross-check independent sources","Sequence of events and comparisons","Reconcile individual and group alibis"][sel_diff],"First lead, hints and field guide",""]
	for r in detail_rows.size():detail_rows[r].text=details[r]
	summary.text=Terms.pavilion(ND.MAPS[sel_map].id)
	_service_label()
	for t: Button in toggles:
		t.text = "%s: %s" % [String(t.get_meta("label")), "On" if bool(GameState.get(String(t.get_meta("key")))) else "Off"]
	var kit_key:=preload("res://scripts/cases/case_brief.gd").key_name("field_kit")
	detail_rows[5].text = tr("Six tools (%s) · %s") % [kit_key, tr("dual-deck recorder") if upgraded else tr("single-deck recorder")]
	var save := CaseFileScript.load_save() if CaseFileScript.has_save() else {}
	resume.visible = not save.is_empty()
	selection_note.visible=save.is_empty()
	selection_note.text="Selected    /    "+summary.text
	var saved_case: Dictionary = save.get("case", {})
	resume.text = "Continue Case  ·  %s" % str(saved_case.get("code", "")) if not save.is_empty() else ""
	tool_note.text = ("Case %s will move to the archive. You can reopen it there." % str(saved_case.get("code", ""))) if not save.is_empty() else ""
	if selected_aid!="":tool_note.text=Service.DESC[selected_aid]+". Confirm in J before paying."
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

var service_sheet:ColorRect
var choices:=[]
func _service_label()->void:
	var total:=Career.credits(Career.load_profile())
	depart_line.text="Optional service   /   "+Service.NAMES[selected_aid]+"    ·    "+Service.price(selected_aid,total)+"    ▾"

func _cycle_service()->void:
	if _busy:return
	if not is_instance_valid(service_sheet):
		service_sheet=rect(depart_line.get_parent(),Rect2(23,110,730,512),Color("#e6d8b8"))
		service_sheet.mouse_filter=Control.MOUSE_FILTER_STOP
		_type(service_sheet,"HOLD ONLY    /    Confirm in J before paying.",Rect2(12,5,700,48),24,NARROW,PEN)
		for i in Service.NAMES.size():
			var aid:String=Service.NAMES.keys()[i]
			var choose:=button(service_sheet,"",Rect2(12,57+89*i,704,82),1,_choose_service.bind(aid))
			_key(choose,EVERGREEN,STOCK,21,NARROW)
			choices.append(choose)
	service_sheet.show()
	var balance:=Career.credits(Career.load_profile())
	for i in choices.size():
		var aid:String=Service.NAMES.keys()[i]
		choices[i].text=Service.NAMES[aid]+"   /   "+Service.price(aid,balance)+"\n"+Service.DESC[aid]
	choices[Service.NAMES.keys().find(selected_aid)].grab_focus()
	refresh_surface()

func _choose_service(id:String)->void:
	selected_aid=id
	service_sheet.hide()
	_service_label()
	tool_note.text=Service.DESC[id]+". Confirm in J before paying." if id!="" else Service.DESC[id]
	depart_line.grab_focus()
	refresh_surface()
