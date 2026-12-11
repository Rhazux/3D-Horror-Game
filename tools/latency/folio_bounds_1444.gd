extends SceneTree
func _initialize():go.call_deferred()
func go():
	var r=load("res://scripts/cases/field_hand_rig.gd").new()
	root.add_child(r)
	r.build();r.inscription="Records of the recovered items";r.abstract="Test typed words and handwritten notes from an archive. ".repeat(9)
	r.equip("folio")
	for i in 4:await process_frame
	for label in r.tool_root.find_children("*","Label3D",true,false):
		var bounds:AABB=label.transform*label.get_aabb()
		print("INK ",label.name," ",bounds)
		assert(bounds.position.x>=-.064 and bounds.end.x<=.064 and bounds.position.y>=-.025 and bounds.end.y<=.133)
	quit()
