extends RefCounted
## N9 keeps case construction independent of profile, equipment and the player's route.
const V3:=preload("res://scripts/cases/nc_gen_v3.gd")
const V4:=preload("res://scripts/cases/nc_gen_v4.gd")
const Memory:=preload("res://scripts/cases/nc_gen_v6.gd")
const NG:=preload("res://scripts/cases/nc_generator.gd")
const Tape:=preload("res://scripts/cases/ap2_tape.gd")
const Stories:=preload("res://scripts/cases/night_catalogue.gd")
const Ledger:=preload("res://scripts/cases/night_history.gd")
const Senses:=preload("res://scripts/cases/night_senses.gd")
const EPOCH:=21*3600

static func build_case(map:int,diff:int,seed_v:int,attempt:int,watch:=false)->Dictionary:
	if map not in range(4) or diff not in range(4) or seed_v<0 or seed_v>=33554432 or attempt not in range(32):return {}
	var p:=V4.plan(map,diff,seed_v,attempt)
	p.key=[9,map,diff,seed_v,attempt]
	p.augment=augment
	p.watch=watch
	p.story=3*map+V3._h(p.key+["line"])%3
	p.other=V3._h(p.key+["physical state"])%2==1
	p.spec=Stories.file(p.story,p.other)
	p.participants=[]
	for cue in Tape.master(p.spec.asset).cues:
		if cue[2]=="":continue
		var pid:String=Tape.Faces.ROLES[cue[2]]
		if not p.participants.has(pid):p.participants.append(pid)
	# Absolute seconds from civil midnight, including the following day.
	p.call=V3._h(p.key+["mic"])%2280+21*3600+600
	if p.story==0:p.call=22*3600+9*60+2
	if p.story==2:p.call=86400+180
	var start:int=(86400+3600 if p.story==2 else 22*3600+3600)+60*(V3._h(p.key+["start"])%27)
	var length:int=[6,8,10,12,15][V3._h(p.key+["duration"])%5]*60
	p.interval=[start-EPOCH,start-EPOCH+length]
	# The original sync puzzle and the service line both label a clock B.
	# Until the devices are individually named keep these editions separate.
	if p.method=="clock":p.method="witness"
	if p.method=="copy" and p.route in [1,2]:p.route=3
	var c:=V3.build_case(map,diff,seed_v,attempt,p)
	if not c.is_empty():
		if watch:
			var plan:=preload("res://scripts/cases/night_travel.gd").new(c)
			if not plan.portals.has(c.find_place):return {}
			c.night.watch=Senses.prepare(c,plan)
		c.night.digest=fingerprint(c)
	return c

