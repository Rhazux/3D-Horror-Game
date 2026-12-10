extends Node
## Does switching steady fittings to static GI baking change the picture?
## Renders the same pose with dynamic and with static baking and saves both.
## godot --path . -- --bake-check=/tmp/out
var out := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--bake-check="): out = a.substr(13)
	if out == "":
		return
	_run.call_deferred()

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join(name))

func _steady(game: Node) -> Array:
	var res := []
	for key: String in game.dread._rooms:
		for d: Dictionary in game.dread._rooms[key]:
			if d.get("state") == "work":
				var n: Node = d.node
				res.append((n as CeilingLight)._light if d.tube else n)
	return res

func _run() -> void:
	var nc: Dictionary = preload("res://scripts/cases/nc_generator.gd").from_code("N113-AAA8T-A")
	CaseSession.pending_case = nc
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	var game: Node
	while true:
		await get_tree().process_frame
		game = get_tree().current_scene
		if game and game.get("_ready_done"): break
	for i in 600:
		if game._intro.visible and not game._intro.get("_locked"): break
		await get_tree().process_frame
	await get_tree().create_timer(1.0).timeout
	if game._intro.visible: game._intro._take()
	game.dread.set_process(false)
	game.dread.storm.set_process(false)
	var lights := _steady(game)
	print("BAKE steady lights: ", lights.size())
	for f in 240: await get_tree().process_frame
	await _shot("bake_dynamic.png")
	for l: Light3D in lights: l.light_bake_mode = Light3D.BAKE_STATIC
	for f in 240: await get_tree().process_frame
	await _shot("bake_static.png")
	for l: Light3D in lights: l.light_bake_mode = Light3D.BAKE_DYNAMIC
	for f in 240: await get_tree().process_frame
	await _shot("bake_dynamic2.png")
	print("BAKE done")
	get_tree().quit()
