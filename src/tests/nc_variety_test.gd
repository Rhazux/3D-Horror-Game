extends SceneTree
## Znovuhratelnost: několik nových spisů po sobě na stejné mapě a obtížnosti (s historií jako v menu).
## Odděleně: změna příběhu (důvod, původní závěr, teorie, rozhodující druh důkazu) a změna polohy.
## godot --headless -s res://tests/nc_variety_test.gd
const NG := preload("res://scripts/cases/nc_generator.gd")

func _init() -> void:
	var out := []
	var fails := 0
	for combo: Array in [[1, 1], [3, 0], [2, 3]]:
		var hist := {}
		var prev: Dictionary = {}
		out.append("== mapa %d, obtížnost %d (6 nových spisů po sobě)" % combo)
		for i in 6:
			var c := NG.generate_new(combo[0], combo[1], 7100 + i * 37 + combo[0], hist, [])
			hist = NG.history_entry(c, hist)
			var tp: Dictionary = {}
			for p: Dictionary in c["persons"]:
				if p["id"] == c.get("theory_person", ""):
					tp = p
			var dec_room: String = NG.decisive_room(c)
			var story := [c["reason_id"], c["original_id"], c["variant"], String(tp.get("relation", "")).left(30)]
			var diff := 0
			if not prev.is_empty():
				for k in 4:
					if story[k] != prev["story"][k]:
						diff += 1
			out.append("  %s · %s · důvod %s · původně %s · teorie: %s (%s) · rozhoduje %s v „%s“ · čin v „%s“ · liší se v %d ze 4" % [
				c["code"], c["layout_name"], c["reason_id"], c["original_id"], tp.get("name", "?"), story[3], c["variant"],
				c["room_names"].get(dec_room, dec_room), c["room_names"][c["truth"]["place"]], diff])
			if not prev.is_empty() and diff < 2:
				fails += 1
				out.append("    MÁLO ODLIŠNÝ PŘÍBĚH")
			prev = {"story": story}
	# poloha hlavního podkladu: místnosti napříč seedy (bez preference první místnosti v seznamu)
	for m in 4:
		var rooms := {}
		for s in 120:
			var c := NG.build_case(m, 1 + s % 3, 9000 + s, 0)
			if c.is_empty() or not NG.validate(c).is_empty():
				continue
			var r: String = c["variant"] + ":" + c["room_names"].get(NG.decisive_room(c), "?")
			rooms[r] = rooms.get(r, 0) + 1
		out.append("mapa %d – hlavní podklad podle mechanismu a místnosti: %s" % [m, str(rooms)])
	out.append("PESTROST: " + ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	print("\n".join(out))
	FileAccess.open("user://nc_variety_report.txt", FileAccess.WRITE).store_string("\n".join(out))
	quit(0 if fails == 0 else 1)
