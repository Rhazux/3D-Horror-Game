extends Control
## Free, optional records-room investigations. No calls to the active save or grading.
const P:=preload("res://scripts/cases/case_paper_ui.gd")
const SITES:=["prijem","provoz","zasobovani","hudba"]
const NAMES:=["St. Anne’s Hospital","Greywick Picture House","North Quay","Blackthorn Chapel"]
const POST:={
	"prijem":["Ward receipt","The porter's clock read 22:12. He set it back four minutes after the radio signal. Both brass seals were intact. Film in the blue envelope. Accounts in the brown."],
	"provoz":["Projection receipt","Our wall clock read 22:29 when we signed. It ran six minutes fast. A torn brown sleeve was replaced here. The film was still in blue when I shut the bag."],
	"zasobovani":["Counter duplicate","22:26 on the sorting clock, checked against the radio. Blue and brown were opened here to dry. Our outgoing carbon copy says film in brown, accounts in blue."],
	"hudba":["Vestry delivery","The bells marked half past ten. Our receipt gives 22:28 because the vestry clock loses two minutes. Both sealed. We received the accounts in blue."]
}
# Title, letter, contemporary record, operation, two observations, two alternatives, outcome & memento.
const NOTES:={
	"prijem.1":["The empty slot","My mother waited for her envelope until visiting hours ended. Could you check the drawer they emptied?","Ward plan, 1982   /   North bank, third from the left. Drawers were numbered 11 to 15 from the window.","Slide the plan",["Old bank   /   Window   11   12   [13]   14   15","Refit   /   Window   25   24   [23]   22   21. A crescent of gum is still on the third brass pull."],["Look in drawer 13","Look in drawer 23"],1,"The porter found the envelope behind the new number. Inside was a child's drawing, folded to the width of a key.","A folded drawing"],
	"prijem.2":["The broken round","My father was docked an hour for leaving the night ward. A second sheet was pinned under his time card.","Service register   /   East stair key out at 01:14. Return entered under Stores at 01:27, on a fresh line.","Lift the carbon",["Top copy   /   Ward column blank from 01:14 to 02:00.","Carbon copy   /   01:27 is embossed one column to the left, above the ward heading. Stores was closed."],["A shifted entry","A missed round"],0,"Payroll corrected the record. His daughter wanted the carbon, not the money.","A blue carbon slip"],
	"provoz.1":["The last row","He always said he saw the last frame from the booth. I thought the shutter was down.","Ticket stub   /   Aisle on the left. The booth shutter is latched. On the back of the print, the last frame has a white nick at the upper left.","Swap seating plans",["Early plan   /   Aisle left. Side pane faces the screen. A reflected frame has a white nick at the upper right.","Later plan   /   Aisle right. A cabinet covers the side pane. The central shutter is still down."],["Through the closed shutter","From the side pane, before the refit"],1,"It was possible to see the last frame in the side pane. That alone cannot put him in the booth. His daughter kept the programme.","A strip of film"],
	"provoz.2":["Seven silent seconds","The family reel ends with seven seconds of silence. Did they cut away the last goodbye?","Picture log   /   02:11 hand raised. 02:18 fade to black. The image counter advances without a break.","Wind the sound track",["02:10   /   Voices. 02:11   /   A click, then silence. 02:18   /   Leader.","Sound splice   /   Clear replacement stock runs from 02:11 to 02:18. The picture strip has no join."],["Only the sound was replaced","The picture was cut short"],0,"The wave survived. A granddaughter recognised the ring and asked for a still.","A contact print"],
	"zasobovani.1":["A letter without a number","My sister sent a letter to the quay years ago. A second label covers the street number.","Old directory   /   Dock Lane 8 used the square slot. Dock Lane 18 used the narrow slot with one clipped corner.","Lift the routing label",["Surface   /   Only the final 8 shows. The blue strip reads RETURN.","Under the strip   /   The impression turns diagonally across the upper corner. The same cut is in the divider."],["Dock Lane 18","Dock Lane 8"],0,"The forwarding card led to the flat over the bakery. The sisters recognised their childhood handwriting.","A clipped address card"],
	"zasobovani.2":["The second seal","The insurer says a watch came back twice. Was there a second handover?","Returns book   /   06:20, seal 31, 214 g. 14:40, seal 74, 46 g. Both slips carry the same serial.","Turn over the weigh slip",["Packing room   /   The empty carton with its insert weighs 46 g.","Repair bench   /   The watch weighed 168 g before dispatch. The insert bears a mark where the clasp rested."],["Both shifts received the watch","Only the early shift received it"],1,"A clerk could finally sign off the empty carton. The watch went back to the repair bench.","A brass seal"],
	"hudba.1":["A name in the binding","We have been reading two names every anniversary. The binder thought one might be a repetition.","Dedication book   /   M. Hart, leaf 7 verso. M. Hart, leaf 8 recto. Both lines stop at a tear.","Unfold the guard",["New stitching   /   Two facing pages with a narrow strip at the spine.","Old signature   /   A single 7 crosses the fold. The second line is a backwards ink transfer of the first."],["A single dedication","Two separate dedications"],0,"The choir kept the silence twice as long that year. One name was read.","A linen book guard"],
	"hudba.2":["The gallery bell","Someone left a letter in a score. It mentions the rehearsal when the little bell sounded between two verses.","Choir diary   /   Tuesday, one continuous take. Friday, a bell during the rest before verse two.","Advance the rehearsal transcript",["00:06   /   First verse ends. 00:07   /   A breath, then a short bell.","00:11   /   The second verse begins after four beats of silence."],["Tuesday","Friday"],1,"Friday's score carried the organist's forwarding address. The letter reached him in time for the winter service.","A ribbon from the score"]
}
var archive:Array=[]
var cards:Array=[]
var notes:Dictionary={}
var letters:Array=[]
var wallet:Dictionary
var stack:VBoxContainer
var current:=0
var reverse:=false
var opened:=false
var route:=false
var problem:=""
var refresh_wall:Callable

