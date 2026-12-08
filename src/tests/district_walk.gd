extends SceneTree
# Keyboard-driven movement, ray interactions and UI callbacks on the shipping scene.
# Pick answers only from records physically acquired in this attempt.
const Files=preload("res://shelved/district_case.gd")
var game
var failures:Array=[]
var distance:=0.0
var report_lines:Array=[]
var selected_site:=-1
var photo_dir:=""
var one:=false
var explicit_seed:=0
var version:=1
var route_mode:="cold"
var inspect_site:=false
var production_pack:=""
var last_pos:=Vector3.ZERO
var route_level:=-1
var second_trip:=false
var saving_restart:=false

func _initialize():run.call_deferred()
func fail(s:String) -> bool:
	push_error(s);failures.append(s);return false

func frames(n:=2) -> void:
	for i in n:await process_frame
func snap(name:String) -> void:
	if photo_dir.is_empty() or DisplayServer.get_name()=="headless":return
	await frames(3);await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(photo_dir+"/"+name+".jpg",.90)

func press(action:String) -> void:
	var event:=InputEventAction.new();event.action=action;event.pressed=true
	root.push_input(event,true);await frames(1)
	event=InputEventAction.new();event.action=action;event.pressed=false;root.push_input(event,true);await frames(1)

func choose(label:String,owner:Node=null) -> bool:
	await frames()
	if owner==null:owner=game.ui
	for b in owner.find_children("*","Button",true,false):
		if b.is_visible_in_tree() and b.text==label:
			var sc=b.get_parent()
			while sc!=null and not sc is ScrollContainer:sc=sc.get_parent()
			if sc:sc.ensure_control_visible(b)
			await frames()
			b.grab_focus()
			if b is CheckBox:b.button_pressed=not b.button_pressed
			b.pressed.emit()
			await frames(2)
			return true
	return fail("Missing button "+label+" on "+str(game.ui.page))

func select_value(value:String) -> bool:
	for ob in game.ui.find_children("*","OptionButton",true,false):
		if ob.is_visible_in_tree():
			for i in ob.item_count:
				if ob.get_item_text(i)==value:
					ob.select(i);ob.item_selected.emit(i);await frames(2);return true
	return fail("No visible choice "+value)

func straight(dest:Vector3) -> bool:
	var stall:=0
	var prior:=1e10
	for frame in 680:
		var delta:Vector3=dest-game.player.global_position;delta.y=0
		if delta.length()<.23:Input.action_release("move_forward");await physics_frame;return true
		if delta.length()>prior-.001:stall+=1
		else:stall=0
		if stall>45:break
		prior=delta.length()
		game.player.rotation.y=atan2(-delta.x,-delta.z)
		Input.action_press("move_forward")
		var pos:Vector3=game.player.position
		await physics_frame
		distance+=pos.distance_to(game.player.position)
	Input.action_release("move_forward")
	return false

func step_to(dest:Vector3,try_another:=false) -> bool:
	if await straight(dest):return true
	var origin:Vector3=game.player.position
	var goal:=Vector2i(roundi((dest.x-origin.x)/.32),roundi((dest.z-origin.z)/.32))
	var q:=PhysicsShapeQueryParameters3D.new()
	var probe:=CapsuleShape3D.new();probe.radius=.255;probe.height=1.56
	q.shape=probe;q.collision_mask=1
	var queue:Array=[Vector2i.ZERO]
	var prior:={Vector2i.ZERO:Vector2i.ZERO}
	var index:=0
	var space:PhysicsDirectSpaceState3D=game.get_world_3d().direct_space_state
	while index<queue.size() and not prior.has(goal):
		var cur:Vector2i=queue[index];index+=1
		for d in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			var nxt:Vector2i=cur+d
			if prior.has(nxt) or absi(nxt.x)>46 or absi(nxt.y)>46:continue
			q.transform=Transform3D(Basis.IDENTITY,Vector3(origin.x+nxt.x*.32,.855,origin.z+nxt.y*.32))
			if not space.intersect_shape(q,1).is_empty():continue
			prior[nxt]=cur;queue.append(nxt)
	if not prior.has(goal) and try_another:return false
	if not prior.has(goal):return fail("No walkable approach from "+str(origin)+" to "+str(dest))
	var path:Array=[goal]
	while path[0]!=Vector2i.ZERO:path.push_front(prior[path[0]])
	for i in range(1,path.size()):
		if i<path.size()-1 and path[i]-path[i-1]==path[i+1]-path[i]:continue
		if not await straight(origin+Vector3(path[i].x*.32,0,path[i].y*.32)):
			if try_another:return false
			return fail("Obstructed approach "+str(dest))
	return true

