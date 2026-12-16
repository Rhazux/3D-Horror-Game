extends RefCounted
## N8. The service recording is separate from the independent case evidence.
const V3:=preload("res://scripts/cases/nc_gen_v3.gd")
const V4:=preload("res://scripts/cases/nc_gen_v4.gd")
const V7:=preload("res://scripts/cases/nc_gen_v7.gd")
const NG:=preload("res://scripts/cases/nc_generator.gd")
const Tape:=preload("res://scripts/cases/ap2_tape.gd")
const INDEX:=[
	["ward","Shift handover","Which page covers the linen delivery?","The closing page","The following page","The slip was filed with a call, not a delivery. Check the duty book.","The night book rolls over at midnight. The page number follows the date of arrival.","The night book stays open through the small hours. A new page starts at six.","Departure before 01:00 confirmed by the van seal.","Only one round passed the ward gate. The porter copied the arrival to the left margin.","The round punched the same mark at Room 104 and the ward gate.",[3,4],1],
	["bell","Call bell test","Which bed sent the test call?","Bed I","Bed II","One bell reset itself. The test nurse never touched a switch.","Bed I uses a spring reset. Bed II has a manual latch.","Bed II uses a spring reset. Bed I has a manual latch.","Both indicators drew power until the test ended.","Reset checks used the installed pair. No lamp was replaced.","One switch returns freely. The second catches until pressed.",[4],0],
	["wash","Laundry desk","Which bag did the porter describe?","Bag 18","Bag 81","Two visiting bags carry the same paper number.","Bag 18 has a puncture through its fabric. Bag 81 is intact.","Bag 81 has a puncture through its fabric. Bag 18 is intact.","The paper labels were pinned on at the same time.","No repairs or replacement tags between arrival and collection.","The pin went through both labels. Only one bag has a matching hole.",[3],1],
	["intercom","Intercom test","Which kit held the test reel when the slip was stamped?","Kit A","Kit B","Both blue cases went out and came back. A projectionist asked which to use.","","","","","",[4,9,10,15,20],0],
	["booth","Sightline test","What could be read from the booth?","The projection itself","A reflection only","The shutter fell before a word appeared on the test slide.","Both viewing slots stayed shuttered. A polished nameplate faced the screen.","Both viewing slots stayed shuttered. A polished nameplate faced the screen.","The letters on the slide read normally from the stalls.","The back of the slide is opaque. No second projector was in use.","The shutter cuts the direct line. A bright line runs across the brass.",[3,5],1],
	["reel","Rewind check","Was the reel ready for projection?","Ready to project","Needs rewinding","The last operator left a white mark in the inspection window.","The white cross is on the tail. Thread from the plain leader.","The white cross is on the leader. The opposite tail is plain.","The same stock number is visible on the log and the uncut strip.","The indicator shows the end that comes off first.","The window frames only the outside turn. There is no splice.",[3,4],1],
	["ramp","Loading line","What had cleared when the radio opened?","The weighing station","The delivery van","The release was entered before the engine stopped.","The desk release clears a weighing. The gate stamps departures separately.","The desk release clears a weighing. The gate stamps departures separately.","The gate log has no departure before the line closed.","The two seals in the cage match the paired scale tickets for that van.","One departure stamp is visible on the ramp copy. It follows the radio check.",[4],0],
	["seal","Returns desk","Where was the parcel going?","Return desk","Delivery rack","Two names appear on opposite faces of the same parcel.","Red string marks an outward delivery. White goes back to the sender.","Red string marks a return. White goes to the delivery rack.","The sender label is on the upper face.","No new string issued since the cart was sealed.","One loop is tied through the red card. The white card has no hole.",[4],1],
	["counter","Scale dictation","How many different bags reached the scale?","Two","Three","Three weights appear on the roll. There is a gap before the second.","A torn bag can be reweighed only with the same temporary tag.","A torn bag can be reweighed only with the same temporary tag.","The same tag appears on the first two impressions.","Three impressions. The last has a different seal.","Only two unique tag punches can be lifted from the carbon.",[2],0],
	["choir","Choir rehearsal","Did the gallery have a direct view of the latch?","Direct view","Sound only","A rehearsal picked up a latch below the choir.","The solid screen was closed for the whole rehearsal.","The screen was folded back for the whole rehearsal.","The singer stayed on the marked step. The microphone was fixed.","The slot was below eye level. Check the side of the nave.","At the marked step the closed screen cuts across the doorway. With it folded, the latch is visible.",[2,3],1],
	["keys","Vestry inventory","Which key was handed back?","Gallery","Vestry","A key went back inside a folded sheet of music.","The gallery key has a square hole. The vestry key has a round hole.","The gallery key has a round hole. The vestry key has a square hole.","The square and round punches were cut on different days.","There are no duplicate keys in the ledger.","Both keys are brass under their painted heads. Only one has a square hole.",[4],0],
	["hymn","Bell rehearsal","How many bells sounded before the singer asked “Like that?”","One","Two","The microphone recorded a second, softer sound.","A return from the stone wall repeats the same note.","A return from the stone wall repeats the same note.","The second bell is pitched lower than the first.","The two ropes reach separate clappers.","One bell resonates at the original note. The other produces a lower note.",[3,4,5],0]
]

