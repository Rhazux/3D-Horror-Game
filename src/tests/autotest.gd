extends Node
## Automatický test celého průchodu hrou v2 (spouští se z příkazové řádky, není součástí exportu).
## godot --path src res://tests/autotest.tscn -- --shots=/cesta/ke/screenshotum

var game: Node
var shots_dir := ""
var shots := true


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.substr(8)
		if a == "--noshots":
			shots = false
	game = load("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child.call_deferred(game)
	await get_tree().create_timer(0.5).timeout
	get_tree().current_scene = game
	while game.director == null:
		await get_tree().process_frame
	_run()


func _p() -> Player:
	return game.player


func _tp(pos: Vector3, look: Vector3) -> void:
	var p := _p()
	p.global_position = pos
	p.velocity = Vector3.ZERO
	var to := look - (pos + Vector3(0, Player.HEAD_Y, 0))
	p.rotation.y = atan2(-to.x, -to.z)
	p.head.rotation.x = atan2(to.y, Vector2(to.x, to.z).length())


func _shot(name: String, wait: float = 0.6) -> void:
	await get_tree().create_timer(wait).timeout
	if not shots or shots_dir == "":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(shots_dir.path_join(name + ".png"))
	print("SHOT ", name)


func _state(step: String) -> void:
	print("[%s] '%s' inv=%s t=%.1f" % [step, GameState.objective, GameState.inventory, GameState.play_time])


func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout


func _run() -> void:
	var L: HospitalLevel = game.level
	var D := L.doors
	await _wait(2.0)
	await _shot("01_start", 0.3)
	_state("start")
	_tp(Vector3(6, 0, 10.5), Vector3(6, 1.4, 4))
	await _wait(2.5)
	_state("doors")
	_tp(Vector3(6, 0, 12.0), Vector3(6, 1.2, 14))
	L.exit_door.interact(_p())
	await _wait(0.3)
	_state("tried_exit")
	_tp(Vector3(6.6, 0, -1.0), Vector3(7.5, 1.1, -1.0))
	D["nurse"].interact(_p())
	await _wait(0.3)
	_state("nurse_locked")
	D["r104"].interact(_p())
	await _wait(1.5)
	_tp(Vector3(3.3, 0, -2.0), Vector3(-2.5, 0.9, -5.0))
	await _shot("02_room104", 0.6)
	_tp(Vector3(-1.2, 0, -6.1), Vector3(-2.6, 0.75, -6.1))
	await _shot("03_key", 0.4)
	L.pickups["key"].interact(_p())
	await _wait(3.0)
	_state("key")
	# zjevení na chodbě
	_tp(Vector3(6.0, 0, 1.0), Vector3(6.0, 1.5, -24.0))
	await _wait(0.6)
	await _shot("04_apparition", 0.5)
	await _wait(2.5)
	print("apparition fired: ", game.director.fired.has("apparition"))
	_tp(Vector3(6.6, 0, -1.0), Vector3(7.5, 1.1, -1.0))
	D["nurse"].interact(_p())
	await _wait(2.5)
	_tp(Vector3(12.4, 0, -2.4), Vector3(13.9, 1.4, -2.4))
	L.fuse_box.interact(_p())
	await _wait(1.5)
	_state("fusebox")
	L.notes["note"].interact(_p())
	game.get_tree().call_group("note_view", "close_note")
	await _wait(2.0)
	_state("note")
	_tp(Vector3(11.6, 0, -3.9), Vector3(11.9, 1.35, -4.9))
	await _shot("05_keypad", 0.4)
	var ok: bool = await L.keypad.try_code("1234")
	print("wrong code accepted? ", ok)
	ok = await L.keypad.try_code("0317")
	await _wait(2.0)
	_state("exam_unlocked")
	_tp(Vector3(9.6, 0, -7.0), Vector3(7.95, 0.9, -8.0))
	await _shot("06_exam", 0.5)
	L.pickups["fuse"].interact(_p())
	await _wait(4.3)
	await _shot("07_lunge", 0.0)
	await _wait(2.5)
	_state("fuse")
	D["exam"].interact(_p())
	await _wait(1.3)
	_tp(Vector3(12.4, 0, -2.4), Vector3(13.9, 1.4, -2.4))
	L.fuse_box.interact(_p())
	await _wait(0.5)
	L.fuse_box.interact(_p())
	await _wait(6.0)
	_state("power_a")
	_tp(Vector3(6, 0, 12.0), Vector3(6, 1.2, 14))
	L.exit_door.interact(_p())
	await _wait(0.3)
	_tp(Vector3(13.0, 0, 10.0), Vector3(14, 1.1, 10))
	D["b_left"].interact(_p())
	await _wait(0.5)
	_state("chain_tried")
	# údržba a severní chodba (telefon, zářivka)
	_tp(Vector3(6.0, 0, -13.0), Vector3(6, 1.4, -24))
	await _wait(2.0)
	await _shot("08_corridor_north_lit", 0.3)
	_tp(Vector3(-1.0, 0, -11.0), Vector3(2.0, 0.6, -14))
	await _wait(4.0)
	await _shot("09_room103", 0.1)
	D["janitor"].interact(_p())
	await _wait(1.3)
	_tp(Vector3(8.6, 0, -14.5), Vector3(10.1, 0.65, -15.4))
	await _shot("10_janitor", 0.3)
	L.pickups["cutters"].interact(_p())
	L.notes["janitor"].interact(_p())
	game.get_tree().call_group("note_view", "close_note")
	await _wait(3.0)
	_state("cutters")
	print("phone ringing: ", L.phone.ringing)
	_tp(Vector3(10.5, 0, -24.0), Vector3(12.0, 0.8, -25.4))
	await _shot("11_office", 0.3)
	L.phone.interact(_p())
	await _wait(1.0)
	_tp(Vector3(13.0, 0, 10.0), Vector3(14, 1.1, 10))
	D["b_left"].interact(_p())
	await _wait(3.5)
	_state("chain_cut")
	_tp(Vector3(15.5, 0, 10.0), Vector3(30, 1.2, 10))
	await _wait(3.0)
	await _shot("12_wing_b", 0.3)
	_tp(Vector3(31.0, 0, 9.6), Vector3(31, 1.1, 8.5))
	D["tech"].interact(_p())
	await _wait(0.5)
	_state("tech_tried")
	D["or_r"].interact(_p())
	_tp(Vector3(24.0, 0, 7.2), Vector3(24, 1.0, 2.0))
	await _wait(2.3)
	await _shot("13_or", 0.1)
	await _wait(2.5)
	D["morgue"].interact(_p())
	await _wait(1.3)
	_tp(Vector3(26.5, 0, 12.6), Vector3(25.4, 0.9, 13.3))
	await _wait(3.5)
	await _shot("14_morgue", 0.1)
	L.pickups["tech_key"].interact(_p())
	await _wait(1.65)
	await _shot("15_body", 0.0)
	await _wait(2.0)
	_state("tech_key")
	_tp(Vector3(31.0, 0, 9.6), Vector3(31, 1.1, 8.5))
	D["tech"].interact(_p())
	await _wait(2.0)
	_tp(Vector3(31.0, 0, 5.6), Vector3(31, 0.7, 4.4))
	await _shot("16_generator", 0.3)
	for i in 3:
		L.generator.interact(_p())
		await _wait(2.5)
	await _wait(1.0)
	_state("gen")
	_tp(Vector3(30.5, 0, 10.0), Vector3(33, 1.2, 10))
	await _wait(3.2)
	await _shot("17_chase", 0.0)
	# běh do recepce
	for x in [28.0, 25.0, 22.0, 19.0, 16.0]:
		_tp(Vector3(x, 0, 10.0), Vector3(x - 5, 1.4, 10))
		await _wait(0.7)
	_tp(Vector3(10.0, 0, 10.0), Vector3(6, 1.2, 14))
	await _wait(1.5)
	_state("lobby")
	print("caught events: ", game.director.fired.keys())
	_tp(Vector3(6, 0, 12.6), Vector3(6, 1.2, 14))
	L.exit_door.interact(_p())
	# Tento průchod testuje vědomý odchod s otevřeným spisem.
	if game.investigation._exit_offer.visible:
		game.investigation._exit_offer.get_ok_button().pressed.emit()
	await _wait(2.3)
	_tp(Vector3(6, 0, 15.6), Vector3(6, 1.2, 20))
	await _wait(1.0)
	await _shot("18_final", 0.0)
	await _wait(8.0)
	_state("end")
	await _shot("19_end", 0.5)
	print("ESCAPED=", GameState.has_flag("escaped"), " TIME=", GameState.play_time)
	# Při zrychleném testu necháme zvukovému vláknu čas ukončit přehrávání.
	get_tree().unload_current_scene()
	for sound in GameState.get_children():
		if sound is AudioStreamPlayer:
			sound.stop()
			sound.queue_free()
	for frame in 12:
		OS.delay_msec(10)
		await get_tree().process_frame
	get_tree().quit(0 if GameState.has_flag("escaped") and not GameState.has_flag("case_solved") else 1)
