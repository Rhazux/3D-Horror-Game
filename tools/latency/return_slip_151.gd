extends Node
## After submission, an early key signature cannot overrule a later documented return.
func _ready() -> void:
	run.call_deferred()

func run() -> void:
	var c: Dictionary = load("res://scripts/cases/nc_generator.gd").from_code("N213-AAB2R-A")
	var answer := "person_01"
	var saved := {"found":11, "total":20, "evidence_counts":true, "support":["Key issue register"],
		"dims":[{"key":"who","answer":answer,"state":"Chybný závěr","possible_ids":[answer]}]}
	var before := saved.duplicate(true)
	var view = load("res://scripts/cases/result_text.gd").view(saved,c)
	var why: String = view.dims[0].why
	var proves: String = view.dims[0].proves
	print(proves," ",why)
	var ok := saved == before and proves.contains("rule that out") and why.contains("20:55") and why.contains("21:49")
	print("RETURN SLIP ", "PASS" if ok else "FAIL")
	get_node("/root/GameState").quit_game(0 if ok else 1)
