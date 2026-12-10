extends "res://tests/nc_playtest.gd"
## Recorded answers derived from English public evidence. The driver uses room geometry to approach a document.
## It never reads a truth tuple, hidden fact, generator solution or answer ID to select the report.

func _ready() -> void:
	walk = true
	for spec in [
		["S23-AAADL-A",["Lenka Hradská","Choir dressing room","20:40–20:45","misappropriation of the choir’s fees"],
		["Attendance and closure register","Clothing of those present","Witness statement","Witness’s seat","Continuous record 2","Medical examiner’s report","Victim’s final recording","Image from the time of the attack","Time verification record","Continuous record 1"]],
		["N222-AAAAB-A",["Zdeňka Nedvědová","telephone handset"],["Medical examiner’s report","Property recovery report","Key issue register","Key return slip","Out-of-hours key issue · porter’s notebook"]]]:
		var c: Dictionary = G.from_code(spec[0]) if spec[0].begins_with("S") else NG.from_code(spec[0])
		CaseFileScript.clear_save()
		await _start(c)
		game.leave_scene = false
		_nav.clear()
		for door: HingedDoor in game.level.doors.values():
			door.locked = false
			door.set_open(true,20.0,false)
		if game.file.is_new():
			while not game._intro.visible or game._intro._locked: await get_tree().process_frame
			await _press("interact")
		await get_tree().create_timer(1.0).timeout
		for title: String in spec[2]:
			var acquired := false
			for id: String in game.level.evidence_nodes:
				var record: Dictionary = game.file.display_ev(id)
				if record.title != title: continue
				var n: Node3D = game.level.evidence_nodes[id]
				var aim := n.global_position + Vector3.UP*(0.6 if record.kind=="seat" else 0.05)
				await _use(n,aim,title)
				await get_tree().create_timer(0.65).timeout
				acquired = game.file.has(id)
				if game._seated: await _press("interact")
				await _close_all()
				await get_tree().create_timer(0.8).timeout
				print("PUBLIC ",record.title," | ",record.front)
				break
			if not acquired: _fail("missing "+title)
		game._open("protocol")
		var desk = game.desk
		for answer: String in spec[1]:
			var chosen := false
			for dim in game.file.dims():
				for field in desk._crt_body.find_children("*","Button",true,false):
					if field.get_meta("question","")==dim:
						await _click_button(field)
						break
				for option in desk._crt_body.find_children("*","Button",true,false):
					if option.has_meta("answer") and option.text.nocasecmp_to(answer)==0:
						await _click_button(option)
						chosen=true
						break
				if chosen: break
			if not chosen: _fail("choice "+answer)
			await get_tree().process_frame
		await _click(desk,"Attach evidence")
		for title: String in spec[2]:
			if not await _click(desk,"Attach   /   "+title): _fail("attachment "+title)
		await _close_all()
		await get_tree().create_timer(0.4).timeout
		if not await _open_exit(): continue
		if not await _click(game._exit_dialog,"Submit Report and Leave"): _fail("exit selection")
		await get_tree().create_timer(0.55,true,false,true).timeout
		await _click(game._exit_dialog,"Submit Report")
		await get_tree().create_timer(0.45).timeout
		var result: Dictionary = game.file.result
		if not result.get("solved",false): _fail("report "+spec[0]+" "+str(result.get("ok",-1)))
		print("ENGLISH REPORT ",spec[0]," ",result.get("ok",0),"/",spec[1].size())
	print("PUBLIC-ONLY ANSWERS ", "PASS" if fails.is_empty() else str(fails))
	get_tree().quit(0 if fails.is_empty() else 1)
