extends SceneTree
## Version 3: fixed registry of twenty people, active subsets, characteristics,
## reproducible codes and inactive people kept out of every case.
## Checks run on generated cases, not on the generator's own helper functions.

var errors := PackedStringArray()

func check(ok: bool, label: String) -> void:
	if not ok:
		errors.append(label)
		printerr("FAIL ", label)

func _init() -> void:
	var V3 = load("res://scripts/cases/nc_gen_v3.gd")
	var D = load("res://scripts/cases/nc_data_v3.gd")
	# --- R01: registry against the delivered JSON
	var spec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/people_registry_v1.json"))
	check(spec.people.size() == 20, "spec has 20 people")
	var ids := {}
	var names := {}
	var triples := {}
	for sp: Dictionary in spec.people:
		var p: Dictionary = V3.person(sp.person_id)
		check(not p.is_empty(), "registry has %s" % sp.person_id)
		check(p.get("name") == sp.display_name, "name of %s" % sp.person_id)
		check(p.get("sig") == sp.signature_codes, "signature of %s" % sp.person_id)
		ids[p.id] = true
		names[p.name] = true
		triples["".join(p.sig)] = true
	check(ids.size() == 20 and names.size() == 20 and triples.size() == 20, "20 unique ids, names and triples")
	for code in "ABCDEF":
		check(D.PEOPLE.filter(func(p): return code in p.sig).size() == 10, "ten profiles carry %s" % code)
	# --- E02: the worked narrowing examples
	var beg := ["person_01", "person_02", "person_05", "person_11", "person_17", "person_20"]
	var seq := [V3.matching(beg, []).size(), V3.matching(beg, ["A"]).size(), V3.matching(beg, ["A", "B"]).size(), V3.matching(beg, ["A", "B", "C"]).size()]
	check(seq == [6, 3, 2, 1], "beginner example 6-3-2-1: %s" % str(seq))
	var all20: Array = D.PEOPLE.map(func(p): return p.id)
	seq = [V3.matching(all20, []).size(), V3.matching(all20, ["A"]).size(), V3.matching(all20, ["A", "B"]).size(), V3.matching(all20, ["A", "B", "C"]).size()]
	check(seq == [20, 10, 4, 1], "expert example 20-10-4-1: %s" % str(seq))
	# --- victims and staff never collide with the twenty
	for v: Array in D.VICTIMS + D.STAFF:
		check(not names.has(v[0]), "separate registry: %s" % v[0])
	# --- generated cases
	var culprits := {}
	var premises := {}
	var structures := {}
	var counts := {0: 6, 1: 8, 2: 12, 3: 20}
	var visits := {}
	var dispatcher := {"prijem": "delivery of supplies", "provoz": "film reels", "zasobovani": "night dispatch desk", "hudba": "old pews"}
	var stable := {}   # person_id -> [name, sig, blood, print]
	var n := 0
	for map in 4:
		for diff in 4:
			for s in range(1, 11):
				var c: Dictionary = V3.generate_new(map, diff, 5000 + s * 131 + map * 17 + diff * 3)
				if c.is_empty():
					check(false, "generated %d/%d/%d" % [map, diff, s])
					continue
				n += 1
				culprits[c.truth.person] = true
				premises[c.premise_id] = true
				for st in c.structures:
					structures[st] = true
				check((c.persons as Array).size() == counts[diff], "%s: %d active" % [c.code, counts[diff]])
				check((c.not_involved as Array).size() == 20 - counts[diff], "%s: inactive count" % c.code)
				check(c.truth.person in c.active_ids, "%s: culprit active" % c.code)
				check(c.gen_version == 3 and c.catalog_version == 1, "%s: versions stored" % c.code)
				for p: Dictionary in c.persons:
					var visit_id: String = c.pavilion + "/" + p.role
					visits[visit_id] = true
					check(p.detail == D.PRESENCE[p.role][c.pavilion], visit_id)
					if p.role == "Dispatcher":
						check(p.detail.contains(dispatcher[c.pavilion]), "Dispatcher visit in " + c.pavilion)
					var row := [p.name, p.sig, p.blood, p.print]
					if stable.has(p.id):
						check(stable[p.id] == row, "%s keeps name and profiles in %s" % [p.id, c.code])
					stable[p.id] = row
				# R03: inactive names never appear outside the sign-out sheet
				for pid in c.not_involved:
					var nm: String = V3.person(pid).name
					for e: Dictionary in c.evidence:
						if e.id != "absent":
							check(not V3.ev_text(e).contains(nm), "%s: %s appears in %s" % [c.code, nm, e.id])
				# G02: same code, same case
				var again: Dictionary = V3.from_code(c.code)
				check(JSON.stringify(again) == JSON.stringify(c.duplicate(true).merged({"gen_attempts": again.get("gen_attempts")}, true)) or _same(again, c), "%s reproducible" % c.code)
				# culprit's characteristics all present; ambient never matches the culprit
				for code in V3.signature(c.truth.person):
					check(c.evidence.any(func(e): return e.id == "trait_" + code), "%s: trait %s" % [c.code, code])
				for e: Dictionary in c.evidence:
					if e.get("ambient", false):
						check(not e.trait in V3.signature(c.truth.person), "%s: ambient trait belongs to the culprit" % c.code)
	check(visits.size() == 80, "all 80 visits use the correct address")
	check(culprits.size() == 20, "all twenty people appear as culprits: %d" % culprits.size())
	check(premises.size() == 16, "sixteen premises used: %d" % premises.size())
	check(structures.size() >= 6, "at least six structures: %s" % str(structures.keys()))
	print("V3 REGISTRY: %d cases, %d culprits, %d premises, structures %s" % [n, culprits.size(), premises.size(), str(structures.keys())])
	print("V3 REGISTRY: ", "PASS" if errors.is_empty() else "FAIL (%d)" % errors.size())
	quit(0 if errors.is_empty() else 1)

func _same(a: Dictionary, b: Dictionary) -> bool:
	var x := a.duplicate(true)
	var y := b.duplicate(true)
	x.erase("gen_attempts")
	y.erase("gen_attempts")
	return JSON.stringify(x) == JSON.stringify(y)
