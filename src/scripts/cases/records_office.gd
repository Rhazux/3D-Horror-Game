extends Node3D
const Office = preload("res://scripts/cases/records_office_world.gd")
const File = preload("res://scripts/cases/case_file.gd")
var world := Office.new()
var player := Player.new()
var hud := CanvasLayer.new()
var hint := Label.new()
var page: Control
var camera := Camera3D.new()
var focus_text := ""

func _ready() -> void:
	get_tree().paused = false
	for option in OS.get_cmdline_user_args():
		if option == "--story-benchmark" or option.begins_with("--case-code="):
			var scene := "game" if option == "--story-benchmark" else "case_game"
			GameState.change_scene.call_deferred("res://scenes/%s.tscn" % scene)
			return
	var args := OS.get_cmdline_user_args()
	if ("--verify-hospital" in args or "--verify-address" in args) and not DataDir.is_default():
		var replay := load("res://scripts/dev/verify_address_route.gd" if "--verify-address" in args else "res://scripts/dev/verify_hospital_route.gd") as GDScript
		if replay and replay.can_instantiate():
			get_tree().root.add_child.call_deferred(replay.new())
		else:
			push_error("Route verification driver could not start")
			get_tree().quit(1)
			return
	CaseMenu.warm_board_art()
	Career.reconcile()
	add_child(world)
	world.office(CaseSession.archive())
	world.station_selected.connect(open_station)
	player.position = Vector3(0,.05,2.7)
	add_child(player)
	player.flashlight_on = false
	player.focus_changed.connect(update_hint)
	add_child(camera)
	player.cam.make_current()
	add_child(hud)
	hud.add_child(hint)
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_top = -100
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.add_theme_constant_override("outline_size",5)
	hint.add_theme_font_size_override("font_size",22)
	update_hint("")
	GameState.set_fade(0)
	if CaseMenu.open_new_on_menu:
		CaseMenu.open_new_on_menu = false
		open_station.call_deferred("board")

func update_hint(label: String) -> void:
	focus_text = label
	if label != "":
		hint.text = key_for("interact") + "   " + label
	else:
		hint.text = tr("office.hint").format({"board":key_for("planning_board"),"book":key_for("journal")})
		if File.has_save():
			hint.text += "   ·   " + tr("menu.continue")

func key_for(action: String) -> String:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			return event.as_text_physical_keycode() if event.physical_keycode != 0 else event.as_text_keycode()
	return action

func _unhandled_input(event: InputEvent) -> void:
	if not player.is_inside_tree() or (event is InputEventKey and event.echo):
		return
	var focus := get_viewport().gui_get_focus_owner()
	if focus is LineEdit or focus is TextEdit:
		return
	if event.is_action_pressed("planning_board"):
		if is_instance_valid(page): close_page()
		else: open_station("board")
	elif event.is_action_pressed("journal"):
		if is_instance_valid(page): close_page()
		else: open_station("practice")
	elif event.is_action_pressed("ui_cancel"):
		if is_instance_valid(page): close_page()
		else: open_station("menu")
	else:
		return
	get_viewport().set_input_as_handled()

func enable_desk() -> void:
	player.set_controls(false)
	player.look_enabled = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hint.hide()

func close_page() -> void:
	if is_instance_valid(page):
		page.hide()
		page.queue_free()
	page = null
	player.set_controls(true)
	player.look_enabled = true
	player.cam.make_current()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	hint.show()
	update_hint("")

func open_station(id: String) -> void:
	if is_instance_valid(page):
		return
	enable_desk()
	if id in ["board","archive","folder","kit"]:
		var menu := CaseMenu.new()
		page = menu
		hud.add_child(menu)
		menu.closed.connect(func():
			page = null
			close_page())
		if id == "board":
			camera.global_transform = world.board_camera
			camera.make_current()
			menu.show_maps()
		elif id=="kit":
			menu.show_kit()
		else:
			menu.show_archive()
		return
	var panel := PanelContainer.new()
	page = panel
	hud.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	var backing:=StyleBoxFlat.new()
	backing.bg_color=Color("#282a28")
	backing.border_color=Color("#837867")
	backing.set_border_width_all(2)
	backing.set_content_margin_all(18)
	panel.add_theme_stylebox_override("panel",backing)
	var column := VBoxContainer.new()
	column.custom_minimum_size.x = 530
	column.add_theme_constant_override("separation",10)
	panel.add_child(column)
	if id == "settings":
		column.add_child(SettingsPanel.new())
	elif id == "practice":
		column.add_child(UITheme.title_label(tr("office.manual"),36))
		var instructions := Label.new()
		# Wrap at the reading column width before measuring and centring the panel.
		instructions.custom_minimum_size.x = column.custom_minimum_size.x
		instructions.size.x = column.custom_minimum_size.x
		instructions.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		instructions.text = tr("office.manual.body")
		column.add_child(instructions)
	else:
		column.add_child(UITheme.title_label(tr("office.title"),36))
		if File.has_save():
			column.add_child(UITheme.button(tr("menu.continue"),func():
				CaseSession.pending_save = File.load_save()
				GameState.change_scene("res://scenes/case_game.tscn")))
		column.add_child(UITheme.button(tr("menu.archive"),switch_station.bind("archive")))
		column.add_child(UITheme.button(tr("menu.settings"),switch_station.bind("settings")))
		column.add_child(UITheme.button(tr("menu.quit"),GameState.quit_game))
	column.add_child(UITheme.button(tr("select.back"),close_page))
	panel.reset_size()
	panel.position = (get_viewport().get_visible_rect().size - panel.size)*.5

func switch_station(id: String) -> void:
	close_page()
	open_station(id)
