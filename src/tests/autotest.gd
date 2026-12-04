extends Node
## Automatický test celého průchodu hrou (spouští se z příkazové řádky, není součástí exportu).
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
	_run()


func _p() -> Player:
	return game.player


func _lvl() -> HospitalLevel:
	return game.level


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
	var img := get_viewport().get_texture().get_image()
	img.save_png(shots_dir.path_join(name + ".png"))
	print("SHOT ", name)


func _state(step: String) -> void:
	print("[%s] objective='%s' inv=%s flags=%s t=%.1f" % [step, GameState.objective, GameState.inventory, GameState.flags.keys(), GameState.play_time])


func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout


func _run() -> void:
	GameState.set_fade(0.0)
	var L := _lvl()
	await _wait(2.0)
	await _shot("01_start", 0.5)
	_state("start")
	# 1) vstup do haly -> dveře se zavřou
	_tp(Vector3(6, 0, 10.5), Vector3(6, 1.4, 4))
	await _wait(2.5)
	_state("doors")
	_tp(Vector3(1.0, 0, 12.8), Vector3(9, 1.0, 6))
	await _shot("02_lobby", 0.5)
	_tp(Vector3(6, 0, 12.0), Vector3(6, 1.2, 14))
	L.exit_door.interact(_p())
	await _wait(0.3)
	_state("tried_exit")
	await _shot("03_exit_door", 0.5)
	# 2) zamčená sesterna
	_tp(Vector3(6.0, 0, 0.5), Vector3(6.0, 1.4, -12))
	await _shot("04_corridor_dark", 1.0)
	_tp(Vector3(6.6, 0, -1.0), Vector3(7.5, 1.1, -1.0))
	L.nurse_door.interact(_p())
	await _wait(0.3)
	_state("tried_nurse")
	# 3) pokoj 104 a klíč
	L.patient_door.interact(_p())
	await _wait(1.5)
	_tp(Vector3(3.3, 0, -2.0), Vector3(-2.5, 0.9, -5.0))
	await _shot("05_patient_room", 0.8)
	_tp(Vector3(-1.4, 0, -6.4), Vector3(-2.62, 0.75, -6.4))
	await _shot("06_key", 0.6)
	L.key_pickup.interact(_p())
	await _wait(0.5)
	_state("key")
	await _wait(3.0)
	print("chair moved? ", L.lobby_chair.global_position)
	# 4) odemknout sesternu
	_tp(Vector3(6.6, 0, -1.0), Vector3(7.5, 1.1, -1.0))
	L.nurse_door.interact(_p())
	await _wait(2.5)
	_state("nurse_open")
	_tp(Vector3(8.5, 0, 1.5), Vector3(13.9, 1.4, -2.4))
	await _shot("07_nurse_station", 0.6)
	_tp(Vector3(12.4, 0, -2.4), Vector3(13.9, 1.4, -2.4))
	L.fuse_box.interact(_p())
	await _wait(1.5)
	await _shot("08_fusebox_open", 0.3)
	_state("fusebox_checked")
	await _wait(1.5)
	_tp(Vector3(10.7, 0, 2.6), Vector3(10.75, 0.75, 3.35))
	game.get_tree().call_group("note_view", "open_note", "x", "y")
	await _shot("09_note", 0.4)
	game.get_tree().call_group("note_view", "close_note")
	for n in get_tree().get_nodes_in_group("note_view"):
		pass
	GameState.set_flag("read_note")
	_state("note")
	# 5) vyšetřovna
	_tp(Vector3(11.0, 0, -3.8), Vector3(11, 1.1, -6))
	L.exam_door.interact(_p())
	await _wait(1.5)
	_tp(Vector3(10.5, 0, -6.2), Vector3(7.95, 0.9, -8.0))
	await _shot("10_exam_room", 0.8)
	L.fuse_pickup.interact(_p())
	await _wait(3.5)
	_state("fuse")
	print("exam door open after event: ", L.exam_door.is_open)
	# 6) pojistka + jistič
	_tp(Vector3(12.4, 0, -2.4), Vector3(13.9, 1.4, -2.4))
	L.fuse_box.interact(_p())
	await _wait(0.5)
	_state("inserted")
	L.fuse_box.interact(_p())
	await _wait(6.0)
	_state("power")
	await _shot("11_power_on_nurse", 0.3)
	_tp(Vector3(6.0, 0, -10.5), Vector3(6, 1.3, 4))
	await _wait(3.5)
	await _shot("12_corridor_lit", 0.3)
	# 7) návrat do recepce – přesunutá židle
	_tp(Vector3(6.0, 0, 2.5), Vector3(6.0, 0.6, 5.3))
	await _wait(0.5)
	_tp(Vector3(6.0, 0, 4.6), Vector3(6.0, 0.5, 8))
	await _wait(1.0)
	await _shot("13_chair_moved", 0.3)
	_tp(Vector3(6.0, 0, 8.0), Vector3(6, 1.2, 14))
	await _wait(1.0)
	_state("lobby_return")
	_tp(Vector3(6, 0, 12.6), Vector3(6, 1.2, 14))
	L.exit_door.interact(_p())
	await _wait(2.5)
	_state("exit_open")
	await _shot("14_exit_open", 0.2)
	_tp(Vector3(6, 0, 15.6), Vector3(6, 1.2, 20))
	await _wait(6.5)
	_state("end")
	await _shot("15_end_screen", 0.5)
	print("ESCAPED=", GameState.has_flag("escaped"), " TIME=", GameState.play_time)
	get_tree().quit()
