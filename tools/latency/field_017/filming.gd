extends SceneTree
# Select reproducible seeds for an input-only demonstration of the introductory ward.
# Record scene positions for framing on a rehearsal build, never send them to playtesters.
func _initialize():
	run.call_deferred()

func run():
	var gen=load("res://scripts/cases/nc_gen_v4.gd")
	var session=load("res://scripts/cases/case_session.gd")
	var count:=0
	for i in range(2,202):
		seed(i)
		var c=gen.generate_new(0,0,randi()%33554432,{},[],true)
		if c.find_place!="X":continue
		session.pending_case=c
		change_scene_to_file("res://scenes/case_game.tscn")
		for tick in 1360:
			await process_frame
			if current_scene and current_scene.get("_ready_done"):break
		print("CAST ",i," ",c.code)
		for item in current_scene.level.evidence_nodes.values():
			if item.data.id in ["soupis","unit16_print","ohledani","unit16_sample"]:print(item.data.id," ",item.position)
		count+=1
		paused=false
		unload_current_scene()
		await process_frame
		if count>=9:break
	await create_timer(2.).timeout
	quit()