func nearest_room() -> int:
	var best:=0
	for i in game.world.centres.size():
		if game.player.position.distance_squared_to(game.world.centres[i])<game.player.position.distance_squared_to(game.world.centres[best]):best=i
	return best

func use_world(id:String) -> bool:
	var from:=nearest_room()
	var to:int=game.world.target_rooms[id]
	if id=="latch":
		var nearest:=INF
		for i in 5:
			var d:float=game.world.centres[i].distance_to(game.world.targets.latch.position)
			if d<nearest:nearest=d;to=i
	var previous:={from:-1}
	var queue:=[from]
	while not queue.is_empty() and not previous.has(to):
		var here:int=queue.pop_front()
		for j in game.world.centres.size():
			var d:Vector3=game.world.centres[j]-game.world.centres[here]
			if previous.has(j) or absf(d.x)/game.world.span.x+absf(d.z)/game.world.span.y>1.01:continue
			previous[j]=here;queue.append(j)
	if not previous.has(to):return fail("Disconnected room "+id)
	var route:Array=[to]
	while route[0]!=from:route.push_front(previous[route[0]])
	for i in route:
		if not await step_to(game.world.centres[i]):return false
	var body:Node3D=game.world.targets[id]
	var aim:=body.global_position
	var stand:=aim+Vector3(0,0,1.35)
	if id=="latch":stand=aim+(game.world.centres[to]-Vector3(aim.x,0,aim.z)).normalized()*1.35
	if id=="exit":stand=aim-Vector3(0,0,1.4)
	for angle in [0,45,-45,90,-90,135,-135,180]:
		var stance:=aim+(stand-aim).rotated(Vector3.UP,deg_to_rad(angle))
		if not await step_to(stance,true):continue
		var dir:Vector3=(aim-game.cam.global_position).normalized()
		game.player.rotation.y=atan2(-dir.x,-dir.z)
		game.cam.rotation.x=asin(dir.y)
		game.pitch=game.cam.rotation.x
		for i in 4:await physics_frame
		if game.look.get("id","")==id:
			await press("interact")
			return true
	return fail("Could not reach and aim at "+id+" in room "+str(to))


func evidence(id:String,readings:Dictionary) -> bool:
	if not await use_world(id):return false
	if game.ui.page=="Workstation":
		for i in [4,5]:
			if not await choose(game.c.episode[i]):return false
		if not await choose("Finish inspection"):return false
	if game.ui.page=="Collect sample":await choose("Seal and file sample")
	if game.ui.page=="Witness position":
		if game.c.version>=2:
			await choose("Look towards the door fitting")
			await choose("Look towards the visitor’s position")
		await choose("Enter the observation")
	if game.ui.page!="Record":return fail("Record failed to open "+id)
	var shown:Dictionary=game.c.records[id]
	readings[id]=shown.duplicate()
	await choose("Turn over");await choose("Show front");await press("ui_cancel")
	return true

func finding(k:String,ids:Array,minutes:int,name_value:String) -> bool:
	if not game.held:await press("journal")
	if game.ui.page!="Evidence & Suspects":game.ui.switch_page("Evidence & Suspects")
	await choose("Compare collected sources")
	var labels={"first":"Establish continuous alibi · device F","second":"Establish continuous alibi · device S","contact":"Identify the source of a lift","identity":"Identify the person acting"}
	await select_value(labels[k])
	for id in ids:
		if not await choose(game.c.records[id].title):return false
	if k in ["first","second"]:
		var spin=game.ui.find_children("*","SpinBox",true,false)[0]
		spin.value=minutes
	else:await select_value(name_value)
	if int(game.c.level)>=2 and k!="contact" and not (game.c.version>=2 and k=="identity" and game.c.site in [0,1,2]):
		var reference:String="cue" if k in ["first","second"] else "cards" if "cards" in ids else "transfer"
		await select_value(game.c.records[reference].title)
	await choose("Verify against the selected records")
	return game.run.verified.has(k)

