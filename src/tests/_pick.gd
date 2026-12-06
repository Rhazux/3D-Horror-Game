extends SceneTree
const NG := preload("res://scripts/cases/nc_generator.gd")
const ND := preload("res://scripts/cases/nc_data.gd")
func _init() -> void:
	var want := {"00": "krev", "01": "otisk", "02": "synchronizace", "03": "cislo",
		"10": "synchronizace", "11": "otisk", "12": "synchronizace", "13": "krev",
		"20": "krev", "21": "synchronizace", "22": "cislo", "23": "otisk",
		"30": "otisk", "31": "krev", "32": "synchronizace", "33": "synchronizace"}
	var out := []
	for k: String in want:
		var m := int(k[0]); var d := int(k[1])
		var plan: String = ND.MAPS[m]["plans"][(d) % 2]
		var got := ""
		for s in range(20, 400):
			var c := NG.generate_new(m, d, s, {}, [])
			if c["variant"] == want[k] and c["layout"] == plan:
				got = "%s %s %s %s" % [k, c["code"], c["layout_name"], c["variant"]]
				break
		out.append(got if got != "" else k + " ?")
	print("\n".join(out))
	quit()
