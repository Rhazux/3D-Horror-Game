extends SceneTree

func _initialize() -> void:
	start.call_deferred()

func start() -> void:
	change_scene_to_file("res://scenes/records_office.tscn")
	root.add_child(preload("res://scripts/dev/verify_hospital_route.gd").new())