static func build_case(map:int,diff:int,seed_v:int,attempt:int)->Dictionary:
	if map not in range(4) or diff not in range(4) or seed_v<0 or seed_v>=33554432 or attempt not in range(32):return {}
	var p:=V4.plan(map,diff,seed_v,attempt)
	p.key=[8,map,diff,seed_v,attempt]
	p.augment=augment
	p.route=0
	p.story=3*map+seed_v%3
	p.intercom=p.story==3
	p.participants=[]
	for cue in Tape.master(INDEX[p.story][0]).cues:
		if cue[2] in ["","V"]:continue
		var pid:String=Tape.Faces.ROLES[cue[2]]
		if not p.participants.has(pid):p.participants.append(pid)
	if p.method in ["clock","copy"]:p.method="chain"
	return V3.build_case(map,diff,seed_v,attempt,p)

static func augment(ctx:Dictionary,p:Dictionary)->void:
	V4.augment(ctx,p)
	var c:Dictionary=ctx.c
	var spec:Array=INDEX[p.story]
	var k:String=spec[0]
	var ref:="SR-"+str(c.code).sha256_text().left(9).to_upper()
	var flip:int=(int(c.seed)/3)%2 if spec[6]!=spec[7] else 0
	var rn:Dictionary=c.room_names
	c.gen_version=8
	c.code=NG.encode_code(c.map,c.diff,c.seed,c.attempt,8)
	c.atmosphere_seed=V3._h(p.key+["room tone"])
	c.record_scene=k
	c.sequence=p.story
	c.record_options=[{"id":"a","text":spec[3]},{"id":"b","text":spec[4]}]
	c.record_prompt=spec[2]
	c.questions.append("record")
	c.opening=spec[1]
	c.edge_type="latch" if p.intercom else "inspection"
	c.edge_label=c.edge_type
	c.final_method="light" if p.intercom else "read"
	c.final_task=spec[1]
	c.final_instruction="Test both catches with the flashlight on." if p.intercom else "Read the inspection record under the original tag."
	c.work_order=["entry","control","route_book","issue","transfer"] if p.intercom else ["entry","control","route_book"]
	c.field_questions={}
	c.leads={}
	c.route_graph={}
	c.property_prompt=spec[2]
	var room_list:Array=[["V","S","A","T","R"],["R","A","V","T","S"],["R","S","A","T","V"],["R","T","A","V","S"]][c.map]
	var inspect:String={"ward":"X","ramp":"X","choir":"X","booth":"S","seal":"L","counter":"R","keys":"R","wash":"T"}.get(k,"O")
	var tape_room:String={"ward":"R","ramp":"T","choir":"S","bell":"S","seal":"T","keys":"T","hymn":"T"}.get(k,"L")
	var reason:String=["Shift handover • ward recorder","Booth maintenance • sound test","Dispatch radio • retained call","Choir practice • rehearsal copy"][c.map]
	var docs:=[
		["Service envelope",spec[5],"The operator kept the line check with the shift register. Collect the original tape in "+rn[tape_room]+"."],
		["Working instructions",spec[6+flip],spec[8]],
		["Custody register",spec[9],"Inspection filed at "+rn[inspect]+". Check what the operator could actually tell from the recording."]]
	if p.intercom:
		var times:=["22:10","22:00","22:06"]
		c.inventory_change=times[(int(c.seed)/3)%3]
		docs[0][1]+=" Both had a label for issue and a counterfoil for return. No colour code."
		docs[1]=["Stores allocation","Original rack list   /   Kit A • H7   /   Kit B • K4. Both cases blue.",
			"Amended from %s inclusive, service clock A. Whole cases exchanged. Kit A • K4   /   Kit B • H7."%c.inventory_change]
		docs[2]=["Service log • A","Only test today. Short rising signal 22:05:28. Long falling signal 22:06:12.",
			"Reference clock A ran continuously. B drove both the time track and stamp without adjustment between signals."]
		docs.append(["Original stamp slip","TEST REEL   /   22:14 B. Only stamp for this test. Original attached to the uninterrupted line check.",
			"The tool chest was sealed before the first signal. Only the reel case was handled. It stayed shut with the projectionist until the end signal. No handover."])
		docs.append(["Inspection register","Two empty cases held for inspection. Original hinges wired before the test. Both wires still intact.",
			"H7 • three rivets. K4 • two rivets. Seal wires pass through case and catch. No refit or repair since. Inspect at %s and %s."%[rn.O,rn.X]])
	for i in docs.size():
		var id:String=c.work_order[i]
		var room:String=room_list[i]
		var doc:Array=docs[i]
		c.field_questions[id]=spec[2]
		c.leads[id]="Find %s in %s."%[doc[0],rn[room] if i>0 or c.map==0 else "the public hall"]
		c.route_graph[id]={"room":room,"cue":doc[0],"action":"read_both","needs":[]}
		V3._ev(ctx,id,"doc",room,"link",doc[0],ref+"    /    "+doc[1],doc[2],ref+id,[])
	c.first_task=c.leads.entry+" Check the other side for the location of the service tape."
	c.open=spec[5]+" "+c.open
	var reel:=Tape.new_tape(k,spec[1],ref)
	var label:String=ref+"   /   "+c.date+"   •   Original copy. "+reason+"."
	if p.intercom:label+=" Verified on the sleeve • Grace Turner, Oliver Hayes and the victim."
	V3._ev(ctx,"service_audio","tape",tape_room,"link",spec[1]+"   /   cassette",label,"Replay or read the transcript. Select a line or sound to keep a time-stamped excerpt in Evidence.",ref,[],{"recording":reel})
	c.route_graph.service_audio={"room":tape_room,"cue":spec[1],"action":"listen","needs":[]}
	for room:String in (["O","X"] if p.intercom else ["O"]):
		var id:="station_"+room
		var actual:String=room if p.intercom else inspect
		var token:="H7" if room=="O" else "K4"
		var count:=1+int((room=="O")!=bool((int(c.seed)/9)%2))
		var obs:String=spec[10]
		var extra:={}
		if p.intercom:
			obs=token+"   /   "+("Two stops. A distinct click at each." if count==2 else "One stop. A single click.")+" Original wire intact."
			extra={"fit_test":count,"stamp":token,"seal":true,"apparatus":"light","prompt":"Test the catch • flashlight on"}
		var title:String="Blue case • "+token if p.intercom else "Inspection slip"
		c.route_graph[id]={"room":actual,"cue":title,"action":c.final_method,"needs":[]}
		V3._ev(ctx,id,"doc",actual,"protokol",title,ref+"   /   "+obs,"Examined on site. Match against the custody register.",ref+room,[],extra)

