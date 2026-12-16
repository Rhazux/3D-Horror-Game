extends RefCounted
## LS-3 display. Only the controls are drawn on the glass. The 3D shell is unchanged.
const BOLD := preload("res://assets/fonts/LiberationSans-Bold.ttf")
const TEXT := preload("res://assets/fonts/LiberationSans-Regular.ttf")
const FACE := preload("res://assets/fonts/Anton-Regular.ttf")
const PAPER := Color("#fff4d9")
const INK := Color("#102227")
const BG := Color("#081418")
const DECK := Color("#12262b")
const LINE := Color("#6c898b")
const WHITE := Color("#f7fcf9")
const SOFT := Color("#c1d5d5")
const SEA := Color("#83f3d2")
const GOLD := Color("#ffce78")
const CORAL := Color("#ffab93")

static func panel(color:Color, border:Color, x:int=0,y:int=0) -> StyleBoxFlat:
	var st:=StyleBoxFlat.new()
	st.bg_color=color
	st.border_color=border
	st.set_border_width_all(1)
	st.set_corner_radius_all(7)
	st.content_margin_left=x
	st.content_margin_right=x
	st.content_margin_top=y
	st.content_margin_bottom=y
	return st

static func key(b:Button,active:=false,primary:=false) -> void:
	for state in ["normal","hover","pressed","focus","disabled"]:
		var accent:=GOLD if primary else SEA
		var bg:Color=accent if active else Color("#1a373c")
		var edge:Color=bg if active else Color("#81a2a3")
		var ink:=INK if active else WHITE
		if state=="focus":
			bg=Color.TRANSPARENT
			edge=Color.WHITE
		elif state=="disabled":
			bg=Color("#162a2c")
			ink=Color("#acc2be")
			edge=LINE
		elif state!="normal":
			bg=PAPER if active else Color("#285457")
			edge=GOLD if active else SEA
		var style:=panel(bg,edge,15,7)
		if state=="focus":style.set_border_width_all(3)
		b.add_theme_stylebox_override(state,style)
		b.add_theme_color_override("font_color" if state=="normal" else "font_"+state+"_color",ink)
	b.add_theme_font_override("font",BOLD)

static func label(t:String,points:int,col:Color=WHITE,face:Font=BOLD) -> Label:
	var l:=Label.new()
	l.text=t
	l.add_theme_font_override("font",face)
	var tree:=Engine.get_main_loop() as SceneTree
	var compact:=tree!=null and tree.root.size.y<900
	var size:=maxi(25 if compact else 23,points+(3 if compact else 1))
	l.add_theme_font_size_override("font_size",size+(4 if GameState.text_large else 0))
	l.add_theme_color_override("font_color",col)
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return l

static func note(p:Control,t:String,points:int=23,col:Color=SOFT,face:Font=TEXT) -> Label:
	var l:=label(t,points,col,face)
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	p.add_child(l)
	return l

static func box(p:Control,style:StyleBoxFlat,space:int=10)->VBoxContainer:
	var surround:=PanelContainer.new()
	surround.add_theme_stylebox_override("panel",style)
	surround.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	p.add_child(surround)
	var contents:=VBoxContainer.new()
	contents.add_theme_constant_override("separation",space)
	surround.add_child(contents)
	return contents

static func line(p:Control,space:int=12)->HBoxContainer:
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",space)
	p.add_child(row)
	return row

class Seal extends Control:
	## Instrument identifiers, not a reconstruction of a person's print.
	var print_mode:=true
	func _draw()->void:
		var c:=size*.5
		var tint:=Color("#80ebcc") if print_mode else Color("#ffb1a2")
		if not print_mode:
			var curve:=PackedVector2Array()
			for i in 65:
				var t:=TAU*i/64
				curve.append(c+Vector2(19*sin(t)*(1.-.41*cos(t)), -25*cos(t)))
			draw_polyline(curve,tint,3,true)
			draw_arc(c+Vector2(0,5),12,.94,2.95,21,tint,3,true)
			return
		for n in 5:
			var r:=float(25-5*n)
			var points:=PackedVector2Array()
			for i in 49:
				var a:float=lerpf(-2.13,2.06+.11*n,i/48.)
				points.append(c+Vector2(r*sin(a)-r*.115*cos(a),-r*cos(a)*1.12))
			draw_polyline(points,tint,2.3,true)
		for j in 3:
			draw_line(c+Vector2(-7+6*j,7),c+Vector2(-10+5*j,22+2*j),tint,2.25,true)
