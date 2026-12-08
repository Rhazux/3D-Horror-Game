extends Control
const Files=preload("res://shelved/district_case.gd")
const Store=preload("res://shelved/district_store.gd")
const Terms=preload("res://scripts/cases/case_terms.gd")
const Paper=preload("res://scripts/cases/case_paper_ui.gd")
const OldFile=preload("res://scripts/cases/case_file.gd")
var host
var page:=""
var stack:Array=[]
var pending:=""
var notice:=""
var record_id:=""
var reverse:=false
var kind:="first"
var citations:Array=[]
var offset:=0
var identity:=""
var subject:=""
var filter_text:=""
var only_new:=false
var manual_filter:=""
var manual_data:Dictionary={}
var report_row:=0
var archive_item:Dictionary={}
var showing_archive:=false
var frame_index:=0
var chosen_tool:=""
var opacity:=.55
var register_x:=0.0
var register_y:=0.0
var active_set:=""
var left:VBoxContainer
var right:VBoxContainer
var body:HBoxContainer
var foot:HFlowContainer
var one_side_right:=false
var tape_return:=""
var lscroll:ScrollContainer
var rscroll:ScrollContainer
var scrolls:Dictionary={}
var rendered:=""
var playback:Control
var zoomed:=false
var in_hand:=false
var workbench:Node3D
var ejecting_tape:=false
var held_original:Node3D
var field_bookmark:Dictionary={}
var lifted_prop:Node3D
var practice_back:=false
var practice_close:=false
var original_tilt:=Vector2.ZERO

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_STOP
	manual_data=JSON.parse_string(FileAccess.get_file_as_string("res://shelved/manual.json"))

func _gui_input(event:InputEvent) -> void:
	if is_instance_valid(held_original) and event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		zoomed=event.button_index==MOUSE_BUTTON_WHEEL_UP
		held_original.adjust_distance(zoomed)
		accept_event()
		return
	if is_instance_valid(held_original) and event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		original_tilt=(original_tilt+event.relative*.005).clamp(Vector2(-.66,-.48),Vector2(.66,.48))
		held_original.tilt(original_tilt)
		accept_event()
		return
	if event.is_action_pressed("ui_cancel"):accept_event();back()

func open(next:String) -> void:
	stack=[]
	page=next
	host.freeze()
	show()
	draw_page()

func go(next:String) -> void:
	stack.append(page)
	page=next
	draw_page()

func journal_from_tape() -> void:
	var id:=record_id
	playback.close_player()
	tape_return=id
	open("Evidence & Suspects")

func open_field_journal() -> void:
	field_bookmark={"record":record_id,"reverse":reverse,"zoomed":zoomed,"tilt":original_tilt,"stack":stack.duplicate()}
	in_hand=false
	open("Evidence & Suspects")

func back() -> void:
	if page=="Loading":return
	if stack.size()>0:page=stack.pop_back();draw_page();return
	if not tape_return.is_empty():
		record_id=tape_return
		tape_return=""
		page="Tape transport"
		ejecting_tape=false
		show_deck()
		return
	if not field_bookmark.is_empty():
		record_id=field_bookmark.record
		reverse=field_bookmark.reverse
		zoomed=field_bookmark.zoomed
		original_tilt=field_bookmark.tilt
		stack=field_bookmark.stack
		field_bookmark={}
		in_hand=true
		page="Record"
		draw_page()
		return
	if page=="Filed report" and not showing_archive:
		host.office();return
	if page=="Opening file":host.save()
	host.free_look()

func switch_page(next:String) -> void:
	if not host.run.is_empty():host.run.page=next
	page=next
	stack=[]
	draw_page()

func text(col:Container,s:String,size:=22,style:="body") -> Label:
	var l:=Paper.lbl(s,size,Paper.INK,style,true)
	col.add_child(l)
	return l

func button(col:Container,s:String,fn:Callable,active:=false) -> Button:
	var b:=Paper.button(s,18,active)
	b.alignment=HORIZONTAL_ALIGNMENT_LEFT
	b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	col.add_child(b)
	b.pressed.connect(fn)
	return b

func check(col:Container,s:String,value:bool,fn:Callable) -> CheckBox:
	var b:=CheckBox.new()
	b.text=s;b.button_pressed=value;b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	b.add_theme_color_override("font_color",Paper.INK)
	b.add_theme_color_override("font_hover_color",Paper.INK_BLUE)
	b.add_theme_color_override("font_pressed_color",Paper.INK_BLUE)
	b.add_theme_font_override("font",Paper.font("semi"))
	b.add_theme_font_size_override("font_size",Paper.sz(21))
	col.add_child(b);b.toggled.connect(fn)
	return b

func picker(col:Container,options:Array,initial:String,fn:Callable) -> OptionButton:
	var box:=OptionButton.new()
	for opt in options:box.add_item(str(opt))
	box.selected=maxi(options.find(initial),0)
	box.add_theme_font_size_override("font_size",Paper.sz(18))
	box.item_selected.connect(func(i):fn.call(options[i]))
	col.add_child(box);return box

func line(col:Container,placeholder:String,value:String,changed:Callable) -> LineEdit:
	var box:=LineEdit.new()
	box.placeholder_text=placeholder;box.text=value
	box.add_theme_font_size_override("font_size",Paper.sz(19))
	col.add_child(box);box.text_changed.connect(changed)
	return box

func picture(col:Container,path:String,h:float,region:=Rect2()) -> TextureRect:
	if not ResourceLoader.exists(path):return null
	var pic:=TextureRect.new()
	var texture:Texture2D=load(path)
	if region.has_area():
		var atlas:=AtlasTexture.new();atlas.atlas=texture;atlas.region=region;texture=atlas
	pic.texture=texture
	pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.custom_minimum_size.y=h
	col.add_child(pic)
	return pic

