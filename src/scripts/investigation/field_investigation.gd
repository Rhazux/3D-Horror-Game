extends Node

const CaseFile := preload("res://scripts/investigation/investigation_case.gd")
const Desk := preload("res://scripts/investigation/investigation_desk.gd")
const Evidence := preload("res://scripts/investigation/evidence_spot.gd")
# Souřadnice hladin stolů a skutečných madel v nemocnici, v metrech.
const SPOTS := {
	"transfer": [Vector3(10.78, 1.091, 8.19), -3.0],
	"blood_room": [Vector3(-1.75, 0.74, -5.79), 180.0],
	"recording": [Vector3(9.65, 0.751, 3.36), 164.0],
	"carbon": [Vector3(11.72, 0.751, -25.36), -4.0],
	"blood_archive": [Vector3(15.061, 0.87, 7.0), 90.0],
	"statement": [Vector3(14.49, 1.351, 7.0), 87.0],
	"ledger": [Vector3(28.63, 0.906, 7.53), 81.0],
	"terminal": [Vector3(12.43, 0, -5.58), 180.0]
}

var file := CaseFile.new()
var desk := Desk.new()
var spots := {}
var investigator: Player
var _hud: HUD
var _exit_offer: ConfirmationDialog


func setup(level: HospitalLevel, player: Player, hud: HUD) -> void:
	investigator = player
	_hud = hud
	for id: String in SPOTS:
		var spot := Evidence.new()
		spot.configure(id, file)
		spot.position = SPOTS[id][0]
		spot.rotation_degrees.y = SPOTS[id][1]
		level.add_child(spot)
		spot.inspected.connect(_inspect)
		spots[id] = spot
	var canvas := CanvasLayer.new()
	canvas.layer = 28
	add_child(canvas)
	canvas.add_child(desk)
	desk.setup(file)
	desk.closed.connect(_resume)
	file.changed.connect(_case_changed)
	_exit_offer = ConfirmationDialog.new()
	_exit_offer.title = "Opustit oddělení?"
	_exit_offer.dialog_text = "Dveře mají proud. Pokud teď odejdeš, Novákův případ zůstane otevřený."
	_exit_offer.ok_button_text = "Odejít bez uzavření případu"
	_exit_offer.cancel_button_text = "Pokračovat v pátrání"
	_exit_offer.process_mode = Node.PROCESS_MODE_ALWAYS
	canvas.add_child(_exit_offer)
	_exit_offer.confirmed.connect(func() -> void:
		_resume()
		level.exit_door.open_doors())
	_exit_offer.canceled.connect(_resume)
	level.exit_door.before_open = _confirm_exit


func _can_read() -> bool:
	return GameState.timing and investigator.controls_enabled and not get_tree().paused and not GameState.has_flag("escaped")


func _inspect(id: String) -> void:
	if not _can_read():
		return
	if id == "terminal":
		if not GameState.has_flag("power_a"):
			GameState.show_message("Stanice běží jen v pohotovostním režimu. Zapni jistič v sesterně.", 4.5)
			return
		GameState.play_2d("keypad_beep", -15.0)
		_open(true)
		return
	if file.has_evidence(id):
		_open(false, id)
		return
	var result := file.collect(id)
	if id == "recording":
		GameState.play_3d("tape_start", spots[id].global_position, -6.0)
	elif not file.SAMPLES.has(id):
		GameState.play_2d("paper", -10.0)
	GameState.show_message(result.text, 5.0)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("journal") and _can_read():
		get_viewport().set_input_as_handled()
		_open(false)


func _open(at_terminal: bool, entry := "") -> void:
	investigator.set_controls(false)
	GameState.reading_case = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	desk.open_desk(at_terminal)
	if entry != "":
		desk.open_entry(entry)


func _resume() -> void:
	GameState.reading_case = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	investigator.set_controls(true)


func _confirm_exit() -> bool:
	if file.solved:
		return true
	investigator.set_controls(false)
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_exit_offer.popup_centered()
	_exit_offer.get_cancel_button().grab_focus()
	return false


func _case_changed() -> void:
	_hud.case_status(file.found.size() - file.matches.size(), file.solved)
	if file.solved and not GameState.has_flag("case_solved"):
		GameState.set_flag("case_solved")
		GameState.play_2d("nurse_bell", -16.0, 0.85)
