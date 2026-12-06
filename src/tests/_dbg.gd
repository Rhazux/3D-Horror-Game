extends SceneTree
const NG := preload("res://scripts/cases/nc_generator.gd")
func _init() -> void:
	for code in ["N112-AAAAW-A","N122-AAAA4-A","N132-AAABF-A","N142-AAAA8-A","N212-AAAAX-A","N222-AAAAB-A","N232-AAAA7-A","N242-AAAA4-A","N312-AAAAW-A","N322-AAABE-A","N332-AAAA4-A","N342-AAABD-A","N412-AAAAX-A","N422-AAABD-A","N432-AAAAW-A","N442-AAAA6-A","N121-AAAAB-A","N121-AAAAJ-A","N141-AAAAB-A"]:
		var c := NG.from_code(code)
		print(code, " ", c.get("error", "%s %s %d" % [c["layout_name"], c["variant"], (c["persons"] as Array).size()]))
	quit()
