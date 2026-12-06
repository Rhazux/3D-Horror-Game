extends SceneTree
const NG := preload("res://scripts/cases/nc_generator.gd")
const OT := preload("res://tests/nc_order_test.gd")
func _init() -> void:
	var n := 0
	for i in 200:
		var c := NG.build_case(i % 4, 1 + (i / 4) % 3, 5000 + i, 0)
		if c.is_empty() or c["variant"] != "otisk" or not NG.validate(c).is_empty(): continue
		var ord := OT.room_order(c)
		var g := NG._gated_rooms(c)
		var info := []
		for e in c["evidence"]:
			if e["id"] in ["vydejka_klic","pouzdro","vraceni","predani","kontrola_tabule","pozorovani"]:
				info.append("%s@%s(%d)" % [e["id"], e["room"], ord.find(e["room"])])
		print(c["layout"], " gated ", g, " order ", ord, " ", info)
		n += 1
		if n > 8: break
	quit()
