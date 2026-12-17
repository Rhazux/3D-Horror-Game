extends Node
const Shop:=preload("res://scripts/cases/field_shop.gd")
const Game:=preload("res://scripts/cases/case_game.gd")
var failed:=false

func _check(ok:bool,what:String)->void:
	if not ok:
		failed=true
		push_error(what)
	else:print("PASS ",what)

func _ready()->void:
	if DataDir.is_default() or not (DataDir.root.contains("QA019-Field03") or DataDir.root.contains("QA019-Field04") or DataDir.root.contains("QA019-Field05")):
		get_tree().quit(4)
		return
	await get_tree().process_frame
	var p:=Career.load_profile()
	if p.xp!=0:
		get_tree().quit(5)
		return
	p.xp=150
	Career._transaction(p,"qa",40,"isolated account")
	_check(Career.save_profile(p),"isolated")
	var root:=Control.new()
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Shop.open(root,Callable(),Callable())
	var book=root.get_node("EquipmentSkins")
	book._pick(3)
	book._choose(2)
	book._tab(1)
	book._pick(4)
	book._tab(2)
	book._trial(4)
	book._trial(0)
	book._trial(-4)
	book._trial(100)
	_check(book.trial==4,"bench")
	book._order("part")
	await _capture("workshop")
	book._order("cancel")
	_check(Career.credits(Career.load_profile())==40,"cancel")
	book._order("part")
	book._order("part")
	_check(Career.credits(Career.load_profile())==10,"workshop receipt")
	await _capture("issued")
	for i in Career.PARTS.size():
		book._pick(i)
		book._trial(1)
		await get_tree().process_frame
		for ctrl in book.controls.get_children():
			if ctrl is Label or ctrl is Button:
				_check_bounds(ctrl,i)
	book._tab(0)
	_check(book.selected==3 and book.series==2,"finish selection")
	book._tab(1)
	_check(book.selected==4,"desk selection")
	book._tab(2)
	_check(book.selected==11,"workshop selection")
	book._dismiss()
	await get_tree().process_frame
	await _letters()
	await _services()
	var clocks:=preload("res://scripts/cases/field_clocks.gd")
	_check(clocks.shifted(clocks.seconds("00:02"),-180,"2024-03-01")=="2024-02-29  23:59:00","leap day")
	_check(clocks.shifted(clocks.seconds("23:55"),300,"2024-12-31")=="2025-01-01  00:00:00","midnight")
	_check(clocks.shifted(clocks.seconds("12:30"),0).contains("unknown") and clocks.seconds("24:35")==-999999,"missing date")
	print("FIELD03 ", "FAIL" if failed else "PASS")
	GameState.quit_game(int(failed))

func _check_bounds(ctrl:Control,i:int)->void:
	if ctrl.position.x+ctrl.size.x>1440 or ctrl.position.y+ctrl.size.y>810:
		_check(false,"outside book %d %s"%[i,ctrl.text])

func _capture(key:String)->void:
	if DisplayServer.get_name()=="headless":return
	for i in 4:await RenderingServer.frame_post_draw
	var im:=get_viewport().get_texture().get_image()
	_check(im.save_jpg(DataDir.root.path_join(key+".jpg"),.95)==OK,key)

const Office:=preload("res://scripts/cases/records_office.gd")
const Letters:=preload("res://scripts/cases/case_letters.gd")
const Photo:=preload("res://scripts/cases/field_photo.gd")
var sequences:=0
func _all_orders(order:Array,remaining:Array)->void:
	if remaining.is_empty():
		var p:={"closures":{}}
		var files:=[]
		for site in order:
			p.closures[site.to_upper()]={"run_id":site}
			files.push_front({"status":"uzavřený","code":site.to_upper(),"run_id":site,"board":{"site":site},"result":{}})
		var shelf:=Letters.catalogue(p,files)
		if shelf.letters!=order or shelf.notes.size()!=4 or shelf.cards.size()!=4:_check(false,"wrong route")
		if Letters.correct(order,"zasobovani")!=(order==Letters.SITES):_check(false,"order validation")
		sequences+=1
		return
	for next in remaining:
		var rest:=remaining.duplicate()
		rest.erase(next)
		_all_orders(order+[next],rest)

