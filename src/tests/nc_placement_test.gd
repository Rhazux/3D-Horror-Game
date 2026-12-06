extends SceneTree
## Změna rozmístění stop mezi novými případy na téže mapě (historie jako v menu),
## shoda kódu v čistém profilu (bez historie), dosažitelnost a konflikty míst.
## godot --headless -s res://tests/nc_placement_test.gd
const NG := preload("res://scripts/cases/nc_generator.gd")


func _init() -> void:
	var fails := 0
	var out := []
	var hist := {}
	var seeds := [101, 202, 303, 404]
	var diffs := [1, 1, 3, 0]   # třetí případ mění obtížnost
	for m in 4:
		out.append("== mapa %d" % m)
		for i in seeds.size():
			var c: Dictionary = NG.generate_new(m, diffs[i], seeds[i] + m, hist.get(str(m), {}), [])
			var sig: Dictionary = NG.spot_signature(c)
			var prev: Dictionary = hist.get(str(m), {})
			var same := []
			var moved := []
			for k: String in sig:
				if prev.has(k):
					if prev[k] == sig[k]:
						same.append(k)
					else:
						moved.append("%s: %s → %s" % [k, prev[k], sig[k]])
			var errs: Array = NG.validate(c)
			var again: Dictionary = NG.from_code(c["code"])
			var rep: bool = NG.spot_signature(again) == sig and again["truth"] == c["truth"]
			out.append("  %d) %s · obtížnost %d · %s · opakované role: %d, přesunuté: %d, na stejném místě: %d%s%s" % [i + 1, c["code"], diffs[i], c["variant"],
				moved.size() + same.size(), moved.size(), same.size(), "" if errs.is_empty() else " · CHYBY " + str(errs), "" if rep else " · KÓD NEREPRODUKUJE"])
			for x: String in moved.slice(0, 4):
				out.append("       " + x)
			if not same.is_empty() or not errs.is_empty() or not rep:
				fails += 1
			hist[str(m)] = NG.history_entry(c, hist.get(str(m), {}))
	out.append("ROZMÍSTĚNÍ: " + ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	print("\n".join(out))
	var f := FileAccess.open("user://nc_placement_report.txt", FileAccess.WRITE)
	f.store_string("\n".join(out))
	quit(0 if fails == 0 else 1)
