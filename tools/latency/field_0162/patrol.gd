extends Node
## Linear capture of normal player input. No camera jumps or case state access.
var path:String
var yaw:=0.
var pitch:=0.
var prompt:Label
var room
var serial:=0
func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	run.call_deferred()

func frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame

func click_control(b: Button) -> void:
	var pixel: Vector2 = b.get_global_transform()*(b.size*.5)
	var pos: Vector2 = room.camera.unproject_position(room.board_point(pixel))
	for pressed in [true,false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = pos
		click.global_position = pos
		click.pressed = pressed
		get_viewport().push_input(click,true)
		await frames(2)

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
	await tick()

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
	var motion:=InputEventMouseMotion.new()
	motion.position=pos
	motion.global_position=pos
	get_viewport().push_input(motion,true)
	await frames(3)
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


func look(h:float,v:float,num:int):
	var dx:=wrapf(h-yaw,-180,180)/num
	var dy:=(v-pitch)/num
	var prev:=0.
	for i in num:
		var step:=smoothstep(0.,1.,float(i+1)/num)*num
		mouse(deg_to_rad(dx*(step-prev))/.0022,deg_to_rad(dy*(step-prev))/.0022)
		prev=step
		await frames(1)
	yaw=h
	pitch=v

func mark(tag:String):
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(path.path_join(tag+".jpg"),.92)
	print(tag," ",scan_text()," ",str(visible_text()).left(1900))

func choose_card() -> bool:
	# Read the visible markers in the same row as the Compare button.
	for b in get_viewport().find_children("*","Button",true,false):
		if not legible(b) or b.text!="Compare":continue
		var chips:=PackedStringArray()
		for t in b.get_parent().find_children("*","Label",true,false):
			if legible(t):chips.append(t.text.to_lower())
		var line:=" ".join(chips)
		if "whorl" in line and "13 ridges" in line and "scar near" in line:
			print("MATCH ROW ",line)
			await click(b.get_global_rect().get_center())
			return true
	return false

func run():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):path=arg.substr(6)
	var gs=get_node("/root/GameState")
	gs.calibrated=true
	gs.set_preset(2)
	gs.auto_resolution=false
	gs.frame_limit=0
	gs.vsync=false
	gs.apply_settings()
	await frames(40)
	room=get_tree().current_scene
	await mark("office")
	await look(-54,8,35)
	await key("W",.86)
	await look(-83,8,28)
	await mark("station")
	await frames(19)
	await look(-165,3,47)
	await look(-209,4,36)
	await mark("cork")
	await look(-254,3,42)
	await key("W",1.43)
	await look(-285,13,31)
	await mark("kit")
	await frames(24)
	await look(-312,5,27)
	await frames(36)
	await look(-362,1,44)
	await key("W",.77)
	await look(-384,0,25)
	await key("Space",.09)
	await frames(35)
	await click_control(room.board.map_buttons[0])
	await frames(22)
	await click_control(room.board.controls[0].back())
	await frames(33)
	await click_control(room.board.diff_buttons[0])
	await frames(29)
	seed(2)
	await click_control(room.board.depart)
	for i in 1350:
		await frames(1)
		if visible_text().has("Take Case File"):break
	await frames(70)
	await mark("start")
	await key("E",.06)
	await frames(55)
	yaw=0.
	pitch=0.
	await key("W",8.58)
	await look(-94,33,38)
	await mark("counter")
	var scanned:=false
	for side in [-90,90]:
		await look(side,34,38 if side>0 else 8)
		for tilt in [36,31,40,26,45]:
			for d in [-12,-19,-25,-31,-35,-5,0,8,15,20,24,28,33,38]:
				await look(side+d,tilt,2)
				await frames(3)
				var msg:=scan_text()
				if msg!="":
					print("SEEK ",side+d," ",tilt," ",msg)
					if "Attendance" in msg:
						scanned=true
						break
			if scanned:break
		if scanned:break
	print("ATTEND ",scanned)
	await mark("index")
	if scanned:
		await frames(19)
		await key("E",.08)
		await frames(88)
		await mark("register")
		await press_text("Turn Over")
		await frames(56)
		await key("J",.07)
		await frames(32)
	await look(-180,6,36)
	await key("W",3.81)
	await look(-345,4,45)
	await look(-360,0,12)
	await key("W",.89)
	await look(-74,0,31)
	await mark("door")
	await frames(26)
	await key("E",.06)
	await frames(24)
	await look(-70,4,10)
	await key("W",1.4)
	await look(-115,14,24)
	await key("W",.58)
	await look(-147,27,34)
	await mark("scene")
	await frames(19)
	await look(-162,34,19)
	await key("W",.68)
	await look(-181,51,28)
	await mark("first")
	await look(-181,45,11)
	await key("W",.24)
	await look(-195,55,19)
	await frames(9)
	for a in [-187,-191,-198,-179,-174,-169]:
		if "Brush" in scan_text():break
		await look(a,55,4)
		await frames(4)
	var hit:="Brush" in scan_text()
	print("AIM ",yaw," ",pitch)
	await mark("find")
	if hit:
		await key("Tab",.1)
		await frames(58)
		await mark("tray")
		await key("Tab",.1)
		await frames(10)
		var action:=scan_text()
		await key("2" if "Swab" in action else ("3" if "Brush" in action else ("5" if "cord" in action else "6")),.1)
		await frames(28)
		await mark("tool")
		await key("E",.17)
		await mark("sampling")
		await frames(61)
		await mark("checked")
		if Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:await key("J",.07)
		await frames(44)
		await press_text("Field tools")
		await frames(19)
		await press_text("Laboratory")
		await frames(33)
		await press_text("Process Trace")
		await frames(39)
		await mark("lab")
		await press_text("Compare")
		await frames(92)
		await mark("exclusion")
		var matched:=await choose_card()
		if not matched:await press_text("Compare")
		await frames(155)
		await mark("finding")
		if matched:
			await press_text("Open profile")
			await frames(120)
			await mark("profile")
		await press_text("Back to journal")
		await frames(23)
		await press_text("Evidence")
		await frames(48)
		await mark("reading")
		await key("J",.07)
		await frames(28)
	if Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:await key("J",.08)
	await frames(26)
	await press_text("Back to journal")
	await frames(14)
	await click(get_viewport().get_visible_rect().size*Vector2(.793,.212))
	await frames(32)
	for i in 12:
		var wheel:=InputEventMouseButton.new()
		wheel.position=get_viewport().get_visible_rect().size*Vector2(.628,.59)
		wheel.global_position=wheel.position
		wheel.button_index=MOUSE_BUTTON_WHEEL_DOWN
		wheel.pressed=true
		get_viewport().push_input(wheel,true)
		await frames(1)
		wheel.pressed=false
		get_viewport().push_input(wheel,true)
		await frames(1)
	await frames(19)
	await mark("return")
	print("SHELVE ",await press_text("Save Case"))
	await frames(40)
	if visible_text().has("Save Case and Return"):
		await press_text("Save Case and Return")
	await frames(110)
	await mark("back")
	gs.quit_game()
