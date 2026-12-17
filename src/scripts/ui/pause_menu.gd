class_name PauseMenu
extends CanvasLayer
## Esc menu in the field: Resume, Settings, Save & Return to Office, Credits, Quit to Desktop.
## There is no title menu any more: the records office is the only hub.

var _root: Control
var _main: VBoxContainer
var is_open := false
## V samostatném případu: místo restartu „Uložit a odložit spis“, před odchodem uložit.
var case_mode := false
var before_leave: Callable
var departure: Callable
var _leaving := false
var _error_label: Label
var _side_box: PanelContainer


func _ready() -> void:
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.theme = UITheme.paper_theme()
	_root.visible = false
	add_child(_root)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 28)
	center.add_child(hb)
	var folder := PanelContainer.new()
	folder.custom_minimum_size.x = 470
	folder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(folder)
	_main = VBoxContainer.new()
	_main.add_theme_constant_override("separation", 6)
	folder.add_child(_main)
	var unit := UITheme.label("COLD CASE UNIT  ·  FIELD FILE", 17)
	unit.theme_type_variation = "KeyLabel"
	_main.add_child(unit)
	_main.add_child(UITheme.title_label(tr("pause.heading"), 66))
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 20
	_main.add_child(spacer)
	var resume := UITheme.button(tr("pause.resume"), close)
	resume.name = "Resume"
	_main.add_child(resume)
	_main.add_child(UITheme.button(tr("pause.settings"), func() -> void: _side(SettingsPanel.new())))
	if case_mode:
		# Save & Return to Office: saves the case without grading it. Leaving only if the save succeeded.
		_main.add_child(UITheme.button("Save & Return to Office", _leave.bind("res://scenes/records_office.tscn")))
	_main.add_child(UITheme.button(tr("menu.credits"), func() -> void: _side(CreditsPanel.new())))
	_main.add_child(UITheme.button("Quit to Desktop", _leave.bind("")))
	_error_label = UITheme.label("", 18)
	_error_label.theme_type_variation = "ErrorLabel"
	_error_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_error_label.custom_minimum_size.x = 380
	_main.add_child(_error_label)
	var t := UITheme.label("", 18, UITheme.TEXT_DIM)
	t.name = "Time"
	_main.add_child(t)
	_side_box = PanelContainer.new()
	_side_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(_side_box)
	_side_box.visible = false


func _side(panel: Control) -> void:
	var same: bool = _side_box.get_child_count() > 0 and _side_box.get_child(0).get_script() == panel.get_script()
	for child in _side_box.get_children():
		child.queue_free()
	if same and _side_box.visible:
		_side_box.visible = false
		panel.free()
		return
	_side_box.add_child(panel)
	_side_box.visible = true


func _error() -> void:
	_error_label.text = "The case could not be saved. You are still in the building; try again or check the disk."


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return
	if GameState.has_flag("escaped"):
		return
	get_viewport().set_input_as_handled()
	if is_open:
		if _side_box.visible:
			_side_box.visible = false   # Esc closes the nearest layer first
		else:
			close()
	else:
		open()


func _leave(scene: String) -> void:
	if _leaving:
		return
	if departure.is_valid():
		departure.call(scene)
		return
	_leaving = true
	if before_leave.is_valid() and (await before_leave.call()) == false:
		_leaving = false
		_error()
		return
	if scene.is_empty():
		GameState.quit_game()
	else:
		GameState.change_scene(scene)


func open() -> void:
	is_open = true
	_root.visible = true
	(_main.get_node("Time") as Label).text = tr("pause.time").format({"time": GameState.format_time(GameState.play_time)})
	get_tree().paused = true
	GameState.free_cursor()
	(_main.get_node("Resume") as Button).grab_focus()


func close() -> void:
	is_open = false
	_root.visible = false
	_side_box.visible = false
	if _error_label: _error_label.text = ""
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED   # the field resumes; desks free the cursor again
