extends Control
## The drawings are readings of the archived inserts, independent of the case generator.
var episode:String
var side:int
var playing:=false
var elapsed:=0.
var previous:=-1
var sound:AudioStreamPlayer
var head:=0.
var slider:HSlider

func setup(id:String,index:int)->void:
	episode=id
	side=index
	custom_minimum_size.y=148
	size_flags_horizontal=SIZE_EXPAND_FILL
	mouse_filter=MOUSE_FILTER_IGNORE
	set_process(false)
	if episode=="provoz.1":
		slider=HSlider.new()
		slider.min_value=0.
		slider.max_value=1.
		slider.step=.01
		slider.value_changed.connect(func(v):head=v;queue_redraw())
		slider.accessibility_name="Move from the shutter toward the side pane"
		add_child(slider)
		slider.set_anchors_preset(PRESET_BOTTOM_WIDE)
		slider.offset_top=-23
		slider.offset_bottom=-2
	elif episode in ["provoz.2","hudba.2"]:
		sound=AudioStreamPlayer.new()
		add_child(sound)
		if AudioServer.get_bus_index("SFX")>=0:sound.bus="SFX"
		sound.volume_db=-9.

func play()->void:
	if not sound:return
	sound.stop()
	previous=-1
	playing=not playing
	elapsed=0.
	set_process(playing)
	queue_redraw()

func _process(delta:float)->void:
	elapsed+=delta
	var now:=int(elapsed)
	if now!=previous:
		previous=now
		var cue:String=({0:"tape_start",1:"field_tick1",8:"field_tick2"} if episode=="provoz.2" else {0:"tape_start",1:"nurse_bell",5:"tape_start"}).get(now,"")
		if cue!="":
			sound.stream=load("res://assets/sounds/"+cue+".wav")
			sound.play()
		if now>=9:playing=false;set_process(false)
	queue_redraw()

const INK:=Color("#243e3f")
const BLUE:=Color("#77c8cc")
const CHALK:=Color("#f9e5b3")
const RED:=Color("#f07e59")
func _label(at:Vector2,s:String,col:=CHALK)->void:
	draw_string(ThemeDB.fallback_font,at,s,HORIZONTAL_ALIGNMENT_LEFT,-1,16,col)
func _draw()->void:
	var w:=size.x
	draw_rect(Rect2(Vector2.ZERO,size),INK)
	if episode=="provoz.1":
		var eye:=Vector2(w*(.17+.54*head),97)
		var pane:=Vector2(w*(.75 if side==0 else .44),51)
		var screen:=Vector2(w*.33,13)
		draw_line(screen,screen+Vector2(70,0),CHALK,5.)
		draw_line(Vector2(15,62),Vector2(w*.54,62),RED,6.)
		draw_line(pane-Vector2(19,5),pane+Vector2(19,5),BLUE,5.)
		draw_circle(eye,6,CHALK)
		draw_dashed_line(eye,eye.lerp(screen,35./84.),RED,2.)
		_label(Vector2(12,48),"Shutter")
		_label(Vector2(w*.55,32),"Side pane",BLUE)
		_label(Vector2(11,115),"Booth")
		if side==0 and head>.70:
			draw_polyline(PackedVector2Array([eye,pane,screen]),BLUE,2.4,true)
			var frame:=Rect2(w-100,47,83,62)
			draw_rect(frame,Color("#0c2026"))
			draw_rect(frame,CHALK,false,2.)
			draw_circle(Vector2(w-24,54),5,Color.WHITE)
			draw_arc(frame.get_center(),17,0,TAU,24,BLUE,2.)
		return
	if episode in ["provoz.2","hudba.2"]:
		var cinema:=episode=="provoz.2"
		var left:=24.
		var step:=(w-2*left)/9.
		for i in 9:
			var x:=left+step*i
			draw_rect(Rect2(x,26,step-3,58),Color("#183232"))
			draw_line(Vector2(x,15),Vector2(x,25),CHALK,1.)
			_label(Vector2(x,108),str((130 if cinema else 6)+i)+"s")
			if cinema and i>1 and i<8 or not cinema and i in [2,3,4]:continue
			for n in 14:
				var p:=Vector2(x+step*n/15.+2,55)
				var dy:=Vector2(0,3.+17.*absf(sin(n*.88+i)))
				draw_line(p-dy,p+dy,BLUE,2.)
		var mark:=left+elapsed*step
		draw_line(Vector2(mark,10),Vector2(mark,110),RED,3.)
		_label(Vector2(22,136),"Sound strip    /    replacement leader" if cinema else "Rehearsal    /    pause between verses")
		return
	var slots:=5 if episode=="prijem.1" else 4
	for i in slots:
		var x:=18+(w-36)*i/float(slots)
		var rect:=Rect2(x,18,(w-36)/slots-7.,104)
		draw_rect(rect,Color("#315153"))
		draw_rect(rect,BLUE,false,1.)
		var at:=rect.get_center()
		match episode:
			"prijem.1","zasobovani.1":
				var slot:=Rect2(at.x-30,at.y-15,60,30)
				draw_rect(slot,CHALK,false,2.)
				if i==(2 if episode=="prijem.1" or side==1 else 1):
					draw_line(slot.position,slot.position+Vector2(12,12),RED,4.)
					draw_line(slot.position+Vector2(12,12),slot.position+Vector2(25,12),RED,4.)
				_label(Vector2(x+9,112),str(11+i if side==0 else 25-i) if episode=="prijem.1" else str([4,8,18,24][i]))
			"prijem.2","zasobovani.2":
				for j in 3:draw_dashed_line(Vector2(x+8,40+22*j),Vector2(rect.end.x-6,40+22*j),BLUE,1.3,6.)
				if episode=="prijem.2":
					if i==0:_label(at+Vector2(-30,-16),"01:14")
					if i==2-side:_label(at+Vector2(-30,32),"01:27",RED)
				else:
					_label(at+Vector2(-32,3),[["06:20","214 g","14:40","46 g"],["Carton","46 g","Watch","168 g"]][side][i])
			"hudba.1":
				for j in 5:draw_circle(Vector2(x+11,34+16*j),3,RED)
				_label(at+Vector2(-24,4),["VII","VIII","IX","X"][i])
				if side==1 and i<2:draw_line(at-Vector2(22,28),at+Vector2(23,-22),BLUE,3.)
