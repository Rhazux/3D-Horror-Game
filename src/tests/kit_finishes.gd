extends Control
## Compare the actual 3D preview, not menu labels, with the same pose and light.
const Shop:=preload("res://scripts/cases/field_shop.gd")
var dest:=""
const W:=352
const H:=248
func _ready() -> void:
	if DataDir.is_default() or DisplayServer.get_name()=="headless":
		get_tree().quit(4)
		return
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dest="):dest=a.trim_prefix("--dest=")
	if dest.is_empty():
		get_tree().quit(3)
		return
	Shop.open(self,Callable(),Callable())
	var page:=get_node("EquipmentSkins") as Shop
	var sheet:=Image.create(W*5,H*4,false,Image.FORMAT_RGBA8)
	var minimum:=W*H
	for i in Shop.Style.IDS.size():
		if i%4==0:sheet.fill(Color("#2b3437"))
		page._pick(i)
		var frames:Array[Image]=[]
		for j in range(5):
			page._choose(j)
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			var raw:=page.preview.target.get_texture().get_image()
			if raw.get_width()<1:
				get_tree().quit(4)
				return
			raw.convert(Image.FORMAT_RGBA8)
			raw.resize(W,roundi(W*raw.get_height()/float(raw.get_width())),Image.INTERPOLATE_LANCZOS)
			var clip:=Image.create(W,H,false,Image.FORMAT_RGBA8)
			clip.fill(Color("#2b3437"))
			clip.blend_rect(raw,Rect2i(Vector2i.ZERO,raw.get_size()),Vector2i(0,(H-raw.get_height())/2))
			sheet.blit_rect(clip,Rect2i(0,0,W,H),Vector2i(j*W,(i%4)*H))
			for previous in frames:
				var count:=0
				for y in range(0,H,2):
					for x in range(0,W,2):
						var a:=previous.get_pixel(x,y)
						var b:=clip.get_pixel(x,y)
						if absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b)>.16:count+=1
				minimum=mini(count,minimum)
				print("%s %d vs %d: %d / %d"%( [Shop.Style.IDS[i],j,frames.find(previous),count,W*H/4] ))
			frames.append(clip)
		if i%4==3:sheet.save_jpg(dest.path_join("finish%d.jpg"%(i/4+1)),.95)
	page._dismiss()
	await get_tree().process_frame
	print("FINISH MINIMUM ",minimum)
	get_tree().quit(0 if minimum>0 else 1)
