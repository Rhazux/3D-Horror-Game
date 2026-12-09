extends "res://scripts/cases/case_menu.gd"
## A single pinboard drawing is both the photographed surface and the live UI.
## Input arrives in the same 1600 x 900 coordinates as the rendered paper.
const STOCK := Color("#e1d4b8")
const TYPE := Color("#292d29")
const SEAL := Color("#923d31")
const FACE := preload("res://assets/fonts/Anton-Regular.ttf")
const TYPEWRITER := preload("res://assets/fonts/texgyrecursor-bold.otf")
var map_buttons: Array[Button] = []
var diff_buttons: Array[Button] = []
var modes: Array[Button] = []
var borders: Array[ColorRect] = []
var summary: Label
var kit_note: Label
var depart: Button
var current_large := false

func rect(parent: Control, at: Rect2, color: Color) -> ColorRect:
	var paper := ColorRect.new()
	paper.position = at.position
	paper.size = at.size
	paper.color = color
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(paper)
	return paper

func ink(parent: Control, value: String, at: Rect2, points: int, color: Color, font: Font) -> Label:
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

func button(value: String, at: Rect2, action: Callable, strong := false) -> Button:
	var b := Button.new()
	b.position = at.position
	b.size = at.size
	b.text = value
	b.add_theme_font_override("font",TYPEWRITER)
	b.add_theme_font_size_override("font_size",24 + (3 if GameState.text_large else 0))
	for state in ["normal","hover","pressed","focus"]:
		var box := StyleBoxFlat.new()
		box.bg_color = SEAL if strong else Color("#d2c5a5")
		if state != "normal":
			box.bg_color = box.bg_color.lightened(.14)
		box.border_width_bottom = 3
		box.border_color = Color("#715e47")
		if state == "focus":
			box.draw_center = false
			box.set_border_width_all(3)
		b.add_theme_stylebox_override(state,box)
	for state in ["font_color","font_hover_color","font_focus_color","font_pressed_color"]:
		b.add_theme_color_override(state,Color.WHITE if strong else TYPE)
	b.pressed.connect(action)
	add_child(b)
	return b

func _ready() -> void:
	_root.free()
	_left.free()
	_right.free()
	set_process(false)
	size = Vector2(1600,900)
	current_large = GameState.text_large
	rect(self,Rect2(0,0,1600,900),Color("#494338"))
	var stock := TextureRect.new()
	stock.texture = preload("res://assets/ui/leather.png")
	stock.modulate = Color("#aa9371")
	stock.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stock.size = size
	stock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stock)
	ink(self,"DISTRICT RECORDS   /   FIELD DESK",Rect2(48,18,870,66),48,Color("#eee4ca"),FACE)
	var yy := 110
	for i in ND.MAPS.size():
		var at := Vector2(50+(i%2)*473, yy+floori(i/2.0)*367)
		var pin := rect(self,Rect2(at-Vector2(5,5),Vector2(442,331)),Color("#76694e"))
		borders.append(pin)
		rect(self,Rect2(at,Vector2(432,321)),STOCK)
		var pic := TextureRect.new()
		pic.position = at + Vector2(12,12)
		pic.size = Vector2(408,229)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(pic)
		var key := "pavilon_%s.jpg" % ND.MAPS[i].id
		if _tex.has(key):
			pic.texture = _tex[key]
		else:
			_photo_slots[key] = pic
			set_process(true)
		var b := button(Terms.pavilion(ND.MAPS[i].id),Rect2(at,Vector2(432,321)),pick_map.bind(i))
		b.flat = true
		for state in ["normal","hover","pressed","focus"]:
			b.add_theme_stylebox_override(state,StyleBoxEmpty.new())
		for state in ["font_color","font_hover_color","font_focus_color","font_pressed_color"]:
			b.add_theme_color_override(state,Color.TRANSPARENT)
		ink(self,b.text,Rect2(at+Vector2(16,246),Vector2(405,38)),29,TYPE,FACE)
		var index_label := ["Hospital records","Cinema & projection","Postal dispatch","Parish records"]
		ink(self,index_label[i],Rect2(at+Vector2(17,287),Vector2(390,25)),17,TYPE,TYPEWRITER)
		map_buttons.append(b)
	rect(self,Rect2(1005,90,550,750),STOCK)
	ink(self,"DISPATCH ORDER",Rect2(1037,106,480,65),55,TYPE,FACE)
	ink(self,"Assignment",Rect2(1037,187,450,40),25,SEAL,TYPEWRITER)
	for i in 2:
		var id := ["cold","night"][i] as String
		modes.append(button(tr("mode."+id),Rect2(1035+i*243,233,232,57),pick_mode.bind(id)))
	ink(self,"Difficulty",Rect2(1037,313,450,40),25,SEAL,TYPEWRITER)
	for i in ND.DIFFS.size():
		diff_buttons.append(button(Terms.difficulty(i),Rect2(1035+i%2*243,357+floori(i/2.0)*60,232,53),pick_diff.bind(i)))
	summary = ink(self,"",Rect2(1037,505,489,76),24,TYPE,TYPEWRITER)
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	kit_note = ink(self,"",Rect2(1037,595,489,84),22,TYPE,TYPEWRITER)
	kit_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	depart = button(tr("select.enter"),Rect2(1035,710,483,80),_enter_new,true)
	show_maps()

func pick_map(i: int) -> void:
	sel_map = i
	show_maps()

func pick_mode(value: String) -> void:
	field_mode = value
	show_maps()

func pick_diff(i: int) -> void:
	sel_diff = i
	show_maps()

func show_maps() -> void:
	if not is_instance_valid(summary): return
	for i in borders.size():
		borders[i].color = Color("#c26849") if i == sel_map else Color("#76694e")
	for i in diff_buttons.size():
		diff_buttons[i].modulate = Color.WHITE if i == sel_diff else Color("#baa98e")
	for i in modes.size():
		modes[i].modulate = Color.WHITE if (i == 0) == (field_mode == "cold") else Color("#baa98e")
	summary.text = "%s · %s" % [Terms.pavilion(ND.MAPS[sel_map].id),Terms.difficulty(sel_diff)]
	kit_note.text = "Packed: torch, recorder, brush & swab. First tool: " + {"sample":"swab","print":"brush","":"stowed"}.get(issued_tool,"stowed")
	refresh_surface()

func refresh_surface() -> void:
	var surface := get_viewport() as SubViewport
	if surface:
		surface.render_target_update_mode = SubViewport.UPDATE_ONCE

func _process(delta: float) -> void:
	super._process(delta)
	refresh_surface()

func open_board() -> void:
	show_maps()
	depart.grab_focus()

func _unhandled_input(_event: InputEvent) -> void:
	pass