static func catalogue(p:Dictionary,files:Array)->Dictionary:
	var list:=[]
	var counts:={}
	var issued:=[]
	var episodes:={}
	var seen:={}
	for j in range(files.size()-1,-1,-1):
		var entry:Dictionary=files[j]
		var code:=Career._code(entry.get("code",""))
		var seal:Dictionary=p.get("closures",{}).get(code,{})
		if seal.is_empty() or seal.get("run_id","")!=entry.get("run_id","") or seen.has(code):continue
		if entry.get("status","")!="uzavřený" or entry.get("run_id","")=="":continue
		seen[code]=true
		var place:String=entry.get("board",{}).get("site","")
		if place not in SITES:continue
		if place not in issued:issued.append(place)
		counts[place]=int(counts.get(place,0))+1
		var id:="%s.%d"%[place,counts[place]]
		if id in NOTES:episodes[id]=entry.run_id
		list.push_front({"file":entry,"id":id if id in NOTES else "","site":place})
	return {"cards":list,"letters":issued,"notes":episodes}

func start(files:Array,update:Callable,run:String)->void:
	archive=files
	refresh_wall=update
	wallet=Career.load_profile()
	var shelf:=catalogue(wallet,archive)
	cards=shelf.cards
	letters=shelf.letters
	notes=shelf.notes
	for i in cards.size():
		if cards[i].file.run_id==run:current=i
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_STOP
	var dim:=ColorRect.new()
	dim.color=Color("#081811cd")
	add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var page:=P.panel(P.PAPER,P.INK,26)
	add_child(page)
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	page.anchor_left=.15
	page.anchor_right=.85
	page.anchor_top=.07
	page.anchor_bottom=.93
	page.offset_left=0.
	page.offset_right=0.
	page.offset_top=0.
	page.offset_bottom=0.
	var scroll:=ScrollContainer.new()
	page.add_child(scroll)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus=true
	stack=VBoxContainer.new()
	stack.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	stack.add_theme_constant_override("separation",13)
	scroll.add_child(stack)
	render()

