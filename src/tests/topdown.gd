extends Node
## Pohled shora na celou mapu (bez stropů, všechna světla zapnutá) – pro kontrolu rozvržení.

func _ready() -> void:
	var level := HospitalLevel.new()
	add_child(level)
	await level.build()
	for n in get_tree().get_nodes_in_group("ceiling"):
		(n as Node3D).visible = false
	for l in level.lights.values():
		(l as CeilingLight).power_on(0.0)
	level.env.volumetric_fog_enabled = false
	level.env.ambient_light_energy = 1.5
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 46.0
	add_child(cam)
	cam.position = Vector3(15.5, 40.0, -4.0)
	cam.rotation_degrees = Vector3(-90, 0, 0)
	cam.current = true
	await get_tree().create_timer(3.0).timeout
	await RenderingServer.frame_post_draw
	var out := "/tmp/shots/topdown.png"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
	get_viewport().get_texture().get_image().save_png(out)
	get_tree().quit()
