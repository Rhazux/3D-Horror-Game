extends Node
## Kódy vydané v 0.11 (pravidla v1) otevřou i po změně pravidel přesně tentýž spis.
## godot --headless -s res://tests/nc_v1_codes_test.gd
const NG := preload("res://scripts/cases/nc_generator.gd")

func _ready() -> void:
	await get_tree().process_frame
	var fx: Dictionary = JSON.parse_string(FileAccess.open(OS.get_cmdline_user_args()[-1], FileAccess.READ).get_as_text())
	var bad := 0
	for code: String in fx:
		var c: Dictionary = NG.from_code(code)
		if JSON.stringify(c, "", true).sha256_text() != fx[code]:
			bad += 1
			print("ZMĚNA ", code)
	print("kódy v1 beze změny: %d z %d" % [fx.size() - bad, fx.size()])
	print("V1KÓDY: " + ("PASS" if bad == 0 else "FAIL"))
	get_tree().quit(0 if bad == 0 else 1)
