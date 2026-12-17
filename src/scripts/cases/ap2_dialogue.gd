extends VBoxContainer
## Dialogue transport. All bookmarks and spans use the source's media clock.
const Tape:=preload("res://scripts/cases/ap2_tape.gd")
const Faces:=preload("res://scripts/cases/archive_faces.gd")
const P:=preload("res://scripts/cases/case_paper_ui.gd")
const GOLD:=Color("#efc378")
const INK:=Color("#0c1a18")
const PAPER:=Color("#efe5c9")
const MINT:=Color("#9ad6b7")
var file
var eid:String
var rec:Dictionary
var track:Dictionary
var ledger:Dictionary
var player:=AudioStreamPlayer.new()
var portraits:=HBoxContainer.new()
var cards:={}
var lines:=VBoxContainer.new()
var scroll:=ScrollContainer.new()
var shown:={}
var clock:Label
var status:Label
var play:Button
var cite:Button
var follow_button:Button
var timeline:=Control.new()
var note:=LineEdit.new()
var position_label:Label
var clear:=false
var following:=true
var manual:=false
var end_at:=-1
var bookmark:Button
var ms:=0
var length_ms:=0
var started:=0
var rates:=[1.,.85,1.15]
var rate:=0
var quiet:=false
var looped:=false
var vol:=HSlider.new()
var previous:=[]
var live_before:={}
var permitted:=false
var levels:={}
var band:=ScrollContainer.new()
var counter:Label
var pending_follow:=0
var speakers:={}
var last_chunk:=-1
var abc:Button

func caption(parent,s:String,px:=20,color:=PAPER,face:="body",expand:=false)->Label:
	var l:=P.lbl(s,px,color,face)
	if expand:
		l.size_flags_horizontal=SIZE_EXPAND_FILL
		l.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	parent.add_child(l)
	return l

func row(parent)->HBoxContainer:
	var h:=HBoxContainer.new()
	h.add_theme_constant_override("separation",8)
	parent.add_child(h)
	return h

func style(bg:Color,line:Color,pad:=7)->StyleBoxFlat:
	var s:=StyleBoxFlat.new()
	s.bg_color=bg
	s.border_color=line
	s.set_border_width_all(1)
	s.set_corner_radius_all(4)
	s.content_margin_left=pad
	s.content_margin_right=pad
	s.content_margin_top=3
	s.content_margin_bottom=3
	return s

func action(parent,title:String,cb:Callable,featured:=false)->Button:
	var bt:=Button.new()
	bt.text=title
	bt.add_theme_font_override("font",P.font("semi"))
	bt.add_theme_font_size_override("font_size",P.sz(20))
	bt.add_theme_color_override("font_color",INK if featured else PAPER)
	bt.add_theme_color_override("font_hover_color",Color.WHITE)
	bt.add_theme_stylebox_override("normal",style(GOLD if featured else Color("#263b34"),GOLD if featured else Color("#516258")))
	bt.add_theme_stylebox_override("hover",style(Color("#39554b"),GOLD))
	bt.add_theme_stylebox_override("focus",style(Color.TRANSPARENT,GOLD))
	bt.pressed.connect(cb)
	parent.add_child(bt)
	return bt

