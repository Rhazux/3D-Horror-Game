extends RefCounted
## Working copies only. Never write into a source document, the lab or the report.
const Photos:=preload("res://scripts/cases/field_photo.gd")
const LEVELS:={"Stage":5,"Samples":6,"Orientation":7,"Routes":8,"Contact sheet":9,"Versions":10,"Light table":15,"Sequence":20,"Template":25}
const GUIDES:={
	"Stage":"Choose a processed fingerprint and a reference you already hold. Turn each card, or rotate both together with a fitted stage. The laboratory retains the original marks.",
	"Samples":"Keep the original sample numbers, a photograph and your note together.",
	"Orientation":"Use the recorded field location and your own angle notes. The angle describes your working view, not a physical measurement.",
	"Routes":"Add two possible journeys. Dashed lines are your hypothesis, not a route established by the file.",
	"Contact sheet":"Choose pictures in order and add your own captions. Open a frame to inspect the original.",
	"Versions":"Build two alternative chains. Move a source, undo the move or open the original.",
	"Light table":"Align your own photographs. Return to the original for its complete wording.",
	"Sequence":"Step through your account in order. A caption or time here is a working claim only.",
	"Template":"Save an empty method for another investigation. Only the kinds of steps are carried over."
}
static func add(desk)->void:
	var level:=Career.level_number(int(desk._career.get("xp",0)))
	var box:VBoxContainer=desk._right
	var next:int=level+1
	box.add_child(desk._para("Level %d    ·    Next   /   %s"%[level,Career.milestone(next)],20,desk.INK_BLUE))
	if level>=2:box.add_child(desk._para("Flashlight   /   R side light   ·   [ and ] adjust   ·   T set stop   ·   Y recall if fitted",18,desk.INK_SOFT))
	if level>=3:box.add_child(desk._para("Camera   /   G trace   ·   H second frame if fitted",18,desk.INK_SOFT))
	if level<5:return
	var row:=HFlowContainer.new()
	box.add_child(row)
	for id:String in LEVELS:
		if level>=LEVELS[id]:_button(desk,row,id,show.bind(desk,id))

static func _button(desk,parent:Control,caption:String,fn:Callable)->Button:
	var button:Button=desk._ink_button(caption,18)
	button.pressed.connect(fn)
	parent.add_child(button)
	return button

static func _row(parent:Control)->HFlowContainer:
	var row:=HFlowContainer.new()
	parent.add_child(row)
	return row

static func _choice(desk,parent:Control,rows:Array,state:Dictionary,key:String,label:String,reload:Callable)->void:
	var menu:=OptionButton.new()
	menu.theme=desk._paper_theme()
	menu.fit_to_longest_item=false
	menu.custom_minimum_size.y=42
	menu.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	parent.add_child(menu)
	menu.add_item(label)
	for i in rows.size():
		menu.add_item(str(rows[i].name).left(54))
		if rows[i].id==state.get(key,""):menu.select(i+1)
	menu.item_selected.connect(func(i):
		if i<1:state.erase(key)
		else:state[key]=rows[i-1].id
		desk.edited.emit()
		reload.call())

static func _note(desk,parent:Control,state:Dictionary,key:String,hint:String)->void:
	var note:=LineEdit.new()
	note.theme=desk._paper_theme()
	note.placeholder_text=hint
	note.max_length=240
	note.text=state.get(key,"")
	note.custom_minimum_size.y=40
	parent.add_child(note)
	note.text_changed.connect(func(value):state[key]=value;desk.edited.emit())

static func _num(desk,parent:Control,state:Dictionary,key:String,caption:String,low:float,high:float,step:float,initial:float,fn:Callable)->void:
	var slider:=SpinBox.new()
	slider.theme=desk._paper_theme()
	slider.prefix=caption
	slider.min_value=low
	slider.max_value=high
	slider.step=step
	slider.value=state.get(key,initial)
	slider.custom_minimum_size.x=152
	parent.add_child(slider)
	slider.value_changed.connect(func(v):state[key]=v;fn.call();desk.edited.emit())

static func _pictures(f)->Array:
	var list:=[]
	for i in f.field_photos.size():
		var shot:Dictionary=f.field_photos[i]
		list.append({"id":"@"+shot.file,"name":"%02d   /   %s"%[i+1,shot.room],"frame":shot,"index":i})
	return list

static func _records(f,mode:String)->Array:
	var list:=[]
	for e:Dictionary in f.display_evidence():
		if mode=="Samples" and e.kind not in ["sample","print"]:continue
		if mode=="Stage" and (e.kind!="print" or not f.processed.get(e.id,false)):continue
		if mode=="Orientation" and e.kind not in ["trait","sample","print","photo"]:continue
		var place:String=e.get("field_location",f.room_name(e.get("room","")))
		list.append({"id":e.id,"name":str(e.title),"place":place,"marks":"   /   ".join(e.get("marks",[])) if f.processed.get(e.id,false) else ""})
	return list

static func _find(list:Array,key:String)->Dictionary:
	for entry in list:
		if entry.id==key:return entry
	return {}

