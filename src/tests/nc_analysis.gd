extends SceneTree
## Rozbor spisu očima hráče: kdo zbývá po jednotlivých krocích, co je nutné, metrika synchronizace.
## godot --headless -s res://tests/nc_analysis.gd -- --codes=N121-AAAAB-A,... [--sync-metric]
const NG := preload("res://scripts/cases/nc_generator.gd")

static func who_left(c: Dictionary, ids: Array) -> Array:
	var blind := c.duplicate(true)
	blind.erase("truth")
	blind.erase("alt")
	var evs := (c["evidence"] as Array).filter(func(e: Dictionary) -> bool: return e["id"] in ids)
	var w := {}
	for s: Array in NG.solve(blind, evs):
		w[s[0]] = true
	return w.keys()


static func names(c: Dictionary, pids: Array) -> String:
	var nm := {}
	for p: Dictionary in c["persons"]:
		nm[p["id"]] = p["name"]
	return ", ".join(pids.map(func(x: String) -> String: return nm.get(x, x)))


func _init() -> void:
	var codes: Array = ["N121-AAAAB-A", "N121-AAAAJ-A", "N141-AAAAB-A"]
	var metric := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--codes="): codes = Array(a.substr(8).split(","))
		if a == "--sync-metric": metric = true
	var out := []
	for code: String in codes:
		var c: Dictionary = NG.from_code(code)
		var all: Array = (c["evidence"] as Array).map(func(e: Dictionary) -> String: return e["id"])
		out.append("## %s · %s · %d osob · %s · pravda: %s · alternativa: %s" % [code, c["layout_name"], (c["persons"] as Array).size(), c["variant"], names(c, [c["truth"]["person"]]), names(c, [String(c["alt"])])])
		var groups := {
			"otisk": [["před otiskem (alibi, výpovědi, soupis)", ["pouzdro", "karty_otisk1", "karty_otisk2", "vydejka_klic", "vraceni", "alibi_otisk", "predani", "pozorovani", "kontrola_tabule"]],
				["+ otisk zpracovaný a karty", ["vydejka_klic", "vraceni", "alibi_otisk", "predani", "pozorovani", "kontrola_tabule"]],
				["+ výdejka", ["vraceni", "alibi_otisk", "predani", "pozorovani", "kontrola_tabule"]],
				["+ list o vrácení", ["alibi_otisk", "predani", "pozorovani", "kontrola_tabule"]],
				["+ vše", []]],
			"synchronizace": [["bez záznamů", ["zaznam_mista", "zaznam_recepce", "vypadky", "serizeni"]],
				["+ kamera místa", ["zaznam_recepce", "vypadky", "serizeni"]],
				["+ kamera recepce (nesrovnané hodiny)", ["vypadky", "serizeni"]],
				["+ provozní kniha (jediný dvojitý výpadek)", ["serizeni"]],
				["+ vše", []]],
			"krev": [["bez krve", ["krev_utocnika", "krev_obeti", "karty_krev1", "karty_krev2", "alibi_krev"]],
				["+ krev a karty", ["alibi_krev"]],
				["+ vše", []]],
			"cislo": [["bez výdejky", ["vydejka", "kody", "kody2"]], ["+ vše", []]],
		}
		for st: Array in groups.get(c["variant"], []):
			var ids: Array = all.filter(func(x: String) -> bool: return not x in st[1])
			var left := who_left(c, ids)
			out.append("  %-46s → %d: %s" % [st[0], left.size(), names(c, left)])
		# nutné podklady pro jedinou osobu
		var need := []
		for id: String in all:
			if who_left(c, all.filter(func(x: String) -> bool: return x != id)).size() > 1:
				need.append(id)
		out.append("  bez kterého podkladu přestane být osoba jediná: %s" % str(need))
	if metric:
		var runs := []
		for i in 100: runs.append([i % 4, 1, 500 + i])
		for i in 100: runs.append([i % 4, 3, 900 + i])
		for m in 4:
			for k in 5:
				runs.append([m, 0, 70 + k * 7 + m])
				runs.append([m, 2, 80 + k * 7 + m])
		var last := {}
		var two := 0
		var syncable := 0
		var changes := 0
		for rr: Array in runs:
			var c := NG.generate_new(rr[0], rr[1], rr[2], last.get(rr[0], {}), [])
			last[rr[0]] = NG.history_entry(c, last.get(rr[0], {}))
			var recs := (c["evidence"] as Array).filter(func(e: Dictionary) -> bool: return e.has("recording"))
			if recs.size() < 2:
				continue
			two += 1
			var all: Array = (c["evidence"] as Array).map(func(e: Dictionary) -> String: return e["id"])
			var has_unique := (c["evidence"] as Array).any(func(e: Dictionary) -> bool: return e["facts"].any(func(f: Dictionary) -> bool: return f["t"] == "flicker_unique"))
			if has_unique:
				syncable += 1
			var with_sync := who_left(c, all)
			var no_sync := who_left(c, all.filter(func(x: String) -> bool: return x != "vypadky"))
			if with_sync != no_sync:
				changes += 1
		out.append("## Synchronizace v dávce %d spisů: dvě relevantní nahrávky %d, jde srovnat %d, změní závěr %d" % [runs.size(), two, syncable, changes])
	print("\n".join(out))
	quit()