func column() -> ScrollContainer:
	var scroll:=ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var col:=VBoxContainer.new()
	col.add_theme_constant_override("separation",9)
	col.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(col);body.add_child(scroll)
	return scroll

func draw_page() -> void:
	if rendered!="" and is_instance_valid(lscroll):scrolls[rendered]=[lscroll.scroll_vertical,rscroll.scroll_vertical]
	for n in get_children():remove_child(n);n.queue_free()
	clear_original()
	if page=="Tape transport":
		draw_transport()
		return
	if page=="Witness position":
		draw_witness_position()
		return
	if in_hand and page=="Record":
		draw_original()
		return
	var shade:=ColorRect.new();shade.color=Color(0.045,.065,.060,.05 if page in ["Planning Board","Reference Desk","Witness position","Collect sample","Equipment Counter","Field kit","Tool"] else .76);shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(shade)
	var margin:=MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["left","right"]:margin.add_theme_constant_override("margin_"+edge,64)
	for edge in ["top","bottom"]:margin.add_theme_constant_override("margin_"+edge,30)
	if page in ["Planning Board","Reference Desk","Collect sample","Equipment Counter","Field kit","Tool"]:margin.anchor_left=.55 if page=="Planning Board" else .5;margin.add_theme_constant_override("margin_left",12);margin.add_theme_constant_override("margin_right",24)
	add_child(margin)
	var sheet:=Paper.panel(Color("#e7e1cd"),Color("#635d4b"),22)
	margin.add_child(sheet)
	var wrap:=VBoxContainer.new();sheet.add_child(wrap)
	var header:=HBoxContainer.new();wrap.add_child(header)
	text(header,page,35,"title")
	if not host.c.is_empty():text(header,Files.addresses()[host.c.site].title,20,"italic")
	wrap.add_child(HSeparator.new())
	body=HBoxContainer.new();body.size_flags_vertical=Control.SIZE_EXPAND_FILL;body.add_theme_constant_override("separation",22);wrap.add_child(body)
	lscroll=column();left=lscroll.get_child(0)
	body.add_child(VSeparator.new())
	rscroll=column();right=rscroll.get_child(0)
	wrap.add_child(HSeparator.new());foot=HFlowContainer.new();wrap.add_child(foot)
	if notice!="":text(right,notice,19,"italic");notice=""
	match page:
		"Planning Board":board()
		"Replace active file":
			text(left,"The current investigation will be filed as unfinished. You can resume that exact attempt from the archive.")
			button(right,"File the active attempt and depart",func():host.depart(pending))
		"Collect sample":
			make_workbench().sample(record_id)
			var item:Dictionary=host.c.records[record_id]
			text(left,item.title,25,"title")
			text(left,"Collection site · "+str(host.c.rooms[item.room]))
			text(right,"Prepare the issued envelope and confirm the source on the label.")
			button(right,"Seal and file sample",func():
				if record_id not in host.run.found:
					host.file_record(record_id)
					GameState.play_2d("sample_seal",-16)
				in_hand=true;reverse=false;zoomed=false;open("Record"))

		"Workstation":
			var entry:Array=host.c.episode
			var step:int=host.run.get("work_step",0)
			text(left,entry[3],27,"title")
			text(left,entry[7],20)
			if step==2:
				text(right,entry[6],21,"type")
				button(right,"Finish inspection",host.supply.advance)
				button(right,"Repeat operation",host.supply.operate)
			else:button(right,entry[4+step],host.supply.advance)
		"Opening file":
			if host.c.version==3:
				text(left,"Incident  "+host.c.episode[0]+"   /   Filed  "+host.c.episode[1],17,"type")
				text(right,host.c.episode[7],19,"italic")
			text(left,host.c.story.title,30,"title");text(left,"Deceased · "+str(host.c.story.victim))
			text(left,host.c.story.opening);text(right,"Who was in the building? Start with the signed attendance roll at the entrance.")
			button(right,"Take the file",back)
		"Field Manual":manual()
		"Reference Desk":practice()
		"Equipment Counter","Field kit":equipment()
		"Tool":tool()
		"Case Archive":archive()
		"Filed report":result()
		"Evidence & Suspects":findings()
		"Compare sources":compare()
		"Person":person()
		"Collected":collected()
		"Notebook":
			text(left,"Field notes",26,"title")
			var memo:=TextEdit.new()
			memo.custom_minimum_size.y=160
			memo.wrap_mode=TextEdit.LINE_WRAPPING_BOUNDARY
			memo.text=host.run.notes.get("_notebook","")
			left.add_child(memo)
			memo.text_changed.connect(func():host.run.notes["_notebook"]=memo.text;host.save())
			text(right,"Notes on originals and people",21,"semi")
			for key:String in host.run.notes:
				if key!="_notebook" and str(host.run.notes[key])!="":
					var label:String=host.c.records[key].title if host.c.records.has(key) else key
					text(right,label,18,"semi")
					text(right,host.run.notes[key],18)
		"Statements":
			text(left,"Filed testimony and recordings",25,"title")
			for id:String in host.run.found:
				if id in ["first","second","transfer","original","alternate"]:
					button(left,host.c.records[id].title,show_record.bind(id))
			text(right,"Select a filed source to read the witness's own account or inspect its recording.")
		"Record","Transcript":document()
		"Timeline":timeline()
		"Final report":report()
		"Leave the address":
			button(left,"Keep investigating",back);button(left,"Edit my final report",func():go("Final report"))
			button(right,"File for later and return to the office",func():host.save();host.office())
			button(right,"Submit report and leave",func():go("Confirm submission"))
		"Confirm submission":
			text(left,"This closes this attempt with exactly the answers and attachments in your draft.")
			button(right,"Submit my report",submit)
		"Office menu":
			button(left,"Return to work",back);button(left,"Settings",func():go("Settings"))
			if host.c.is_empty():button(right,"Planning Board",host.focus_board)
			else:button(right,"Save and return to the office",func():host.save();host.office())
			button(right,"Quit",func():host.save();GameState.quit_game())
		"Settings":
			left.add_child(SettingsPanel.new())
			text(right,"Field controls",22,"semi")
			for action in ["journal","interact","flashlight","planning_board"]:
				button(right,str(action).replace("_"," ").capitalize()+" · "+host.key_name(action),func():host.remapping=action;notice="Press the new key, or Esc to cancel.";draw_page())
		"Loading":
			var place: Dictionary=Files.addresses()[host.c.site]
			text(left,place.title,34,"title")
			picture(right,"res://shelved/art/"+str(place.id)+".jpg",180)
			text(left,"Opening the address…",18)
	if page!="Loading":
		if page in ["Equipment Counter","Field kit"]:
			button(foot,"Back",func():workbench.close_case(back))
		else:button(foot,"Back",back)
		if page in ["Evidence & Suspects","Collected","Final report","Timeline","Statements","Notebook"]:
			for dest in ["Evidence & Suspects","Collected","Timeline","Statements","Notebook","Final report"]:button(foot,dest,switch_page.bind(dest),dest==page)
			button(foot,"Manual",func():go("Field Manual"))
	if get_viewport_rect().size.x<1100 and lscroll.visible and rscroll.visible and page!="Planning Board":
		var swap:=button(header,"Facing page",func():
			one_side_right=not one_side_right
			lscroll.visible=not one_side_right
			rscroll.visible=one_side_right)
		swap.tooltip_text="Turn between the left and right leaf"
		lscroll.visible=not one_side_right
		rscroll.visible=one_side_right
	rendered=page+("/"+record_id if page=="Record" else "/"+subject if page=="Person" else "")
	var pos:Array=scrolls.get(rendered,[0,0]);lscroll.set_deferred("scroll_vertical",pos[0]);rscroll.set_deferred("scroll_vertical",pos[1])
	var first=left.find_next_valid_focus()
	if first and first.is_inside_tree() and visible:first.grab_focus()

