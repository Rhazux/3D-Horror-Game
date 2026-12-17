extends RefCounted
## Generátor nových spisů (kódy N…): libovolná mapa × obtížnost, 6/8/12/20 skutečných
## podezřelých, čtyři mechanismy dokazování (synchronizace záznamů, předmět pod číslem,
## otisk na pouzdru s předávkou, krevní znaky). Nejdřív se sestaví průběh události, z něj
## podklady, pak je řešič (bez znalosti pachatele) ověří.

const D := preload("res://scripts/cases/nc_data.gd")
const V1 := preload("res://scripts/cases/nc_gen_v1.gd")   # zmrazená pravidla 0.11 (kódy N??1-…)
const G := preload("res://scripts/cases/case_generator.gd")
const L := preload("res://scripts/cases/case_library.gd")
const UNKNOWN := "?"
const OPEN_END := 1 << 30   # držení klíče bez známého konce
const MAX_ATTEMPTS := 24
const PERSON_FACTS := ["alibi", "group_alibi", "sync", "holder_parts", "blood", "key_hold", "key_return", "key_board"]
const HISTORY_PATH := "user://case_history_nc.json"
const DIMS := ["who", "item", "place", "window"]

static func _h(parts: Array) -> int:
	return G._h(parts)


static func _rng(parts: Array) -> RandomNumberGenerator:
	return G._rng(parts)


static func _shuf(arr: Array, parts: Array) -> Array:
	return G._shuffled(arr, parts)


static func _g(gender: String, m: String, f: String) -> String:
	return f if gender == "f" else m


static func tstr(t: int, secs := false) -> String:
	var a := posmod(21 * 3600 + t, 86400)   # časy před 21.00 (např. výdej klíče) i po půlnoci
	var h := a / 3600
	var m := (a % 3600) / 60
	var s := a % 60
	return ("%d.%02d.%02d" % [h, m, s]) if secs else ("%d.%02d" % [h, m])


static func wstr(w: Array) -> String:
	return "%s až %s" % [tstr(w[0]), tstr(w[1])]


# ============================================================ kódy
static func encode_code(map: int, diff: int, seed_v: int, attempt: int, ver: int = D.GEN_VERSION) -> String:
	var s := ""
	var v := seed_v
	for i in 5:
		s = G.B32[v % 32] + s
		v /= 32
	return "N%d%d%d-%s-%s" % [map + 1, diff + 1, ver, s, G.B32[attempt % 32]]


static func decode_code(code: String) -> Dictionary:
	var c := code.strip_edges().to_upper().replace(" ", "")
	var watch:=c.ends_with("-P1")
	if watch:c=c.trim_suffix("-P1")
	var parts := c.split("-")
	if parts.size() != 3 or parts[0].length() != 4 or parts[0][0] != "N" or parts[1].length() != 5 or parts[2].length() != 1:
		return {}
	var map := int(parts[0][1]) - 1
	var diff := int(parts[0][2]) - 1
	var ver := int(parts[0][3])
	if watch and ver!=9:return {}
	if map < 0 or map > 3 or diff < 0 or diff > 3:
		return {}
	var seed_v := 0
	for ch in parts[1]:
		var i := G.B32.find(ch)
		if i < 0:
			return {}
		seed_v = seed_v * 32 + i
	var attempt := G.B32.find(parts[2])
	if attempt < 0:
		return {}
	var parts_out:={"map": map, "diff": diff, "version": ver, "seed": seed_v, "attempt": attempt}
	if watch:parts_out.perception=1
	return parts_out


## Pravidla, podle kterých spis vznikl (řešič, kontrola a texty hodnocení se řídí jimi).
static func rules_for(c: Dictionary) -> Variant:
	var v := int(c.get("gen_version", D.GEN_VERSION))
	if v in [3,4,5,6,7,8,9]:
		return load("res://scripts/cases/nc_gen_v3.gd")
	return V1 if v == 1 else load("res://scripts/cases/nc_generator.gd")


static func is_code(code: String) -> bool:
	return code.strip_edges().to_upper().begins_with("N")


static func from_code(code: String) -> Dictionary:
	var d := decode_code(code)
	if d.is_empty():
		return {}
	if int(d["version"]) == 1:
		return V1.from_code(code)   # kód vydaný v 0.11: přesně tentýž případ podle původních pravidel
	if int(d["version"]) == 9:
		return load("res://scripts/cases/nc_gen_v9.gd").from_code(code)
	if int(d["version"]) == 8:
		return load("res://scripts/cases/nc_gen_v8.gd").from_code(code)
	if int(d["version"]) == 7:
		return load("res://scripts/cases/nc_gen_v7.gd").from_code(code)
	if int(d["version"]) == 6:
		return load("res://scripts/cases/nc_gen_v6.gd").from_code(code)
	if int(d["version"]) == 5:
		return load("res://scripts/cases/nc_gen_v5.gd").from_code(code)
	if int(d["version"]) == 4:
		return load("res://scripts/cases/nc_gen_v4.gd").from_code(code)
	if int(d["version"]) == 3:
		return load("res://scripts/cases/nc_gen_v3.gd").from_code(code)   # 0.14: stálý registr osob
	if int(d["version"]) != D.GEN_VERSION:
		return {"error": "This version of the game cannot read cases from edition %d." % int(d["version"])}
	var c := build_case(int(d["map"]), int(d["diff"]), int(d["seed"]), int(d["attempt"]))
	if c.is_empty() or not validate(c).is_empty():
		return {"error": "This code does not match a valid case."}
	return c


## Nový spis. `last_spots` = rozmístění posledního nového spisu na téže mapě
## ({role stopy: "místnost/místo"}); pokusy se zkoušejí, dokud se opakující role nepřesunou.
static func generate_new(map: int, diff: int, seed_v: int, last_spots: Dictionary = {}, log: Array = []) -> Dictionary:
	var fallback := {}
	var best := {}
	var best_same := 999
	for attempt in MAX_ATTEMPTS:
		var c := build_case(map, diff, seed_v, attempt)
		if c.is_empty():
			log.append("pokus %d: neplatná kombinace" % attempt)
			continue
		var errs := validate(c)
		if not errs.is_empty():
			log.append("pokus %d (%s): %s" % [attempt, c["mechanism"], "; ".join(errs)])
			continue
		if fallback.is_empty():
			fallback = c
		var same := spots_same(c, last_spots)
		# střídání: jiný mechanismus než poslední dva spisy na mapě, jiný důvod znovuotevření
		# a jiná místnost rozhodujícího podkladu (jen dokud to jde; pokusy jsou v kódu)
		var stale := 0
		if c["variant"] in (last_spots.get("_mechs", []) as Array) and attempt < MAX_ATTEMPTS / 2:
			stale += 1
		if String(c.get("reason_id", "")) == String(last_spots.get("_reason", "")) and attempt < MAX_ATTEMPTS / 2:
			stale += 1
		if decisive_room(c) == String(last_spots.get("_dec_room", "")) and attempt < MAX_ATTEMPTS / 2:
			stale += 1
		if same == 0 and stale == 0:
			c["gen_attempts"] = attempt + 1
			return c
		log.append("pokus %d: %d stop na stejném místě, %d opakování příběhu" % [attempt, same, stale])
		if same + stale < best_same:
			best_same = same + stale
			best = c
	if not best.is_empty():
		best["repeat_spots"] = best_same
		best["gen_attempts"] = MAX_ATTEMPTS
		return best
	# Záložní ověřený spis (pevný seed mapy a obtížnosti)
	var fb := build_case(map, diff, 1000 + map * 10 + diff, 0)
	if not fb.is_empty() and validate(fb).is_empty():
		fb["fallback"] = true
		log.append("použit záložní spis %s" % fb["code"])
		return fb
	return {}


## Kolik opakujících se rolí stop leží ve stejné místnosti na stejném místě jako minule.
static func spots_same(c: Dictionary, last: Dictionary) -> int:
	var n := 0
	var cur := spot_signature(c)
	for k: String in cur:
		if not k.begins_with("_") and last.has(k) and last[k] == cur[k]:
			n += 1
	return n


## Záznam do historie mapy: rozmístění stop + poslední mechanismy, důvod a místnost hlavního podkladu.
static func history_entry(c: Dictionary, prev: Dictionary) -> Dictionary:
	var sig := spot_signature(c)
	sig["_mechs"] = ([c["variant"]] + (prev.get("_mechs", []) as Array)).slice(0, 2)
	sig["_reason"] = c.get("reason_id", "")
	sig["_dec_room"] = decisive_room(c)
	return sig


## Místnost hlavního (rozhodujícího) podkladu – hlídá se, aby se mezi spisy na mapě měnila.
static func decisive_room(c: Dictionary) -> String:
	for id: String in c.get("decisive_ids", []):
		for e: Dictionary in c["evidence"]:
			if e["id"] == id:
				return String(e["room"])
	return ""


static func spot_signature(c: Dictionary) -> Dictionary:
	var out := {}
	for e: Dictionary in c["evidence"]:
		if e.has("spot") and e.has("role_key"):
			out[e["role_key"]] = "%s/%s" % [e["room"], e["spot"]]
	return out


static func load_history() -> Dictionary:
	if not FileAccess.file_exists(DataDir.p("case_history_nc.json")):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.open(DataDir.p("case_history_nc.json"), FileAccess.READ).get_as_text())
	return d if d is Dictionary else {}


static func push_history(c: Dictionary) -> void:
	var h := load_history()
	h[str(c["map"])] = history_entry(c, h.get(str(c["map"]), {}))
	var f := FileAccess.open(DataDir.p("case_history_nc.json"), FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(h))