func _row()->HFlowContainer:
	var row:=HFlowContainer.new()
	row.add_theme_constant_override("h_separation",14)
	stack.add_child(row)
	return row

func _btn(row:Control,text:String,fn:Callable,held:=false)->Button:
	var button:=P.button(text,21,held)
	button.pressed.connect(fn)
	row.add_child(button)
	return button

func _say(text:String,color:=P.INK,size:=25,font:="body")->void:
	stack.add_child(P.lbl(text,size,color,font,true))

func _file(delta:int)->void:
	current=posmod(current+delta,cards.size())
	opened=false
	reverse=false
	problem=""
	render()

func _save(id:String,state:Dictionary)->bool:
	var p:=Career.load_profile()
	if p.account_revision!=wallet.account_revision:
		wallet=p
		problem="The archive changed. Please check the card again."
		render()
		return false
	if id!="night" and (not notes.has(id) or notes[id]!=state.get("run")):return false
	p.get_or_add("letters",{})[id]=state.duplicate(true)
	if not Career.save_profile(p):
		problem="Cannot save the letter. Your original record is safe."
		render()
		return false
	problem=""
	wallet=p
	render()
	if refresh_wall.is_valid():refresh_wall.call()
	return true

var volume:=false
var rehearsal:=-1
var chosen:=-1
var version:="A"
var review:=false
var source_open:=false
var exercise:=0
var verdict:=""

func _print_card(entry:Dictionary)->void:
	var key:String=entry.get("run_id","")
	if key.is_empty():return
	var account:String=wallet.get("photo_key","")
	if account.is_empty():return
	var own:Array=[]
	for shot:Dictionary in entry.get("field_photos",[]):
		if shot.get("format")!=1 or shot.get("profile")!=account or shot.get("run")!=key or shot.get("code")!=entry.code:continue
		if preload("res://scripts/cases/scene_manifest.gd").photo_path(shot.get("file","")).is_empty():continue
		own.append(shot)
	if own.is_empty():return
	var selected:String=wallet.get("mounts",{}).get(key,"")
	var options:=OptionButton.new()
	options.add_item("Filed detail")
	options.fit_to_longest_item=false
	options.custom_minimum_size.y=42
	for i in own.size():
		var s:Dictionary=own[i]
		options.add_item("%02d    /    %s    /    %s"%[i+1,s.get("room",""),s.get("captured","")])
		if s.file==selected:options.select(i+1)
	stack.add_child(options)
	options.item_selected.connect(func(i):
		var p:=Career.load_profile()
		if p.account_revision!=wallet.account_revision:
			wallet=p
			problem="The archive changed. Please select your print again."
		else:
			if i==0:p.get_or_add("mounts",{}).erase(key)
			else:p.get_or_add("mounts",{})[key]=own[i-1].file
			if Career.save_profile(p):
				wallet=p
				problem=""
				if refresh_wall.is_valid():refresh_wall.call()
			else:problem="The mount was not saved."
		render())
	if options.selected>0:
		var photo:=preload("res://scripts/cases/field_photo.gd").texture(own[options.selected-1])
		if photo:
			var print_view:=TextureRect.new()
			print_view.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
			print_view.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			print_view.custom_minimum_size.y=196
			print_view.texture=photo
			stack.add_child(print_view)
		else:_say("Print unavailable. The original report is intact.",P.RED)

