extends SceneTree
const NG := preload("res://scripts/cases/nc_generator.gd")
func _init() -> void:
	var found := {}
	for m in 4:
		for d in 4:
			for s in range(1, 40):
				var c := NG.generate_new(m, d, s, {}, [])
				var k := "%d%d_%s" % [m, d, c["variant"]]
				if not found.has(k): found[k] = c["code"]
	var keys := found.keys(); keys.sort()
	for k in keys: print(k, " ", found[k])
	quit()
