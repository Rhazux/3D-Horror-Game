extends RefCounted
## Generator version 3 (codes N??3-…), authored in English.
## People come from the fixed registry in nc_data_v3.gd: the same person_id always
## has the same name, occupation, blood markers, fingerprint and three
## characteristics. The case varies: victim, premise, events, alibis, places, times.
## Version 1 and 2 cases keep their own frozen rules.

const D := preload("res://scripts/cases/nc_data_v3.gd")
const NG := preload("res://scripts/cases/nc_generator.gd")
const G := preload("res://scripts/cases/case_generator.gd")
const L := preload("res://scripts/cases/case_library.gd")
const UNKNOWN := "?"
const OPEN_END := 1 << 30
const MAX_ATTEMPTS := 24
const DIMS := ["who", "item", "place", "window"]
const PLAN_NAMES := {"vystavni": "Exhibition corridor", "cekarna": "Glazed waiting room", "ustredna": "Box office wing", "spojovaci": "Connecting corridor",
	"expedice": "Dispatch loop", "predavaci": "Handover hall", "lode": "Side aisles", "kur": "Choir loft corridor"}
const PERSON_FACTS := ["alibi", "group_alibi", "sync", "holder_parts", "blood", "key_hold", "key_return", "key_board", "sig_trace"]

## Difficulty rules for version 3. Active people: 6 / 8 / 12 / 20.
const DIFFS := [
	{"name": "Beginner", "people": 6, "time": "exact", "place_split": false, "groups": false, "structures": ["chain", "clock", "witness", "blood"]},
	{"name": "Investigator", "people": 8, "time": "exact", "place_split": false, "groups": false, "structures": ["chain", "clock", "copy", "witness", "blood"]},
	{"name": "Specialist", "people": 12, "time": "found", "place_split": true, "groups": false, "structures": ["chain", "clock", "copy", "witness", "blood"]},
	{"name": "Expert", "people": 20, "time": "found", "place_split": true, "groups": true, "structures": ["chain", "clock", "copy", "witness", "blood"]},
]

const SPOT_POS := [[0, 0.2], [0, 0.8], [1, 0.2], [1, 0.8], [2, 0.2], [2, 0.8], [3, 0.2], [3, 0.8]]
const SIDE_NAME := ["by the top wall", "by the bottom wall", "by the left wall", "by the right wall"]
const SPOT_FURN := {
	"V": [["sideboard", "low cabinet"], ["table_low", "side table"]],
	"R": [["desk", "desk"], ["sideboard", "drawer cabinet"], ["nightstand", "handover box"]],
	"S": [["desk", "work desk"], ["sideboard", "drawer cabinet"], ["table_low", "side table"]],
	"O": [["sideboard", "cabinet"], ["table_low", "side table"], ["desk", "desk"]],
	"L": [["kitchen_counter", "bench"], ["instrument_trolley", "trolley"], ["desk", "desk"]],
	"A": [["table_dining", "records table"], ["sideboard", "drawer cabinet"], ["desk", "desk"]],
	"T": [["workbench", "workbench"], ["sideboard", "tool cabinet"], ["table_low", "side table"]],
	"X": [["table_dining", "table"], ["sideboard", "cabinet"], ["desk", "desk"]],
}
const FLOOR_POS := [[0.3, 0.3, "in the corner by the wall"], [0.7, 0.3, "by the window"], [0.5, 0.5, "in the middle of the room"], [0.3, 0.7, "by the cabinet"],
	[0.7, 0.7, "under the table by the wall"], [0.5, 0.25, "by the radiator"]]
const CARRIER_ROOMS := {
	"soupis": ["R"], "rozpis": ["R", "S", "X"], "alibi": ["R", "S", "T", "A", "X"], "vydejka": ["T", "A"],
	"kody": ["R", "S", "A"], "kody2": ["X", "S", "R"], "pasek": ["S", "A"], "pasek_rec": ["R", "S", "A"], "vypadky": ["T", "S", "A"],
	"serizeni": ["R", "S", "V", "A"], "predani": ["R", "V", "S", "A", "L"], "pozorovani": ["X", "S", "A", "L"], "kontrola_tabule": ["R", "V", "T", "A"],
	"karty_krev": ["L", "A", "S"], "karty_otisk": ["R", "A", "L"], "vraceni": ["R", "T", "A", "L"], "neuplna": ["S", "L", "R"],
	"protokol": ["*place"], "ohledani": ["*find"], "predmet_obj": ["*place", "T", "A"], "witness": ["R", "S", "X", "A"],
	"trait": ["*place", "O", "X", "S", "T", "A"], "link": ["A", "S", "R", "L"], "ambient": ["T", "V", "L", "A"], "hovory": ["S", "R"],
	"absent": ["R", "S"],
}


# ------------------------------------------------------------ helpers
static func _h(parts: Array) -> int:
	return G._h(parts)

static func _rng(parts: Array) -> RandomNumberGenerator:
	return G._rng(parts)

static func _shuf(arr: Array, parts: Array) -> Array:
	return G._shuffled(arr, parts)

## English clock (21:34 or 21:34:07). Internal windows keep NG.wstr for the solver.
static func ck(t: int, secs := false) -> String:
	var a := posmod(21 * 3600 + t, 86400)
	return ("%d:%02d:%02d" % [a / 3600, (a % 3600) / 60, a % 60]) if secs else ("%d:%02d" % [a / 3600, (a % 3600) / 60])

static func cw(w: Array) -> String:
	return "%s–%s" % [ck(w[0]), ck(w[1])]

static func he(g: String) -> String:
	return "she" if g == "f" else "he"

static func his(g: String) -> String:
	return "her" if g == "f" else "his"

static func him(g: String) -> String:
	return "her" if g == "f" else "him"

static func cap(s: String) -> String:
	return s.left(1).to_upper() + s.substr(1)


# ------------------------------------------------------------ registry
static func registry() -> Array:
	return D.PEOPLE

static func person(pid: String) -> Dictionary:
	for p: Dictionary in D.PEOPLE:
		if p["id"] == pid:
			return p
	return {}

static func signature(pid: String) -> Array:
	return person(pid).get("sig", [])

static func surname(name: String) -> String:
	return name.get_slice(" ", 1)

## Fixed blood markers: ten pairs share the first two markers (so blood alone
## leaves two names). The pairing never changes.
static func blood_profile(pid: String) -> Array:
	var i := int(pid.substr(7)) - 1
	var pair := i / 2
	return ["ABCDE"[pair % 5], str(11 + pair), "PQRST"[(i % 2) + (pair % 3)]]

static func blood_partner(pid: String) -> String:
	var i := int(pid.substr(7)) - 1
	return "person_%02d" % ((i ^ 1) + 1)

## Fixed fingerprint classification, unique for each of the twenty people.
static func print_profile(pid: String) -> Array:
	var i := int(pid.substr(7)) - 1
	return [["loop", "whorl", "arch"][i % 3], "%d ridges" % (8 + (i * 7) % 13), ["scar near the core", "no scar", "broken ridge"][(i / 3) % 3]]

## Active subset: always contains the culprit; about half of the others share two
## characteristics with the culprit, so one characteristic rarely settles a case.
static func cast_ids(n: int, culprit: String, key: Array) -> Array:
	if n >= 20:
		return D.PEOPLE.map(func(p: Dictionary) -> String: return p["id"])
	var cs: Array = signature(culprit)
	var close := []
	var far := []
	for p: Dictionary in D.PEOPLE:
		if p["id"] == culprit:
			continue
		var shared := 0
		for code: String in p["sig"]:
			if code in cs:
				shared += 1
		(close if shared == 2 else far).append(p["id"])
	close = _shuf(close, key + ["close"])
	far = _shuf(far, key + ["far"])
	var want_close := mini(close.size(), (n - 1) / 2 + 1)
	var ids: Array = [culprit] + close.slice(0, want_close) + far.slice(0, n - 1 - want_close)
	return ids

static func _person_dict(pid: String, c: Dictionary, key: Array) -> Dictionary:
	var p: Dictionary = person(pid)
	var map: int = int(c["map"])
	var role: String = p["role"]
	var presence: String = D.PRESENCE[role][D.MAPS[map]["id"]]
	var group: String = _group(role)
	return {"id": pid, "person_id": pid, "name": p["name"], "gender": p["g"], "role": role, "dept": group, "shift": "that evening",
		"group": group, "detail": presence, "short": surname(p["name"]), "sig": (p["sig"] as Array).duplicate(), "bio": p["bio"],
		"tint": _h([pid, "portrait"]) % 360, "blood": blood_profile(pid), "print": print_profile(pid)}

static func _group(role: String) -> String:
	if role in ["Locksmith", "Electrician", "Heating engineer", "Telephone engineer", "Upholsterer"]:
		return "Contractors"
	if role in ["Council auditor", "Insurance assessor", "Solicitor’s clerk", "Archivist", "Bookkeeper", "Property manager", "Building inspector"]:
		return "Office visitors"
	if role in ["Courier", "Removals foreman", "Dispatcher"]:
		return "Transport"
	return "Evening staff"


# ------------------------------------------------------------ codes
static func encode_code(map: int, diff: int, seed_v: int, attempt: int) -> String:
	return NG.encode_code(map, diff, seed_v, attempt, D.GEN_VERSION)

static func from_code(code: String) -> Dictionary:
	var d := NG.decode_code(code)
	if d.is_empty() or int(d["version"]) != D.GEN_VERSION:
		return {}
	var c := build_case(int(d["map"]), int(d["diff"]), int(d["seed"]), int(d["attempt"]))
	if c.is_empty() or not validate(c).is_empty():
		return {"error": "This code does not match a valid case file."}
	return c

