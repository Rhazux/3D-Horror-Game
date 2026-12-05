extends Node
## Rychlý start scény samostatného případu (bez grafiky).
const G := preload("res://scripts/cases/case_generator.gd")

func _ready() -> void:
	var lvl := 0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--level="):
			lvl = int(a.substr(8))
	var c := G.generate_new(lvl, 1234567, [])
	CaseSession.pending_case = c
	var scene: Node = load("res://scenes/case_game.tscn").instantiate()
	get_tree().root.add_child.call_deferred(scene)
	await get_tree().create_timer(6.0).timeout
	print("REPORT ", scene.report)
	print("LOG ", scene.level.build_log)
	print("EVIDENCE ", scene.level.evidence_nodes.size(), " ROOMS ", scene.level.room_rects.keys())
	get_tree().quit()