func board() -> void:
	var places:=Files.addresses()
	lscroll.hide()
	body.get_child(1).hide()
	for i in places.size():
		if places[i].id not in Files.CURRENT_ADDRESSES:continue
		var marker:=Paper.button(places[i].title,16,host.site==i)
		add_child(marker)
		marker.text=places[i].title
		marker.tooltip_text=places[i].title
		marker.pressed.connect(func():host.site=i;draw_page())
		marker.set_meta("map_address",i)
		marker.size=marker.get_combined_minimum_size().max(Vector2(90,36))
		position_pin.call_deferred(marker,i)
	# Keep keyboard and controller focus on the same address controls as pointer input.
	var place:Dictionary=places[host.site]
	text(right,"Game Mode",19,"semi")
	for key: String in Files.MODES:
		button(right,Files.MODES[key],func():host.mode=key;draw_page(),host.mode==key)
	text(right,"Steady mains supply." if host.mode=="cold" else "One live branch. Choose between passage lights and the work station at the entrance selector.",17,"italic")
	text(right,place.title,27,"title")
	picture(right,"res://shelved/art/"+str(place.id)+".jpg",165)
	text(right,place.history);text(right,"Five working areas · "+", ".join(place.rooms),17,"italic")
	var levels:Array=[]
	for i in 4:levels.append(Terms.difficulty(i)+" · "+str(Files.COUNTS[i])+" people")
	picker(right,levels,levels[host.level],func(s):host.level=levels.find(s);draw_page())
	text(right,["A suggested pair of collected sources is available.","Choose your sources and inspect each finding.","Check origin, custody and time without automatic hints.","Search a full roll of twenty; resolve competing theories independently."][host.level],18)
	text(right,"Issued field kit · "+(", ".join(host.state.packed) if host.state.packed else "No optional tools")+" · "+str(host.state.credits)+" credits",18)
	text(right,"Departure · "+Files.MODES[host.mode]+" · "+str(place.title)+" · "+Terms.difficulty(host.level),17,"semi")
	button(right,"Equipment Counter",func():go("Equipment Counter"))
	if not host.state.attempt.is_empty():button(right,"Resume Investigation",func():host.enter_field(false))
	button(right,"Depart",func():
		var seed_value:=randi_range(0,99998)
		if host.state.last.get(str(host.site),-1)==seed_value%2:seed_value+=1
		host.prepare_code(Files.code_for(host.site,host.level,seed_value,3)))
	button(right,"Case Archive",func():go("Case Archive"))

func align_pins() -> void:
	for pin:Node in get_children():
		if pin.has_meta("map_address"):position_pin(pin,pin.get_meta("map_address"))

func position_pin(marker:Button,index:int) -> void:
	if not is_instance_valid(marker) or not marker.is_inside_tree() or page!="Planning Board":return
	await get_tree().process_frame
	if not is_instance_valid(marker) or not marker.is_inside_tree() or page!="Planning Board":return
	var point:Vector2=host.office_cam.unproject_position(host.world.pin_positions[index])
	marker.global_position=point-marker.size*.5

