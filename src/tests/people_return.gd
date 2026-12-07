extends Node

const F := preload("res://scripts/cases/case_file.gd")
const NG := preload("res://scripts/cases/nc_generator.gd")
const Journal := preload("res://scripts/cases/case_journal.gd")

func press(root: Node, label: String) -> bool:
	for b: Button in root.find_children("*","Button",true,false):
		if b.is_visible_in_tree() and b.text == label:
			b.pressed.emit()
			return true
	return false

func _ready() -> void:
	var f = F.new(NG.from_code("N242-AAAA4-A"))
	var desk := Journal.new()
	desk.setup(f)
	add_child(desk)
	for e: Dictionary in f.c.evidence:
		if e.kind not in ["terminal","phone"]: f.collect(e.id,e.room,1.0)
	var ok := true
	for large in [false,true]:
		GameState.text_large = large
		desk._tab = "podezreli"
		desk.open_desk("journal")
		for i in 4: await get_tree().process_frame
		var names: Array = f.c.persons
		var pid: String = names[-1].id
		var sc: ScrollContainer = desk._people_scroll
		for p: Dictionary in names:
			ok = ok and (desk._people_controls[p.id] as Button).is_visible_in_tree()
		(desk._people_controls[pid] as Button).pressed.emit()
		f.pin(pid,"soupis","Poznámka k příloze.")
		f.notes.soupis = "Poznámka bez překladu."
		for i in 4: await get_tree().process_frame
		sc.scroll_vertical = 160
		await get_tree().process_frame
		var saved := sc.scroll_vertical
		ok = ok and saved > 0 and press(desk._right,tr("journal.original"))
		for i in 4: await get_tree().process_frame
		ok = ok and desk._tab == "dukazy" and desk._sel == "soupis" and not f.unread.has("soupis")
		ok = ok and press(desk._right,tr("journal.back_person") % f.person(pid).name)
		for i in 5: await get_tree().process_frame
		ok = ok and desk._person == pid and sc.scroll_vertical == saved
		ok = ok and f.notes.soupis == "Poznámka bez překladu." and f.pins[pid][0].reason == "Poznámka k příloze."
		print("PEOPLE RETURN large ",large," rows ",names.size()," scroll ",saved," returned ",sc.scroll_vertical)
		desk.close_desk()
	print("PEOPLE RETURN ", "PASS" if ok else "FAIL")
	if ok: GameState.quit_game()
	else: get_tree().quit(1)
