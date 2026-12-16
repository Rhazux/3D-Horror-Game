count+=1
	if count==2350:
		# QA camera only. Never used for a timing run or for a player-view capture.
		var cam := Camera3D.new()
		cam.fov = 69.0
		cam.cull_mask = actor.cam.cull_mask
		game.add_child(cam)
		cam.global_position = Vector3(11.25, 1.15, -6.79)
		cam.look_at(Vector3(11.91, .21, -5.72), Vector3.UP)
		cam.make_current()
		# Diagnostic side light. The actual room is unlit at this point.
		var worklight := SpotLight3D.new()
		cam.add_child(worklight)
		worklight.position = Vector3(-.26,.11,0)
		worklight.spot_range = 4.0
		worklight.spot_angle = 47.0
		worklight.light_energy = 3.2
		worklight.light_size = .035
		worklight.shadow_enabled = true
