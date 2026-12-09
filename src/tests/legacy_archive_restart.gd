extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var G = load("res://scripts/cases/case_generator.gd")
	var F = load("res://scripts/cases/case_file.gd")
	var S = load("res://scripts/cases/case_session.gd")
	var c: Dictionary = G.from_code("S23-AAADL-A")
	if "--seed-old" in OS.get_cmdline_user_args():
		for i in 3:
			var f = F.new(c)
			f.run_id = "archive-restart-%d" % i
			f.notes["vyhled"] = "Vlastní česká poznámka %d." % i
			f.pins[c.persons[0].id] = [{"ev":"vyhled","reason":"Proč tady seděl?"}]
			if i != 0:
				for e: Dictionary in c.evidence:
					if e.kind not in ["terminal","phone"]: f.collect(e.id,e.room,8)
				f.draft.who = c.persons[1].id
				f.draft.support = ["vyhled"]
			if i == 2: f.save()
			elif not S.archive_put(f.to_dict(),"uzavřený",f.grade()):
				push_error("Could not write historical archive fixture")
				quit(2)
				return
		quit()
		return
	var Legacy = load("res://scripts/cases/legacy_text.gd")
	var menu = load("res://scripts/cases/case_menu.gd").new()
	root.add_child(menu)
	var rows: Array = S.archive()
	var run_save: Dictionary = F.load_save()
	var f = F.from_dict(run_save)
	var ok: bool = rows.size() == 2 and f.notes.vyhled == "Vlastní česká poznámka 2." and f.pins[c.persons[0].id][0].reason == "Proč tady seděl?"
	for row: Dictionary in rows:
		var before := JSON.stringify(row)
		menu._show_result(row)
		var screen: Node = menu.get_child(-1)
		var view: Dictionary = Legacy.result(row.result,c)
		var blank: bool = row.run_id == "archive-restart-0"
		ok = ok and row.notes == ["Vlastní česká poznámka %d." % (0 if blank else 1)]
		ok = ok and view.dims[0].answer == ("" if blank else c.persons[1].id)
		ok = ok and view.dims[0].answer_text == ("—" if blank else c.persons[1].name)
		ok = ok and view.support.size() == (0 if blank else 1)
		ok = ok and view.report != row.result.report and view.story != row.result.story
		for d: Dictionary in view.dims:
			for record: Dictionary in d.decisive:
				ok = ok and record.status in ["missed","found","cited"]
				ok = ok and not record.excerpt.contains("svědka")
		ok = ok and before == JSON.stringify(row)
		menu.remove_child(screen)
		screen.queue_free()
	await process_frame
	await process_frame
	print("RESTART HISTORICAL ARCHIVE ", "PASS" if ok else "FAIL", " attempts ", rows.size())
	quit(0 if ok else 1)