## Premise and culprit are drawn from the seed; `history` only influences which
## seed is offered for New Case, never what an existing code opens.
static func generate_new(map: int, diff: int, seed_v: int, history: Dictionary = {}, log: Array = []) -> Dictionary:
	var best := {}
	var best_stale := 999
	for attempt in MAX_ATTEMPTS:
		var c := build_case(map, diff, seed_v, attempt)
		if c.is_empty():
			log.append("attempt %d: no valid layout" % attempt)
			continue
		var errs := validate(c)
		if not errs.is_empty():
			log.append("attempt %d (%s): %s" % [attempt, c["variant"], "; ".join(errs)])
			continue
		var stale := 0
		var recent: Array = history.get("recent", [])
		for h: Dictionary in recent:
			if h.get("premise") == c["premise_id"]:
				stale += 2
			if h.get("culprit") == c["truth"]["person"]:
				stale += 2
			if h.get("structure") == c["structure"]:
				stale += 1
			if h.get("victim") == c["victim"]["name"]:
				stale += 1
		if stale == 0:
			c["gen_attempts"] = attempt + 1
			return c
		log.append("attempt %d: repeats recent history (%d)" % [attempt, stale])
		if stale < best_stale:
			best_stale = stale
			best = c
	if not best.is_empty():
		best["gen_attempts"] = MAX_ATTEMPTS
		return best
	return {}

const HISTORY_FILE := "case_history_v3.json"

static func load_history() -> Dictionary:
	var path := DataDir.p(HISTORY_FILE)
	if not FileAccess.file_exists(path):
		return {"recent": []}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return d if d is Dictionary and d.has("recent") else {"recent": []}

## Remembers the last eight new cases (all addresses) so New Case avoids repeating
## the same premise, culprit, structure or victim. Codes are unaffected.
static func push_history(c: Dictionary) -> void:
	var h := load_history()
	var recent: Array = h["recent"]
	recent.push_front(history_entry(c))
	h["recent"] = recent.slice(0, 8)
	var f := FileAccess.open(DataDir.p(HISTORY_FILE), FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(h))

static func history_entry(c: Dictionary) -> Dictionary:
	return {"premise": c.get("premise_id", ""), "culprit": c["truth"]["person"], "structure": c.get("structure", ""), "victim": c["victim"]["name"], "code": c["code"]}


# ------------------------------------------------------------ build
static func build_case(map: int, diff: int, seed_v: int, attempt: int, edition: Dictionary = {}) -> Dictionary:
	var revised := not edition.is_empty()
	var key := ["N", D.GEN_VERSION, map, diff, seed_v, attempt]
	if revised: key = ["N",4,map,diff,_h(edition.key+["cast"]),attempt]
	var M: Dictionary = D.MAPS[map]
	var DF: Dictionary = DIFFS[diff]
	var r := _rng(key + ["base"])
	var plan_id: String = [["vystavni", "cekarna"], ["ustredna", "spojovaci"], ["expedice", "predavaci"], ["lode", "kur"]][map][(attempt + _h(key.slice(0, 5) + ["plan"])) % 2]
	var premises: Array = D.PREMISES.filter(func(p: Dictionary) -> bool: return int(p["map"]) == map)
	var prem: Dictionary = premises[_h(key.slice(0, 5) + ["premise"]) % premises.size()]
	var allowed: Array = (prem["structures"] as Array).filter(func(s: String) -> bool: return s in DF["structures"])
	if allowed.is_empty():
		allowed = ["chain"]
	var structure: String = allowed[(_h(key + ["structure"])) % allowed.size()]
	if revised:
		prem = edition.premise
		structure = edition.method
	var mech: String = D.STRUCT_MECH[structure]
	if mech == "":
		mech = "otisk"
	var mod_moved: bool = "moved" in prem["structures"] and DF["place_split"]
	if revised: mod_moved = edition.split
	var mod_order: bool = DF["time"] == "found" and mech != "synchronizace"
	# culprit from the registry (all twenty can be culprits); then the active subset
	var culprit: String = "person_%02d" % (1 + _h(key.slice(0, 5) + ["culprit"]) % 20)
	var n: int = DF["people"]
	var ids: Array = cast_ids(n, culprit, key)
	var room_names: Dictionary = M["rooms"].duplicate()
	var c := {
		"schema": 1, "type": "nove", "gen": "N", "gen_version": D.GEN_VERSION, "catalog_id": D.CATALOG_ID, "catalog_version": D.CATALOG_VERSION,
		"lang": "en", "map": map, "diff": diff, "level": diff, "seed": seed_v, "attempt": attempt, "code": encode_code(map, diff, seed_v, attempt),
		"pavilion": M["id"], "pav_name": M["name"], "landmark": "", "blocker": "screen", "hints": [],
		"layout": plan_id, "layout_name": PLAN_NAMES.get(plan_id, plan_id), "roles": NG.D.ROLES.duplicate(), "room_names": room_names,
		"family": "nove", "family_title": "New case", "relation": "", "premise_id": prem["id"], "premise_title": prem["title"],
	}
	if revised:
		c.gen_version = 4
		c.code = NG.encode_code(map,diff,seed_v,attempt,4)
		# The registry stays fixed. Include the marker partner in small cohorts.
		if mech=="krev" and not blood_partner(culprit) in ids:
			ids[ids.find(ids.filter(func(id):return id!=culprit).back())] = blood_partner(culprit)
	if revised and edition.has("participants"):
		var keep:Array=edition.participants.duplicate()
		keep.append(culprit)
		if mech=="krev":keep.append(blood_partner(culprit))
		for target in edition.participants:
			if ids.has(target):continue
			var slot:=ids.find_custom(func(id):return not keep.has(id))
			if slot<0:return {}
			ids[slot]=target
	var persons := []
	for pid: String in ids:
		persons.append(_person_dict(pid, c, key))
	persons.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return String(a["short"]) < String(b["short"]))
	var codes_used := {}
	for p: Dictionary in persons:
		var k := 1 + (_h(key + ["pass", p["id"]]) % 89)
		while codes_used.has(k):
			k = k % 89 + 1
		codes_used[k] = true
		p["code"] = "P-%02d" % k
	var pmap := {}
	for p: Dictionary in persons:
		pmap[p["id"]] = p
	var inactive: Array = D.PEOPLE.map(func(p: Dictionary) -> String: return p["id"]).filter(func(x: String) -> bool: return not x in ids)
	# theory person: blood needs the culprit's blood partner, the others anybody active
	var others: Array = _shuf(ids.filter(func(x: String) -> bool: return x != culprit), key + ["others"])
	var alt: String = others[0]
	if mech == "krev":
		var partner := blood_partner(culprit)
		if not partner in ids:
			return {}   # this seed does not fit a blood case; the next attempt will
		alt = partner
		others.erase(alt)
		others.push_front(alt)
	if revised: r = _rng(edition.key+["locations"])
	var crime_place: String = ["O", "X"][r.randi() % 2]
	var find_place := crime_place
	if mod_moved:
		find_place = ["S", "A", "T"][r.randi() % 3]
	var places := ["O", "X", find_place] if find_place != crime_place else ["O", "X", "T"]
	if revised: r = _rng(edition.key+["intervals"])
	var starts := [1800 + r.randi_range(0, 4) * 60, 3600 + r.randi_range(0, 6) * 60, 5400 + r.randi_range(0, 6) * 60]
	var windows := starts.map(func(s: int) -> Array: return [s, s + 600])
	var W: Array = windows[r.randi() % 3]
	if revised and edition.get("intercom",false):W=windows[2]
	var attack: int = W[0] + r.randi_range(60, 540)
	if revised and edition.has("interval"):
		W=edition.interval
		windows=[[W[0]-1800,W[0]-1200],W,[W[1]+900,W[1]+1500]]
		attack=W[0]+r.randi_range(1,29)
	var found_t: int = W[1] + r.randi_range(5, 25) * 60
	if revised: r = _rng(edition.key+["inventory"])
	var items: Array = M["items"]
	var item: Array = items[0] if mech == "cislo" else items[1 + r.randi() % (items.size() - 1)]
	if mech == "otisk" and item[0] == "case":
		item = items[1]
	var vic: Array = D.VICTIMS[_h(key.slice(0, 5) + ["victim"]) % D.VICTIMS.size()]
	if revised and edition.get("intercom",false):vic=D.VICTIMS[4]
	var staff: Array = _shuf(D.STAFF, key + ["staff"])
	var date: String = D.DATES[_h(key.slice(0, 5) + ["date"]) % D.DATES.size()]
	c.merge({
		"variant": mech, "mechanism": "n_" + mech, "structure": structure, "structures": [structure] + (["moved"] if find_place != crime_place else []) + (["order"] if mod_order else []),
		"victim": {"name": vic[0], "gender": vic[1], "role": prem["victim_role"], "first": String(vic[0]).get_slice(" ", 0)},
		"persons": persons, "active_ids": ids.duplicate(), "not_involved": inactive, "date": date,
		"truth": {"person": culprit, "item": item[0], "place": crime_place, "window": NG.wstr(W)},
		"alt": alt, "attack": attack, "found_time": found_t, "find_place": find_place,
		"places": places, "windows": windows.map(func(w: Array) -> String: return NG.wstr(w)),
		"items_list": items.map(func(it: Array) -> Dictionary: return {"id": it[0], "text": it[1]}),
		"disputes": [], "time_known": DF["time"], "evidence": [], "items": {"karta": L.PICKUP_ROOM["karta"], "opis": L.PICKUP_ROOM["opis"]},
		"staff_names": staff.map(func(s: Array) -> String: return s[0]),
	})
	var known := {}
	if DF["time"] == "exact":
		known["window"] = NG.wstr(W)
	if find_place == crime_place:
		known["place"] = crime_place
	c["known_facts"] = known
	c["questions"] = DIMS.filter(func(k: String) -> bool: return not known.has(k))
	if mech == "synchronizace":
		c["questions"].append("sync")
	var ev := []
	var ctx := {"c": c, "ev": ev, "used": {}, "key": key, "pmap": pmap, "ids": ids, "staff": staff, "W": W}
	# intro: circle of active people, the public registry and what is known
	var sigmap := {}
	for p: Dictionary in D.PEOPLE:
		sigmap[p["id"]] = (p["sig"] as Array).duplicate()
	var intro_facts := [{"t": "circle", "persons": ids.duplicate()}, {"t": "registry", "map": sigmap}]
	if known.has("window"):
		intro_facts.append({"t": "window", "window": NG.wstr(W)})
	if known.has("place"):
		intro_facts.append({"t": "place", "place": crime_place})
	_ev(ctx, "uvod", "intro", "", "", "Case file", "", "", "intro", intro_facts)
	# examination at the place of discovery, recovered object at the place of the attack
	var vprof := ["E", str(31 + _h([vic[0], "blood"]) % 9), "Q"]
	c["victim_profile"] = vprof
	var ohl_facts: Array = [{"t": "profiles", "kind": "krev", "map": {"victim": vprof}}]
	var ohl := "Examination in the %s. %s suffered a single blow from a blunt object. The victim’s blood markers: %s." % [room_names[find_place], vic[0], " · ".join(vprof)]
	if find_place != crime_place:
		ohl += " There is little blood around the body and drag marks on the floor: the body was moved here from somewhere else."
	if mech == "krev":
		ohl += " There is someone else’s blood on the victim’s sleeve. The attacker was cut in the struggle."
		ohl_facts.append({"t": "attacker_bled"})
	if mech == "otisk":
		ohl += " The %s was locked that night and the lock is undamaged. Whoever went in during the relevant time had the key." % room_names[crime_place]
		ohl_facts.append({"t": "needs_key", "key": crime_place})
	_ev(ctx, "ohledani", "doc", find_place, "ohledani", "Medical examiner’s report", ohl,
		"Time of discovery: %s. The examination does not fix the exact time of the attack." % ck(found_t), "ohledani", ohl_facts)
	var no := 3 + r.randi() % 18
	var item_txt: String = String(item[1]) + ((", stamped no. %d" % no) if mech == "cislo" else "")
	_ev(ctx, "predmet", "doc", crime_place, "protokol", "Property recovery report",
		"Recovered in the %s: %s, with the victim’s blood on it. The wound matches its shape." % [room_names[crime_place], item_txt],
		"The object belongs to the building’s stores. On its own it does not say who held it.", "zajisteni",
		[{"t": "item", "item": item[0]}] + ([{"t": "item_no", "no": no}] if mech == "cislo" else []))
	if not known.has("window") and mech != "synchronizace":
		_order_records(ctx, W, crime_place)
	if find_place != crime_place:
		_sample(ctx, "krev_obeti", crime_place, "Bloodstain on the floor", "victim", vprof, 3)
	var to_clear: Array = others.slice(1)
	var blood_only := []
	if mech == "krev":
		blood_only = to_clear.slice(0, to_clear.size() / 2)
		to_clear = to_clear.slice(to_clear.size() / 2)
	_alibis(ctx, to_clear, W, DF["groups"])
	match mech:
		"synchronizace": _mech_clock(ctx, culprit, alt, W, attack)
		"cislo": _mech_copy(ctx, culprit, alt, W, item, no)
		"otisk": _mech_chain(ctx, culprit, alt, W)
		"krev": _mech_blood(ctx, culprit, alt, W, blood_only)
		"witness": _mech_witness(ctx, culprit, alt, W)
	_traits(ctx, culprit)
	# incomplete book: not an alibi
	var nb: Array = _shuf(ids, key + ["visitors"]).slice(0, 2)
	_ev(ctx, "neuplna", "doc", "", "neuplna", "Visitors’ book",
		"Entries up to %s: %s. The page for the rest of the evening has been torn out." % [ck(W[0] - 900), ", ".join(nb.map(func(x: String) -> String: return pmap[x]["name"]))],
		"A missing entry does not show that nobody was there. Later movements cannot be traced from this book.", "visitors", [], {"incomplete": true})
	var names_all: Array = ids.map(func(x: String) -> String: return pmap[x]["name"])
	var porter: Array = staff[0]
	# A duty register includes off-site assignments. Preserve the wording of archived V3 codes.
	ctx["duty_register"] = revised
	ctx["later_shift"] = edition.has("interval")
	if revised:
		_ev(ctx, "soupis", "doc", "", "soupis", "Attendance list",
			"Evening attendance · %d names still on the duty register, including outside duties. %s." % [names_all.size(), ", ".join(names_all)],
			"I checked this list after the early sign-outs. For movements during the shift, check the timed records. Signed: %s." % porter[0], "attendance",
			[{"t": "circle", "persons": ids.duplicate()}])
	else:
		_ev(ctx, "soupis", "doc", "", "soupis", "Attendance list",
			"%s recorded everyone inside when the %s was closed for the night (%d people): %s." % [cap(porter[2]), M["name"], names_all.size(), ", ".join(names_all)],
			"“Nobody came in or went out after %s. I could see the only door the whole time.” Signed: %s." % [ck(W[0] - 1800), porter[0]], "attendance",
			[{"t": "circle", "persons": ids.duplicate()}])
	if not inactive.is_empty():
		var out_names: Array = inactive.map(func(x: String) -> String: return person(x)["name"])
		_ev(ctx, "absent", "doc", "", "absent", "Contractors’ sign-out sheet",
			"Signed out before the building was closed, each with a time and the porter’s initials: %s." % ", ".join(out_names),
			"Everyone on this sheet left before %s and the porter saw them go. They were not inside at the time of the attack." % ck(W[0] - 1800), "signout",
			[{"t": "absent", "persons": inactive.duplicate()}])
	_finish(ctx, culprit, alt, W, item, prem)
	if revised:
		edition.augment.call(ctx,edition)
		ctx.key = edition.key+["placement"]
	c["evidence"] = ev
	ctx["gated"] = NG._gated_rooms(c)
	_place_all(ctx)
	if c.has("error"):
		return {}
	_polish(c)
	return c


