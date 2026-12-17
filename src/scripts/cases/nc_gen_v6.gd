extends RefCounted
## N??6. The issue register is independent of the attendance investigation.
## Print times are minutes on one service day. Bench tags are collected in either order.
const V4:=preload("res://scripts/cases/nc_gen_v4.gd")
const V3:=preload("res://scripts/cases/nc_gen_v3.gd")
const NG:=preload("res://scripts/cases/nc_generator.gd")
const FILE:="case_history_v6.json"
const LIMIT:=24
const MEMORY:=16
const LOCAL:=[
	["Ward 104 return card","The ward was locked before the card came back. A porter could still return a sealed trolley.","trolley","Ward returns","linen counterfoil"],
	["Last show cancelled","A ticket after closing. The service crew still used the block for a projector test. No public admission.","test reel","Rewind inventory","film leader"],
	["Two labels, one sack","One sack passed reception twice. A second label need not mean a second delivery.","dispatch bundle","Cage inventory","crimped tie"],
	["A repeated line","Two books repeat the same odd spelling. A copy is no second witness.","binding","Sacristy register","binding strip"]
]

static func build_case(map:int,diff:int,seed_v:int,attempt:int) -> Dictionary:
	if map not in range(4) or diff not in range(4) or seed_v<0 or seed_v>=33554432 or attempt not in range(32):return {}
	var p:=V4.plan(map,diff,seed_v,attempt)
	p.key=[6,map,diff,seed_v,attempt]
	p.augment=augment
	p.route=3 if V4.roll(p.key,"link",2) else 0
	if p.method=="copy":p.method="chain"
	p.training=(map==1 and diff==0 and seed_v==0 and attempt==0)
	if p.training:
		p.method="witness"
		p.route=0
		p.split=false
	return V3.build_case(map,diff,seed_v,attempt,p)

static func from_code(code:String) -> Dictionary:
	var d:=NG.decode_code(code)
	if d.is_empty() or d.version!=6:return {}
	var c:=build_case(d.map,d.diff,d.seed,d.attempt)
	if c.is_empty() or not validate(c).is_empty():return {"error":"This code does not match a valid case file."}
	return c

static func stamp(m:int)->String:
	return "%02d:%02d"%[m/60,m%60]