static func augment(ctx:Dictionary,p:Dictionary)->void:
	V4.augment(ctx,p)
	var c:Dictionary=ctx.c
	var s:Dictionary=p.spec
	c.gen_version=9
	c.code=NG.encode_code(c.map,c.diff,c.seed,c.attempt,9)
	if p.watch:c.code+="-P1"
	var ref:="SR-"+str(c.code).sha256_text().left(9).to_upper()
	c.record_scene=s.asset
	c.sequence=p.story
	c.record_options=[{"id":"a","text":s.options[0]},{"id":"b","text":s.options[1]}]
	if V3._h(p.key+["list"])%2==1:c.record_options.reverse()
	c.record_prompt=s.question
	c.questions.append("record")
	c.opening=s.title
	c.edge_type=s.asset
	c.edge_label=s.test[0]
	c.final_method=s.method
	c.final_task=s.test[0]
	c.final_instruction=Stories.METHODS[s.method]
	c.work_order=["entry","control","route_book"] if p.story%3!=1 else ["entry","route_book","control"]
	c.field_questions={}
	c.leads={}
	c.route_graph={}
	c.property_prompt=s.question
	var rn:Dictionary=c.room_names
	var reel:=Tape.new_tape(s.asset,s.title,ref)
	var offset:int=120 if p.story==0 else 0
	reel.wall_ms=(int(p.call)+offset)*1000
	reel.clock="Clock B"
	reel.verified_voices=true
	reel.precision_ms=1000
	var shift_day:=" • next day" if p.call>=86400 else ""
	var mic_list:Array=p.participants.map(func(pid):return ctx.pmap[pid].name)
	var label:String=ref+"   /   "+c.date+shift_day+" • "+rn[s.mic]+" • "+", ".join(mic_list)
	var sheet:="Original shift copy. The speaker check identifies both voices. "
	var docs:={
		"entry":["V" if c.map==0 else "R",s.title+" • duty note",s.hook,"Recorder in "+rn[s.mic]+". Compare "+s.rules[0]+" and "+s.movement[0]+"."],
		"control":[s.control,s.rules[0],s.rules[1],s.rules[2]],
		"route_book":[s.register,s.movement[0],s.movement[1],s.movement[2]+" Check "+rn[s.bench]+"."]}
	for id:String in c.work_order:
		var doc:Array=docs[id]
		c.field_questions[id]=s.question
		c.leads[id]="Find %s in %s."%[doc[1],"the public hall" if id=="entry" and c.map!=0 else rn[doc[0]]]
		c.route_graph[id]={"room":doc[0],"cue":doc[1],"action":"read_both","needs":[]}
		V3._ev(ctx,id,"doc",doc[0],"link",doc[1],ref+"    /    "+doc[2],doc[3],ref+id,[])
	c.first_task=c.leads.entry+" Check the other side for the recorder’s location."
	c.open=s.hook+" "+c.open
	if int(c.found_time)+EPOCH>=86400:
		c.report+=" The discovery was on the following calendar day."
		c.known+=" Times after midnight belong to the following day."
	V3._ev(ctx,"service_audio","tape",s.mic,"link",s.title+"   /   cassette",label,sheet+"Cite the relevant parts of this call. Speech can also be read in Transcript.",ref,[],{"recording":reel})
	c.route_graph.service_audio={"room":s.mic,"cue":s.title,"action":"listen","needs":[]}
	var extra:={"seal":true,"apparatus":s.method,"prompt":c.final_instruction,"experiment":s.asset,"setting":int(p.other)}
	c.route_graph.station_O={"room":s.bench,"cue":s.test[0],"action":s.method,"needs":[]}
	V3._ev(ctx,"station_O","doc",s.bench,"protokol",s.test[0],ref+"   /   "+s.test[1],"Observed on site. Attach the two signed records and cite the call.",ref+"-test",[],extra)
	chronology(ctx,p)

static func span(events:Array,who:String,a:int,z:int,where:String,activity:String,source:String)->void:
	events.append({"pid":who,"begin":a,"end":z,"place":where,"activity":activity,"source":source})

static func chronology(ctx:Dictionary,p:Dictionary)->void:
	var c:Dictionary=ctx.c
	var events:=[]
	var start:int=EPOCH+ctx.W[0]
	var stop:int=EPOCH+ctx.W[1]
	var call:int=p.call
	var s:Dictionary=p.spec
	var duty:={}
	var roster:={}
	var held:={}
	for e in ctx.ev:
		for fact in e.facts:
			if fact.t=="roster":roster.merge(fact.map,true)
			if fact.t in ["key_hold","key_return"]:
				held[fact.t+fact.person]=[int(fact.get("from",fact.get("at",0)))+EPOCH,e.id]
	for e in ctx.ev:
		for fact in e.facts:
			if fact.t not in ["alibi","group_alibi"]:continue
			for pid in fact.get("persons",roster.get(fact.get("group",""),[])):
				duty[pid]=[EPOCH+int(fact.from),EPOCH+int(fact.to),e.title,e.id]
	for person in c.persons:
		var pid:String=person.id
		var post:String=["A","S","R","L","T"][V3._h(p.key+[pid,"base"])%5]
		var begin:int=call-600-V3._h(p.key+[pid,"arrival"])%900
		span(events,pid,begin,call-300,post,person.role,"")
		if pid in p.participants:
			span(events,pid,call,call+28,s.mic,"Line check","service_audio")
		else:
			span(events,pid,call-90,call+90,post,"Duty round","")
		if duty.has(pid):
			var a:Array=duty[pid]
			span(events,pid,a[0],a[1],a[2],"Continuous attendance",a[3])
		elif pid==c.truth.person:
			span(events,pid,start,int(c.attack)+EPOCH+1,c.truth.place,"Attack","")
		else:
			var elsewhere:String="T" if post=="S" else "S"
			span(events,pid,start,stop,elsewhere,"Unconfirmed duty","")
		for action in ["key_hold","key_return"]:
			if not held.has(action+pid):continue
			var h:Array=held[action+pid]
			span(events,pid,h[0],h[0]+1,"R",action,h[1])
	span(events,"victim",start-120,int(c.attack)+EPOCH+1,c.truth.place,"Last call","hovor_obeti" if not c.known_facts.has("window") else "uvod")
	if s.asset=="round":
		if p.other:
			span(events,"nora",79792,79809,"X","Bed four","route_book")
			span(events,"relief",79765,79766,"V","Parcel","route_book")
		else:
			span(events,"nora",79765,79766,"V","Parcel","route_book")
			span(events,"nora",79829,79830,"X","Bed four","control")
	events.sort_custom(func(a,b):return a.begin<b.begin if a.begin!=b.begin else a.pid<b.pid)
	var motif:=[s.asset,c.structure,c.trail,str(p.other),c.truth.place]
	c.night={"events":events,"test":p.other,"call":call,"start":start,"end":stop,"cast":p.participants,
		"shape":"/".join(motif),"transfer":55 if p.story==0 and not p.other else 0}