static func _show_original(desk,entry:Dictionary)->void:
	if entry.has("frame"):desk._photo_sheet(entry.index)
	elif desk.f.has(entry.id):desk._read_source(entry.id)

static func _photo(parent:Control,shot:Dictionary,height:float)->TextureRect:
	var frame:=TextureRect.new()
	frame.texture=Photos.texture(shot)
	frame.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	frame.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	frame.custom_minimum_size.y=height
	frame.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(frame)
	return frame

static func show(desk,mode:String)->void:
	if not mode in LEVELS or Career.level_number(int(desk._career.xp))<LEVELS[mode]:return
	var f=desk.f
	var left:VBoxContainer=desk._left
	var right:VBoxContainer=desk._right
	desk._clear(left)
	desk._clear(right)
	var w:Dictionary=f.inquiry.get_or_add("work",{})
	var state:Dictionary=w.get_or_add(mode,{})
	var again:=show.bind(desk,mode)
	left.add_child(desk._heading(mode,36))
	left.add_child(desk._para(GUIDES[mode],21,desk.INK_BLUE))
	_button(desk,left,"‹   Field tools",desk._redraw)
	right.add_child(desk._heading("Working copy",31))
	if mode=="Template":
		_template(desk,left,right,again)
		return
	var pics:=_pictures(f)
	var records:=_records(f,mode)
	if mode in ["Stage","Orientation","Samples","Light table"]:
		var left_list:=pics if mode=="Light table" else records
		var right_list:=left_list
		if mode=="Stage":
			right_list=[]
			var refs:Dictionary=f.references("otisk")
			for key in refs:
				var person:String=f.c.victim.name if key=="victim" else f.person(key).get("name",key)
				right_list.append({"id":key,"name":person,"marks":"   /   ".join(refs[key]),"place":"Reference"})
		_choice(desk,left,left_list,state,"first","First source",again)
		_choice(desk,left,right_list,state,"second","Reference card" if mode=="Stage" else "Second source",again)
		var a:=_find(left_list,state.get("first",""))
		var b:=_find(right_list,state.get("second",""))
		if mode=="Samples":
			_choice(desk,left,pics,state,"photo","Location photograph",again)
			if Career.fitted(desk._career,"rack"):_choice(desk,left,records,state,"third","Third sample",again)
		_note(desk,left,state,"note","My observation")
		if a.is_empty() or b.is_empty() or a.id==b.id:
			right.add_child(desk._para("Choose two different sources from this file. If the list is empty, collect the material first.",22,desk.RED))
			return
		if mode=="Light table":
			_light(desk,state,left,right,a,b)
			return
		_cards(desk,mode,state,left,right,[a,b,_find(records,state.get("third",""))])
		if mode=="Samples":
			var photo:=_find(pics,state.get("photo",""))
			if not photo.is_empty():_photo(right,photo.frame,188)
		return
	var entries:=pics if mode=="Contact sheet" else records+pics
	_sequence(desk,mode,state,left,right,entries,again)

static func _light(desk,state:Dictionary,left:Control,right:Control,a:Dictionary,b:Dictionary)->void:
	var compatible:=Photos.compatible(a.frame,b.frame)
	var holder:=Control.new()
	holder.custom_minimum_size.y=300
	holder.clip_contents=true
	right.add_child(holder)
	var first:=_photo(holder,a.frame,0)
	var second:=_photo(holder,b.frame,0)
	first.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	second.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if not compatible:
		first.anchor_right=.5
		second.anchor_left=.5
		right.add_child(desk._para("Different or unknown geometry. Compare side by side.",19,desk.RED))
	else:
		var store:=state if Career.fitted(desk._career,"glass") else {}
		var redraw:=func():
			second.position=Vector2(store.get("x",0),store.get("y",0))
			second.modulate.a=store.get("opacity",.5)
		var row:=_row(left)
		_num(desk,row,store,"x","X",-320,320,1,0,redraw)
		_num(desk,row,store,"y","Y",-240,240,1,0,redraw)
		_num(desk,row,store,"opacity","Blend",0,1,.05,.5,redraw)
		redraw.call()
	for entry in [a,b]:
		_button(desk,right,entry.name,_show_original.bind(desk,entry))
		_note(desk,right,state,"transcript"+entry.id,"My transcription")

static func _cards(desk,mode:String,state:Dictionary,left:Control,right:Control,cards:Array)->void:
	var labels:=[]
	for item:Dictionary in cards:
		if item.is_empty():continue
		if mode=="Samples" and labels.size()==2 and not Career.fitted(desk._career,"rack"):break
		if desk.f.has(item.id):_button(desk,right,item.name,_show_original.bind(desk,item))
		else:right.add_child(desk._para(item.name,22,desk.INK_BLUE))
		var frame:=Control.new()
		frame.clip_contents=true
		frame.custom_minimum_size.y=115
		right.add_child(frame)
		var text:Label=desk._para(item.place+"\n"+item.marks,20,desk.INK)
		text.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		text.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		frame.add_child(text)
		text.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		labels.append(text)
	if mode=="Samples":return
	var sync:=Career.fitted(desk._career,"stage" if mode=="Stage" else "fold")
	var update:=func():
		for i in labels.size():
			var label:Label=labels[i]
			label.pivot_offset=label.size*Vector2(state.get("pivot",.5),.5)
			label.rotation_degrees=state.get(str(i),0)+state.get("both",0)
			label.scale=Vector2.ONE*state.get("zoom",1.)
	var row:=_row(left)
	for i in 2:_num(desk,row,state,str(i),"AB"[i]+" °",-180,180,5,0,update)
	_num(desk,row,state,"zoom","Zoom",.5,2,.1,1,update)
	if sync:
		_num(desk,row,state,"both","Both °",-180,180,5,0,update)
		_num(desk,row,state,"pivot","Pivot",0,1,.1,.5,update)
	for label in labels:label.resized.connect(update)
	update.call_deferred()