func count_names() -> int:
	var num:=0
	for person:String in Files.known(game.c,game.run):
		if Files.reasons(game.run,person).is_empty():num+=1
	return num

func time_of(clock:String) -> int:
	return int(clock.substr(0,2))*60+int(clock.substr(3,2))

func investigate(site:int,level:int,explicit_code:="") -> bool:
	var readings:Dictionary={}
	game.player.rotation.y=PI
	await press("planning_board")
	if game.ui.page!="Planning Board":return fail("Space from rear did not focus board")
	if site!=3:await choose(Files.addresses()[site].title)
	if version==3:await choose(Files.MODES[route_mode])
	var diff=game.ui.right.find_children("*","OptionButton",true,false)[0]
	diff.select(level);diff.item_selected.emit(level);await frames()
	if explicit_code.is_empty() or version==3 and explicit_seed==0:await choose("Depart")
	else:
		await choose("Case Archive")
		var entry=game.ui.right.find_children("*","LineEdit",true,false)[0]
		entry.text=explicit_code
		await choose("Open by code")
	for i in 80:
		if game.ui.page=="Opening file":break
		await process_frame
	if game.ui.page!="Opening file":return fail("No file on site")
	var code:String=game.c.code
	var title:String=game.c.story.title
	print("WALK start ",code," ",game.c.story.title)
	await choose("Take the file")
	if version==3:
		if game.c.site!=site or game.c.level!=level or game.c.version!=3 or game.run.mode!=route_mode:return fail("Board selection changed on arrival")
		if route_mode=="night":
			if game.supply.powered():return fail("Both circuits on at arrival")
			if not await use_world("supply"):return false
			if not game.supply.powered():return fail("Work circuit did not receive current")
	if game.c.version>=2:return await fieldwork_route(readings,code,title)
	var cinema:bool=site==4 and level==1 and int(game.c.variant)==0
	var reverse_order:bool=cinema and second_trip
	if inspect_site:
		if not await use_world("latch"):return false
		if game.ui.page!="Service door" or game.world.route_open:return fail("Outside handle open without release")
		await press("ui_cancel")
		if not await evidence("blood",readings):return false
		if not await use_world("context"):return false
		if site==1:
			var eye:Vector3=game.office_cam.global_position
			var ray:=PhysicsRayQueryParameters3D.create(eye,eye-game.office_cam.global_basis.z*8.0,1)
			var hit:Dictionary=game.get_world_3d().direct_space_state.intersect_ray(ray)
			if not game.office_cam.current or hit.is_empty() or absf(eye.distance_to(hit.position)-1.855)>.08:return fail("Kneeler sight line")
			await choose("Enter the observation")
		await press("journal")
		if game.ui.page!="Evidence & Suspects":return fail("J from record detail")
		await press("ui_cancel")
		if game.ui.page!="Record":return fail("Esc to record detail")
		await press("ui_cancel")
	if reverse_order:
		for id in ["trace","original","cards","copy"]:
			if not await evidence(id,readings):return false
		if not await use_world("lab"):return false
		await choose("Light frame")
		var sliders:Array=game.ui.find_children("*","HSlider",true,false)
		if sliders.size()!=3:return fail("Two collected frames were not mounted")
		for i in sliders.size():sliders[i].value=[55,11,-7][i]
		if not is_equal_approx(game.ui.opacity,.55) or game.ui.register_x!=11 or game.ui.register_y!=-7:return fail("Comparison did not move both layers")
		print("LIGHT FRAME REGISTERED two collected originals · 55% / +11 / -7")
		await snap("SPOILER-packed-light-frame")
		await press("ui_cancel");await press("ui_cancel")
		await snap("tool-in-hand")
	for id in ["roster","copy","cue","first"]:
		if readings.has(id):continue
		if not await evidence(id,readings):return false
	await press("journal")
	if not await count_ok(Files.COUNTS[level],"wide",cinema):return false
	if not await finding("first",["roster","copy","cue","first"],0,""):return fail("F proof")
	if cinema and not await count_ok(5,"five",true):return false
	await press("ui_cancel")
	if not await evidence("second",readings):return false
	var master:String=readings.cue.front.split("at ")[1].left(5)
	var local:String=readings.second.front.split("at ")[1].left(5)
	var adjustment:=time_of(local)-time_of(master)
	if cinema:
		if await finding("second",["roster","copy","cue","second"],adjustment+1,""):return fail("Wrong clock alibi")
		if count_names()!=5:return fail("Wrong clock changed pool")
		game.ui.back()
	if not await finding("second",["roster","copy","cue","second"],adjustment,""):return fail("S proof")
	if not await count_ok(2,"two",cinema):return false
	await press("ui_cancel")
	for id in ["trace","cards","original","transfer","letter"]:
		if not readings.has(id) and not await evidence(id,readings):return false
	if inspect_site:
		if not await use_world("latch") or not game.world.route_open:return fail("Service release from counterfoil")
		print("SITE CHECK release, sample and observation passed ",code)
	if not await use_world("lab"):return false
	if inspect_site:
		var suspects_before:=count_names()
		await choose("Compare B-09 with the blood reference cards")
		if game.run.blood_sources.size()!=2 or count_names()!=suspects_before:return fail("Sample sources confused with suspects")
		print("BLOOD two sample sources; suspect count unchanged")
	await choose("Compare a lift with a reference card")
	var holder:String=readings.cards.front.split("Signed comparison card: ")[1].split(" —")[0]
	for id in ["trace","cards"]:await choose(readings[id].title)
	await select_value(holder)
	await choose("Verify against the selected records")
	if not game.run.verified.has("contact") or not await count_ok(2,"two-after-lift",cinema):return fail("Contact changed suspects")
	var face:String
	var proof:Array
	if readings.original.front.contains("glazing"):
		face=readings.cards.front.split("Portrait A: ")[1].split(",")[0]
		proof=["copy","original","cards"]
	else:
		face=readings.transfer.front.split("Issued again to ")[1].split(" at ")[0]
		proof=["copy","original","transfer"]
	if not await finding("identity",proof,0,face):return fail("Identity proof")
	if not await count_ok(1,"one",cinema):return false
	if cinema:
		var selected:Dictionary=game.run.verified.identity
		await choose(selected.text)
		if count_names()!=2:return fail("Inactive identity still excludes")
		await choose("Use all verified findings")
		if count_names()!=1:return fail("Restore all failed")
	if cinema:
		await choose(holder+"    ·   Why?",game.ui.right)
		await choose("Pin to this person");await choose("Pin to this person")
		if game.run.pins[holder].size()!=2 or game.run.pins[holder][0].id!=game.run.pins[holder][1].id or count_names()!=1:return fail("Duplicate personal pins changed proof")
		await choose("Circle as My Theory");await snap("SPOILER-one-why");game.ui.back()
		await choose(face,game.ui.right);await choose("Circle as My Theory");game.ui.back()
		if count_names()!=1 or game.run.history.size()<2:return fail("Personal theory contaminated evidence")
	if game.run.draft[0]!="":return fail("Auto-filled accusation")
	var room:String=readings.copy.front.split("in the ")[1].split(".")[0]
	var window:String=readings.copy.front.split("interval ")[1].split(".")[0]
	var motive:String=readings.letter.back.split("recorded was ")[1].trim_suffix(".")
	var answers:=[face,room,window,motive]
	var evidence_sets:=[proof,["copy"],["copy","cue"],["letter"]]
	await choose("Final report")
	for i in 4:
		await choose(Files.QUESTIONS[i],game.ui.left)
		if not await select_value(answers[i]):return false
		for id in evidence_sets[i]:await choose(readings[id].title,game.ui.right)
	await press("ui_cancel")
	if not await use_world("exit"):return false
	await choose("Submit report and leave");await choose("Submit my report")
	if game.last_result.get("score",-1)!=4:return fail("Report "+str(game.last_result))
	await snap("SPOILER-result") if cinema else await frames(1)
	await choose("Return to records office")
	await press("planning_board");await choose("Case Archive")
	var row=game.ui.left.find_children("*","Button",true,false)[0]
	row.pressed.emit();await frames()
	if game.ui.archive_item.code!=code:return fail("Wrong archived attempt")
	if cinema:await snap("SPOILER-archive")
	report_lines.append({"code":code,"mode":game.ui.archive_item.get("mode","cold"),"title":title,"answer":answers,"records":evidence_sets,"distance":distance,"archive":game.ui.archive_item.score})
	game.free_look()
	return true