func _cabinet(file:Dictionary,card:Dictionary)->void:
	var level:=Career.level_number(wallet.xp)
	var saved:Dictionary=file.get("work",{}).get("Versions",{})
	if level>=10 and not saved.is_empty():
		var row:=_row()
		_btn(row,"Versions  ·  A",func():version="A";render(),version=="A")
		_btn(row,"B",func():version="B";render(),version=="B")
		var tray:=HBoxContainer.new()
		tray.add_theme_constant_override("separation",20)
		stack.add_child(tray)
		for side in ["A","B"] if Career.has_part(wallet,"easel") else [version]:
			var column:=VBoxContainer.new()
			column.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			tray.add_child(column)
			var line:=str(side)+"    /    Filed reconstruction"
			for item:Dictionary in saved.get(side,[]):
				var source:String=file.board.get("labels",{}).get(item.source,"Photograph" if item.source.begins_with("@") else "Source on file")
				line+="\n"+source+"   ·   "+item.caption
			var block:=Label.new()
			block.text=line
			block.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			block.add_theme_color_override("font_color",P.INK)
			block.add_theme_font_size_override("font_size",21)
			column.add_child(block)
	if level<30:return
	var nav:=_row()
	_btn(nav,"Bound chronicle",func():volume=not volume;render(),volume)
	if not volume:return
	_say("County archive    /    Volume %02d    /    Leaf %03d"%[1+int((level-30)/5),cards.size()-current],P.RED,24,"title")
	for note in file.get("notes",[]):_say(str(note),P.INK_BLUE,21,"italic")
	for line in file.get("board",{}).get("links",[]):_say(str(line),P.INK,21)
	var story:Dictionary=wallet.get("letters",{}).get(card.id,{})
	if story.get("done",false) and card.id in NOTES:_say(NOTES[card.id][7],P.GREEN)
	_btn(_row(),"Practice a clock correction",func():
		exercise=posmod(exercise+3,11)
		review=true
		verdict=""
		render())
	if review:
		var clock:=12+exercise
		var fast:=2+exercise%5
		_say("Practice only    /    Transfer at 21:%02d. The desk clock ran %d minutes fast."%[clock,fast])
		var choices:=_row()
		for value in [clock+fast,clock-fast] if exercise%2 else [clock-fast,clock+fast]:
			_btn(choices,"21:%02d"%value,func():
				verdict="The desk reading includes the extra minutes. Subtract them to recover the actual time." if value!=clock-fast else "Correct. The transfer happened earlier than the desk reading."
				render())
		if verdict!="":_say(verdict,P.INK_BLUE)

func render()->void:
	for child in stack.get_children():
		stack.remove_child(child)
		child.queue_free()
	var nav:=_row()
	_btn(nav,"Back to wall",queue_free).grab_focus()
	_btn(nav,"Case cards  ·  %d"%cards.size(),func():route=false;render(),not route)
	_btn(nav,"Night Collection  ·  %d/4"%letters.size(),func():route=true;render(),route)
	if problem!="":_say(problem,P.RED)
	stack.add_child(P.rule())
	if route:
		_night()
		return
	if cards.is_empty():
		_say("The other side of the file",P.INK,39,"title")
		_say("Fully support every answer in a case to receive a card and a letter from the building.")
		return
	var card:Dictionary=cards[current]
	var file:Dictionary=card.file
	var row:=_row()
	_btn(row,"‹  Previous",_file.bind(-1)).disabled=cards.size()<2
	_btn(row,"Turn card   ·   %02d / %02d"%[current+1,cards.size()],func():reverse=not reverse;render())
	_btn(row,"Next  ›",_file.bind(1)).disabled=cards.size()<2
	_say("%s    /    %s    /    %s"%[file.code,NAMES[SITES.find(card.site)],str(file.get("date","")).left(10)],P.RED,20,"type")
	_say(file.title,P.INK,34,"title")
	var proof:=PackedStringArray()
	for d:Dictionary in file.result.get("dims",[]):
		for e:Dictionary in d.get("decisive",[]):
			if e.get("status")=="cited" and e.get("title","") not in proof:proof.append(e.title)
	if reverse:
		_say("Filed sources    /    "+"  +  ".join(proof) if not proof.is_empty() else "See the original report in the archive.",P.GREEN)
		_say(file.result.get("decisive_text",""),P.INK,23)
	else:
		_say(proof[0] if not proof.is_empty() else "County Records   ·   Certified copy",P.INK_BLUE,24,"italic")
		_print_card(file)
	_cabinet(file,card)
	if card.id=="":return
	stack.add_child(P.rule())
	if not opened:
		_btn(_row(),"Open envelope   /   "+NOTES[card.id][0],func():opened=true;render(),true)
		return
	var id:String=card.id
	var story:Array=NOTES[id]
	var state:Dictionary=wallet.get("letters",{}).get(id,{"run":file.run_id,"page":0,"seen":0,"answer":-1}).duplicate(true)
	if state.run!=file.run_id:return
	_say(story[0],P.INK,32,"title")
	_say(story[1],P.INK_BLUE,26,"italic")
	_say(story[2])
	var insert:=preload("res://scripts/cases/letter_insert.gd").new()
	stack.add_child(insert)
	insert.setup(id,int(state.page))
	if id=="provoz.1":_say("Reconstruction drawing   /   Slide from the shutter towards the side window.",P.INK_BLUE,19)
	if insert.sound:_btn(_row(),"Play / stop cue reconstruction",insert.play)
	_say(story[4][int(state.page)],P.GREEN)
	var actions:=_row()
	_btn(actions,story[3],_turn.bind(id,state))
	if state.get("done",false):
		_say(story[7],P.INK_BLUE,26,"italic")
		_say("In the cabinet    /    "+story[8],P.RED)
		return
	if state.seen==3:
		for i in 2:_btn(actions,story[5][i],_answer.bind(id,state,i),int(state.answer)==i)
		if int(state.answer)!=-1:_say("That reading leaves one of the two sources unexplained. Check the reverse.",P.RED)
	else:_say("Check both sides of the insert before filing a reply.",P.INK_SOFT,20)

