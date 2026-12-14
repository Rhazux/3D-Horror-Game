extends RefCounted
## N??5 keeps the cast and hypotheses of the county register. The second
## investigation concerns the property itself. No proof reads the case key.
const V4:=preload("res://scripts/cases/nc_gen_v4.gd")
const V3:=preload("res://scripts/cases/nc_gen_v3.gd")
const NG:=preload("res://scripts/cases/nc_generator.gd")
const FILE:="case_history_v5.json"
const LIMIT:=24
const MEMORY:=16
const LOCAL:=[
	["Ward handover","linen count","supper round","night bell","linen porter","charge nurse"],
	["Projection log","matinee exit","reel change","last credits","usher","projectionist"],
	["Despatch register","first van","sorting break","last collection","driver","sorting clerk"],
	["Parish register","choir arrival","organ rehearsal","vestry lock-up","verger","organist"]
]

static func plan(map:int,diff:int,seed_v:int,attempt:int) -> Dictionary:
	var p:=V4.plan(map,diff,seed_v,attempt)
	p.key=[5,map,diff,seed_v,attempt]
	p.augment=augment
	# The original issue ledger describes the object in full. Never put
	# the new deduction in a case which already gives that answer away.
	p.kind="" if p.method=="copy" else ["order","revision","sources","","",""][V4.roll(p.key,"property",6)]
	if p.kind!="":p.route=0 if V4.roll(p.key,"link",2)==0 else 3
	return p

static func build_case(map:int,diff:int,seed_v:int,attempt:int) -> Dictionary:
	if map not in range(4) or diff not in range(4) or seed_v<0 or seed_v>=33554432 or attempt not in range(32):return {}
	return V3.build_case(map,diff,seed_v,attempt,plan(map,diff,seed_v,attempt))

static func from_code(code:String) -> Dictionary:
	var d:=NG.decode_code(code)
	if d.is_empty() or d.version!=5:return {}
	var c:=build_case(d.map,d.diff,d.seed,d.attempt)
	if c.is_empty() or not validate(c).is_empty():return {"error":"This code does not match a valid case file."}
	return c