func count_ok(expected:int,tag:String,capture:bool) -> bool:
	var actual:=count_names()
	if actual!=expected:return fail("%s: %d != %d"%[tag,actual,expected])
	if capture:await snap("SPOILER-"+tag)
	return true

func run():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--site="):selected_site=int(arg.substr(7))
		if arg.begins_with("--level="):route_level=int(arg.substr(8))
		if arg.begins_with("--capture="):photo_dir=arg.substr(10)
		if arg=="--one":one=true
		if arg=="--fieldwork":version=2
		if arg=="--current":version=3
		if arg=="--night":route_mode="night"
		if arg=="--inspect-site":inspect_site=true
		if arg.begins_with("--seed="):explicit_seed=int(arg.trim_prefix("--seed="))
		if arg=="--second-trip":second_trip=true
	game=load("res://scenes/records_office.tscn").instantiate()
	root.add_child(game)
	await frames(4)
	if second_trip:
		if not await investigate(0,0,"SF1-11-00000"):quit(1);return
		await press("planning_board");await choose("Equipment Counter")
		await choose("Buy · 65 credits · balance after purchase 15");await snap("purchase")
		await choose("Owned · Packed");await snap("packed")
		if game.state.credits!=15 or "Light frame" not in game.state.packed:quit(1);return
		game.free_look()
		if not await investigate(4,1,"SF1-52-00000"):quit(1);return
		print("SECOND TRIP PASS · earned, bought, packed, used, archived")
		quit();return
	for site in 5:
		if selected_site>=0 and site!=selected_site:continue
		for level in 4:
			if route_level>=0 and level!=route_level:continue
			var ok=await investigate(site,level,Files.code_for(site,level,explicit_seed,version) if one else "")
			if not ok:quit(1);return
			print("FILED ",JSON.stringify(report_lines[-1]))
			if one:break
		if one:break
	print("DISTRICT WALK PASS ",report_lines.size()," attempts · ",snappedf(distance,.1)," m")
	current_scene = game
	root.get_node("GameState").quit_game()