func setup(f,id:String,owner_deck)->void:
	file=f
	eid=id
	rec=file.ev(id).recording
	ledger=Tape.state(file,id)
	track=Tape.master(rec.asset)
	length_ms=track.ms
	add_child(player)
	player.finished.connect(_ended)
	var h:=row(self)
	caption(h,"AP-2",26,PAPER,"title")
	var plate:=P.panel(PAPER,Color("#807658"),3,1)
	plate.size_flags_horizontal=SIZE_EXPAND_FILL
	h.add_child(plate)
	var title:=caption(plate,rec.device+"   /   "+rec.origin_id,22,INK,"type",true)
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	status=caption(h,"Paused",18,MINT,"type")
	action(h,"Close  [X]",owner_deck.close_player)
	var glass:=P.panel(INK,Color("#41554a"),10,1)
	glass.size_flags_vertical=SIZE_EXPAND_FILL
	add_child(glass)
	var stack:=VBoxContainer.new()
	glass.add_child(stack)
	var top:=row(stack)
	caption(top,"PARTICIPANTS    /    ARCHIVE",17,MINT,"type",true)
	caption(top,"TRANSCRIPT       ",17,MINT,"type")
	clock=caption(top,"",19,PAPER,"type")
	var mid:=row(stack)
	mid.size_flags_vertical=SIZE_EXPAND_FILL
	band.size_flags_horizontal=SIZE_EXPAND_FILL
	band.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	mid.add_child(band)
	band.add_child(portraits)
	band.size_flags_vertical=SIZE_SHRINK_CENTER
	band.custom_minimum_size.y=277
	portraits.size_flags_vertical=SIZE_SHRINK_CENTER
	portraits.add_theme_constant_override("separation",7)
	if rec.asset=="intercom":
		for role in ["G","O","V"]:card(role)
	elif rec.get("verified_voices",false):
		# This copy came with a signed speaker check, even in transcript-only mode.
		for cue in track.cues:card(cue[2])
	scroll.size_flags_horizontal=SIZE_EXPAND_FILL
	scroll.size_flags_stretch_ratio=1.19
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	mid.add_child(scroll)
	lines.size_flags_horizontal=SIZE_EXPAND_FILL
	scroll.add_child(lines)
	scroll.gui_input.connect(_scroll_intent)
	var strip:=row(stack)
	position_label=caption(strip,"00:00",19,PAPER,"type")
	timeline.custom_minimum_size.y=42
	timeline.size_flags_horizontal=SIZE_EXPAND_FILL
	timeline.mouse_default_cursor_shape=CURSOR_POINTING_HAND
	strip.add_child(timeline)
	timeline.draw.connect(wave)
	timeline.gui_input.connect(scrub)
	caption(strip,Tape.timecode(length_ms),19,PAPER,"type")
	var trn:=row(self)
	play=action(trn,"Play",toggle)
	play.custom_minimum_size.x=65
	action(trn,"−3 s",func():seek(maxi(0,ms-3000),player.playing))
	action(trn,"‹ Prev",step.bind(-1))
	action(trn,"Next ›",step.bind(1))
	action(trn,"Replay line",replay)
	follow_button=action(trn,"Transcript",transcript)
	var speed:=action(trn,"1.0×",func():pass)
	speed.pressed.connect(func():
		rate=(rate+1)%rates.size()
		player.pitch_scale=rates[rate]
		speed.text=str(rates[rate])+"×")
	if owner_deck.upgraded:
		abc=action(trn,"A–B",loop)
		if ledger.a>=0:abc.text="Clear" if ledger.b>=0 else "Set B"
	bookmark=action(trn,"Mark" if ledger.marks.is_empty() else "Marks  "+str(ledger.marks.size()),mark)
	action(trn,"Go to mark",jump)
	var opts:=row(self)
	var mix:=action(opts,"Clear voice",func():pass)
	mix.pressed.connect(func():
		clear=not clear
		mix.text="Tape mix" if clear else "Clear voice"
		load_mix())
	vol.max_value=1
	vol.step=.01
	vol.value=ledger.get("volume",1.)
	vol.custom_minimum_size.x=84
	vol.value_changed.connect(volume)
	opts.add_child(vol)
	note.placeholder_text="My note on this excerpt"
	note.size_flags_horizontal=SIZE_EXPAND_FILL
	opts.add_child(note)
	note.text_changed.connect(save_note)
	note.focus_entered.connect(func():following=false;follow_button.text="Follow playback")
	cite=action(opts,"Cite selected line",quote,true)
	ms=clampi(int(ledger.ms),0,length_ms)
	for role in ledger.order:card(role)
	load_mix()
	volume(vol.value)
	refresh(true)
	play.grab_focus()

func mark()->void:
	if ms in ledger.marks:ledger.marks.erase(ms)
	else:
		ledger.marks.append(ms)
		ledger.marks.sort()
	bookmark.text="Marks  "+str(ledger.marks.size())
	timeline.queue_redraw()

func jump()->void:
	if ledger.marks.is_empty():return
	for m in ledger.marks:
		if m>ms:seek(int(m),false);return
	seek(int(ledger.marks[0]),false)

func volume(v:float)->void:
	player.volume_db=linear_to_db(maxf(.00001,v))
	ledger.volume=v

func load_mix()->void:
	var resume:=player.playing
	player.stop()
	var path:String="res://assets/ap2/"+rec.asset+("_clear" if clear else "")+".ogg"
	player.stream=load(path) if ResourceLoader.exists(path) else null
	play.disabled=not player.stream
	if player.stream and resume:seek(ms,true)
	if not player.stream:transcript(true)

