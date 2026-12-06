extends Node
## Úmyslná poškození nových spisů – validátor je musí každé odhalit.
## godot --headless --path src res://tests/nc_sabotage_test.tscn

const NG := preload("res://scripts/cases/nc_generator.gd")

var fails := 0
var out: Array[String] = []


func _say(t: String) -> void:
	print(t)
	out.append(t)


func _check(name: String, c: Dictionary) -> void:
	var errs: Array = NG.validate(c)
	if errs.is_empty():
		fails += 1
		_say("  NEODHALENO: " + name)
	else:
		_say("  odhaleno: %-34s → %s" % [name, str(errs.slice(0, 2))])


func _find(c: Dictionary, id: String) -> Dictionary:
	for e: Dictionary in c["evidence"]:
		if e["id"] == id:
			return e
	return {}


func _ready() -> void:
	var picks := {"krev": "N121-AAAAF-A", "otisk": "N121-AAAAB-A", "cislo": "N121-AAAAD-A", "synchronizace": "N121-AAAAJ-A", "cislo20": "N141-AAAAD-A", "krev20": "N141-AAAAB-A",
		"v2_otisk": "N222-AAAAB-A", "v2_sync": "N222-AAAAC-A", "v2_sync12": "N232-AAAAC-A", "v2_krev20": "N242-AAAAE-A", "v2_otisk20": "N242-AAAAC-A", "v2_cislo": "N222-AAAAD-A"}
	for k: String in picks:
		var base: Dictionary = NG.from_code(picks[k])
		_say("== %s %s (%d osob) – původní validace: %s" % [k, picks[k], (base["persons"] as Array).size(), "OK" if NG.validate(base).is_empty() else str(NG.validate(base))])
		# 1) dva rovnocenní podezřelí: rozhodující podklad zmizí
		var c := base.duplicate(true)
		c["evidence"] = (c["evidence"] as Array).filter(func(e: Dictionary) -> bool: return not e["id"] in c["decisive_ids"])
		_check("dva rovnocenní podezřelí", c)
		# 2) chybné přiřazení předmětu / stopy
		c = base.duplicate(true)
		var cul: String = c["truth"]["person"]
		var alt: String = c["alt"] if c["alt"] is String else String(c["alt"].get("person", ""))
		var done := false
		for e: Dictionary in c["evidence"]:
			for fa: Dictionary in e["facts"]:
				if fa["t"] == "codes":
					for code: String in fa["map"]:
						if fa["map"][code] == cul:
							fa["map"][code] = alt
						elif fa["map"][code] == alt:
							fa["map"][code] = cul
					done = true
				elif fa["t"] == "profiles" and (fa["map"] as Dictionary).has(cul) and (fa["map"] as Dictionary).has(alt):
					var tmp = fa["map"][cul]
					fa["map"][cul] = fa["map"][alt]
					fa["map"][alt] = tmp
					done = true
				elif fa["t"] == "sync":
					for sp: Array in fa["spans"]:
						sp[0] = alt if sp[0] == cul else (cul if sp[0] == alt else sp[0])
					done = true
				elif fa["t"] == "key_hold" and fa["person"] in [cul, alt]:
					fa["person"] = alt if fa["person"] == cul else cul
					done = true
				elif fa["t"] in ["alibi", "holder"] and fa.has("persons") and alt in fa["persons"]:
					fa["persons"] = (fa["persons"] as Array).map(func(x: String) -> String: return cul if x == alt else x)
					done = true
		if done:
			_check("chybné přiřazení předmětu/stopy", c)
		else:
			_say("  (přiřazení: varianta nemá vazbu k přehození)")
		# 3) nedosažitelná stopa
		c = base.duplicate(true)
		for e: Dictionary in c["evidence"]:
			if e["id"] in c["decisive_ids"]:
				e["room"] = "ZZ"
		_check("nedosažitelná stopa", c)
		# 4) neúplná kniha vydávaná za alibi
		c = base.duplicate(true)
		for e: Dictionary in c["evidence"]:
			if e["facts"].any(func(f: Dictionary) -> bool: return f["t"] in ["alibi", "group_alibi"]):
				e["incomplete"] = true
				break
		_check("neúplná kniha jako alibi", c)
		# 5) záměna jmen (text podkladů nesedí se seznamem osob)
		c = base.duplicate(true)
		var pa: Dictionary = {}
		var pb: Dictionary = {}
		for p: Dictionary in c["persons"]:
			if p["id"] == cul:
				pa = p
			elif p["id"] == alt:
				pb = p
		var tmpn = pa["name"]
		pa["name"] = pb["name"]
		pb["name"] = tmpn
		_check("záměna jmen", c)
	_say("SABOTÁŽE: " + ("PASS" if fails == 0 else "FAIL (%d neodhaleno)" % fails))
	var fa2 := FileAccess.open("user://nc_sabotage_report.txt", FileAccess.WRITE)
	fa2.store_string("\n".join(out))
	get_tree().quit(0 if fails == 0 else 1)