## Room and building names that take no article (“Room 104”, “Corridor A”).
const NO_ARTICLE := ["Corridor A", "Room 104", "St. Anne’s Hospital"]

static func _fix(t: String) -> String:
	for n: String in NO_ARTICLE:
		t = t.replace("the " + n, n).replace("The " + n, n)
	return t

static func _polish(c: Dictionary) -> void:
	for k: String in ["report", "original", "known", "reason", "motive", "open", "first_task", "story", "consequence", "title"]:
		if c.has(k):
			c[k] = _fix(String(c[k]))
	c["links"] = (c.get("links", []) as Array).map(func(x: String) -> String: return _fix(x))
	for e: Dictionary in c["evidence"]:
		for k: String in ["title", "front", "back", "spot_label"]:
			if e.has(k):
				e[k] = _fix(String(e[k]))
		if e.has("recording"):
			e["recording"]["device"] = _fix(String(e["recording"]["device"]))
			for x: Dictionary in e["recording"]["events"]:
				x["text"] = _fix(String(x["text"]))
	for p: Dictionary in c["persons"]:
		p["statement"] = (p.get("statement", []) as Array).map(func(x: String) -> String: return _fix(x))
		for fu: Dictionary in p.get("followups", []):
			fu["line"] = _fix(String(fu["line"]))
		if p.has("relation"):
			p["relation"] = _fix(String(p["relation"]))
	for o: Dictionary in c.get("sync_options", []):
		o["text"] = _fix(String(o["text"]))


# ------------------------------------------------------------ evidence helpers
static func _ev(ctx: Dictionary, id: String, kind: String, room: String, carrier: String, title: String, front: String, back: String,
		origin: String, facts: Array, extra: Dictionary = {}) -> Dictionary:
	var e := {"id": id, "kind": kind, "room": room, "title": title, "front": front, "back": back, "origin": origin, "facts": facts,
		"carrier": carrier, "role_key": carrier + ":" + id}
	e.merge(extra)
	(ctx["ev"] as Array).append(e)
	return e

static func _sample(ctx: Dictionary, id: String, room: String, title: String, owner: String, prof: Array, readable: int) -> Dictionary:
	var shown: Array = prof.slice(0, readable)
	var c: Dictionary = ctx["c"]
	var code := "S-%02d" % (1 + ctx["ev"].filter(func(e: Dictionary) -> bool: return e["kind"] == "sample").size())
	return _ev(ctx, id, "sample", room, "krev", title,
		"Dried bloodstain in the %s. A sample can be taken." % c["room_names"][room],
		"Sample %s. The readable markers are only established in the laboratory." % code, "laboratory",
		[{"t": "blood_trace", "marks": shown, "room": room}], {"code": code, "sample_of": owner, "marks": shown, "floor": true, "title_base": title})

## Order reconstruction: two records fix the window together.
static func _order_records(ctx: Dictionary, W: Array, place: String) -> void:
	var c: Dictionary = ctx["c"]
	var rn: Dictionary = c["room_names"]
	var staff: Array = ctx["staff"]
	_ev(ctx, "hovor_obeti", "doc", "", "hovory", "Switchboard log · last call",
		"Extension in the %s: the victim’s call started at %s and was cut off mid-sentence at %s. No further connection." % [rn[place], ck(W[0] - 120), ck(W[0] + 30)],
		"Note by %s: “The switchboard clock is set every evening by the radio time signal.” The attack falls between %s and %s, when the extension stayed off the hook." % [staff[1][0], ck(W[0]), ck(W[1])],
		"last_call", [{"t": "window", "window": NG.wstr(W)}])


