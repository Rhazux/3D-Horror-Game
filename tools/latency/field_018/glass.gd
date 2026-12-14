extends Node
## External acceptance aid. Uses ordinary input, the visible interaction prompt and readable UI only.
var path: String
var step := 0
var yaw := 0.0
var pitch := 0.0
var prompt: Label
var results: Array = []
var serial := 0
var recorder: AudioEffectRecord
var segment := 0
var chunk_start := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	run.call_deferred()

func audio_chunk() -> void:
	if not recorder: return
	recorder.set_recording_active(false)
	var audio := recorder.get_recording()
	if audio and audio.data.size()>0: audio.save_to_wav(path.path_join("sound-%03d.wav"%segment))
	segment+=1
	chunk_start=Time.get_ticks_msec()
	recorder.set_recording_active(true)

func run() -> void:
	var code: String
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="): path=arg.substr(6)
		if arg.begins_with("--solve="): code=arg.substr(8)
	if path.is_empty() or code.is_empty():return
	# Keep at most two playable investigation scenes resident at once.
	if path.get_file() in ["play2","play3"]:
		var other:=path.get_base_dir().path_join("play"+str(int(path.right(1))-2))
		var limit:=Time.get_ticks_msec()+3600000
		while not FileAccess.file_exists(other.path_join("released")):
			if Time.get_ticks_msec()>limit:
				get_tree().quit(4)
				return
			OS.delay_msec(300)
	# Fixture setup only. Input and text below have no reference to the case.
	var gs=get_node("/root/GameState")
	gs.calibrated=true
	gs.set_preset(2)
	gs.vsync=false
	gs.frame_limit=0
	gs.auto_resolution=false
	gs.fullscreen=false
	gs.window_resolution=Vector2i(1920,1080)
	gs.apply_settings()
	get_window().size=Vector2i(1920,1080)
	await tick(210)
	load("res://scripts/cases/case_session.gd").pending_save=load("res://scripts/cases/case_file.gd").load_save()
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	for t in 300:
		await tick(1)
		if t%15==0 and visible_text().has("Take Case File"):break
	await tick(66)
	print("BRIEF ",Time.get_ticks_msec())
	var game=get_tree().current_scene
	if not game or not game.get("desk"):
		get_tree().quit(4)
		return
	var desk=game.desk
	var last_trace:=""
	if "large" in OS.get_cmdline_user_args():GameState.text_large=true
	if "close" in OS.get_cmdline_user_args():GameState.set_reading_level(2)
	if "small" in OS.get_cmdline_user_args():get_window().size=Vector2i(1280,720)
	await tick(34)
	if visible_text().has("Take Case File"):
		await press_text("Take Case File")
		await tick(91)
	print("DISPLAY ",get_window().size," large ", GameState.text_large)
	await shot("world")
	for i in [1,2,3,4,5,6]:
		await key(str(i),.09)
		await tick(59)
		await shot("tool"+str(i))
	await key("Tab",.1)
	await tick(25)
	await shot("inventory")
	await key("Tab",.1)
	await tick(22)
	await key("J",.08)
	await tick(42)
	await shot("journal")
	for page in ["spis","dukazy","podezreli","tools","osa","souvislosti","vyslech","help","lab","zaver"]:
		desk._navigate(page)
		await tick(21)
		await measure(desk,page)
		if page=="lab":
			var count:=0
			for item in desk.f.found:
				if desk.f.ev(item).get("kind","") not in ["sample","print"]:continue
				count+=1
				last_trace=str(item)
				desk._trace=item
				desk._redraw()
				await tick(21)
				await measure(desk,page+str(count))
		if page=="zaver":
			for next in ["02    Evidence","03    Review"]:
				await press_text(next)
				await tick(24)
				await measure(desk,"step"+next.left(2))
	if "all-sizes" in OS.get_cmdline_user_args():
		var engine:=TextServerManager.get_primary_interface()
		var metrics:=FileAccess.open(path.path_join("type.jsonl"),FileAccess.WRITE)
		print("SCREEN_DPI ",DisplayServer.screen_get_dpi())
		for level in [0,1,2]:
			GameState.set_reading_level(level)
			for vp in [Vector2i(1280,720),Vector2i(1366,768),Vector2i(1600,900),Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(3840,2160),Vector2i(1920,1200),Vector2i(2560,1080)]:
				get_window().size=vp
				await tick(6)
				print("TEST SIZE ",vp," actual ",get_window().size," mode ",level)
				for group in ["spis","dukazy","podezreli","tools","osa","souvislosti","vyslech","help","lab","zaver"]:
					desk._navigate(group)
					await tick(5)
					if group=="lab":
						desk._trace=last_trace
						desk._redraw()
						await tick(5)
					var pages:Array=[""]
					if group=="zaver":pages.append_array(["02    Evidence","03    Review"])
					for which in pages:
						if which!="":
							await press_text(which)
							await tick(6)
						var title_:String=str(group)+str(which).left(2)
						var clips:=[]
						for label in desk.find_children("*","Control",true,false):
							if not legible(label):continue
							if label is ScrollContainer:
								var bar=label.get_h_scroll_bar()
								if bar.max_value>bar.page+3:clips.append(["width",bar.max_value,bar.page])
							if not label is Label and not label is Button:continue
							if label.text.strip_edges().is_empty():continue
							if label is Label and label.get_line_count()>label.get_visible_line_count()+1:clips.append(["text",label.text.left(16)])
							var font:Font=label.get_theme_font("font")
							var points:int=label.get_theme_font_size("font_size")
							var rids:=font.get_rids()
							var glyph:=0.
							if not rids.is_empty():
								var g:=engine.font_get_glyph_index(rids[0],points,120,0)
								if g:glyph=engine.font_get_glyph_size(rids[0],Vector2i(points,0),g).y
							var scale_y:float=label.get_screen_transform().get_scale().y
							metrics.store_line(JSON.stringify([level,get_window().size.x,get_window().size.y,title_,label.get_class(),label.text.strip_edges().left(30),points,snappedf(points*scale_y,.1),snappedf(glyph*scale_y,.1)]))
						if not clips.is_empty():print("CLIP ",vp," ",level," ",title_," ",clips.slice(0,4))
						if level==2 and vp==Vector2i(1280,720) or vp==Vector2i(1366,768) and level==1 and group in ["lab","zaver"] or vp==Vector2i(1920,1080) and level==0:
							await shot("size-%d-%d-%s"%[level,vp.x,title_])
				metrics.flush()
		metrics.close()
	print("GLASS END")
	gs.quit_game()

