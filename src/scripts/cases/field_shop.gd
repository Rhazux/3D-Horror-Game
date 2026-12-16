extends Control
## Office overlay. The dispatch board lives in its own 3D-disabled viewport,
## so this page always belongs to the actual office or the open case menu.
const Style := preload("res://scripts/cases/kit_finishes.gd")
const Bench := preload("res://scripts/cases/kit_desk.gd")
const Viewer := preload("res://scripts/cases/kit_preview.gd")
const TYPE := preload("res://assets/fonts/LiberationMono-Regular.ttf")
const FACE := preload("res://assets/fonts/Anton-Regular.ttf")
const PLAIN := preload("res://assets/fonts/CrimsonText-SemiBold.ttf")
const PEN := preload("res://assets/fonts/CrimsonText-Italic.ttf")
const SANS := preload("res://assets/fonts/LiberationSans-Bold.ttf")
const Journal := preload("res://scripts/cases/case_journal.gd")
const DESIGN := Vector2(1440,810)
const PAPER := Journal.PAPER
const INK := Journal.INK
const TEXT := Journal.INK_SOFT
const RED := Journal.RED
const BLUE := Journal.INK_BLUE
const GREEN := Color("#214c39")
const RULE := Color("#806e527d")
const IVORY := Color("#fff9eb")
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
	shade.color=Color("#0d1915f7")
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(paper)
	paper.size=DESIGN
	paper.mouse_filter=Control.MOUSE_FILTER_IGNORE
	get_viewport().size_changed.connect(_layout)
	_layout()
	_binding()
	paper.add_child(controls)
	controls.size=DESIGN
	controls.mouse_filter=Control.MOUSE_FILTER_IGNORE
	paper.add_child(preview)
	preview.position=Vector2(63,129)
	preview.size=Vector2(440,350)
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
	style.set_corner_radius_all(2)
	return style

func _panel(r:Rect2,bg:Color,edge:Color) -> void:
	var p:=Panel.new()
	p.position=r.position
	p.size=r.size
	p.mouse_filter=Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel",_box(bg,edge))
	controls.add_child(p)

func _label(r:Rect2,t:String,font:Font=PLAIN,px:int=21,tint:Color=INK,align:=HORIZONTAL_ALIGNMENT_LEFT,wrap:=false) -> Label:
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

func _sheet(asset:Texture2D,area:Rect2) -> void:
	var leaf:=TextureRect.new()
	leaf.texture=asset
	leaf.stretch_mode=TextureRect.STRETCH_SCALE
	leaf.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	leaf.position=area.position
	leaf.size=area.size
	leaf.mouse_filter=Control.MOUSE_FILTER_IGNORE
	paper.add_child(leaf)

func _binding() -> void:
	# The journal spread is static. Changing a finish only replaces the controls.
	_sheet(preload("res://assets/ui/leather.png"),Rect2(16,12,1266,786))
	var stitch:=ReferenceRect.new()
	stitch.border_color=Color(0.55,0.45,0.32,0.5)
	stitch.border_width=2
	stitch.editor_only=false
	stitch.position=Vector2(25,21)
	stitch.size=Vector2(1248,768)
	stitch.mouse_filter=Control.MOUSE_FILTER_IGNORE
	paper.add_child(stitch)
	_sheet(preload("res://assets/ui/page_plain.png"),Rect2(34,28,615,754))
	_sheet(preload("res://assets/ui/page_ruled.png"),Rect2(649,28,615,754))
	# A folded shadow at the gutter, behind text and out of the hit area.
	for side:int in [-1,1]:
		var shades:=Gradient.new()
		shades.colors=PackedColorArray([Color("#37281176"),Color("#37281100")])
		var ramp:=GradientTexture2D.new()
		ramp.gradient=shades
		ramp.width=48
		ramp.height=1
		if side<0:
			ramp.fill_from=Vector2.RIGHT
			ramp.fill_to=Vector2.ZERO
		_sheet(ramp,Rect2(621 if side<0 else 649,28,28,754))

