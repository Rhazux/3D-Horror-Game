
func _still():
	if not active or not count in TICKS:
		return
	var frame := get_viewport().get_texture().get_image()
	var stem := out.path_join("T%04d" % count)
	frame.save_png(stem + ".png")
	frame.save_jpg(stem + ".jpg", .96)
	print("SHOT ",count," ",actor.cam.global_transform," ",last_room)
