extends Node

var errors := 0

func _ready() -> void:
	run.call_deferred()

func check(ok: bool, message: String) -> void:
	if not ok:
		errors += 1
		print("FAIL ", message)

func run() -> void:
	var gs = get_node("/root/GameState")
	gs.field_hints = true
	var generator = load("res://scripts/cases/nc_generator.gd")
	var book = load("res://scripts/cases/case_journal.gd").new()
	var file = load("res://scripts/cases/case_file.gd").new(generator.from_code("N313-AAAD6-A"))
	book.setup(file)
	add_child(book)
	var source: Dictionary = file.ev("scene_photos")
	check(book._location_slip(source).is_empty(), "unfound source")
	file.collect(source.id, source.room, 0.0)
	check(book._location_slip(source).is_empty(), "unread source")
	file.mark_read(source.id)
	var lines: PackedStringArray = book._location_slip(source)
	var text := "\n".join(lines)
	print("FILE SLIP\n", text)
	check(lines.size()==2 and "Weighbill" in text and "Tool store" in text, "actual room for the original two photographed items")
	check(not "William" in text and not "Clipped" in text, "identity and comparison stay hidden")
	book.open_desk("journal",source.id)
	var tab: Button
	for control in book.find_children("*","Button",true,false):
		if control.text=="Check current filing locations":
			tab=control
			break
	check(tab!=null, "visible button on the source")
	if tab:
		var slip = tab.get_parent().get_child(tab.get_index()+1)
		check(not slip.visible, "collapsed initially")
		tab.button_pressed=true
		check(slip.visible and "Tool store" in slip.text, "optional reveal works")
		tab.button_pressed=false
		check(not slip.visible, "can fold it away")
	gs.field_hints=false
	check(book._location_slip(source).is_empty(), "hints off")
	gs.field_hints=true
	var other = load("res://scripts/cases/case_file.gd").new(generator.from_code("N323-AAG6W-A"))
	book.f=other
	source=other.ev("scene_photos")
	other.collect(source.id, source.room,0.0)
	other.mark_read(source.id)
	check(book._location_slip(source).is_empty(), "higher difficulty")
	print("FILING CHECK errors ",errors)
	gs.quit_game(1 if errors else 0)