func card(role:String)->void:
	if role=="" or cards.has(role):return
	var id:String=Faces.ROLES.get(role,"")
	if not ledger.order.has(role):ledger.order.append(role)
	var frame:=P.panel(PAPER,PAPER,5,2)
	cards[role]=frame
	portraits.add_child(frame)
	var col:=VBoxContainer.new()
	frame.add_child(col)
	var image:=TextureRect.new()
	image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	image.custom_minimum_size=Vector2(137,160)
	image.texture=Faces.portrait(id)
	col.add_child(image)
	Faces.stamp(image,id)
	var tag:=caption(col,Tape.role_name(role),21,INK)
	tag.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var bar:=ProgressBar.new()
	bar.show_percentage=false
	bar.custom_minimum_size.y=6
	bar.add_theme_stylebox_override("background",style(Color("#726e5e"),Color("#726e5e"),0))
	bar.add_theme_stylebox_override("fill",style(Color("#b65a1d"),GOLD,0))
	col.add_child(bar)
	levels[role]=bar
	var speak:=caption(col,"",15,INK,"type")
	speak.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	speak.custom_minimum_size.y=22
	speakers[role]=speak

func wave()->void:
	var size_px:=timeline.size
	var x:=ms*size_px.x/length_ms
	var shape:Array=track.wave
	for i in shape.size():
		var xx:float=size_px.x*i/shape.size()
		var y:float=clampf(float(shape[i])*.004,.02,.46)*size_px.y
		timeline.draw_line(Vector2(xx,size_px.y*.5-y),Vector2(xx,size_px.y*.5+y),GOLD if xx<=x else Color("#587667"),maxf(1.,size_px.x/shape.size()-.8))
	for m in ledger.marks:
		timeline.draw_circle(Vector2(size_px.x*float(m)/length_ms,3),3,GOLD)
	timeline.draw_line(Vector2(x,0),Vector2(x,size_px.y),PAPER,2)

func scrub(e:InputEvent)->void:
	if (e is InputEventMouseButton and e.pressed and e.button_index==1) or (e is InputEventMouseMotion and e.button_mask&1):
		seek(roundi(length_ms*e.position.x/timeline.size.x),player.playing)

func step(dir:int)->void:
	var i:=clampi(int(ledger.selected)+dir,0,track.cues.size()-1)
	choose(i)

func choose(i:int)->void:
	if i<0 or i>=track.cues.size():return
	var line:Array=track.cues[i]
	if manual and shown.has(i) and shown[i].is_visible_in_tree():ledger.seen[line[5]]=true
	ledger.selected=i
	following=false
	follow_button.text="Follow playback"
	seek(line[0],false)
	if shown.has(i):_scroll_to(i)

func loop()->void:
	if ledger.a<0:
		ledger.a=ms
		abc.text="Set B"
	elif ledger.b<0 and ms>ledger.a+200:
		ledger.b=ms
		abc.text="Clear"
		looped=true
		seek(ledger.a,true)
	else:
		looped=false
		ledger.a=-1
		ledger.b=-1
		abc.text="A–B"

func _scroll_to(i:int)->void:
	pending_follow+=1
	var token:=pending_follow
	await get_tree().process_frame
	if not is_inside_tree() or token!=pending_follow:return
	await get_tree().process_frame
	if not is_inside_tree() or token!=pending_follow or not shown.has(i):return
	scroll.ensure_control_visible(shown[i])

func _scroll_intent(e:InputEvent)->void:
	if e is InputEventMouseButton and e.pressed:
		following=false
		follow_button.text="Follow playback"

func transcript(force_full:=false)->void:
	manual=force_full or (not manual and following)
	following=not manual
	band.visible=not manual
	if manual:player.stop()
	follow_button.text="Follow playback" if manual else "Transcript"
	refresh(true)

func replay()->void:
	if ledger.selected<0:return
	var line:Array=track.cues[int(ledger.selected)]
	seek(maxi(0,line[0]-650),true)
	end_at=mini(length_ms,line[1]+480)

func toggle()->void:
	if player.playing:
		player.stop()
		refresh(true)
	else:
		if manual:transcript()
		seek(0 if ms>=length_ms else ms,true)

func seek(to:int,resume:bool)->void:
	player.stop()
	end_at=-1
	ms=clampi(to,0,length_ms)
	started=ms
	if resume and player.stream and ms<length_ms:player.play(ms*.001)
	refresh(true)

func _ended()->void:
	if looped:seek(ledger.a,true)
	else:
		Tape.cover(ledger,ms,length_ms)
		ms=length_ms
		refresh(true)

