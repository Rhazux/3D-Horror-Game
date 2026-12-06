extends SceneTree
## Pořadí objevů při přirozeném průchodu (nejdřív otevřené místnosti, pak za kartou a opisem):
## objeví se nejdřív věrohodná teorie a teprve potom obrat? Měří se u otisku (teorie = jediné
## jiné jméno), u krve a záznamů (dva podezřelí před rozhodujícím podkladem).
## godot --headless -s res://tests/nc_order_test.gd
const NG := preload("res://scripts/cases/nc_generator.gd")
const L := preload("res://scripts/cases/case_library.gd")

## Přirozený průchod: nejdřív všechny volně přístupné místnosti (podle vzdálenosti), pak ty za kartou a opisem.
static func room_order(c: Dictionary) -> Array:
	var links: Array = L.plan(c["layout"])["links"]
	var order := ["V"]
	var have := {}
	for pass_items: bool in [false, true]:
		var grew := true
		while grew:
			grew = false
			for lk: Array in links:
				for pair: Array in [[lk[0], lk[1]], [lk[1], lk[0]]]:
					if pair[0] in order and not pair[1] in order and (String(lk[2]) == "" or (pass_items and have.has(lk[2]))):
						order.append(pair[1])
						grew = true
			if "R" in order: have["karta"] = true
			if "O" in order: have["opis"] = true
	return order


func _init() -> void:
	var stats := {}
	var out := []
	for i in 200:
		var m := i % 4
		var c := NG.build_case(m, 1 + (i / 4) % 3, 5000 + i, 0)
		if c.is_empty() or not NG.validate(c).is_empty():
			continue
		var blind := c.duplicate(true)
		blind.erase("truth")
		blind.erase("alt")
		var found := []
		var states := []
		for r: String in room_order(c):
			for e: Dictionary in c["evidence"]:
				if e["room"] == r and not e["kind"] in ["terminal", "phone"]:
					found.append(e)
			found.append_array((c["evidence"] as Array).filter(func(e: Dictionary) -> bool: return e["kind"] == "intro" and not e in found))
			var w := {}
			for sl: Array in NG.solve(blind, found):
				w[sl[0]] = true
			states.append(w.keys())
		var v: String = c["variant"]
		var st: Array = stats.get(v, [0, 0, 0, 0])
		st[0] += 1
		var tp: String = String(c.get("theory_person", ""))
		var cul: String = c["truth"]["person"]
		var theory_first := false
		var two_first := false
		for k in states.size():
			var s: Array = states[k]
			if s.size() == 1 and s[0] == tp:
				theory_first = true
			if s.size() == 2 and tp in s and cul in s:
				two_first = true
			if s.size() == 1 and s[0] == cul:
				break
		# pořadí místností: podklady teorie dřív než podklady obratu
		var ord := room_order(c)
		var first_idx := func(ids: Array) -> int:
			var best := 99
			for e: Dictionary in c["evidence"]:
				if e["id"] in ids:
					best = mini(best, ord.find(e["room"]))
			return best
		var theory_ids: Array = {"otisk": ["vydejka_klic", "pouzdro"], "krev": ["krev_utocnika"], "synchronizace": ["zaznam_mista", "zaznam_recepce"], "cislo": ["predmet"]}.get(v, [])
		var turn_ids: Array = {"otisk": ["vraceni", "predani", "kontrola_tabule", "pozorovani"], "krev": ["alibi_krev"], "synchronizace": ["vypadky", "serizeni"], "cislo": ["vydejka"]}.get(v, [])
		if first_idx.call(theory_ids) < first_idx.call(turn_ids):
			st[3] = st[3] + 1 if st.size() > 3 else 1
		if theory_first:
			st[1] += 1
		if two_first:
			st[2] += 1
		stats[v] = st
	for v: String in stats:
		out.append("%-14s spisů %3d · podklady teorie v dřívější místnosti než obrat %3d · teorie jako jediné jiné jméno %3d · dva podezřelí před rozhodnutím %3d" % [v, stats[v][0], stats[v][3], stats[v][1], stats[v][2]])
	print("\n".join(out))
	FileAccess.open("user://nc_order_report.txt", FileAccess.WRITE).store_string("\n".join(out))
	quit()
