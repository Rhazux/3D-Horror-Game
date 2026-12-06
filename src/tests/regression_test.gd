extends Node
## Regrese proti referenčním datům v0.10: staré kódy dávají stejné spisy, stará pozice se načte,
## starý archivní výsledek se otevře a nový výpočet dá stejná hodnocení.
const G := preload("res://scripts/cases/case_generator.gd")
const CF := preload("res://scripts/cases/case_file.gd")
var fails := []

func _rd(p: String) -> Variant:
	return JSON.parse_string(FileAccess.open(p, FileAccess.READ).get_as_text())

func _norm(v: Variant) -> String:
	return JSON.stringify(JSON.parse_string(JSON.stringify(v)), "", true)

func _ready() -> void:
	var cases: Dictionary = _rd("res://tests/fixtures/v010_cases.json")
	var same := 0
	for code: String in cases:
		if _norm(G.from_code(code)) == _norm(cases[code]):
			same += 1
		else:
			fails.append("kód %s dává jiný spis" % code)
	print("staré kódy beze změny: %d z %d" % [same, cases.size()])
	var save: Dictionary = _rd("res://tests/fixtures/v010_save.json")
	var f = CF.from_dict(save)
	if f.found.size() != 5 or f.draft["who"] == "" or f.is_new():
		fails.append("stará pozice se nenačetla správně")
	else:
		print("stará pozice: %d stop, koncept %d ze 4, typ starý" % [f.found.size(), f.draft_filled()])
	var arch: Array = _rd("res://tests/fixtures/v010_archive.json")
	var entry: Dictionary = arch[0]
	var g = CF.new(cases["S24-AAAAC-A"])
	for e: Dictionary in g.c["evidence"]:
		g.collect(e["id"], e["room"], 1.0)
	var t := G.truth_tuple(g.c)
	g.draft = {"who": t[0], "place": t[1], "window": t[2], "dispute": "", "support": g.found.duplicate()}
	var r: Dictionary = g.grade()
	var old_states: Array = (entry["result"]["dims"] as Array).map(func(d): return [d["state"], d["why"]])
	var new_states: Array = (r["dims"] as Array).map(func(d): return [d["state"], d["why"]])
	if old_states != new_states:
		fails.append("přepočet starého výsledku se liší: %s × %s" % [old_states, new_states])
	else:
		print("archivní výsledek: stejná hodnocení a vysvětlení (%d ze 4)" % int(r["ok"]))
	var rs := CaseResult.new()
	add_child(rs)
	rs.show_result(entry["result"], {"title": entry["title"], "code": entry["code"]}, true)
	rs.show_result({}, {"title": arch[1]["title"], "code": arch[1]["code"]}, true)
	print("starý archivní záznam i záznam bez výsledku se otevřou")
	print("REGRESE: " + ("PASS" if fails.is_empty() else "FAIL\n  " + "\n  ".join(fails)))
	get_tree().quit()
