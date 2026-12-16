extends Control
## Office overlay. The dispatch board lives in its own 3D-disabled viewport,
## so this page always belongs to the actual office or the open case menu.
const Style := preload("res://scripts/cases/kit_finishes.gd")
const Bench := preload("res://scripts/cases/kit_desk.gd")
const Viewer := preload("res://scripts/cases/kit_preview.gd")
const TYPE := preload("res://assets/fonts/LiberationMono-Regular.ttf")
const FACE := preload("res://assets/fonts/Anton-Regular.ttf")
const PLAIN := preload("res://assets/fonts/LiberationSans-Bold.ttf")
const DESIGN := Vector2(1440,810)
const PAPER := Color("#ffeac3")
const GOLD := Color("#f0bd73")
const MINT := Color("#86deca")
const WHITE := Color("#f6f7ee")
const INK := Color("#0c1a1c")
const DARK := Color("#152728")
const LINE := Color("#415654")
const TEXT := Color("#cbd9d0")
const INFO := [
	"The original issued finish. Always yours.",
	"Graphite, diagonal grip cuts and a narrow amber band.",
	"Deep teal housing with high-visibility orange markings.",
	"Brushed brass fittings and a textured chestnut grip.",
	"Blackened metal with walnut inlays on the grip."
]
var notify:Callable
var back:Callable
var paper:=Control.new()
var controls:=Control.new()
var preview:=Viewer.new()
var wallet:Dictionary
var selected:=0
var series:=0
var office:=false
var comparing:=false
var pending:=""
var message:=""
var closing:=false
var original_focus:Control
var focus_point:=Vector2.ZERO

static func open(host:Control,on_change:Callable,on_back:Callable) -> void:
	if host.has_node("EquipmentSkins"):return
	var page=load("res://scripts/cases/field_shop.gd").new()
	page.name="EquipmentSkins"
	page.notify=on_change
	page.back=on_back
	host.add_child(page)

func _ready() -> void:
	original_focus=get_viewport().gui_get_focus_owner()
	if original_focus:original_focus.release_focus()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_STOP
	var shade:=ColorRect.new()
	shade.color=Color("#061314fb")
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(paper)
	paper.size=DESIGN
	paper.mouse_filter=Control.MOUSE_FILTER_IGNORE
	get_viewport().size_changed.connect(_layout)
	_layout()
	paper.add_child(controls)
	controls.size=DESIGN
	controls.mouse_filter=Control.MOUSE_FILTER_IGNORE
	paper.add_child(preview)
	preview.position=Vector2(341,200)
	preview.size=Vector2(577,414)
	wallet=Career.load_profile()
	series=maxi(0,Style.SKINS.find(Career.active_skin(wallet,"torch")))
	_redraw()

func _layout() -> void:
	var vp:=get_viewport().get_visible_rect().size
	var s:=minf(vp.x/DESIGN.x,vp.y/DESIGN.y)
	paper.scale=Vector2.ONE*s
	paper.position=(vp-DESIGN*s)*.5

func _dismiss() -> void:
	if not pending.is_empty():
		pending=""
		message=""
		_redraw()
		return
	if closing:return
	closing=true
	hide()
	queue_free()
	if back.is_valid():back.call()
	if is_instance_valid(original_focus) and original_focus.is_visible_in_tree() and not original_focus.is_queued_for_deletion():
		original_focus.grab_focus()

func _input(e:InputEvent) -> void:
	if not is_visible_in_tree():return
	if e.is_action_pressed("ui_cancel") or (e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_K):
		get_viewport().set_input_as_handled()
		_dismiss()
	elif e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_F and not office and selected==0:
		get_viewport().set_input_as_handled()
		_switch()
	elif e is InputEventKey and not e.is_action("ui_accept") and (e.is_action_pressed("journal") or e.keycode==KEY_B or e.is_action_pressed("planning_board")):
		get_viewport().set_input_as_handled()

func _box(fill:Color,edge:Color) -> StyleBoxFlat:
	var style:=StyleBoxFlat.new()
	style.bg_color=fill
	style.border_color=edge
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	return style

func _panel(r:Rect2,bg:Color,edge:Color) -> void:
	var p:=Panel.new()
	p.position=r.position
	p.size=r.size
	p.mouse_filter=Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel",_box(bg,edge))
	controls.add_child(p)

func _label(r:Rect2,t:String,font:Font=PLAIN,px:int=21,tint:Color=WHITE,align:=HORIZONTAL_ALIGNMENT_LEFT,wrap:=false) -> Label:
	var l:=Label.new()
	if wrap:l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.text=t
	l.add_theme_font_override("font",font)
	l.add_theme_font_size_override("font_size",px)
	l.add_theme_color_override("font_color",tint)
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	l.horizontal_alignment=align
	l.position=r.position
	l.size=r.size
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	controls.add_child(l)
	return l