func measure(desk:Control,title:String):
	await shot(title)
	var clips:=[]
	for node in desk.find_children("*","Control",true,false):
		if not legible(node):continue
		if node is ScrollContainer:
			var bar=node.get_h_scroll_bar()
			if bar.max_value>bar.page+2:clips.append(["width",str(bar.max_value),str(bar.page),node.get_parent().name])
		elif node is Label and node.get_line_count()>0 and node.get_line_count()>node.get_visible_line_count()+1:
			clips.append(["text",node.text.left(19)])
	print("PAGE ",title," ",clips.slice(0,5)," ",visible_text().slice(0,4))

func shot(name_:String) -> void:
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(path.path_join(name_+".jpg"),.90)

func tick(n := 2) -> void:
	for i in n: await get_tree().physics_frame

func mouse(dx:float,dy:float) -> void:
	var m := InputEventMouseMotion.new()
	m.relative=Vector2(dx,dy)
	m.screen_relative=m.relative
	get_viewport().push_input(m,true)

func point(h:float,v:float) -> void:
	mouse(deg_to_rad(wrapf(h-yaw,-180,180))/.0022,deg_to_rad(v-pitch)/.0022)
	yaw=h
	pitch=v
	await tick(2)

func key(k:String,seconds:float) -> void:
	var code:=OS.find_keycode_from_string(k)
	for pressed in [true,false]:
		var event:=InputEventKey.new()
		event.physical_keycode=code
		event.keycode=code
		event.pressed=pressed
		Input.parse_input_event(event)
		await get_tree().create_timer(seconds if pressed else .06).timeout

func click(pos:Vector2) -> void:
	for pressed in [true,false]:
		var event:=InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT
		event.position=pos
		event.global_position=pos
		event.pressed=pressed
		get_viewport().push_input(event,true)
		await get_tree().process_frame

