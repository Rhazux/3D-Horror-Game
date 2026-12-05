extends Node
## Test běžného zaměření předmětů, fyzických interakcí, obou režimů spisu a vyřešeného konce.
## Volitelné -- --shots=/adresar zapíše záběry ze skutečné kamery hráče.

const VANTAGE := {
	"transfer": Vector3(10.78, 0, 9.05),
	"blood_room": Vector3(-1.7, 0, -6.54),
	"recording": Vector3(9.26, 0, 2.66),
	"carbon": Vector3(12.36, 0, -24.72),
	"blood_archive": Vector3(15.89, 0, 6.95),
	"statement": Vector3(15.62, 0, 7.19),
	"ledger": Vector3(29.51, 0, 7.51),
	"terminal": Vector3(12.44, 0, -6.88)
}

var game
var failures := 0
var capture_dir := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			capture_dir = arg.trim_prefix("--shots=")
	game = preload("res://scenes/game.tscn").instantiate()
	get_tree().root.add_child.call_deferred(game)
	await get_tree().process_frame
	get_tree().current_scene = game
	while not GameState.timing:
		await get_tree().process_frame
	await get_tree().create_timer(1.5).timeout
	await _exercise()
	print("FIELD EXAM: failures=", failures)
	# Při zrychleném testu necháme zvukovému vláknu čas ukončit přehrávání.
	get_tree().unload_current_scene()
	for sound in GameState.get_children():
		if sound is AudioStreamPlayer:
			sound.stop()
			sound.queue_free()
	for frame in 12:
		OS.delay_msec(10)
		await get_tree().process_frame
	get_tree().quit(1 if failures else 0)


func _check(valid: bool, detail: String) -> void:
	if not valid:
		failures += 1
		printerr("FAILED: ", detail)


func _aim(id: String) -> Node:
	var p: Player = game.player
	var spot: Node3D = game.investigation.spots[id]
	var target := spot.global_position + Vector3.UP * 0.035
	if id == "terminal":
		target = spot.to_global(Vector3(-0.11, 1.055, 0.109))
	p.global_position = VANTAGE[id]
	p.velocity = Vector3.ZERO
	for i in 4:
		await get_tree().physics_frame
	var direction := target - (p.global_position + Vector3.UP * Player.HEAD_Y)
	p.rotation.y = atan2(-direction.x, -direction.z)
	p.head.rotation.x = atan2(direction.y, Vector2(direction.x, direction.z).length())
	for i in 4:
		await get_tree().physics_frame
	p.ray.force_raycast_update()
	p._update_focus()
	if p._focus != spot and p.ray.get_collider():
		print("blocked ", id, " player ", p.global_position, " by ", p.ray.get_collider().get_path(), " at ", p.ray.get_collision_point(), " aim ", target)
	_check(p._focus == spot, "FPS ray " + id + " hit " + str(p.ray.get_collider()))
	return p._focus


func _press_action(action: String) -> void:
	var key := InputEventAction.new()
	key.action = action
	key.pressed = true
	get_viewport().push_input(key, true)
	key = key.duplicate()
	key.pressed = false
	get_viewport().push_input(key, true)


func _shot(file: String) -> void:
	if capture_dir.is_empty():
		return
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(capture_dir.path_join(file + ".png"))


func _exercise() -> void:
	var field = game.investigation
	var book = field.file
	GameState.set_fade(0)
	_press_action("journal")
	_check(field.desk.visible and get_tree().paused, "J opens journal")
	_press_action("journal")
	_check(not field.desk.visible and not get_tree().paused, "J closes journal")
	var terminal: Node = await _aim("terminal")
	if terminal == field.spots.terminal:
		_press_action("interact")
	_check(not field.desk.visible, "station requires power")
	for id: String in VANTAGE:
		if id == "terminal":
			continue
		var hit: Node = await _aim(id)
		if hit != field.spots[id]:
			continue
		_press_action("interact")
		if id in ["carbon", "statement"]:
			await get_tree().create_timer(0.48).timeout
			_check(not book.has_evidence(id) and field.spots[id].revealed, "physical cover hides " + id)
			_press_action("interact")
		await get_tree().create_timer(0.88).timeout
		_check(book.has_evidence(id), "collected " + id)
		if id == "transfer":
			_press_action("interact")
			_check(field.desk.visible, "reopened filed record from world")
			field.desk.close_desk()
	_check(book.found.size() == 7, "seven traces")
	GameState.set_flag("power_a")
	# Vykreslovaný průchod nasvítí stejné místnosti jako opravený jistič.
	for fixture: String in game.level.light_groups.A:
		game.level.lights[fixture].power_on(0)
	await _aim("terminal")
	await _shot("laboratorni_stanice")
	_press_action("interact")
	_check(field.desk.visible and get_tree().paused, "powered lab")
	var exit_door: ExitDoor = game.level.exit_door
	if field.desk.visible:
		field.desk.close_desk()
	_check(not field._confirm_exit() and get_tree().paused, "warn before leaving unresolved")
	field._exit_offer.get_cancel_button().pressed.emit()
	await get_tree().process_frame
	_check(not get_tree().paused, "can continue investigation")
	for sample in book.SAMPLES:
		var person := "novak" if sample == "blood_room" else "havel"
		_check(book.compare(sample, person).ok, "profile " + sample)
	for link in book.LINK_PAIRS:
		var pair: Array = book.LINK_PAIRS[link]
		_check(book.connect_evidence(link, pair[0], pair[1]).ok, "proof " + link)
	_check(book.accuse("havel").ok and GameState.has_flag("case_solved"), "signed verdict reaches game")
	exit_door.set_powered(true)
	await get_tree().create_timer(1.6).timeout
	exit_door.interact(game.player)
	await get_tree().create_timer(2.2).timeout
	_check(exit_door.is_open, "solved exit opens")
	game.player.global_position = Vector3(6, 0, 15.6)
	await get_tree().create_timer(2.5).timeout
	_check(GameState.has_flag("escaped"), "resolved ending reached")
