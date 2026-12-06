extends SceneTree
## Kontrola generátoru: všechny obtížnosti × mnoho seedů, determinismus, kódy,
## různost po sobě jdoucích spisů a záměrně pokažené spisy.

const G := preload("res://scripts/cases/case_generator.gd")


func _init() -> void:
	var fails := 0
	var total := 0
	var combos := {}
	var fallbacks := 0
	for level in 4:
		for s in 64:
			var seed_v := 1000 + s * 7919
			var log := []
			var c := G.generate_new(level, seed_v, [], log)
			total += 1
			if c.is_empty():
				fails += 1
				print("FAIL L%d s%d: %s" % [level, seed_v, "\n  ".join(log)])
				continue
			if c.get("repeat_admitted", false):
				fallbacks += 1
			combos["%s/%s/%s" % [c["family"], c["variant"], c["layout"]]] = true
			# determinismus a kód
			var again := G.from_code(c["code"])
			if again.get("id", "") != c["id"] or JSON.stringify(again["evidence"]) != JSON.stringify(c["evidence"]):
				fails += 1
				print("FAIL kód %s se nesestavil stejně" % c["code"])
	# všechny varianty × všechny úrovně – přímé sestavení s kontrolou
	var bad := 0
	for level in 4:
		for attempt in 12:
			for s in 8:
				var c2 := G.build_case(level, 77 + s, attempt)
				var e := G.validate(c2)
				if not e.is_empty():
					bad += 1
					if bad < 15:
						print("INVALID L%d %s/%s/%s: %s" % [level, c2["family"], c2["variant"], c2["layout"], "; ".join(e)])
	# různost: dvacet po sobě jdoucích případů s historií
	var hist := []
	var prev := {}
	var div_fail := 0
	for i in 20:
		var c3 := G.generate_new(1, 5000 + i * 31, hist)
		if not prev.is_empty() and G.similarity_reject(c3, prev) != "" and not c3.get("repeat_admitted", false):
			div_fail += 1
		prev = G.signature(c3)
		hist.append(prev)
	# záměrně pokažené spisy
	var base := G.build_case(2, 4242, 0)
	var sabotage := 0
	var broken := []
	var c4 := base.duplicate(true)
	c4["evidence"] = (c4["evidence"] as Array).filter(func(e: Dictionary) -> bool: return not String(e["id"]).begins_with("alibi"))
	broken.append(["bez alibi", c4])
	c4 = base.duplicate(true)
	c4["evidence"] = (c4["evidence"] as Array).filter(func(e: Dictionary) -> bool: return e["id"] != "soupis")
	broken.append(["bez okruhu", c4])
	c4 = base.duplicate(true)
	(c4["evidence"][0] as Dictionary)["room"] = "Z"
	broken.append(["stopa mimo mapu", c4])
	c4 = base.duplicate(true)
	c4["truth"]["person"] = "p0" if c4["truth"]["person"] != "p0" else "p1"
	broken.append(["pravda nesedí", c4])
	c4 = base.duplicate(true)
	for e: Dictionary in c4["evidence"]:
		if e["room"] == "L":
			e["room"] = "A" if "A" in c4["roles"] else "L"
	c4["layout"] = "kridla"
	c4["roles"] = (c4["roles"] as Array).filter(func(r: String) -> bool: return r != "R")
	broken.append(["karta za vlastními dveřmi", c4])
	c4 = base.duplicate(true)
	for e: Dictionary in c4["evidence"]:
		for f: Dictionary in e["facts"]:
			if f["t"] in G.PERSON_FACTS:
				e["origin"] = "jediny_zaznam"
	broken.append(["jeden pramen za dva", c4])
	c4 = base.duplicate(true)
	for e: Dictionary in c4["evidence"]:
		if e["id"] == "cas" or e["id"] == "kniha_udalosti":
			e["front"] = "Hodiny se zastavily."
	broken.append(["fakt není v textu", c4])
	# dva stejně obhajitelní viníci: zmizí podklad, který jediný rozlišuje (znak / karta / výhled)
	c4 = G.from_code("S14-AAAAB-A")   # mechanismus „znak“: rozlišuje oděv na snímku
	c4["evidence"] = (c4["evidence"] as Array).filter(func(e: Dictionary) -> bool:
		for f: Dictionary in e["facts"]:
			if f["t"] in ["traits", "trait_req", "card_holder", "card_used", "named"]:
				return false
		return true)
	broken.append(["dva stejně obhajitelní viníci", c4])
	# nedosažitelná stopa: spoj v plánu vede přes roh (dveře se nepostaví)
	c4 = base.duplicate(true)
	var bad_plan: Dictionary = CaseLibrary.plan(c4["layout"]).duplicate(true)
	var dest: String = c4["truth"]["place"]
	for lk: Array in bad_plan["links"]:
		if dest in [lk[0], lk[1]]:
			var other: String = lk[0] if lk[1] == dest else lk[1]
			var po: Array = bad_plan["points"][other]
			bad_plan["points"][dest] = [int(po[0]) + 1, int(po[1]) + 1]
			break
	c4["plan_override"] = bad_plan
	broken.append(["nedosažitelná stopa (spoj přes roh)", c4])
	for b: Array in broken:
		var errs := G.validate(b[1])
		if errs.is_empty():
			print("SABOTÁŽ NEODHALENA: ", b[0])
		else:
			sabotage += 1
	# únik řešení: pozice viníka v seznamu a jeho výpověď nesmí být odlišitelné
	var pos_hist := [0, 0, 0, 0]
	var culprit_lines := {}
	var other_lines := {}
	for s2 in 400:
		var c5 := G.build_case(1, 20000 + s2, 0)
		var idx := 0
		for p: Dictionary in c5["persons"]:
			var key: String = String(p["statement"][0]).get_slice(".", 2).strip_edges().left(18)
			if p["id"] == c5["truth"]["person"]:
				pos_hist[idx] += 1
				culprit_lines[key] = true
			else:
				other_lines[key] = true
			idx += 1
	var leak := 0
	for k: String in culprit_lines:
		if not other_lines.has(k):
			leak += 1
	print("Pozice viníka v seznamu (4 osoby, 400 spisů): %s; výpovědi viníka bez protějšku u nevinných: %d" % [str(pos_hist), leak])
	if leak > 0 or pos_hist.min() < 60:
		fails += 1
	print("Případy: %d, selhání: %d, záložní: %d, kombinací rodina×varianta×mapa: %d" % [total, fails, fallbacks, combos.size()])
	print("Přímá sestavení s vadou: %d z %d" % [bad, 4 * 12 * 8])
	print("Různost: %d porušení ve 20 po sobě" % div_fail)
	print("Sabotáže odhaleny: %d z %d" % [sabotage, broken.size()])
	print("CASEGEN: " + ("PASS" if fails == 0 and div_fail == 0 and sabotage == broken.size() else "FAIL"))
	quit()
