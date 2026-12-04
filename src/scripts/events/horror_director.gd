class_name HorrorDirector
extends Node
## Řídí postup hry (úkoly) a hororové události. Každá událost se spustí jen jednou.
##
## Události:
##  1. Vstupní dveře se za hráčem zabouchnou.
##  2. Sesterský zvonek na pokoji 104 zvoní (vlastní baterie).
##  3. Po sebrání klíče se ze sesterny ozvou kroky.
##  4. Židle v recepci se mimo hráčův výhled přesune doprostřed místnosti.
##  5. Po prohlédnutí rozvaděče se z vyšetřovny ozve kovová rána a baterka zabliká.
##  6. Po sebrání pojistky se dveře vyšetřovny samy pomalu zavřou.
##  7. Po obnovení proudu na chodbě praskne zářivka.
##  8. Při návratu do recepce zvonek naposledy zazvoní.

signal escaped

var level: HospitalLevel
var player: Player
var fired := {}
var _chair_pending := false
var _chair_moved := false
var _chair_seen := false


func setup(l: HospitalLevel, p: Player) -> void:
	level = l
	player = p
	l.exit_door.tried_without_power.connect(func() -> void: GameState.set_flag("tried_exit"))
	l.exit_door.opened.connect(func() -> void: GameState.set_flag("exit_open"))
	l.nurse_door.locked_attempt.connect(func() -> void: GameState.set_flag("tried_nurse_door"))
	l.nurse_door.unlocked.connect(func() -> void: GameState.set_flag("nurse_unlocked"))
	l.key_pickup.picked.connect(_on_key)
	l.fuse_pickup.picked.connect(_on_fuse)
	l.fuse_box.checked.connect(_on_fusebox_checked)
	l.fuse_box.fuse_inserted.connect(func() -> void: GameState.set_flag("fuse_inserted"))
	l.fuse_box.power_on.connect(_on_power)
	l.zones["lobby_inner"].player_entered.connect(_fire_doors)
	l.zones["corridor"].player_entered.connect(_on_corridor)
	l.zones["lobby"].player_entered.connect(_on_lobby)
	l.zones["exit"].player_entered.connect(_on_exit)
	GameState.flags_changed.connect(_update_objective)


func _once(id: String) -> bool:
	if fired.has(id):
		return false
	fired[id] = true
	return true


func start_intro() -> void:
	level.nurse_bell.start()
	_update_objective()
	await get_tree().create_timer(10.0).timeout
	_fire_doors()


# ---------------------------------------------------------------- 1. dveře
func _fire_doors() -> void:
	if not _once("doors"):
		return
	await get_tree().create_timer(0.4).timeout
	await level.exit_door.slam_shut()
	player.flicker_flashlight(0.6)
	GameState.play_2d("stinger", -16.0)
	GameState.set_flag("doors_closed")
	GameState.show_message("Dveře se za tebou zavřely.", 3.0)


# ---------------------------------------------------------------- 3. + 4. klíč
func _on_key() -> void:
	if not _once("steps"):
		return
	level.nurse_bell.stop()
	await get_tree().create_timer(1.6).timeout
	var p: AudioStreamPlayer3D = GameState.play_3d("ghost_steps", level.steps_from, 3.0, 1.0, 5.0, 30.0)
	if p != null:
		var tw := p.create_tween()
		tw.tween_property(p, "global_position", level.steps_to, 4.5)
	player.flicker_flashlight(0.3)
	_chair_pending = true


func _process(_delta: float) -> void:
	if level == null or player == null:
		return
	var cam := player.cam
	if _chair_pending and not _chair_moved:
		var lobby: TriggerZone = level.zones["lobby"]
		var a := level.lobby_chair.global_position + Vector3(0, 0.5, 0)
		var b := level.chair_target.origin + Vector3(0, 0.5, 0)
		if not lobby.player_inside and not cam.is_position_in_frustum(a) and not cam.is_position_in_frustum(b):
			level.lobby_chair.global_transform = level.chair_target
			_chair_moved = true
	elif _chair_moved and not _chair_seen:
		var c := level.lobby_chair.global_position + Vector3(0, 0.6, 0)
		if cam.is_position_in_frustum(c) and cam.global_position.distance_to(c) < 7.0 and _visible(c):
			_chair_seen = true
			GameState.play_3d("breath", c, -4.0)
			GameState.play_2d("stinger", -20.0, 0.9)


