extends Node
## CPU-only warm microbenchmark of the active 16-bone hand.
func _ready():
	await get_tree().process_frame
	var r=load("res://scripts/cases/field_hand_rig.gd").new()
	add_child(r);r.build()
	for repeat in 5:
		for tool in ["sample","tweezers","print","lift_tape"]:
			r.equip(tool)
			for i in 100:r.pose(1.,.4,i/60.,Vector2.ZERO,.73)
			var start=Time.get_ticks_usec()
			for i in 1000:
				r.jaw_pressure=.5+.5*sin(i*.043)
				r.pose(1.,r.jaw_pressure,i/60.,Vector2(.01,-.01),.73)
				r.skeleton.force_update_all_bone_transforms()
			print("CPU ",repeat," ",tool," ",(Time.get_ticks_usec()-start)*.001)
	get_node("/root/GameState").quit_game()
