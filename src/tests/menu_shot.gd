extends Node
## Pořídí screenshot hlavního menu (pro dokumentaci).
func _ready() -> void:
	GameState.calibrated = true
	var m: Node = load("res://scenes/main_menu.tscn").instantiate()
	get_tree().root.add_child.call_deferred(m)
	await get_tree().create_timer(12.0).timeout
	await RenderingServer.frame_post_draw
	var out := "/tmp/shots/00_menu.png"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
	get_viewport().get_texture().get_image().save_png(out)
	get_tree().quit()
