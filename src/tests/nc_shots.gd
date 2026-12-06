extends Node
## Snímky výsledné hry pro předání: odběr stopy ve světě (otisk a krev) a smíšený výsledek u dveří
## (správně určený majitel otisku, přeceněný kontakt, nepřiložené vrácení klíče).
## xvfb-run godot --path src --resolution 1600x900 res://tests/nc_shots.tscn -- --shots=/tmp/final

const NG := preload("res://scripts/cases/nc_generator.gd")

var shots := "/tmp/final"
var game: Node


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="): shots = a.substr(8)
	DirAccess.make_dir_recursive_absolute(shots)
	GameState.calibrated = true
	CaseSession.archive_path = "user://test_shots_archive.json"
	Career.path = "user://test_shots_profile.json"
	for p: String in [CaseSession.archive_path, Career.path, Career.path + ".bak"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	# 1) otisk na pouzdře ve světě + smíšený výsledek
	await _start("N222-AAAAB-A")
	await _look_at("pouzdro")
	await _shot("03_odber_otisku_ve_svete")
	var f = game.file
	var c: Dictionary = f.c
	var P: String = c["theory_person"]
	for e: Dictionary in c["evidence"]:
		if not e["kind"] in ["terminal", "phone", "intro"]:
			f.collect(e["id"], e["room"], 0.0)
	f.processed["pouzdro"] = true
	for pid: String in f.references("otisk"):
		f.lab_compare_ref("pouzdro", pid)
	game.desk.open_desk("journal", "pouzdro")
	await _w(0.5)
	await _shot("05_novy_dukaz_v_deniku_otisk")
	game.desk.close_desk()
	f.set_draft("who", P)
	f.set_draft("item", c["truth"]["item"])
	for id: String in ["pouzdro", "karty_otisk1", "karty_otisk2", "vydejka_klic", "ohledani", "predmet"]:
		if f.has(id) and not id in f.draft["support"]:
			f.toggle_support(id)
	game.request_exit()
	await _w(0.5)
	game._exit_dialog._set_confirm(true)
	game._exit_dialog._choose("submit")
	await _w(0.8)
	await _shot("08_vysledek_smiseny_SPOILER")
	var sc: ScrollContainer = game._result._scroll
	sc.scroll_vertical = 420
	await _w(0.3)
	await _shot("09_vysledek_vysvetleni_omylu_SPOILER")
	game.queue_free()
	await _w(0.5)
	# 2) krev ve světě
	await _start("N422-AAABD-A")
	await _look_at("krev_utocnika")
	await _shot("04_odber_krve_ve_svete")
	get_tree().quit()


func _start(code: String) -> void:
	CaseSession.pending_case = NG.from_code(code)
	game = load("res://scenes/case_game.tscn").instantiate()
	game.leave_scene = false
	get_tree().root.add_child.call_deferred(game)
	await _w(1.0)
	while not game._ready_done:
		await _w(0.3)
	var t := 0.0
	while not game._intro.visible and t < 15.0:
		await _w(0.25)
		t += 0.25
	await _w(0.4)
	game._intro._take()
	await _w(0.5)


## Postaví hráče ke stopě (na volnou podlahu, v dosahu ruky) a zamíří, aby byla vidět výzva k odběru.
func _look_at(id: String) -> void:
	var n: Node3D = game.level.evidence_nodes[id]
	var p: Player = game.player
	var aim: Vector3 = n.global_position + Vector3(0, 0.05, 0)
	for radius in [0.9, 1.15, 0.7, 1.35]:
		for k in 24:
			var ang := k * TAU / 24.0
			var stand := Vector3(aim.x + cos(ang) * radius, 0.0, aim.z + sin(ang) * radius)
			if not game._floor_ok(stand):
				continue
			p.global_position = stand
			p.velocity = Vector3.ZERO
			await get_tree().physics_frame
			var eye: Vector3 = p.cam.global_position
			if eye.distance_to(aim) > Player.REACH - 0.05:
				continue
			var dir := (aim - eye).normalized()
			p.rotation.y = atan2(-dir.x, -dir.z)
			p.head.rotation.x = asin(clampf(dir.y, -1, 1))
			for f in 4:
				await get_tree().physics_frame
			await get_tree().process_frame
			if p._focus == n:
				await _w(0.6)
				print("zaměřeno: ", id, " · ", p._focus_prompt)
				return
	print("NEZAMĚŘENO: ", id)
	await _w(0.6)


func _w(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(shots.path_join(name + ".png"))