static func _sequence(desk,mode:String,state:Dictionary,left:Control,right:Control,entries:Array,again:Callable)->void:
	var key:String=state.get("version","A")
	var chain:Array=state.get_or_add(key,[])
	if mode in ["Routes","Versions"]:
		var row:=_row(left)
		for letter in ["A","B"]:
			_button(desk,row,mode+"   "+letter,func():state.version=letter;again.call())
	var plan
	if mode=="Routes" and is_instance_valid(desk.field_level) and is_instance_valid(desk.field_actor):
		plan=preload("res://scripts/cases/field_plan.gd").new()
		plan.survey(desk.field_level,desk.field_actor)
		plan.working_routes=[state.get("A",[]),state.get("B",[])]
		right.add_child(plan)
		var rooms:=[]
		for n in plan.names.size():rooms.append({"id":plan.names[n],"name":plan.names[n]})
		_choice(desk,left,rooms,state,"room","Choose a location",again)
	_choice(desk,left,entries,state,"source","Choose a record or photo",again)
	_note(desk,left,state,"caption","My caption or time")
	var edit:=_row(left)
	var current:=_find(entries,state.get("source",""))
	var submit:=_button(desk,edit,"Add to "+key,func():
		state.undo=[state.get("A",[]).duplicate(true),state.get("B",[]).duplicate(true)]
		chain.append({"source":current.id,"caption":state.get("caption",""),"room":state.get("room","")})
		state.caption=""
		state.cursor=chain.size()-1
		desk.edited.emit()
		again.call())
	submit.disabled=current.is_empty() or (mode=="Routes" and not state.has("room"))
	_button(desk,edit,"Undo",func():
		if state.has("undo"):
			state.A=state.undo[0]
			state.B=state.undo[1]
			state.erase("undo")
			desk.edited.emit()
			again.call()).disabled=not state.has("undo")
	if chain.is_empty():return
	var cursor:=clampi(int(state.get("cursor",0)),0,chain.size()-1)
	for i in chain.size():
		var link:Dictionary=chain[i]
		var item:=_find(entries,link.source)
		if item.is_empty():continue
		var label:="%02d   /   %s   ·   %s"%[i+1,link.room if mode=="Routes" else item.name,link.caption]
		_button(desk,left,label,func():state.cursor=i;again.call())
	var focus:=_find(entries,chain[cursor].source)
	if focus.is_empty():return
	right.add_child(desk._para("%02d / %02d   ·   %s"%[cursor+1,chain.size(),chain[cursor].caption],22,desk.INK_BLUE))
	if focus.has("frame"):_photo(right,focus.frame,182)
	else:right.add_child(desk._para(desk.f.display_ev(focus.id).get("front",""),19,desk.INK))
	_button(desk,right,focus.name,_show_original.bind(desk,focus))
	var edit_row:=_row(right)
	if mode!="Routes" or Career.fitted(desk._career,"reel"):
		for step in [-1,1]:
			_button(desk,edit_row,"Previous" if step<0 else "Next",func():state.cursor=posmod(cursor+step,chain.size());again.call())
	if mode=="Versions":
		_button(desk,edit_row,"Move to other version",func():
			state.undo=[state.get("A",[]).duplicate(true),state.get("B",[]).duplicate(true)]
			state.get_or_add("B" if key=="A" else "A",[]).append(chain.pop_at(cursor))
			desk.edited.emit()
			again.call())
	_button(desk,edit_row,"Remove",func():
		state.undo=[state.get("A",[]).duplicate(true),state.get("B",[]).duplicate(true)]
		chain.remove_at(cursor)
		desk.edited.emit()
		again.call())

static func _template(desk,left:Control,right:Control,again:Callable)->void:
	var p:=Career.load_profile()
	var steps:Array=p.get("method_steps",[]).duplicate()
	for step in ["Collect a source","Compare clocks","Check an independent record","Test the opposite conclusion"]:
		_button(desk,left,step,func():
			if steps.size()>=16:return
			steps.append(step)
			p.method_steps=steps
			if Career.save_profile(p):again.call())
	for i in steps.size():right.add_child(desk._para("%d    %s"%[i+1,steps[i]],21,desk.INK))
	_button(desk,right,"Remove last step",func():
		steps.pop_back()
		p.method_steps=steps
		if Career.save_profile(p):again.call()).disabled=steps.is_empty()
