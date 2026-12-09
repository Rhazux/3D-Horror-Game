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
var kit_note: Label
var tool_note: Label
var depart: Button
var current_large := false
var upgraded := false
var active_side := 0
var controls := [[], []]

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
	ink(title,"DISTRICT ARCHIVE   /   FIELD ADDRESSES",Rect2(22,4,782,65),45,FACE,STOCK)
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
	button(self,"Prepare departure  →",Rect2(884,806,570,70),0,face_requested.emit.bind(1),true)
	var order := paper(self,Rect2(WIDTH+78,50,1445,798),.45,Color("#e9dec3"))
	for x in [36,1370]: tack(order,x,9)
	ink(order,"DISPATCH ORDER",Rect2(55,23,800,102),78,FACE)
	ink(order,"District Records Office",Rect2(955,49,430,54),34,BODY)
	rect(order,Rect2(56,130,1328,3),TYPE)
	summary = ink(order,"",Rect2(55,143,1300,78),57,BODY)
	ink(order,"ASSIGNMENT",Rect2(59,243,730,56),34,FACE,SEAL)
	for i in 2:
		var id: String = ["cold","night"][i]
		modes.append(button(order,tr("mode."+id),Rect2(60+i*362,309,340,65),1,pick_mode.bind(id)))
	ink(order,"DIFFICULTY",Rect2(59,410,730,54),34,FACE,SEAL)
	for i in ND.DIFFS.size():
		diff_buttons.append(button(order,Terms.difficulty(i),Rect2(60+i%2*362,476+floori(i/2.0)*77,340,65),1,pick_diff.bind(i)))
	var inventory := paper(order,Rect2(826,258,526,365),-1.6,Color("#f5eedb"))
	ink(inventory,"FIELD KIT",Rect2(37,13,455,65),45,FACE)
	rect(inventory,Rect2(35,81,455,2),TYPE)
	kit_note = ink(inventory,"",Rect2(35,97,457,147),33,BODY)
	tool_note = ink(inventory,"",Rect2(35,245,457,91),30,TYPEWRITER)
	tool_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button(order,"←  Addresses",Rect2(60,679,400,73),1,face_requested.emit.bind(0))
	depart = button(order,tr("select.enter"),Rect2(843,662,504,97),1,_enter_new,true)
	show_maps()

func pick_map(i:int) -> void:
	sel_map = i
	GameState.play_2d("paper",-21.0)
	show_maps()

func pick_mode(value:String) -> void:
	field_mode = value
	show_maps()

func pick_diff(i:int) -> void:
	sel_diff = i
	show_maps()

func show_maps() -> void:
	if not is_instance_valid(summary): return
	for i in stamps.size(): stamps[i].visible = i == sel_map
	for i in diff_buttons.size():
		diff_buttons[i].text = ("›  " if i == sel_diff else "") + Terms.difficulty(i)
	for i in modes.size():
		var id: String = ["cold","night"][i]
		modes[i].text = ("›  " if field_mode == id else "") + tr("mode."+id)
	summary.text = Terms.pavilion(ND.MAPS[sel_map].id)
	kit_note.text = "Torch   ·   Swab   ·   Print brush\n" + ("Archive tape deck" if upgraded else "Standard tape recorder")
	tool_note.text = "In hand: " + {"sample":"sample swab","print":"print brush","":"stowed"}.get(issued_tool,"stowed")
	refresh_surface()

func _generation_failed() -> void:
	summary.text = tr("select.failure")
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
	else: modes[0 if field_mode == "cold" else 1].grab_focus()
	refresh_surface()

func _unhandled_input(_event:InputEvent) -> void:
	pass