func manual() -> void:
	var selected:String=host.state.manual
	var box:=line(left,"Search the manual",manual_filter,func(s):manual_filter=s)
	var list:=VBoxContainer.new();left.add_child(list)
	var populate:=func():
		for n in list.get_children():list.remove_child(n);n.queue_free()
		for key:String in manual_data.keys()+["Places"]:
			if manual_filter.is_empty() or (key+" "+str(manual_data.get(key,""))).to_lower().contains(manual_filter.to_lower()):
				button(list,key,func():host.state.manual=key;host.save();draw_page(),key==selected)
	populate.call();box.text_changed.connect(func(_s):populate.call())
	text(right,selected,28,"title")
	if selected=="Places":
		for a in Files.addresses():
			if a.id in Files.CURRENT_ADDRESSES:
				text(right,a.title,23,"semi");text(right,a.history);text(right,", ".join(a.rooms),17,"italic")
	else:text(right,manual_data.get(selected,""))
	if selected in ["Issued field kit","Light frame","Comparison folio"]:
		var art:String={"Issued field kit":"issued_case","Light frame":"light_frame","Comparison folio":"comparison_folio"}[selected]
		picture(right,"res://shelved/art/"+art+".png",165)
	if selected=="Getting Started":text(right,host.key_name("journal")+" · Manual or case journal    "+host.key_name("interact")+" · Examine    "+host.key_name("planning_board")+" · Planning Board")
	if not host.c.is_empty():button(right,"Reopen the opening file",func():go("Opening file"))

func practice() -> void:
	var sample={"title":"Loan counterfoil K-19","source":"Training drawer · practice carbon","front":"19:10   Issued by Mabel King to Hugh Wynn. Brass key K-19. Both signed.","back":"19:35   Received from Hugh Wynn by Lila Moss. K-19 returned on the same evening."}
	held_original=preload("res://shelved/held_original.gd").new()
	host.cam.add_child(held_original)
	held_original.build(sample,practice_back,practice_close)
	host.pose_torch(true)
	button(right,"Turn the sample over",func():practice_back=not practice_back;held_original.turn(practice_back))
	button(right,"Change viewing distance",func():practice_close=not practice_close;held_original.adjust_distance(practice_close))
	line(right,"My practice note",host.state.get("practice_note",""),func(value):host.state.practice_note=value;host.save())
	text(left,"Practice issue slip   /   K-19",25,"title");text(left,"19:10 · Issued by Mabel King to Hugh Wynn. Brass key K-19. Both signed.")
	text(right,"Practice return slip   /   K-19",25,"title");text(right,"19:35 · Received from Hugh Wynn by Lila Moss. Check the object number on both slips.")
	button(right,"Read Transfer of custody",func():host.state.manual="Transfer of custody";go("Field Manual"))

func equipment() -> void:
	var field:bool=not host.c.is_empty()
	if page in ["Equipment Counter","Field kit"]:make_workbench().case_view(host.run.packed if field else host.state.packed)
	text(left,"Issued · every departure",24,"title")

	text(left,"Torch · journal · lift envelopes · reference cards · original viewer · portable laboratory")
	if Career.player_upgraded():text(left,"Owned · AP-2 archive player")
	if field:
		button(left,"Compare a lift with a reference card",func():kind="contact";citations=[];go("Compare sources"))
		if "blood" in host.run.found and "cards" in host.run.found:
			button(left,"Compare B-09 with the blood reference cards",func():
				var matches: Array=[]
				var trace: Array=host.c.records.blood.markers
				for p in host.c.records.cards.blood_cards:
					var card: Array=host.c.records.cards.blood_cards[p]
					var agrees:=true
					for i in trace.size():
						if trace[i]!="?" and trace[i]!=card[i]:agrees=false
					if agrees:matches.append(p)
				host.run.blood_sources=matches
				host.save();draw_page())
		if host.run.has("blood_sources"):text(right,"%d compatible sample sources · "%host.run.blood_sources.size()+", ".join(host.run.blood_sources)+" · time of deposition unknown.")
		for item in host.run.packed:button(right,item,host.equip_tool.bind(item))
		if host.run.packed.is_empty():text(right,"This case contains the issued kit.")
		button(right,"Read the equipment manual",func():host.state.manual="Issued field kit";go("Field Manual"));return
	text(right,str(host.state.credits)+" credits   ·   "+str(host.state.packed.size())+" / 2 packed",24,"semi")
	for item:String in Store.PRICES:
		var price:int=Store.PRICES[item]
		text(right,item,22,"semi")
		text(right,manual_data[item],17)
		if item in host.state.owned:
			check(right,"Owned · Packed",item in host.state.packed,func(on):
				if on and host.state.packed.size()<2:host.state.packed.append(item)
				elif not on:host.state.packed.erase(item)
				host.save();draw_page())
		else:
			var b:=button(right,"Buy · %d credits · balance after purchase %d" % [price,int(host.state.credits)-price],func():
				if Store.purchase(host.state,item):notice="Purchased. Pack it separately for the next departure."
				draw_page())
			b.disabled=host.state.credits<price
			if b.disabled:
				b.text="Available to buy · "+str(price)+" credits"
				text(right,"Another "+str(price-int(host.state.credits))+" credits needed.",16)
	var entry:=line(left,"Loadout name",active_set,func(s):active_set=s)
	button(left,"Save this loadout",func():
		if entry.text.strip_edges()!="":host.state.sets[entry.text.strip_edges()]=host.state.packed.duplicate();host.save();draw_page())
	for key:String in host.state.sets:
		button(left,"Use "+key,func():
			host.state.packed=host.state.sets[key].filter(func(x):return x in host.state.owned).slice(0,2)
			for item in host.state.sets[key]:
				if item not in host.state.owned:notice=str(item)+" · available for "+str(Store.PRICES.get(item,0))+" credits."
			host.save();draw_page())

