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
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="): path=arg.substr(6)
	Engine.max_fps=40
	if "--sound" in OS.get_cmdline_user_args():
		recorder=AudioEffectRecord.new()
		AudioServer.add_bus_effect(0,recorder)
		recorder.set_recording_active(true)
		chunk_start=Time.get_ticks_msec()
	while true:
		if recorder and Time.get_ticks_msec()-chunk_start>60000: audio_chunk()
		var p := path.path_join("%04d.json"%step)
		if FileAccess.file_exists(p):
			results = []
			for cmd in JSON.parse_string(FileAccess.get_file_as_string(p)):
				await execute(cmd)
			await get_tree().create_timer(.20).timeout
			await shot("%04d"%step)
			var out := FileAccess.open(path.path_join("%04d.txt"%step),FileAccess.WRITE)
			out.store_string(JSON.stringify(results,"\t"))
			out.close()
			step+=1
		await get_tree().create_timer(.08).timeout

func shot(name_:String) -> void:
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
		if legible(c) and c.text.to_lower().contains(value.to_lower()):
			await click(c.get_global_rect().get_center())
			await tick(4)
			return true
	return false

func scan_text() -> String:
	if not is_instance_valid(prompt):
		for c in get_viewport().find_children("*","Label",true,false):
			if c.text.begins_with("[E]") and legible(c):
				prompt=c
				break
	return prompt.text.trim_prefix("[E]").strip_edges() if is_instance_valid(prompt) and prompt.is_visible_in_tree() else ""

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
			var fresh := label.begins_with("Inspect ") and label not in ["Inspect sampling site","Inspect fingerprinted object","Inspect photograph","Inspect note"]
			if cmd.size()>5 and str(cmd[5])=="collect" and (fresh or label.begins_with("Lift fingerprint") or label.begins_with("Collect sample")):
				var prefix:="%04d-found-%02d"%[step,serial]
				serial+=1
				await shot(prefix+"-world")
				if label.begins_with("Lift fingerprint"):await key("2",.06)
				if label.begins_with("Collect sample"):await key("1",.06)
				await key("E",.06)
				await get_tree().create_timer(1.7 if not fresh else .25).timeout
				var words:=visible_text()
				results.append([label,words])
				await shot(prefix+"-front")
				if await press_text("Turn Over"):
					results.append([label+" · reverse",visible_text()])
					await shot(prefix+"-reverse")
				if Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED: await key("J",.05)
				if not fresh:await key("3",.05)
				await tick(3)
	results.append(hits)
	await point(start_heading,start_pitch)

func execute(c:Array) -> void:
	match str(c[0]):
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
			audio_chunk()
			get_node("/root/GameState").quit_game()
