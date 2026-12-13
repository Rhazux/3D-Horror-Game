extends Control
## Canvas coordinates stay independent of screen resolution. One viewport, dirty on edits only.
const W := 1830.0
const H := 1180.0
const FONT := preload("res://assets/fonts/CrimsonText-Italic.ttf")
const FACE := preload("res://assets/fonts/LiberationSans-Bold.ttf")
const COLORS := [Color("#193038"),Color("#982c20"),Color("#184688"),Color("#116146")]
var history: Array=[]
var strokes: Array=[]
var tool:="Pen"
var colour:=0
var draft:={}
var scope:="unit"
var saved:=true
var heading:="Unit notes"
var pending:=""
var on_change:Callable
var state:Label

func dirty() -> void:
	queue_redraw()
	get_viewport().render_target_update_mode=SubViewport.UPDATE_ONCE
	if is_instance_valid(state):
		state.text = "Save failed" if not saved else ("Click to place text" if pending!="" else tool+"   ·   "+heading)

func filename() -> String:
	return ProjectSettings.globalize_path(DataDir.p("boards/"+scope.sha256_text()+".json"))

func choose(key:String,title:String) -> void:
	scope=key
	heading=title
	history=[]
	strokes=[]
	draft={}
	pending=""
	var path:=filename()
	if FileAccess.file_exists(path):
		var data=JSON.parse_string(FileAccess.get_file_as_string(path))
		if data is Array: strokes=data
	dirty()

func save_board() -> bool:
	var path:=filename()
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f:=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not f:return false
	f.store_string(JSON.stringify(strokes))
	f.flush()
	var ok:=f.get_error()==OK
	f.close()
	return ok and DirAccess.rename_absolute(path+".tmp",path)==OK

func undo() -> void:
	draft={}
	pending=""
	if history.size(): strokes=history.pop_back()
	elif strokes.size():strokes.pop_back()
	saved=save_board()
	dirty()

func commit(entry:Dictionary) -> void:
	history.append(strokes.duplicate())
	if history.size()>48:history.pop_front()
	strokes.append(entry)
	saved=save_board()
	dirty()

func handle(p:Vector2,down:bool,motion:bool) -> void:
	p=p.clamp(Vector2(8,76),Vector2(W-8,H-10))
	var xy:=[roundi(p.x),roundi(p.y)]
	if not motion and down:
		if pending!="":
			xy[0]=minf(xy[0],W-630)
			xy[1]=maxf(xy[1],116)
			var text:=pending
			pending=""
			commit({"kind":"Text","ink":colour,"pts":[xy],"caption":text})
			return
		draft={"kind":tool,"ink":colour,"pts":[xy]}
	if draft.is_empty():return
	var pts:Array=draft.pts
	var last:Vector2=Vector2(pts.back()[0],pts.back()[1])
	if motion and last.distance_to(p)<2:return
	if tool in ["Arrow","Circle","Line"] and pts.size()>1:pts.pop_back()
	pts.append(xy)
	if not motion and not down:
		var record:=draft
		draft={}
		commit(record)
	else:dirty()

func render(record:Dictionary) -> void:
	var p:=PackedVector2Array()
	for xy:Array in record.pts:p.append(Vector2(xy[0],xy[1]))
	if not p.size():return
	var a:=p[0]
	var b:=p[-1]
	var ink:Color=COLORS[int(record.ink)]
	match record.kind:
		"Text":
			draw_multiline_string(FONT,a,String(record.caption),HORIZONTAL_ALIGNMENT_LEFT,610,43,3,ink)
		"Circle":
			draw_arc((a+b)*.5,a.distance_to(b)*.5,0,TAU,80,ink,5,true)
		"Arrow","Line":
			draw_line(a,b,ink,5,true)
			if record.kind=="Arrow":
				for s in [-1,1]:draw_line(b,b+b.direction_to(a).rotated(s*.55)*31.,ink,5,true)
		_:
			var clear:bool=record.kind=="Erase"
			var c:Color=Color("#e2e5d9") if clear else ink
			if p.size()>1:
				if not clear:draw_polyline(p,Color(c,.21),8,true)
				draw_polyline(p,c,43 if clear else 4.5,true)
			draw_circle(b,21 if clear else 2.5,c)

func _draw() -> void:
	draw_rect(Rect2(0,0,W,H),Color("#e2e5d9"))
	for i in 21:
		var centre:=Vector2(97+posmod(i*187,1550),217+posmod(i*321,842))
		draw_arc(centre,58+i*3,-.17,2.4,32,Color("#4b565407"),9,true)
		draw_line(centre,centre+Vector2(164,13),Color("#546f7106"),28,true)
	for i in 27:draw_line(Vector2(90,112+i*36),Vector2(1670,107+i*36),Color("#73756709"),3)
	draw_string(FACE,Vector2(37,52),"WORKING NOTES   /   "+heading.to_upper()+"    •    UNVERIFIED",HORIZONTAL_ALIGNMENT_LEFT,1620,28,Color("#475757"))
	draw_line(Vector2(30,69),Vector2(1730,69),Color("#899691"),2)
	for r:Dictionary in strokes:render(r)
	if not draft.is_empty():render(draft)
