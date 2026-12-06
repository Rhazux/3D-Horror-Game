class_name CaseGenerator
extends RefCounted
## Generátor a kontrola samostatných případů.
##
## Tři oddělené fáze:
##   1. autor sestaví skrytou pravdu (kdo, kde, kdy, o co šlo) a všechny stopy,
##   2. stopy se rozmístí do místností vybrané dispozice a ověří se dosažitelnost,
##   3. řešič zkusí případ vyřešit jen z veřejných faktů nalezitelných stop.
## Spis se přijme jen při jediném řešení shodném s autorskou pravdou.

const L := preload("res://scripts/cases/case_library.gd")
const MAX_ATTEMPTS := 24
const UNKNOWN := "?"
const HISTORY_PATH := "user://case_history.json"

## Typy faktů, které omezují OSOBU (pro kontrolu nezávislosti větví).
const PERSON_FACTS := ["alibi", "trait_req", "traits", "card_used", "card_holder", "named"]


# ============================================================ deterministický los
static func _h(parts: Array) -> int:
	var s := "|".join(parts.map(func(p: Variant) -> String: return str(p)))
	return s.sha256_text().substr(0, 12).hex_to_int()


static func _rng(parts: Array) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = _h(parts)
	return r


static func _shuffled(arr: Array, parts: Array) -> Array:
	# Pořadí podle hashe (nezávisí na pořadí v paměti ani na OS).
	var keyed := []
	for v: Variant in arr:
		keyed.append([_h(parts + [str(v)]), v])
	keyed.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	return keyed.map(func(k: Array) -> Variant: return k[1])


# ============================================================ kódy spisů
const B32 := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"


static func encode_code(level: int, seed_v: int, attempt: int, ver: int = L.GENERATOR_VERSION) -> String:
	var s := ""
	var v := seed_v
	for i in 5:
		s = B32[v % 32] + s
		v /= 32
	return "S%d%d-%s-%s" % [level + 1, ver, s, B32[attempt % 32]]


static func decode_code(code: String) -> Dictionary:
	var c := code.strip_edges().to_upper().replace(" ", "")
	var parts := c.split("-")
	if parts.size() != 3 or parts[0].length() != 3 or parts[0][0] != "S" or parts[1].length() != 5 or parts[2].length() != 1:
		return {}
	var level := int(parts[0][1]) - 1
	var ver := int(parts[0][2])
	if level < 0 or level > 3:
		return {}
	var seed_v := 0
	for ch in parts[1]:
		var i := B32.find(ch)
		if i < 0:
			return {}
		seed_v = seed_v * 32 + i
	var attempt := B32.find(parts[2])
	if attempt < 0:
		return {}
	return {"level": level, "version": ver, "seed": seed_v, "attempt": attempt}


# ============================================================ veřejné API
## Vytvoří nový případ pro obtížnost `level` (0–3). Respektuje historii (různost).
static func generate_new(level: int, seed_v: int, history: Array = [], log: Array = []) -> Dictionary:
	var last: Dictionary = history.back() if not history.is_empty() else {}
	var fallback: Dictionary = {}
	for attempt in MAX_ATTEMPTS:
		var c := build_case(level, seed_v, attempt)
		if c.is_empty():
			log.append("pokus %d: neplatná kombinace" % attempt)
			continue
		var errs := validate(c)
		if not errs.is_empty():
			log.append("pokus %d (%s/%s): %s" % [attempt, c["family"], c["layout"], "; ".join(errs)])
			continue
		if fallback.is_empty():
			fallback = c
		var why := similarity_reject(c, last)
		if why != "":
			log.append("pokus %d: příliš podobný předchozímu (%s)" % [attempt, why])
			continue
		c["attempt"] = attempt
		c["code"] = encode_code(level, seed_v, attempt)
		return c
	# Vyčerpané pokusy: použij ověřený záložní případ (různost se přizná).
	if not fallback.is_empty():
		fallback["repeat_admitted"] = true
		fallback["code"] = encode_code(level, seed_v, int(fallback["attempt"]))
		log.append("použit záložní spis %s" % fallback["code"])
		return fallback
	log.append("žádný platný spis")
	return {}


## Znovu sestaví přesně tentýž přijatý spis z kódu (bez vlivu historie).
static func from_code(code: String) -> Dictionary:
	var d := decode_code(code)
	if d.is_empty():
		return {}
	var ver := int(d["version"])
	if not ver in L.SUPPORTED_VERSIONS:
		return {"error": "Kód patří verzi pravidel %d, kterou tato hra nezná (umí %s)." % [ver, ", ".join(L.SUPPORTED_VERSIONS.map(func(v: int) -> String: return str(v)))]}
	var c := build_case(int(d["level"]), int(d["seed"]), int(d["attempt"]), ver)
	if c.is_empty() or not validate(c).is_empty():
		return {"error": "Kód neodpovídá platnému spisu."}
	c["code"] = encode_code(int(d["level"]), int(d["seed"]), int(d["attempt"]), ver)
	return c