static func augment(ctx:Dictionary,p:Dictionary)->void:
	V4.augment(ctx,p)
	var c:Dictionary=ctx.c
	c.gen_version=6
	c.code=NG.encode_code(c.map,c.diff,c.seed,c.attempt,6)
	var key:Array=p.key
	var terms:Array=LOCAL[c.map].duplicate()
	var rn:Dictionary=c.room_names
	var mode:int=0 if p.training else V4.roll(key,"family",3)
	if not p.training and V4.roll(key,"overnight",4)==0:mode=3
	c.trail=["press","counter","duplicate","overnight"][mode]
	var openings:Array=[
		[["Patient transfer copy","A transfer sheet bears a ward stamp from a closed room. Was it reissued?"],["The missing laundry bag","The first bundle had two tags. Only one of the duplicates travelled back."]],
		[["Unnumbered test reel","A blank reel box was logged after closing. The projectionist says the numbers started again."],["A second key receipt","The box office retained two carbons for one collection. Was a second set really issued?"]],
		[["Broken run of labels","The acceptance numbers and leaf numbers drift apart. The postmaster suspects a missing delivery."],["A disputed return","A driver filed two receipts for one dispatch. Only one bears the receiver’s authority."]],
		[["The missing hymn sheets","The books jump several numbers. The sacristan denies losing any music."],["A borrowed signature","The vestry holds two receipts for one binding. The same initials appear on both."]]]
	if mode==3:
		terms[0]=["The midnight linen round","After the last reel","The night collection","A late bell"][c.map]
		terms[1]=["The trolley went back after midnight. The ward book still shows yesterday’s date.","A service can left after the last reel. The booth ledger uses one date for the whole shift.","The last van crossed midnight. Its manifest still bears the dispatch date.","The sexton closed the books at midnight. The bell register runs to dawn."][c.map]
	elif mode>0:
		terms[0]=openings[c.map][mode-1][0]
		terms[1]=openings[c.map][mode-1][1]
	var finish:=0 if p.training else V4.roll(key,"detail",3)
	c.edge_type=["notch","stripe","stud"][finish]
	c.edge_label=["cut edge","ink stripe","brass stud"][finish]
	c.opening=terms[0]
	c.case_channels.proof=c.trail
	c.structures.append(c.trail)
	var doc:Dictionary=ctx.ev.filter(func(e):return e.id=="predmet")[0]
	ctx.ev.erase(doc)
	var opts:Array=V3._shuf(c.items_list,key+["display"])
	var item:String=c.truth.item
	var alt:String=opts.filter(func(x):return x.id!=item)[0].id
	var text:={}
	for choice:Dictionary in opts:text[choice.id]=choice.text
	var ticket:="%s-%02d"%[["W","P","Q","V"][c.map],12+V4.roll(key,"slip",78)]
	var seal:="B%d"%(11+V4.roll(key,"seal",39))
	var spare:="B%d"%(52+V4.roll(key,"spare",38))
	if V4.roll(key,"route",2):
		var tmp:=seal
		seal=spare
		spare=tmp
	var family:String=c.trail
	var time:int=1326 if p.training else 1160+V4.roll(key,"cut",210)
	var offset:int=8 if p.training else [-11,-8,-6,6,8,11][V4.roll(key,"rate",6)]
	var change:int=1330 if p.training else time+(1+V4.roll(key,"amendment",5) if offset>0 else -V4.roll(key,"amendment",6))
	var observed:=time+offset
	var cutoff:=time>=change
	var print_value:=stamp(observed)
	var switch_value:="from "+stamp(change)+" house time, inclusive"
	var check_title:="Paired clock checks"
	var check_front:="House / press P. Power dip %s / %s. Test bell %s / %s."%[stamp(time-8),stamp(observed-8),stamp(time+14),stamp(observed+14)]
	var check_back:="The press ran steadily between checks. Register changes use house time. Convert the impression on the slip."
	var tag:="Press P"
	var question:="What time did the press stamp in house time?"
	var reasoning:="Press P read %s. The paired checks put the house clock at %s. The change took effect at %s."%[print_value,stamp(time),stamp(change)]
	if mode==1:
		time=21+V4.roll(key,"number",51)
		offset=2+V4.roll(key,"skip",6)
		observed=time+offset
		change=time+1+V4.roll(key,"switch",offset)
		cutoff=time>=change
		tag="Leaf"
		print_value=str(observed)
		switch_value="starting with accepted job %d"%change
		check_title="Spoilt leaves"
		check_front="Leaves 1 to %d were spoilt before opening. All later leaves were accepted in order."%offset
		check_back="Job 1 starts on the first good leaf. Changes are indexed by job, never by page."
		question="How many accepted jobs came before this leaf?"
		reasoning="Leaf %d was job %d after excluding %d spoiled leaves. The change began with job %d."%[observed,time,offset,change]
	elif mode==2:
		var tags:=V3._shuf(["Lime","Ash","Oak"],key+["authority"])
		cutoff=V4.roll(key,"original",2)==1
		observed=V4.roll(key,"source",2)
		offset=observed if cutoff else 1-observed
		change=1
		tag="Carbon copy"
		print_value=tags[observed]
		switch_value="only on a certified receipt"
		check_title="Counter-signature ledger"
		check_front="Carbon %s was countersigned. %s is the unsigned office copy. %s was void."%[tags[offset],tags[1-offset],tags[2]]
		check_back="Use the amendment only for the countersigned carbon. A duplicate bears the old allocation."
		question="Which carbon was certified by the receiver?"
		reasoning="The slip carries %s. Only %s was countersigned."%[print_value,tags[offset]]
	elif mode==3:
		var night:int=[1434,1439,1440,1441,1445][V4.roll(key,"midnight",5)]
		observed=int(night)%1440
		offset=18*60
		change=1440+V4.roll(key,"minute",4)
		cutoff=int(night)>=change
		tag="Night register"
		print_value=stamp(observed)
		switch_value="from "+stamp(change-1440)+" on the second calendar day, inclusive"
		check_title="Night register rule"
		check_front="Night duty runs from 18:00 to 06:00. The register keeps the starting date until relief."
		check_back="The amendment uses calendar days. Midnight starts the second day even on a page headed with yesterday’s date."
		question="Which calendar day does the night entry belong to?"
		reasoning="The %s entry belonged to the %s day of the shift. The amendment took effect at %s on day two."%[print_value,"second" if observed<offset else "first",stamp(change-1440)]
	var mark:=V4.roll(key,"notch",2)
	var order:=[item,alt]
	if (mark==1)!=cutoff:order.reverse()
	var locations:Array=[["V","S","A","T"],["R","S","V","L"],["R","T","A","L"],["V","T","A","L"]][c.map].duplicate()
	if not p.training:
		locations=locations.slice(0,1)+V3._shuf(locations.slice(1),key+["stations"])
	var remaining:=["V","R","S","A","L","T"].filter(func(role):return role not in locations)
	locations.append_array(V3._shuf(remaining,key+["delivery"]))
	var dispatch:="D%d"%(10+V4.roll(key,"receipt",77))
	var bin_id:="K%d"%(15+V4.roll(key,"compartment",82))
	var folder:String=["Porter’s handover","Projection call sheet","Cage handover","Vestry day book"][c.map]
	var crate:String=["Trolley index","Reel locker index","Bundle index","Binding index"][c.map]
	var symbol:String=c.edge_type
	var records:=[
		["entry",terms[0],terms[1]+"\n"+tag+"   /   "+print_value,"Block "+ticket+". Follow the return to "+rn[locations[2]]+". The check ledger is in "+rn[locations[1]]+".",{"t":"file_anchor","reading":observed}],
		["control",check_title,check_front,check_back,{"t":"calibration","value":offset}],
		["route_book","Return register","Block %s   /   Handover %s. Two sets came back. A signature only confirms receipt."%[ticket,dispatch],"Follow the handover at %s. The inventory is in %s."%[rn[locations[4]],rn[locations[3]]],{"t":"routing","dispatch":dispatch}],
		["issue",terms[3],"Original   /   Single %s: %s. Double %s: %s."%[symbol,text[order[0]],symbol,text[order[1]]],"Correction   /   Swap the two entries %s. The end mark on the %s identifies the set."%[switch_value,terms[2]],{"t":"allocation","items":order,"effective":change}],
		["transfer",folder,"Handover %s   /   Container %s."%[dispatch,bin_id],"The single object matching the wound and bearing the victim’s blood came from this container. Look up its seal at %s."%rn[locations[5]],{"t":"transfer","dispatch":dispatch,"bin":bin_id}],
		["index_card",crate,"Container %s   /   Seal %s."%[bin_id,seal],"Check the original %s in %s or %s. Use your flashlight to read the edge."%[terms[4],rn.O,rn.X],{"t":"index_card","bin":bin_id,"seal":seal}],

	]
	c.leads={}
	c.route_graph={}
	c.work_order=["entry","control","route_book","issue","transfer","index_card"]
	if not p.training and V4.roll(key,"order",2):
		c.work_order=["entry","route_book","transfer","index_card","control","issue"]
	c.field_questions={"transfer":"Which container was signed over?","index_card":"Which seal belongs to the container?","entry":terms[0]+" — what did the return actually record?","control":question,"route_book":"Which seal belongs to this block?","issue":"Which version of the inventory applied?"}
	for i in records.size():
		var rec:Array=records[i]
		var fact:Dictionary=rec[4]
		fact.merge({"family":family,"ref":ticket})
		V3._ev(ctx,rec[0],"doc",locations[i],"link",rec[1],ticket+"   /   "+rec[2],rec[3],"register_"+str(i),[fact])
		c.route_graph[rec[0]]={"room":locations[i],"cue":rec[1],"action":"read_both","needs":[]}
		c.leads[rec[0]]="Check %s for %s."%[rn[locations[i]],rec[1]]
	for room in ["O","X"]:
		c.route_graph["station_"+room]={"room":room,"cue":terms[4],"action":"light","needs":c.work_order.duplicate()}
		var relevant:bool=room==c.truth.place
		var token:String=seal if relevant else spare
		var index:int=mark if relevant else 1-mark
		V3._ev(ctx,"station_"+room,"doc",room,"protokol","Sealed "+terms[4],
			"%s   /   %s. Under side light the end shows a %s %s."%[rn[room],token,["single","double"][index],symbol],
			"Match the seal with the container index, then use the inventory in force. The mark identifies a set, not a person.",
			"edge_"+room,[{"t":"edge_mark","seal":token,"mark":index,"family":family,"ref":ticket}],{"seal":true,"edge_type":symbol})
	if c.map!=0:c.leads.entry="At the public hall counter, look for “"+str(terms[0])+"”."
	c.first_task=c.leads.entry
	c.property_prompt=question+" Compare the matching seal with both allocations."
	c.property_result=reasoning+" Handover %s led to %s. Seal %s had a %s %s. The %s list assigned %s. A receipt alone cannot establish who used it."%[dispatch,bin_id,seal,["single","double"][mark],symbol,"corrected" if cutoff else "original",text[item]]
	c.links.append(c.property_result)
	c.open=c.field_questions.entry+" "+c.open
	if c.map==1 and mode==0:
		# A cancelled public performance cannot also supply audience witnesses.
		for e in ctx.ev:
			for field in ["title","front","back"]:
				e[field]=_service_copy(e[field])
		for person in c.persons:
			for field in ["role","duty","relation"]:
				if person.has(field):person[field]=_service_copy(person[field])
			for i in person.get("statement",[]).size():person.statement[i]=_service_copy(person.statement[i])
		for i in c.links.size():c.links[i]=_service_copy(c.links[i])
		for field in ["report","original","known","story","reason","motive"]:c[field]=_service_copy(c.get(field,""))

