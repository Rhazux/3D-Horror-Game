extends SceneTree
## godot --headless --path src --script res://tests/investigation_case_test.gd

const CaseModel := preload("res://scripts/investigation/investigation_case.gd")
var failures := 0
var changes := 0

func _expect(condition: bool, description: String) -> void:
	if not condition:
		printerr("FAIL: ", description)
		failures += 1

func _initialize() -> void:
	var dossier := CaseModel.new()
	dossier.changed.connect(func(): changes += 1)
	_expect(not dossier.accuse("havel").ok, "A guess cannot resolve an unopened case")
	_expect(not dossier.compare("blood_room", "novak").ok, "The physical sample must exist")
	_expect(not dossier.collect("report_room").ok, "A lab report cannot be collected in the level")
	for id in ["ledger", "statement", "recording", "blood_archive", "carbon", "blood_room", "transfer"]:
		_expect(dossier.collect(id).ok, "Collect physical object " + id)
	_expect(dossier.collect("transfer").ok and changes == 7, "Second pickup leaves progress unchanged")
	_expect(not dossier.compare("blood_archive", "kral").ok, "Partial profile matches are rejected")
	_expect(not dossier.found.has("report_archive"), "Mismatches produce no report")
	_expect(dossier.compare("blood_archive", "havel").ok, "Match B to Havel")
	_expect(dossier.compare("blood_room", "novak").ok, "Match A to Novák")
	_expect(dossier.compare("blood_room", "novak").ok and changes == 9, "Repeat comparison is idempotent")
	_expect(not dossier.connect_evidence("room", "blood_room", "recording").ok, "An unidentified sample cannot stand in for its report")
	_expect(not dossier.connect_evidence("room", "recording", "recording").ok, "An exhibit cannot corroborate itself")
	for id in dossier.LINK_PAIRS:
		var pair: Array = dossier.LINK_PAIRS[id]
		_expect(dossier.connect_evidence(id, pair[1], pair[0]).ok, "Order-independent deduction " + id)
		_expect(dossier.connect_evidence(id, pair[0], pair[1]).ok, "Repeat proof " + id)
	_expect(changes == 13, "Each of four deductions changes state exactly once")
	_expect(not dossier.accuse("mala").ok and not dossier.accuse("kral").ok, "Alibis protect innocent suspects")
	_expect(not dossier.accuse("novak").ok, "The victim cannot be accused")
	_expect(not dossier.solved, "A rejected verdict keeps the case open")
	_expect(dossier.accuse("havel").ok and dossier.solved and changes == 14, "A supported verdict resolves the case")
	await process_frame
	var clock = root.get_node("GameState")
	clock.reset_run()
	clock.timing = true
	clock._process(1.0)
	paused = true
	clock._process(4.0)
	_expect(is_equal_approx(clock.play_time, 1.0), "Pausing for settings or confirming an exit does not advance the clock")
	clock.reading_case = true
	clock._process(2.0)
	_expect(is_equal_approx(clock.play_time, 3.0), "Notebook and laboratory time count with the world paused")
	clock.reset_run()
	_expect(not clock.reading_case and is_zero_approx(clock.play_time), "A new run starts with a clean timer")
	paused = false
	if failures == 0:
		print("ROOM 104 CASE: PASS")
	quit(1 if failures else 0)