## Podpis obsahu pro kontrolu různosti mezi po sobě jdoucími případy.
static func signature(c: Dictionary) -> Dictionary:
	return {"family": c["family"], "variant": c["variant"], "layout": c["layout"], "decisive": c["family"] + "/" + c["variant"],
		"method": c["mechanism"], "relation": c["relation"], "place": c["truth"]["place"], "code": c.get("code", ""),
		"decoy": c.get("decoy_keys", [""])[0] if not (c.get("decoy_keys", []) as Array).is_empty() else ""}


static func similarity_reject(c: Dictionary, last: Dictionary) -> String:
	if last.is_empty():
		return ""
	var s := signature(c)
	if s["family"] == last.get("family", "") and s["layout"] == last.get("layout", ""):
		return "stejná rodina i dispozice"
	var changed := 0
	var first_two := false
	for k: String in ["decisive", "method", "relation", "place"]:
		if s[k] != last.get(k, ""):
			changed += 1
			if k in ["decisive", "method"]:
				first_two = true
	if changed < 2 or not first_two:
		return "změnily se jen %d vlastnosti" % changed
	# Stejná podezřelá okolnost má v dalším spisu dostat jiný význam:
	# po „zamlčené návštěvě kvůli dokumentu“ přijde „zamlčená návštěva kvůli blízkému“ a naopak.
	var ld: String = last.get("decoy", "")
	if ld != "" and s["decoy"] != "":
		var pair := {"navsteva_dokument": "navsteva_blizky", "navsteva_blizky": "navsteva_dokument"}
		if pair.has(ld) and s["decoy"] != pair[ld]:
			return "zamlčená návštěva má dostat druhý význam"
		if not pair.has(ld) and s["decoy"] == ld:
			return "stejná slepá stopa"
	return ""


static func load_history() -> Array:
	if not FileAccess.file_exists(DataDir.p("case_history.json")):
		return []
	var f := FileAccess.open(DataDir.p("case_history.json"), FileAccess.READ)
	var d: Variant = JSON.parse_string(f.get_as_text())
	return d if d is Array else []


