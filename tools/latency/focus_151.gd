extends Node
## A controlled scene uses the production player, evidence and collision masks.
var failures := 0

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("PASS " if ok else "FAIL ", label)
	if not ok: failures += 1

func run() -> void:
	await get_tree().process_frame
	var root := Node3D.new()
	get_tree().root.add_child(root)
	var actor = load("res://scripts/player/player.gd").new()
	root.add_child(actor)
	actor.set_physics_process(false)
	actor.controls_enabled = true
	var record = load("res://scripts/cases/case_evidence.gd").new()
	record.configure({"id":"test_sheet","kind":"doc","title":"Intake sheet"})
	root.add_child(record)
	actor.field_records.append(record)
	var eye: Vector3 = actor.ray.global_position
	for offset: Vector3 in [Vector3(.20,-.027,-2.36), Vector3(0,-.027,-3.1), Vector3(0,-.027,-1.7)]:
		record.global_position = eye + offset
		await get_tree().physics_frame
		await get_tree().physics_frame
		actor.ray.force_raycast_update()
		actor._update_focus()
		if offset.z < -3.0:
			check(actor._focus == null and actor._focus_prompt=="Move closer", "out of range gives no interaction")
		else:
			check(actor._focus==record and actor._focus_prompt.contains("Intake sheet"), "record identified at "+str(offset))
	record.collected = true
	actor._update_focus()
	check(actor._focus_prompt.contains("Review evidence"), "filed state")
	var obstruction := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(2,2,.12)
	obstruction.add_child(shape)
	root.add_child(obstruction)
	obstruction.global_position = eye + Vector3.FORWARD
	await get_tree().physics_frame
	await get_tree().physics_frame
	actor.ray.force_raycast_update()
	actor._update_focus()
	check(actor._focus==null and actor._focus_prompt=="", "opaque partition hides record")
	root.queue_free()
	await get_tree().process_frame
	get_node("/root/GameState").quit_game(failures)
