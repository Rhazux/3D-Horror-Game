extends SceneTree
# Exercise the shipping board, both power states, the exit UI and the archive.
# Submission is deliberately empty: this check measures routing, not deduction.
func _initialize():
	run.call_deferred()

func wait_frames(n: int):
	for i in n: await process_frame

func press(panel, label: String) -> bool:
	for button in panel.find_children("*","Button",true,false):
		if button.is_visible_in_tree() and button.text.trim_prefix("›  ").to_lower()==label.to_lower():
			button.grab_focus()
			button.pressed.emit()
			await wait_frames(2)
			return true
	return false

func key(action:String):
	var event:=InputEventAction.new()
	event.action=action
	event.pressed=true
	root.push_input(event,true)
	await process_frame
	event.pressed=false
	root.push_input(event,true)
	await process_frame

func check_route(id:String, difficulty:int, night:bool) -> String:
	for i in 900:
		await process_frame
		if current_scene and current_scene.get("world") and current_scene.get("player"):break
	await key("planning_board")
	var menu=current_scene.page
	if not menu:return "board"
	var terms=load("res://scripts/cases/case_terms.gd")
	if not await press(menu,terms.pavilion(id)):return "location"
	if not await press(menu,"Prepare departure  →"):return "order"
	await wait_frames(30)
	if menu.active_side!=1:return "order camera"
	if not await press(menu,TranslationServer.translate("mode.night" if night else "mode.cold")):return "mode"
	if not await press(menu,terms.difficulty(difficulty)):return "difficulty"
	if not await press(menu,TranslationServer.translate("select.enter")):return "depart"
	for i in 1600:
		await process_frame
		if current_scene and current_scene.has_method("_on_intro_taken") and current_scene._ready_done and current_scene._intro.visible and not current_scene._intro._locked:break
	var game=current_scene
	if not game or not game.get("_ready_done"):return "arrival"
	var file=game.file
	if file.c.pavilion!=id or file.c.level!=difficulty or file.c.persons.size()!=[6,8,12,20][difficulty]:return "case roster or address"
	if int(file.c.get("gen_version",0))!=3 or (file.c.not_involved as Array).size()!=20-[6,8,12,20][difficulty]:return "new case must use rules v3 and the twenty-person registry"
	if file.c.evidence.any(func(e):return e.kind in ["terminal","phone"]):return "world terminal or phone in a new case"
	if not await press(game._intro,TranslationServer.translate("brief.take")):return "intro"
	if (game.circuit!=null)!=night:return "circuit type"
	if night:
		var sw=game.circuit
		sw.interact(game.player)
		if not file.instrument_power or sw.lamps[0].visible or sw.work_lights.is_empty() or not sw.work_lights[0].visible:return "instrument branch"
		var disk=load("res://scripts/cases/case_file.gd")
		var restored=disk.from_dict(disk.load_save())
		if not restored.instrument_power or restored.c.field_mode!="night":return "resume"
		sw.interact(game.player)
		if file.instrument_power or not sw.lamps[0].visible or sw.work_lights[0].visible:return "aisle branch"
	var code=file.c.code
	var entry=file.run_id
	game.request_exit()
	await wait_frames(30)
	if not await press(game._exit_dialog,TranslationServer.translate("exit.ask")):return "request submission"
	if not await press(game._exit_dialog,TranslationServer.translate("exit.yes")):return "confirm submission"
	if not game.report.get("archive_ok",false):return "archive write"
	if not await press(game._result,TranslationServer.translate("result.menu")):return "result"
	for i in 800:
		await process_frame
		if current_scene and current_scene.get("world") and current_scene.get("player"):break
	var office=current_scene
	office.open_station("archive")
	var archive=load("res://scripts/cases/case_session.gd").archive()
	if archive[0].run_id!=entry or archive[0].field_mode!=("night" if night else "cold"):return "archived attempt"
	if not await press(office.page,TranslationServer.translate("archive.result")):return "inspect archived report"
	print("OFFICE RENDER RESOURCES ",Performance.get_monitor(Performance.OBJECT_NODE_COUNT)," ",Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)," ",Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED))
	print("MATRIX ",id," ",difficulty," ",("Night Shift" if night else "Cold Case")," ",code," PASS")
	change_scene_to_file("res://scenes/records_office.tscn")
	await wait_frames(5)
	return ""

func run():
	if not Array(OS.get_cmdline_user_args()).any(func(a):return a.begins_with("--data-dir=")):
		push_error("An isolated profile is required for test submissions.")
		quit(1)
		return
	change_scene_to_file("res://scenes/records_office.tscn")
	await wait_frames(4)
	for night in [false,true]:
		for id in ["prijem","hudba","zasobovani","provoz"]:
			for diff in 4:
				var issue=await check_route(id,diff,night)
				if issue!="":
					print("MATRIX FAIL ",id," ",diff," ",night," ",issue)
					quit(1)
					return
	print("MATRIX PASS 32")
	root.get_node("GameState").quit_game()
