extends PanelContainer
## The compact kit and its open tray use the same order, key bindings and photographs.
const Brief := preload("res://scripts/cases/case_brief.gd")
const FACE := preload("res://assets/fonts/Anton-Regular.ttf")
const MONO := preload("res://assets/fonts/LiberationMono-Regular.ttf")
const SANS := preload("res://assets/fonts/LiberationSans-Bold.ttf")
const Glass := preload("res://scripts/cases/terminal_palette.gd")
const STOCK := preload("res://assets/ui/field_kit/tray_stock.png")
const IDS := ["torch","sample","print","camera","tweezers","lift_tape"]
const NAMES := ["Flashlight","Blood swab","Fingerprint brush","Field camera","Tweezers","Fibre lift tape"]
const HELP := ["Switch light on or off","Collect blood at a stain","Lift a print from a marked surface","Take a field photograph","Pick up a fragment of cord","Lift loose fibres"]
const ICONS := [
	preload("res://assets/ui/field_kit/torch.png"), preload("res://assets/ui/field_kit/sample.png"),
	preload("res://assets/ui/field_kit/print.png"), preload("res://assets/ui/field_kit/camera.png"),
	preload("res://assets/ui/field_kit/tweezers.png"), preload("res://assets/ui/field_kit/lift_tape.png")]
const SHORT_ACTION := ["Switch light","Collect blood","Lift print","Take photo","Pick up cord","Lift fibres"]
const INK := Color("#282720")
const IVORY := Color("#f1e9d8")
const BRASS := Glass.GOLD
const CASE_COLOR := Color("#09171af8")

