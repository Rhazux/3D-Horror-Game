extends Node
## Pravidla v2: důkazy mění průběh vyšetřování. Pro otisk, krev a dva záznamy ověří
## mezistavy (teorie → obrat → závěr), odebrání rozhodující informace, alternativní cesty
## a texty vyhodnocení podle skutečných nálezů hráče.
## godot --headless --path src res://tests/nc_story_test.tscn

const NG := preload("res://scripts/cases/nc_generator.gd")
const CF := preload("res://scripts/cases/case_file.gd")

var fails := 0
var out: Array[String] = []


func _say(t: String) -> void:
	print(t)
	out.append(t)


func _ok(cond: bool, t: String) -> void:
	_say(("  ok:    " if cond else "  CHYBA: ") + t)
	if not cond:
		fails += 1


func _file(code: String, skip: Array = []):
	var f = CF.new(NG.from_code(code))
	for e: Dictionary in f.c["evidence"]:
		if e["id"] in skip:
			continue
		f.collect(e["id"], e["room"], 0.0)
	return f


func _grade(f, who: String, sup: Array, extra := {}) -> Dictionary:
	f.draft = {"who": who, "support": sup.duplicate()}
	for k: String in f.dims():
		if k != "who":
			f.draft[k] = String(f.c["truth"].get(k, ""))
	for k: String in extra:
		f.draft[k] = extra[k]
	return f.grade()


func _st(r: Dictionary, k: String) -> Dictionary:
	for d: Dictionary in r["dims"]:
		if d["key"] == k:
			return d
	return {}


