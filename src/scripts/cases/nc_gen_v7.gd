extends RefCounted
## N7 has its own seed domain. Never upgrade a decoded case in place.
const V6:=preload("res://scripts/cases/nc_gen_v6.gd")
const NG:=preload("res://scripts/cases/nc_generator.gd")
const V3:=preload("res://scripts/cases/nc_gen_v3.gd")
const V4:=preload("res://scripts/cases/nc_gen_v4.gd")
const TASKS:=[
	[["light","Trolley plate","Read the old stamp across the trolley plate."],["frame","Screen register","Photograph the frame through the viewing aperture."],["lift","Round card","Lift the loose carbon to check which round was signed."]],
	[["frame","Projection gate","Photograph the registration edge inside the gate."],["lift","Splice register","Lift the loose leader to expose the splice."],["light","Reel box","Read the pressed mark across the lid."]],
	[["lift","Cord return","Lift the loose end to expose the packing strip."],["light","Scale ticket","Read the impression below the tare entry."],["frame","Cage handover","Photograph the seal through the cage slot."]],
	[["lift","Binding guard","Lift the guard at the fold to expose the original edge."],["light","Choir register","Read the blind stamp below the rehearsal date."],["frame","Gallery frame","Photograph the mark through the opening in the screen."]]
]
const GUIDE:={"light":"1   Flashlight on   /   E inspect","frame":"4   Camera   /   E expose","lift":"5   Tweezers   /   E lift"}
const FLOW:=[
	["entry","control","route_book","transfer","index_card","issue"],
	["entry","route_book","issue","control","transfer","index_card"],
	["entry","route_book","transfer","control","issue","index_card"],
	["entry","control","issue","route_book","transfer","index_card"],
	["entry","route_book","transfer","index_card","control","issue"],
	["entry","route_book","control","transfer","index_card","issue"]
]

static func build_case(map:int,diff:int,seed_v:int,attempt:int)->Dictionary:
	if map not in range(4) or diff not in range(4) or seed_v<0 or seed_v>=33554432 or attempt not in range(32):return {}
	var p:=V4.plan(map,diff,seed_v,attempt)
	p.key=[7,map,diff,seed_v,attempt]
	p.augment=augment
	p.route=3 if V4.roll(p.key,"link",2) else 0
	if p.method=="copy":p.method="chain"
	p.training=false
	return V3.build_case(map,diff,seed_v,attempt,p)

static func augment(ctx:Dictionary,p:Dictionary)->void:
	V6.augment(ctx,p)
	var c:Dictionary=ctx.c
	c.gen_version=7
	c.code=NG.encode_code(c.map,c.diff,c.seed,c.attempt,7)
	var order:=V4.roll(p.key,"paper path",FLOW.size())
	var method:=V4.roll(p.key,"apparatus",3)
	var job:Array=TASKS[c.map][method]
	c.work_order=FLOW[order].duplicate()
	c.final_method=job[0]
	c.final_instruction=job[2]+"   "+GUIDE[job[0]]
	c.final_task=job[1]
	c.sequence=order
	c.first_task=c.field_questions.entry+" "+c.leads.entry
	for e:Dictionary in ctx.ev:
		if e.id=="index_card":
			e.back="Check the original at %s or %s. %s"%[c.room_names.O,c.room_names.X,c.final_instruction]
		if not e.get("seal",false):continue
		e.title=job[1]
		e.apparatus=job[0]
		e.prompt=GUIDE[job[0]]
		c.route_graph[e.id].action=job[0]
		c.route_graph[e.id].needs=c.work_order.duplicate()
		c.route_graph[e.id].cue=job[1]
		if job[0]!="light":e.front=e.front.replace("Under side light the end shows","The exposed end shows")
		if job[0]=="frame":e.back="Match the photographed edge to the container index. Use the inventory in force at the time."
		if job[0]=="lift":e.back="The loose cover is separate from the seal. Compare the exposed strip against the dated allocation."

static func validate(c:Dictionary)->Array:
	if c.get("gen_version")!=7 or c.get("final_method","") not in GUIDE:return ["Unsupported file format"]
	if not int(c.get("sequence",-1)) in range(FLOW.size()):return ["Invalid route"]
	if c.work_order!=FLOW[int(c.sequence)]:return ["Invalid record sequence"]
	var papers:={}
	for e:Dictionary in c.evidence:
		if e.id in papers:return ["Duplicate record"]
		papers[e.id]=e
	var rooms:={}
	for id in c.work_order+["station_O","station_X"]:
		if not id in papers or not id in c.route_graph:return ["Missing source"]
		var rec:Dictionary=papers[id]
		if rec.front.strip_edges()=="" or rec.back.strip_edges()=="" or rec.room not in c.room_names:return ["Incomplete source"]
		if rec.room in rooms:return ["Missing field sector"]
		rooms[rec.room]=true
		if id in c.work_order:continue
		if rec.get("apparatus","")!=c.final_method or c.route_graph[id].needs!=c.work_order:return ["Apparatus mismatch"]
	return V6.validate(c)

static func from_code(code:String)->Dictionary:
	var d:=NG.decode_code(code)
	if d.is_empty() or d.version!=7:return {}
	var c:=build_case(d.map,d.diff,d.seed,d.attempt)
	if c.is_empty() or not validate(c).is_empty():return {"error":"This code does not match a valid case file."}
	return c

static func generate_new(map:int,diff:int,seed_v:int,history:Dictionary={},log:Array=[],starter:=false)->Dictionary:
	if starter and map==1 and diff==0 and history.get("recent",[]).is_empty():
		return V6.from_code("N216-AAAAA-A")
	var pool:=[]
	var recent:Array=history.get("recent",[])
	for attempt in V6.LIMIT:
		var c:=build_case(map,diff,seed_v,attempt)
		if c.is_empty():continue
		var record:=V6.entry(c)
		var penalty:=V6.cost(record,history)
		if history.get("seen",{}).has(record.key):penalty+=1000000
		for i in mini(5,recent.size()):
			if recent[i].get("apparatus")==c.final_method:penalty+=6000 if i==0 else 35
			if recent[i].get("sequence")==c.sequence:penalty+=4200 if i==0 else 45
		if starter and c.structure!="witness":penalty+=600
		pool.append([penalty,attempt,c])
		if recent.is_empty() and not starter:break
		if attempt>=6 and penalty<1200:break
	pool.sort_custom(func(a,b):return a[1]<b[1] if a[0]==b[0] else a[0]<b[0])
	for candidate in pool:
		var errors:=validate(candidate[2])
		if errors.is_empty():return candidate[2]
		log.append("Rejected layout %s"%str(errors))
	for attempt in range((pool[-1][1]+1 if not pool.is_empty() else 0),V6.LIMIT):
		if pool.any(func(v):return v[1]==attempt):continue
		var c:=build_case(map,diff,seed_v,attempt)
		if not c.is_empty() and validate(c).is_empty():return c
	return {}