static func _service_copy(line:String)->String:
	return line.replace("late showing","service test").replace("in view of the audience","in view of the test crew").replace("takings of the last showing","takings of the matinee").replace("Ushering in the stalls","Checking seats in the stalls")

static func validate(c:Dictionary)->Array:
	var errors:=V4.validate(c)
	for id:String in c.work_order+["station_"+c.truth.place]:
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
	var result:={"key":JSON.stringify(key).sha256_text().left(24),"who":c.truth.person,"victim":c.victim.name,
		"premise":c.premise_id,"room":room,"object":c.truth.item,"method":c.structure,
		"opening":c.opening,"site":str(c.map)+"/"+str(c.truth.place),"edge":c.edge_type,"proof":tactic,"time":window,"scene":int(c.get("composition",-1)),"code":c.code}

	if c.has("night"):
		result.shape=c.night.shape
		if c.night.has("watch"):
			var w:Dictionary=c.night.watch
			result.fabric=int(w.fabric)
			result.round=int(w.move)
			result.post=str(c.map)+"/"+w.post
			result.facets=[
				str(c.structure)+"/"+c.trail,
				str(w.move)+"/"+str(int(c.night.end)-int(c.night.start))+"/"+str(c.truth.place!=c.find_place),
				str(c.map)+"/"+str(c.find_place)+"/"+w.post,
				c.record_scene+"/"+str(c.night.test),
				c.final_method]
		result.key=c.code
	if c.has("record_scene"):result.record_scene=c.record_scene
	if c.get("gen_version") in [7,8,9]:
		result.apparatus=c.final_method
		result.sequence=c.sequence
	return result