# ============================================================ sestavení spisu
static func build_case(map: int, diff: int, seed_v: int, attempt: int) -> Dictionary:
	var ver := D.GEN_VERSION
	var key := ["N", ver, map, diff, seed_v, attempt]
	var M: Dictionary = D.MAPS[map]
	var DF: Dictionary = D.DIFFS[diff]
	var r := _rng(key + ["zaklad"])
	var plan_id: String = M["plans"][(attempt + _h(key.slice(0, 5) + ["mapa"])) % 2]
	var roles := D.ROLES.duplicate()
	var room_names: Dictionary = M["rooms"].duplicate()
	# --- obsazení: stabilní ID, jméno, role, oddělení, směna
	var n: int = DF["people"]
	var persons := _cast(n, key)
	var ids: Array = persons.map(func(p: Dictionary) -> String: return p["id"])
	var pmap := {}
	for p: Dictionary in persons:
		pmap[p["id"]] = p
	# --- průběh události
	var mechs: Array = DF["mechs"]
	var mech: String = mechs[(_h(key + ["mech"])) % mechs.size()]
	var culprit: String = ids[r.randi() % ids.size()]
	var others: Array = _shuf(ids.filter(func(x: String) -> bool: return x != culprit), key + ["ostatni"])
	var alt: String = others[0]
	var crime_place: String = ["O", "X"][r.randi() % 2]
	var find_place := crime_place
	if DF["place_split"] and r.randf() < 0.6:
		find_place = ["S", "A", "T"][r.randi() % 3]
	var places := ["O", "X", find_place] if find_place != crime_place else ["O", "X", "T"]
	# tři desetiminutová okna mezi 21.30 a 23.30 (sekundy od 21.00)
	var starts := [1800 + r.randi_range(0, 4) * 60, 3600 + r.randi_range(0, 6) * 60, 5400 + r.randi_range(0, 6) * 60]
	var windows := starts.map(func(s: int) -> Array: return [s, s + 600])
	var wi := r.randi() % 3
	var W: Array = windows[wi]
	var attack: int = W[0] + r.randi_range(60, 540)
	var found_t: int = W[1] + r.randi_range(5, 25) * 60
	# předmět činu
	var item_pool := D.ITEMS.filter(func(it: Array) -> bool: return it[2]) if mech == "cislo" else D.ITEMS.filter(func(it: Array) -> bool: return it[0] != "klic")
	var item: Array = item_pool[r.randi() % item_pool.size()]
	var item_opts: Array = _shuf(D.ITEMS.filter(func(it: Array) -> bool: return it[0] != item[0]), key + ["predmety"]).slice(0, 3)
	item_opts.append(item)
	item_opts = _shuf(item_opts, key + ["predmety2"])
	var vic: Array = D.VICTIMS[(_h(key + ["obet"])) % D.VICTIMS.size()]
	var date: String = D.DATES[(_h(key + ["datum"])) % D.DATES.size()]
	var c := {
		"schema": 1, "type": "nove", "gen": "N", "gen_version": ver, "map": map, "diff": diff, "level": diff,
		"seed": seed_v, "attempt": attempt, "code": encode_code(map, diff, seed_v, attempt),
		"pavilion": M["id"], "pav_name": M["name"], "landmark": M["landmark"], "blocker": "screen", "hints": [],
		"layout": plan_id, "layout_name": L.plan(plan_id)["name"], "roles": roles, "room_names": room_names,
		"family": "nove", "family_title": "Nový spis", "variant": mech, "mechanism": "n_" + mech, "relation": "",
		"victim": {"name": vic[0], "gender": vic[1], "role": vic[2], "first": String(vic[0]).get_slice(" ", 0)},
		"persons": persons, "date": date,
		"truth": {"person": culprit, "item": item[0], "place": crime_place, "window": wstr(W)},
		"alt": alt, "attack": attack, "found_time": found_t, "find_place": find_place,
		"places": places, "windows": windows.map(func(w: Array) -> String: return wstr(w)),
		"items_list": item_opts.map(func(it: Array) -> Dictionary: return {"id": it[0], "text": it[1]}),
		"disputes": [], "time_known": DF["time"], "evidence": [], "items": {"karta": L.PICKUP_ROOM["karta"], "opis": L.PICKUP_ROOM["opis"]},
	}
	# --- otázky protokolu podle toho, co je předem známo
	var known := {}
	if DF["time"] == "exact":
		known["window"] = wstr(W)
	if find_place == crime_place:
		known["place"] = crime_place
	c["known_facts"] = known
	c["questions"] = DIMS.filter(func(k: String) -> bool: return not known.has(k))
	if mech == "synchronizace":
		c["questions"].append("sync")   # otázka na srovnání hodin (posun a jeho směr)
	var ev := []
	var used := {}   # místnost/místo -> true
	var ctx := {"c": c, "ev": ev, "used": used, "key": key, "pmap": pmap, "ids": ids}
	# --- úvodní spis (převezme se po vstupu) – předané skutečnosti
	var intro_facts := [{"t": "circle", "persons": ids.duplicate()}]
	if known.has("window"):
		intro_facts.append({"t": "window", "window": wstr(W)})
	if known.has("place"):
		intro_facts.append({"t": "place", "place": crime_place})
	_ev(ctx, "uvod", "intro", "", "", "Úvodní spis", "", "", "uvodni_spis", intro_facts)
	# --- ohledání (místo nálezu) a protokol o předmětu (místo činu)
	var vprof := _blood_profile(key, "victim", 99)
	c["victim_profile"] = vprof
	var ohl_facts := []
	var ohl_txt := "Ohledání v místnosti „%s“: %s byl%s napaden%s úderem tupým předmětem. Krevní znaky oběti: %s." % [
		room_names[find_place], vic[0], _g(vic[1], "", "a"), _g(vic[1], "", "a"), " · ".join(vprof)]
	ohl_facts.append({"t": "profiles", "kind": "krev", "map": {"victim": vprof}})
	if find_place != crime_place:
		ohl_txt += " Kolem těla je krve málo a na podlaze jsou vlečné stopy – tělo bylo přeneseno odjinud."
	if mech == "krev":
		ohl_txt += " Na rukávu oběti je i cizí krev – útočník se při zápase pořezal."
		ohl_facts.append({"t": "attacker_bled"})
	if mech == "otisk":
		ohl_txt += " Dveře místnosti „%s“ byly podle služby zamčené a zámek je nepoškozený: kdo do místnosti v rozhodné době vešel, měl klíč." % room_names[crime_place]
		ohl_facts.append({"t": "needs_key", "key": crime_place})
	_ev(ctx, "ohledani", "doc", find_place, "ohledani", "Lékařská zpráva a ohledání", ohl_txt,
		"Čas nálezu: %s. Ohledání nestanoví přesný čas činu." % tstr(found_t), "ohledani", ohl_facts)
	var no := 3 + r.randi() % 18
	var item_txt: String = item[1] + ((" s vyraženým číslem %d" % no) if mech == "cislo" else "")
	_ev(ctx, "predmet", "doc", crime_place, "protokol", "Protokol o zajištění předmětu",
		"V místnosti „%s“ zajištěn %s se stopami krve oběti. Podle tvaru rány jde o předmět činu." % [room_names[crime_place], item_txt],
		"Předmět je evidován na oddělení. Sám o sobě neříká, kdo ho držel.", "zajisteni",
		[{"t": "item", "item": item[0]}] + ([{"t": "item_no", "no": no}] if mech == "cislo" else []))
	# --- čas: u nalezených případů okno odvodí výpis hovoru oběti
	if not known.has("window") and mech != "synchronizace":
		_ev(ctx, "hovor_obeti", "doc", "", "hovory", "Výpis posledního hovoru oběti",
			"Linka v místnosti „%s“: hovor oběti začal v %s a v %s byl přerušen uprostřed věty. Další spojení už nenásledovalo." % [room_names[crime_place], tstr(W[0] - 120), tstr(W[0] + 30)],
			"Telefonistka připsala: „Hodiny ústředny jsou ráno seřizované podle rozhlasu.“ Rozhodný interval: %s." % wstr(W), "ustredna_hovor",
			[{"t": "window", "window": wstr(W)}])
	# --- krev oběti v místě činu (když se místo činu a nálezu liší)
	if find_place != crime_place:
		_sample(ctx, "krev_obeti", crime_place, "Krevní stopa na podlaze", "victim", vprof, 3)
	# --- vyloučení ostatních (alibi, skupiny podle směn)
	var to_clear: Array = others.slice(1)
	var blood_only := []
	if mech == "krev":
		# polovinu vyloučí až krevní znaky, zbytek alibi
		blood_only = to_clear.slice(0, to_clear.size() / 2)
		to_clear = to_clear.slice(to_clear.size() / 2)
	_alibis(ctx, to_clear, W, DF["groups"])
	# --- mechanismus
	match mech:
		"synchronizace": _mech_sync(ctx, culprit, alt, W, attack)
		"cislo": _mech_cislo(ctx, culprit, alt, W, item, no)
		"otisk": _mech_otisk(ctx, culprit, alt, W)
		"krev": _mech_krev(ctx, culprit, alt, W, blood_only)
	# --- neúplná kniha (nezjištěno, není alibi)
	var nb: Array = _shuf(ids, key + ["neuplna"]).slice(0, 2)
	_ev(ctx, "neuplna", "doc", "", "neuplna", "Kniha návštěv sesterny",
		"Zápisy do %s: %s. Strana s pozdějšími zápisy chybí – je vytržená." % [tstr(W[0] - 900), ", ".join(nb.map(func(x: String) -> String: return pmap[x]["name"]))],
		"Chybějící zápis neznamená, že tam nikdo nebyl. Pozdější pohyb z knihy nezjistíš.", "kniha_navstev", [], {"incomplete": true})
	# --- soupis osob (uzavřený okruh, vrátnice)
	var names_all: Array = ids.map(func(x: String) -> String: return pmap[x]["name"])
	_ev(ctx, "soupis", "doc", "", "soupis", "Soupis osob ve službě",
		"Vrátnice zapsala každého, kdo byl v době uzavření pavilonu uvnitř (%d osob): %s." % [names_all.size(), ", ".join(names_all)],
		"„Od %s nikdo nevešel ani neodešel. Jediný vchod jsem měl{a} celou dobu na očích.“ Podpis vrátnice." % tstr(W[0] - 1800), "vratnice",
		[{"t": "circle", "persons": ids.duplicate()}])
	_finish(ctx, culprit, alt, W, item, mech)
	_ev(ctx, "terminal", "terminal", "L", "pevne", "Laboratorní terminál", "Porovnání vzorků a otisků, koncept závěrečného protokolu.", "", "zarizeni", [])
	_ev(ctx, "linka", "phone", "S", "pevne", "Služební linka", "Spojení s lidmi ze služby.", "", "zarizeni", [])
	c["evidence"] = ev
	ctx["gated"] = _gated_rooms(c)
	_place_all(ctx)
	if c.has("error"):
		return {}
	return c


