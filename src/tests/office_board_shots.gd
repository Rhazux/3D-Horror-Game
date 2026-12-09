extends Node
## Rendered office board: four difficulties, keyboard focus, Esc layering, Depart once.
## godot --path src --resolution 1600x900 res://tests/office_board_shots.tscn -- --out=/tmp/board [--large] [--data=/tmp/x]
var out := "/tmp/board"
var errors := PackedStringArray()

func _shot(name: String) -> void:
	for k in 6: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, name])
	print("shot ", name)

func _key(code: Key) -> void:
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = pressed
		Input.parse_input_event(e)
		await get_tree().process_frame
	await get_tree().process_frame

func _ready() -> void:
	var tag := ""
	GameState.text_large = false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a == "--large":
			GameState.text_large = true
			tag = "large_"
	DirAccess.make_dir_recursive_absolute(out)
	GameState.calibrated = true
	await get_tree().process_frame
	var office: Node = load("res://scenes/records_office.tscn").instantiate()
	get_tree().root.add_child(office)
	await get_tree().create_timer(1.5).timeout
	office.open_station("dispatch")
	await get_tree().create_timer(1.0).timeout
	var board = office.board
	for i in 4:
		board.pick_diff(i)
		if board.get_viewport().gui_get_focus_owner() != board.diff_buttons[i]: errors.append("focus did not follow selection %d" % i)
		await get_tree().create_timer(0.4).timeout
		await _shot("%sboard_d%d" % [tag, i])
	# keyboard: Up from Beginner card moves to the mode row; Down returns; Down again -> Investigator
	board.pick_diff(0)
	board.diff_buttons[0].grab_focus()
	await _key(KEY_DOWN)
	var f: Control = board.get_viewport().gui_get_focus_owner()
	if f != board.diff_buttons[1]: errors.append("Down did not move focus to Investigator")
	await _key(KEY_SPACE)
	if board.sel_diff != 1: errors.append("Space did not select the focused card (sel %d)" % board.sel_diff)
	if office.page != board: errors.append("Space closed the board")
	await _shot("%sboard_focus_keyboard" % tag)
	await _key(KEY_ESCAPE)
	if board.active_side != 0: errors.append("Esc did not step back to addresses")
	if office.page != board: errors.append("Esc closed the board from the order face")
	await get_tree().create_timer(0.6).timeout
	await _shot("%sboard_addresses" % tag)
	await _key(KEY_ESCAPE)
	if office.page == board: errors.append("Esc on addresses did not close the board")
	# office Esc menu on paper, settings one level below it
	office.open_station("menu")
	await get_tree().create_timer(0.3).timeout
	await _shot("%soffice_menu" % tag)
	office.switch_station("settings")
	await get_tree().create_timer(0.3).timeout
	await _shot("%soffice_settings" % tag)
	await _key(KEY_ESCAPE)
	if office.from_menu: errors.append("Esc in settings did not return to the office menu")
	await _shot("%soffice_menu_back" % tag)
	await _key(KEY_ESCAPE)
	# Depart once: a second press creates no second case
	office.open_station("dispatch")
	await get_tree().create_timer(0.5).timeout
	get_tree().current_scene = office
	board.depart.pressed.emit()
	var first = CaseSession.pending_case
	if not board.depart.disabled: errors.append("Depart stayed enabled after the first press")
	board.depart.pressed.emit()
	if not is_same(first, CaseSession.pending_case): errors.append("second Depart created another case")
	print("ERRORS: ", errors if not errors.is_empty() else "none")
	print("PASS" if errors.is_empty() else "FAIL")
	get_tree().quit(0 if errors.is_empty() else 1)
