extends Control
# One local drawing surface. Pass translated strings from the office.
var face: Font
var digits: Font
var plain: Font
var level_text := ""
var caption := ""
var rank_text := ""
var amount := ""
var progress_text := ""
var share := 0.0
var zoom := 1.0
var plate := 0.0
var row := 0.0
var ink := Color("#fff1d2")
var gold := Color("#eac282")
var dark := Color("#102923")
const FACE:=preload("res://assets/fonts/CrimsonText-SemiBold.ttf")
const MONO:=preload("res://assets/fonts/LiberationMono-Regular.ttf")
const SANS:=preload("res://assets/fonts/LiberationSans-Regular.ttf")
var stack:=false
var lines:=PackedStringArray()
var high:=89.0
var limit:=1200.0
var ready_for_draw := false

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE

func refresh(profile:Dictionary,width:float,large:bool)->void:
	var p:=Career.progress(profile)
	var wallet:=Career.credits(profile)
	var cz:=TranslationServer.get_locale().begins_with("cs")
	limit=maxf(220,width)
	var unavailable:=bool(profile.get("read_only",false))
	var detail:="%d / %d XP"%[p.current,p.needed]
	var accessible:=("Úroveň %d, %s. %s. Mince k použití %d" if cz else "Level %d, %s. %s. %d Coins available")%[p.level,p.rank,detail,wallet]
	if unavailable:
		p.rank="Účet není dostupný" if cz else "Record unavailable"
		p.level="–"
		detail="—"
		p.ratio=0
		wallet=-1
		accessible=p.rank
	bind_record(p,wallet,[FACE,MONO,SANS],large,accessible,detail,"ÚROVEŇ" if cz else "LEVEL")

func bind_record(p: Dictionary, wallet: int, fonts: Array, large: bool,
		access_text: String, xp_text: String, level_caption := "LEVEL") -> void:
	caption = level_caption
	face = fonts[0]
	digits = fonts[1]
	plain = fonts[2]
	zoom = 1.25 if large else 1.0
	level_text = str(p.level)
	rank_text = str(p.rank)
	amount = str(wallet) if wallet>=0 else "—"
	progress_text = xp_text
	share = clampf(float(p.ratio), 0.0, 1.0)
	accessibility_name = access_text
	plate = maxf(69, maxf(width_for(digits, level_text, 32) + 32, width_for(plain, caption, 15) + 26))
	row = maxf(248, maxf(width_for(face, rank_text, 24) + 58 + width_for(digits, amount, 23),
		width_for(plain, progress_text, 17) + 20))
	var usable:=floorf(limit/zoom)-plate-37
	stack=row>usable
	row=minf(row,usable)
	lines=PackedStringArray()
	var current:=""
	for word in rank_text.split(" "):
		var combined:=word if current.is_empty() else current+" "+word
		if width_for(face,combined,24)>row and not current.is_empty():
			lines.append(current)
			current=word
		else:current=combined
	lines.append(current)
	var separate:=stack and width_for(digits,amount,23)+width_for(plain,progress_text,17)+44>row
	high=89+27*(lines.size()-1)+(30 if separate else 0)
	custom_minimum_size = Vector2(plate + row + 37, high) * zoom
	size = custom_minimum_size.ceil()
	ready_for_draw = true
	queue_redraw()

func measure(font: Font, value: String, px: int) -> float:
	return ceilf(font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x)

func width_for(font: Font, value: String, px: int) -> float:
	return ceilf(measure(font, value, roundi(px * zoom)) / zoom)

func write_line(font: Font, value: String, px: int, x: float, y: float,
		tint: Color, align := 0.0) -> void:
	var px_out := roundi(px * zoom)
	var length_out := measure(font,value,px_out)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	draw_string(font, Vector2(roundf(x * zoom - align * length_out), roundf(y * zoom)),
		value, HORIZONTAL_ALIGNMENT_LEFT, -1, px_out, tint)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE * zoom)

func corner(w: float, h: float, cut: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(cut, 0), Vector2(w-cut, 0), Vector2(w, cut),
		Vector2(w, h-cut), Vector2(w-cut, h), Vector2(cut, h), Vector2(0, h-cut),
		Vector2(0, cut), Vector2(cut, 0)])

func _draw() -> void:
	if not ready_for_draw:
		return
	var w := plate + row + 37
	var scale_v := Vector2.ONE * zoom
	var outline := corner(w, high, 7)
	draw_set_transform(Vector2(1, 3) * zoom, 0, scale_v)
	draw_colored_polygon(outline, Color(0,0,0,0.27))
	draw_set_transform(Vector2.ZERO, 0, scale_v)
	draw_colored_polygon(outline, dark)
	draw_polyline(outline, Color("#947648"), 1.2, true)
	draw_set_transform(Vector2(4,4)*zoom, 0, scale_v)
	draw_polyline(corner(w-8,high-8,5), Color("#577065"), 1.0, true)
	draw_set_transform(Vector2.ZERO, 0, scale_v)
	var cx := 8 + plate*0.5
	var left := plate + 17
	var right := left + row
	var shield := PackedVector2Array([Vector2(12,12), Vector2(plate+4,12),
		Vector2(plate+4,58), Vector2(cx+16,70), Vector2(cx,78),
		Vector2(cx-16,70), Vector2(12,58), Vector2(12,12)])
	draw_colored_polygon(shield, Color("#1c4238"))
	draw_polyline(shield, gold, 1.4, true)
	write_line(plain, caption, 15, cx, 30, gold, 0.5)
	draw_line(Vector2(cx-14,35), Vector2(cx+14,35), Color("#a48a61"), 1)
	write_line(digits, level_text, 32, cx, 65, ink, 0.5)
	var dy:=27*(lines.size()-1)
	for i in lines.size():write_line(face,lines[i],24,left,36+27*i,ink)
	var y:=high-16 if stack else 36.0
	var coin := Vector2(right - width_for(digits, amount, 23) - 19, y-8)
	token(self,coin)
	write_line(digits, amount, 23, right, y, gold, 1)
	draw_rect(Rect2(left,46+dy,row,4),Color("#50685e"))
	if share > 0.0:draw_rect(Rect2(left,46+dy,row*share,4),gold)
	write_line(plain, progress_text, 17, left, 73+dy, Color("#dedbc5"))

static func token(on:CanvasItem,pos:Vector2)->void:
	on.draw_circle(pos+Vector2.DOWN*1.5,11,Color("#4a3419"),true,-1,true)
	on.draw_circle(pos,10.5,Color("#dfad61"),true,-1,true)
	on.draw_arc(pos,10,PI,TAU,24,Color("#ffe6a5"),1.4,true)
	on.draw_circle(pos,8,Color("#755127"),false,1.1,true)
	on.draw_colored_polygon(PackedVector2Array([pos+Vector2.UP*5,pos+Vector2.RIGHT*3,pos+Vector2.DOWN*5,pos+Vector2.LEFT*3]),Color("#694423"))
	on.draw_line(pos+Vector2(0,-4),pos+Vector2(2,0),Color("#fff0bc"),1,true)