static func augment(ctx:Dictionary,p:Dictionary)->void:
	V4.augment(ctx,p)
	var c:Dictionary=ctx.c
	c.gen_version=5
	c.code=NG.encode_code(c.map,c.diff,c.seed,c.attempt,5)
	if p.kind=="":
		if c.diff==0 and c.structure=="witness" and c.trail=="dated":
			for e:Dictionary in ctx.ev.duplicate():
				if e.id in ["neuplna","absent"]:ctx.ev.erase(e)
		return
	c.trail=p.kind
	c.case_channels.proof=p.kind
	c.structures.append(p.kind)
	var terms:Array=LOCAL[c.map]
	var doc:Dictionary=ctx.ev.filter(func(e):return e.id=="predmet")[0]
	var key:Array=p.key
	var family:String=p.kind
	var target:String=c.truth.item
	var opts:Array=V3._shuf(c.items_list,key+["display"])
	var other:Array=opts.filter(func(x):return x.id!=target)
	var text:={}
	for choice:Dictionary in opts:text[choice.id]=choice.text
	var ticket:="%s-%02d"%[["W","P","Q","V"][c.map],12+V4.roll(key,"serial",78)]
	doc.title="Property examination  ·  "+ticket
	doc.front="The object sealed under %s was recovered in %s. The blood and the impression match the medical report. Its description was water-damaged."%[ticket,c.room_names[c.truth.place]]
	var hint:=""
	var records:=[]
	var marker:={"t":"file_anchor","family":family,"ref":ticket}
	match family:
		"order":
			var events:=["opening",terms[1],terms[2],terms[3],"closure"]
			var index:int=1+V4.roll(key,"interval",2)
			var rows:=[]
			var pool:=other.duplicate()
			for i in 4:
				var entry:String=target if i==index else pool.pop_back().id
				rows.append({"start":events[i],"finish":events[i+1],"id":entry})
			var table:=PackedStringArray()
			for row:Dictionary in V3._shuf(rows,key+["rows"]):table.append("%s → %s   /   %s"%[row.start,row.finish,text[row.id]])
			doc.back="The object was sealed at the red signal. The watch had stopped. Check the sequence, not the clock."
			marker.event="red signal"
			records=[
				["Continuity sheet", "Exactly one item occupied the tray in each interval.\n"+"\n".join(table), "All four intervals run consecutively from opening to closure.",{"t":"intervals","rows":rows}],
				["Note from the "+terms[4],"I had finished the %s before I heard the red signal."%events[index],"My watch stopped earlier that evening.",{"t":"earlier","event":"red signal","bound":events[index]}],
				["Note from the "+terms[5],"The red signal sounded while I was still waiting for the %s."%events[index+1],"I logged events as they happened, without time readings.",{"t":"later","event":"red signal","bound":events[index+1]}]]
			c.property_result="The signal came after %s and before %s. The continuity sheet lists only %s between them."%[events[index],events[index+1],text[target]]
			hint="Which interval lies between the two observations? Match that interval to the single item on the tray."
		"revision":
			var accepted:=V4.roll(key,"accepted",2)==1
			var initial:String=other[0].id if accepted else target
			var updated:String=target if accepted else other[0].id
			var seal:=12+V4.roll(key,"sealed",48)
			marker.serial=seal
			doc.back="Sealed at entry %d. Use the schedule in force then. Entries run consecutively, even when the clock is out."%seal
			var receipt:=seal+(-1 if accepted else 1)*(1+V4.roll(key,"margin",5))
			records=[
				["Schedule A","Original allocation for %s   /   %s."%[ticket,text[initial]],"Valid until a replacement is acknowledged by the recipient.",{"t":"initial","id":initial,"edition":"A"}],
				["Amendment B","Replace line %s of A with %s."%[ticket,text[updated]],"Cancel A only on receipt of B. The drafting time has no effect.",{"t":"change","id":updated,"edition":"B","prior":"A"}],
				["Recipient’s counterfoil","Entry %d   /   I received amendment B for %s and cancelled the earlier entry."%[receipt,ticket],"Signed by the %s. The number is the receipt entry, not the date of drafting."%terms[5],{"t":"receipt","edition":"B","serial":receipt}]]
			c.property_result="B was received at entry %d. At sealing (entry %d), schedule %s applied, assigning %s."%[receipt,seal,"B" if accepted else "A",text[target]]
			hint="Compare the receipt entry with the sealing entry. Was the original schedule still in force?"
		"sources":
			var left:=V3._shuf([target,other[0].id],key+["first"])
			var right:=V3._shuf([target,other[1].id],key+["second"])
			doc.back="Two people saw the object before sealing. Neither could identify it alone. Establish what each actually observed."
			var quote:="Either %s or %s."%[text[left[0]],text[left[1]]]
			records=[
				["Desk circular","The incident summary says, “%s”"%quote,"Transcribed from account F. The clerk was away and saw nothing.",{"t":"account","from":"F","options":left,"original":false}],
				["Account F · "+terms[4],"I saw it from the side. "+quote,"Original signed statement. I had no view of the top.",{"t":"account","from":"F","options":left,"original":true}],
				["Account K · "+terms[5],"From above the outline could only be %s or %s."%[text[right[0]],text[right[1]]],"Original statement taken separately before the circular arrived.",{"t":"account","from":"K","options":right,"original":true}]]
			c.property_result="The circular repeats F, so it adds no witness. F and K are independent. Only %s fits both accounts."%text[target]
			hint="Trace the circular back to its source. Which object fits both independent first-hand accounts?"
	doc.facts=[marker]
	doc.front+="  See reverse."
	doc.back+="  File "+ticket+"   /   "+terms[0]+"."
	c.property_prompt=hint
	c.links.append(hint)
	for i in records.size():
		var rec:Array=records[i]
		var fact:Dictionary=rec[3]
		fact.ref=ticket
		fact.family=family
		V3._ev(ctx,"record_"+str(i),"doc","",["link","rozpis","protokol"][i],str(rec[0])+"  ·  "+ticket,
			terms[0]+"  /  "+ticket+"\n"+rec[1],rec[2],"signed_"+str(i),[fact])

