## ZMRAZENO: pravidla nových spisů verze 1 (vydáno v 0.11). Kódy N??1-… musí otevřít
## přesně tentýž případ, proto se tento soubor ani nc_data_v1.gd už nemění.
extends RefCounted
## Generátor nových spisů (kódy N…): libovolná mapa × obtížnost, 6/8/12/20 skutečných
## podezřelých, čtyři mechanismy dokazování (synchronizace záznamů, předmět pod číslem,
## otisk na pouzdru s předávkou, krevní znaky). Nejdřív se sestaví průběh události, z něj
## podklady, pak je řešič (bez znalosti pachatele) ověří.

const D := preload("res://scripts/cases/nc_data_v1.gd")
const G := preload("res://scripts/cases/case_generator.gd")
const L := preload("res://scripts/cases/case_library.gd")
const UNKNOWN := "?"
const MAX_ATTEMPTS := 24
const PERSON_FACTS := ["alibi", "group_alibi", "sync", "holder_parts", "blood"]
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
	var parts := c.split("-")
	if parts.size() != 3 or parts[0].length() != 4 or parts[0][0] != "N" or parts[1].length() != 5 or parts[2].length() != 1:
		return {}
	var map := int(parts[0][1]) - 1
	var diff := int(parts[0][2]) - 1
	var ver := int(parts[0][3])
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
	return {"map": map, "diff": diff, "version": ver, "seed": seed_v, "attempt": attempt}


static func is_code(code: String) -> bool:
	return code.strip_edges().to_upper().begins_with("N")


static func from_code(code: String) -> Dictionary:
	var d := decode_code(code)
	if d.is_empty():
		return {}
	if int(d["version"]) != D.GEN_VERSION:
		return {"error": "Kód patří verzi pravidel %d, kterou tato hra nezná." % int(d["version"])}
	var c := build_case(int(d["map"]), int(d["diff"]), int(d["seed"]), int(d["attempt"]))
	if c.is_empty() or not validate(c).is_empty():
		return {"error": "Kód neodpovídá platnému spisu."}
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
		if same == 0:
			c["gen_attempts"] = attempt + 1
			return c
		log.append("pokus %d: %d stop na stejném místě jako minule" % [attempt, same])
		if same < best_same:
			best_same = same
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
		if last.has(k) and last[k] == cur[k]:
			n += 1
	return n


static func spot_signature(c: Dictionary) -> Dictionary:
	var out := {}
	for e: Dictionary in c["evidence"]:
		if e.has("spot") and e.has("role_key"):
			out[e["role_key"]] = "%s/%s" % [e["room"], e["spot"]]
	return out


static func load_history() -> Dictionary:
	if not FileAccess.file_exists(HISTORY_PATH):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.open(HISTORY_PATH, FileAccess.READ).get_as_text())
	return d if d is Dictionary else {}


static func push_history(c: Dictionary) -> void:
	var h := load_history()
	h[str(c["map"])] = spot_signature(c)
	var f := FileAccess.open(HISTORY_PATH, FileAccess.WRITE)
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
	_ev(ctx, "ohledani", "doc", find_place, "ohledani", "Lékařská zpráva a ohledání", ohl_txt,
		"Čas nálezu: %s. Ohledání nestanoví přesný čas činu." % tstr(found_t), "ohledani", ohl_facts)
	var no := 3 + r.randi() % 18
	var item_txt: String = item[1] + ((" s vyraženým číslem %d" % no) if mech == "cislo" else "")
	_ev(ctx, "predmet", "doc", crime_place, "protokol", "Protokol o zajištění předmětu",
		"V místnosti „%s“ zajištěn %s se stopami krve oběti. Podle tvaru rány jde o předmět činu." % [room_names[crime_place], item_txt],
		"Předmět je evidován na oddělení. Sám o sobě neříká, kdo ho držel.", "zajisteni",
		[{"t": "item", "item": item[0]}] + ([{"t": "item_no", "no": no}] if mech == "cislo" else []))
	# --- čas: u nalezených případů okno odvodí výpis hovoru oběti
	if not known.has("window"):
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
			"Záznam je souvislý, bez škrtů. Zdroj: %s." % tpl[4], "alibi_" + tpl[0] + str(ti), [{"t": "alibi", "persons": grp, "from": a0, "to": a1}])
		ti += 1


