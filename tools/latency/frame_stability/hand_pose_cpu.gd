extends Node
## Measure the real skinned rig's CPU pose function independently of drawing.
func _ready():
	run.call_deferred()

func run():
	var out=""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.substr(6)
	var root=load("res://scripts/cases/field_hand_rig.gd").new()
	add_child(root)
	root.build()
	var fp=FileAccess.open(out.path_join("pose.csv"),FileAccess.WRITE)
	fp.store_line("tool,sample,eight_poses_us")
	for kind in ["sample","print","tweezers","lift_tape","torch","camera","folio","cassette","key","handset","photo"]:
		root.equip(kind)
		for warm in 50:root.pose(1.,.1,warm*.01,Vector2(.001,.001),.75)
		for run_id in 120:
			var start=Time.get_ticks_usec()
			for k in 8:
				var clock=(8*run_id+k)/120.
				root.pose(.75+.25*cos(clock),.5+.5*sin(clock*2.),clock,Vector2(.005*sin(clock),.002*cos(clock)),.75)
			fp.store_line("%s,%d,%d"%[kind,run_id,Time.get_ticks_usec()-start])
		await get_tree().process_frame
	fp.close()
	root.queue_free()
	await get_tree().process_frame
	get_node("/root/GameState").quit_game()
