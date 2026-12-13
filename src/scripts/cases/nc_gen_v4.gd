extends RefCounted
## N??4. The code names one case, not an instruction to reroll against a profile.
## The registry, legacy clock and deduction primitives belong to v3.
const V3 := preload("res://scripts/cases/nc_gen_v3.gd")
const NG := preload("res://scripts/cases/nc_generator.gd")
const FILE := "case_history_v4.json"
const LIMIT := 24
const MEMORY := 16
const PROPS := [
	["linen return", "blue laundry tally", "Ward linen counterfoils", "linen trolley"],
	["evening show", "perforated seat stub", "Box-office returns", "returns tray"],
	["outward dispatch", "registered-mail tab", "Dispatch counterfoils", "dispatch cage"],
	["choir practice", "folded hymn slip", "Choir attendance book", "hymn cabinet"]
]
# Extra premises share the same evidence grammar. Each first theory can be challenged.
const STORIES := [
	["linen", "The empty linen cart", "laundry supervisor", "A patient's coat went out in a load of sheets. {victim} had kept the duplicate manifest.", "The laundry returned a bundle with two different ward numbers sewn into the hem.", "{theory} had initialled the laundry round. The first inquiry never established who checked the cart back in.", "The two wards' books can now be reconciled."],
	["relief", "The relief list", "ward clerk", "{victim} found that the same relief shift was being paid to two different accounts.", "An old pay envelope turned up inside the duty register.", "The first inquiry blamed {theory} for collecting both envelopes, on the evidence of a single signature.", "The hospital reopened the pay dispute."],
	["matinee", "The second matinee", "booking clerk", "{victim} had counted more torn tickets than the house had sold.", "A second set of admissions was found behind the price board.", "The manager blamed {theory} for the shortage without checking the returns.", "The two performances were finally accounted for separately."],
	["print", "The borrowed print", "assistant projectionist", "{victim} recognised a missing film print under another distributor's label.", "An exchange receipt was found in the leader of the last reel.", "{theory} was seen with the empty can. Nobody checked when the print changed hands.", "The distributor recovered the original print."],
	["sack", "The blue return sack", "returns clerk", "{victim} had questioned why the same seal number appeared on two returned sacks.", "A duplicate receipt was found folded into a mailbag seam.", "The original inquiry stopped at {theory}, who had signed for one of the bags.", "The routes of both sacks were reconstructed."],
	["mileage", "The cancelled round", "dispatch clerk", "{victim} had found claims for a route cancelled months before.", "A driver returned the old route book with its carbon copies intact.", "The inquiry concentrated on {theory}, whose name was on the last mileage claim.", "The false mileage claims were reopened."],
	["hymns", "A name in the flyleaf", "choir librarian", "{victim} had identified a missing collection of hymnals in a dealer's catalogue.", "A buyer returned a book with the parish stamp still visible.", "{theory} was blamed for taking out the last box. The slip only recorded a loan.", "The surviving books went back to the parish."],
	["organ", "The silent stop", "organ scholar", "{victim} had found two invoices for a repair that was never done.", "The builder's ledger surfaced during restoration of the choir loft.", "The parish questioned {theory} about a signature on the first invoice and never examined the second.", "The trustees called in the original accounts."]
]

static func roll(key: Array, channel: String, n: int) -> int:
	return V3._h(key + [channel]) % n

static func plan(map: int, diff: int, seed_v: int, attempt: int) -> Dictionary:
	var key := [4, map, diff, seed_v, attempt]
	var stories: Array = V3.D.PREMISES.filter(func(p): return int(p.map) == map)
	for i in 2:
		var s: Array = STORIES[2*map+i]
		stories.append({"id":s[0],"title":s[1],"victim_role":s[2],"motive":s[3],"reason":s[4],
			"original":s[5],"consequence":s[6],"structures":["witness","chain","blood","copy","clock","moved"]})
	var premise: Dictionary = stories[roll(key,"premise",stories.size())]
	var allowed: Array = premise.structures.filter(func(s): return s in V3.DIFFS[diff].structures)
	if allowed.is_empty(): allowed = ["chain"]
	var method: String = allowed[roll(key,"proof",allowed.size())]
	var path := roll(key,"trail",4)
	var variant := roll(key,"composition",12)
	return {"key":key, "premise":premise,"method":method, "route":path, "composition":variant,
		"split":diff >= 2 and "moved" in premise.structures and roll(key,"split",3) != 0,
		"augment":augment}

static func build_case(map: int, diff: int, seed_v: int, attempt: int) -> Dictionary:
	if map not in range(4) or diff not in range(4) or seed_v < 0 or seed_v >= 33554432 or attempt not in range(32):
		return {}
	return V3.build_case(map,diff,seed_v,attempt,plan(map,diff,seed_v,attempt))

static func from_code(code: String) -> Dictionary:
	var d := NG.decode_code(code)
	if d.is_empty() or d.version!=4: return {}
	var c := build_case(d.map,d.diff,d.seed,d.attempt)
	if c.is_empty() or not validate(c).is_empty():
		return {"error":"This code does not match a valid case file."}
	return c