func legible(c:Control) -> bool:
	if not c.is_visible_in_tree() or c.modulate.a<.1: return false
	var centre:=c.get_global_rect().get_center()
	if not get_viewport().get_visible_rect().has_point(centre): return false
	var parent:=c.get_parent()
	while parent:
		if parent is Control and (parent.modulate.a<.1 or (parent.clip_contents and not parent.get_global_rect().has_point(centre))): return false
		parent=parent.get_parent()
	return true

func visible_text() -> Array:
	var words := []
	for c in get_viewport().find_children("*","Control",true,false):
		if c is Label or c is Button or c is RichTextLabel:
			if legible(c) and not c.text.is_empty(): words.append(c.get_parsed_text() if c is RichTextLabel else c.text)
	return words

func press_text(value:String) -> bool:
	for c in get_viewport().find_children("*","Button",true,false):
		if legible(c) and c.text.to_lower().contains(value.to_lower()) and not c.disabled:
			await click(c.get_global_rect().get_center())
			await tick(4)
			return true
	return false

func scan_text() -> String:
	if not is_instance_valid(prompt):
		for c in get_viewport().find_children("*","Label",true,false):
			if (c.text.begins_with("E — ") or c.text=="Move closer") and legible(c):
				prompt=c
				break
	return prompt.text.trim_prefix("E — ").strip_edges() if is_instance_valid(prompt) and prompt.is_visible_in_tree() else ""

func scan(cmd:Array) -> void:
	var start_heading:=yaw
	var start_pitch:=pitch
	var hits := {}
	for v in cmd[4]:
		for offset in range(int(cmd[1]),int(cmd[2])+1,int(cmd[3])):
			await point(start_heading+offset,v)
			var label:=scan_text()
			if label.is_empty() or hits.has(label): continue
			hits[label]=[roundi(yaw),roundi(pitch)]
	results.append(hits)
	await point(start_heading,start_pitch)

