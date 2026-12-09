extends Node
## Rendered screenshots of the v3 investigation UI from the real case scene.
## godot --path src res://tests/v3_ui_shots.tscn -- --out=/tmp/v3ui [--large]
## Evidence is collected without walking (technical assist); the pages are real.
const V3 := preload("res://scripts/cases/nc_gen_v3.gd")
var out := "/tmp/v3ui"
var errors := PackedStringArray()

func _shot(name: String) -> void:
	for k in 8:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, name])
	print("shot ", name)

func _visible_buttons_ok(root: Node) -> bool:
	var vp := get_viewport().get_visible_rect()
	for b in root.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and (b.text.begins_with("Use in profile filter") or b.text.begins_with("Compare with")):
			var r: Rect2 = b.get_global_rect()
			if not vp.encloses(r):
				errors.append("button off screen: " + b.text)
				return false
	return true

func _ready() -> void:
	var large := "--large" in OS.get_cmdline_user_args()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
	DirAccess.make_dir_recursive_absolute(out)
	GameState.calibrated = true
	GameState.text_large = large
	GameState.gi = false
	GameState.reflections = false
	var tag := "large720_" if large else ""
	await get_tree().process_frame
	for diff in 4:
		var map: int = [0, 2, 3, 1][diff]
		var c: Dictionary = V3.generate_new(map, diff, 7700 + diff * 31)
		CaseSession.pending_case = c
		var game: Node = load("res://scenes/case_game.tscn").instantiate()
		get_tree().root.add_child(game)
		while not game._ready_done:
			await get_tree().create_timer(0.3).timeout
		await get_tree().create_timer(2.0).timeout
		if game._intro.visible:
			await _shot("%sd%d_01_intro_desks" % [tag, diff])
			game._intro.hide()
		var f = game.file
		for e: Dictionary in c.evidence:
			f.collect(e.id, e.room, 0.0)
		f.unread.clear()
		var traces := []
		for e: Dictionary in c.evidence:
			if e.get("trait", "") != "" and not e.get("ambient", false):
				traces.append(e.id)
		# first two characteristics recognised and used; the third still open
		for i in traces.size():
			if i < 2:
				f.recognise(traces[i])
				f.set_in_filter(traces[i], true)
		game._open("journal", "")
		var desk = game.desk
		desk.mode = "journal"
		desk._tab = "podezreli"
		desk._person = c.truth.person if diff == 0 else c.persons[0].id
		desk._redraw()
		await _shot("%sd%d_02_people" % [tag, diff])
		# a not-involved person and their Why?
		if not c.not_involved.is_empty():
			desk._person = c.not_involved[0]
			desk._redraw()
			await _shot("%sd%d_03_not_involved" % [tag, diff])
		desk._tab = "dukazy"
		desk._sel = traces[2]
		desk._opened = true
		desk._redraw()
		if not _visible_buttons_ok(desk): pass
		await _shot("%sd%d_04_trace_to_compare" % [tag, diff])
		if diff == 0:
			desk._tab = "help"
			desk._redraw()
			await _shot("%sd%d_05_field_guide" % [tag, diff])
			desk._tab = "vyslech"
			desk._person = c.alt
			desk._redraw()
			await _shot("%sd%d_06_statements" % [tag, diff])
		game.queue_free()
		await get_tree().create_timer(0.5).timeout
	print("V3 UI SHOTS: ", "PASS" if errors.is_empty() else "FAIL " + str(errors))
	get_tree().quit()