func _button(r:Rect2,t:String,cb:Callable,active:=false,enabled:=true,px:=21) -> Button:
	var b:=Button.new()
	b.text=t
	b.position=r.position
	b.size=r.size
	b.disabled=not enabled
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND if enabled else Control.CURSOR_ARROW
	b.add_theme_font_override("font",PLAIN)
	b.add_theme_font_size_override("font_size",px)
	var bg:=GOLD if active else DARK
	var ink:=INK if active else WHITE
	for state:String in ["normal","disabled","hover","pressed","focus"]:
		var hot:=state in ["hover","pressed"]
		var color:=Color.TRANSPARENT if state=="focus" else (MINT if hot else bg)
		b.add_theme_stylebox_override(state,_box(color,MINT if hot or state=="focus" else LINE))
		b.add_theme_color_override("font_"+state+"_color",INK if hot else ink)
	b.add_theme_color_override("font_color",ink)
	b.pressed.connect(cb)
	controls.add_child(b)
	if b.position==focus_point and enabled:b.grab_focus()
	return b

func _pick(index:int) -> void:
	selected=index
	if not office:series=maxi(0,Style.SKINS.find(Career.active_skin(wallet,Style.IDS[index])))
	_choose(series)

func _choose(index:int) -> void:
	series=index
	pending=""
	message=""
	comparing=false
	_redraw()

func _tab(open_desk:bool) -> void:
	office=open_desk
	_pick(0)

func _switch() -> void:
	preview.torch_switch()
	_redraw(false)

func _compare() -> void:
	comparing=not comparing
	_redraw()

func _ambient() -> void:
	preview.set_light(not preview.ambient)
	_redraw(false)

func _changes() -> PackedStringArray:
	var result:=PackedStringArray()
	var skin:String=Style.SKINS[series]
	for i in Style.IDS.size():
		var id:String=Style.IDS[i]
		if Career.skin_owned(wallet,id,skin) and Career.active_skin(wallet,id)!=skin:result.append(Style.NAMES[i])
	return result

func _order(mode:String) -> void:
	comparing=false
	message=""
	if not pending.is_empty() and mode!=pending:
		pending=""
		_redraw()
		return
	if pending=="" and mode in ["pay","all","extra"]:
		pending=mode
		_redraw()
		return
	var ok:=false
	var id:String=Bench.EXTRA[selected] if office else Style.IDS[selected]
	var skin:String=Style.SKINS[series]
	var before:=Career.credits(wallet)
	match mode:
		"pay":ok=Career.buy_skin(id,skin)
		"all":ok=Career.apply_owned(skin)
		"extra":ok=Career.buy_extra(id)
		"toggle":ok=Career.set_extra(id,not Career.extra_active(wallet,id))
		"equip":ok=Career.equip_skin(id,skin)
	pending=""
	var problem:=Career.last_error
	wallet=Career.load_profile()
	if ok:
		message="Saved   ·   %d → %d Coins"%[before,Career.credits(wallet)] if before!=Career.credits(wallet) else "Saved   ·   No charge"
		if notify.is_valid():notify.call()
	else:message=problem if not problem.is_empty() else "Could not save your selection. Please try again."
	_redraw()

