extends SceneTree
## Otisk generátoru N verze 1 (vydáno v 0.11): kód → SHA-256 celého spisu.
## Kódy vydané v 0.11 musí i po změně pravidel otevřít přesně tentýž případ.
## godot --headless -s res://tests/make_fixtures_nc_v1.gd
const NG := preload("res://scripts/cases/nc_generator.gd")

func _init() -> void:
	var codes := ["N121-AAAAB-A", "N121-AAAAJ-A", "N141-AAAAB-A", "N111-HJBVH-B", "N121-PGWY4-B", "N131-AY7S3-B", "N141-PNQF2-A",
		"N211-N5R89-A", "N221-GHJLW-A", "N231-6K9M6-A", "N241-4DDWU-B", "N311-KYD7J-A", "N321-4Y8BW-C", "N331-GYWRG-A",
		"N341-QPTG8-A", "N411-RE2BN-A", "N421-BZZ6L-A", "N431-M9ZY2-B", "N441-N8UHV-A", "N121-AAAAD-A", "N141-AAAAD-A", "N121-AAAAF-A"]
	var runs := []
	for i in 100: runs.append([i % 4, 1, 500 + i])
	for i in 100: runs.append([i % 4, 3, 900 + i])
	for m in 4:
		for k in 5:
			runs.append([m, 0, 70 + k * 7 + m])
			runs.append([m, 2, 80 + k * 7 + m])
	var last := {}
	for rr: Array in runs:
		var c := NG.generate_new(rr[0], rr[1], rr[2], last.get(rr[0], {}), [])
		last[rr[0]] = NG.spot_signature(c)
		codes.append(c["code"])
	var out := {}
	for code: String in codes:
		var c: Dictionary = NG.from_code(code)
		out[code] = JSON.stringify(c, "", true).sha256_text()
	var f := FileAccess.open("res://tests/fixtures/nc_v1_codes.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(out, "\t", true))
	print("zapsáno %d kódů v1" % out.size())
	quit()
