extends Node3D
## Ukázka modelů (duch + nové rekvizity) pro kontrolu a dokumentaci.

func _ready() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.05, 0.05, 0.06)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.4, 0.42, 0.45)
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 30, 0)
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	add_child(sun)
	Geo.box(self, Vector3(40, 0.1, 40), Vector3(0, -0.05, 0), Mats.floor_tiles())
	var mode := "ghost"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mode="):
			mode = a.substr(7)
	var cam := Camera3D.new()
	add_child(cam)
	cam.current = true
	if mode == "face":
		var g := Ghost.new()
		add_child(g)
		g.appear(Vector3(0, 0, 0), null)
		g._arm_goal = 0.6
		var spot := SpotLight3D.new()
		spot.light_energy = 4.0
		spot.spot_angle = 30
		add_child(spot)
		spot.position = Vector3(0.25, 1.5, 1.2)
		spot.look_at(Vector3(0, 1.55, 0))
		cam.position = Vector3(0.0, 1.55, 1.0)
		cam.look_at(Vector3(0, 1.45, 0))
		env.ambient_light_energy = 0.15
	elif mode == "ghost":
		var g := Ghost.new()
		add_child(g)
		g.appear(Vector3(0, 0, 0), null)
		g.rotation.y = deg_to_rad(20)
		var g2 := Ghost.new()
		add_child(g2)
		g2.appear(Vector3(1.2, 0, -0.8), null)
		g2.rotation.y = deg_to_rad(-30)
		g2._arm_goal = 1.0
		cam.position = Vector3(0.6, 1.4, 3.0)
		cam.look_at(Vector3(0.5, 1.1, 0))
	else:
		var names := ["generator", "or_table", "anesthesia_machine", "morgue_fridge", "autopsy_table", "sofa", "vending_machine", "records_shelf", "filing_cabinet", "janitor_shelf", "mop_bucket", "kitchen_counter", "fridge", "rubble"]
		for i in names.size():
			Props.spawn(self, names[i], Vector3((i % 5) * 3.2 - 6.4, 0, -(i / 5) * 3.5), 20, false)
		Props.spawn(self, "body_covered_upper", Vector3(3.2 * 1 - 6.4, 0.93, -3.5), 20, false, {}, Vector3(60, 0, 0))
		Props.spawn(self, "body_covered_lower", Vector3(3.2 * 1 - 6.4, 0.93, -3.5), 20, false)
		var sl := Props.spawn(self, "surgical_lamp", Vector3(-3.2, 3.0, 0), 0, false)
		cam.position = Vector3(0, 6.5, 8.5)
		cam.look_at(Vector3(0, 0.5, -3))
	await get_tree().create_timer(2.0).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/shots/show_%s.png" % mode)
	get_tree().quit()