func _process(_delta:float)->void:
	if not player.playing:return
	var dest:=clampi(roundi((player.get_playback_position()+(AudioServer.get_time_since_last_mix()-AudioServer.get_output_latency())*player.pitch_scale)*1000),started,length_ms)
	if dest<=ms:return
	if looped and dest>=ledger.b:
		Tape.cover(ledger,ms,ledger.b)
		seek(ledger.a,true)
		return
	if end_at>=0 and dest>=end_at:
		Tape.cover(ledger,ms,end_at)
		seek(end_at,false)
		return
	Tape.cover(ledger,ms,dest)
	ms=dest
	refresh()

func save_note(s:String)->void:
	if ledger.selected<0:return
	ledger.get_or_add("notes",{})[track.cues[int(ledger.selected)][5]]=s

func quote()->void:
	if ledger.selected<0:return
	var i:=int(ledger.selected)
	if Tape.cite(file,eid,i,not ledger.cites.has(track.cues[i][5])):refresh(true)

func refresh(force:=false)->void:
	ledger.ms=ms
	position_label.text=Tape.timecode(ms)
	clock.text="Clock B   "+Tape.clock(rec.wall_ms+ms) if rec.wall_ms>=0 else "Time unknown"
	timeline.queue_redraw()
	var active:=[]
	var speaking:={}
	for i in track.cues.size():
		var line:Array=track.cues[i]
		var role:String=line[2]
		if manual or (line[0]<=ms and (not following or line[1]>=ms-9300)) or (not following and Tape.available(ledger,line)):
			if not shown.has(i):
				var bt:=action(lines,"",choose.bind(i))
				bt.alignment=HORIZONTAL_ALIGNMENT_LEFT
				bt.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
				bt.add_theme_font_size_override("font_size",P.sz(24))
				bt.gui_input.connect(_scroll_intent)
				bt.text=Tape.timecode(line[0])+"    "+Tape.role_name(role)+"\n"+line[3]
				shown[i]=bt
				var before:int=shown.keys().filter(func(j):return j<i).size()
				lines.move_child(bt,before)
			var words:String=line[3]
			if not manual and not Tape.available(ledger,line):
				if rec.asset=="intercom" and i==7 and ms<16715:words=words.get_slice(" Use",0)
				elif ms<line[6]:words="…"
			var label:String=Tape.timecode(line[0])+"    "+Tape.role_name(role)+"\n"+words
			if shown[i].text!=label:shown[i].text=label
			shown[i].show()
		elif shown.has(i):shown[i].hide()
		if line[0]<=ms and ms<line[1]:active.append(i)
		if player.playing and role!="" and line[6]<=ms and ms<line[7] and not (rec.asset=="intercom" and i==7 and ms>=16170 and ms<16715):
			card(role)
			speaking[role]=true
			var env:Array=line[4]
			if not env.is_empty():levels[role].value=env[clampi((ms-line[0])/40,0,env.size()-1)]
	var can_quote:bool=ledger.selected>=0 and Tape.available(ledger,track.cues[int(ledger.selected)])
	if not force and active==previous and live_before==speaking and permitted==can_quote:return
	live_before=speaking
	permitted=can_quote
	previous=active
	if following and not active.is_empty() and not note.has_focus():
		ledger.selected=active.back()
		_scroll_to(active.back())
	for role in cards:
		var live:=speaking.has(role)
		speakers[role].text="• SPEAKING" if live else " "
		var border:StyleBoxFlat=cards[role].get_theme_stylebox("panel")
		border.border_color=GOLD if live else Color("#766f5c")
		if not live:levels[role].value=0
		elif cards.size()>3:band.call_deferred("ensure_control_visible",cards[role])
	for i in shown:
		var on:bool=i in active and player.playing
		var sel:bool=i==ledger.selected
		shown[i].add_theme_stylebox_override("normal",style(Color("#233b32") if on or sel else INK,GOLD if sel else INK))
		shown[i].add_theme_color_override("font_color",GOLD if on else PAPER)
	play.text="Pause" if player.playing else "Play"
	status.text="PLAYING" if player.playing else ("Paused" if player.stream else "Transcript only")
	cite.disabled=true
	note.editable=ledger.selected>=0 and file.result.is_empty()
	if ledger.selected>=0:
		var picked:Array=track.cues[int(ledger.selected)]
		cite.text="Remove citation" if ledger.cites.has(picked[5]) else ("Cite sound" if picked[2]=="" else "Cite selected line")
		cite.disabled=not Tape.available(ledger,picked) or not file.result.is_empty()
		if not note.has_focus():note.text=ledger.get("notes",{}).get(picked[5],"")

func shutdown()->void:
	player.stop()
	file.changed.emit()
