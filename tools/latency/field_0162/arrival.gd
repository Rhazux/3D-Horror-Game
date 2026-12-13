extends Node
## Regression for the take-file notice, tool drawer, case status and resized viewport.
var out: String
var failed := 0
var count := 0
var game
var before := false
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	run.call_deferred()

func frames(n: int) -> void:
	for i in n: await get_tree().process_frame

func action(name_: String) -> void:
	for down in [true,false]:
		var ev := InputEventAction.new()
		ev.action = name_
		ev.pressed = down
		get_tree().root.push_input(ev,true)
		await frames(2)

func inspect(tag: String, shot: bool = false) -> void:
	await frames(6)
	var notice: Label = game.hud._msg
	var message := notice.get_global_rect()
	var dock: Rect2 = game.kit.get_global_rect()
	var status: Rect2 = game.hud._case_status.get_global_rect()
	var gap := minf(dock.position.y,status.position.y) - message.end.y
	var good: bool = gap >= 12 and message.position.y >= 0 and not dock.intersects(status) and notice.get_line_count() == notice.get_visible_line_count() and notice.modulate.a > .5 and notice.is_visible_in_tree() and game.kit.is_visible_in_tree()
	var goal: Control = game.hud._obj_box
	var prompt: Control = game.hud._prompt
	good = good and (not goal.is_visible_in_tree() or not goal.get_global_rect().intersects(message))
	good = good and (not prompt.is_visible_in_tree() or not prompt.get_global_rect().intersects(message))
	count += 1
	if not good: failed += 1
	print("HUD ",tag," ",get_window().size," lines ",notice.get_line_count(),"/",notice.get_visible_line_count()," notice ",message," kit ",dock," case ",status," gap ",gap," ok ",good)
	if shot and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(out.path_join(tag+".jpg"),.97)

func run() -> void:
	var code := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.trim_prefix("--out=")
		if a.begins_with("--solve="): code = a.trim_prefix("--solve=")
		if a == "before": before = true
	if code == "" or out == "": return
	await frames(5)
	var gs = get_node("/root/GameState")
	gs.calibrated = true
	gs.set_preset(2)
	gs.auto_resolution = false
	gs.vsync = false
	gs.frame_limit = 0
	gs.fullscreen = false
	gs.window_resolution = Vector2i(1920,1080)
	gs.apply_settings()
	gs.field_hints = true
	gs.text_large = "large" in OS.get_cmdline_user_args()
	var win := get_window()
	win.size = Vector2i(1280,720) if gs.text_large else Vector2i(1920,1080)
	await frames(50)
	seed(162)
	load("res://scripts/cases/case_session.gd").pending_case = load("res://scripts/cases/nc_generator.gd").from_code(code)
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	for i in 2000:
		await frames(1)
		game = get_tree().current_scene
		if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked: break
	for b in game._intro.find_children("*","Button",true,false):
		if b.is_visible_in_tree() and b.text == tr("brief.take"):
			b.grab_focus()
			await frames(2)
			await action("ui_accept")
			break
	await frames(52)
	var initial: String = game.hud._msg.text
	print("TAKE ",code," large ",gs.text_large," text ",initial.replace("\n"," | "))
	if "field kit" not in initial.to_lower() or (code=="N313-AD885-A" and "Loading bay" not in initial):
		get_tree().quit(4)
		return
	await inspect("arrival",true)
	await action("field_kit")
	await inspect("open",true)
	if not before:
		game._caption_show("Sound","A stack of files slides off a shelf in the next room.")
		await frames(9)
		var subtitle: Rect2 = game._caption.get_global_rect()
		var note: Rect2 = game.hud._msg.get_global_rect()
		var kit: Rect2 = game.kit.get_global_rect()
		var ok: bool = game._caption.is_visible_in_tree() and note.end.y+8 <= subtitle.position.y and subtitle.end.y+12 <= kit.position.y and note.position.y>0
		if not ok: failed+=1
		print("CAPTION inside ",ok," notice ",note," sound ",subtitle," kit ",kit)
		await inspect("stack",true)
		game._caption_t=.01
		await frames(6)
	if not game.kit.expanded: failed += 1
	await action("field_kit")
	await inspect("closed")
	if game.kit.expanded: failed += 1
	for size in [Vector2i(1280,720),Vector2i(1280,960),Vector2i(1600,900),Vector2i(1920,810),Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(3840,2160),Vector2i(1600,900)]:
		win.size = size
		await frames(6)
		await inspect("resize"+str(size.x)+"x"+str(size.y),size in [Vector2i(1280,720),Vector2i(2560,1440),Vector2i(3840,2160)])
		print("WINDOW ",size," observed ",win.size," scaled ",get_viewport().get_visible_rect().size)
	gs.show_message("Exhibit recorded.",6.)
	await frames(24)
	await inspect("short")
	gs.show_message(initial+"\n"+initial.get_slice("\n",1),6.)
	await frames(24)
	await inspect("long")
	print("ARRIVAL ",count," failed ",failed)
	get_tree().quit(0 if (failed == 0) != before else 5)
