extends SceneTree
## Dávka nových spisů: jediné řešení, mezistav dvou jmen, dosažitelnost, rozmanitost, záloha.
## godot --headless -s res://tests/nc_batch_test.gd -- [--n8=100] [--n20=100] [--ctl=5]
const NG := preload("res://scripts/cases/nc_generator.gd")

func _init() -> void:
	var n8 := 100
	var n20 := 100
	var ctl := 5
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--n8="): n8 = int(a.substr(5))
		elif a.begins_with("--n20="): n20 = int(a.substr(6))
		elif a.begins_with("--ctl="): ctl = int(a.substr(6))
	var runs := []
	for i in n8: runs.append([i % 4, 1, 500 + i])
	for i in n20: runs.append([i % 4, 3, 900 + i])
	for m in 4:
		for k in ctl:
			runs.append([m, 0, 70 + k * 7 + m])
			runs.append([m, 2, 80 + k * 7 + m])
	var fails := 0
	var stats := {"mech": {}, "plan": {}, "fallback": 0, "attempts": 0, "place_split": 0, "time_found": 0, "carrier_rooms": {}, "spots": {}}
	var t0 := Time.get_ticks_msec()
	var sigs := {}
	var last := {}
	var max_ms := 0
	for rr: Array in runs:
		var log := []
		var t1 := Time.get_ticks_msec()
		var c := NG.generate_new(rr[0], rr[1], rr[2], last.get(rr[0], {}), log)
		max_ms = maxi(max_ms, Time.get_ticks_msec() - t1)
		if c.is_empty():
			fails += 1
			print("SELHÁNÍ ", rr, " ", log)
			continue
		var errs := NG.validate(c)
		if not errs.is_empty():
			fails += 1
			print("CHYBA ", c["code"], " ", errs)
		var again := NG.from_code(c["code"])
		if again.get("evidence", []) != c["evidence"] or again.get("persons", []) != c["persons"]:
			fails += 1
			print("KÓD NEREPRODUKUJE ", c["code"])
		last[rr[0]] = NG.history_entry(c, last.get(rr[0], {}))
		stats["mech"][c["variant"]] = stats["mech"].get(c["variant"], 0) + 1
		stats["plan"][c["layout"]] = stats["plan"].get(c["layout"], 0) + 1
		if c.get("fallback", false): stats["fallback"] += 1
		stats["attempts"] += int(c.get("gen_attempts", 1))
		if c["find_place"] != c["truth"]["place"]: stats["place_split"] += 1
		if c["time_known"] == "found": stats["time_found"] += 1
		for e: Dictionary in c["evidence"]:
			if e.has("spot"):
				var k: String = "%s→%s" % [e["carrier"], e["room"]]
				stats["carrier_rooms"][k] = stats["carrier_rooms"].get(k, 0) + 1
				stats["spots"]["%s/%s" % [e["room"], e["spot"]]] = true
		var sg := "%s|%s|%s|%s" % [c["variant"], c["truth"]["item"], c["persons"].map(func(p): return p["name"]).slice(0, 3), c["victim"]["name"]]
		sigs[sg] = sigs.get(sg, 0) + 1
	print("Spisů: %d, selhání: %d, záložních: %d, průměr pokusů: %.2f, nejdelší generování: %d ms, celkem %d ms" % [runs.size(), fails, stats["fallback"], float(stats["attempts"]) / runs.size(), max_ms, Time.get_ticks_msec() - t0])
	print("Mechanismy: ", stats["mech"])
	print("Půdorysy: ", stats["plan"])
	print("Místo činu ≠ nálezu: %d, čas jen nálezu: %d" % [stats["place_split"], stats["time_found"]])
	print("Různých fyzických míst použito: %d" % stats["spots"].size())
	print("Opakované podpisy obsahu: %d" % sigs.values().filter(func(v): return v > 1).size())
	var cr: Array = stats["carrier_rooms"].keys()
	cr.sort()
	print("Nosič→místnost: ", ", ".join(cr.map(func(k): return "%s %d" % [k, stats["carrier_rooms"][k]])))
	print("NCBATCH: " + ("PASS" if fails == 0 else "FAIL"))
	quit()