## Alibis: single sheets, or whole groups (Expert) from the visitors’ roster.
static func _alibis(ctx: Dictionary, list: Array, W: Array, groups: bool) -> void:
	var key: Array = ctx["key"]
	var pmap: Dictionary = ctx["pmap"]
	var c: Dictionary = ctx["c"]
	var tpl_all: Array = D.ALIBI[int(c["map"])]
	var rest := list.duplicate()
	var r := _rng(key + ["alibi"])
	if groups:
		var by_group := {}
		for p: Dictionary in c["persons"]:
			by_group[p["group"]] = by_group.get(p["group"], []) + [p["id"]]
		var gi := 0
		var roster := {}
		for g: String in _shuf(by_group.keys(), key + ["groups"]):
			var mem: Array = by_group[g]
			if mem.size() < 2 or not mem.all(func(x: String) -> bool: return x in rest):
				continue
			roster[g] = mem
			var a0: int = W[0] - r.randi_range(5, 25) * 60
			var a1: int = W[1] + r.randi_range(5, 25) * 60
			var tpl: Array = tpl_all[(gi + 5) % tpl_all.size()]
			_ev(ctx, "skupina%d" % gi, "doc", "", "alibi", "%s · whole group" % tpl[1],
				"%s: from %s to %s the whole “%s” group took part (no names; see the visitors’ roster)." % [tpl[1], ck(a0), ck(a1), g],
				"Who belonged to the group is on the visitors’ roster.", "group_" + tpl[0],
				[{"t": "group_alibi", "group": g, "from": a0, "to": a1}])
			for x: String in mem:
				rest.erase(x)
			gi += 1
			if gi >= 3:
				break
		if not roster.is_empty():
			var lines := []
			for p: Dictionary in c["persons"]:
				lines.append("%s – %s" % [p["name"], p["group"]])
			_ev(ctx, "rozpis", "doc", "", "rozpis", "Visitors’ roster", "Groups on site that evening: " + "; ".join(lines) + ".",
				"The roster lets you group the names on the People page.", "roster", [{"t": "roster", "map": roster}])
	var tpls: Array = _shuf(tpl_all, key + ["templates"])
	var ti := 0
	while not rest.is_empty():
		var k := mini(rest.size(), r.randi_range(1, 3))
		var grp: Array = rest.slice(0, k)
		rest = rest.slice(k)
		var tpl: Array = tpls[ti % tpls.size()]
		var a0: int = W[0] - r.randi_range(5, 30) * 60
		var a1: int = W[1] + r.randi_range(5, 30) * 60
		var names: Array = grp.map(func(x: String) -> String: return pmap[x]["name"])
		var txt: String = String(tpl[2]).replace("{names}", ", ".join(names)).replace("{from}", ck(a0)).replace("{to}", ck(a1))
		_ev(ctx, "alibi%d" % ti, "doc", "", "alibi", String(tpl[1]) + ("" if ti < tpls.size() else " (sheet %d)" % (ti / tpls.size() + 1)), txt,
			"The record is continuous, with nothing crossed out. Source: %s." % tpl[3], "alibi_" + tpl[0] + str(ti),
			[{"t": "alibi", "persons": grp, "from": a0, "to": a1}], {"phase": "early"})
		ti += 1


# ------------------------------------------------------------ structures
## Two clocks: one shared event (the switchboard buzzes twice and a relay clicks)
## sets the offset; the door clock was set by the radio signal.
static func _mech_clock(ctx: Dictionary, culprit: String, alt: String, W: Array, attack: int) -> void:
	var c: Dictionary = ctx["c"]
	var pmap: Dictionary = ctx["pmap"]
	var r := _rng(ctx["key"] + ["sync"])
	var rn: Dictionary = c["room_names"]
	var off: int = r.randi_range(150, 330) * (1 if r.randf() < 0.5 else -1)
	var b: int = attack + off / 2
	var spans := []
	if off > 0:
		spans = [[alt, attack - r.randi_range(150, 300), b], [culprit, b, attack + off + r.randi_range(200, 420)]]
	else:
		spans = [[culprit, attack + off - r.randi_range(200, 420), b], [alt, b, attack + r.randi_range(150, 300)]]
	var flick: int = W[0] - r.randi_range(6, 16) * 60 + r.randi_range(0, 59)
	var single_rec: int = W[1] + r.randi_range(4, 9) * 60 + r.randi_range(0, 59)
	var single_cam: int = single_rec + r.randi_range(3, 7) * 60 * (1 if r.randf() < 0.5 else -1) + r.randi_range(5, 50)
	var cam_start: int = W[0] - 1500 + off
	var rec_start: int = W[0] - 1500
	var both := "The switchboard behind the wall buzzes twice, a relay clicks and the picture dims twice."
	var place_name: String = rn[c["truth"]["place"]]
	var desk: String = rn[D.MAPS[int(c["map"])]["lodge"]]
	var cam_ev := [
		{"t": 60, "kind": "obraz", "text": "%s sits at the table, writing." % c["victim"]["name"], "set": {"In frame": c["victim"]["name"]}},
		{"t": flick + off - cam_start, "kind": "obraz", "text": both, "flicker": 2, "sound": "rele2", "common": true},
		{"t": attack + off - cam_start - 40, "kind": "obraz", "text": "A figure walks into frame. The face stays out of shot; only a shoulder and a sleeve are visible."},
		{"t": attack + off - cam_start, "kind": "obraz", "text": "The figure swings an arm. The victim falls from the chair.", "set": {"In frame": "victim on the floor, figure without a face"}},
		{"t": attack + off - cam_start + 25, "kind": "obraz", "text": "The figure leaves the frame.", "set": {"In frame": "victim on the floor"}},
		{"t": single_cam + off - cam_start, "kind": "obraz", "text": "The picture dims once (no switchboard sound).", "flicker": 1},
	]
	var rec_ev := [
		{"t": flick - rec_start, "kind": "obraz", "text": both, "flicker": 2, "sound": "rele2", "common": true},
		{"t": single_rec - rec_start, "kind": "obraz", "text": "The picture dims once (no switchboard sound).", "flicker": 1, "sound": "rele1"},
	]
	for sp: Array in spans:
		var p: Dictionary = pmap[sp[0]]
		rec_ev.append({"t": int(sp[1]) - rec_start, "kind": "obraz", "text": "%s (%s) sits down at the desk." % [p["name"], String(p["role"]).to_lower()], "set": {"At the desk": p["name"]}})
		rec_ev.append({"t": int(sp[2]) - rec_start, "kind": "obraz", "text": "%s leaves the desk." % p["name"], "set": {"At the desk": "nobody"}})
	rec_ev.sort_custom(func(a: Dictionary, b2: Dictionary) -> bool:
		if int(a["t"]) != int(b2["t"]):
			return int(a["t"]) < int(b2["t"])
		return a.get("set", {}).get("At the desk", "") == "nobody")
	_ev(ctx, "zaznam_mista", "tape", "", "pasek", "Camera tape · %s" % place_name,
		"Videotape from the camera in the %s. The camera has its own clock, bottom left of the picture, and a microphone." % place_name,
		"Label: “Camera clock last set in the summer.”", "camera_scene",
		[{"t": "cam", "attack": attack + off, "flicker": flick + off}],
		{"recording": {"device": "camera in the %s" % place_name, "clock": "camera clock", "start": cam_start, "length": 2100, "events": cam_ev, "audio": true}, "phase": "early"})
	_ev(ctx, "zaznam_recepce", "tape", "", "pasek_rec", "Camera tape · %s desk" % desk,
		"Videotape with sound from the %s desk. The desk clock runs in the corner of the picture." % desk,
		"On the case: “The desk clock follows its own alarm clock.”", "camera_desk",
		[{"t": "sync", "spans": spans, "flicker": flick, "needs": ["zaznam_mista"]}],
		{"recording": {"device": "camera at the %s desk" % desk, "clock": "desk clock", "start": rec_start, "length": 2400, "events": rec_ev, "audio": true}, "phase": "early"})
	_ev(ctx, "vypadky", "doc", "", "vypadky", "Electrical log book",
		"That night there was a single double dip in the lights, when the switchboard relay changed over (two buzzes). There were several single short dips during the night, none with a time.",
		"The electrician did not write the time: “The clock in the switch room has stopped.”", "switch_room", [{"t": "flicker_unique"}], {"phase": "late"})
	_ev(ctx, "serizeni", "doc", "", "serizeni", "Porter’s book · clock setting",
		"At 21:00 %s set the %s desk clock by the radio time signal. The camera clocks in the building are never set." % [(ctx["staff"] as Array)[0][0], desk],
		"“The desk clock is right. Everyone else can do their own arithmetic.”", "clock_setting", [{"t": "clock_ref", "device": "desk"}], {"phase": "late"})
	var p_alt: Dictionary = pmap[alt]
	var p_cul: Dictionary = pmap[culprit]
	p_alt["claim"] = "At that time I was at the %s desk. It’s on the tape." % desk
	p_cul["claim"] = "We took turns at the %s desk. Look at the tape: at that moment I was sitting there." % desk
	var ahead := "ahead of" if off > 0 else "behind"
	var d_off := "%d min %02d s" % [absi(off) / 60, absi(off) % 60]
	var d_dec: int = (single_cam + off) - single_rec
	c["sync_info"] = {"off": off, "cam_common": ck(flick + off, true), "rec_common": ck(flick, true), "cam_attack": ck(attack + off, true),
		"rec_attack": ck(attack, true), "naive_person": culprit, "real_person": alt, "decoy_off": d_dec,
		"cam_single": ck(single_cam + off, true), "rec_single": ck(single_rec, true)}
	c["sync_options"] = _shuf([
		{"id": "spravne", "text": "The %s camera runs %s %s the desk clock" % [place_name, d_off, ahead]},
		{"id": "obracene", "text": "The %s camera runs %s %s the desk clock" % [place_name, d_off, "behind" if off > 0 else "ahead of"]},
		{"id": "jednotlive", "text": "The %s camera runs %d min %02d s %s the desk clock" % [place_name, absi(d_dec) / 60, absi(d_dec) % 60, "ahead of" if d_dec > 0 else "behind"]},
		{"id": "nelze", "text": "The two clocks cannot be matched"},
	], ctx["key"] + ["syncopt"])
	c["truth"]["sync"] = "spravne"
	c["theory_person"] = alt
	c["links"] = ["The double buzz with the relay click is the only one in the electrical log. The camera shows it at %s, the desk at %s: the camera runs %s %s the desk." % [ck(flick + off, true), ck(flick, true), d_off, ahead],
		"The attack is at %s on the camera, which is %s by the desk clock (set by the radio signal). At that moment %s was at the desk." % [ck(attack + off, true), ck(attack, true), p_alt["name"]],
		"On the unmatched tape %s seems to have an alibi. Once the clocks are matched, %s has none." % [p_cul["name"], he(p_cul["gender"])]]
	c["decisive_ids"] = ["vypadky"]
	c["decisive"] = "The camera and desk clocks disagreed. Without matching them on the one shared event, the alibi points the wrong way."
	c["story_checks"] = [
		[["vypadky"], [alt, culprit] if c["known_facts"].has("window") else {"min": 2, "has": [alt, culprit]}, "without the shared event: at least two"],
		[[], [culprit], "whole file"],
	]

