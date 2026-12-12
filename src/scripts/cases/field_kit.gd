extends PanelContainer
## The compact kit and its open tray use the same order, key bindings and photographs.
const Brief := preload("res://scripts/cases/case_brief.gd")
const FACE := preload("res://assets/fonts/Anton-Regular.ttf")
const MONO := preload("res://assets/fonts/LiberationMono-Regular.ttf")
const SANS := preload("res://assets/fonts/LiberationSans-Regular.ttf")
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
const BRASS := Color("#d8b274")
const CASE_COLOR := Color("#171d1bf5")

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

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO,size)
		var tile := Rect2(192 if selected else 0,0,192,98)
		draw_texture_rect_region(STOCK,r,tile)
		# A folded metal seam separates adjacent compartments; the selected
		# tool slides onto a contrasting paper insert. Shape also signals selection.
		draw_line(Vector2(0,1),Vector2(size.x,1),Color("#eee6d1") if selected else Color("#768074"),1)
		draw_line(Vector2(size.x-1,2),size-Vector2(1,2),Color("#242a25"),1)
		draw_rect(Rect2(0,size.y-3,size.x,3),Color("#f2c97c") if selected else Color("#242b26"))
		var icon_area := Rect2(11,3,size.x-13,size.y-6)
		var side := minf(icon_area.size.x,icon_area.size.y)
		var icon_box := Rect2(icon_area.get_center()-Vector2.ONE*side*.5,Vector2.ONE*side)
		icon_box.position.y -= 2.5 * rise
		draw_texture_rect(ICONS[index],Rect2(icon_box.position+Vector2(1,2),icon_box.size),false,Color(0,0,0,.37))
		draw_texture_rect(ICONS[index],icon_box,false)
		var font_size:=16 if large else 14
		var text_width:=MONO.get_string_size(binding,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
		var tag_w:=clampf(text_width+8.0,18.0,size.x-2)
		draw_rect(Rect2(1,2,tag_w,20),INK if selected else Color("#232b27"))
		draw_string(MONO,Vector2(1,17),binding,HORIZONTAL_ALIGNMENT_CENTER,tag_w,font_size,IVORY)
		if selected:
			var x:=size.x-13
			draw_colored_polygon(PackedVector2Array([Vector2(x,3),Vector2(x+10,3),Vector2(x+10,13)]),INK)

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
	header.add_theme_stylebox_override("panel",frame(CASE_COLOR,Color("#5b6152"),12,4))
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
	var sheet_style:=StyleBoxTexture.new()
	sheet_style.texture=STOCK
	sheet_style.region_rect=Rect2(192,0,192,98)
	for edge in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:sheet_style.set_content_margin(edge,7)
	sheet.add_theme_stylebox_override("panel",sheet_style)
	sheet.add_child(details)
	sheet.hide()
	details.hide()
	tray.name="QuickTray"
	var shell:=StyleBoxTexture.new()
	shell.texture=preload("res://assets/ui/field_kit/rail.png")
	for edge in [SIDE_LEFT,SIDE_RIGHT]:
		shell.set_texture_margin(edge,15)
		shell.set_content_margin(edge,15)
	for edge in [SIDE_TOP,SIDE_BOTTOM]:
		shell.set_texture_margin(edge,7)
		shell.set_content_margin(edge,6)
	tray.add_theme_stylebox_override("panel",shell)
	column.add_child(tray)
	var rail:=HBoxContainer.new()
	rail.add_theme_constant_override("separation",7)
	tray.add_child(rail)
	var legend:=VBoxContainer.new()
	legend.name="SelectedTool"
	legend.custom_minimum_size.x=148
	legend.alignment=BoxContainer.ALIGNMENT_CENTER
	legend.add_theme_constant_override("separation",2)
	rail.add_child(legend)
	roll_name.add_theme_font_override("font",FACE)
	roll_name.add_theme_font_size_override("font_size",21)
	roll_name.add_theme_color_override("font_color",IVORY)
	legend.add_child(roll_name)
	roll_help.add_theme_constant_override("separation",6)
	legend.add_child(roll_help)
	roll_key.add_theme_font_override("font",MONO)
	roll_key.add_theme_font_size_override("font_size",13)
	roll_key.add_theme_color_override("font_color",INK)
	roll_key.add_theme_stylebox_override("normal",frame(BRASS,Color("#8e794f"),4,0))
	roll_help.add_child(roll_key)
	roll_action.add_theme_font_override("font",SANS)
	roll_action.add_theme_font_size_override("font_size",14)
	roll_action.add_theme_color_override("font_color",IVORY)
	roll_help.add_child(roll_action)
	rail.add_child(strip)
	strip.add_theme_constant_override("separation",2)
	for i in IDS.size():
		var pocket:=_pocket(i,Vector2(74,58))
		strip.add_child(pocket)
		pockets.append(pocket)
		var card:=PanelContainer.new()
		card.add_theme_stylebox_override("panel",frame(Color("#e1d6b9f4"),Color("#978b70"),7,5))
		details.add_child(card)
		var row:=HBoxContainer.new()
		row.add_theme_constant_override("separation",9)
		card.add_child(row)
		var thumb:=_pocket(i,Vector2(64,58))
		row.add_child(thumb)
		card_icons.append(thumb)
		var text:=VBoxContainer.new()
		text.alignment=BoxContainer.ALIGNMENT_CENTER
		text.add_theme_constant_override("separation",2)
		text.custom_minimum_size.x=178
		row.add_child(text)
		var title:=UITheme.label(tr(NAMES[i]),19,INK)
		title.add_theme_font_override("font",FACE)
		text.add_child(title)
		var help:=UITheme.label(tr(HELP[i]),15,Color("#35382f"))
		help.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		help.custom_minimum_size.x=178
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
	details.columns=1 if width<610 else 2
	var tile_width:=clampf(width*.054,48.,82.)
	for pocket in pockets:
		pocket.large=GameState.text_large
		pocket.custom_minimum_size=Vector2(tile_width,70 if GameState.text_large else 64)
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
	roll_help.visible=announce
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
	roll_help.hide()
	if fade:fade.kill()
	fade=create_tween()
	fade.tween_property(self,"modulate:a",.68 if GameState.dim_field_kit else 1.0,.22)
	reset_size()
