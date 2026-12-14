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
	if "large" in OS.get_cmdline_user_args():GameState.text_large=true
	if "small" in OS.get_cmdline_user_args():get_window().size=Vector2i(1280,720)
	await tick(34)
	if visible_text().has("Take Case File"):
		await press_text("Take Case File")
		await tick(91)
	if "close" in OS.get_cmdline_user_args():
		GameState.set_reading_level(2)
		get_window().size=Vector2i(1280,720)
		await tick(32)
	print("DISPLAY ",get_window().size," large ", GameState.text_large)
	await key("J",.05)
	await tick(34)
	if not await check("Field tools","Laboratory"):return
	if not await check("Laboratory","SAMPLES"):return
	if not await check("02  ","Fingerprint"):return
	if not await check("Compare","No match",true):return
	var count:int=desk.f.lab_results.size()
	await shot("comparison")
	if not await check("Review","Alice Carter"):return
	if count!=desk.f.lab_results.size():fail("duplicate record");return
	if not await check("Cite pair","Cited"):return
	if not await check("Open Both Records","Evidence"):return
	await shot("paired")
	if not await check("Field tools","Laboratory"):return
	if not await check("Laboratory","SAMPLES"):return
	await key("Backspace",.06)
	await tick(18)
	if desk.mode!="journal":fail("Backspace");return
	if not await check("Final Report","Answers"):return
	if not await check("02    Evidence","CHOOSE A CLAIM"):return
	await shot("support")
	await key("Backspace",.05)
	await tick(20)
	if desk.mode!="journal":fail("Backspace report");return
	await key("J",.05)
	await tick(31)
	if desk.visible:fail("stow");return
	print("CLICK PASS ",get_window().size," records ",count)
	gs.quit_game()

func fail(reason:String)->void:
	print("CLICK FAIL ",reason," ",visible_text().slice(0,20))
	get_node("/root/GameState").quit_game()

func check(tag:String,response:String,ignore_case:=false)->bool:
	await tick(6)
	for c in get_viewport().find_children("*","Button",true,false):
		if c.disabled or not legible(c) or not c.text.begins_with(tag):continue
		var point_on_screen:Vector2=c.get_global_rect().get_center()
		var hover:=InputEventMouseMotion.new()
		hover.position=point_on_screen
		hover.global_position=point_on_screen
		get_viewport().push_input(hover,true)
		await tick(3)
		var start:=Time.get_ticks_usec()
		var release:=0
		for state in [true,false]:
			var e:=InputEventMouseButton.new()
			e.position=point_on_screen
			e.global_position=point_on_screen
			e.button_index=MOUSE_BUTTON_LEFT
			e.pressed=state
			if not state:release=Time.get_ticks_usec()
			get_viewport().push_input(e,true)
			if state:await get_tree().process_frame
		for step in 25:
			await RenderingServer.frame_post_draw
			var stamp:=Time.get_ticks_usec()
			var view:=" ".join(visible_text())
			if (response.to_lower() in view.to_lower()) or response in view:
				print("RESP ",tag," -> ",response," press_ms ",(stamp-start)/1000.," release_ms ",(stamp-release)/1000.)
				return true
		fail("response "+tag)
		return false
	fail("button "+tag)
	return false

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