static func fingerprint(c:Dictionary)->String:
	var records:=[]
	for e in c.evidence:
		records.append([e.id,e.room,e.title,e.front,e.back,e.get("recording",{}),e.get("setting",-1),e.get("apparatus",""),e.facts])
	if c.night.has("watch"):records.append(c.night.watch)
	var packed:=JSON.stringify([c.code,c.night.events,c.night.test,c.night.call,c.truth,c.victim,c.active_ids,c.record_prompt,c.record_options,records])
	# Use the same JSON numeric representation before and after restoring a save.
	return JSON.stringify(JSON.parse_string(packed)).sha256_text()

static func validate(c:Dictionary)->Array:
	if c.get("gen_version")!=9 or not c.has("night") or int(c.sequence) not in range(12):return ["Unknown shift"]
	var errors:=V4.validate(c)
	var night:Dictionary=c.night
	var s:=Stories.file(int(c.sequence),night.test)
	var seen:={}
	for e in c.evidence:
		if seen.has(e.id):errors.append("Duplicate source")
		seen[e.id]=e
	for id in ["entry","control","route_book","station_O","service_audio"]:
		if not seen.has(id):return ["Missing shift record "+id]
	if c.record_scene!=s.asset or int(c.sequence)/3!=int(c.map):errors.append("Wrong recording")
	var master:=Tape.master(s.asset)
	var rec:Dictionary=seen.service_audio.recording
	if rec.asset!=s.asset or rec.edit_sha!=master.sha[0] or rec.duration_ms!=master.ms:errors.append("Changed cut")
	if rec.wall_ms!=(int(night.call)+(120 if s.asset=="round" else 0))*1000:errors.append("Clock alignment")
	var last:={}
	var mic:=[]
	for ev in night.events:
		if ev.begin>=ev.end:errors.append("Empty interval")
		if ev.source!="" and not seen.has(ev.source):errors.append("Unknown source")
		if last.has(ev.pid):
			var prev:Dictionary=last[ev.pid]
			var lower:int=0 if prev.place==ev.place else 1
			if ev.pid=="nora":lower=int(night.transfer)
			if prev.end+lower>ev.begin:errors.append("Conflicting duties for "+ev.pid)
		last[ev.pid]=ev
		if ev.source=="service_audio":
			if ev.place!=s.mic or ev.begin!=night.call or ev.end*1000<night.call*1000+master.ms:errors.append("Unreachable speaker")
			mic.append(ev.pid)
	if not c.active_ids.all(func(pid):return last.has(pid)):errors.append("Missing duty")
	if not master.cues.all(func(row):return row[2]=="" or Tape.Faces.ROLES[row[2]] in mic):errors.append("Voice absent")
	if not str(seen.route_book.back).begins_with(s.movement[2]) or not str(seen.station_O.front).ends_with(s.test[1]):errors.append("Missing independent observation")
	if night.has("history") and (night.history.get("parent","")!=night.digest or night.history.get("seal","")!=Ledger.digest(night.history)):
		errors.append("Changed shift ledger")
	if c.code.ends_with("-P1")!=night.has("watch"):errors.append("Wrong watch edition")
	if night.has("watch"):
		var expected:=Senses.prepare(c,preload("res://scripts/cases/night_travel.gd").new(c))
		if Ledger.digest(night.watch)!=Ledger.digest(expected):errors.append("Invalid station check")
		if night.has("history") and not night.history.has("senses"):errors.append("Missing sensory log")
	if night.digest!=fingerprint(c):errors.append("Shift changed after issue")
	return errors