# ------------------------------------------------------------ mechanismy
## Dva záznamy s rozdílnými hodinami; jedinečná dvojice výpadků světla je srovná.
static func _mech_sync(ctx: Dictionary, culprit: String, alt: String, W: Array, attack: int) -> void:
	var c: Dictionary = ctx["c"]
	var pmap: Dictionary = ctx["pmap"]
	var r := _rng(ctx["key"] + ["sync"])
	var off: int = r.randi_range(150, 330) * (1 if r.randf() < 0.5 else -1)   # hodiny kamery − hodiny recepce
	# alt stál u pultu ve chvíli činu (podle recepčních hodin); culprit tam byl jindy
	var b: int = attack + off / 2
	var spans := []
	if off > 0:
		spans = [[alt, attack - r.randi_range(150, 300), b], [culprit, b, attack + off + r.randi_range(200, 420)]]
	else:
		spans = [[culprit, attack + off - r.randi_range(200, 420), b], [alt, b, attack + r.randi_range(150, 300)]]
	var flick: int = W[0] - r.randi_range(6, 16) * 60 + r.randi_range(0, 59)   # dvojitý výpadek (čas recepce)
	var single: int = W[1] + r.randi_range(4, 12) * 60 + r.randi_range(0, 59)
	var cam_start: int = W[0] - 1500 + off
	var rec_start: int = W[0] - 1500
	var cam_ev := [
		{"t": 60, "kind": "obraz", "text": "%s sedí u stolu a píše." % c["victim"]["name"], "set": {"V záběru": c["victim"]["name"]}},
		{"t": flick + off - cam_start, "kind": "obraz", "text": "Obraz dvakrát krátce potemní.", "flicker": 2},
		{"t": attack + off - cam_start - 40, "kind": "obraz", "text": "Do záběru vchází postava. Obličej zůstává mimo záběr, vidět je jen rameno a rukáv."},
		{"t": attack + off - cam_start, "kind": "obraz", "text": "Postava se rozmáchne. Oběť padá ze židle.", "set": {"V záběru": "oběť na zemi, postava bez obličeje"}},
		{"t": attack + off - cam_start + 25, "kind": "obraz", "text": "Postava odchází ze záběru.", "set": {"V záběru": "oběť na zemi"}},
		{"t": single + off - cam_start, "kind": "obraz", "text": "Obraz jednou krátce potemní.", "flicker": 1},
	]
	var rec_ev := [
		{"t": flick - rec_start, "kind": "obraz", "text": "Obraz dvakrát krátce potemní.", "flicker": 2, "sound": "rele2"},
		{"t": single - rec_start, "kind": "obraz", "text": "Obraz jednou krátce potemní.", "flicker": 1, "sound": "rele1"},
	]
	for s: Array in spans:
		var p: Dictionary = pmap[s[0]]
		rec_ev.append({"t": int(s[1]) - rec_start, "kind": "obraz", "text": "K pultu si sedá %s (%s)." % [p["name"], p["role"]], "set": {"U pultu": p["name"]}})
		rec_ev.append({"t": int(s[2]) - rec_start, "kind": "obraz", "text": "%s odchází od pultu." % p["name"], "set": {"U pultu": "nikdo"}})
	rec_ev.sort_custom(func(a: Dictionary, b2: Dictionary) -> bool:
		if int(a["t"]) != int(b2["t"]):
			return int(a["t"]) < int(b2["t"])
		return a.get("set", {}).get("U pultu", "") == "nikdo")
	var place_name: String = c["room_names"][c["truth"]["place"]]
	_ev(ctx, "zaznam_mista", "tape", "", "pasek", "Záznam kamery – %s" % place_name,
		"Videopásek z kamery v místnosti „%s“. Kamera má vlastní hodiny, vlevo dole v obraze." % place_name,
		"Štítek: „Hodiny kamery seřízeny naposledy v létě.“", "kamera_mista",
		[{"t": "cam", "attack": attack + off, "flicker": flick + off}],
		{"recording": {"device": "kamera v místnosti „%s“" % place_name, "clock": "hodiny kamery", "start": cam_start, "length": 2100, "events": cam_ev}})
	_ev(ctx, "zaznam_recepce", "tape", "", "pasek_rec", "Záznam kamery u pultu recepce",
		"Videopásek s mikrofonem z recepce. V rohu obrazu běží hodiny recepce.",
		"Na pouzdře: „Hodiny recepce se řídí vlastním budíkem.“", "kamera_recepce",
		[{"t": "sync", "spans": spans, "flicker": flick, "needs": ["zaznam_mista"]}],
		{"recording": {"device": "kamera u pultu recepce", "clock": "hodiny recepce", "start": rec_start, "length": 2400, "events": rec_ev, "audio": true}})
	_ev(ctx, "vypadky", "doc", "", "vypadky", "Provozní kniha rozvodny",
		"Výpadky osvětlení té noci: jeden dvojitý krátký výpadek (dvakrát po sobě, vždy pod vteřinu) – v celé noci jediný. Ostatní výpadky byly jednotlivé.",
		"Čas elektrikář nezapsal: „Hodiny v rozvodně stojí.“", "rozvodna", [{"t": "flicker_unique"}])
	var p_alt: Dictionary = pmap[alt]
	var p_cul: Dictionary = pmap[culprit]
	p_alt["claim"] = "V té době jsem byl%s u pultu recepce. Je to na záznamu." % _g(p_alt["gender"], "", "a")
	p_cul["claim"] = "Hlídal%s jsem recepci, střídali jsme se u pultu." % _g(p_cul["gender"], "", "a")
	c["links"] = ["Dvojitý výpadek světla je v provozní knize jediný – podle něj jdou srovnat hodiny kamery a recepce (rozdíl %d min %02d s)." % [absi(off) / 60, absi(off) % 60],
		"V okamžiku útoku podle srovnaných hodin seděl%s u pultu %s." % [_g(p_alt["gender"], "", "a"), p_alt["name"]],
		"Vrátnice zapsala všechny uvnitř – nikdo další nemohl vejít; ostatní mají souvislá alibi."]
	c["decisive_ids"] = ["zaznam_recepce"]
	c["decisive"] = "Hodiny kamery a recepce se rozcházely. Bez srovnání podle dvojitého výpadku vypadá alibi obráceně."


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
	c["decisive_ids"] = ["vydejka"]
	c["decisive"] = "Předmět byl evidován na oddělení a nesl jen číslo. Rozhodla kombinace výdejní knihy a seznamu kódů."