func _redraw(refresh:=true) -> void:
	var focused:=get_viewport().gui_get_focus_owner()
	if focused and focused.get_parent()==controls:focus_point=focused.position
	for child in controls.get_children():
		controls.remove_child(child)
		child.queue_free()
	var money:=Career.credits(wallet)
	var id:String=Bench.EXTRA[selected] if office else Style.IDS[selected]
	var title:String=Bench.NAMES[selected] if office else Style.NAMES[selected]
	var owned:=Career.owns_extra(wallet,id) if office else Career.skin_owned(wallet,id,Style.SKINS[series])
	var active:bool=Career.extra_active(wallet,id) if office else Career.active_skin(wallet,id)==Style.SKINS[series]
	var cost:int=Career.EXTRA_PRICES[id] if office else Career.SKIN_PRICES[Style.SKINS[series]]
	var left:=money-(0 if owned else cost)
	var chosen:String=Style.SKINS[series] if not office else "upgrade"
	var current:String=Career.active_skin(wallet,id) if not office else ("upgrade" if active else "default")
	if refresh:preview.inspect_item(id,current if comparing else chosen)
	_panel(Rect2(18,19,1404,772),INK,LINE)
	_panel(Rect2(41,103,1358,2),LINE,LINE)
	_label(Rect2(44,30,412,60),"Equipment skins",FACE,43,PAPER)
	_button(Rect2(428,42,183,45),"Field kit",_tab.bind(false),not office)
	_button(Rect2(621,42,183,45),"Desk fittings",_tab.bind(true),office)
	_label(Rect2(825,29,359,39),"%d Coins available"%money,PLAIN,24,GOLD,HORIZONTAL_ALIGNMENT_RIGHT)
	var reserved:=int(wallet.get("coins",money))-money
	_label(Rect2(829,67,354,25),"%d reserved   /   %d total"%[reserved,money+reserved],TYPE,17,TEXT,HORIZONTAL_ALIGNMENT_RIGHT)
	_button(Rect2(1212,41,185,48),"Back   [Esc]",_dismiss)
	_label(Rect2(43,119,276,42),"01   /   SELECT ITEM",TYPE,19,MINT)
	var items:Array=Bench.NAMES if office else Style.NAMES
	for i in items.size():
		var b:=_button(Rect2(43,176+i*63,268,55),"   "+items[i],_pick.bind(i),i==selected)
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		if selected==i and not get_viewport().gui_get_focus_owner():b.grab_focus()
	_label(Rect2(43,689,270,77),"Keep every finish.\nSwitch back for free.",PLAIN,19,TEXT,HORIZONTAL_ALIGNMENT_LEFT,true)
	_panel(Rect2(335,129,589,495),Color("#142325") if preview.ambient else Color("#2d3532"),LINE)
	_label(Rect2(355,134,442,44),"Bench sample" if office else "Preview in hand",FACE,29,PAPER)
	_label(Rect2(355,172,545,28),title+"   /   "+("Equipped" if comparing else ("Preview" if office else Style.SERIES[series])),PLAIN,19,WHITE)
	_label(Rect2(343,629,575,30),"Drag to turn   ·   Scroll to zoom",TYPE,18,TEXT,HORIZONTAL_ALIGNMENT_CENTER)
	_button(Rect2(341,675,166,45),"Office lamp" if preview.ambient else "Dark corridor",_ambient,false,true,19)
	_button(Rect2(514,675,179,45),"View selection" if comparing else "View equipped",_compare,comparing,not active,19)
	_button(Rect2(700,675,67,45),"−",preview.closer.bind(-.12))
	_button(Rect2(774,675,67,45),"+",preview.closer.bind(.12))
	_button(Rect2(848,675,68,45),"1:1",func():preview.zoom=1.;preview.rotate_to(Vector2.ZERO))
	if id=="torch":_button(Rect2(341,729,575,41),"F   /   Switch flashlight "+("off" if preview.lit else "on"),_switch,preview.lit,true,19)
	_label(Rect2(946,119,451,42),"02   /   DESK FITTINGS" if office else "02   /   COLLECTION",TYPE,19,MINT)
	if not office:
		for i in Style.SKINS.size():
			var name_id:String=Style.SKINS[i]
			var held:=Career.active_skin(wallet,id)==name_id
			var have:=Career.skin_owned(wallet,id,name_id)
			var count:=0
			for t:String in Style.IDS:
				if Career.skin_owned(wallet,t,name_id):count+=1
			var btn:=_button(Rect2(947,172+i*58,450,50),"      "+Style.SERIES[i],_choose.bind(i),i==series)
			btn.alignment=HORIZONTAL_ALIGNMENT_LEFT
			var status:="Equipped" if held else ("Owned" if have else "%d Coins"%Career.SKIN_PRICES[name_id])
			_label(Rect2(1178,174+i*58,204,46),status+"   "+str(count)+"/8",PLAIN,18,INK if i==series else WHITE,HORIZONTAL_ALIGNMENT_RIGHT)
			_panel(Rect2(959,183+i*58,15,28),Color(Style.COLORS[i][0]),Color(Style.COLORS[i][2]))
	var desc:String=Bench.DETAILS[selected] if office else INFO[series]
	if not office and series==4 and selected not in [0,3,6,7]:desc="Blackened metal and a sealed chestnut polymer grip."
	if not office and selected==5:desc+="   The film stays clear."
	var top:=176 if office else 463
	_label(Rect2(949,top,443,77),desc,PLAIN,20,TEXT,HORIZONTAL_ALIGNMENT_LEFT,true)
	if pending=="all":
		_label(Rect2(947,540,450,117),"Equip "+Style.SERIES[series]+" on "+", ".join(_changes())+"?",PLAIN,18,GOLD,HORIZONTAL_ALIGNMENT_LEFT,true)
		_button(Rect2(947,662,450,53),"Confirm collection",_order.bind("all"),true)
		_button(Rect2(947,724,450,46),"Cancel",_dismiss)
		return
	var trade:="extra" if office else "pay"
	if owned:trade="toggle" if office else "equip"
	var action:="Buy & equip   ·   %d Coins"%cost
	if owned:action="Equipped" if active else "Equip"
	if office and owned:action=("Use original" if active else "Equip") if id!="tabs" else "Owned"
	if pending!="":action="Confirm   ·   %d Coins"%cost
	var help:="Included with your kit" if cost==0 else ("Owned   ·   Free to switch" if owned else "After purchase   ·   %d Coins"%left)
	if left<0:help="Earn %d more Coins to buy this item."%(-left)
	if pending!="":help=title+"   ·   %d Coins left"%left
	if message!="":help=message
	_label(Rect2(948,544,448,65),help,PLAIN,20,MINT if left>=0 else GOLD,HORIZONTAL_ALIGNMENT_LEFT,true)
	var permitted:bool=left>=0 and not wallet.get("read_only",false) and (not active or (office and id!="tabs"))
	_button(Rect2(947,617,450,56),action,_order.bind(trade),permitted,permitted)
	if pending!="":_button(Rect2(947,685,450,48),"Cancel",_dismiss)
	elif not office:_button(Rect2(947,685,450,48),"Apply to owned items",_order.bind("all"),false,not _changes().is_empty(),19)
	_label(Rect2(947,739,449,35),"No impact on evidence or lighting",PLAIN,18,TEXT)
