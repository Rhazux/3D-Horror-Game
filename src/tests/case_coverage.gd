extends SceneTree
## Tabulka pokrytí knihovny: kolik ověřených spisů vzniklo pro rodinu × variantu × dispozici × obtížnost.
## godot --headless --path src --script res://tests/case_coverage.gd -- --out=../docs/data/pokryti_pripadu.csv
const G := preload("res://scripts/cases/case_generator.gd")


func _init() -> void:
	var out := "user://pokryti_pripadu.csv"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
	var counts := {}
	var invalid := 0
	var tried := 0
	var t0 := Time.get_ticks_msec()
	for level in 4:
		for s in 150:
			for attempt in 3:
				var c := G.build_case(level, 9000 + s * 131, attempt)
				tried += 1
				if not G.validate(c).is_empty():
					invalid += 1
					continue
				var k := "%s;%s;%s;%s;%s" % [c["family_title"], c["title"], c["mechanism"], c["layout_name"], CaseLibrary.LEVELS[level]["name"]]
				counts[k] = int(counts.get(k, 0)) + 1
	var ms := Time.get_ticks_msec() - t0
	var keys := counts.keys()
	keys.sort()
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_line("rodina;varianta;zpusob_usvedceni;dispozice;obtiznost;overenych_spisu")
	for k: String in keys:
		f.store_line("%s;%d" % [k, counts[k]])
	print("Sestaveno %d, odmítnuto %d, kombinací %d, průměr %.1f ms na spis" % [tried, invalid, keys.size(), float(ms) / tried])
	quit()