## Otisk na pouzdru klíče ukazuje na nevinného; výdejka a list o vrácení ho vysvětlí, alibi vyloučí.
static func _mech_otisk(ctx: Dictionary, culprit: String, alt: String, W: Array) -> void:
	var c: Dictionary = ctx["c"]
	var pmap: Dictionary = ctx["pmap"]
	var key: Array = ctx["key"]
	var r := _rng(key + ["otisk"])
	var pa: Dictionary = pmap[alt]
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
	_ev(ctx, "pouzdro", "print", place, "predmet_obj", "Pouzdro služebního klíče",
		"Kovové pouzdro na klíč od místnosti „%s“, leželo u dveří. Na hladké straně je zřetelný otisk prstu." % c["room_names"][place],
		"Pouzdro patří ke klíči, který se vydává na podpis.", "pouzdro",
		[{"t": "print_trace", "marks": prof, "object": "pouzdro"}], {"code": "O-01", "print_of": alt, "marks": prof})
	var t_out: int = W[0] - r.randi_range(90, 140) * 60
	var t_back: int = W[0] - r.randi_range(30, 70) * 60
	_ev(ctx, "vydejka_klic", "doc", "", "vydejka", "Výdejka klíčů",
		"Klíč od místnosti „%s“ vydán v %s, podpis: %s." % [c["room_names"][place], tstr(t_out), pa["name"]],
		"Další výdej toho klíče už v knize není – kdo si ho vzal z tabule později, nezjištěno.", "vydejka_klicu", [])
	_ev(ctx, "vraceni", "doc", "", "vraceni", "List o vrácení klíče",
		"Klíč od místnosti „%s“ vrácen na tabuli v %s. Vrátil%s %s, převzala vrátnice." % [c["room_names"][place], tstr(t_back), _g(pa["gender"], "", "a"), pa["name"]],
		"Tabule s klíči visí na chodbě a v noci není hlídaná.", "vraceni_klice", [])
	var a0: int = W[0] - r.randi_range(10, 30) * 60
	var a1: int = W[1] + r.randi_range(10, 30) * 60
	_ev(ctx, "alibi_otisk", "doc", "", "osetrovna", "Záznam ošetřovny – noční služba",
		"Od %s do %s ležel%s na ošetřovně s horečkou a pod dohledem: %s. Podpis lékařky." % [tstr(a0), tstr(a1), _g(pa["gender"], "", "a"), pa["name"]],
		"Ošetřovna je na opačném konci pavilonu.", "osetrovna_noc", [{"t": "alibi", "persons": [alt], "from": a0, "to": a1}])
	_cards(ctx, "otisk", [alt, culprit], pprofs)
	pa["claim"] = "Pouzdro jsem držel%s, klíč jsem ale vrátil%s dávno předtím." % [_g(pa["gender"], "", "a"), _g(pa["gender"], "", "a")]
	pmap[culprit]["claim"] = "K té místnosti jsem klíč nikdy neměl%s." % _g(pmap[culprit]["gender"], "", "a")
	c["links"] = ["Otisk na pouzdře se shoduje s kartou: %s – ale podle výdejky a listu o vrácení měl%s klíč jen do %s." % [pa["name"], _g(pa["gender"], "", "a"), tstr(t_back)],
		"V rozhodné době ležel%s %s na ošetřovně – časově doložené alibi." % [_g(pa["gender"], "", "a"), pa["name"]],
		"Klíč pak visel na nehlídané tabuli; ze všech ve službě nemá alibi jen jedna osoba."]
	c["decisive_ids"] = ["alibi_otisk"]
	c["decisive"] = "Otisk dokazuje jen kontakt s pouzdrem, ne čas. Rozhodla předávka klíče a doložené alibi."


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
	_sample(ctx, "krev_utocnika", place, "Kapky krve u dveří", culprit, cprof, 2)
	_cards(ctx, "krev", [], profiles)
	var a0: int = W[0] - r.randi_range(10, 30) * 60
	var a1: int = W[1] + r.randi_range(10, 30) * 60
	var pa: Dictionary = pmap[alt]
	var tpl: Array = D.ALIBI[r.randi() % D.ALIBI.size()]
	var txt: String = String(tpl[3]).replace("{names}", pa["name"]).replace("{from}", tstr(a0)).replace("{to}", tstr(a1)).replace("{y}", _g(pa["gender"], "", "a"))
	_ev(ctx, "alibi_krev", "doc", "", tpl[1], tpl[2] + " – samostatný list", txt, "Zdroj: %s." % tpl[4], "alibi_krev",
		[{"t": "alibi", "persons": [alt], "from": a0, "to": a1}])
	pmap[culprit]["claim"] = "Neporanil%s jsem se, tu krev neznám." % _g(pmap[culprit]["gender"], "", "a")
	pa["claim"] = "Mám obvaz od rána, řízl%s jsem se v dílně." % _g(pa["gender"], "", "a")
	c["links"] = ["Na místě činu je cizí krev; čitelné znaky %s odpovídají jen dvěma lidem." % " · ".join(cprof.slice(0, 2)),
		"%s má stejné znaky, ale v rozhodné době doložené alibi (%s)." % [pa["name"], tpl[2].to_lower()],
		"Útočník se podle ohledání pořezal – krev u dveří nemůže být oběti."]
	c["decisive_ids"] = ["alibi_krev"]
	c["decisive"] = "Shoda krevních znaků dokazuje jen původ krve. Dva lidé měli stejné čitelné znaky – rozhodlo alibi."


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
	var intro := "%s, %s. Ve %s našla noční služba v místnosti „%s“ mrtv%s %s, %s. Ve služebním hlášení stojí, že %s." % [
		M["name"], c["date"], tstr(int(c["found_time"])), rn[c["find_place"]], _g(v["gender"], "ého", "ou"), v["role"], v["name"], claim]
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
	c["report"] = intro
	c["known"] = " ".join(known_lines)
	c["reason"] = "Spis se otevírá znovu: hlášení se rozchází s tím, co se našlo na místě."
	c["open"] = "Kde byl%s %s během poslední obchůzky a kdo z %d lidí ve službě s n%s mohl být v rozhodné chvíli?" % [
		_g(v["gender"], "", "a"), v["first"], (c["persons"] as Array).size(), _g(v["gender"], "ím", "í")]
	c["first_task"] = "Začni u místa nálezu a u soupisu lidí ve službě na vrátnici."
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
					break
			continue
		var rooms: Array = D.CARRIER_ROOMS.get(e["carrier"], ["R", "S", "A"]).duplicate()
		if e["room"] != "":
			rooms = [e["room"]]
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
	return [_tparse(a[0]), _tparse(a[1])]


static func _tparse(s: String) -> int:
	var p := s.split(".")
	var v := (int(p[0]) - 21) * 3600 + int(p[1]) * 60
	if p.size() > 2:
		v += int(p[2])
	return v


## Odvozené skutečnosti z kombinací podkladů (srovnání hodin, držitel čísla, krevní znaky).
static func derive(facts: Array, have: Dictionary) -> Dictionary:
	var out := {"sync_alibi": [], "holder": {}, "blood_sets": [], "victim_places": [], "profiles": {"krev": {}, "otisk": {}}, "rosters": {}}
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
	for f: Dictionary in facts:
		if f["t"] == "sync" and not cam.is_empty() and unique:
			var off: int = int(cam["flicker"]) - int(f["flicker"])
			var t_ref: int = int(cam["attack"]) - off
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
	if c["variant"] != "cislo" and not solve(blind, no_circle).any(func(s: Array) -> bool: return s[0] == UNKNOWN):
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