static func validate(c:Dictionary)->Array:
	if int(c.get("gen_version"))!=8 or c.get("record_scene","")=="" or c.has("sync_info"):return ["Invalid dialogue file"]
	var errors:=V4.validate(c)
	for id in c.work_order+["station_O","service_audio"]:
		if c.evidence.filter(func(e):return e.id==id).size()!=1:errors.append("Missing "+id)
	var spec:Array=INDEX[int(c.sequence)]
	if spec[0]!=c.record_scene or Tape.master(c.record_scene).is_empty():errors.append("Invalid recording")
	if c.record_scene=="intercom":
		var cases:Array=c.evidence.filter(func(e):return e.has("fit_test"))
		if cases.size()!=2 or cases[0].fit_test==cases[1].fit_test:errors.append("Ambiguous closure")
	return errors

static func from_code(code:String)->Dictionary:
	var d:=NG.decode_code(code)
	if d.is_empty() or d.version!=8:return {}
	var c:=build_case(d.map,d.diff,d.seed,d.attempt)
	if c.is_empty() or not validate(c).is_empty():return {"error":"This code does not match a valid case file."}
	return c

static func generate_new(map:int,diff:int,seed_v:int,history:Dictionary={},log:Array=[],starter:=false)->Dictionary:
	var recent:Array=history.get("recent",[])
	if not recent.is_empty() and recent[0].has("record_scene") and seed_v%4==3:
		return V7.generate_new(map,diff,seed_v,history,log,starter)
	var best:=seed_v
	var oldest:=-1
	for offset in 3:
		var candidate:=(seed_v+offset)%33554432
		var asset:String=INDEX[map*3+candidate%3][0]
		var distance:=recent.size()+1
		for i in recent.size():
			if recent[i].get("record_scene","")==asset:
				distance=i
				break
		if distance>oldest:
			best=candidate
			oldest=distance
	seed_v=best
	for attempt in 32:
		var c:=build_case(map,diff,seed_v,attempt)
		if not c.is_empty() and validate(c).is_empty():return c
		log.append("Rejected recording layout "+str(attempt))
	return V7.generate_new(map,diff,seed_v,history,log,starter)