func archive() -> void:
	text(left,"Filed attempts",24,"title")
	for item in host.state.archive:
		button(left,item.code+"   ·   "+str(item.date).replace("T"," "),func():archive_item=item;showing_archive=true;go("Filed report"))
	if host.state.archive.is_empty():text(left,"The closed-file drawer is empty.")
	if not host.state.attempt.is_empty():button(right,"Resume Investigation",func():host.enter_field(false))
	for item in host.state.shelved:
		button(right,"Resume filed attempt · "+str(item.code),func():
			var old:Dictionary=host.state.attempt
			host.state.shelved.erase(item)
			if not old.is_empty():host.state.shelved.append(old)
			host.state.attempt=item;host.save();host.enter_field(false))
	var entry:=line(right,"Case code","",func(_s):pass)
	button(right,"Open by code",func():
		var code:=entry.text.strip_edges().to_upper()
		if not Files.decode(code).is_empty():host.prepare_code(code)
		elif code.begins_with("N") or code.begins_with("S"):
			host.archive_old()
			var oldmenu=host.hud.get_child(-1);oldmenu._open_code(code)
		else:notice="Unrecognised case code.";draw_page())
	button(right,"Historical case archive",host.archive_old)
	if not OldFile.load_save().is_empty():button(right,"Resume historical investigation",func():
		CaseSession.pending_save=OldFile.load_save();GameState.change_scene("res://scenes/case_game.tscn"))

func findings() -> void:
	var f:Dictionary=host.run
	text(left,"Verified findings",24,"title")
	if f.verified.is_empty():text(left,"Open a collected record, examine its source, then compare it with another record.")
	for k:String in f.verified:
		check(left,f.verified[k].text,f.active.get(k,false),func(on):f.active[k]=on;host.save();draw_page())
	button(left,"Compare collected sources",func():citations=[];go("Compare sources"))
	button(left,"Use all verified findings",func():
		for k in f.verified:f.active[k]=true
		host.save();draw_page())
	if host.c.level==0 and "copy" in f.found and "cue" in f.found:text(left,"Try comparing the working print with the master cue.",18,"italic")
	var known:=Files.known(host.c,f)
	var compatible:=known.filter(func(p):return Files.reasons(f,p).is_empty())
	if known.is_empty():
		text(right,"No people identified yet. Examine a record to identify someone.",23,"semi")
	else:
		text(right,"%d known · %d compatible with selected findings" % [known.size(),compatible.size()],23,"semi")
	text(right,"Role under consideration · person who carried out the assault",16,"italic")
	var box:=line(right,"Find a known person",filter_text,func(s):filter_text=s)
	var list:=VBoxContainer.new();right.add_child(list)
	var populate:=func():
		for node in list.get_children():list.remove_child(node);node.queue_free()
		for p:String in known:
			if not filter_text.is_empty() and not p.to_lower().contains(filter_text.to_lower()):continue
			var why:=Files.reasons(f,p)
			var label:=p+("    ·   Why?" if why else "")+("    ◯ My Theory" if f.theory==p else "")+("    × Personal mark" if p in f.crossed else "")
			var b:=button(list,label,func():subject=p;go("Person"))
			if why:b.modulate=Color(.67,.67,.67)
		if not known.is_empty() and list.get_child_count()==0:
			text(list,"No known person matches your search.")
	populate.call();box.text_changed.connect(func(_s):populate.call())

func person() -> void:
	var f:Dictionary=host.run
	text(left,subject,29,"title")
	for finding in Files.reasons(f,subject):
		text(left,finding.text)
		for id in finding.sources:button(left,host.c.records[id].title,show_record.bind(id))
	if Files.reasons(f,subject).is_empty():text(left,"Compatible with the currently selected findings.")
	button(right,"Circle as My Theory" if f.theory!=subject else "Remove my circle",func():
		var previous:String=f.theory
		f.theory="" if previous==subject else subject
		f.history.append("My Theory: "+previous+" → "+str(f.theory));host.save();draw_page())
	check(right,"My personal cross",subject in f.crossed,func(on):
		if on:f.crossed.append(subject)
		else:f.crossed.erase(subject)
		host.save())
	line(right,"My note",f.notes.get(subject,""),func(s):f.notes[subject]=s;host.save())
	if f.found.size()>0:
		var opts:Array=f.found.map(func(id):return host.c.records[id].title)
		var pin:=picker(right,opts,opts[0],func(_s):pass)
		var reason:=line(right,"Why I pinned this record","",func(_s):pass)
		button(right,"Pin to this person",func():
			if not f.pins.has(subject):f.pins[subject]=[]
			f.pins[subject].append({"id":f.found[pin.selected],"reason":reason.text});host.save();draw_page())
	for pin in f.pins.get(subject,[]):button(right,host.c.records[pin.id].title+" · "+pin.reason,show_record.bind(pin.id))

