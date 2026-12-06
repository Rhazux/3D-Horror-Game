extends Node
## Jednorázově (na v0.10) uloží referenční data pro regresní test: spisy podle kódů,
## rozehranou pozici a archiv s odevzdaným výsledkem.
const G := preload("res://scripts/cases/case_generator.gd")
const CF := preload("res://scripts/cases/case_file.gd")
const CODES := ["S13-AAAAM-A", "S23-AAADL-A", "S33-AAAAZ-A", "S43-AAAA9-A", "S14-AAAAB-A", "S14-AAAAC-A", "S24-AAAAB-A", "S24-AAAAC-A", "S34-AAAAB-A", "S34-AAAAE-A", "S44-AAAAB-A", "S44-AAAAC-A"]

func _ready() -> void:
	var cases := {}
	for code: String in CODES:
		cases[code] = G.from_code(code)
	_w("res://tests/fixtures/v010_cases.json", cases)
	var c := G.from_code("S24-AAAAC-A")
	var f = CF.new(c)
	f.run_id = "fixture-run-1"
	for e: Dictionary in c["evidence"].slice(0, 5):
		f.collect(e["id"], e["room"], 10.0)
	f.draft = {"who": c["truth"]["person"], "place": c["truth"]["place"], "window": "", "dispute": "", "support": f.found.slice(0, 3)}
	f.player_pos = Vector3(4, 0, 4)
	_w("res://tests/fixtures/v010_save.json", f.to_dict())
	var g = CF.new(c)
	g.run_id = "fixture-run-0"
	for e: Dictionary in c["evidence"]:
		g.collect(e["id"], e["room"], 1.0)
	var t := G.truth_tuple(c)
	g.draft = {"who": t[0], "place": t[1], "window": t[2], "dispute": "", "support": g.found.duplicate()}
	var r: Dictionary = g.submit()
	var entry := {"code": c["code"], "run_id": g.run_id, "attempt_no": 1, "title": c["title"], "level": int(c["level"]), "status": "uzavřený",
		"date": "2026-12-06T18:00:00", "found": g.found.size(), "notes": [], "result": r, "save": {}}
	var legacy := {"code": "S13-AAAAM-A", "title": "Starý spis", "level": 0, "status": "uzavřený", "date": "2026-12-01T10:00:00", "found": 5, "notes": [], "save": {}}
	_w("res://tests/fixtures/v010_archive.json", [entry, legacy])
	print("FIXTURES OK")
	get_tree().quit()

func _w(p: String, d: Variant) -> void:
	var fa := FileAccess.open(p, FileAccess.WRITE)
	fa.store_string(JSON.stringify(d, "", false))
