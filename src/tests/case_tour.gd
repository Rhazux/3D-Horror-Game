extends Node
## Snímky z vygenerované nemocnice: každá místnost ze dvou rohů + pohled ze spawnu.
## godot --path src res://tests/case_tour.tscn -- --out=/tmp/ct --level=1 --seed=99 [--dark]
const G := preload("res://scripts/cases/case_generator.gd")


func _ready() -> void:
	var out := "/tmp/case_tour"
	var lvl := 1
	var seed_v := 99
	var dark := false
	var code := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		elif a.begins_with("--level="): lvl = int(a.substr(8))
		elif a.begins_with("--seed="): seed_v = int(a.substr(7))
		elif a.begins_with("--code="): code = a.substr(7)
		elif a == "--dark": dark = true
	DirAccess.make_dir_recursive_absolute(out)
	var c := G.from_code(code) if code != "" else G.generate_new(lvl, seed_v, [])
	print("CASE ", c["code"], " ", c["family"], "/", c["variant"], " ", c["layout"])
	var level := CaseLevel.new()
	level.setup_case(c)
	add_child(level)
	await level.build()
	if not dark:
		for l in level.lights.values():
			(l as CeilingLight).power_on(0.0)
		level.env.ambient_light_energy = 0.9
	var cam := Camera3D.new()
	cam.fov = 72
	add_child(cam)
	cam.current = true
	var fl := SpotLight3D.new()
	fl.spot_range = 14.0
	fl.spot_angle = 38.0
	fl.light_energy = 2.5
	fl.shadow_enabled = true
	cam.add_child(fl)
	var shots := [["00_spawn", level.spawn.origin + Vector3(0, 1.6, 0), level.spawn_look]]
	if level.landmark_eye != Vector3.INF:
		shots.append(["00_landmark", level.landmark_eye, level.landmark_focus])
	var only_lm := "--landmark-only" in OS.get_cmdline_user_args()
	for r: String in ([] if only_lm else level.room_rects.keys()):
		var rect: Rect2 = level.room_rects[r]
		var ctr := Vector3(rect.get_center().x, 0.9, rect.get_center().y)
		shots.append([r + "_a", Vector3(rect.position.x + 0.5, 1.65, rect.position.y + 0.5), ctr])
		shots.append([r + "_b", Vector3(rect.end.x - 0.5, 1.65, rect.end.y - 0.5), ctr])
	for id: String in ([] if only_lm else level.evidence_nodes.keys()):
		var n: Node3D = level.evidence_nodes[id]
		var p := n.global_position
		shots.append(["ev_" + id, p + Vector3(0.0, 0.9, 0.0) + n.global_basis.z * 0.9, p + Vector3(0, 0.05, 0)])
	for s in shots:
		cam.position = s[1]
		cam.look_at(s[2])
		for k in 5:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, s[0]])
	print("DONE")
	get_tree().quit()
