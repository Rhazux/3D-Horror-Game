extends SceneTree
# A legacy case redirects before the office attaches its gameplay nodes.
# Instantiating and discarding the office must release its entire subtree.

func _initialize() -> void:
	check_ownership.call_deferred()

func check_ownership() -> void:
	var office_scene := load("res://scenes/records_office.tscn") as PackedScene
	var before := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	var office := office_scene.instantiate()
	office.free()
	var after := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	print("Unowned office nodes after disposal: %d" % (after - before))
	quit(0 if after == before else 1)
