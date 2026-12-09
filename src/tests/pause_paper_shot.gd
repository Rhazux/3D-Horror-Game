extends Node
## Esc menu in the field on paper; Settings side panel. -- --out=DIR [--large]
const V3 := preload("res://scripts/cases/nc_gen_v3.gd")
var out := "/tmp/pause"

func _shot(name: String) -> void:
	for k in 6: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, name])
	print("shot ", name)

func _ready() -> void:
	var tag := ""
	GameState.text_large = false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a == "--large":
			GameState.text_large = true
			tag = "large_"
	DirAccess.make_dir_recursive_absolute(out)
	GameState.calibrated = true
	await get_tree().process_frame
	CaseSession.pending_case = V3.generate_new(0, 1, 4242)
	var game: Node = load("res://scenes/case_game.tscn").instantiate()
	get_tree().root.add_child(game)
	while not game._ready_done: await get_tree().create_timer(0.3).timeout
	await get_tree().create_timer(1.0).timeout
	if game._intro.visible: game._intro.hide()
	game.pause.open()
	await _shot("%spause_menu" % tag)
	game.pause._side(SettingsPanel.new())
	await _shot("%spause_settings" % tag)
	game._open("journal", "")
	game.pause.close()
	print("PASS")
	get_tree().quit()