func execute(c:Array) -> void:
	match str(c[0]):
		"plan":
			await key("J",.05)
			await tick(23)
			await press_text("Case")
			await press_text("Map & field guide")
			await tick(4)
			for book in get_viewport().find_children("*","Control",true,false):
				if not legible(book) or not book.has_method("directions") or not book.has_method("screen"): continue
				# Same symbols as on the Field Guide page. Round to whole pixels.
				var here:Vector2=book.screen(book.position_on_plan)
				var icons: Array=[book.names[book.current],Vector2i(here.round()),roundi(rad_to_deg(Vector2.UP.angle_to(book.forward)))]
				if c.size()>1:
					for i in book.rooms.size():
						var box:Rect2=book.rooms[i]
						icons.append([book.names[i],Vector2i(book.screen(box.position).round()),Vector2i(book.screen(box.end).round())])
					for door in book.openings:icons.append(Vector2i(book.screen(door).round()))
					icons.append(["street",Vector2i(book.screen(book.street).round())])
				results.append(icons)
			await key("J",.05)
			await tick(23)
		"hunt":await search(c[1],int(c[2]),c[3])
		"read":await inspect_prompt()
		"handle":
			await tick(6)
			var label:=scan_text()
			if label=="Open door" or "Unlock" in label:
				await key("E",.07)
				await tick(33)
			else:await inspect_prompt()
		"buttons":
			for control in get_viewport().find_children("*","Button",true,false):
				if legible(control):results.append([control.text,control.get_global_rect().get_center()])
		"prompt":results.append(scan_text())
		"status":results.append([Input.mouse_mode,visible_text()])
		"room":
			await key("J",.05)
			await tick(23)
			await press_text("Case")
			await press_text("Map & field guide")
			results.append(visible_text().filter(func(s):return "•" in s))
			await key("J",.05)
			await tick(23)
		"choices":
			for control in get_viewport().find_children("*","OptionButton",true,false):
				if legible(control):
					await click(control.get_global_rect().get_center())
					await tick(3)
					var popup:PopupMenu=control.get_popup()
					if popup.visible:
						var names: Array = []
						for k in popup.item_count: names.append(popup.get_item_text(k))
						results.append([control.text,names])
						popup.hide()
		"choose":
			for control in get_viewport().find_children("*","OptionButton",true,false):
				if legible(control) and str(control.text)==str(c[1]):
					await click(control.get_global_rect().get_center())
					await tick(3)
					var popup:PopupMenu=control.get_popup()
					if popup.visible:
						for k in popup.item_count:
							if popup.get_item_text(k).to_lower().contains(str(c[2]).to_lower()):
								popup.set_focused_item(k)
								var ev:=InputEventKey.new()
								ev.keycode=KEY_ENTER
								ev.pressed=true
								popup.push_input(ev,true)
								await tick(2)
								break
					break
		"scroll":
			for k in absi(int(c[3])):
				var ev:=InputEventMouseButton.new()
				ev.position=Vector2(c[1],c[2])*get_viewport().get_visible_rect().size
				ev.global_position=ev.position
				ev.button_index=MOUSE_BUTTON_WHEEL_DOWN if int(c[3])>0 else MOUSE_BUTTON_WHEEL_UP
				ev.pressed=true
				get_viewport().push_input(ev,true)
				ev.pressed=false
				get_viewport().push_input(ev,true)
				await tick(1)
		"scan": await scan(c)
		"point": await point(c[1],c[2])
		"walk":
			await point(c[1],0)
			await key("W",c[2])
		"key": await key(c[1],c[2])
		"click": await click(Vector2(c[1],c[2])*get_viewport().get_visible_rect().size)
		"press": results.append(await press_text(c[1]))
		"text": results.append(visible_text())
		"wait": await get_tree().create_timer(c[1]).timeout
		"view": await shot(c[1])
		"pan":
			var h:=yaw
			var v:=pitch
			for i in 4:
				await point(h+90*i,8)
				await shot("%04d-pan-%d"%[step,i])
			await point(h,v)
		"level":
			mouse(0,-4000)
			await tick()
			mouse(0,deg_to_rad(85)/.0022)
			await tick()
			pitch=0
			yaw=0
		"end":
			var f:=FileAccess.open(path.path_join("released"),FileAccess.WRITE)
			f.store_string("done")
			f.close()
			audio_chunk()
			get_node("/root/GameState").quit_game()
			while is_inside_tree(): await get_tree().process_frame

var pages := 0
var lobby_start := 0
func inspect_prompt() -> bool:
	var label:=scan_text()
	if label.is_empty() or Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED:return false
	var slot:=""
	for verb in ["Read document","Swab blood","Brush for prints","Lift fibres","Take cord","Photograph detail","Collect recording","Inspect photograph","Inspect trace","Check the witness view","Take key"]:
		if verb in label:
			slot={"Swab blood":"2","Brush for prints":"3","Lift fibres":"6","Take cord":"5"}.get(verb,"1")
			break
	if slot=="":return false
	pages+=1
	print("HUD ",Time.get_ticks_msec()," ",pages," ",label)
	if pages<3 or slot!="1":await shot("object%03d"%pages)
	if slot!="1":
		await key(slot,.08)
		await tick(42)
		if label!=scan_text():return false
	await key("E",.09)
	await tick(110 if slot!="1" else 45)
	var words=visible_text()
	results.append([pages,label,words])
	if Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED:
		await shot("page%03d"%pages)
		if "Turn Over" in words and await press_text("Turn Over"):
			await tick(18)
			results.append(["reverse",visible_text()])
		if "Close (X)" in words:await key("X",.08)
		else:await key("J",.08)
		await tick(32)
	if slot!="1":
		await key("1",.06)
		await tick(32)
	return true

func search(arc:float,step_deg:int,tilts:Array) -> void:
	var start:=yaw
	var angle:=pitch
	var hits:={}
	for tilt in tilts:
		for a in range(-int(arc),int(arc)+1,step_deg):
			if Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED:break
			await point(start+a,tilt)
			var hint:=scan_text()
			if hint.is_empty() or hits.has(hint):continue
			hits[hint]=[roundi(yaw),roundi(pitch)]
			if hint=="Open door" or hint=="Close door":continue
			await inspect_prompt()
	await point(start,angle)
	results.append(hits)
