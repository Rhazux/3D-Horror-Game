extends Node
## Vývojářský nástroj: prohlídka všech místností (2 pohledy z rohů každé místnosti, chodby).
## godot --path src res://tests/tour.tscn -- --out=/tmp/tour [--only=lobby,r104] [--dark]

var level: HospitalLevel
var cam: Camera3D


func _ready() -> void:
	var out := "/tmp/tour"
	var only := PackedStringArray()
	var dark := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
		elif a.begins_with("--only="):
			only = a.substr(7).split(",")
		elif a == "--dark":
			dark = true
	DirAccess.make_dir_recursive_absolute(out)
	level = HospitalLevel.new()
	add_child(level)
	await level.build()
	if not dark:
		for l in level.lights.values():
			(l as CeilingLight).power_on(0.0)
		level.env.ambient_light_energy = 1.1
	cam = Camera3D.new()
	cam.fov = 70
	add_child(cam)
	cam.current = true
	var fl := SpotLight3D.new()
	fl.spot_range = 14.0
	fl.spot_angle = 36.0
	fl.light_energy = 3.0
	fl.shadow_enabled = true
	cam.add_child(fl)
	var shots := []
	for id in HospitalLevel.ROOMS:
		if not only.is_empty() and not (id in only):
			continue
		var r: Array = HospitalLevel.ROOMS[id]
		var c := Vector3((r[0] + r[2]) * 0.5, 1.0, (r[1] + r[3]) * 0.5)
		var m := 0.45
		shots.append([id + "_a", Vector3(r[0] + m, 1.65, r[1] + m), c])
		shots.append([id + "_b", Vector3(r[2] - m, 1.65, r[3] - m), c])
		if (r[2] - r[0]) > 8.0 or (r[3] - r[1]) > 8.0:
			shots.append([id + "_c", Vector3(r[0] + m, 1.65, r[3] - m), c])
			shots.append([id + "_d", Vector3(r[2] - m, 1.65, r[1] + m), c])
	for s in shots:
		cam.position = s[1]
		cam.look_at(s[2])
		for k in 4:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, s[0]])
		print("TOUR ", s[0])
	get_tree().quit()
