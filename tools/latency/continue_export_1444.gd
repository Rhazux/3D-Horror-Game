extends Node
## Save & Return → office → Continue Case → same case; then restart (fresh scene load).
func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	run.call_deferred()

func wait_frames(n: int):
	for i in n: await get_tree().process_frame

func press(panel, label: String) -> bool:
	for button in panel.find_children("*","Button",true,false):
		if button.is_visible_in_tree() and button.text.trim_prefix("›  ").to_lower()==label.to_lower():
			button.grab_focus()
			button.pressed.emit()
			await wait_frames(2)
			return true
	print("NO BUTTON ", label, " in ", panel.find_children("*","Button",true,false).filter(func(b): return b.is_visible_in_tree()).map(func(b): return b.text))
	return false

func key(action:String):
	var event:=InputEventAction.new()
	event.action=action
	event.pressed=true
	get_tree().root.push_input(event,true)
	await get_tree().process_frame
	event.pressed=false
	get_tree().root.push_input(event,true)
	await get_tree().process_frame

func office():
	for i in 1200:
		await get_tree().process_frame
		if get_tree().current_scene and get_tree().current_scene.get("world") and get_tree().current_scene.get("player"):return get_tree().current_scene
	return null

func game_ready():
	for i in 2000:
		await get_tree().process_frame
		var g=get_tree().current_scene
		if g and g.has_method("_on_intro_taken") and g._ready_done:return g
	return null

func fail(msg):
	print("CONTINUE FAIL ", msg)
	get_tree().quit(1)

func run():
	await get_tree().process_frame
	get_tree().change_scene_to_file("res://scenes/records_office.tscn")
	var o=await office()
	await key("planning_board")
	var menu=o.page
	var terms=load("res://scripts/cases/case_terms.gd")
	if not await press(menu,terms.pavilion("prijem")):return fail("location")
	if not await press(menu,"Prepare departure  →"):return fail("order")
	await wait_frames(30)
	if not await press(menu,TranslationServer.translate("select.enter")):return fail("depart")
	var g=await game_ready()
	if g==null:return fail("arrival")
	if g._intro.visible and not await press(g._intro,TranslationServer.translate("brief.take")):return fail("intro")
	await wait_frames(30)
	var code=g.file.c.code
	var run_id=g.file.run_id
	g.file.notes["uvod"]="my note J with letter J"
	g.file.collect("soupis","R",1.0)
	print("IN CASE ", code, " save exists ", load("res://scripts/cases/case_file.gd").has_save())
	await key("pause")
	await wait_frames(5)
	if not g.pause.is_open:return fail("pause did not open")
	if not await press(g.pause._root,"Save & Return to Office"):return fail("save & return button")
	var o2=await office()
	if o2==null:return fail("office after return")
	var F=load("res://scripts/cases/case_file.gd")
	print("BACK IN OFFICE save exists ", F.has_save())
	if not F.has_save():return fail("no save after Save & Return")
	await key("ui_cancel")
	await wait_frames(5)
	if not await press(o2.page,"Continue Case"):return fail("continue button")
	var g2=await game_ready()
	if g2==null:return fail("continue arrival")
	if g2.file.c.code!=code or g2.file.run_id!=run_id:return fail("different case "+g2.file.c.code)
	if g2.file.notes.get("uvod","")!="my note J with letter J" or not g2.file.has("soupis"):return fail("lost note or finding")
	print("CONTINUE PASS ", code, " ", run_id)
	get_tree().root.get_node("GameState").quit_game()