## Original against altered copy: the store issues an item by number and pass code.
## The duty copy of the issue book was altered in violet ink; the original was not.
static func _mech_copy(ctx: Dictionary, culprit: String, alt: String, W: Array, item: Array, no: int) -> void:
	var c: Dictionary = ctx["c"]
	var pmap: Dictionary = ctx["pmap"]
	var ids: Array = ctx["ids"]
	var r := _rng(ctx["key"] + ["copy"])
	var prev: String = _shuf(ids.filter(func(x: String) -> bool: return x != culprit and x != alt), ctx["key"] + ["prev"])[0]
	var alt_no := (no + 1 + r.randi() % 5) % 30 + 1
	var t_prev0: int = W[0] - r.randi_range(80, 120) * 60
	var t_prev1: int = W[0] - r.randi_range(35, 60) * 60
	var t_cul: int = W[0] - r.randi_range(10, 30) * 60
	var issues := [
		{"no": no, "code": pmap[prev]["code"], "from": t_prev0, "to": t_prev1},
		{"no": no, "code": pmap[culprit]["code"], "from": t_cul, "to": -1},
		{"no": alt_no, "code": pmap[alt]["code"], "from": W[0] - r.randi_range(40, 70) * 60, "to": -1},
	]
	var lines := []
	for it: Dictionary in issues:
		lines.append("no. %d issued at %s to pass %s, %s" % [it["no"], ck(it["from"]), it["code"], ("returned at %s" % ck(it["to"])) if int(it["to"]) >= 0 else "not returned"])
	_ev(ctx, "vydejka", "doc", "", "vydejka", "Store issue book · original",
		"Issues that night (%s): %s." % [item[1], "; ".join(lines)], "The store writes only the item number and the pass code, never a name. This is the bound original.", "store",
		[{"t": "issues", "list": issues}])
	_ev(ctx, "kopie", "doc", "", "kody2", "Store issue book · duty copy",
		"Carbon copy for the duty office. In the line for no. %d after %s the pass code has been overwritten in violet copying pencil to read %s." % [no, ck(t_prev1), pmap[alt]["code"]],
		"The bound original was locked in the store all night. The copy lay loose on the duty desk.", "store_copy", [])
	var codes := {}
	var code_lines := []
	for p: Dictionary in c["persons"]:
		codes[p["code"]] = p["id"]
		code_lines.append("%s %s" % [p["code"], p["name"]])
	_ev(ctx, "kody", "doc", "", "kody", "Visitor pass list", "Passes issued for the evening: " + ", ".join(code_lines) + ".",
		"Passes are issued at the door against a signature.", "passes", [{"t": "codes", "map": codes}])
	pmap[culprit]["claim"] = "I didn’t need a torch or any tools that evening."
	pmap[alt]["claim"] = "The copy says I had it. I never took that number out."
	c["links"] = ["The object used in the attack is no. %d. The bound original of the issue book has it out to pass %s at the relevant time." % [no, pmap[culprit]["code"]],
		"The duty copy was overwritten in violet copying pencil to read %s. The original was locked away and is not altered." % pmap[alt]["code"],
		"The pass list gives code %s to %s." % [pmap[culprit]["code"], pmap[culprit]["name"]]]
	c["theory_person"] = alt
	c["decisive_ids"] = ["vydejka"]
	c["decisive"] = "The copy had been altered. Only the bound original of the issue book and the pass list together show who held the object."
	c["story_checks"] = [
		[["vydejka"], {"min": 2, "has": [culprit]}, "without the original: more than one name"],
		[[], [culprit], "whole file"],
	]

## Key handover chain: a print on the key case belongs to an earlier holder.
static func _mech_chain(ctx: Dictionary, culprit: String, alt: String, W: Array) -> void:
	var c: Dictionary = ctx["c"]
	var pmap: Dictionary = ctx["pmap"]
	var key: Array = ctx["key"]
	var r := _rng(key + ["chain"])
	var pa: Dictionary = pmap[alt]
	var pc: Dictionary = pmap[culprit]
	var place: String = c["truth"]["place"]
	var rn: String = c["room_names"][place]
	var staff: Array = ctx["staff"]
	var prof: Array = pa["print"]
	_ev(ctx, "pouzdro", "print", place, "predmet_obj", "Key case · %s" % rn,
		"Metal case for the %s key, found at the scene ({spot}). There is one clear fingerprint on the smooth side." % rn,
		"The rest of the surface is wiped, as if the last person to hold it wore gloves. The key is issued against a signature.", "key_case",
		[{"t": "print_trace", "marks": prof, "object": "pouzdro"}], {"code": "O-01", "print_of": alt, "marks": prof})
	var t_out: int = W[0] - r.randi_range(100, 150) * 60
	if ctx.get("later_shift",false):t_out = W[0]-42*60
	var t_back: int = W[0] - r.randi_range(45, 75) * 60
	if ctx.get("later_shift",false):t_back = W[0]-32*60
	var t_hand: int = W[0] - r.randi_range(6, 20) * 60
	var t_k: int = t_back + r.randi_range(8, maxi(9, (t_hand - t_back) / 60 - 8)) * 60
	_ev(ctx, "vydejka_klic", "doc", "", "vydejka", "Key issue register",
		"%s key issued at %s, signed for by %s. The return column is blank." % [cap(rn), ck(t_out), pa["name"]],
		"The register covers routine issues only. There is no later entry for this key.", "key_register",
		[{"t": "key_hold", "person": alt, "from": t_out, "key": place}], {"phase": "early"})
	_ev(ctx, "vraceni", "doc", "", "vraceni", "Key return slip",
		"%s · %s returned the %s key. %s took it and hung it on the board." % [ck(t_back), pa["name"], rn, staff[0][0]],
		"Returns go on separate slips, not into the issue register.", "key_return",
		[{"t": "key_return", "person": alt, "at": t_back, "key": place}], {"phase": "late"})
	var alt_paths := r.randi() % 3
	if alt_paths == 1:
		_ev(ctx, "kontrola_tabule", "doc", "", "kontrola_tabule", "Night patrol · key board check",
			"%s · the %s key is on its hook. Signed by %s." % [ck(t_k), rn, staff[1][0]],
			"The board is checked on every round past the desk.", "board_check",
			[{"t": "key_board", "at": t_k, "key": place}], {"phase": "late"})
	_ev(ctx, "predani", "doc", "", "predani", "Out-of-hours key issue · porter’s notebook",
		"%s · %s took the %s key from the board. “Just for a minute. I’ll bring it back.” Issued by %s. Return column blank." % [ck(t_hand), pc["name"], rn, staff[0][0]],
		"When the store is closed, key issues go in this notebook instead of the register.", "porter_notebook",
		[{"t": "key_hold", "person": culprit, "from": t_hand, "key": place}, {"t": "key_board", "at": t_hand, "key": place}], {"phase": "late"})
	if alt_paths == 2:
		var t_obs: int = t_hand + r.randi_range(2, 4) * 60
		_ev(ctx, "pozorovani", "doc", "", "pozorovani", "Morning meeting minutes",
			"Minutes taken by %s. A cleaner from the next corridor said that at %s she saw %s unlock the %s with the key from the board." % [staff[2][0], ck(t_obs), pc["name"], rn],
			"The cleaner was an agency temp and is not on the attendance list.", "meeting_minutes",
			[{"t": "key_hold", "person": culprit, "from": t_obs, "key": place}], {"phase": "late"})
	_cards(ctx, "otisk")
	pa["claim"] = "I had the %s key for work in the afternoon, then I returned it. In the evening I was on my own and nobody saw me." % rn
	pc["claim"] = "I never had the key to the %s that evening." % rn
	c["theory_person"] = alt
	c["links"] = ["The print on the case is %s’s. %s touched it, and the register shows %s had the key from %s." % [pa["name"], cap(he(pa["gender"])), he(pa["gender"]), ck(t_out)],
		("The return slip shows the key back on the board at %s, long before the attack. The print alone cannot establish when the case was touched." % ck(t_back)) if alt_paths != 1 else
			("The key was returned at %s and was on its hook at %s. The print alone cannot establish when the case was touched." % [ck(t_back), ck(t_k)]),
		"At %s %s took the key from the board (porter’s notebook). At the relevant time only %s held it." % [ck(t_hand), pc["name"], he(pc["gender"])]]
	c["decisive_ids"] = ["vraceni", "predani"]
	c["decisive"] = "A print proves contact with the case, not when. The register makes a strong theory, the return slip breaks it and the porter’s notebook shows who held the key at the relevant time."
	var key_docs := ["vraceni", "kontrola_tabule", "predani", "pozorovani"]
	var all_key := ["pouzdro", "karty_otisk1", "karty_otisk2", "vydejka_klic"] + key_docs
	c["story_checks"] = [
		[all_key, [alt, culprit], "before the key records: two remain"],
		[key_docs, [alt], "register without the return: a strong but wrong theory"],
		[["predani", "pozorovani"], [alt, culprit], "after the return the theory falls apart: two again"],
		[["vraceni", "kontrola_tabule"], [culprit], "other route: the notebook alone shows the key left the board"],
		[[], [culprit], "whole file"],
	]