static func evaluate(f,sources:Array)->Dictionary:
	var c:Dictionary=f.c
	var spec:Array=INDEX[int(c.sequence)]
	var answer:String=f.draft.get("record","")
	var idx:int=spec[12]
	var evidence:=Tape.quoted(f,"service_audio") if "service_audio" in sources else []
	var cues:Array=Tape.master(spec[0]).cues
	var spans:=evidence.map(func(row):return cues.find(row))
	var backed:bool=spec[11].all(func(i):return i in spans)
	# Equivalent observations from this same microphone never count as a second original.
	if spec[0]=="ramp":backed=4 in spans or (2 in spans and 6 in spans)
	if spec[0]=="bell":backed=4 in spans or (2 in spans and 3 in spans)
	if spec[0]=="booth":backed=3 in spans or 5 in spans
	var why:String=spec[6]+ " "+spec[10]
	var needed:=["control","station_O"]
	if spec[0]=="intercom":
		var original:bool=c.inventory_change>"22:06"
		var double_h:bool=int(f.ev("station_O").fit_test)==2
		idx=int(original!=double_h)
		var request:bool=5 in spans or 7 in spans
		var clock_link:bool=4 in spans and 20 in spans
		var in_case:bool=9 in spans and 10 in spans
		var stamped:bool=15 in spans or (13 in spans and 16 in spans)
		backed=request and clock_link and in_case and stamped
		needed.append_array(["route_book","issue","transfer"])
		why="The two signals agree on the clock difference. The single stamp falls at 22:06 on A. The recorded closure and confirmation belong to the same reel. %s had two stops. Apply the list in force at that instant. This does not establish guilt."%("H7" if double_h else "K4")
		if "station_X" in sources:needed[1]="station_X"
	else:
		var variation:=int(spec[6]!=spec[7] and (int(c.seed)/3)%2==1)
		idx=idx^variation
		why=spec[6+variation]+" "+spec[10]
	for id in needed:
		if id not in sources or not f.has(id) or (id in c.work_order and not f.inquiry.get("backs",{}).has(id)):backed=false
	var expected:String=["a","b"][idx]
	var grade=f.ST_EMPTY if answer=="" else (f.ST_WRONG if answer!=expected else (f.ST_OK if backed else f.ST_WEAK))
	if not backed:why+=" The attached excerpts and originals leave a gap. Check the original source, its timing and the physical observation together."
	return {"key":"record","name":spec[2],"answer":answer,"answer_text":f.answer_text("record",answer),"truth_text":spec[3+idx],
		"state":grade,"source_ids":sources.duplicate(),"why":why,"decisive":[]}