class Pocket extends Control:
	var index: int
	var selected := false
	var binding := ""
	var large := false
	var rise := 0.0:
		set(value):
			rise = value
			queue_redraw()
	var motion: Tween

	func highlight(on: bool, animate: bool) -> void:
		if motion: motion.kill()
		selected = on
		rise = 0.
		if on and animate:
			motion = create_tween().set_trans(Tween.TRANS_SINE)
			motion.tween_property(self, "rise", 1., .11)
			motion.tween_property(self, "rise", 0., .18)

	var well:=Glass.panel(Color("#16282c"),Color("#42565a"))
	var chosen:=Glass.panel(Color("#f4d294"),Color("#fff1c8"))
	var tag:=Glass.panel(Color("#0c1a20"),Color("#819492"))
	func _draw() -> void:
		var r:=Rect2(Vector2.ZERO,size)
		if selected:
			r.position.y-=3.0+2.0*rise
			r.size.y+=3.0
		draw_style_box(chosen if selected else well,r)
		var inset:=r.grow(-3)
		var tile:=Rect2(192 if selected else 0,0,192,98)
		draw_texture_rect_region(STOCK,inset,tile,Color(1,1,1,.28 if selected else .38))
		var side:=minf(r.size.x-8,r.size.y-4)
		var icon_box:=Rect2(r.get_center()-Vector2.ONE*side*.5+Vector2(7,-1-rise*2),Vector2.ONE*side)
		draw_texture_rect(ICONS[index],Rect2(icon_box.position+Vector2(1,3),icon_box.size),false,Color(0,0,0,.50))
		draw_texture_rect(ICONS[index],icon_box,false,Color.WHITE if selected else Color(1.21,1.21,1.21))
		var font_size:=19 if large else 17
		var text_width:=SANS.get_string_size(binding,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
		while text_width>r.size.x-10 and font_size>10:
			font_size-=1
			text_width=SANS.get_string_size(binding,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
		var tag_w:=clampf(text_width+9,22,r.size.x-6)
		var origin:=r.position+Vector2(3,3)
		draw_style_box(tag,Rect2(origin,Vector2(tag_w,24)))
		draw_string(SANS,origin+Vector2(0,18),binding,HORIZONTAL_ALIGNMENT_CENTER,tag_w,font_size,BRASS if selected else Glass.WHITE)
		if selected:
			var x:=size.x*.5
			draw_line(Vector2(6,size.y-3),Vector2(size.x-6,size.y-3),Color("#905217"),2)
			draw_colored_polygon(PackedVector2Array([Vector2(x-7,size.y-1),Vector2(x+7,size.y-1),Vector2(x,size.y-8)]),INK)

var active := -1
var expanded := false
var details := GridContainer.new()
var header := PanelContainer.new()
var tray := PanelContainer.new()
var roll_name := Label.new()
var roll_help := HBoxContainer.new()
var roll_key := Label.new()
var roll_action := Label.new()
var sheet := PanelContainer.new()
var heading := Label.new()
var action_key := Label.new()
var instruction := Label.new()
var strip := HBoxContainer.new()
var pockets: Array[Pocket] = []
var card_icons: Array[Pocket] = []
var timer := Timer.new()
var fade: Tween

static func frame(fill:Color, edge:Color, x:int, y:int) -> StyleBoxFlat:
	var box:=StyleBoxFlat.new()
	box.bg_color=fill
	box.border_color=edge
	box.set_border_width_all(1)
	box.set_corner_radius_all(2)
	box.content_margin_left=x
	box.content_margin_right=x
	box.content_margin_top=y
	box.content_margin_bottom=y
	return box

func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	var column:=VBoxContainer.new()
	column.add_theme_constant_override("separation",2)
	add_child(column)
	column.add_child(header)
	header.add_theme_stylebox_override("panel",Glass.panel(CASE_COLOR,Glass.LINE,17,9))
	var line:=HBoxContainer.new()
	line.add_theme_constant_override("separation",10)
	header.add_child(line)
	heading.add_theme_font_override("font",FACE)
	heading.add_theme_font_size_override("font_size",22)
	heading.add_theme_color_override("font_color",IVORY)
	heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	line.add_child(heading)
	action_key.add_theme_font_override("font",MONO)
	action_key.add_theme_font_size_override("font_size",15)
	action_key.add_theme_color_override("font_color",INK)
	action_key.add_theme_stylebox_override("normal",frame(BRASS,Color("#8e794f"),5,0))
	action_key.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	line.add_child(action_key)
	instruction.add_theme_font_override("font",SANS)
	instruction.add_theme_font_size_override("font_size",16)
	instruction.add_theme_color_override("font_color",IVORY)
	line.add_child(instruction)
	details.columns=2
	details.add_theme_constant_override("h_separation",3)
	details.add_theme_constant_override("v_separation",3)
	column.add_child(sheet)
	sheet.add_theme_stylebox_override("panel",Glass.panel(CASE_COLOR,Glass.LINE,10,10))
	sheet.add_child(details)
	sheet.hide()
	details.hide()
	tray.name="QuickTray"
	var shell:=Glass.panel(CASE_COLOR,Color("#71807b"),11,9)
	shell.shadow_color=Color(0,0,0,.55)
	shell.shadow_size=6
	tray.add_theme_stylebox_override("panel",shell)
	column.add_child(tray)
	var rail:=HBoxContainer.new()
	rail.add_theme_constant_override("separation",7)
	tray.add_child(rail)
	var legend:=VBoxContainer.new()
	legend.name="SelectedTool"
	legend.custom_minimum_size.x=178
	legend.alignment=BoxContainer.ALIGNMENT_CENTER
	legend.add_theme_constant_override("separation",2)
	var bar:=ColorRect.new()
	bar.color=Glass.GOLD
	bar.custom_minimum_size=Vector2(4,0)
	rail.add_child(bar)
	rail.add_child(legend)
	roll_name.add_theme_font_override("font",FACE)
	roll_name.add_theme_font_size_override("font_size",24)
	roll_name.add_theme_color_override("font_color",IVORY)
	legend.add_child(roll_name)
	roll_help.add_theme_constant_override("separation",6)
	legend.add_child(roll_help)
	roll_key.add_theme_font_override("font",SANS)
	roll_key.add_theme_font_size_override("font_size",17)
	roll_key.add_theme_color_override("font_color",INK)
	roll_key.add_theme_stylebox_override("normal",frame(BRASS,Color("#8e794f"),4,0))
	roll_help.add_child(roll_key)
	roll_action.add_theme_font_override("font",SANS)
	roll_action.add_theme_font_size_override("font_size",17)
	roll_action.add_theme_color_override("font_color",Glass.SEA)
	roll_help.add_child(roll_action)
	rail.add_child(strip)
	strip.add_theme_constant_override("separation",6)
	for i in IDS.size():
		var pocket:=_pocket(i,Vector2(74,58))
		strip.add_child(pocket)
		pockets.append(pocket)
		var card:=PanelContainer.new()
		card.add_theme_stylebox_override("panel",Glass.panel(Glass.DECK,Glass.LINE,11,11))
		details.add_child(card)
		var row:=HBoxContainer.new()
		row.add_theme_constant_override("separation",9)
		card.add_child(row)
		var thumb:=_pocket(i,Vector2(89,78))
		row.add_child(thumb)
		card_icons.append(thumb)
		var text:=VBoxContainer.new()
		text.alignment=BoxContainer.ALIGNMENT_CENTER
		text.add_theme_constant_override("separation",2)
		text.custom_minimum_size.x=224
		row.add_child(text)
		var title:=UITheme.label(tr(NAMES[i]),23,Glass.PAPER)
		title.add_theme_font_override("font",FACE)
		text.add_child(title)
		var help:=UITheme.label(tr(HELP[i]),19,Glass.WHITE)
		help.add_theme_font_override("font",SANS)
		help.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		help.custom_minimum_size.x=224
		text.add_child(help)
	timer.one_shot=true
	timer.timeout.connect(_dim)
	add_child(timer)
	get_viewport().size_changed.connect(_layout)
	_layout()

func _pocket(i:int, extent:Vector2) -> Pocket:
	var pocket:=Pocket.new()
	pocket.index=i
	pocket.mouse_filter=Control.MOUSE_FILTER_IGNORE
	pocket.custom_minimum_size=extent
	return pocket

func _layout() -> void:
	var width:=get_viewport_rect().size.x
	details.columns=1 if width<770 else 2
	var tile_width:=clampf(width*.057,54.,90.)
	for pocket in pockets:
		pocket.large=GameState.text_large
		pocket.custom_minimum_size=Vector2(tile_width,80 if GameState.text_large else 70)
		pocket.queue_redraw()
	reset_size()

func select(kind:String, announce:=true) -> void:
	var previous := active
	active=IDS.find(kind)
	if active<0:return
	for i in IDS.size():
		var binding:=Brief.key_name("tool_"+IDS[i])
		for pocket:Pocket in [pockets[i],card_icons[i]]:
			pocket.binding=binding
			pocket.highlight(i==active, previous!=active and announce and not GameState.calm_motion)
			pocket.queue_redraw()
	heading.text=tr("Field kit")
	action_key.text=Brief.key_name("field_kit")
	instruction.text=tr("Close")
	roll_name.text=tr(NAMES[active])
	roll_name.visible=true
	roll_key.text=tr("LMB") if kind=="camera" else Brief.key_name("flashlight" if kind=="torch" else "interact")
	roll_action.text=tr(SHORT_ACTION[active])
	roll_help.visible=true
	details.visible=expanded
	sheet.visible=expanded
	tray.visible=not expanded
	header.visible=expanded
	if fade:fade.kill()
	modulate.a=1.
	timer.start(2.4)
	reset_size()

func toggle() -> void:
	expanded=not expanded
	select(IDS[active] if active>=0 else "torch",not expanded)

func collapse() -> void:
	expanded=false
	details.hide()
	sheet.hide()
	tray.show()
	_dim()

func _dim() -> void:
	if expanded:return
	header.hide()
	roll_help.show()
	if fade:fade.kill()
	fade=create_tween()
	fade.tween_property(self,"modulate:a",.85 if GameState.dim_field_kit else 1.0,.22)
	reset_size()
