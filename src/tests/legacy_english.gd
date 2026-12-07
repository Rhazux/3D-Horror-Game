extends Node

const G := preload("res://scripts/cases/case_generator.gd")
const Brief := preload("res://scripts/cases/case_brief.gd")
const Evidence := preload("res://scripts/cases/evidence_text.gd")
var failures := {}
var families := {}
var variants := {}
var count := 0

func check_text(source: String, shown: String, where: String) -> void:
	if source.is_empty():
		return
	var lower := " " + shown.to_lower() + " "
	for fragment in ["{", " původ", " místnost", " místo ", " výpově", " svěd", " ten večer", " ze svého", " výhle", " nález", " stopa", " záznam", " vrat", " během ", " hodin", " podklad", " ověř", " tvář", " spis ", " vešker", " nebyl", " nemohl", " jsem ", " snímek", " který", " soupis", " celou dobu", " došlo ", " až "]:
		if lower.contains(fragment):
			failures[where + ": " + shown] = true
	if source == shown and source != "Expert":
		failures[where + ": " + source] = true

func audit(c: Dictionary) -> void:
	var before := JSON.stringify(c, "", true)
	var view := Brief.view(c)
	for key in ["title","layout_name","known","open","reason","first_task","story","consequence","decisive","report"]:
		check_text(c[key], view[key], c.variant + "/" + key)
	for e: Dictionary in c.evidence:
		var record := Evidence.view(c, e)
		for key in ["title","front","back"]:
			check_text(e[key], record[key], c.variant + "/" + e.id + "/" + key)
		if record.facts != e.facts:
			failures["altered evidence: " + e.id] = true
	for p: Dictionary in c.persons:
		for line: String in p.statement:
			check_text(line, Evidence.statement(c,p,line), c.variant + "/statement")
		for reply: Dictionary in p.followups:
			check_text(reply.line, Brief.Terms.Legacy.text(reply.line), c.variant + "/reply")
	if before != JSON.stringify(c, "", true):
		failures["altered canonical file: " + c.code] = true
	families[c.family] = true
	variants[c.variant] = true
	count += 1

func _ready() -> void:
	var saved: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/v010_cases.json"))
	for c: Dictionary in saved.values():
		audit(c)
	for version in [3,4]:
		for level in 4:
			for attempt in 16:
				var c := G.build_case(level, 600 + level, attempt, version)
				c.code = G.encode_code(level, 600 + level, attempt, version)
				audit(c)
	var specific := G.from_code("S23-AAADL-A")
	audit(specific)
	var seat := {}
	for e: Dictionary in specific.evidence:
		if e.id == "vyhled": seat = Evidence.view(specific,e)
	if not seat.get("front","").contains("Neither the face nor the figure"):
		failures["witness could not identify a face or figure"] = true
	check_text("test", "There is a witness výpověď here.", "deliberately mixed")
	if not failures.erase("deliberately mixed: There is a witness výpověď here."):
		failures["mixed-language self-test failed"] = true
	if variants.size() != 16:
		failures["missing variants"] = true
	print("LEGACY CASES ", count, " families ", families.size(), " variants ", variants.size(), " failures ", failures.size())
	for msg: String in failures:
		print("FAIL ", msg)
	get_tree().quit(0 if failures.is_empty() else 1)