static func validate(c:Dictionary) -> Array:
	var errors:=V4.validate(c)
	if not c.has("property_prompt"):return errors
	var required:=["predmet","record_1","record_2"]
	if c.trail!="sources":required.append("record_0")
	for id:String in required:
		var subset:Array=c.evidence.filter(func(e):return e.id!=id)
		var choices:={}
		for row:Array in V3.solve(c,subset):choices[row[1]]=true
		if choices.size()<2:errors.append("Bypass without "+id)
	return errors


static func entry(c: Dictionary) -> Dictionary:
	var tactic := str(c.structure)+"/"+str(c.get("trail","historic"))
	var window := "corrected" if c.has("sync_info") else ("fixed" if c.known_facts.has("window") else "bounded")
	var room := str(c.map)+"/"+str(c.find_place)
	var key := [c.premise_id,c.truth.person,c.victim.name,room,c.truth.place,c.truth.item,tactic,window,c.get("composition",-1)]
	return {"key":JSON.stringify(key).sha256_text().left(24),"who":c.truth.person,"victim":c.victim.name,
		"premise":c.premise_id,"room":room,"object":c.truth.item,"method":c.structure,
		"proof":tactic,"time":window,"scene":int(c.get("composition",-1)),"code":c.code}

static func cost(e: Dictionary, history: Dictionary) -> int:
	var total := 0
	var weights := {"who":4,"victim":4,"premise":6,"room":3,"object":3,"method":6,"proof":8,"time":1,"scene":3}
	var index := 0
	for previous in history.get("recent",[]):
		if not previous is Dictionary: continue
		for field in weights:
			if e[field]!=previous.get(field):continue
			total += int(weights[field]) * (MEMORY-index)
			if index == 0 and field!="time": total += 1200
		index += 1
		if index>=MEMORY:break
	return total

static func load_history() -> Dictionary:
	var path := DataDir.p(FILE)
	for p in [path,path+".old"]:
		if not FileAccess.file_exists(p): continue
		var state: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
		if state is Dictionary and state.get("recent") is Array and state.get("seen") is Dictionary:
			return state
	return V4.load_history().duplicate(true)

static func remember(h: Dictionary,c: Dictionary) -> void:
	var e := entry(c)
	if h.recent.size() and h.recent[0] is Dictionary and h.recent[0].get("code")==c.code: return
	h.recent.push_front(e)
	if h.recent.size()>MEMORY: h.recent.resize(MEMORY)
	h.seen[e.key] = 1

static func push_history(c: Dictionary) -> void:
	var h := load_history()
	remember(h,c)
	var path := DataDir.p(FILE)
	var f := FileAccess.open(path+".new",FileAccess.WRITE)
	if not f: return
	f.store_string(JSON.stringify(h))
	f.flush()
	var ok := f.get_error()==OK
	f.close()
	if not ok: return
	if FileAccess.file_exists(path):
		if DirAccess.rename_absolute(path,path+".old")!=OK: return
	if DirAccess.rename_absolute(path+".new",path)!=OK and FileAccess.file_exists(path+".old"):
		DirAccess.rename_absolute(path+".old",path)

static func generate_new(map: int,diff: int,seed_v: int,history: Dictionary={},log: Array=[],starter: bool=false) -> Dictionary:
	# Score inexpensive candidates first. Validate in score order, never return an invalid fallback.
	var pool := []
	var fresh := 0
	var recent: Array = history.get("recent",[])
	for attempt in LIMIT:
		var c := build_case(map,diff,seed_v,attempt)
		if c.is_empty():
			log.append("layout rejected: %d" % attempt)
			continue
		var e := entry(c)
		var score := cost(e,history)
		if starter:
			if c.structure != "witness": score += 600
			if c.trail not in ["dated","receipt"]: score += 200
			if c.find_place != c.truth.place: score += 100
		if history.get("seen",{}).has(e.key): score += 1000000
		pool.append([score,c])
		if score < 1200: fresh+=1
		if starter:
			if score==0:break
		elif recent.is_empty() or (fresh>=2 and attempt>=5): break
	pool.sort_custom(func(a,b):return a[0]<b[0])
	for candidate: Array in pool:
		var c: Dictionary = candidate[1]
		var problems := validate(c)
		if not problems.is_empty():
			log.append("validation: "+str(problems))
			continue
		if candidate[0]>=1200:log.append("bounded choice: "+str(candidate[0]))
		return c
	return {}