func compare() -> void:
	var f:Dictionary=host.run
	text(left,"Choose collected originals",24,"title")
	for id:String in f.found:
		check(left,host.c.records[id].title,id in citations,func(on):
			if on and id not in citations:citations.append(id)
			elif not on:citations.erase(id))
	var kinds:Array=["first","second","contact","identity"]
	var labels:Array=["Establish continuous alibi · device F","Establish continuous alibi · device S","Identify the source of a lift","Identify the person acting"]
	if host.c.version>=2:
		kinds.append("local");labels.append(Files.Fieldwork.method(host.c))
	elif kind=="local":kind="first"
	picker(right,labels,labels[kinds.find(kind)],func(v):kind=kinds[labels.find(v)];draw_page())
	if kind=="local":
		var site:int=host.c.site
		var reading:Dictionary=f.get("working_observation",{"value":"","choice":"","person":""})
		f.working_observation=reading
		text(right,Files.Fieldwork.QUESTIONS[site],20,"semi")
		line(right,Files.Fieldwork.PROMPTS[site],reading.value,func(v):reading.value=v;host.save())
		var alternatives:Array=Files.Fieldwork.READINGS[site].duplicate()
		alternatives.sort()
		alternatives.push_front("Choose an interpretation")
		picker(right,alternatives,reading.choice,func(v):reading.choice=v;host.save())
		if site in [0,2]:
			var people:Array=["Choose a known person"]+Files.known(host.c,f)
			picker(right,people,reading.person,func(v):reading.person=v;host.save())
		button(right,"Verify against the selected records",func():
			var message:=Files.Fieldwork.verify(host.c,f,citations,reading.value,reading.choice,reading.person)
			if message.is_empty():notice=f.verified.local.text;host.save();switch_page("Evidence & Suspects")
			else:notice=message;draw_page())
		return
	if kind in ["first","second"]:
		text(right,"Device minutes ahead of master")
		var spin:=SpinBox.new();spin.min_value=-30;spin.max_value=30;spin.value=offset;spin.value_changed.connect(func(v):offset=int(v));right.add_child(spin)
	else:
		var opts:Array=["Choose a known person"]+Files.known(host.c,f)
		picker(right,opts,identity,func(s):identity=s)
	if int(host.c.level)>=2 and kind!="contact" and not (host.c.version>=2 and kind=="identity" and host.c.site in [0,1,2]):
		text(right,"Which independent record checks the clock or identity?",18,"semi")
		var refs:Array=["Select an independent reference"]+f.found.map(func(id):return host.c.records[id].title)
		var remembered:String=f.get("source_readings",{}).get(kind,"")
		picker(right,refs,host.c.records[remembered].title if host.c.records.has(remembered) else refs[0],func(value):
			if not f.has("source_readings"):f.source_readings={}
			f.source_readings[kind]=f.found[refs.find(value)-1] if refs.find(value)>0 else ""
			host.save())
	button(right,"Verify against the selected records",func():
		var msg:=Files.establish(host.c,f,kind,citations,offset,identity)
		if msg=="":notice="Verified · "+str(f.verified[kind].text);host.save();switch_page("Evidence & Suspects")
		else:notice=msg;draw_page())
	var idea:=line(right,"Unverified hypothesis","",func(_s):pass)
	button(right,"Keep as my hypothesis",func():
		if idea.text.strip_edges()!="":f.history.append(idea.text+" · "+", ".join(citations));host.save();notice="Saved in your timeline.";draw_page())

func show_record(id:String) -> void:
	in_hand=false
	record_id=id;reverse=false;frame_index=0;zoomed=false;go("Record")

func collected() -> void:
	check(left,"New only",only_new,func(on):only_new=on;draw_page())
	for id:String in host.run.found:
		if not only_new or id in host.run.unread:button(left,host.c.records[id].title,show_record.bind(id))
	text(right,"Select an original to examine its source and reverse.")
	button(right,"Reopen the opening file",func():go("Opening file"))

func discard_workbench() -> void:
	if not is_instance_valid(workbench):return
	workbench.stop()
	workbench.hide()
	workbench.queue_free()
	workbench=null

func make_workbench() -> Node3D:
	discard_workbench()
	workbench=preload("res://shelved/field_workbench.gd").new()
	host.cam.add_child(workbench)
	workbench.setup()
	host.torch_hand.hide()
	if is_instance_valid(host.held_tool):host.held_tool.hide()
	return workbench

func file_original() -> void:
	if is_instance_valid(workbench):
		if not (record_id in ["blood","trace"]):return
		discard_workbench()
	make_workbench().file_sheet(held_original,back)

func begin_tape() -> void:
	ejecting_tape=false
	go("Tape transport")

func draw_transport() -> void:
	rendered=""
	var strip:=Paper.panel(Color("#e7e1cd"),Color("#635d4b"),10)
	add_child(strip)
	strip.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	strip.grow_vertical=Control.GROW_DIRECTION_BEGIN
	var bar:=HBoxContainer.new()
	strip.add_child(bar)
	text(bar,"Ejecting cassette" if ejecting_tape else "Loading cassette",21,"semi")
	button(bar,"Back",back)
	make_workbench().cassette(record_id,ejecting_tape,back if ejecting_tape else show_deck)

func clear_original() -> void:
	discard_workbench()
	host.torch_hand.show()
	if is_instance_valid(lifted_prop):
		lifted_prop.show()
		lifted_prop=null
	host.pose_torch(false)
	if is_instance_valid(held_original):
		held_original.hide()
		held_original.queue_free()
		held_original=null

func draw_witness_position() -> void:
	rendered=""
	var strip:=Paper.panel(Color("#e7e1cd"),Color("#635d4b"),10)
	add_child(strip)
	strip.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	strip.grow_vertical=Control.GROW_DIRECTION_BEGIN
	var layout:=VBoxContainer.new()
	strip.add_child(layout)
	text(layout,"From the witness’s seat",18,"semi")
	var actions:=HBoxContainer.new()
	layout.add_child(actions)
	if host.c.version>=2:
		button(actions,"Look towards the door fitting",func():host.survey_witness("latch"))
		button(actions,"Look towards the visitor’s position",func():host.survey_witness("face"))
	button(actions,"Enter the observation",func():open("Record"))
	button(actions,"Back",back)
	actions.get_child(0).grab_focus()

func mark_side() -> void:
	var run:Dictionary=host.run
	if not run.has("inspected_sides"):run.inspected_sides={}
	if not run.inspected_sides.has(record_id):run.inspected_sides[record_id]={}
	var side:="back" if reverse else "front"
	if not run.inspected_sides[record_id].has(side):
		run.inspected_sides[record_id][side]=true
		host.save()