func fieldwork_route(readings:Dictionary,code:String,title:String) -> bool:
	var site:int=game.c.site
	var backwards:bool=int(code.right(5))%2==1
	var ids:Array=["roster","copy","cue","first","second","transfer","cards","original","context","period","letter"]
	if site==4:ids.erase("period")
	if backwards:ids.reverse()
	if backwards and site in [1,2]:
		ids.erase("period" if site==1 else "transfer")
		ids.push_front("alternate")
	for id in ids:
		if not await evidence(id,readings):return false
	var copy:String=readings.copy.front
	var window:String
	# Recover both interval endpoints from records filed by this investigator.
	var times:=RegEx.new()
	times.compile("[0-9]{2}:[0-9]{2}–[0-9]{2}:[0-9]{2}")
	var clock_match:=times.search(readings.cue.back)
	if not clock_match:return fail("No public interval")
	window=clock_match.get_string()
	var local_sources:Array
	var personal:String=""
	var reading:String
	var statement:String
	var who:String
	var place:String
	var identity_links:Array
	var alternate:String="alternate" if backwards and site in [1,2] else ("period" if site==1 else "transfer")
	match site:
		0:
			reading=readings.context.front.split("EXT ")[1].get_slice(".",0)
			personal=readings.transfer.front.split("Issued again to ")[1].get_slice(" at ",0)
			who=personal;local_sources=["context","period","transfer"];statement="The recorded key holder"
			identity_links=local_sources+["copy"]
			place=copy.split("in the ")[1].get_slice(".",0)
		1:
			var date:=RegEx.new();date.compile("[0-9]{2}/[0-9]{2}/[0-9]{4}")
			reading=date.search(readings[alternate].back).get_string()
			statement="Door movement and a face" if readings[alternate].back.contains("30/03/1967") else "Door movement only";local_sources=["transfer","context",alternate]
			who=readings.cards.front.split(" to ")[-1].get_slice(" before inventory",0)
			identity_links=["original","cards"]
			var mapping:String=readings[alternate].front
			for room in game.c.rooms:
				if mapping.contains(str(room)+" door"):place=room
		2:
			reading=readings.context.front.split("Consignment ")[1].get_slice(".",0)
			personal=readings.transfer.front.split("Signed out next by ")[1].get_slice(" before",0) if alternate=="transfer" else readings.alternate.front.split("named carrier ")[1].get_slice(" remained",0)
			who=personal;statement="The last signed carrier";local_sources=["context","period",alternate]
			identity_links=local_sources+["original"]
			place=copy.split("in the ")[1].get_slice(".",0)
		3:
			var gauge:String=readings.period.front.split("trough at ")[1].left(5)
			var master:String=readings.context.front.split("stamped ")[1].left(5)
			reading=str(time_of(gauge)-time_of(master));statement="The two peaks and long trough";local_sources=["context","period"]
		4:
			reading=readings.context.front.split("numbered ")[1].replace(",","").replace(".","")
			var frame_numbers:=reading.split(" ");reading=frame_numbers[0]+"-"+frame_numbers[-1]
			statement="Brass latch and split sill";local_sources=["context","copy","original"]
	if site in [3,4]:
		if readings.original.front.contains("glazing"):
			who=readings.cards.front.split("Portrait A: ")[1].get_slice(",",0)
			identity_links=["copy","original","cards"]
		else:
			who=readings.transfer.front.split("Issued again to ")[1].get_slice(" at ",0)
			identity_links=["copy","original","transfer"]
		place=copy.split("in the ")[1].get_slice(".",0)
	await press("journal")
	await choose("Compare collected sources")
	await select_value(Files.Fieldwork.method(game.c))
	for id in local_sources:await choose(readings[id].title)
	var field:LineEdit=game.ui.right.get_children().filter(func(n):return n is LineEdit)[0]
	field.text="unverified";field.text_changed.emit(field.text)
	await select_value(statement)
	if personal!="":await select_value(personal)
	await choose("Verify against the selected records")
	if game.run.verified.has("local"):return fail("Wrong reading accepted")
	field=game.ui.right.get_children().filter(func(n):return n is LineEdit)[0]
	field.text=reading;field.text_changed.emit(reading)
	await choose("Verify against the selected records")
	if not game.run.verified.has("local"):return fail("Local observation "+reading+" / "+str(game.ui.page))
	if site in [1,2] and not game.run.verified.local.excluded.is_empty():return fail("Observation wrongly excludes a suspect")
	if not await finding("identity",identity_links,0,who):return fail("Independent identity "+who)
	var motive:String=readings.letter.back.split("recorded was ")[1].trim_suffix(".")
	var answers:=[who,place,window,motive]
	var attachments:Array=[identity_links.duplicate(),["copy"],["copy","cue"],["letter"]]
	var slot:int=[0,1,0,2,0][site]
	for id in local_sources:
		if id not in attachments[slot]:attachments[slot].append(id)
	await choose("Final report")
	for i in 4:
		await choose(Files.QUESTIONS[i],game.ui.left)
		if not await select_value(answers[i]):return false
		for id in attachments[i]:await choose(readings[id].title,game.ui.right)
	await press("ui_cancel")
	if not await use_world("exit"):return false
	await choose("Submit report and leave");await choose("Submit my report")
	if game.last_result.get("score",-1)!=4:return fail("Filed "+str(game.last_result))
	await choose("Return to records office")
	await press("planning_board");await choose("Case Archive")
	var row=game.ui.left.find_children("*","Button",true,false)[0]
	await choose(row.text,game.ui.left)
	if game.ui.archive_item.code!=code or game.ui.archive_item.score!=4:return fail("Missing filed attempt")
	report_lines.append({"code":code,"mode":game.ui.archive_item.get("mode","cold"),"title":title,"answer":answers,"records":attachments,"distance":distance,"archive":4,"credits":game.state.credits,"packed":game.ui.archive_item.packed})
	game.free_look()
	return true