func _ready() -> void:
	# ---------------- otisk (Provozní pavilon, 8 jmen)
	var code := "N222-AAAAB-A"
	var c: Dictionary = NG.from_code(code)
	var P: String = c["theory_person"]
	var Q: String = c["truth"]["person"]
	_say("== OTISK %s · teorie %s · pachatel %s" % [code, _n(c, P), _n(c, Q)])
	var f = _file(code)
	f.processed["pouzdro"] = true
	var lab: Dictionary = f.lab_compare_ref("pouzdro", P)
	_ok(lab["result"] == "shoda", "laboratoř: otisk O-01 se shoduje s kartou %s (%s)" % [_n(c, P), lab["text"]])
	var wrong: Dictionary = f.lab_compare_ref("pouzdro", Q)
	_ok(wrong["result"] == "rozpor", "chybná karta: %s" % wrong["text"])
	var all_ids: Array = f.known_for_solver().map(func(e: Dictionary) -> String: return e["id"])
	var minimal: Array = f.minimal_support()
	_ok("predani" in minimal or "pozorovani" in minimal, "minimum obsahuje doklad o držení klíče: %s" % str(minimal))
	# teorie: výdejka bez vrácení = jediné jméno (mylné)
	var theory_set: Array = all_ids.filter(func(x: String) -> bool: return not x in ["vraceni", "kontrola_tabule", "predani", "pozorovani"])
	var g := _grade(f, P, theory_set)
	_ok(_st(g, "who")["state"] == CF.ST_WRONG, "obvinění %s (teorie z výdejky) je chybné" % _n(c, P))
	_say("     vysvětlení: " + _st(g, "who")["why"])
	_ok(String(_st(g, "who")["why"]).contains("Správně jsi určil") and String(_st(g, "who")["why"]).contains("nepřiložil"), "vysvětlení zmiňuje správně určený otisk i nepřiložené vrácení")
	# pachatel bez listu o vrácení: zbývají dva
	g = _grade(f, Q, theory_set)
	_ok(_st(g, "who")["state"] == CF.ST_WEAK, "správné jméno, ale přílohy ukazují na teorii (výdejka bez vrácení i sešitu): %s" % _st(g, "who")["why"])
	g = _grade(f, Q, all_ids.filter(func(x: String) -> bool: return not x in ["vraceni", "kontrola_tabule"]))
	_ok(_st(g, "who")["state"] == CF.ST_OK, "jiná platná cesta: sešit vrátnice (klíč vzat z tabule) bez listu o vrácení")
	g = _grade(f, Q, all_ids.filter(func(x: String) -> bool: return not x in ["predani", "pozorovani"]))
	_ok(_st(g, "who")["state"] == CF.ST_WEAK, "bez dokladu, kdo klíč vzal: znovu dva (%s)" % _st(g, "who")["why"])
	g = _grade(f, Q, minimal)
	_ok(_st(g, "who")["state"] == CF.ST_OK, "minimální doložení uznáno")
	# výdejku nenašel → text nesmí tvrdit, že ji našel
	var f2 = _file(code, ["vydejka_klic", "vraceni"])
	f2.processed["pouzdro"] = true
	f2.lab_compare_ref("pouzdro", P)
	g = _grade(f2, P, f2.known_for_solver().map(func(e: Dictionary) -> String: return e["id"]))
	var why: String = _st(g, "who")["why"]
	_ok(not why.contains("nepřiložil") or not why.contains("List o vrácení klíče“ – klíč se vrátil na tabuli dřív, než čin začal; ten jsi našel"), "nenalezené vrácení se nevydává za nalezené")
	_ok(why.contains("nenašel"), "vysvětlení uvádí, kde nenalezený podklad ležel: " + why)
	# alternativní cesta (kontrola tabule) – najdi spis s ní
	var alt_code := ""
	for s in range(1, 80):
		var cc := NG.generate_new(1, 1, s, {}, [])
		if cc["variant"] == "otisk" and (cc["evidence"] as Array).any(func(e: Dictionary) -> bool: return e["id"] == "kontrola_tabule"):
			alt_code = cc["code"]
			break
	if alt_code != "":
		var f3 = _file(alt_code)
		var a3: Array = f3.known_for_solver().map(func(e: Dictionary) -> String: return e["id"])
		var g3 := _grade(f3, f3.c["truth"]["person"], a3.filter(func(x: String) -> bool: return x != "vraceni"))
		_ok(_st(g3, "who")["state"] == CF.ST_OK, "%s: jiná platná cesta (kontrola tabule místo listu o vrácení) uznána" % alt_code)
	# ---------------- dva záznamy
	code = "N222-AAAAC-A"
	c = NG.from_code(code)
	_say("== ZÁZNAMY %s · pachatel %s · posun %d s" % [code, _n(c, c["truth"]["person"]), int(c["sync_info"]["off"])])
	f = _file(code)
	all_ids = f.known_for_solver().map(func(e: Dictionary) -> String: return e["id"])
	_ok("sync" in f.dims(), "protokol obsahuje otázku na srovnání hodin")
	g = _grade(f, c["truth"]["person"], all_ids)
	_ok(_st(g, "sync")["state"] == CF.ST_OK and _st(g, "who")["state"] == CF.ST_OK, "správný posun i osoba doloženy")
	g = _grade(f, c["truth"]["person"], all_ids, {"sync": "obracene"})
	_ok(_st(g, "sync")["state"] == CF.ST_WRONG and String(_st(g, "sync")["why"]).contains("znaménko"), "obrácené znaménko: " + _st(g, "sync")["why"])
	g = _grade(f, c["truth"]["person"], all_ids, {"sync": "jednotlive"})
	_ok(_st(g, "sync")["state"] == CF.ST_WRONG and String(_st(g, "sync")["why"]).contains("různé"), "synchronizace podle jednotlivých výpadků: " + _st(g, "sync")["why"])
	g = _grade(f, c["truth"]["person"], all_ids.filter(func(x: String) -> bool: return x != "vypadky"))
	_ok(_st(g, "who")["state"] == CF.ST_WEAK and _st(g, "sync")["state"] == CF.ST_WEAK, "bez provozní knihy (jistota společné události) žádný nezasloužený důkaz")
	g = _grade(f, c["sync_info"]["real_person"], all_ids)
	_ok(_st(g, "who")["state"] == CF.ST_WRONG, "obvinění člověka s alibi po srovnání: " + _st(g, "who")["why"])
	# ---------------- krev: přítomnost vs. čin
	code = "N242-AAAAE-A"
	c = NG.from_code(code)
	_say("== KREV %s · pachatel %s" % [code, _n(c, c["truth"]["person"])])
	f = _file(code)
	for e: Dictionary in c["evidence"]:
		if e["kind"] == "sample":
			f.processed[e["id"]] = true
			for pid: String in f.references("krev"):
				f.lab_compare_ref(e["id"], pid)
	g = _grade(f, c["truth"]["person"], ["krev_utocnika", "karty_krev1", "karty_krev2"])
	var wk: String = _st(g, "who")["why"]
	_ok(_st(g, "who")["state"] == CF.ST_WEAK and wk.contains("jen, že tam"), "jen krev obviněného = přítomnost: " + wk)
	g = _grade(f, c["truth"]["person"], f.minimal_support())
	_ok(_st(g, "who")["state"] == CF.ST_OK, "krev + ohledání + alibi druhé shody = doloženo")
	# uložení uprostřed porovnávání a načtení
	var f4 = _file(code)
	f4.processed["krev_utocnika"] = true
	f4.lab_compare_ref("krev_utocnika", c["persons"][0]["id"])
	f4.pin(c["truth"]["person"], "krev_utocnika", "shoda znaků")
	var d: Dictionary = f4.to_dict()
	var f5 = CF.from_dict(JSON.parse_string(JSON.stringify(d)))
	_ok(f5.processed.has("krev_utocnika") and f5.lab_results.size() == 1 and (f5.pins.get(c["truth"]["person"], []) as Array).size() == 1
		and f5.ev("krev_utocnika")["sample_of"] == c["truth"]["person"], "po uložení a načtení zůstal vzorek, porovnání i poznámka u stejné osoby")
	# ---------------- odebrání rozhodující informace (každý mechanismus v dávce)
	var stat := {"otisk": [0, 0], "synchronizace": [0, 0], "krev": [0, 0]}
	var last := {}
	for i in 120:
		var m := i % 4
		var cc := NG.generate_new(m, 1 + (i / 4) % 3, 3000 + i, last.get(m, {}), [])
		last[m] = NG.history_entry(cc, last.get(m, {}))
		if not stat.has(cc["variant"]):
			continue
		stat[cc["variant"]][0] += 1
		if NG.validate(cc).is_empty():
			stat[cc["variant"]][1] += 1
	for k: String in stat:
		_ok(stat[k][0] == 0 or stat[k][0] == stat[k][1], "%s: mezistavy (teorie → obrat → závěr) drží ve %d z %d spisů" % [k, stat[k][1], stat[k][0]])
	_say("PŘÍBĚH: " + ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	var fa := FileAccess.open("user://nc_story_report.txt", FileAccess.WRITE)
	fa.store_string("\n".join(out))
	get_tree().quit(0 if fails == 0 else 1)


func _n(c: Dictionary, pid: String) -> String:
	for p: Dictionary in c["persons"]:
		if p["id"] == pid:
			return p["name"]
	return pid