func draw_original() -> void:
	mark_side()
	rendered=""
	var r:Dictionary=host.c.records[record_id]
	host.run.unread.erase(record_id)
	host.pose_torch(true)
	if host.world.originals.has(record_id):
		lifted_prop=host.world.originals[record_id]
		lifted_prop.hide()
	held_original=preload("res://shelved/held_original.gd").new()
	host.cam.add_child(held_original)
	var image:Texture2D
	if r.has("image"):
		image=load(r.image)
	if record_id in ["copy","original"] and host.c.variant==0 and (host.c.version==1 or host.c.site in [3,4]):
		image=load("res://shelved/art/reel_%d.png"%frame_index)
		if record_id=="copy":
			var crop:=AtlasTexture.new()
			crop.atlas=image
			crop.region=Rect2(0,0,714,450)
			image=crop
	held_original.build(r,reverse,zoomed,image)
	held_original.tilt(original_tilt)
	if record_id in ["blood","trace"] and host.c.version>=2:
		held_original.support.hide()
		held_original.position.x=.065
		make_workbench().sample(record_id,true)
	var backing:=ColorRect.new()
	backing.color=Color("#ded8c4")
	backing.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(backing)
	backing.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	backing.offset_top=-74
	var bar:=HBoxContainer.new()
	add_child(bar)
	bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	bar.grow_horizontal=Control.GROW_DIRECTION_BOTH
	bar.anchor_left=.04
	bar.anchor_right=.96
	bar.offset_top=-68
	bar.offset_bottom=-12
	var flip:=button(bar,"Show front" if reverse else "Turn over",func():pass)
	flip.pressed.connect(func():
		reverse=not reverse
		held_original.turn(reverse)
		mark_side()
		flip.text="Show front" if reverse else "Turn over")
	flip.grab_focus()
	var distance:=button(bar,"Lower" if zoomed else "Closer",func():pass)
	distance.pressed.connect(func():
		zoomed=not zoomed
		held_original.adjust_distance(zoomed)
		distance.text="Lower" if zoomed else "Closer")
	distance.tooltip_text="Raise or lower the original. Drag the paper to angle it towards the light."
	button(bar,"Torch",host.toggle_torch)
	button(bar,"Read transcript",func():go("Transcript"))
	if record_id in ["first","second"]:button(bar,"Load cassette",begin_tape)
	button(bar,"Put down",file_original)

func document() -> void:
	mark_side()
	var r:Dictionary=host.c.records[record_id]
	host.run.unread.erase(record_id)
	text(left,r.title,29,"title");text(left,r.source,17,"type");text(left,r.back if reverse else r.front,25)
	button(left,"Show front" if reverse else "Turn over",func():reverse=not reverse;draw_page())
	text(right,"Filed at "+host.c.rooms[int(r.room)],18,"italic")
	if not reverse and r.has("image"):
		picture(right,r.image,260)
	if record_id in ["copy","original"] and host.c.variant==0 and not reverse and (host.c.version==1 or host.c.site in [3,4]):
		var region:=Rect2(0,0,714,450) if record_id=="copy" else Rect2()
		picture(right,"res://shelved/art/reel_%d.png"%frame_index,490 if zoomed else 260,region)
		button(right,"Reduce image" if zoomed else "Enlarge image",func():zoomed=not zoomed;draw_page())
		button(right,"Frame %d · advance"%[418+frame_index*2],func():frame_index=(frame_index+1)%3;draw_page())
	elif record_id=="cards" and not reverse:
		for i in 2:
			picture(right,"res://shelved/art/portrait_%d.png"%i,115);text(right,[host.c.portrait_a,host.c.holding][i],18,"type")
	if record_id in ["first","second"]:button(right,"Play the original recording",begin_tape)
	if record_id=="roster":text(right,"New person identified · "+str(host.c.names.size())+" signed entries.")
	button(left,"Compare with another record",func():citations=[record_id];go("Compare sources"))
	line(right,"Note on this record",host.run.notes.get(record_id,""),func(s):host.run.notes[record_id]=s;host.save())

func timeline() -> void:
	for id in host.run.found:
		button(left,host.run.collected_at.get(id,"")+"   "+host.c.records[id].title,show_record.bind(id))
	for item in host.run.history:text(right,item,19)
	if host.run.history.is_empty():text(right,"Your theory changes and provisional observations appear here.")

func report() -> void:
	var f:Dictionary=host.run
	for i in 4:button(left,Files.QUESTIONS[i],func():report_row=i;draw_page(),i==report_row)
	text(right,Files.QUESTIONS[report_row],24,"semi")
	var choices:Array=[]
	match report_row:
		0:choices=Files.known(host.c,f)
		1:choices=host.c.rooms.duplicate()
		2:choices=Files.CLOCKS.duplicate()
		3:
			for addr in Files.addresses():
				for story in addr.stories:choices.append(story.motive)
	choices.sort()
	choices.push_front("Leave unanswered")
	picker(right,choices,f.draft[report_row],func(s):f.draft[report_row]="" if s=="Leave unanswered" else s;host.save())
	text(right,"Supporting records",21,"semi")
	for id:String in f.found:
		check(right,host.c.records[id].title,id in f.links[report_row],func(on):
			if on and id not in f.links[report_row]:f.links[report_row].append(id)
			elif not on:f.links[report_row].erase(id)
			host.save())
	text(left,"The exterior door is the point of submission.",18,"italic")

func submit() -> void:
	var assessed:=Store.finish(host.state,host.c,host.run)
	if assessed.is_empty():notice="The report could not be filed. Try again.";draw_page();return
	host.last_result=assessed;archive_item=assessed;showing_archive=false;host.run={};open("Filed report")