func _letters()->void:
	_all_orders([],Letters.SITES)
	_check(sequences==24,"24 sequences")
	var files:=[]
	for site:String in Letters.SITES:
		for i in 2:
			var code:=site.to_upper()+str(i)
			var r:=Career.evaluate(Career.load_profile(),{"dims":[{"key":"who","state":Career.PROVED},{"key":"item","state":Career.PROVED}]},code,0,false)
			_check(Career.claim(code,r).saved,code)
			files.push_front({"status":"uzavřený","code":code,"title":"County Records","run_id":code,"board":{"site":site},"result":{}})
	var sleeve:=Letters.new()
	add_child(sleeve)
	sleeve.start(files,Callable(),"PROVOZ0")
	sleeve.opened=true
	sleeve.render()
	for frame in 5:await get_tree().process_frame
	await _capture("letter")
	_check(sleeve.stack.size.x>700. and sleeve.stack.get_parent().size.y>400.,"visible letter")
	for i in sleeve.cards.size():
		sleeve.current=i
		sleeve.opened=true
		sleeve.render()
		await get_tree().process_frame
		for child in sleeve.stack.get_children():
			if child.has_method("play") and child.get("episode") in ["provoz.2","hudba.2"]:
				child.play()
				for second in 10:child._process(1.)
	_check(sleeve.cards.size()==8,"all inserts")
	var coins:int=Career.load_profile().coins
	for id in sleeve.notes:
		var state:={"run":sleeve.notes[id],"page":0,"seen":0,"answer":-1}
		sleeve._turn(id,state)
		sleeve._turn(id,state)
		sleeve._answer(id,state,1-Letters.NOTES[id][6])
		_check(not Career.load_profile().letters[id].done,"alternate "+id)
		sleeve._answer(id,state,Letters.NOTES[id][6])
		sleeve._answer(id,state,Letters.NOTES[id][6])
		_check(Career.load_profile().letters[id].done,"letter "+id)
	var order:={"order":[],"swap":""}
	for site in Letters.SITES:sleeve._step(order,site)
	sleeve._step(order,"prijem")
	_check(not Career.load_profile().letters.night.done,"swap")
	sleeve._step(order,"zasobovani")
	_check(Career.load_profile().letters.night.done and Career.load_profile().coins==coins,"no extra money")
	sleeve.queue_free()
	await get_tree().process_frame

const Service:=preload("res://scripts/cases/field_service.gd")
func _services()->void:
	var trails:={}
	for j in 64:
		var record:=preload("res://scripts/cases/nc_gen_v7.gd").generate_new(j%4,(j/4)%4,14010+j)
		if record.is_empty():continue
		if trails.has(record.trail):continue
		var desk_file=preload("res://scripts/cases/case_file.gd").new(record)
		for key in ["entry","control"]:
			desk_file.collect(key,desk_file.ev(key).room,0.)
			desk_file.mark_read(key)
		var proposal:=Service.offer(desk_file,"reference")
		_check(proposal.get("pair",[])==["control","entry"],"reference "+record.trail)
		if record.trail=="overnight":_check("Night register" in proposal.get("body",""),"midnight is not clock drift")
		if record.trail=="duplicate":_check("unsigned office copy" in proposal.get("body",""),"carbon control")
		trails[record.trail]=true
		if trails.size()==4:break
	_check(trails.size()==4,"four preparations")
	var rows:=[{"id":"one","title":"First","text":"Block W-13"},{"id":"two","title":"Second","text":"Block W-14"},{"id":"three","title":"Third","text":"Another W-13"}]
	_check(Service.pair_for(rows).pair==["one","three"] and Service.pair_for(rows.slice(0,2)).is_empty(),"specific cross-reference")
	_check(Service.price("priority",15)=="5 Coins short","no negative hold")
	var c:=preload("res://scripts/cases/nc_generator.gd").from_code("N216-AAAAA-A")
	var f=preload("res://scripts/cases/case_file.gd").new(c)
	f.run_id="service-field03"
	f.inquiry.aid="cross"
	_check(Career.reserve_aid(f.run_id,"cross"),"service reservation")
	var coins:int=Career.load_profile().coins
	for id in ["route_book","transfer"]:
		f.collect(id,f.ev(id).room,0.)
		f.unread.erase(id)
	_check(not Service.settle(f) and Career.load_profile().coins==coins,"no automatic charge")
	var prep:=Service.offer(f,"cross")
	_check(not prep.is_empty(),"match from actual records")
	if prep.is_empty():return
	_check(Service.settle(f,prep) and Career.load_profile().coins==coins-15,"explicit charge")
	f.inquiry.erase("effect")
	_check(Service.settle(f) and f.inquiry.effect.pair==prep.pair and Career.load_profile().coins==coins-15,"service recovery")
	var key:=Photo.account(true)
	var shot:={"format":1,"code":c.code,"run":f.run_id,"profile":key,"room":"Office","map":"pavilion","edition":2,"fov":75,"axis":1,"aspect":1.78,"crop":"full"}
	_check(Photo.belongs(shot,f,key) and not Photo.belongs(shot,f,"other"),"profile isolation")
	_check(Photo.compatible(shot,shot) and not Photo.compatible(shot,shot.merged({"room":"Foyer"},true)) and not Photo.compatible(shot,{}),"view geometry")
	var desk:=preload("res://scripts/cases/case_journal.gd").new()
	add_child(desk)
	desk.setup(f)
	desk._career.xp=14875
	desk.open_desk("journal")
	desk._tab="tools"
	desk._redraw()
	for i in 12:await get_tree().process_frame
	var sheets:=preload("res://scripts/cases/field_sheets.gd")
	var snapshot:=JSON.stringify(f.known_for_solver())
	for id in sheets.LEVELS:
		sheets.show(desk,id)
		await get_tree().process_frame
		_check(desk._right.get_child_count()>0,"method "+id)
		if id=="Versions":
			for control in desk._left.get_children():
				if control is OptionButton and control.item_count>1:
					control.select(1)
					control.item_selected.emit(1)
					break
			await get_tree().process_frame
			for button in desk._left.find_children("*","Button",true,false):
				if button.text=="Add to A":
					button.pressed.emit()
					break
			await _capture("versions")
	_check(snapshot==JSON.stringify(f.known_for_solver()),"solver unchanged")
	desk.queue_free()
	await get_tree().process_frame