static func _cast(n: int, key: Array) -> Array:
	var r := _rng(key + ["obsazeni"])
	var males: Array = _shuf(D.MALE, key + ["m"])
	var females: Array = _shuf(D.FEMALE, key + ["f"])
	var surn: Array = _shuf(D.SURNAMES, key + ["s"])
	var jobs: Array = _shuf(D.JOBS, key + ["prace"])
	var used_init := {}
	var out := []
	var mi := 0
	var fi := 0
	var si := 0
	while out.size() < n and si < surn.size():
		var gender := "f" if r.randf() < 0.5 else "m"
		var first: String = females[fi] if gender == "f" else males[mi]
		var sur: String = surn[si][1] if gender == "f" else surn[si][0]
		si += 1
		var init := first.left(1) + sur.left(1)
		if used_init.has(init):
			continue   # nápadně stejné zkratky v jednom spisu nedovolíme
		used_init[init] = true
		if gender == "f":
			fi += 1
		else:
			mi += 1
		var job: Array = jobs[out.size() % jobs.size()]
		var shift: String = D.SHIFTS[r.randi() % D.SHIFTS.size()]
		out.append({"name": "%s %s" % [first, sur], "gender": gender, "role": job[1] if gender == "f" else job[0], "dept": job[2],
			"shift": shift, "group": "%s · %s" % [job[2], shift], "detail": String(job[3]).replace("{a}", _g(gender, "", "a")),
			"short": sur, "tint": _h([first, sur, "portret"]) % 360})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return String(a["short"]) < String(b["short"]))
	for i in out.size():
		out[i]["id"] = "p%d" % i
		out[i]["code"] = "K-%02d" % (1 + (_h(key + ["kod", i]) % 89))
	# jedinečné služební kódy
	var seen := {}
	for p: Dictionary in out:
		var k := int(String(p["code"]).substr(2))
		while seen.has(k):
			k = k % 89 + 1
		seen[k] = true
		p["code"] = "K-%02d" % k
	return out


static func _blood_profile(key: Array, who: String, salt: int) -> Array:
	var h := _h(key + ["krev", who, salt])
	return ["ABCDE"[h % 5], str(10 + (h / 5) % 9), "PQRST"[(h / 45) % 5]]


static func _print_profile(key: Array, who: String) -> Array:
	var h := _h(key + ["otisk", who])
	return [["smyčka", "vír", "oblouk"][h % 3], "%d linií" % (8 + (h / 3) % 9), ["jizva u středu", "bez jizvy", "přerušená linie"][(h / 27) % 3]]


# ------------------------------------------------------------ pomocníci podkladů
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
	var code := "K-%02d" % (1 + ctx["ev"].filter(func(e: Dictionary) -> bool: return e["kind"] == "sample").size())
	return _ev(ctx, id, "sample", room, "krev", title,
		"Zaschlá krevní stopa v místnosti „%s“. Lze odebrat vzorek." % c["room_names"][room],
		"Vzorek %s. Čitelné znaky se určí až v laboratoři." % code, "laborator",
		[{"t": "blood_trace", "marks": shown, "room": room}], {"code": code, "sample_of": owner, "marks": shown, "floor": true})