func result() -> void:
	if str(archive_item.code).begins_with("SF3-"):
		text(left,Files.MODES.get(archive_item.get("mode","cold"),"Cold Case"),20,"semi")
		if showing_archive:
			button(left,"Reopen as a new investigation",func():host.mode=archive_item.get("mode","cold");host.prepare_code(archive_item.code))
	text(left,archive_item.code,24,"title");text(left,str(archive_item.score)+" / 4 supported · earned "+str(archive_item.reward)+" credits")
	for row in archive_item.rows:
		text(left,row.question,20,"semi");text(left,(row.answer if row.answer!="" else "—")+" · "+row.state,18)
		text(right,row.correct,21,"semi")
		for detail in row.get("submitted",[]):
			if not detail.required:text(right,detail.title+" · attached as context",17,"type")
		if row.has("assessment"):text(right,row.assessment,18,"italic")
		for source in row.explanation:
			text(right,source.title+" · "+("Attached" if source.attached else "Found, not attached" if source.discovered else "Disclosed after submission"),17,"type")
			text(right,source.text,18)
	if not showing_archive:button(left,"Return to records office",host.office)

func tool() -> void:
	var f:Dictionary=host.run
	text(left,chosen_tool,24,"title")
	var rig:=make_workbench()
	button(left,"Put back in the case",func():rig.store_tool(func():host.stow_tool();back()))
	button(left,"Manual entry",func():host.state.manual=chosen_tool;go("Field Manual"))
	if chosen_tool=="Light frame":
		var images:Array=[]
		var compatible:bool=Files.includes_all(f.found,["copy","original"]) and host.c.variant==0 and (host.c.version==1 or host.c.site in [3,4])
		var setting:Dictionary=f.get("light_frame",{})
		opacity=clampf(float(setting.get("opacity",.55)),0,1)
		register_x=clampf(float(setting.get("x",0)),-100,100)
		register_y=clampf(float(setting.get("y",0)),-100,100)
		var mounted:int=clampi(int(setting.get("frame",0)),0,2)
		if compatible:
			var master:Texture2D=load("res://shelved/art/reel_%d.png"%mounted)
			var crop:=AtlasTexture.new()
			crop.atlas=master
			crop.region=Rect2(0,0,714,450)
			images=[master,crop]
		rig.compare(f.packed,chosen_tool,[],images)
		if not compatible:
			text(right,"File an original photograph and its working print to use the frame.")
			return
		rig.registration(opacity,register_x,register_y)
		text(right,"Mounted originals",22,"semi")
		text(right,host.c.records.copy.title)
		text(right,host.c.records.original.title)
		button(right,"Frame %d · advance"%(418+2*mounted),func():
			f.light_frame={"frame":(mounted+1)%3,"opacity":opacity,"x":register_x,"y":register_y}
			host.save();draw_page())
		for control_name in ["Opacity","Horizontal registration","Vertical registration"]:
			text(left,control_name,17)
			var slider:=HSlider.new();slider.min_value=0 if control_name=="Opacity" else -100;slider.max_value=100
			slider.value=opacity*100 if control_name=="Opacity" else register_x if control_name=="Horizontal registration" else register_y
			slider.value_changed.connect(func(v):
				if control_name=="Opacity":opacity=v/100.0
				elif control_name=="Horizontal registration":register_x=v
				else:register_y=v
				rig.registration(opacity,register_x,register_y)
				f.light_frame={"frame":mounted,"opacity":opacity,"x":register_x,"y":register_y}
				host.save())
			left.add_child(slider)
	else:
		if f.found.size()<2:
			rig.compare(f.packed,chosen_tool,[],[])
			text(right,"Collect two records for comparison.")
			return
		var pair:Array=f.get("folio",[f.found[0],f.found[1]])
		rig.compare(f.packed,chosen_tool,[host.c.records[pair[0]],host.c.records[pair[1]]],[])
		for i in 2:
			var col:=left if i==0 else right
			var opts:Array=f.found.map(func(id):return host.c.records[id].title)
			picker(col,opts,host.c.records[pair[i]].title,func(title):
				var selected= f.found[opts.find(title)]
				if selected==pair[1-i]:pair[1-i]=pair[i]
				pair[i]=selected;f.folio=pair;host.save();draw_page())
			var doc:Dictionary=host.c.records[pair[i]]
			text(col,doc.source,17,"type");text(col,doc.front);text(col,doc.back,19,"italic")


func show_deck() -> void:
	if is_instance_valid(playback):return
	clear_original()
	var adapter=preload("res://shelved/district_deck.gd").new(host.c,host.run)
	var deck:=CasePlayer.new()
	playback=deck
	host.hud.add_child(deck)
	deck.setup(adapter,Career.player_upgraded() or int(host.state.get("player_level",1))>=2)
	adapter.changed.connect(func():
		for marker in adapter.timeline_notes:
			host.run.history.append(str(marker.recording_id)+" · "+str(marker.t)+" s on device clock")
		adapter.timeline_notes.clear()
		host.save())
	for emitter in host.world.find_children("*","AudioStreamPlayer3D",true,false):
		if emitter.has_meta("room_volume"):emitter.volume_db=emitter.get_meta("room_volume")-9.0
	deck.closed.connect(func():
		if not host.run.has("deck_marks"):host.run.deck_marks={}
		host.run.deck_marks[record_id]=deck.bookmark()
		host.save()
		for emitter in host.world.find_children("*","AudioStreamPlayer3D",true,false):
			if emitter.has_meta("room_volume"):emitter.volume_db=emitter.get_meta("room_volume")
		deck.queue_free();playback=null;ejecting_tape=true;show();draw_page())
	hide();deck.open_player(record_id)
	deck.restore_bookmark(host.run.get("deck_marks",{}).get(record_id,[]),record_id)
