extends Node
## Real mouse events (through the window, not button signals) must reach the J tabs.
const V3 := preload("res://scripts/cases/nc_gen_v3.gd")
var seen := 0

func _input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed: seen += 1

func _click(at: Vector2) -> void:
	for pressed in [true, false]:
		var m := InputEventMouseButton.new()
		m.button_index = MOUSE_BUTTON_LEFT
		m.pressed = pressed
		m.position = at
		m.global_position = at
		Input.parse_input_event(m)
		await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameState.calibrated = true
	await get_tree().process_frame
	CaseSession.pending_case = V3.generate_new(3, 0, 4242)
	var game: Node = load("res://scenes/case_game.tscn").instantiate()
	get_tree().root.add_child(game)
	while not game._ready_done: await get_tree().create_timer(0.3).timeout
	await get_tree().create_timer(1.0).timeout
	if game._intro.visible: game._intro.hide()
	game._open("journal", "")
	await get_tree().create_timer(1.0).timeout
	var desk = game.desk
	var target: Button = null
	for b in desk.find_children("*", "Button", true, false):
		if (b as Button).is_visible_in_tree() and (b as Button).text.begins_with("People"):
			target = b
	if target == null:
		print("FAIL no People tab"); get_tree().quit(1); return
	var p: Vector2 = target.get_global_rect().get_center()
	# window coordinates: the root viewport may be stretched
	var win_p: Vector2 = get_viewport().get_screen_transform() * p
	await _click(win_p)
	print("events seen by _input: ", seen, "  tab: ", desk._tab)
	print("PASS" if desk._tab == "podezreli" else "FAIL")
	get_tree().quit(0 if desk._tab == "podezreli" else 1)