## Alibi pro ostatní: jednotlivě nebo po skupinách podle směny (Expert).
static func _alibis(ctx: Dictionary, list: Array, W: Array, groups: bool) -> void:
	var key: Array = ctx["key"]
	var pmap: Dictionary = ctx["pmap"]
	var c: Dictionary = ctx["c"]
	var rest := list.duplicate()
	var r := _rng(key + ["alibi"])
	if groups:
		# celé skupiny (oddělení + směna) s více členy, kteří všichni patří do seznamu k vyloučení
		var by_group := {}
		for pid: String in c["persons"].map(func(p: Dictionary) -> String: return p["id"]):
			by_group[pmap[pid]["group"]] = by_group.get(pmap[pid]["group"], []) + [pid]
		var gi := 0
		var roster := {}
		for g: String in _shuf(by_group.keys(), key + ["skupiny"]):
			var mem: Array = by_group[g]
			if mem.size() < 2 or not mem.all(func(x: String) -> bool: return x in rest):
				continue
			roster[g] = mem
			var a0: int = W[0] - r.randi_range(5, 25) * 60
			var a1: int = W[1] + r.randi_range(5, 25) * 60
			var tpl: Array = D.ALIBI[(gi + 5) % D.ALIBI.size()]
			_ev(ctx, "skupina%d" % gi, "doc", "", tpl[1], "%s – celá skupina" % tpl[2],
				"%s: od %s do %s se účastnila celá skupina „%s“ (bez jmen, podle rozpisu služby)." % [tpl[2], tstr(a0), tstr(a1), g],
				"Kdo do skupiny patřil, uvádí rozpis směn.", "skupina_" + tpl[0],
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
			_ev(ctx, "rozpis", "doc", "", "rozpis", "Rozpis směn a oddělení", "Rozpis služby toho večera: " + "; ".join(lines) + ".",
				"Podle rozpisu se v deníku dají jména seskupit podle směny.", "rozpis", [{"t": "roster", "map": roster}])
	var tpls: Array = _shuf(D.ALIBI, key + ["sablony"])
	var ti := 0
	while not rest.is_empty():
		var k := mini(rest.size(), r.randi_range(1, 3))
		var grp: Array = rest.slice(0, k)
		rest = rest.slice(k)
		var tpl: Array = tpls[ti % tpls.size()]
		var a0: int = W[0] - r.randi_range(5, 30) * 60
		var a1: int = W[1] + r.randi_range(5, 30) * 60
		var names: Array = grp.map(func(x: String) -> String: return pmap[x]["name"])
		var txt: String = String(tpl[3]).replace("{names}", ", ".join(names)).replace("{from}", tstr(a0)).replace("{to}", tstr(a1))
		txt = txt.replace("{y}", "i" if grp.size() > 1 else _g(pmap[grp[0]]["gender"], "", "a"))
		_ev(ctx, "alibi%d" % ti, "doc", "", tpl[1], tpl[2] + ("" if ti < tpls.size() else " (%d. list)" % (ti / tpls.size() + 1)), txt,
			"Záznam je souvislý, bez škrtů. Zdroj: %s." % tpl[4], "alibi_" + tpl[0] + str(ti), [{"t": "alibi", "persons": grp, "from": a0, "to": a1}], {"phase": "early"})
		ti += 1


# ------------------------------------------------------------ mechanismy
## Dva záznamy s rozdílnými hodinami. Společná událost (dvojí zabzučení ústředny, cvaknutí relé,
## krátké ztmavnutí) je v noci jediná a srovná hodiny; seřízení hodin recepce je převede na čas nemocnice.
## Jednotlivé výpadky byly dva různé – kdo synchronizuje podle nich, dostane špatný posun.
static func _mech_sync(ctx: Dictionary, culprit: String, alt: String, W: Array, attack: int) -> void:
	var c: Dictionary = ctx["c"]
	var pmap: Dictionary = ctx["pmap"]
	var r := _rng(ctx["key"] + ["sync"])
	var off: int = r.randi_range(150, 330) * (1 if r.randf() < 0.5 else -1)   # hodiny kamery − hodiny recepce (recepce = čas nemocnice)
	# alt seděl u pultu ve skutečné chvíli činu; culprit u pultu ve chvíli, kterou „ukazuje“ nesrovnaná kamera
	var b: int = attack + off / 2
	var spans := []
	if off > 0:
		spans = [[alt, attack - r.randi_range(150, 300), b], [culprit, b, attack + off + r.randi_range(200, 420)]]
	else:
		spans = [[culprit, attack + off - r.randi_range(200, 420), b], [alt, b, attack + r.randi_range(150, 300)]]
	var flick: int = W[0] - r.randi_range(6, 16) * 60 + r.randi_range(0, 59)   # společná dvojitá událost (čas recepce)
	var single_rec: int = W[1] + r.randi_range(4, 9) * 60 + r.randi_range(0, 59)
	var single_cam: int = single_rec + r.randi_range(3, 7) * 60 * (1 if r.randf() < 0.5 else -1) + r.randi_range(5, 50)   # jiný výpadek
	var cam_start: int = W[0] - 1500 + off
	var rec_start: int = W[0] - 1500
	var both := "Ústředna za stěnou dvakrát krátce zabzučí, cvakne relé a obraz dvakrát krátce potemní."
	var cam_ev := [
		{"t": 60, "kind": "obraz", "text": "%s sedí u stolu a píše." % c["victim"]["name"], "set": {"V záběru": c["victim"]["name"]}},
		{"t": flick + off - cam_start, "kind": "obraz", "text": both, "flicker": 2, "sound": "rele2", "common": true},
		{"t": attack + off - cam_start - 40, "kind": "obraz", "text": "Do záběru vchází postava. Obličej zůstává mimo záběr, vidět je jen rameno a rukáv."},
		{"t": attack + off - cam_start, "kind": "obraz", "text": "Postava se rozmáchne. Oběť padá ze židle.", "set": {"V záběru": "oběť na zemi, postava bez obličeje"}},
		{"t": attack + off - cam_start + 25, "kind": "obraz", "text": "Postava odchází ze záběru.", "set": {"V záběru": "oběť na zemi"}},
		{"t": single_cam + off - cam_start, "kind": "obraz", "text": "Obraz jednou krátce potemní (bez zvuku ústředny).", "flicker": 1},
	]
	var rec_ev := [
		{"t": flick - rec_start, "kind": "obraz", "text": both, "flicker": 2, "sound": "rele2", "common": true},
		{"t": single_rec - rec_start, "kind": "obraz", "text": "Obraz jednou krátce potemní (bez zvuku ústředny).", "flicker": 1, "sound": "rele1"},
	]
	for sp: Array in spans:
		var p: Dictionary = pmap[sp[0]]
		rec_ev.append({"t": int(sp[1]) - rec_start, "kind": "obraz", "text": "K pultu si sedá %s (%s)." % [p["name"], p["role"]], "set": {"U pultu": p["name"]}})
		rec_ev.append({"t": int(sp[2]) - rec_start, "kind": "obraz", "text": "%s odchází od pultu." % p["name"], "set": {"U pultu": "nikdo"}})
	rec_ev.sort_custom(func(a: Dictionary, b2: Dictionary) -> bool:
		if int(a["t"]) != int(b2["t"]):
			return int(a["t"]) < int(b2["t"])
		return a.get("set", {}).get("U pultu", "") == "nikdo")
	var place_name: String = c["room_names"][c["truth"]["place"]]
	_ev(ctx, "zaznam_mista", "tape", "", "pasek", "Záznam kamery – %s" % place_name,
		"Videopásek z kamery v místnosti „%s“. Kamera má vlastní hodiny, vlevo dole v obraze, a mikrofon." % place_name,
		"Štítek: „Hodiny kamery seřízeny naposledy v létě.“", "kamera_mista",
		[{"t": "cam", "attack": attack + off, "flicker": flick + off}],
		{"recording": {"device": "kamera v místnosti „%s“" % place_name, "clock": "hodiny kamery", "start": cam_start, "length": 2100, "events": cam_ev, "audio": true}, "phase": "early"})
	_ev(ctx, "zaznam_recepce", "tape", "", "pasek_rec", "Záznam kamery u pultu recepce",
		"Videopásek s mikrofonem z recepce. V rohu obrazu běží hodiny recepce.",
		"Na pouzdře: „Hodiny recepce se řídí vlastním budíkem.“", "kamera_recepce",
		[{"t": "sync", "spans": spans, "flicker": flick, "needs": ["zaznam_mista"]}],
		{"recording": {"device": "kamera u pultu recepce", "clock": "hodiny recepce", "start": rec_start, "length": 2400, "events": rec_ev, "audio": true}, "phase": "early"})
	_ev(ctx, "vypadky", "doc", "", "vypadky", "Provozní kniha rozvodny",
		"Té noci: jediný dvojitý výpadek osvětlení, při kterém se přepínalo relé ústředny (dvojí zabzučení). Jednotlivých krátkých výpadků bylo během noci několik, bez zápisu času.",
		"Čas elektrikář nezapsal: „Hodiny v rozvodně stojí.“", "rozvodna", [{"t": "flicker_unique"}], {"phase": "late"})
	_ev(ctx, "serizeni", "doc", "", "serizeni", "Kniha vrátnice – seřízení hodin",
		"Ve 21.00 seřídila vrátná hodiny recepce podle časového signálu rozhlasu. Hodiny kamer v pavilonu se neseřizují.",
		"„Hodiny recepce jdou přesně, ostatní ať si každý přepočítá.“", "serizeni_hodin", [{"t": "clock_ref", "device": "recepce"}], {"phase": "late"})
	var p_alt: Dictionary = pmap[alt]
	var p_cul: Dictionary = pmap[culprit]
	p_alt["claim"] = "V té době jsem byl%s u pultu recepce. Je to na záznamu." % _g(p_alt["gender"], "", "a")
	p_cul["claim"] = "Hlídal%s jsem recepci, střídali jsme se u pultu. Podívejte se na pásek – v té chvíli jsem tam seděl%s." % [_g(p_cul["gender"], "", "a"), _g(p_cul["gender"], "", "a")]
	var ahead := "napřed" if off > 0 else "pozadu"
	var d_off := "%d min %02d s" % [absi(off) / 60, absi(off) % 60]
	var d_dec: int = (single_cam + off) - single_rec
	c["sync_info"] = {"off": off, "cam_common": tstr(flick + off, true), "rec_common": tstr(flick, true), "cam_attack": tstr(attack + off, true),
		"rec_attack": tstr(attack, true), "naive_person": culprit, "real_person": alt, "decoy_off": d_dec,
		"cam_single": tstr(single_cam + off, true), "rec_single": tstr(single_rec, true)}
	c["sync_options"] = [
		{"id": "spravne", "text": "Kamera v místnosti „%s“ jde o %s %s oproti recepci" % [place_name, d_off, ahead]},
		{"id": "obracene", "text": "Kamera v místnosti „%s“ jde o %s %s oproti recepci" % [place_name, d_off, "pozadu" if off > 0 else "napřed"]},
		{"id": "jednotlive", "text": "Kamera v místnosti „%s“ jde o %d min %02d s %s oproti recepci" % [place_name, absi(d_dec) / 60, absi(d_dec) % 60, "napřed" if d_dec > 0 else "pozadu"]},
		{"id": "nelze", "text": "Hodiny obou kamer srovnat nelze"},
	]
	c["sync_options"] = _shuf(c["sync_options"], ctx["key"] + ["syncopt"])
	c["truth"]["sync"] = "spravne"
	c["theory_person"] = alt
	c["links"] = ["Dvojí zabzučení ústředny s cvaknutím relé je v provozní knize jediné – kamera ho má v %s, recepce v %s: kamera jde o %s %s." % [tstr(flick + off, true), tstr(flick, true), d_off, ahead],
		"Útok je na kameře v %s, tedy podle hodin recepce (seřízených podle rozhlasu) v %s. Tehdy u pultu seděl%s %s." % [tstr(attack + off, true), tstr(attack, true), _g(p_alt["gender"], "", "a"), p_alt["name"]],
		"Podle nesrovnaného záznamu má alibi %s – po srovnání hodin ho nemá; ostatní mají souvislá alibi." % p_cul["name"]]
	c["decisive_ids"] = ["vypadky"]
	c["decisive"] = "Hodiny kamery a recepce se rozcházely. Bez srovnání podle jediné společné události vypadá alibi obráceně."
	c["story_checks"] = [
		[["vypadky"], [alt, culprit] if c["known_facts"].has("window") else {"min": 2, "has": [alt, culprit]}, "bez jistoty o společné události: aspoň dva"],
		[[], [culprit], "celý spis"],
	]


## Předmět vydaný jen pod číslem; čí kód stojí v knize, řekne seznam služebních kódů.
static func _mech_cislo(ctx: Dictionary, culprit: String, alt: String, W: Array, item: Array, no: int) -> void:
	var c: Dictionary = ctx["c"]
	var pmap: Dictionary = ctx["pmap"]
	var ids: Array = ctx["ids"]
	var r := _rng(ctx["key"] + ["cislo"])
	var prev: String = _shuf(ids.filter(func(x: String) -> bool: return x != culprit and x != alt), ctx["key"] + ["predchozi"])[0]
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
		lines.append("č. %d – vydáno v %s kódu %s – %s" % [it["no"], tstr(it["from"]), it["code"], "vráceno v %s" % tstr(it["to"]) if int(it["to"]) >= 0 else "nevráceno"])
	_ev(ctx, "vydejka", "doc", "", "vydejka", "Výdejní kniha nářadí a svítilen",
		"Výdeje té noci (%s): %s." % [item[1], "; ".join(lines)], "Výdejna zapisuje jen číslo předmětu a služební kód, ne jméno.", "vydejna",
		[{"t": "issues", "list": issues}])
	var codes := {}
	var code_lines := []
	for p: Dictionary in c["persons"]:
		codes[p["code"]] = p["id"]
		code_lines.append("%s %s" % [p["code"], p["name"]])
	_ev(ctx, "kody", "doc", "", "kody", "Seznam služebních kódů", "Služební kódy pro výdej: " + ", ".join(code_lines) + ".",
		"Kódy se přidělují na celý rok.", "personalni", [{"t": "codes", "map": codes}])
	if r.randf() < 0.5:
		_ev(ctx, "kody2", "doc", "", "kody2", "Rozpis služby s kódy", "Opis kódů pro noční službu: " + ", ".join(code_lines) + ".",
			"Druhá kopie pro vedoucí směny.", "vedeni", [{"t": "codes", "map": codes.duplicate()}])
	_ev(ctx, "ctecka", "doc", "", "obchuzky", "Záznam čtečky u chodby",
		"Kartou prošli chodbou k místnosti „%s“ mezi %s: %s a %s." % [c["room_names"][c["truth"]["place"]], wstr(W), pmap[culprit]["code"], pmap[alt]["code"]],
		"Čtečka ukládá jen kódy.", "ctecka", [])
	pmap[culprit]["claim"] = "Svítilnu ani nářadí jsem ten večer nepotřeboval%s." % _g(pmap[culprit]["gender"], "", "a")
	pmap[alt]["claim"] = "Měl%s jsem své číslo, vrátil%s jsem ho ráno." % [_g(pmap[alt]["gender"], "", "a"), _g(pmap[alt]["gender"], "", "a")]
	c["links"] = ["Předmět činu nese číslo %d. Výdejní kniha ho v rozhodné době vede pod kódem %s." % [no, pmap[culprit]["code"]],
		"Seznam služebních kódů přiřazuje kód %s jménu %s." % [pmap[culprit]["code"], pmap[culprit]["name"]],
		"Dřívější držitel čísla %d (%s) ho vrátil v %s, dávno před činem." % [no, pmap[prev]["name"], tstr(t_prev1)]]
	c["theory_person"] = alt
	c["decisive_ids"] = ["vydejka"]
	c["decisive"] = "Předmět byl evidován na oddělení a nesl jen číslo. Rozhodla kombinace výdejní knihy a seznamu kódů."


## Otisk na pouzdru klíče ukazuje na nevinného; výdejka a list o vrácení ho vysvětlí, alibi vyloučí.
static func _mech_otisk(ctx: Dictionary, culprit: String, alt: String, W: Array) -> void:
	# Pravidla v2: otisk na pouzdře ukáže na člověka, který klíč měl oprávněně dřív (alt).
	# Výdejka z toho udělá silnou teorii, list o vrácení (nebo kontrola tabule) ji vyvrátí
	# a samostatný podklad (náhradní výdej nebo pozorování) ukáže, kdo klíč držel v rozhodné době.
	var c: Dictionary = ctx["c"]
	var pmap: Dictionary = ctx["pmap"]
	var key: Array = ctx["key"]
	var r := _rng(key + ["otisk"])
	var pa: Dictionary = pmap[alt]
	var pc: Dictionary = pmap[culprit]
	var pprofs := {}
	var pused := {}
	for pid: String in ctx["ids"]:
		var k := 0
		var pr := _print_profile(key + [k], pid)
		while pused.has(str(pr)):
			k += 1
			pr = _print_profile(key + [k], pid)
		pused[str(pr)] = true
		pprofs[pid] = pr
	var prof: Array = pprofs[alt]
	var place: String = c["truth"]["place"]
	var rn: String = c["room_names"][place]
	_ev(ctx, "pouzdro", "print", place, "predmet_obj", "Pouzdro služebního klíče",
		"Kovové pouzdro na klíč od místnosti „%s“, leželo na místě činu ({misto}). Na hladké straně je zřetelný otisk prstu." % rn,
		"Zbytek povrchu je setřený, jako by pouzdro naposledy někdo držel v rukavici. Pouzdro patří ke klíči, který se vydává na podpis.", "pouzdro",
		[{"t": "print_trace", "marks": prof, "object": "pouzdro"}], {"code": "O-01", "print_of": alt, "marks": prof})
	var t_out: int = W[0] - r.randi_range(100, 150) * 60
	var t_back: int = W[0] - r.randi_range(45, 75) * 60
	var t_hand: int = W[0] - r.randi_range(6, 20) * 60
	var t_k: int = t_back + r.randi_range(8, maxi(9, (t_hand - t_back) / 60 - 8)) * 60
	_ev(ctx, "vydejka_klic", "doc", "", "vydejka", "Výdejka klíčů",
		"Klíč od místnosti „%s“ vydán v %s, podpis: %s. Kolonka „vráceno“ zůstala v knize prázdná." % [rn, tstr(t_out), pa["name"]],
		"Výdejka se vede jen při běžném výdeji. Další zápis k tomuto klíči v knize není.", "vydejka_klicu",
		[{"t": "key_hold", "person": alt, "from": t_out, "key": place}], {"phase": "early"})
	_ev(ctx, "vraceni", "doc", "", "vraceni", "List o vrácení klíče",
		"Klíč od místnosti „%s“ vrácen na vrátnici v %s. Vrátil%s %s, převzala a pověsila na tabuli vrátná." % [rn, tstr(t_back), _g(pa["gender"], "", "a"), pa["name"]],
		"Vrácení se zapisuje na samostatné listy, ne do výdejky.", "vraceni_klice",
		[{"t": "key_return", "person": alt, "at": t_back, "key": place}], {"phase": "late"})
	var alt_paths := r.randi() % 3   # 0 = jen hlavní cesta, 1 = + kontrola tabule, 2 = + pozorování
	if alt_paths == 1:
		_ev(ctx, "kontrola_tabule", "doc", "", "kontrola_tabule", "Záznam noční kontroly tabule klíčů",
			"Kontrola tabule v %s: klíč od místnosti „%s“ visí na svém háčku. Podpis strážného." % [tstr(t_k), rn],
			"Strážný kontroluje tabuli při každé obchůzce kolem vrátnice.", "kontrola_tabule",
			[{"t": "key_board", "at": t_k, "key": place}], {"phase": "late"})
	var others_k: Array = (ctx["ids"] as Array).filter(func(x: String) -> bool: return x != culprit and x != alt)
	var vr: Dictionary = pmap[others_k[r.randi() % others_k.size()]]
	_ev(ctx, "predani", "doc", "", "predani", "Náhradní výdej klíče (sešit vrátnice)",
		"Sešit vrátnice, mimo výdejku: v %s si klíč od místnosti „%s“ z tabule převzal%s %s – „jen na chvilku, vrátím“. Vydal%s %s. Kolonka vrácení prázdná." % [tstr(t_hand), rn, _g(pc["gender"], "", "a"), pc["name"], _g(vr["gender"], "", "a"), vr["name"]],
		"Náhradní výdej se píše do sešitu vrátnice, když výdejna nářadí nemá službu.", "sesit_vratnice",
		[{"t": "key_hold", "person": culprit, "from": t_hand, "key": place}, {"t": "key_board", "at": t_hand, "key": place}], {"phase": "late"})
	if alt_paths == 2:
		var t_obs: int = t_hand + r.randi_range(2, 4) * 60
		_ev(ctx, "pozorovani", "doc", "", "pozorovani", "Zápis z porady – co kdo viděl",
			"Zápis z ranní porady (zapsal%s %s): uklízečka z vedlejší chodby uvedla, že v %s viděla %s odemykat dveře místnosti „%s“ klíčem z tabule." % [_g(vr["gender"], "", "a"), vr["name"], tstr(t_obs), pc["name"], rn],
			"Uklízečka nepatřila k nemocniční službě, do soupisu se nezapisovala.", "porada_pozorovani",
			[{"t": "key_hold", "person": culprit, "from": t_obs, "key": place}], {"phase": "late"})
	_cards(ctx, "otisk", [alt, culprit], pprofs)
	pa["claim"] = "Klíč od „%s“ jsem měl%s při odpolední práci, pak jsem ho vrátil%s. Večer jsem byl%s sám%s ve skladu, nikdo mě neviděl." % [rn, _g(pa["gender"], "", "a"), _g(pa["gender"], "", "a"), _g(pa["gender"], "", "a"), _g(pa["gender"], "", "a")]
	pc["claim"] = "K místnosti „%s“ jsem klíč ten večer vůbec neměl%s." % [rn, _g(pc["gender"], "", "a")]
	c["theory_person"] = alt
	c["links"] = ["Otisk na pouzdře patří %s – dotýkal%s se ho, a podle výdejky měl%s klíč od %s." % [pa["name"], _g(pa["gender"], "", "a"), _g(pa["gender"], "", "a"), tstr(t_out)],
		("List o vrácení: klíč se vrátil na vrátnici v %s, dávno před rozhodnou dobou. Kontakt s pouzdrem je z odpolední práce." % tstr(t_back)) if alt_paths != 1 else
			("Klíč se vrátil v %s (list o vrácení) a při kontrole v %s visel na tabuli – kontakt s pouzdrem je z odpolední práce." % [tstr(t_back), tstr(t_k)]),
		"V %s si klíč z tabule vzal%s %s (sešit vrátnice) – v rozhodné době ho držel%s jen on%s." % [tstr(t_hand), _g(pc["gender"], "", "a"), pc["name"], _g(pc["gender"], "", "a"), _g(pc["gender"], "", "a")]]
	c["decisive_ids"] = ["vraceni", "predani"]
	c["decisive"] = "Otisk dokazuje jen kontakt s pouzdrem, ne čas. Výdejka z něj dělá silnou teorii, list o vrácení ji vyvrací a sešit vrátnice ukazuje, kdo klíč držel v rozhodné době."
	var key_docs := ["vraceni", "kontrola_tabule", "predani", "pozorovani"]
	var all_key := ["pouzdro", "karty_otisk1", "karty_otisk2", "vydejka_klic"] + key_docs
	c["story_checks"] = [
		[all_key, [alt, culprit], "před stopami ke klíči zbývají dva"],
		[key_docs, [alt], "výdejka bez vrácení: silná, ale mylná teorie"],
		[["predani", "pozorovani"], [alt, culprit], "po vrácení klíče se teorie rozpadne: zase dva"],
		[["vraceni", "kontrola_tabule"], [culprit], "jiná cesta: sešit vrátnice sám ukazuje, že klíč visel na tabuli"],
		[["vraceni", "kontrola_tabule", "predani"], [alt] if alt_paths != 2 else [alt, culprit], "bez vrácení i sešitu: zpátky u teorie"],
		[[], [culprit], "celý spis"],
	]


## Krevní znaky útočníka zúží okruh; poslední alternativu vyloučí alibi.
static func _mech_krev(ctx: Dictionary, culprit: String, alt: String, W: Array, blood_only: Array) -> void:
	var c: Dictionary = ctx["c"]
	var pmap: Dictionary = ctx["pmap"]
	var key: Array = ctx["key"]
	var r := _rng(key + ["krevm"])
	var place: String = c["truth"]["place"]
	var vpre: Array = (c["victim_profile"] as Array).slice(0, 2)
	var cprof := _blood_profile(key, culprit, 1)
	var salt := 1
	while cprof.slice(0, 2) == vpre:
		salt += 1
		cprof = _blood_profile(key, culprit, salt)
	var aprof: Array = [cprof[0], cprof[1], "PQRST"[("PQRST".find(cprof[2]) + 1 + r.randi() % 4) % 5]]
	var profiles := {culprit: cprof, alt: aprof}
	var used := {str(cprof.slice(0, 2)): true, str(vpre): true}
	for p: Dictionary in c["persons"]:
		if profiles.has(p["id"]):
			continue
		var k := 0
		var pr := _blood_profile(key, p["id"], 7 + k)
		while used.has(str(pr.slice(0, 2))):
			k += 1
			pr = _blood_profile(key, p["id"], 7 + k)
		used[str(pr.slice(0, 2))] = true
		profiles[p["id"]] = pr
	_sample(ctx, "krev_utocnika", place, "Cizí kapky krve", culprit, cprof, 2)
	_cards(ctx, "krev", [], profiles)
	var a0: int = W[0] - r.randi_range(10, 30) * 60
	var a1: int = W[1] + r.randi_range(10, 30) * 60
	var pa: Dictionary = pmap[alt]
	var tpl: Array = D.ALIBI[r.randi() % D.ALIBI.size()]
	var txt: String = String(tpl[3]).replace("{names}", pa["name"]).replace("{from}", tstr(a0)).replace("{to}", tstr(a1)).replace("{y}", _g(pa["gender"], "", "a"))
	_ev(ctx, "alibi_krev", "doc", "", tpl[1], tpl[2] + " – samostatný list", txt, "Zdroj: %s." % tpl[4], "alibi_krev",
		[{"t": "alibi", "persons": [alt], "from": a0, "to": a1}], {"phase": "late"})
	pmap[culprit]["claim"] = "Neporanil%s jsem se, tu krev neznám." % _g(pmap[culprit]["gender"], "", "a")
	pa["claim"] = "Mám obvaz od rána, řízl%s jsem se v dílně." % _g(pa["gender"], "", "a")
	c["links"] = ["Na místě činu je cizí krev; čitelné znaky %s odpovídají jen dvěma lidem." % " · ".join(cprof.slice(0, 2)),
		"%s má stejné znaky, ale v rozhodné době doložené alibi (%s)." % [pa["name"], tpl[2].to_lower()],
		"Útočník se podle ohledání při zápase pořezal – cizí krev na místě činu nepatří oběti a spojuje jeho stopu s činem."]
	c["decisive_ids"] = ["alibi_krev"]
	c["decisive"] = "Shoda krevních znaků dokazuje jen původ krve. Dva lidé měli stejné čitelné znaky – rozhodlo alibi."
	if r.randf() < 0.5:
		# pachatel v místnosti běžně pracuje: jeho krev tam sama o sobě dokládá jen přítomnost
		pmap[culprit]["workroom"] = place
		pmap[culprit]["claim"] = "V místnosti „%s“ pracuji každý den – kdyby tam byla moje krev, nic to neznamená." % c["room_names"][place]
	c["theory_person"] = alt
	c["story_checks"] = [
		[["alibi_krev"], [alt, culprit], "bez alibi: krev sedí na dva lidi"],
		[[], [culprit], "celý spis"],
	]


## Referenční karty (krev / otisky) rozdělené do dvou listů v různých místech.
static func _cards(ctx: Dictionary, kind: String, must: Array, profiles: Dictionary = {}) -> void:
	var c: Dictionary = ctx["c"]
	var key: Array = ctx["key"]
	var ids: Array = ctx["ids"]
	var pmap: Dictionary = ctx["pmap"]
	var all: Dictionary = profiles.duplicate()
	if all.is_empty():
		for pid: String in ids:
			all[pid] = _print_profile(key, pid) if kind == "otisk" else _blood_profile(key, pid, 7)
	var order: Array = _shuf(ids, key + ["karty", kind])
	var half := order.size() / 2
	var parts := [order.slice(0, half), order.slice(half)]
	for i in 2:
		var mp := {}
		var lines := []
		for pid: String in parts[i]:
			mp[pid] = all[pid]
			lines.append("%s: %s" % [pmap[pid]["name"], " · ".join(all[pid])])
		var title := ("Laboratorní karty – krevní znaky (%d. složka)" if kind == "krev" else "Daktyloskopické karty personálu (%d. složka)") % (i + 1)
		_ev(ctx, "karty_%s%d" % [kind, i + 1], "doc", "", "karty_krev" if kind == "krev" else "karty_otisk", title, "Referenční karty: " + "; ".join(lines) + ".",
			"Karta slouží jen k porovnání v laboratoři.", "karty_%s_%d" % [kind, i], [{"t": "profiles", "kind": kind, "map": mp}])
	c["profiles_" + kind] = all


static func _finish(ctx: Dictionary, culprit: String, alt: String, W: Array, item: Array, mech: String) -> void:
	var c: Dictionary = ctx["c"]
	var pmap: Dictionary = ctx["pmap"]
	var v: Dictionary = c["victim"]
	var cp: Dictionary = pmap[culprit]
	var M: Dictionary = D.MAPS[int(c["map"])]
	var rn: Dictionary = c["room_names"]
	var claims := ["měl%s být tou dobou na recepci" % _g(v["gender"], "", "a"), "odešel%s ze služby už před desátou" % _g(v["gender"], "", "a"),
		"seděl%s celý večer v ústředně" % _g(v["gender"], "", "a"), "byl%s na obchůzce se svítilnou" % _g(v["gender"], "", "a")]
	var claim: String = claims[_h(ctx["key"] + ["hlaseni"]) % claims.size()]
	var intro := "%s, %s. Ve %s našla noční služba v místnosti „%s“ tělo: %s, %s. Ve služebním hlášení stojí, že %s." % [
		M["name"], c["date"], tstr(int(c["found_time"])), rn[c["find_place"]], v["name"], v["role"], claim]
	var known_lines := ["Čas nálezu: %s." % tstr(int(c["found_time"]))]
	if c["known_facts"].has("window"):
		known_lines.append("Čas činu úředně doložen: %s (přerušený hovor oběti v ústředně)." % wstr(W))
	else:
		known_lines.append("Čas činu zatím neznámý – známý je jen čas nálezu.")
	if c["known_facts"].has("place"):
		known_lines.append("Místo činu je totožné s místem nálezu: „%s“." % rn[c["truth"]["place"]])
	else:
		known_lines.append("Místo nálezu: „%s“. Zda tam došlo i k činu, není ověřeno." % rn[c["find_place"]])
	known_lines.append("Pavilon byl uzavřený; ve službě bylo %d lidí (soupis na vrátnici)." % (c["persons"] as Array).size())
	c["title"] = "Smrt %s" % _gen2(v)
	# --- příběh v2: proč se spis otevírá, původní závěr, vztahy k oběti, kdo oběť naposledy viděl
	var rs := _rng(ctx["key"] + ["pribeh"])
	var theory: String = String(c.get("theory_person", alt))
	var rel_pool: Array = _shuf(D.RELATIONS, ctx["key"] + ["vztahy"])
	var rel_people: Array = [theory, culprit] + _shuf((c["persons"] as Array).map(func(p: Dictionary) -> String: return p["id"]).filter(func(x: String) -> bool: return x != theory and x != culprit), ctx["key"] + ["vztahy_dalsi"]).slice(0, 1 + rs.randi() % 2)
	for i in rel_people.size():
		var rp: Dictionary = pmap[rel_people[i]]
		rp["relation"] = String(rel_pool[i % rel_pool.size()]).replace("{a}", _g(rp["gender"], "", "a")).replace("{nej_ni}", _g(rp["gender"], "něj", "ni")).replace("{ho_ji}", _g(rp["gender"], "ho", "ji"))
	var reason: Array = D.REASONS[rs.randi() % D.REASONS.size()]
	var reason_txt: String = String(reason[1]).replace("{v2}", _gen2(v)).replace("{v}", v["name"]).replace("{a_v}", _g(v["gender"], "", "a")).replace("{a_v2}", _g(v["gender"], "", "a"))
	var orig: Array = D.ORIGINAL[rs.randi() % D.ORIGINAL.size()]
	var tp: Dictionary = pmap[theory]
	var orig_txt: String = String(orig[1]).replace("{alt}", tp["name"]).replace("{alt_loc}", _loc(tp)).replace("{alt_rel}", String(tp.get("relation", "neměl%s alibi" % _g(tp["gender"], "", "a"))))
	var seen_by: Array = (c["persons"] as Array).filter(func(p: Dictionary) -> bool: return p["id"] != culprit and p["id"] != theory)
	var sb: Dictionary = seen_by[rs.randi() % seen_by.size()] if not seen_by.is_empty() else tp
	var t_seen: int = W[0] - rs.randi_range(12, 35) * 60
	var seen_txt := "Naposledy %s spolehlivě viděl%s %s ve %s." % [_g(v["gender"], "ho", "ji"), _g(sb["gender"], "", "a"), sb["name"], tstr(t_seen)]
	c["reason_id"] = reason[0]
	c["original_id"] = orig[0]
	c["last_seen"] = {"person": sb["id"], "t": t_seen}
	c["report"] = "%s %s %s" % [intro, seen_txt, reason_txt]
	c["original"] = orig_txt
	c["known"] = " ".join(known_lines)
	c["reason"] = reason_txt
	c["open"] = "Kde byl%s %s během poslední obchůzky a kdo z %d lidí ve službě s n%s mohl být v rozhodné chvíli?" % [
		_g(v["gender"], "", "a"), v["first"], (c["persons"] as Array).size(), _g(v["gender"], "ím", "í")]
	c["first_task"] = "Začni u místa nálezu – „%s“ – a u soupisu lidí ve službě na vrátnici (%s)." % [rn[c["find_place"]], rn["R"]]
	c["story"] = "%s se ve %s setkal%s s obětí v místnosti „%s“ a udeřil%s %s %s. %s" % [cp["name"], tstr(int(c["attack"])), _g(cp["gender"], "", "a"),
		rn[c["truth"]["place"]], _g(cp["gender"], "", "a"), _g(v["gender"], "ho", "ji"), _instr(item[0]),
		"Tělo pak přenesl%s do místnosti „%s“." % [_g(cp["gender"], "", "a"), rn[c["find_place"]]] if c["find_place"] != c["truth"]["place"] else ""]
	c["consequence"] = "Rodina %s dostala dopis z archivu s jménem, které léta chybělo." % _gen2(v)
	# výpovědi a doplňující otázky
	for p: Dictionary in c["persons"]:
		var st := []
		st.append(p.get("claim", _default_claim(p, ctx)))
		p["statement"] = st
		p["followups"] = []
	c["decoy_keys"] = []


## 6. pád jména („o Petru Novákovi“, „o Věře Malé“), zjednodušeně podle koncovek.
static func _loc(p: Dictionary) -> String:
	var parts := String(p["name"]).split(" ")
	if p["gender"] == "f":
		return "%s %s" % [_loc_f(parts[0]), parts[1].left(-1) + "é" if parts[1].ends_with("á") else _loc_f(parts[1])]
	return "%s %s" % [_loc_m(parts[0]), _loc_m(parts[1])]


static func _loc_f(w: String) -> String:
	for pair: Array in [["ka", "ce"], ["ga", "ze"], ["ha", "ze"], ["cha", "še"], ["ra", "ře"], ["la", "le"], ["sa", "se"], ["za", "ze"], ["ca", "ci"]]:
		if w.ends_with(pair[0]):
			return w.left(-String(pair[0]).length()) + pair[1]
	if w.ends_with("a"):
		return w.left(-1) + "ě"
	if w.ends_with("e"):
		return w.left(-1) + "i"   # Libuše → Libuši, Marie → Marii
	return w


static func _loc_m(w: String) -> String:
	if w.ends_with("ý"):
		return w.left(-1) + "ém"
	if w.ends_with("í"):
		return w + "m"
	if w.ends_with("a"):
		return w.left(-1) + "ovi"
	if w.ends_with("ek"):
		return w.left(-2) + "kovi"
	if w.ends_with("ec"):
		return w.left(-2) + "covi"
	if w in ["Pavel", "Karel"]:
		return w.left(-2) + "lovi"
	return w + "ovi"


static func _gen2(v: Dictionary) -> String:
	# 2. pád celého jména (zjednodušeně podle koncovek)
	var parts := String(v["name"]).split(" ")
	if v["gender"] == "f":
		var fn: String = parts[0]
		fn = fn.left(-1) + "y" if fn.ends_with("a") else fn
		var sn: String = parts[1]
		sn = sn.left(-1) + "é" if sn.ends_with("á") else sn
		return "%s %s" % [fn, sn]
	var a: String = parts[0]
	var b: String = parts[1]
	return "%s %s" % [_m2(a), _m2(b)]


static func _m2(w: String) -> String:
	if w.ends_with("a"):
		return w.left(-1) + "y"
	if w.ends_with("ek"):
		return w.left(-2) + "ka"
	if w.ends_with("ý"):
		return w.left(-1) + "ého"
	if w.ends_with("el") and w.length() > 4:
		return w + "a"
	return w + "a"


static func _instr(item: String) -> String:
	return {"svitilna": "svítilnou", "hasak": "hasákem", "klic": "klíčem v pouzdře", "stojan": "stojanem na infuze", "sluchatko": "sluchátkem", "svicen": "svícnem"}.get(item, "předmětem")


static func _default_claim(p: Dictionary, ctx: Dictionary) -> String:
	for e: Dictionary in ctx["ev"]:
		for f: Dictionary in e["facts"]:
			if f["t"] == "alibi" and p["id"] in f["persons"]:
				return "Byl%s jsem tam, kde to stojí v záznamu: %s." % [_g(p["gender"], "", "a"), String(e["title"]).to_lower()]
	return "Nic zvláštního jsem neviděl%s. Celý večer jsem dělal%s svou práci." % [_g(p["gender"], "", "a"), _g(p["gender"], "", "a")]


# ------------------------------------------------------------ rozmístění
## Každý podklad dostane věrohodnou místnost a konkrétní místo (stěna + poloha + nábytek).
## Místnosti, do kterých se nedá dojít bez klíčového předmětu (karta, opis) – „hlouběji“ v mapě.
static func _gated_rooms(c: Dictionary) -> Array:
	var links: Array = L.plan(c["layout"])["links"]
	var open := {"V": true}
	var grew := true
	while grew:
		grew = false
		for lk: Array in links:
			if String(lk[2]) != "":
				continue
			for pair: Array in [[lk[0], lk[1]], [lk[1], lk[0]]]:
				if open.has(pair[0]) and not open.has(pair[1]):
					open[pair[1]] = true
					grew = true
	return (c["roles"] as Array).filter(func(r: String) -> bool: return not open.has(r))


static func _place_all(ctx: Dictionary) -> void:
	var c: Dictionary = ctx["c"]
	var key: Array = ctx["key"]
	var used: Dictionary = ctx["used"]
	var floor_used := {}
	for e: Dictionary in ctx["ev"]:
		if e["kind"] in ["intro", "terminal", "phone"]:
			continue
		if e.get("floor", false):
			var opts: Array = _shuf(range(D.FLOOR_POS.size()), key + ["podlaha", e["id"]])
			for i: int in opts:
				var k := "%s/f%d" % [e["room"], i]
				if not floor_used.has(k):
					floor_used[k] = true
					e["spot"] = "f%d" % i
					e["floor_pos"] = [D.FLOOR_POS[i][0], D.FLOOR_POS[i][1]]
					e["spot_label"] = "%s – %s" % [c["room_names"][e["room"]], D.FLOOR_POS[i][2]]
					# název i text stopy podle skutečného místa (žádné „u dveří“, když leží jinde)
					e["title"] = "%s – %s" % [String(e.get("title_base", e["title"])), D.FLOOR_POS[i][2]]
					e["front"] = "Zaschlá krevní stopa v místnosti „%s“, %s. Lze odebrat vzorek." % [c["room_names"][e["room"]], D.FLOOR_POS[i][2]]
					break
			continue
		var rooms: Array = D.CARRIER_ROOMS.get(e["carrier"], ["R", "S", "A"]).duplicate()
		if e["room"] != "":
			rooms = [e["room"]]
		elif e.has("phase"):
			# příběh má pořadí: teorie leží v přístupných místnostech, obrat za zamčenými dveřmi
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
			for pi in D.SPOT_POS.size():
				cands.append([room, pi])
		cands = _shuf(cands, key + ["misto", e["id"]])
		var ok := false
		for cd: Array in cands:
			var room: String = cd[0]
			var k := "%s/s%d" % [room, cd[1]]
			if used.has(k):
				continue
			used[k] = true
			var furn: Array = D.SPOT_FURN[room][(_h(key + ["nabytek", k])) % (D.SPOT_FURN[room] as Array).size()]
			var pos: Array = D.SPOT_POS[cd[1]]
			e["room"] = room
			e["spot"] = "s%d" % cd[1]
			e["spot_side"] = pos[0]
			e["spot_t"] = pos[1]
			e["spot_model"] = furn[0]
			e["spot_label"] = "%s – %s %s" % [c["room_names"][room], furn[1], D.SIDE_NAME[pos[0]]]
			e["front"] = String(e["front"]).replace("{misto}", "%s %s" % [furn[1], D.SIDE_NAME[pos[0]]])
			ok = true
			break
		if not ok:
			c["error"] = "chybí místo pro %s" % e["id"]
			return


# ============================================================ řešič (jen veřejné skutečnosti)
## Hypotézy [kdo, čím, kde, kdy] slučitelné s fakty nalezených podkladů. Pachatele nečte.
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


static func _wparse(w: String) -> Array:
	var a := w.split(" až ")
	# Shift windows start in the evening. Earlier editions never cross midnight.
	var lo:=_tparse(a[0])
	var hi:=_tparse(a[1])
	return [lo+86400 if lo < -54000 else lo,hi+86400 if hi < -54000 else hi]


static func _tparse(s: String) -> int:
	var p := s.split(".")
	var v := (int(p[0]) - 21) * 3600 + int(p[1]) * 60
	if p.size() > 2:
		v += int(p[2])
	return v


## Odvozené skutečnosti z kombinací podkladů (srovnání hodin, držitel čísla, krevní znaky).
static func derive(facts: Array, have: Dictionary) -> Dictionary:
	var out := {"sync_alibi": [], "holder": {}, "blood_sets": [], "victim_places": [], "profiles": {"krev": {}, "otisk": {}}, "rosters": {},
		"real_attack": -999999, "key_holds": [], "needs_key": false}
	var cam := {}
	var unique := false
	var issues := []
	var codes := {}
	var item_no := -1
	var attacker := false
	for f: Dictionary in facts:
		match String(f["t"]):
			"cam": cam = f
			"flicker_unique": unique = true
			"issues": issues.append_array(f["list"])
			"codes": codes.merge(f["map"])
			"item_no": item_no = int(f["no"])
			"attacker_bled": attacker = true
			"profiles": (out["profiles"][f["kind"]] as Dictionary).merge(f["map"])
			"roster": (out["rosters"] as Dictionary).merge(f["map"])
	var clock_ref := false
	var holds := []
	var returns := []
	var boards := []
	for f: Dictionary in facts:
		match String(f["t"]):
			"clock_ref": clock_ref = true
			"needs_key": out["needs_key"] = true
			"key_hold": holds.append(f)
			"key_return": returns.append(f)
			"key_board": boards.append(f)
	# klíč: držení od výdeje do vrácení / do kontroly, kdy visel na tabuli (pravidla v2)
	for kh: Dictionary in holds:
		var end := OPEN_END   # bez vrácení: držení trvá
		for kr: Dictionary in returns:
			if kr["person"] == kh["person"] and int(kr["at"]) >= int(kh["from"]):
				end = mini(end, int(kr["at"]))
		for kb: Dictionary in boards:
			if int(kb["at"]) > int(kh["from"]):
				end = mini(end, int(kb["at"]))
		(out["key_holds"] as Array).append({"person": kh["person"], "from": int(kh["from"]), "to": end, "_src": kh["_src"]})
	for f: Dictionary in facts:
		if f["t"] == "sync" and not cam.is_empty() and unique:
			var off: int = int(cam["flicker"]) - int(f["flicker"])
			var t_ref: int = int(cam["attack"]) - off
			if clock_ref:
				out["real_attack"] = t_ref
				out["real_src"] = f["_src"]
			for s: Array in f["spans"]:
				if int(s[1]) <= t_ref and t_ref <= int(s[2]):
					(out["sync_alibi"] as Array).append({"person": s[0], "_src": f["_src"]})
	if item_no >= 0 and not codes.is_empty():
		for it: Dictionary in issues:
			if int(it["no"]) == item_no and codes.has(it["code"]):
				out["holder"][codes[it["code"]]] = [int(it["from"]), int(it["to"])]
	var vprof: Array = (out["profiles"]["krev"] as Dictionary).get("victim", [])
	for f: Dictionary in facts:
		if f["t"] == "blood_trace":
			var marks: Array = f["marks"]
			if not vprof.is_empty() and vprof.slice(0, marks.size()) == marks:
				(out["victim_places"] as Array).append({"place": f["room"], "_src": f["_src"]})
			elif attacker and not vprof.is_empty():
				(out["blood_sets"] as Array).append({"marks": marks, "_src": f["_src"]})
	return out


static func violation(h: Array, facts: Array, derived: Dictionary = {}) -> Dictionary:
	if derived.is_empty():
		var have := {}
		for f: Dictionary in facts:
			have[f.get("_src", "")] = true
		derived = derive(facts, have)
	var p: String = h[0]
	var w := _wparse(h[3])
	for f: Dictionary in facts:
		match String(f["t"]):
			"circle":
				if not p in f["persons"]:
					return f
			"window":
				if h[3] != f["window"]:
					return f
			"place":
				if h[2] != f["place"]:
					return f
			"item":
				if h[1] != f["item"]:
					return f
			"alibi":
				if p in f["persons"] and int(f["from"]) <= w[0] and int(f["to"]) >= w[1]:
					return f
			"group_alibi":
				var mem: Array = (derived["rosters"] as Dictionary).get(f["group"], [])
				if p in mem and int(f["from"]) <= w[0] and int(f["to"]) >= w[1]:
					return f
	for a: Dictionary in derived["sync_alibi"]:
		if a["person"] == p:
			return {"t": "sync_alibi", "person": p, "_src": a["_src"]}
	var ra: int = int(derived.get("real_attack", -999999))
	if ra > -999999 and (ra < w[0] or ra > w[1]):
		return {"t": "sync_time", "at": ra, "_src": derived.get("real_src", "zaznam_recepce")}
	if derived.get("needs_key", false):
		var kw := []
		var srcs := []
		for kh: Dictionary in derived["key_holds"]:
			if int(kh["from"]) <= w[1] and int(kh["to"]) >= w[0]:
				if not kh["person"] in kw:
					kw.append(kh["person"])
				srcs.append(kh["_src"])
		if not kw.is_empty() and not p in kw:
			return {"t": "key_holder", "persons": kw, "_src": srcs[0], "srcs": srcs}
	var holders: Dictionary = derived["holder"]
	if not holders.is_empty():
		var at_window := []
		for pid: String in holders:
			var span: Array = holders[pid]
			if span[0] <= w[0] and (span[1] < 0 or span[1] >= w[1]):
				at_window.append(pid)
		if not at_window.is_empty() and not p in at_window:
			return {"t": "holder", "persons": at_window, "_src": "vydejka"}
	for vp: Dictionary in derived["victim_places"]:
		if h[2] != vp["place"]:
			return {"t": "place", "place": vp["place"], "_src": vp["_src"]}
	var prof: Dictionary = derived["profiles"]["krev"]
	for bs: Dictionary in derived["blood_sets"]:
		if prof.has(p):
			var pm: Array = prof[p]
			if pm.slice(0, (bs["marks"] as Array).size()) != bs["marks"]:
				return {"t": "blood", "marks": bs["marks"], "_src": bs["_src"]}
	return {}


static func truth_tuple(c: Dictionary) -> Array:
	var t: Dictionary = c["truth"]
	return [t["person"], t["item"], t["place"], t["window"]]


## Veškerý text podkladu, který hráč může přečíst nebo vidět (i události záznamu).
static func ev_text(e: Dictionary) -> String:
	var t := String(e["front"]) + " " + String(e["back"])
	if e.has("recording"):
		for x: Dictionary in e["recording"]["events"]:
			t += " " + String(x["text"])
	return t


# ============================================================ kontrola spisu
static func validate(c: Dictionary) -> Array:
	var errs := []
	var blind := c.duplicate(true)
	blind.erase("truth")   # řešič nesmí znát pachatele
	blind.erase("alt")
	var ev: Array = c["evidence"]
	var sols := solve(blind, ev)
	var truth := truth_tuple(c)
	if sols.size() != 1:
		errs.append("řešení: %d" % sols.size())
	elif sols[0] != truth:
		errs.append("řešení nesouhlasí s pravdou")
	if c.has("story_checks"):
		# pravidla v2: vyšetřování má mít obrat – ověř mezistavy (teorie, vyvrácení, závěr)
		for sc: Array in c["story_checks"]:
			var part := ev.filter(func(e: Dictionary) -> bool: return not e["id"] in sc[0])
			var w2 := {}
			for s2: Array in solve(blind, part):
				w2[s2[0]] = true
			var got: Array = w2.keys()
			got.sort()
			if sc[1] is Dictionary:
				# aspoň `min` jmen a mezi nimi uvedená (když chybí čas, zbývá jich víc)
				if got.size() < int(sc[1]["min"]) or not (sc[1]["has"] as Array).all(func(x: String) -> bool: return x in got):
					errs.append("mezistav „%s“: %s" % [sc[2], str(got)])
				continue
			var want: Array = (sc[1] as Array).duplicate()
			want.sort()
			if got != want:
				errs.append("mezistav „%s“: %s místo %s" % [sc[2], str(got), str(want)])
	else:
		# mezistav: bez rozhodujícího podkladu zbývají právě dva (pachatel a alternativa)
		var dec: Array = c.get("decisive_ids", [])
		var without := ev.filter(func(e: Dictionary) -> bool: return not e["id"] in dec)
		var who := {}
		for s: Array in solve(blind, without):
			who[s[0]] = true
		if who.size() != 2 or not who.has(c["truth"]["person"]):
			errs.append("bez rozhodujícího podkladu zbývá %d jmen" % who.size())
	# okruh je nutný (nikdo zvenku)
	var no_circle := ev.filter(func(e: Dictionary) -> bool: return not e["facts"].any(func(f: Dictionary) -> bool: return f["t"] == "circle"))
	if not c["variant"] in ["cislo", "otisk"] and not solve(blind, no_circle).any(func(s: Array) -> bool: return s[0] == UNKNOWN):
		errs.append("okruh osob není nutný")
	# neúplná kniha nesmí nést alibi
	for e: Dictionary in ev:
		if e.get("incomplete", false) and not e["facts"].is_empty():
			errs.append("neúplný záznam %s vydáván za alibi" % e["id"])
	# každá osoba má zjistitelnou vazbu mimo soupis; jméno pachatele nikde osamoceně
	var names := {}
	for p: Dictionary in c["persons"]:
		names[p["id"]] = p["name"]
	for pid: String in names:
		var hit := false
		for e: Dictionary in ev:
			if e["id"] in ["soupis", "uvod"]:
				continue
			if ev_text(e).contains(names[pid]):
				hit = true
		if not hit:
			errs.append("%s nemá ve světě vazbu na případ" % names[pid])
	var cul: String = names[c["truth"]["person"]]
	for e: Dictionary in ev:
		var txt := ev_text(e)
		if txt.contains(cul):
			var others := 0
			for pid: String in names:
				if pid != c["truth"]["person"] and txt.contains(names[pid]):
					others += 1
			if others == 0:
				errs.append("%s jmenuje jen pachatele" % e["id"])
	# fakta čitelná v textu
	for e: Dictionary in ev:
		var txt := String(e["front"]) + " " + String(e["back"])
		for f: Dictionary in e["facts"]:
			if f["t"] == "alibi":
				for pid: String in f["persons"]:
					if not txt.contains(names[pid]):
						errs.append("%s: chybí jméno" % e["id"])
				if not txt.contains(tstr(int(f["from"]))):
					errs.append("%s: chybí čas" % e["id"])
	# vazba jmen na kódy, profily, rozpis a záznamy (záměna jmen v podkladu se musí projevit)
	var pm := {}
	for p: Dictionary in c["persons"]:
		pm[p["id"]] = p
	for e: Dictionary in ev:
		var txt := ev_text(e)
		for f: Dictionary in e["facts"]:
			match String(f["t"]):
				"codes":
					for code: String in f["map"]:
						if not txt.contains("%s %s" % [code, names[f["map"][code]]]):
							errs.append("%s: kód %s nesedí se jménem" % [e["id"], code])
				"profiles":
					for pid: String in f["map"]:
						if pid != "victim" and not txt.contains("%s: %s" % [names[pid], " · ".join(f["map"][pid])]):
							errs.append("%s: karta %s nesedí se jménem" % [e["id"], pid])
				"roster":
					for g: String in f["map"]:
						for pid: String in f["map"][g]:
							if not txt.contains("%s – %s" % [names[pid], g]):
								errs.append("%s: rozpis nesedí se jménem" % e["id"])
				"sync":
					for sp: Array in f["spans"]:
						var pp: Dictionary = pm[sp[0]]
						if not txt.contains("%s (%s)" % [pp["name"], pp["role"]]):
							errs.append("%s: záznam nesedí se jménem" % e["id"])
	# dosažitelnost a místa
	var reach := G.reachable_rooms(c)
	var spots := {}
	for e: Dictionary in ev:
		if e["kind"] in ["intro", "terminal", "phone"]:
			continue
		if not reach.has(e["room"]):
			errs.append("%s nedosažitelný" % e["id"])
		var k := "%s/%s" % [e["room"], e.get("spot", "?")]
		if spots.has(k):
			errs.append("dvě stopy na místě %s" % k)
		spots[k] = true
		if e.get("spot", "") == "":
			errs.append("%s bez místa" % e["id"])
	return errs
