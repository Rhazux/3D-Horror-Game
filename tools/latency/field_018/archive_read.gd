extends Node
## Typography regression. Feed a closed investigation from an isolated profile.
var path: String
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	run.call_deferred()

func run() -> void:
	if DataDir.is_default():
		get_tree().quit(4)
		return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="): path=arg.substr(6)
	var gs=get_node("/root/GameState")
	gs.calibrated=true
	gs.set_preset(2)
	gs.fullscreen=false
	gs.window_resolution=Vector2i(1280,720)
	gs.apply_settings()
	await tick(210)
	var room=get_tree().current_scene
	var engine:=TextServerManager.get_primary_interface()
	var metrics:=FileAccess.open(path.path_join("type.jsonl"),FileAccess.WRITE)
	for level in [1,0,2]:
		GameState.set_reading_level(level)
		get_window().size=Vector2i(1920,1080) if level==0 else Vector2i(1280,720)
		await tick(13)
		room.open_station("archive")
		await tick(55)
		for title_ in ["archive","result"]:
			await shot(title_+str(level))
			var count:=0
			for label in room.page.find_children("*","Control",true,false):
				if not legible(label):continue
				if not label is Label and not label is Button:continue
				if label.text.strip_edges().is_empty():continue
				count+=1
				var font:Font=label.get_theme_font("font")
				var points:int=label.get_theme_font_size("font_size")
				var rids:=font.get_rids()
				var glyph:=0.
				if not rids.is_empty():
					var g:=engine.font_get_glyph_index(rids[0],points,120,0)
					if g:glyph=engine.font_get_glyph_size(rids[0],Vector2i(points,0),g).y
				var scale_y:float=label.get_screen_transform().get_scale().y
				metrics.store_line(JSON.stringify([level,get_window().size.x,get_window().size.y,title_,label.get_class(),label.text.strip_edges().left(30),points,snappedf(points*scale_y,.1),snappedf(glyph*scale_y,.1)]))
			print("VISIBLE ",title_," ",level," ",count)
			if count<4:
				get_tree().quit(6)
				return
			if title_=="archive":
				var found=false
				for b in room.page.find_children("*","Button",true,false):
					if b.is_visible_in_tree() and b.text==tr("archive.result"):
						b.pressed.emit()
						found=true
						break
				if not found:
					get_tree().quit(7)
					return
				await tick(36)
		room.close_page()
		await tick(14)
	metrics.close()
	print("ARCHIVE TYPE PASS")
	gs.quit_game()

func shot(name_:String) -> void:
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(path.path_join(name_+".jpg"),.90)

func tick(n := 2) -> void:
	for i in n: await get_tree().physics_frame

func legible(c:Control) -> bool:
	if not c.is_visible_in_tree() or c.modulate.a<.1: return false
	var centre:=c.get_global_rect().get_center()
	if not get_viewport().get_visible_rect().has_point(centre): return false
	var parent:=c.get_parent()
	while parent:
		if parent is Control and (parent.modulate.a<.1 or (parent.clip_contents and not parent.get_global_rect().has_point(centre))): return false
		parent=parent.get_parent()
	return true