static func cost(e: Dictionary, history: Dictionary) -> int:
	var total := 0
	var weights := {"opening":9,"site":2,"edge":4,"who":4,"victim":4,"premise":6,"room":3,"object":3,"method":6,"proof":8,"time":1,"scene":3}
	var index := 0
	for previous in history.get("recent",[]):
		if not previous is Dictionary: continue
		for field in weights:
			if e[field]!=previous.get(field):continue
			total += int(weights[field]) * (MEMORY-index)
			if index == 0 and field!="time": total += 1200 if field in ["method","opening","proof"] else 80
		index += 1
		if index>=MEMORY:break
	return total

static func _read_history(path:String)->Dictionary:
	if not FileAccess.file_exists(path):return {}
	var state:Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
	if state is Dictionary and state.get("recent") is Array and state.get("seen") is Dictionary:
		return state
	return {}

# A valid pending write may outlive a failed Windows rename. Accept just
# one appended entry. A stray file from another history must never win.
static func _extends_history(base:Dictionary, pending:Dictionary)->bool:
	if pending.is_empty() or pending.recent.is_empty():return false
	var item:Variant=pending.recent[0]
	if not item is Dictionary or str(item.get("code","")).is_empty() or str(item.get("key","")).is_empty():return false
	if not base.recent.is_empty() and base.recent[0] is Dictionary and base.recent[0].get("code","")==item.code:return false
	var expected:=base.duplicate(true)
	expected.recent.push_front(item)
	if expected.recent.size()>MEMORY:expected.recent.resize(MEMORY)
	expected.seen[item.key]=1.0 # JSON numbers have already been read back.
	return expected==pending