func _visible(p: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(player.cam.global_position, p, 1)
	q.exclude = [player.get_rid()]
	var hit := player.get_world_3d().direct_space_state.intersect_ray(q)
	return hit.is_empty() or (hit["position"] as Vector3).distance_to(p) < 0.8


# ---------------------------------------------------------------- 5. rána
func _on_fusebox_checked() -> void:
	GameState.set_flag("fusebox_checked")
	if not _once("bang"):
		return
	await get_tree().create_timer(1.2).timeout
	GameState.play_3d("metal_bang", level.bang_position, 4.0, 1.0, 6.0, 35.0)
	player.flicker_flashlight(1.4)


# ---------------------------------------------------------------- 6. dveře vyšetřovny
func _on_fuse() -> void:
	if not _once("exam_door"):
		return
	await get_tree().create_timer(1.8).timeout
	if level.exam_door.is_open:
		level.exam_door.creak_shut()
	else:
		GameState.play_3d("knock", level.exam_door.handle_pos(), 0.0)


# ---------------------------------------------------------------- proud
func _on_power() -> void:
	GameState.set_flag("power_on")
	level.exit_door.set_powered(true)
	GameState.show_message("Napájení obnoveno.", 3.0)
	var order := ["nurse_a", "nurse_b", "exam_a", "corr_a", "corr_b", "corr_c", "corr_d",
		"lobby_c", "lobby_d", "lobby_a", "lobby_f", "lobby_b", "lobby_e", "patient_a", "patient_b"]
	var delay := 0.6
	for n: String in order:
		var l: CeilingLight = level.lights[n]
		l.power_on(delay)
		delay += randf_range(0.15, 0.4)
	level.exit_sign_mat.emission_energy_multiplier = 3.5
	level.exit_sign_light.light_energy = 0.7
	get_tree().call_group("ambience", "power_restored")


# ---------------------------------------------------------------- 7. zhasnutí na chodbě
func _on_corridor() -> void:
	if not GameState.has_flag("power_on") or not _once("lights_out"):
		return
	await get_tree().create_timer(1.4).timeout
	(level.lights["corr_d"] as CeilingLight).kill()
	await get_tree().create_timer(0.9).timeout
	(level.lights["corr_b"] as CeilingLight).flicker = true


# ---------------------------------------------------------------- 8. poslední zvonění
func _on_lobby() -> void:
	if not GameState.has_flag("power_on") or not _once("final_bell"):
		return
	await get_tree().create_timer(0.8).timeout
	level.nurse_bell.ring_once(8.0)


func _on_exit() -> void:
	if not GameState.has_flag("exit_open") or not _once("escaped"):
		return
	escaped.emit()


# ---------------------------------------------------------------- úkoly
func _update_objective() -> void:
	var g := GameState
	var t := ""
	if g.has_flag("escaped"):
		return
	if g.has_flag("exit_open"):
		t = "Projdi vstupními dveřmi ven."
	elif g.has_flag("power_on"):
		t = "Vrať se do recepce a otevři vstupní dveře."
	elif g.has_flag("fuse_inserted"):
		t = "Zapni hlavní jistič v rozvodné skříni."
	elif g.has_item("fuse"):
		t = "Vlož pojistku do rozvodné skříně v sesterně."
	elif g.has_flag("fusebox_checked"):
		t = "Najdi náhradní pojistku ve vyšetřovně." if g.has_flag("read_note") else "Najdi náhradní pojistku. Rozhlédni se po sesterně."
	elif g.has_flag("nurse_unlocked"):
		t = "Najdi v sesterně rozvodnou skříň."
	elif g.has_item("key"):
		t = "Odemkni sesternu."
	elif g.has_flag("tried_nurse_door"):
		t = "Najdi klíč od sesterny."
	elif g.has_flag("tried_exit"):
		t = "Obnov napájení dveří. Rozvaděč bývá v sesterně."
	elif g.has_flag("doors_closed"):
		t = "Vstupní dveře se zavřely. Zkus je otevřít."
	else:
		t = "Zjisti, odkud se ozývá zvonek."
	g.set_objective(t)
