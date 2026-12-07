class_name PauseMenu
extends CanvasLayer
## Pauza (Esc): pokračovat, nastavení, restart, hlavní menu, ukončit.

var _root: Control
var _main: VBoxContainer
var _settings: SettingsPanel
var is_open := false
## V samostatném případu: místo restartu „Uložit a odložit spis“, před odchodem uložit.
var case_mode := false
var before_leave: Callable


func _ready() -> void:
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.theme = UITheme.get_theme()
	_root.visible = false
	add_child(_root)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(dim)
	var hb := HBoxContainer.new()
	hb.position = Vector2(120, 180)
	hb.add_theme_constant_override("separation", 80)
	_root.add_child(hb)
	_main = VBoxContainer.new()
	_main.add_theme_constant_override("separation", 6)
	hb.add_child(_main)
	_main.add_child(UITheme.title_label(tr("pause.heading"), 72))
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 20
	_main.add_child(spacer)
	_main.add_child(UITheme.button(tr("pause.resume"), close))
	_main.add_child(UITheme.button(tr("pause.settings"), func() -> void: _settings.visible = not _settings.visible))
	if case_mode:
		_main.add_child(UITheme.button(tr("pause.shelve"), _leave.bind("res://scenes/main_menu.tscn")))
	else:
		_main.add_child(UITheme.button(tr("pause.restart"), func() -> void: GameState.change_scene("res://scenes/game.tscn")))
	_main.add_child(UITheme.button(tr("pause.menu"), _leave.bind("res://scenes/main_menu.tscn")))
	_main.add_child(UITheme.button(tr("pause.quit"), func() -> void:
		if before_leave.is_valid():
			before_leave.call()
		GameState.quit_game()))
	var t := UITheme.label("", 18, UITheme.TEXT_DIM)
	t.name = "Time"
	_main.add_child(t)
	var pc := PanelContainer.new()
	_settings = SettingsPanel.new()
	pc.add_child(_settings)
	hb.add_child(pc)
	_settings.visible = false
	_settings.visibility_changed.connect(func() -> void: pc.visible = _settings.visible)
	pc.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return
	if GameState.has_flag("escaped"):
		return
	get_viewport().set_input_as_handled()
	if is_open:
		close()
	else:
		open()


func _leave(scene: String) -> void:
	if before_leave.is_valid():
		before_leave.call()
	GameState.change_scene(scene)


func open() -> void:
	is_open = true
	_root.visible = true
	(_main.get_node("Time") as Label).text = tr("pause.time").format({"time": GameState.format_time(GameState.play_time)})
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	(_main.get_child(2) as Button).grab_focus()


func close() -> void:
	is_open = false
	_root.visible = false
	_settings.visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