static func load_history() -> Dictionary:
	var path := DataDir.p(FILE)
	var state:=_read_history(path)
	if state.is_empty():state=_read_history(path+".old")
	if state.is_empty():state={"recent":[],"seen":{}}
	var pending:=_read_history(path+".new")
	return pending if _extends_history(state,pending) else state

static func remember(h: Dictionary,c: Dictionary) -> void:
	var e := entry(c)
	if h.recent.size() and h.recent[0] is Dictionary and h.recent[0].get("code")==c.code: return
	h.recent.push_front(e)
	if h.recent.size()>MEMORY: h.recent.resize(MEMORY)
	h.seen[e.key] = 1

static func _replace_history(src:String,dst:String)->bool:
	for delay in [0,2,8,24]:
		if delay:OS.delay_msec(delay)
		if DirAccess.rename_absolute(src,dst)==OK:return true
	return false

static func _stage_history(path:String,h:Dictionary)->bool:
	var f:=FileAccess.open(path,FileAccess.WRITE)
	if not f:return false
	var payload:=JSON.stringify(h)
	f.store_string(payload)
	f.flush()
	var ok:=f.get_error()==OK
	f.close()
	return ok and FileAccess.get_file_as_string(path)==payload

static func push_history(c: Dictionary) -> void:
	var h := load_history()
	var path := DataDir.p(FILE)
	# Keep the last readable history in place until the backup is verified.
	# In particular, never rotate a damaged main file over a valid backup.
	if not h.recent.is_empty():
		if not _stage_history(path+".old.tmp",h) or not _replace_history(path+".old.tmp",path+".old"):
			push_warning("Could not protect the previous dispatch history.")
			return
		if _read_history(path)!=h and (not _stage_history(path+".repair",h) or not _replace_history(path+".repair",path)):
			push_warning("Recovered dispatch history remains pending.")
			return
	remember(h,c)
	if not _stage_history(path+".new",h):
		push_warning("Could not verify the new dispatch history.")
		return
	if not _replace_history(path+".new",path):
		push_warning("Dispatch history rename deferred. The next read will check the pending entry.")

static func generate_new(map: int,diff: int,seed_v: int,history: Dictionary={},log: Array=[],starter: bool=false) -> Dictionary:
	# Score inexpensive candidates first. Validate in score order, never return an invalid fallback.
	if starter and map==1 and diff==0 and history.get("recent",[]).is_empty():
		var fixture:=build_case(1,0,0,0)
		if not fixture.is_empty() and validate(fixture).is_empty():return fixture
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
			if c.trail != "press": score += 200
			if c.find_place != c.truth.place: score += 100
		if history.get("seen",{}).has(e.key): score += 1000000
		pool.append([score,c])
		if recent.is_empty() or ["opening","method","proof"].all(func(k):return e[k]!=recent[0].get(k)):fresh+=1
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
		if not recent.is_empty():
			var selected:=entry(c)
			if ["opening","method","proof"].any(func(k):return selected[k]==recent[0].get(k)):
				log.append("bounded choice: "+str(candidate[0]))
		return c
	return {}