## Blood: presence or act. Two people share the readable markers; an alibi decides.
static func _mech_blood(ctx: Dictionary, culprit: String, alt: String, W: Array, blood_only: Array) -> void:
	var c: Dictionary = ctx["c"]
	var pmap: Dictionary = ctx["pmap"]
	var key: Array = ctx["key"]
	var r := _rng(key + ["blood"])
	var place: String = c["truth"]["place"]
	var cprof: Array = pmap[culprit]["blood"]
	_sample(ctx, "krev_utocnika", place, "Someone else’s blood drops", culprit, cprof, 2)
	_cards(ctx, "krev")
	var a0: int = W[0] - r.randi_range(10, 30) * 60
	var a1: int = W[1] + r.randi_range(10, 30) * 60
	var pa: Dictionary = pmap[alt]
	var tpl: Array = (D.ALIBI[int(c["map"])] as Array)[r.randi() % 7]
	var txt: String = String(tpl[2]).replace("{names}", pa["name"]).replace("{from}", ck(a0)).replace("{to}", ck(a1))
	_ev(ctx, "alibi_krev", "doc", "", "alibi", "%s · separate sheet" % tpl[1], txt, "Source: %s." % tpl[3], "alibi_blood",
		[{"t": "alibi", "persons": [alt], "from": a0, "to": a1}], {"phase": "late"})
	pmap[culprit]["claim"] = "I didn’t cut myself. That blood isn’t mine."
	pa["claim"] = "I’ve had a dressing on since the morning. I cut myself at work."
	c["links"] = ["There is someone else’s blood at the scene. Its readable markers %s match only two people." % " · ".join(cprof.slice(0, 2)),
		"%s has the same markers but a recorded alibi for the relevant time (%s)." % [pa["name"], String(tpl[1]).to_lower()],
		"The examination shows the attacker was cut in the struggle, so the foreign blood at the scene belongs to the attack."]
	c["decisive_ids"] = ["alibi_krev"]
	c["decisive"] = "Matching blood markers only show whose blood it is. Two people share the readable markers; the alibi decides."
	if r.randf() < 0.5:
		pmap[culprit]["workroom"] = place
		pmap[culprit]["claim"] = "I work in the %s every week. My blood there would mean nothing." % c["room_names"][place]
	c["theory_person"] = alt
	c["story_checks"] = [
		[["alibi_krev"], [alt, culprit], "without the alibi: the blood fits two people"],
		[[], [culprit], "whole file"],
	]

## Limited view: a witness saw the theory person heading for the scene, but from
## where she stood she could see only the end of the corridor.
static func _mech_witness(ctx: Dictionary, culprit: String, alt: String, W: Array) -> void:
	var c: Dictionary = ctx["c"]
	var pmap: Dictionary = ctx["pmap"]
	var r := _rng(ctx["key"] + ["witness"])
	var staff: Array = ctx["staff"]
	var place: String = c["truth"]["place"]
	var rn: Dictionary = c["room_names"]
	var pa: Dictionary = pmap[alt]
	var pc: Dictionary = pmap[culprit]
	var t_seen: int = W[0] - r.randi_range(3, 8) * 60
	var wit: Array = staff[3]
	var side: String = rn[["S", "A", "T"][r.randi() % 3]]
	_ev(ctx, "svedek", "doc", "", "witness", "Statement of %s" % wit[0],
		"“At about %s I saw %s pass the desk. I thought they were heading for the %s. From my seat at the %s I lost sight of them before they went in.”" % [ck(t_seen), pa["name"], rn[place], rn["R"]],
		"Taken the next morning. The witness was %s and did not leave the desk." % wit[2], "witness_statement", [], {"phase": "early"})
	var a0: int = t_seen + 60
	var a1: int = W[1] + r.randi_range(10, 30) * 60
	_ev(ctx, "pohled", "doc", "", "witness", "Corridor plan with the sightline",
		"The pencil line starts at the %s desk and stops where the witness lost sight of the person. Two destinations were circled for follow-up: the %s and the %s." % [rn["R"], rn[place], side],
		"Pencil note: “Check both destinations. No one saw which door they used.”", "sightline", [], {"phase": "early"})
	_ev(ctx, "alibi_svedek", "doc", "", "alibi", "%s work sheet" % side,
		"%s signed in at the %s at %s and worked there without a break until %s, checked by %s." % [pa["name"], side, ck(a0), ck(a1), staff[4][0]],
		"The %s door has a bell that rings whenever it opens; it did not ring again before %s." % [side, ck(a1)], "sight_alibi",
		[{"t": "alibi", "persons": [alt], "from": a0, "to": a1}], {"phase": "late"})
	var passers: Array = _shuf((ctx["ids"] as Array).filter(func(x: String) -> bool: return x != culprit and x != alt), ctx["key"] + ["passers"]).slice(0, 2) + [culprit]
	passers = _shuf(passers, ctx["key"] + ["passers2"])
	_ev(ctx, "desk_log", "doc", "", "kody", "%s desk log" % rn["R"],
		"People who passed the %s desk after %s: %s. Nobody wrote down where they went next." % [rn["R"], ck(W[0] - 2400), ", ".join(passers.map(func(x: String) -> String: return pmap[x]["name"]))],
		"The desk log records passing, not destination.", "desk_log", [])
	pa["claim"] = "Yes, I passed the desk. I went to the %s and stayed there." % side
	pc["claim"] = "I didn’t go near the %s. Ask whoever was at the desk." % rn[place]
	c["theory_person"] = alt
	c["links"] = ["%s saw %s passing the desk. No one confirmed entry to the %s from the %s." % [wit[0], pa["name"], rn[place], rn["R"]],
		"The %s work sheet places %s there from %s until %s." % [side, pa["name"], ck(a0), ck(a1)],
		"The witness did not see who entered the %s. The other evidence has to answer that." % rn[place]]
	c["decisive_ids"] = ["alibi_svedek"]
	c["decisive"] = "The witness lost sight of the person after they passed the desk. The work sheet shows where that person really went."
	c["story_checks"] = [
		[["alibi_svedek"], [alt, culprit], "without the work sheet: two remain"],
		[[], [culprit], "whole file"],
	]

## Reference cards: blood or fingerprints, split into two folders.
static func _cards(ctx: Dictionary, kind: String) -> void:
	var c: Dictionary = ctx["c"]
	var key: Array = ctx["key"]
	var ids: Array = ctx["ids"]
	var pmap: Dictionary = ctx["pmap"]
	var order: Array = _shuf(ids, key + ["cards", kind])
	var half := order.size() / 2
	var parts := [order.slice(0, half), order.slice(half)]
	var all := {}
	for i in 2:
		var mp := {}
		var lines := []
		for pid: String in parts[i]:
			var prof: Array = pmap[pid]["blood"] if kind == "krev" else pmap[pid]["print"]
			mp[pid] = prof
			all[pid] = prof
			lines.append("%s: %s" % [pmap[pid]["name"], " · ".join(prof)])
		var title := ("Blood marker cards · folder %d" if kind == "krev" else "Fingerprint cards · folder %d") % (i + 1)
		_ev(ctx, "karty_%s%d" % [kind, i + 1], "doc", "", "karty_krev" if kind == "krev" else "karty_otisk", title, "Reference cards: " + "; ".join(lines) + ".",
			"These cards are for laboratory comparison only.", "cards_%s_%d" % [kind, i], [{"t": "profiles", "kind": kind, "map": mp}])
	c["profiles_" + kind] = all


# ------------------------------------------------------------ characteristics
## The culprit’s three characteristics: a physical trace for each, plus records that
## tie the traces to the attack. One ordinary example elsewhere is not tied to anything.
static func _traits(ctx: Dictionary, culprit: String) -> void:
	var c: Dictionary = ctx["c"]
	var map: int = int(c["map"])
	var key: Array = ctx["key"]
	var rn: Dictionary = c["room_names"]
	var place: String = c["truth"]["place"]
	var codes: Array = signature(culprit)
	var order: Array = _shuf(codes, key + ["trait_order"])
	var staff: Array = ctx["staff"]
	var year: String = String(c["date"]).right(4)
	for code: String in order:
		var tr: Array = D.TRACES[code][map]
		var info: Dictionary = D.TRAITS[code]
		var found_as: String = {"A": "the original lock, still in place", "B": "a fragment kept in a sealed %s evidence bag" % year, "C": "fibres kept in a sealed %s evidence bag" % year,
			"D": "the original object, never opened since", "E": "the original book with its copy", "F": "the original sheet"}[code]
		_ev(ctx, "trait_" + code, "trait", "", "trait", cap(String(tr[0])),
			"%s. Found as %s. %s" % [cap(String(tr[0])), found_as, info["action"]],
			"A characteristic alone does not say whose it is or when it was made. Check what connects it to the night of the attack.", "trait_" + code,
			[{"t": "sig_trace", "code": code, "trace": "trait_" + code}], {"trait": code, "method": info["method"], "found_as": found_as})
	# two connecting records: a period scene photograph and the evidence log
	var first: Array = order.slice(0, 2)
	var last: Array = order.slice(2)
	var y_photo := "Scene photographs, %s" % c["date"]
	var lines := []
	for code: String in first:
		lines.append("%s at the time of the attack" % String(D.TRACES[code][map][1]))
	_ev(ctx, "scene_photos", "photo", "", "link", y_photo,
		"Period photographs taken in the %s the same night. Frames 4–9 show %s, already there when the police arrived." % [rn[place], " and ".join(lines)],
		"Photographer’s note: “Nothing was moved before these frames.” The photographs connect these traces to the attack, not to a person.", "scene_photos",
		[{"t": "sig_link", "traces": first.map(func(x: String) -> String: return "trait_" + x)}], {"phase": "early"})
	var lc: String = last[0]
	_ev(ctx, "evidence_log", "doc", "", "link", "Evidence log of the first inquiry",
		"Entry by %s: %s recorded and secured on the night of the attack, as part of the scene in the %s. Chain of custody signed at each handover." % [staff[5][0], cap(String(D.TRACES[lc][map][1])), rn[place]],
		"The log connects the trace to the attack. It does not name anyone.", "evidence_log",
		[{"t": "sig_link", "traces": ["trait_" + lc]}], {"phase": "late"})
	# an ordinary example of another characteristic, with no connection to the night
	var not_mine: Array = D.TRAIT_ORDER.filter(func(x: String) -> bool: return not x in codes)
	var amb: String = not_mine[_h(key + ["ambient"]) % not_mine.size()]
	_ev(ctx, "ambient_" + amb, "trait", "", "ambient", cap(String(D.AMBIENT[amb][map])),
		"%s. It looks like the %s described in the Field Guide." % [cap(String(D.AMBIENT[amb][map])), D.TRAITS[amb]["name"]],
		"Nothing records when this was made or connects it to the night of the attack. It may be years older or newer.", "ambient_" + amb,
		[{"t": "sig_trace", "code": amb, "trace": "ambient_" + amb, "ambient": true}], {"trait": amb, "method": D.TRAITS[amb]["method"], "ambient": true, "found_as": "an ordinary object in the building"})