static func from_code(code:String)->Dictionary:
	var d:=NG.decode_code(code)
	if d.is_empty() or d.version!=9:return {}
	var c:=build_case(d.map,d.diff,d.seed,d.attempt,d.has("perception"))
	if c.is_empty() or not validate(c).is_empty():return {"error":"This code does not match a valid case file."}
	# Reading any already-issued N9 must always preserve the original file.
	var history:=Ledger.new().compile(c)
	if history.is_empty() and d.has("perception"):return {"error":"Could not verify the witness file."}
	if not history.is_empty():c.night.history=history
	return c

static func generate_new(map:int,diff:int,seed_v:int,history:Dictionary={},log:Array=[],starter:=false)->Dictionary:
	var recent:Array=history.get("recent",[])
	var best:={}
	var low:=2147483647
	for i in 64:
		var candidate:=(seed_v+i/32)%33554432
		var attempt:=i%32
		var code:=NG.encode_code(map,diff,candidate,attempt,9)+"-P1"
		if history.get("seen",{}).has(code):continue
		var idx:=3*map+V3._h([9,map,diff,candidate,attempt,"line"])%3
		if not recent.is_empty() and recent[0].get("record_scene","")==Stories.KEYS[idx]:continue
		var c:=build_case(map,diff,candidate,attempt,true)
		if c.is_empty():continue
		var entry:=Memory.entry(c)
		if recent.slice(0,5).any(func(old):return old.get("shape","")==entry.shape):continue
		# Compare meaning, not just different surnames and offsets on the clock.
		if not recent.is_empty() and recent[0].has("facets"):
			var prior:Array=recent[0].facets
			var changed:=0
			for axis in 5:changed+=int(prior[axis]!=entry.facets[axis])
			if changed<3 or (prior[3]==entry.facets[3] and prior[4]==entry.facets[4]):continue
		var price:=Memory.cost(entry,history)
		for j in mini(6,recent.size()):
			var prev:Dictionary=recent[j]
			if prev.get("fabric")==entry.fabric:price+=240*(6-j)
			if prev.get("round")==entry.round:price+=130*(6-j)
			if prev.get("apparatus")==entry.apparatus:price+=135*(6-j)
			if prev.get("post")==entry.post:price+=60*(6-j)
		price+=Senses.pick(c,"tie",120)
		if recent.size()>=2 and recent[1].get("record_scene")==c.record_scene:price+=220
		if starter and c.trail in ["relay","receipt"]:price+=100
		if price>=low:
			if i>=5 and not best.is_empty():break
			continue
		var faults:=validate(c)
		# Filter new dispatches only. Previously issued codes and archives must
		# still reconstruct their original facts, even if an old route is tight.
		if faults.is_empty():
			var plan:=preload("res://scripts/cases/night_travel.gd").new(c)
			faults.append_array(plan.schedule(c).errors)
		if not faults.is_empty():
			log.append(str(faults))
			continue
		var ledger:=Ledger.new()
		var history_data:=ledger.compile(c)
		if history_data.is_empty():
			log.append(str(ledger.issues))
			continue
		c.night.history=history_data
		best=c
		low=price
		if low<100 or i>=4:break
	if best.is_empty():return {"error":"No consistent night was available. The previous case is safe."}
	return best

static func evaluate(f,sources:Array)->Dictionary:
	var c:Dictionary=f.c
	var s:=Stories.file(int(c.sequence),c.night.test)
	var answer:String=f.draft.get("record","")
	var idx:=int(c.night.test)
	var cues:Array=Tape.master(s.asset).cues
	var spans:=Tape.quoted(f,"service_audio").map(func(row):return cues.find(row))
	var missing:=[]
	if "service_audio" not in sources or not s.quotes.all(func(group):return group.any(func(i):return i in spans)):
		missing.append("the relevant lines on the original call")
	for id in ["control","route_book","station_O"]:
		if id not in sources or not f.has(id) or (id in c.work_order and not f.inquiry.get("backs",{}).has(id)):missing.append(f.ev(id).title)
	var expected:String=["a","b"][idx]
	var grade=f.ST_EMPTY if answer=="" else (f.ST_WRONG if answer!=expected else (f.ST_OK if missing.is_empty() else f.ST_WEAK))
	var why:String=s.explanation+" This finding alone does not establish guilt."
	if not missing.is_empty():why+=" Missing support • "+", ".join(missing)+"."
	return {"key":"record","name":s.question,"answer":answer,"answer_text":f.answer_text("record",answer),"truth_text":s.options[idx],
		"state":grade,"source_ids":sources.duplicate(),"why":why,"decisive":[]}