static func augment(ctx: Dictionary, options: Dictionary) -> void:
	var c: Dictionary = ctx.c
	var by_id := {}
	for e: Dictionary in ctx.ev: by_id[e.id] = e
	var path: int = options.route
	var key: Array = options.key
	var topic: Array = PROPS[c.map]
	# Physical traces in this edition are taken off the floor. Keep the
	# examiner's source and the visible collection surface consistent.
	if c.victim.role=="ward sister":c.victim.role="charge nurse"
	if c.structure=="blood":
		var exam:Dictionary=by_id.ohledani
		exam.front=String(exam.front).replace("There is someone else’s blood on the victim’s sleeve. The attacker was cut in the struggle.","Separate drops on the floor belong to the same fresh trail left during the struggle. The attacker was cut. Compare the drops with the marker cards and check the attendance records.")
	c.composition = options.composition
	c.trail = ["dated","receipt","relay","unverified"][path]
	c.scene_object = topic[1]
	c.layout_seed = roll(key,"stations",2147483647)
	c.atmosphere_seed = roll(key,"sound",2147483647)
	# Distinguish the three dated characteristics from routine maintenance.
	# In laboratory cases no independent combination may bypass the comparison.
	var linked := 3 if path == 0 else (2 if path == 1 else 0)
	if c.structure == "blood": linked = 0
	c.link_count = linked
	if linked < 3:
		var logbook: Dictionary = by_id.evidence_log
		logbook.title = "Undated property entry"
		logbook.front = "Loose leaf from a stores ledger. The year and the signature were cut away with the binding."
		logbook.back = "A shelf number survives. It records storage only. There is no date of recovery."
		logbook.facts = []
	if linked == 0:
		var frame: Dictionary = by_id.scene_photos
		frame.title = "Inspection photographs · earlier visit"
		frame.front = "The rooms look familiar. The mounting card carries a different file number."
		frame.back = "Building survey, one year before the incident. These photographs cannot date the marks found this time."
		frame.facts = []
	# A numbered copy needs the other half. The inventory includes every option.
	if path in [1,2]:
		var record: Dictionary = by_id.predmet
		var stock := V3._shuf(c.items_list,key+["ledger"])
		var base := 11+roll(key,"leaf",67)
		var entries := []
		var recovered := ""
		var lookup := {}
		for i in stock.size():
			var token := "%s-%02d" % [String(["W","G","Q","B"][c.map]),base+i]
			entries.append("%s   %s" % [token,stock[i].text])
			lookup[token] = stock[i].id
			if stock[i].id == c.truth.item: recovered = token
		var stamp := ""
		for fact: Dictionary in record.facts:
			if fact.t == "item_no": stamp = " Issue stamp no. %d." % fact.no
		record.facts = record.facts.filter(func(f):return f.t != "item")
		record.facts.append({"t":"recovered_tag","tag":recovered})
		record.front = "The examiner retained the object recovered in %s. The description is illegible. The %s still reads %s.%s" % [c.room_names[c.truth.place],topic[1],recovered,stamp]
		record.front += "  The reverse names the register to check."
		record.back = "The ticket identifies the inventory entry. Check the duplicate at %s. It does not record who was present." % c.room_names.A
		V3._ev(ctx,"returns","doc","A","link",topic[2],"Inventory attached to the %s.\n%s" % [topic[0],"\n".join(entries)],
			"Match the full reference to the recovery slip. A previous holder may have returned the object.","returns_book",[{"t":"return_index","entries":lookup}])
	# In a relay, reconstruct an alibi from a numbered post and a separate duty list.
	if path in [2,3]:
		var source: Dictionary = by_id.get("alibi_svedek",by_id.get("alibi_krev",by_id.get("alibi0",{})))
		if not source.is_empty() and not source.facts.is_empty() and source.facts[0].t=="alibi":
			var f: Dictionary = source.facts[0]
			var batch := "Station %d" % (11+roll(key,"rota",85))
			var names := []
			for pid in f.persons: names.append(ctx.pmap[pid].name)
			var post: String = c.room_names.R
			if source.id == "alibi_svedek":
				batch += " · " + String(source.title).trim_suffix(" work sheet")
				c.decisive = "The witness only saw the crossing. Match the station to its duty copy to find out who was accounted for."
			if source.id in ["alibi_svedek","alibi_krev"]:
				c.links[1] = "%s lists %s. Attendance covers %s to %s without a break." % [batch,", ".join(names),V3.ck(f["from"]),V3.ck(f.to)]
				c.decisive_ids.append("duty_copy")
			source.title = "Continuous attendance · "+batch
			source.front = "%s was checked without interruption from %s to %s. Nobody on duty left during that interval." % [batch,V3.ck(f["from"]),V3.ck(f.to)]
			source.back = "Names are on the duty copy at %s. A shift assignment alone cannot confirm attendance." % post
			source.facts = [{"t":"group_alibi","group":batch,"from":f["from"],"to":f.to}]
			V3._ev(ctx,"duty_copy","doc","R","rozpis","Shift assignments · "+topic[0],
				"%s   /   %s\nFiled at the end of the shift. All other posts are on a separate sheet." % [batch,", ".join(names)],
				"See the continuous attendance sheet for the interval actually covered.","station_rota",[{"t":"roster","map":{batch:f.persons}}])
			c.links.append("The duty copy names %s. It takes the attendance record to show when %s was covered." % [", ".join(names),batch])
	# Establish references only after placement so a pointer can never contradict its document.
	c.case_channels = {"story":c.premise_id,"visual":options.composition,"proof":c.trail}

static func validate(c: Dictionary) -> Array:
	var errors := V3.validate(c)
	if c.structure == "blood":
		var without: Array = c.evidence.filter(func(e):return e.id != "krev_utocnika")
		if V3._who(c,without).size() < 2: errors.append("Undated marks bypass the laboratory")
	if c.trail in ["receipt","relay"]:
		for id in ["returns","predmet"]:
			var choices := {}
			for h: Array in V3.solve(c,c.evidence.filter(func(e):return e.id!=id)): choices[h[1]]=true
			if choices.size()<2: errors.append("Inventory can be bypassed without "+id)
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
	var recent := []
	for h in V3.load_history().get("recent",[]):
		if h is Dictionary:
			recent.append({"who":h.get("culprit"),"victim":h.get("victim"),"premise":h.get("premise"),"method":h.get("structure")})
	return {"recent":recent,"seen":{}}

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