# ------------------------------------------------------------ story
static func _finish(ctx: Dictionary, culprit: String, alt: String, W: Array, item: Array, prem: Dictionary) -> void:
	var c: Dictionary = ctx["c"]
	var pmap: Dictionary = ctx["pmap"]
	var v: Dictionary = c["victim"]
	var cp: Dictionary = pmap[culprit]
	var rn: Dictionary = c["room_names"]
	var M: Dictionary = D.MAPS[int(c["map"])]
	var rs := _rng(ctx["key"] + ["story"])
	var theory: String = String(c.get("theory_person", alt))
	var tp: Dictionary = pmap[theory]
	var motive: String = String(prem["motive"]).replace("{victim}", v["name"])
	var reason: String = String(prem["reason"])
	var original: String = String(prem["original"]).replace("{theory}", tp["name"]).replace("{victim}", v["name"])
	var rels := ["had argued with {v} about the evening’s work", "owed {v} money and kept putting off repayment",
		"had been reported to the management by {v} a week earlier", "was competing with {v} for the same contract",
		"had been told by {v} that the visit would be reported", "was refused a signature by {v} that evening"]
	rels = _shuf(rels, ctx["key"] + ["relations"])
	var rel_people: Array = [theory, culprit] + _shuf((ctx["ids"] as Array).filter(func(x: String) -> bool: return x != theory and x != culprit), ctx["key"] + ["rel_more"]).slice(0, 1 + rs.randi() % 2)
	for i in rel_people.size():
		pmap[rel_people[i]]["relation"] = String(rels[i % rels.size()]).replace("{v}", v["name"])
	var seen_by: Array = (c["persons"] as Array).filter(func(p: Dictionary) -> bool: return p["id"] != culprit and p["id"] != theory)
	var sb: Dictionary = seen_by[rs.randi() % seen_by.size()] if not seen_by.is_empty() else tp
	var t_seen: int = W[0] - rs.randi_range(12, 35) * 60
	if ctx.get("later_shift",false):t_seen=W[0]-37*60
	var found: int = int(c["found_time"])
	var intro := "%s, %s. At %s the night staff found %s, %s, dead in the %s." % [M["name"], c["date"], ck(found), v["name"], v["role"], rn[c["find_place"]]]
	var known_lines := ["Time of discovery: %s." % ck(found)]
	if c["known_facts"].has("window"):
		known_lines.append("Time of the attack is on record: %s (the victim’s call was cut off)." % cw(W))
	else:
		known_lines.append("Time of the attack: unknown. Only the time of discovery is certain.")
	if c["known_facts"].has("place"):
		known_lines.append("The attack happened where the body was found: the %s." % rn[c["truth"]["place"]])
	else:
		known_lines.append("The body was found in the %s. Whether the attack happened there is not established." % rn[c["find_place"]])
	if ctx.get("duty_register", false):
		known_lines.append("The evening register lists %d people for enquiry. Find the attendance list at the %s." % [(c["persons"] as Array).size(), rn["R"]])
	else:
		known_lines.append("The building was locked for the night with %d people inside (attendance list at the %s)." % [(c["persons"] as Array).size(), rn["R"]])
	c["title"] = "%s · %s" % [prem["title"], v["name"]]
	c["reason_id"] = prem["id"]
	c["original_id"] = prem["id"]
	c["last_seen"] = {"person": sb["id"], "t": t_seen}
	c["report"] = "%s %s %s was last reliably seen by %s at %s." % [intro, motive, v["first"], sb["name"], ck(t_seen)]
	c["original"] = original
	c["known"] = " ".join(known_lines)
	c["reason"] = reason
	c["motive"] = motive
	if ctx.get("duty_register", false):
		c["open"] = "Who on the evening register was with %s at the decisive moment?" % v["first"]
	else:
		c["open"] = "Who among the %d people inside the %s was with %s at the decisive moment?" % [(c["persons"] as Array).size(), M["name"], v["first"]]
	c["first_task"] = "Start where the body was found, in the %s, and with the attendance list at the %s." % [rn[c["find_place"]], rn["R"]]
	var moved := " Then %s moved the body to the %s." % [he(cp["gender"]), rn[c["find_place"]]] if c["find_place"] != c["truth"]["place"] else ""
	c["story"] = "%s met %s in the %s at %s and struck %s with %s.%s" % [cp["name"], v["name"], rn[c["truth"]["place"]], ck(int(c["attack"])), him(v["gender"]), item[1], moved]
	c["consequence"] = String(prem["consequence"])
	c["landmark"] = M["name"]
	for p: Dictionary in c["persons"]:
		p["statement"] = [p.get("claim", "I was %s. I didn’t see anything unusual." % p["detail"])]
		p["followups"] = []
	# follow-up questions open only when the player presents the record that prompts them
	var dec: Array = (c.get("decisive_ids", []) as Array).duplicate()
	for id: String in dec:
		tp["followups"].append({"evidence": id, "line": "Yes, that’s right, and it’s what I told them at the time. Nobody listened."})
		cp["followups"].append({"evidence": id, "line": "I don’t remember the details any more. It was a long time ago."})
	for id: String in ["scene_photos", "evidence_log"]:
		cp["followups"].append({"evidence": id, "line": "Plenty of people use things like that. It doesn’t point to me."})
		tp["followups"].append({"evidence": id, "line": "I never saw those photographs. Does that change anything?"})
	for e: Dictionary in ctx["ev"]:
		for fa: Dictionary in e["facts"]:
			if fa["t"] == "alibi":
				for pid: String in fa["persons"]:
					if pid != theory:
						pmap[pid]["followups"].append({"evidence": e["id"], "line": "That sheet is right. I was there the whole time and other people saw me."})
	c["decoy_keys"] = []


# ------------------------------------------------------------ placement
static func _place_all(ctx: Dictionary) -> void:
	var c: Dictionary = ctx["c"]
	var key: Array = ctx["key"]
	var used: Dictionary = ctx["used"]
	var floor_used := {}
	for e: Dictionary in ctx["ev"]:
		if e["kind"] == "intro":
			continue
		if e.get("floor", false):
			var opts: Array = _shuf(range(FLOOR_POS.size()), key + ["floor", e["id"]])
			for i: int in opts:
				var k := "%s/f%d" % [e["room"], i]
				if not floor_used.has(k):
					floor_used[k] = true
					e["spot"] = "f%d" % i
					e["floor_pos"] = [FLOOR_POS[i][0], FLOOR_POS[i][1]]
					if c.has("layout_seed"):
						for j in 2:
							e.floor_pos[j] += (_h(key+["floor_shift",k,j])%81 - 40)*0.001
					e["spot_label"] = "%s · %s" % [c["room_names"][e["room"]], FLOOR_POS[i][2]]
					e["title"] = "%s · %s" % [String(e.get("title_base", e["title"])), FLOOR_POS[i][2]]
					e["front"] = "Dried bloodstain in the %s, %s. A sample can be taken." % [c["room_names"][e["room"]], FLOOR_POS[i][2]]
					break
			continue
		var rooms: Array = CARRIER_ROOMS.get(e["carrier"], ["R", "S", "A"]).duplicate()
		if e["room"] != "":
			rooms = [e["room"]]
		elif e.has("phase"):
			var gated: Array = ctx["gated"]
			var want_late: bool = e["phase"] == "late"
			var pick: Array = rooms.filter(func(x: String) -> bool: return (x in gated) == want_late)
			if pick.is_empty() and want_late:
				pick = ["A", "L"].filter(func(x: String) -> bool: return x in gated)
				if pick.is_empty():
					pick = gated.duplicate()
			if not pick.is_empty():
				rooms = pick
		rooms = rooms.map(func(x: String) -> String: return c["truth"]["place"] if x == "*place" else (c["find_place"] if x == "*find" else x))
		var cands := []
		for room: String in rooms:
			for pi in SPOT_POS.size():
				cands.append([room, pi])
		cands = _shuf(cands, key + ["spot", e["id"]])
		var ok := false
		for cd: Array in cands:
			var room: String = cd[0]
			var k := "%s/s%d" % [room, cd[1]]
			if used.has(k):
				continue
			used[k] = true
			var furn: Array = SPOT_FURN[room][(_h(key + ["furniture", k])) % (SPOT_FURN[room] as Array).size()]
			var pos: Array = SPOT_POS[cd[1]]
			e["room"] = room
			e["spot"] = "s%d" % cd[1]
			e["spot_side"] = pos[0]
			e["spot_t"] = pos[1]
			if c.has("layout_seed"):
				e.spot_t = clampf(float(pos[1]) + (_h(key+["lateral",k])%101 - 50)*0.001,0.16,0.84)
			e["spot_model"] = furn[0]
			e["spot_label"] = "%s · %s %s" % [c["room_names"][room], furn[1], SIDE_NAME[pos[0]]]
			e["front"] = String(e["front"]).replace("{spot}", "%s %s" % [furn[1], SIDE_NAME[pos[0]]])
			ok = true
			break
		if not ok:
			c["error"] = "no place for %s" % e["id"]
			return