static func push_history(c: Dictionary) -> void:
	var h := load_history()
	h.append(signature(c))
	while h.size() > 12:
		h.pop_front()
	var f := FileAccess.open(DataDir.p("case_history.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(h, "  "))


# ============================================================ fáze 1+2: autor
## Všechny dvojice [rodina, varianta] platné pro danou verzi pravidel a obtížnost.
## Verze 3: všechny rodiny bez nových variant (kódy z dřívějška dají přesně tentýž spis).
## Verze 4: jen rodiny pavilonu dané obtížnosti, včetně nových variant.
static func _variants(ver: int = 3, level: int = 0) -> Array:
	var out := []
	var allowed: Array = L.LEVELS[level].get("families4", []) if ver >= 4 else []
	for fi in L.FAMILIES.size():
		if ver >= 4 and not L.FAMILIES[fi]["id"] in allowed:
			continue
		for vi in (L.FAMILIES[fi]["variants"] as Array).size():
			if int(L.FAMILIES[fi]["variants"][vi].get("since", 3)) > ver:
				continue
			out.append([fi, vi])
	return out


static func _g(gender: String, m: String, f: String) -> String:
	return f if gender == "f" else m


static func _fmt(t: String, d: Dictionary) -> String:
	return t.format(d)


static func build_case(level: int, seed_v: int, attempt: int, ver: int = L.GENERATOR_VERSION) -> Dictionary:
	var key := [ver, level, seed_v, attempt]
	var lv: Dictionary = L.LEVELS[level]
	var pairs := _shuffled(_variants(ver, level), key + ["rodina"])
	if pairs.is_empty():
		return {}
	var pick: Array = pairs[attempt % pairs.size()]
	var fam: Dictionary = L.FAMILIES[pick[0]]
	var var_: Dictionary = fam["variants"][pick[1]]
	var plan_id: String
	if ver >= 4:
		# dva půdorysy pavilonu se střídají s každým pokusem (jiná trasa i při stejném příběhu)
		var pl: Array = lv["plans4"]
		plan_id = pl[(attempt + _h([ver, level, seed_v, "mapa"])) % pl.size()]
	else:
		plan_id = _shuffled(fam["plans"], key + ["mapa"])[0]
	var plan: Dictionary = L.plan(plan_id)
	var roles := []
	for r: String in plan["points"]:
		if int(L.MIN_LEVEL[r]) <= level + 1:
			roles.append(r)
	var room_names := {}
	for r: String in roles:
		room_names[r] = fam["rooms"][r]
	# --- obsazení (veřejné pořadí = abecedně podle příjmení, nezávisle na viníkovi)
	var n: int = lv["suspects"]
	var cast: Array = _shuffled(fam["people"], key + ["obsazeni"]).slice(0, n)
	cast.sort_custom(func(a: Array, b: Array) -> bool: return String(a[0]).get_slice(" ", 1) < String(b[0]).get_slice(" ", 1))
	var persons := []
	for i in cast.size():
		var p: Array = cast[i]
		persons.append({"id": "p%d" % i, "name": p[0], "gender": p[1], "role": p[2], "short": String(p[0]).get_slice(" ", 1),
			"tint": _h([p[0], "portret"]) % 360})
	var ids: Array = persons.map(func(p: Dictionary) -> String: return p["id"])
	var r := _rng(key + ["pravda"])
	var culprit: String = ids[r.randi() % ids.size()]
	var place: String = ["O", "S"][r.randi() % 2]
	var wi := r.randi() % 2
	var di := r.randi() % 2
	var windows: Array = var_["windows"]
	var disputes: Array = var_["disputes"]
	var truth := {"person": culprit, "place": place, "window": windows[wi], "dispute": disputes[di][0]}
	var victim: Array = var_["victim"]
	var pmap := {}
	for p: Dictionary in persons:
		pmap[p["id"]] = p
	var c := {
		"schema": 1, "gen_version": ver, "content": L.CONTENT_VERSION,
		"pavilion": lv.get("pavilion", "") if ver >= 4 else "", "pav_name": lv.get("pav_name", "") if ver >= 4 else "",
		"hints": var_.get("hints", []), "blocker": var_.get("blocker", "screen"), "landmark": plan.get("landmark", ""),
		"level": level, "seed": seed_v, "attempt": attempt,
		"family": fam["id"], "family_title": fam["title"], "variant": var_["key"], "title": var_["title"],
		"mechanism": var_["mechanism"], "relation": var_["relation"], "question": fam["question"],
		"layout": plan_id, "layout_name": plan["name"], "roles": roles, "room_names": room_names,
		"victim": {"name": victim[0], "gender": victim[1], "role": victim[2], "first": String(victim[0]).get_slice(" ", 0)},
		"persons": persons, "truth": truth,
		"places": ["O", "S"], "windows": windows,
		"disputes": disputes.map(func(d: Array) -> Dictionary: return {"id": d[0], "text": d[1]}),
		"evidence": [], "items": {}, "decisive": var_["decisive"],
	}
	var base := {"victim": victim[0], "vfirst": c["victim"]["first"], "vrole": victim[2],
		"place": room_names[place], "window": windows[wi], "other": room_names["S" if place == "O" else "O"]}
	for rr: String in roles:
		base["room_" + rr] = room_names[rr]
	c["report"] = _fmt(var_["report"], base)
	c["reason"] = var_["reason"]
	c["known"] = var_["known"]
	c["open"] = var_["open"]
	c["first_task"] = var_["first_task"]
	c["consequence"] = var_["consequence"]
	var cp: Dictionary = pmap[culprit]
	c["story"] = _fmt(var_["story"], {"culprit": cp["name"], "culprit_short": cp["short"], "a": _g(cp["gender"], "", "a"),
		"dispute": disputes[di][1]})

	var ev := []
	var innocents: Array = _shuffled(ids.filter(func(x: String) -> bool: return x != culprit), key + ["nevinni"])
	var names_of := func(list: Array) -> String:
		var nm: Array = list.map(func(x: String) -> String: return pmap[x]["name"])
		nm.sort()
		return ", ".join(nm)
	var all_names: String = names_of.call(ids)

	# --- uzavřený okruh (vždy recepce)
	_add(ev, "soupis", "doc", "R", "Soupis osob a uzavření traktu",
		"Vrátná osobně sepsala každého, kdo byl při uzavření traktu uvnitř: %s. Oběť: %s (%s)." % [all_names, victim[0], victim[2]],
		"Na rubu: „Po celou dobu jsem hlídala jediný přístup. Nikdo další nevešel ani neodešel až do příjezdu pomoci.“ Podpis vrátné, razítko služby.",
		"vratnice", [{"t": "circle", "persons": ids.duplicate()}])
	# --- místo činu (ohledání) – leží v místě ohledání
	_add(ev, "ohledani", "doc", "O", "Lékařská zpráva a ohledání",
		"Lékařka potvrzuje, že %s zemřel%s následkem napadení. Poloha těla, převržená židle a stopy zápasu prokazují, že k napadení došlo v místnosti „%s“." % [victim[0], _g(victim[1], "", "a"), room_names[place]],
		"Poznámka: místo pozdějšího nálezu věcí oběti je jiné a pro určení místa činu nerozhoduje.",
		"ohledani", [{"t": "place", "place": place}])
	# --- poslední slova oběti → spor
	_add(ev, "diktafon", "tape", "O", "Poslední záznam oběti",
		"Diktafon oběti, poslední nahrávka: „%s“" % disputes[di][2],
		"Na štítku kazety je datum toho večera a iniciály %s." % _initials(victim[0]),
		"obet", [{"t": "dispute", "dispute": disputes[di][0]}], {"lines": [disputes[di][2]]})
	# --- laboratorní vzorek z místa činu (potvrzuje místo nebo slouží slepé stopě)
	var decoy_n: int = lv["decoys"]
	var decoys: Array = _shuffled(L.DECOYS, key + ["odbocky"]).slice(0, decoy_n)
	c["decoy_keys"] = decoys.map(func(d: Dictionary) -> String: return d["key"])
	var blood_decoy: Dictionary = {}
	for d: Dictionary in decoys:
		if d["key"] == "krev":
			blood_decoy = d
	var mech: String = var_["mechanism"]
	var alibi_texts: Array = var_["alibi"]
	var groups := []      # skupiny nevinných vyloučené alibi (každá z jiného zdroje)

	var window_room := "L"
	var extra_rooms: Array = roles.filter(func(x: String) -> bool: return x in ["A", "T", "X"])
	var spare: Array = _shuffled(extra_rooms, key + ["mistnosti"])
	# místnosti pro alibi a vysvětlení (S a L jsou vždy, A/T/X podle obtížnosti)
	var alibi_rooms: Array = spare + ["S", "R"]

	match mech:
		"znak", "vyhled", "znalost":
			var marks: Array = var_.get("mark", ["znak A", "znak B"])
			var true_mark: String = marks[0]
			var with_mark := innocents.slice(0, ceili((innocents.size()) / 2.0))
			var without := innocents.slice(with_mark.size())
			var trait_map := {}
			for pid: String in ids:
				trait_map[pid] = true_mark if (pid == culprit or pid in with_mark) else marks[1]
			var listing := []
			for p: Dictionary in persons:
				listing.append("%s – %s" % [p["name"], trait_map[p["id"]]])
			if mech == "znalost":
				var edition: String = var_["edition"]
				var readers: Array = [culprit] + with_mark
				var reader_names: String = names_of.call(readers)
				for pid: String in ids:
					trait_map[pid] = "čte" if pid in readers else "nečte"
				_add(ev, "veta", "overlay", place, "Vzkaz z místa činu",
					_fmt(var_["sentence"], {"edition": edition}), "Na rubu vzkazu je otisk prstů od tiskařské barvy. Písmo je tiskací, záměrně neosobní.",
					"vzkaz", [{"t": "trait_req", "trait": "čte"}])
				_add(ev, "rozdelovnik", "doc", "A" if "A" in roles else "S", "Rozdělovník tiskových zkoušek",
					_fmt(var_["distribution"], {"edition": edition, "list": reader_names}),
					"Výtisky jsou číslované a vrácené do archivu podepsané. Žádný výtisk nechybí.",
					"expedice", [{"t": "traits", "map": trait_map.duplicate()}])
			else:
				_add(ev, "znak", "photo", "L", var_.get("trait_title", "Snímek z chvíle činu"),
					_fmt(var_["trait_req"], {"mark": true_mark}),
					var_.get("trait_back", "Na rubu fotografie: číslo políčka, razítko laboratoře a poznámka „vyvoláno ráno po události, nic neretušováno“."),
					"zaznam_cinu", [{"t": "trait_req", "trait": true_mark}])
				_add(ev, "znaky", "photo", "R", var_.get("traits_title", "Přehled přítomných a jejich oděvu"),
					_fmt(var_["traits"], {"list": "; ".join(listing)}),
					"Autor snímku si poznamenal čas pořízení – ještě před rozhodným intervalem. Nikdo se poté nepřevlékal, potvrzuje šatna.",
					"prehled", [{"t": "traits", "map": trait_map.duplicate()}])
			if mech == "vyhled":
				var named: String = with_mark[0] if not with_mark.is_empty() else innocents[0]
				_add(ev, "svedek", "tape", "S", "Výpověď svědka",
					_fmt(var_["sight"], {"named": pmap[named]["name"]}),
					"Svědek byl ten večer usazen na označeném místě. Židle stojí na stejném místě dodnes.",
					"svedek", [{"t": "named", "person": named, "refuted_by": "vyhled"}], {"lines": [_fmt(var_["sight"], {"named": pmap[named]["name"]})]})
				_add(ev, "vyhled", "seat", place, "Místo svědka",
					var_.get("seat_text", "Z výšky očí svědka na označené židli zakrývá místo činu paraván s plátnem. Vidět je jen jeho horní hrana a stín nad ní – tvář ani postavu odtud rozpoznat nelze."),
					var_.get("seat_back", "Ověřeno vlastním pohledem z místa svědka. Jmenovité určení z této pozice není možné."),
					"vlastni_pohled", [])
			if with_mark.size() <= 1 or alibi_texts.size() < 2:
				groups = [with_mark]
			else:
				groups = [with_mark.slice(0, ceili(with_mark.size() / 2.0)), with_mark.slice(ceili(with_mark.size() / 2.0))]
			# lidé bez znaku nemusí mít alibi, ale část ho dostane (realističtější spis)
			if not without.is_empty() and groups.size() == 1 and alibi_texts.size() > 1 and level >= 2:
				groups.append([without[0]])
		"cas":
			var late: String = windows[1 - wi]
			c["decisive"] = String(c["decisive"]).replace("{late}", late.get_slice(" ", 0))
			_add(ev, "hlaseni", "doc", "R", "Zápis první hlídky",
				_fmt(var_["claim"], {"late_start": late.get_slice(" ", 0)}),
				var_.get("claim_back", "Hlídka připsala: „Hlas jsme poznali. Byl to on.“ Podpis četníka."),
				"hlidka", [{"t": "window", "window": late, "refuted_by": "pas"}])
			_add(ev, "pas", "tape", alibi_rooms[0], "Původní pás s hlášením",
				var_["replay"], "Štítek kotouče: „Koncové hlášení – ranní záznam“. V denním programu je u večerního hlášení poznámka „ze záznamu“.",
				"rozhlas", [], {"lines": [var_.get("replay_line", "Půjčené nástroje vraťte do modré… skř… skříně.")]})
			_add(ev, "kniha_udalosti", "doc", "S", var_.get("window_title", "Kniha událostí služebny"),
				_fmt(var_["window_doc"], {"window": windows[wi]}),
				"Kniha je vázaná a číslovaná. Mezi zápisy nechybí žádný list.",
				"sluzebna", [{"t": "window", "window": windows[wi]}])
			# viník má pravé alibi v zavádějícím intervalu – při chybném čase by vypadal nevinně
			_add(ev, "schuze", "doc", "L", "Prezenční list schůze",
				_fmt(var_["late_alibi"], {"late": late, "names": names_of.call([culprit] + innocents.slice(0, 1))}),
				"Podpisy jsou vlastnoruční, list potvrdila předsedající.",
				"schuze", [{"t": "alibi", "persons": [culprit] + innocents.slice(0, 1), "window": late}])
			groups = [innocents.slice(0, ceili(innocents.size() / 2.0)), innocents.slice(ceili(innocents.size() / 2.0))]
			window_room = ""
		"karta":
			var owner: String = innocents[0]
			var card: String = var_["card"]
			var hp: Dictionary = pmap[culprit]
			_add(ev, "karta_pouziti", "photo", "L", "Záznam z chvíle činu",
				_fmt(var_["card_use"], {"card": card}),
				"Záznam je souvislý od kontrolního záběru prázdného prostoru až po příchod pomoci.",
				"zaznam_cinu", [{"t": "card_used", "card": card}])
			_add(ev, "karta_vlastnik", "doc", "R", "Evidence svěřených předmětů",
				_fmt(var_["card_owner"], {"card": card, "owner": pmap[owner]["name"]}),
				"Evidence platí od rána toho dne. Změny během dne se zapisují zvlášť.",
				"evidence_spolku", [{"t": "card_holder", "card": card, "person": owner, "refuted_by": "karta_predani"}])
			_add(ev, "karta_predani", "doc", alibi_rooms[0], var_.get("handover_title", "Záznam o předání"),
				_fmt(var_["card_handover"], {"card": card, "owner": pmap[owner]["name"], "holder": hp["name"], "initials": _initials(hp["name"]),
					"a_owner": _g(pmap[owner]["gender"], "", "a")}),
				_fmt(var_.get("handover_back", "Svědek předání podepsal záznam. Předaný předmět podle něj nikdo další nepřevzal."), {"initials": _initials(hp["name"])}),
				"predani", [{"t": "card_holder", "card": card, "person": culprit}])
			var rest: Array = innocents.slice(1)
			if rest.size() >= 2:
				groups = [rest.slice(0, ceili(rest.size() / 2.0)), rest.slice(ceili(rest.size() / 2.0))]
			else:
				groups = [rest]
		"vylouceni":
			var k: int = min(alibi_texts.size(), 3 if level >= 2 else 2)
			k = min(k, innocents.size())
			groups = []
			for gi in k:
				groups.append([])
			for i in innocents.size():
				groups[i % k].append(innocents[i])
	# --- časový interval (pokud ho nedodal mechanismus)
	if window_room != "":
		var wtext: String = var_.get("window_doc", "Lékařka a záznam hodin na místě: k napadení došlo v intervalu {window}. Hodiny kontroloval technik týž den.")
		_add(ev, "cas", "doc", window_room, "Časový protokol",
			_fmt(wtext, {"window": windows[wi]}),
			"Kontrola hodin: odchylka do jedné minuty. Interval zahrnuje celý zaznamenaný děj.",
			"hodiny", [{"t": "window", "window": windows[wi]}])
	# --- alibi skupiny
	var gi2 := 0
	for g: Array in groups:
		if g.is_empty():
			continue
		var src: String = alibi_texts[gi2 % alibi_texts.size()]
		var room: String = alibi_rooms[gi2 % alibi_rooms.size()]
		if room == "R" and mech == "karta":
			room = "S"
		_add(ev, "alibi%d" % (gi2 + 1), "tape" if gi2 % 2 == 0 else "photo", room, "Souvislý záznam %d" % (gi2 + 1),
			_fmt(src, {"window": windows[wi], "names": names_of.call(g)}),
			"Záznam je nepřerušený. Nezávislá kontrola hodin potvrzuje celý interval %s." % windows[wi],
			"alibi_%d" % (gi2 + 1), [{"t": "alibi", "persons": g.duplicate(), "window": windows[wi]}])
		gi2 += 1
	# --- slepé stopy s vysvětlením
	var decoy_pool: Array = innocents.duplicate()
	for i in decoys.size():
		var d: Dictionary = decoys[i]
		var dp: String = decoy_pool[(i + 1) % decoy_pool.size()]
		var p: Dictionary = pmap[dp]
		var ga := _g(p["gender"], "", "a")
		var vars := {"p": p["name"], "a": ga, "place_name": room_names[place]}
		var clue_room: String = place if d["key"] in ["krev", "vyhruzka"] else "R"
		var exp_room: String = spare[(i + 1) % spare.size()] if not spare.is_empty() else "S"
		if d["key"] == "krev":
			_add(ev, "vzorek", "sample", place, "Skvrna na kovové hraně",
				"Zaschlá skvrna na kovové hraně u místa činu. Odběrová sada je po ruce.",
				"Odebraný vzorek označen kódem A. Původ: %s." % room_names[place], "laborator",
				[{"t": "suspicion", "person": dp, "explained_by": "decoy%d_vysvetleni" % i}], {"sample_of": dp, "code": "A"})
		else:
			_add(ev, "decoy%d" % i, "doc", clue_room, "Nález k prověření",
				_fmt(d["clue"], vars), "Zápis je pravý. Co znamená, z něj samotného nevyplývá.",
				"odbocka_%d" % i, [{"t": "suspicion", "person": dp, "explained_by": "decoy%d_vysvetleni" % i}])
		_add(ev, "decoy%d_vysvetleni" % i, "doc", exp_room, "Vysvětlení okolnosti",
			_fmt(d["explain"], vars), "Nezávislý dobový záznam, podepsaný jinou osobou než %s." % p["name"],
			"vysvetleni_%d" % i, [{"t": "explains", "person": dp}])
		p["decoy_line"] = _fmt(d["follow"], vars)
	if blood_decoy.is_empty():
		_add(ev, "vzorek", "sample", place, "Skvrna u místa napadení",
			"Zaschlá skvrna na podlaze u místa napadení. Odběrová sada je po ruce.",
			"Odebraný vzorek označen kódem A. Původ: %s." % room_names[place], "laborator",
			[], {"sample_of": "victim", "code": "A"})
	# --- doplňkové autorské podklady bez faktů pro řešič (kontext, skryté detaily)
	for xd: Array in var_.get("extra_docs", []):
		var xroom: String = xd[2] if xd[2] in roles else "R"
		_add(ev, xd[0], xd[1], xroom, xd[3], _fmt(xd[4], base), _fmt(xd[5], base), "kontext_" + String(xd[0]), [])
	# --- terminál (srovnání vzorků, podpis závěru) a služební linka (výslechy)
	_add(ev, "terminal", "terminal", "L", "Laboratorní terminál", "Srovnání vzorků a podpis závěrečného protokolu.", "", "zarizeni", [])
	_add(ev, "linka", "phone", "S", "Služební linka", "Spojení s pamětníky a svědky.", "", "zarizeni", [])
	# --- výslechy (výpovědi lidí – samy fakta řešiče nedávají)
	for p: Dictionary in persons:
		_statements(p, c, pmap, ev, groups, culprit, truth, disputes, di, key)
	c["evidence"] = ev
	# klíčové předměty dle dispozice
	c["items"] = {"karta": L.PICKUP_ROOM["karta"], "opis": L.PICKUP_ROOM["opis"]}
	c["id"] = "%s-%s-%d" % [fam["id"], var_["key"], _h(key) % 100000]
	return c


static func _add(ev: Array, id: String, kind: String, room: String, title: String, front: String, back: String, origin: String, facts: Array, extra: Dictionary = {}) -> void:
	var e := {"id": id, "kind": kind, "room": room, "title": title, "front": front, "back": back, "origin": origin, "facts": facts}
	e.merge(extra)
	ev.append(e)


static func _initials(name: String) -> String:
	var parts := name.split(" ")
	return "%s. %s." % [parts[0][0], parts[parts.size() - 1][0]]


static func _statements(p: Dictionary, c: Dictionary, pmap: Dictionary, ev: Array, groups: Array, culprit: String, truth: Dictionary, disputes: Array, di: int, key: Array) -> void:
	var ga := _g(p["gender"], "", "a")
	var r := _rng(key + ["vypoved", p["id"]])
	var vf: String = c["victim"]["first"]
	# motiv: každý má k oběti nějaký vztah; viník vždy k pravému sporu, další aspoň jeden také
	var d_idx := di if (p["id"] == culprit or r.randf() < 0.5) else 1 - di
	var vg: String = c["victim"]["gender"]
	var motive: String = [
		"Já a %s jsme se pohádali kvůli tomu, čemu %s říkal%s „%s“. Nebudu dělat, že ne." % [vf, _g(vg, "on", "ona"), _g(vg, "", "a"), disputes[d_idx][1]],
		"Kvůli věci, které se říkalo „%s“, jsem byl%s naštvan%s. Ale tohle bych neudělal%s." % [disputes[d_idx][1], ga, _g(p["gender"], "ý", "á"), ga],
		"Všichni věděli, o co %s jde: %s. Mně se to nelíbilo, to přiznávám." % [vf, disputes[d_idx][1]],
	][r.randi() % 3]
	var where := ""
	var in_group := -1
	for i in groups.size():
		if p["id"] in groups[i]:
			in_group = i
	if in_group >= 0:
		where = "V rozhodnou dobu jsem byl%s jinde a jsou na to záznamy. Zeptejte se, kdo nás viděl." % ga
	else:
		# Viník i nevinní bez souvislého záznamu mluví stejně – výpověď sama nic neprozradí.
		where = ["Byl%s jsem celou dobu sám%s v kanceláři. Nikdo mě neviděl, ale to přece nic neznamená." % [ga, _g(p["gender"], "", "a")],
			"Prošel%s jsem jen chodbou a hned zase odešel%s. Víc si nepamatuju." % [ga, ga],
			"Kde přesně jsem byl%s, už po letech nevím. Někde mezi chodbou a šatnou." % ga][r.randi() % 3]
	p["statement"] = ["%s, %s. %s" % [p["name"], p["role"], where], motive]
	p["motive"] = disputes[d_idx][0]
	# navazující otázky: předložení konkrétního důkazu otevře dodatek
	var fu := []
	for e: Dictionary in ev:
		for f: Dictionary in e["facts"]:
			var t: String = f["t"]
			if t == "alibi" and p["id"] in f["persons"]:
				fu.append({"evidence": e["id"], "line": "Ano, to jsem já na tom záznamu. V té době jsem nemohl%s být jinde. Teď to máte černé na bílém." % ga})
			elif t == "traits" and f["map"].has(p["id"]):
				fu.append({"evidence": e["id"], "line": ["Tohle jsem měl%s na sobě. Ale stejně tak i další lidé – podívejte se pořádně." % ga, "To je jen oblečení. Kolik lidí ho tam asi mělo?", "Ano, to sedí. Co z toho chcete vyvodit?"][r.randi() % 3]})
			elif t == "card_holder" and f["person"] == p["id"]:
				fu.append({"evidence": e["id"], "line": ("Ano, převzal%s jsem to. Ale kam jsem s tím šel%s, je moje věc." % [ga, ga]) if p["id"] == culprit else ("Bylo to svěřené mně, ale ráno jsem to předal%s dál. Je to zapsané." % ga)})
			elif t == "named" and f["person"] == p["id"]:
				fu.append({"evidence": e["id"], "line": "On mě viděl? Ze svého místa? Běžte si tam sednout a uvidíte sám."})
			elif t == "suspicion" and f["person"] == p["id"]:
				fu.append({"evidence": e["id"], "line": p.get("decoy_line", "To má jednoduché vysvětlení.")})
		if e["id"] == "diktafon":
			fu.append({"evidence": e["id"], "line": ["Ten spor se mě netýkal tolik, jak si myslíte.", "%s to myslel%s vážně. Kvůli tomu se tu ten večer všichni hádali." % [vf, _g(c["victim"]["gender"], "", "a")], "Slyšel%s jsem to už tehdy. Nikdo z nás nevěděl, jak to dopadne." % ga][r.randi() % 3]})
	p["followups"] = fu


# ============================================================ fáze 3: řešič
## Vrátí všechny hypotézy [osoba, místo, interval, spor] slučitelné s fakty `found`.
## `found` = pole důkazů (slovníků) – jen jejich veřejné fakty se použijí.
static func solve(c: Dictionary, found: Array) -> Array:
	var have := {}
	for e: Dictionary in found:
		have[e["id"]] = true
	var facts := []
	for e: Dictionary in found:
		for f: Dictionary in e["facts"]:
			if f.has("refuted_by") and have.has(f["refuted_by"]):
				continue
			facts.append(f)
	var persons: Array = (c["persons"] as Array).map(func(p: Dictionary) -> String: return p["id"])
	var circle := false
	for f: Dictionary in facts:
		if f["t"] == "circle":
			circle = true
	if not circle:
		persons.append(UNKNOWN)
	var out := []
	for p: String in persons:
		for pl: String in c["places"]:
			for w: String in c["windows"]:
				for d: Dictionary in c["disputes"]:
					var h := [p, pl, w, d["id"]]
					if consistent(h, facts):
						out.append(h)
	return out


## První fakt, který hypotézu vylučuje (nebo {} pokud žádný).
static func violation(h: Array, facts: Array) -> Dictionary:
	var p: String = h[0]
	var trait_req := []
	var traits := {}
	var card_used := false
	var holders := []
	for f: Dictionary in facts:
		match String(f["t"]):
			"circle":
				if not p in f["persons"]:
					return f
			"place":
				if h[1] != f["place"]:
					return f
			"window":
				if h[2] != f["window"]:
					return f
			"dispute":
				if h[3] != f["dispute"]:
					return f
			"alibi":
				if h[2] == f["window"] and p in f["persons"]:
					return f
			"named":
				if p != f["person"]:
					return f
			"trait_req":
				trait_req.append(f)
			"traits":
				traits.merge(f["map"])
			"card_used":
				card_used = true
			"card_holder":
				holders.append(f)
	for tr: Dictionary in trait_req:
		if traits.has(p) and traits[p] != tr["trait"]:
			return tr
	if card_used:
		for hf: Dictionary in holders:
			if p != hf["person"]:
				return hf
	return {}


static func consistent(h: Array, facts: Array) -> bool:
	return violation(h, facts).is_empty()


static func truth_tuple(c: Dictionary) -> Array:
	var t: Dictionary = c["truth"]
	return [t["person"], t["place"], t["window"], t["dispute"]]


# ============================================================ kontrola spisu
static func validate(c: Dictionary) -> Array:
	var errs := []
	var ev: Array = c["evidence"]
	var truth := truth_tuple(c)
	var sol := solve(c, ev)
	if sol.size() != 1:
		errs.append("řešení: %d" % sol.size())
	elif sol[0] != truth:
		errs.append("řešení nesouhlasí s pravdou")
	# okruh osob je nutný
	var no_circle := ev.filter(func(e: Dictionary) -> bool: return e["origin"] != "vratnice")
	# (u přenosné karty určuje držitele záznam o předání – okruh tam slouží jen k vyloučení cizí osoby u ostatních otázek)
	if c["mechanism"] != "karta" and solve(c, no_circle).size() <= 1:
		errs.append("okruh osob není nutný")
	# aspoň dvě nezávislé nutné větve pro určení osoby
	var origins := {}
	for e: Dictionary in ev:
		for f: Dictionary in e["facts"]:
			if f["t"] in PERSON_FACTS:
				origins[e["origin"]] = true
	var needed := 0
	for o: String in origins:
		var rest := ev.filter(func(e: Dictionary) -> bool: return e["origin"] != o)
		var s := solve(c, rest)
		if s.size() != 1 or s[0] != truth:
			needed += 1
	if needed < 2:
		errs.append("osobu určuje jen %d nezávislý pramen" % needed)
	# past: zavádějící tvrzení bez vyvrácení musí vést jinam
	for e: Dictionary in ev:
		for f: Dictionary in e["facts"]:
			if f.has("refuted_by"):
				var without := ev.filter(func(x: Dictionary) -> bool: return x["id"] != f["refuted_by"])
				var s := solve(c, without)
				if s.size() == 1 and s[0] == truth:
					errs.append("vyvrácení %s nic nemění" % f["refuted_by"])
	# veřejné fakty musí být čitelné v textu předmětu
	var names := {}
	for p: Dictionary in c["persons"]:
		names[p["id"]] = p["name"]
	for e: Dictionary in ev:
		var text: String = e["front"] + " " + e["back"]
		for f: Dictionary in e["facts"]:
			match String(f["t"]):
				"window":
					if not (text.contains(f["window"]) or text.contains(String(f["window"]).get_slice(" ", 0))):
						errs.append("%s: interval není v textu" % e["id"])
				"alibi", "circle":
					for pid: String in f["persons"]:
						if not text.contains(names[pid]):
							errs.append("%s: chybí jméno %s" % [e["id"], names[pid]])
				"place":
					if not text.contains(c["room_names"][f["place"]]):
						errs.append("%s: chybí místo" % e["id"])
	# rozmístění a dosažitelnost
	var roles: Array = c["roles"]
	for e: Dictionary in ev:
		if not e["room"] in roles:
			errs.append("%s mimo mapu (%s)" % [e["id"], e["room"]])
	var plan: Dictionary = _plan_of(c)
	for lk: Array in plan["links"]:
		if lk[0] in roles and lk[1] in roles and not _adjacent(plan, lk[0], lk[1]):
			errs.append("plán: spoj %s–%s nevede mezi sousedními místnostmi" % [lk[0], lk[1]])
	var reach := reachable_rooms(c)
	for e: Dictionary in ev:
		if not reach.has(e["room"]):
			errs.append("%s nedosažitelný" % e["id"])
	# žádné dva různé předměty se stejným ID
	var seen := {}
	for e: Dictionary in ev:
		if seen.has(e["id"]):
			errs.append("duplicitní %s" % e["id"])
		seen[e["id"]] = true
	return errs


## Projde mapu od vestibulu, sbírá klíčové předměty v dosažených místnostech.
static func _plan_of(c: Dictionary) -> Dictionary:
	return c["plan_override"] if c.has("plan_override") else L.plan(c["layout"])


## Spoj vede jen mezi sousedními buňkami mřížky – jinak mapa dveře nepostaví.
static func _adjacent(plan: Dictionary, a: String, b: String) -> bool:
	var pa: Array = plan["points"][a]
	var pb: Array = plan["points"][b]
	return absi(int(pa[0]) - int(pb[0])) + absi(int(pa[1]) - int(pb[1])) == 1


static func reachable_rooms(c: Dictionary) -> Dictionary:
	var plan: Dictionary = _plan_of(c)
	var roles: Array = c["roles"]
	var reach := {"V": true}
	var items := {}
	var changed := true
	while changed:
		changed = false
		for it: String in L.PICKUP_ROOM:
			if reach.has(L.PICKUP_ROOM[it]) and not items.has(it):
				items[it] = true
				changed = true
		for lk: Array in plan["links"]:
			if not (lk[0] in roles and lk[1] in roles) or not _adjacent(plan, lk[0], lk[1]):
				continue
			var need: String = lk[2]
			if need != "" and not items.has(need):
				continue
			for k in 2:
				var a: String = lk[k]
				var b: String = lk[1 - k]
				if reach.has(a) and not reach.has(b):
					reach[b] = true
					changed = true
	return reach