func _turn(id:String,state:Dictionary)->void:
	state.page=1-int(state.page)
	state.seen=int(state.seen)|(1<<int(state.page))
	if _save(id,state):GameState.play_2d("paper",-12.)

func _answer(id:String,state:Dictionary,i:int)->void:
	if state.get("done",false) or state.seen!=3:return
	state.answer=i
	state.done=i==NOTES[id][6]
	if _save(id,state) and state.done:GameState.play_2d("nurse_bell",-16.,.8)

func _night()->void:
	_say("Night Collection",P.INK,38,"title")
	_say("Four buildings shared a courier. Put the receipts in collection order and locate the envelope swap. Correct the clocks first.",P.INK_BLUE)
	var state:Dictionary=wallet.get("letters",{}).get("night",{"order":[],"swap":""}).duplicate(true)
	for site:String in letters:
		_say(POST[site][0]+"    /    "+POST[site][1],P.INK,23)
	if letters.size()!=4:
		_say("The other envelopes will follow as you close cases at different addresses.",P.RED)
		return
	if state.get("done",false):
		_say("The empty envelope",P.GREEN,30,"title")
		_say("The return address was inside the dry sleeve, on a piece of backing paper. The accounts went to the vestry. The film went home in an empty envelope that had waited in our drawer for thirty years.",P.INK_BLUE,26,"italic")
		return
	var row:=_row()
	for site in SITES:
		var step:int=state.order.find(site)
		_btn(row,("%d   "%[step+1] if step>=0 else "")+NAMES[SITES.find(site)],_step.bind(state,site),step>=0)
	_btn(row,"Undo",_step.bind(state,"")).disabled=state.order.is_empty()
	if state.order.size()==4:_say("Where were the sleeves switched?",P.RED)
	if state.swap!="":_say("Recheck each clock against the radio, then follow the colour of the film sleeve.",P.RED)

static func correct(order:Array,swap:String)->bool:
	return order==SITES and swap=="zasobovani"

func _step(state:Dictionary,site:String)->void:
	if state.get("done",false):return
	state.swap=""
	if site=="":
		if state.order.is_empty():return
		state.order.pop_back()
	elif state.order.size()==4:
		state.swap=site
		state.done=correct(state.order,site)
	elif site not in state.order:state.order.append(site)
	else:return
	if _save("night",state) and state.get("done",false):GameState.play_2d("paper",-9.)