# ------------------------------------------------------------ solver
static func solve(c: Dictionary, found: Array) -> Array:
	var facts := []
	for e: Dictionary in found:
		for f: Dictionary in e["facts"]:
			var ff := f.duplicate()
			ff["_src"] = e["id"]
			facts.append(ff)
	var have := {}
	for e: Dictionary in found:
		have[e["id"]] = true
	var derived := derive(facts, have)
	var persons: Array = (c["persons"] as Array).map(func(p: Dictionary) -> String: return p["id"])
	var circle := facts.any(func(f: Dictionary) -> bool: return f["t"] == "circle")
	if not circle:
		persons.append(UNKNOWN)
	var items: Array = (c["items_list"] as Array).map(func(i: Dictionary) -> String: return i["id"])
	var out := []
	for p: String in persons:
		for it: String in items:
			for pl: String in c["places"]:
				for w: String in c["windows"]:
					var h := [p, it, pl, w]
					if violation(h, facts, derived).is_empty():
						out.append(h)
	return out

## Characteristics count only when the trace and a record connecting it to the
## attack were both found. Unknown never excludes anyone.
static func derive(facts: Array, have: Dictionary) -> Dictionary:
	var out := NG.derive(facts, have)
	var traces := {}
	var links := {}
	var reg := {}
	for f: Dictionary in facts:
		match String(f["t"]):
			"sig_trace":
				if not f.get("ambient", false):
					traces[f["trace"]] = f
			"sig_link":
				for t: String in f["traces"]:
					links[t] = f["_src"]
			"registry":
				reg = f["map"]
	if facts.any(func(record):return record.t=="file_anchor"):
		var matched:=preload("res://scripts/cases/property_argument.gd").resolve(facts)
		if not matched.is_empty():out.checked_item=matched
	if facts.any(func(record):return record.t=="recovered_tag"):
		var index := {}
		var token := ""
		var src := ""
		for fact: Dictionary in facts:
			if fact.t=="return_index": index=fact.entries
			if fact.t=="recovered_tag":
				token=fact.tag
				src=fact._src
		if index.has(token):
			out.checked_item={"t":"item","item":index[token],"_src":src,"srcs":[src,"returns"]}
	var linked := []
	for t: String in traces:
		if links.has(t):
			linked.append({"code": traces[t]["code"], "_src": links[t], "trace": traces[t]["_src"]})
	out["sig_linked"] = linked
	out["registry"] = reg
	return out

static func violation(h: Array, facts: Array, derived: Dictionary = {}) -> Dictionary:
	if derived.is_empty():
		var have := {}
		for f: Dictionary in facts:
			have[f.get("_src", "")] = true
		derived = derive(facts, have)
	var p: String = h[0]
	if derived.has("checked_item") and derived.checked_item.item!=h[1]:
		return derived.checked_item
	var reg: Dictionary = derived.get("registry", {})
	if p != UNKNOWN and not reg.is_empty():
		for s: Dictionary in derived.get("sig_linked", []):
			if not s["code"] in (reg.get(p, []) as Array):
				return {"t": "sig", "code": s["code"], "_src": s["_src"], "trace": s["trace"]}
	return NG.violation(h, facts, derived)

static func truth_tuple(c: Dictionary) -> Array:
	return NG.truth_tuple(c)

static func ev_text(e: Dictionary) -> String:
	return NG.ev_text(e)

## Profile filter used by the People page: positive characteristics only.
static func matching(ids: Array, codes: Array) -> Array:
	return ids.filter(func(pid: String) -> bool:
		var s: Array = signature(pid)
		for code: String in codes:
			if not code in s:
				return false
		return true)


# ------------------------------------------------------------ validation
static func validate(c: Dictionary) -> Array:
	var errs := []
	var blind := c.duplicate(true)
	blind.erase("truth")
	blind.erase("alt")
	var ev: Array = c["evidence"]
	var sols := solve(blind, ev)
	var truth := truth_tuple(c)
	if sols.size() != 1:
		errs.append("solutions: %d" % sols.size())
	elif sols[0] != truth:
		errs.append("solution does not match the truth")
	var sig_ids := ev.filter(func(e: Dictionary) -> bool: return e["id"].begins_with("trait_") or e["id"].begins_with("ambient_") or e["id"] in ["scene_photos", "evidence_log"]).map(func(e: Dictionary) -> String: return e["id"])
	# the case must still turn without the characteristics (the structure is real)
	for sc: Array in c.get("story_checks", []):
		var part := ev.filter(func(e: Dictionary) -> bool: return not e["id"] in sc[0] and not e["id"] in sig_ids)
		var got := _who(blind, part)
		if sc[1] is Dictionary:
			if got.size() < int(sc[1]["min"]) or not (sc[1]["has"] as Array).all(func(x: String) -> bool: return x in got):
				errs.append("stage “%s”: %s" % [sc[2], str(got)])
			continue
		var want: Array = (sc[1] as Array).duplicate()
		want.sort()
		if got != want:
			errs.append("stage “%s”: %s instead of %s" % [sc[2], str(got), str(want)])
	# characteristics route: intro + traces + links alone leave exactly the culprit
	var basic := ev.filter(func(e: Dictionary) -> bool: return e["id"] == "uvod" or e["id"] in sig_ids)
	var got_sig := _who(blind, basic)
	if c.get("link_count",3)==3 and got_sig != [c["truth"]["person"]]:
		errs.append("characteristics alone leave %s" % str(got_sig))
	# without the connecting records the traces exclude nobody
	var unlinked := basic.filter(func(e: Dictionary) -> bool: return not e["id"] in ["scene_photos", "evidence_log"])
	if _who(blind, unlinked).size() != (c["persons"] as Array).size():
		errs.append("unconnected traces exclude people")
	# inactive people never appear in the case
	var names := {}
	for p: Dictionary in c["persons"]:
		names[p["id"]] = p["name"]
	for pid: String in c["not_involved"]:
		var nm: String = person(pid)["name"]
		for e: Dictionary in ev:
			if e["id"] == "absent":
				continue
			if ev_text(e).contains(nm):
				errs.append("%s (not involved) appears in %s" % [nm, e["id"]])
		for k: String in ["report", "original", "story", "motive"]:
			if String(c.get(k, "")).contains(nm):
				errs.append("%s (not involved) appears in %s" % [nm, k])
	# victim and staff never collide with the registry
	for p: Dictionary in D.PEOPLE:
		if p["name"] == c["victim"]["name"] or p["name"] in c["staff_names"]:
			errs.append("name collision %s" % p["name"])
	# the culprit’s three characteristics are all reachable
	for code: String in signature(c["truth"]["person"]):
		if not ev.any(func(e: Dictionary) -> bool: return e["id"] == "trait_" + code):
			errs.append("characteristic %s missing" % code)
	for e: Dictionary in ev:
		if e.get("incomplete", false) and not e["facts"].is_empty():
			errs.append("incomplete record %s used as an alibi" % e["id"])
	for pid: String in names:
		var hit := false
		for e: Dictionary in ev:
			if e["id"] in ["soupis", "uvod"]:
				continue
			if ev_text(e).contains(names[pid]):
				hit = true
		if not hit:
			errs.append("%s has no link to the case" % names[pid])
	var cul: String = names[c["truth"]["person"]]
	for e: Dictionary in ev:
		var txt := ev_text(e)
		if txt.contains(cul):
			var others := 0
			for pid: String in names:
				if pid != c["truth"]["person"] and txt.contains(names[pid]):
					others += 1
			if others == 0 and not e["id"] in ["predani", "pozorovani"]:
				errs.append("%s names only the culprit" % e["id"])
	for e: Dictionary in ev:
		var txt := String(e["front"]) + " " + String(e["back"])
		for f: Dictionary in e["facts"]:
			if f["t"] == "alibi":
				for pid: String in f["persons"]:
					if not txt.contains(names[pid]):
						errs.append("%s: name missing" % e["id"])
				if not txt.contains(ck(int(f["from"]))):
					errs.append("%s: time missing" % e["id"])
			if f["t"] == "codes":
				for code: String in f["map"]:
					if not txt.contains("%s %s" % [code, names[f["map"][code]]]):
						errs.append("%s: code %s does not match the name" % [e["id"], code])
			if f["t"] == "profiles":
				for pid: String in f["map"]:
					if pid != "victim" and not txt.contains("%s: %s" % [names[pid], " · ".join(f["map"][pid])]):
						errs.append("%s: card %s does not match the name" % [e["id"], pid])
	var reach := G.reachable_rooms(c)
	var spots := {}
	for e: Dictionary in ev:
		if e["kind"] == "intro":
			continue
		if not reach.has(e["room"]):
			errs.append("%s unreachable" % e["id"])
		var k := "%s/%s" % [e["room"], e.get("spot", "?")]
		if spots.has(k):
			errs.append("two items at %s" % k)
		spots[k] = true
		if e.get("spot", "") == "":
			errs.append("%s has no place" % e["id"])
	return errs

static func _who(c: Dictionary, part: Array) -> Array:
	var w := {}
	for s: Array in solve(c, part):
		w[s[0]] = true
	var got: Array = w.keys()
	got.sort()
	return got
