extends SceneTree
## Technical UI and route regression. Run with an isolated --data-dir.
var checks := 0
var failures := PackedStringArray()

func _initialize() -> void:
	go.call_deferred()

func expect(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures.append(note)
		printerr("FAIL ",note)

func button(panel: Node, title: String):
	for node: Button in panel.find_children("*","Button",true,false):
		if node.is_visible_in_tree() and not node.disabled and node.text.trim_prefix("›  ")==title:
			return node
	return null

func press(panel: Node, title: String) -> bool:
	var control = button(panel,title)
	expect(control!=null, "visible button "+title)
	if control==null:return false
	control.pressed.emit()
	return true

func go() -> void:
	if not Array(OS.get_cmdline_user_args()).any(func(a:String):return a.begins_with("--data-dir=")):
		printerr("An isolated --data-dir is required.")
		quit(2)
		return
	var generator = load("res://scripts/cases/nc_gen_v3.gd")
	var assignments = load("res://scripts/cases/case_menu.gd").FIRST_ASSIGNMENTS
	var registry := {}
	var patterns := {}
	for p:Dictionary in generator.registry():
		registry[p.name]=true
		patterns[str(generator.signature(p.id))]=true
	expect(registry.size()==20 and patterns.size()==20,"20 distinct registered names and signatures")
	for map in range(4):
		for code:String in assignments[map]:
			var data = generator.from_code(code)
			expect(data.code==code and data.structure=="witness" and data.questions.size()==2 and data.known_facts.has("window") and data.known_facts.has("place") and generator.validate(data).is_empty(),"playable first assignment "+code)
		for difficulty in range(4):
			var data = generator.generate_new(map,difficulty,50621)
			expect(not data.is_empty(),"valid case for map %s difficulty %s"%[map,difficulty])
			if data.is_empty():continue
			expect(data.persons.size()==[6,8,12,20][difficulty] and data.not_involved.size()+data.persons.size()==20,"active and inactive counts "+data.code)
			var again = generator.from_code(data.code)
			expect(again.truth==data.truth and again.persons==data.persons and again.evidence==data.evidence,"stable replay "+data.code)
	var data = generator.from_code(assignments[1][0])
	var file = load("res://scripts/cases/case_file.gd").new(data)
	var desk = load("res://scripts/cases/case_journal.gd").new()
	desk.setup(file)
	root.add_child(desk)
	desk.open_desk("journal")
	await process_frame
	var tabs:=PackedStringArray()
	for child:Node in desk._tabbar.get_children():
		if child.has_meta("book_id"):tabs.append(child.get_meta("book_id"))
	expect(tabs==PackedStringArray(["spis","dukazy","podezreli","zaver","tools"]),"four primary tabs and Field tools")
	var trace:Dictionary={}
	for e:Dictionary in data.evidence:
		if e.get("trait","")!="" and e.get("method","")!="turn":
			trace=e
			break
	expect(not trace.is_empty(),"physical trace available")
	if not trace.is_empty():
		file.collect(trace.id,trace.room,2)
		desk._navigate("dukazy")
		await process_frame
		var review := false
		for candidate:Button in desk.find_children("*","Button",true,false):
			if candidate.is_visible_in_tree() and candidate.text.contains("Next check"):
				candidate.pressed.emit()
				review = true
				break
		expect(review and desk._sel == trace.id, "pending evidence opens the exact source")
		await process_frame
		press(desk,"Compare with the Field Guide reference")
		expect(file.recognised(trace.id),"comparison callback recognises selected trace")
		var n:int=file.lab_log.size()
		file.recognise(trace.id)
		expect(file.lab_log.size()==n,"repeat inspection does not duplicate log")
		press(desk,"Use in report")
		expect(trace.id in file.draft.support,"citation saved from the actual evidence card")
		press(desk,"Test this trait in People")
		expect(file.trait_filter.has(trace.id), "test action applies this characteristic")
		expect(desk._tab=="podezreli","direct evidence-to-People navigation")
		var chip:Button
		for candidate:Button in desk.find_children("*","Button",true,false):
			if candidate.is_visible_in_tree() and candidate.tooltip_text.begins_with(file.display_ev(trace.id).title):
				chip=candidate
				break
		expect(is_instance_valid(chip),"People offers a reversible characteristic control")
		if is_instance_valid(chip):
			expect(file.trait_filter.has(trace.id),"selected hypothesis")
			var snapshot=file.get_script().from_dict(file.to_dict())
			expect(snapshot.trait_filter==file.trait_filter and snapshot.draft.support==file.draft.support and snapshot.recognised(trace.id),"save round-trip of hypothesis, recognition and citation")
			var match_count=0
			for p:Dictionary in data.persons:
				if file.matches_filter(p.id):match_count+=1
			expect(match_count<data.persons.size(),"hypothesis narrows candidate set")
			for candidate:Button in desk.find_children("*","Button",true,false):
				if candidate.is_visible_in_tree() and candidate.tooltip_text.begins_with(file.display_ev(trace.id).title):
					candidate.pressed.emit()
					break
			expect(file.filter_codes().is_empty(),"deselecting restores full candidate set")
	press(desk,"Field tools")
	press(desk,"Laboratory")
	expect(desk.mode=="terminal" and desk._tab=="lab","secondary Lab entry")
	desk._return_to_book()
	expect(desk.mode=="journal" and desk._tab=="tools","return from Lab to prior page")
	press(desk,"Case")
	var original=false
	for l:Label in desk.find_children("*","Label",true,false):
		if l.is_visible_in_tree() and l.text==data.first_task:original=true
	expect(original,"opening lead persists after collecting a different record")
	desk.queue_free()
	await process_frame
	await check_lab(generator)
	for map in range(4):
		await check_plan(generator.from_code(assignments[map][0]))
	print("CASEBOOK 015 ",checks," checks, ",failures.size()," failures")
	quit(0 if failures.is_empty() else 1)

func check_lab(generator) -> void:
	var c:Dictionary={}
	for i in range(1,80):
		var candidate:Dictionary=generator.build_case(0,1,i,0)
		if candidate.get("structure","")=="blood" and generator.validate(candidate).is_empty():
			c=candidate
			break
	expect(not c.is_empty(),"lab case fixture")
	if c.is_empty():return
	var f=load("res://scripts/cases/case_file.gd").new(c)
	var sample:Dictionary={}
	for e:Dictionary in c.evidence:
		f.collect(e.id,e.room,1.0)
		f.mark_read(e.id)
		if e.kind=="sample" and not f.references(f.trace_kind(e.id)).is_empty():sample=e
	if sample.is_empty():
		for e:Dictionary in c.evidence:
			if e.kind=="sample":sample=e;break
	expect(not sample.is_empty(),"physical sample in lab case")
	if sample.is_empty():return
	var possible:Dictionary=f.possible_from_read_records()
	for p:Dictionary in c.persons:
		expect(f.read_record_reason(p.id).is_empty()==(possible.has("?") or possible.has(p.id)),"list and signed source reasons agree "+p.id)
	var desk=load("res://scripts/cases/case_journal.gd").new()
	desk.setup(f)
	root.add_child(desk)
	desk.open_desk("journal",sample.id)
	await process_frame
	press(desk,"Open Laboratory")
	expect(desk._tab=="lab" and desk._trace==sample.id,"Lab selects the actual sample from Evidence")
	press(desk,TranslationServer.translate("journal.process"))
	var target:Dictionary={}
	for p:Dictionary in c.persons:
		if f.references(f.trace_kind(sample.id)).has(p.id):target=p;break
	expect(not target.is_empty(),"matching type of staff reference is present")
	if not target.is_empty():
		var compared:=false
		for b:Button in desk.find_children("*","Button",true,false):
			if not b.is_visible_in_tree() or b.text!=TranslationServer.translate("journal.compare"):continue
			for label:Node in b.get_parent().get_children():
				if label is Label and label.text==target.name:
					b.pressed.emit()
					compared=true
					break
			if compared:break
		expect(compared and not f.lab_results.is_empty(),"per-person reference comparison")
		press(desk,"Open profile · "+String(target.name))
		expect(desk._tab=="podezreli" and desk._person==target.id,"Lab opens the correct dossier")
		press(desk,"Open statements")
		expect(desk._tab=="vyslech" and desk._person==target.id,"profile preserves identity in Statements")
	desk.queue_free()
	await process_frame

func check_plan(data: Dictionary) -> void:
	var hospital:bool=data.pavilion=="prijem"
	var site = load("res://scripts/cases/"+("original_case_hospital" if hospital else "case_level")+".gd").new()
	root.add_child(site)
	site.setup_case(data)
	await site.build_async(func(_p:float,_s:String):pass)
	var actor:=Node3D.new()
	site.add_child(actor)
	actor.global_position=site.spawn.origin
	var plan=load("res://scripts/cases/field_plan.gd").new()
	root.add_child(plan)
	plan.survey(site,actor)
	expect(plan.current>=0,"spawn is on built plan "+data.code)
	if hospital:
		expect(plan.key_stations.is_empty(),"no unused facilities keys in original hospital")
	else:
		expect(plan.key_stations.size()==site.pickup_nodes.size() and not plan.key_stations.is_empty(),"register matches installed tagged pickups "+data.code)
		for item:String in site.pickup_nodes:
			expect(plan.key_stations.has(item),"register contains actual pickup "+item+" "+data.code)
		var described:=false
		for i in plan.names.size():
			var directions:String=plan.directions(i)
			if not directions.contains("Locked passage"):continue
			for item:String in plan.key_stations:
				if directions.contains(plan.key_stations[item]) and directions.contains("tag"):
					described=true
		expect(described or plan.missing_key_at.is_empty(),"required gates indicate where to find their keys "+data.code)
	print("PLAN ",data.code," rooms ",plan.names.size()," required locations ",plan.key_stations," locked doorways ",plan.missing_key_at.size())
	plan.queue_free()
	site.queue_free()
	await process_frame