func _button(r:Rect2,t:String,cb:Callable,active:=false,enabled:=true,px:=23,tab:Color=Color.TRANSPARENT) -> Button:
	var b:=Button.new()
	b.text=t
	b.position=r.position
	b.size=r.size
	b.disabled=not enabled
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND if enabled else Control.CURSOR_ARROW
	var divider:=tab.a>0
	b.add_theme_font_override("font",FACE if divider else PLAIN)
	b.add_theme_font_size_override("font_size",px)
	var ink:=IVORY if divider or active else (INK if enabled else Color("#5e513e"))
	var action:=active and (t.begins_with("Confirm") or t.begins_with("Buy & equip") or t in ["Equip","Use original"])
	var bg:=tab if divider else ((Journal.TAB_COLORS.tools if action else BLUE) if active else Color("#fff9ebbe"))
	if not enabled:bg=Color("#e2d9c680")
	for state:String in ["normal","disabled","hover","pressed","focus"]:
		var hot:=state in ["hover","pressed"]
		var tint:=bg
		if hot:tint=bg.lightened(.08) if divider or active else Color("#fffcf2")
		var style:=_box(tint,RED if hot else RULE)
		if divider:
			style.corner_radius_top_right=9
			style.corner_radius_bottom_right=9
			style.shadow_size=4
			style.shadow_offset=Vector2(2,3)
			style.shadow_color=Color("#0000006e")
			style.border_color=IVORY if active else Color("#231c19a0")
		if state=="focus":
			style.bg_color=Color.TRANSPARENT
			style.border_color=IVORY if active or divider else RED
			style.set_border_width_all(2)
			style.shadow_size=0
		b.add_theme_stylebox_override(state,style)
		b.add_theme_color_override("font_"+state+"_color",ink)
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
	if office!=open_desk and DisplayServer.get_name()!="headless":GameState.play_2d("paper",-12.)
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
	_button(Rect2(1263,66,156,62),"Field kit",_tab.bind(false),not office,true,25,Journal.TAB_COLORS.tools)
	_button(Rect2(1263,134,156,62),"Desk fittings",_tab.bind(true),office,true,23,Journal.TAB_COLORS.podezreli)
	_button(Rect2(1263,225,156,58),"Back   [Esc]",_dismiss,false,true,22,Journal.TAB_COLORS.spis)
	_panel(Rect2(1264,136 if office else 68,6,58),IVORY,IVORY)
	_label(Rect2(58,43,325,26),"COUNTY RECORDS   /   KIT",TYPE,18,BLUE)
	_label(Rect2(58,68,470,48),"Desk fittings" if office else "Equipment skins",FACE,36)
	_panel(Rect2(59,115,106,3),RED,RED)
	_label(Rect2(379,55,242,45),"Bench sample" if office else ("Equipped" if comparing else Style.SERIES[series]),PEN,25,TEXT,HORIZONTAL_ALIGNMENT_RIGHT)
	# Mounted sample photograph. The light controls still operate on the 3D rig.
	_panel(Rect2(57,123,452,362),IVORY,RULE)
	_panel(Rect2(62,128,442,352),Color("#142325") if preview.ambient else Color("#2d3532"),RULE)
	_button(Rect2(517,128,108,52),"Lamp" if preview.ambient else "Corridor",_ambient,false,true,21)
	_button(Rect2(517,188,108,52),"Selected" if comparing else "Current",_compare,comparing,not active,21)
	_button(Rect2(517,248,108,49),"+",preview.closer.bind(.12),false,true,29)
	_button(Rect2(517,304,108,49),"−",preview.closer.bind(-.12),false,true,29)
	_button(Rect2(517,360,108,49),"1:1",func():preview.zoom=1.;preview.rotate_to(Vector2.ZERO))
	if id=="torch":_button(Rect2(517,420,108,58),"F   /   "+("Off" if preview.lit else "On"),_switch,preview.lit,true,22)
	_label(Rect2(58,485,571,33),"Drag to turn   ·   Scroll to zoom   ·   "+("Equipped" if comparing else ("Preview" if office else "In hand")),PEN,22,BLUE)
	_label(Rect2(58,522,565,32),"Select a fitting" if office else "Select a tool",FACE,24,RED)
	var items:Array=Bench.NAMES if office else Style.NAMES
	for i in items.size():
		var b:=_button(Rect2(58+(i%2)*287,560+floori(i/2.0)*50,279,44),"   "+items[i],_pick.bind(i),i==selected)
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		if i==selected:
			_panel(Rect2(b.position.x+3,b.position.y+4,4,36),IVORY,IVORY)
			if not get_viewport().gui_get_focus_owner():b.grab_focus()
	if office:_label(Rect2(58,717,567,39),"Permanent fittings for your records office.",PEN,22,BLUE)
	_label(Rect2(680,44,297,28),"OFFICE ISSUE" if office else "FINISH REGISTER",TYPE,18,BLUE)
	_label(Rect2(680,73,338,53),title,FACE,32)
	_panel(Rect2(681,128,100,3),RED,RED)
	var reserved:=int(wallet.get("coins",money))-money
	_panel(Rect2(1002,48,236,77),Color("#14292c"),Color("#352a1e"))
	_label(Rect2(1011,53,218,36),"%d Coins"%money,SANS,24,Color("#efcf89"),HORIZONTAL_ALIGNMENT_CENTER)
	_label(Rect2(1007,87,226,30),("%d held of %d"%[reserved,money+reserved]) if reserved else "Available",PLAIN,20,IVORY,HORIZONTAL_ALIGNMENT_CENTER)
	if not office:
		_label(Rect2(717,137,231,31),"Finish",PEN,22,TEXT)
		_label(Rect2(971,137,175,31),"For this tool",PEN,22,TEXT,HORIZONTAL_ALIGNMENT_RIGHT)
		_label(Rect2(1156,137,75,31),"Set",PEN,22,TEXT,HORIZONTAL_ALIGNMENT_CENTER)
		for i in Style.SKINS.size():
			var name_id:String=Style.SKINS[i]
			var held:=Career.active_skin(wallet,id)==name_id
			var have:=Career.skin_owned(wallet,id,name_id)
			var count:=0
			for t:String in Style.IDS:
				if Career.skin_owned(wallet,t,name_id):count+=1
			var y:=171+i*55
			var btn:=_button(Rect2(681,y,556,49),"      "+Style.SERIES[i],_choose.bind(i),i==series,true,25)
			btn.alignment=HORIZONTAL_ALIGNMENT_LEFT
			# Keep the fabric chip separate from type even at fractional UI scale.
			for state:String in ["normal","disabled","hover","pressed","focus"]:
				btn.get_theme_stylebox(state).content_margin_left=22
			var status:="Equipped" if held else ("Owned" if have else "%d Coins"%Career.SKIN_PRICES[name_id])
			_label(Rect2(931,y,214,48),status,SANS,19,IVORY if i==series else (GREEN if have else TEXT),HORIZONTAL_ALIGNMENT_RIGHT)
			_label(Rect2(1154,y,77,48),str(count)+"/8",TYPE,19,IVORY if i==series else BLUE,HORIZONTAL_ALIGNMENT_CENTER)
			_panel(Rect2(693,y+10,19,29),Color(Style.COLORS[i][0]),Color(Style.COLORS[i][2]))
			_panel(Rect2(693,y+31,19,6),Color(Style.COLORS[i][2]),Color(Style.COLORS[i][2]))
	var desc:String=Bench.DETAILS[selected] if office else INFO[series]
	if not office and series==4 and selected not in [0,3,6,7]:desc="Blackened metal and a sealed chestnut polymer grip."
	if not office and selected==5:desc+="   The film stays clear."
	if office:
		_label(Rect2(681,179,540,41),"Office use",FACE,26,RED)
		_label(Rect2(681,226,548,111),desc,PLAIN,26,INK,HORIZONTAL_ALIGNMENT_LEFT,true)
		_label(Rect2(681,368,550,72),"Keep every purchase. Switch back for free." if id!="tabs" else "Saved views never change your evidence.",PEN,23,BLUE,HORIZONTAL_ALIGNMENT_LEFT,true)
	else:_label(Rect2(684,448,550,75),desc,PLAIN,23,TEXT,HORIZONTAL_ALIGNMENT_LEFT,true)
	_panel(Rect2(681,533,555,2),RULE,RULE)
	if pending=="all":
		_label(Rect2(681,540,556,84),"Equip "+Style.SERIES[series]+" on "+", ".join(_changes())+"?",PLAIN,20,RED,HORIZONTAL_ALIGNMENT_LEFT,true)
		_button(Rect2(681,628,556,54),"Confirm collection",_order.bind("all"),true)
		_button(Rect2(681,689,556,45),"Cancel",_dismiss)
		return
	var trade:="extra" if office else "pay"
	if owned:trade="toggle" if office else "equip"
	var action:="Buy & equip   ·   %d Coins"%cost
	if owned:action="Equipped" if active else "Equip"
	if office and owned:action=("Use original" if active else "Equip") if id!="tabs" else "Owned"
	if pending!="":action="Confirm   ·   %d Coins"%cost
	var help:="Included with your kit" if cost==0 else ("Owned   ·   Free to switch" if owned else "After purchase   ·   %d Coins"%left)
	if left<0:help="Earn %d more Coins to buy this item."%(-left)
	if pending!="":help=title+("" if office else "   /   "+Style.SERIES[series])+"   ·   %d Coins left"%left
	if message!="":help=message
	_label(Rect2(681,541,556,80),help,PLAIN,24,GREEN if left>=0 else RED,HORIZONTAL_ALIGNMENT_LEFT,true)
	var permitted:bool=left>=0 and not wallet.get("read_only",false) and (not active or (office and id!="tabs"))
	_button(Rect2(681,628,556,54),action,_order.bind(trade),permitted,permitted)
	if pending!="":_button(Rect2(681,689,556,45),"Cancel",_dismiss)
	elif not office:_button(Rect2(681,689,556,45),"Apply to owned items",_order.bind("all"),false,not _changes().is_empty(),22)
	_label(Rect2(681,735,556,33),"No impact on evidence or lighting",PEN,21,TEXT,HORIZONTAL_ALIGNMENT_CENTER)
