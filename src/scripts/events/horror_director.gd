class_name HorrorDirector
extends Node
## Řídí příběh (úkoly) a všechny hororové události. Každá událost se spustí jen jednou.
##
## Postup hry:
##  1. Vstupní dveře se zabouchnou – chybí proud.
##  2. Klíč od sesterny na pokoji 104 (zvoní tam zvonek).
##  3. V rozvaděči chybí pojistka – je ve vyšetřovně za kódovým zámkem (kód 0317 = čas úmrtí).
##  4. Pojistka + jistič => světla na oddělení A, ale vstupní dveře hlásí poruchu sítě.
##  5. Štípací kleště v údržbě => přestřihnout řetěz na oddělení B.
##  6. Klíč od technické místnosti v márnici => spustit generátor.
##  7. Honička chodbou B => útěk vstupními dveřmi.
##
## Velké jumpscary: zjevení na chodbě A, výpad ve vyšetřovně, tělo v márnici,
## honička, finále u východu. Menší: kroky, přesunutá židle, kovová rána,
## invalidní vozík, telefon, operační lampa, praskající zářivky.

signal escaped

var level: HospitalLevel
var player: Player
var hud: HUD
var ghost: Ghost
var fired := {}
var _chair_pending := false
var _chair_moved := false
var _chair_seen := false
var _chase := false
var _chase_light := 4
var _fear := 0.0
var _heart: AudioStreamPlayer
var _music: AudioStreamPlayer


func setup(l: HospitalLevel, p: Player, h: HUD) -> void:
	level = l
	player = p
	hud = h
	ghost = Ghost.new()
	ghost.name = "Ghost"
	l.add_child(ghost)
	ghost.caught_player.connect(_on_caught)
	_heart = AudioStreamPlayer.new()
	_heart.stream = GameState.loop_stream("heartbeat_loop")
	_heart.bus = "SFX"
	_heart.volume_db = -60.0
	add_child(_heart)
	_heart.play()
	_music = AudioStreamPlayer.new()
	_music.stream = GameState.loop_stream_music("chase_theme")
	_music.bus = "Music"
	_music.volume_db = -60.0
	add_child(_music)

	var d := l.doors
	l.exit_door.tried_without_power.connect(func() -> void: GameState.set_flag("tried_exit"))
	l.exit_door.opened.connect(func() -> void: GameState.set_flag("exit_open"))
	(d["nurse"] as HingedDoor).locked_attempt.connect(func() -> void: GameState.set_flag("tried_nurse_door"))
	(d["nurse"] as HingedDoor).unlocked.connect(func() -> void: GameState.set_flag("nurse_unlocked"))
	(d["exam"] as HingedDoor).locked_attempt.connect(func() -> void: GameState.set_flag("tried_exam_door"))
	(d["tech"] as HingedDoor).locked_attempt.connect(func() -> void: GameState.set_flag("tried_tech_door"))
	(d["tech"] as HingedDoor).unlocked.connect(func() -> void: GameState.set_flag("tech_unlocked"))
	l.keypad.unlocked.connect(func() -> void:
		GameState.set_flag("exam_unlocked")
		GameState.show_message("Kód přijat. Zámek cvakl."))
	(l.pickups["key"] as Pickup).picked.connect(_on_key)
	(l.pickups["fuse"] as Pickup).picked.connect(_on_fuse)
	(l.pickups["cutters"] as Pickup).picked.connect(_on_cutters)
	(l.pickups["tech_key"] as Pickup).picked.connect(_on_tech_key)
	l.fuse_box.checked.connect(_on_fusebox_checked)
	l.fuse_box.fuse_inserted.connect(func() -> void: GameState.set_flag("fuse_inserted"))
	l.fuse_box.power_on.connect(_on_power_a)
	l.generator.started.connect(_on_generator)
	l.phone.answered.connect(func() -> void:
		GameState.set_flag("phone_answered")
		player.shake(0.15, 0.5)
		_flicker_lights(["office_a"], 1.5))
	for door: HingedDoor in l.chained:
		door.prompt_override = "Prohlédnout řetěz"
		door.interact_override = _on_chain
	var z := l.zones
	z["lobby_inner"].player_entered.connect(_fire_doors)
	z["corrA"].player_entered.connect(_on_corridor_a)
	z["corrA_north"].player_entered.connect(_on_corridor_north)
	z["r103"].player_entered.connect(_on_room103)
	z["lobby"].player_entered.connect(_on_lobby)
	z["corrB"].player_entered.connect(_on_corridor_b)
	z["or"].player_entered.connect(_on_or)
	z["morgue"].player_entered.connect(_on_morgue)
	z["exit"].player_entered.connect(_on_exit)
	GameState.flags_changed.connect(_update_objective)


func _once(id: String) -> bool:
	if fired.has(id):
		return false
	fired[id] = true
	return true


func _wait(t: float) -> void:
	await get_tree().create_timer(t, false).timeout


## Velký jumpscare: křik, úder, třesení kamery, záblesk a zkreslení obrazu.
func _scare(intensity: float = 1.0) -> void:
	GameState.play_2d("scream", lerpf(-6.0, 0.0, intensity), randf_range(0.95, 1.05))
	GameState.play_2d("impact", -2.0)
	player.shake(0.9 * intensity, 0.9)
	player.fov_kick(14.0 * intensity)
	hud.fx_scare(intensity)
	_fear = 1.0


func _flicker_lights(names: Array, time: float) -> void:
	var t := 0.0
	while t < time:
		for n: String in names:
			var l: CeilingLight = level.lights[n]
			if l.is_on:
				l.set_level(0.05 if randf() < 0.5 else 1.0)
		var dt := randf_range(0.04, 0.15)
		t += dt
		await get_tree().create_timer(dt, false).timeout
	for n: String in names:
		var l: CeilingLight = level.lights[n]
		if l.is_on:
			l.set_level(1.0)


func start_intro() -> void:
	level.nurse_bell.start()
	_update_objective()
	await _wait(10.0)
	_fire_doors()


# ================================================================ 1. dveře
func _fire_doors() -> void:
	if not _once("doors"):
		return
	await _wait(0.4)
	await level.exit_door.slam_shut()
	player.flicker_flashlight(0.6)
	player.shake(0.3, 0.4)
	GameState.play_2d("stinger", -14.0)
	GameState.set_flag("doors_closed")
	GameState.show_message("Dveře se za tebou zavřely.", 3.0)


# ================================================================ 3. klíč – kroky a židle
func _on_key() -> void:
	if not _once("steps"):
		return
	level.nurse_bell.stop()
	await _wait(1.6)
	var p: AudioStreamPlayer3D = GameState.play_3d("ghost_steps", level.steps_from, 3.0, 1.0, 5.0, 30.0)
	if p != null:
		p.create_tween().tween_property(p, "global_position", level.steps_to, 4.5)
	player.flicker_flashlight(0.3)
	_chair_pending = true


# ================================================================ 4. zjevení na chodbě A
func _on_corridor_a() -> void:
	if not GameState.has_item("key") and not GameState.has_flag("nurse_unlocked"):
		return
	if fired.has("apparition"):
		return
	# čekáme, až se hráč podívá na sever chodby
	while player.global_position.z < 4.0 and player.global_position.x > 4.5 and player.global_position.x < 7.5:
		if player.is_looking_at(Vector3(6.0, 1.4, -20.5), 0.93) and player.global_position.z > -8.0:
			_apparition()
			return
		await get_tree().process_frame


func _apparition() -> void:
	if not _once("apparition"):
		return
	var pos := Vector3(6.0, 0.0, -20.5)
	var lamp := Geo.omni(level, pos + Vector3(0, 2.4, 0.8), Color(0.6, 0.75, 1.0), 3.5, 7.0)
	ghost.appear(pos, player.cam)
	GameState.play_3d("light_buzz_loop.ogg", pos + Vector3(0, 2.5, 0), -6.0)
	GameState.play_2d("stinger", -10.0, 0.8)
	_fear = 0.7
	for i in 14:
		lamp.light_energy = 3.5 if randf() > 0.35 else 0.0
		await _wait(randf_range(0.05, 0.16))
	player.flicker_flashlight(0.35)
	lamp.light_energy = 0.0
	await _wait(0.12)
	ghost.vanish()
	GameState.play_3d("light_pop", pos + Vector3(0, 2.6, 0), -2.0)
	lamp.queue_free()


# ================================================================ chair
func _process(delta: float) -> void:
	if level == null or player == null:
		return
	_fear = move_toward(_fear, 0.0, delta * 0.12)
	_heart.volume_db = lerpf(-50.0, -4.0, clampf(_fear, 0, 1))
	_heart.pitch_scale = lerpf(0.9, 1.35, clampf(_fear, 0, 1))
	hud.set_fear(_fear)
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
			_fear = maxf(_fear, 0.4)
	if _chase:
		_chase_update()


func _visible(p: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(player.cam.global_position, p, 1)
	q.exclude = [player.get_rid()]
	var hit := player.get_world_3d().direct_space_state.intersect_ray(q)
	return hit.is_empty() or (hit["position"] as Vector3).distance_to(p) < 0.8


# ================================================================ 5. rána z vyšetřovny
func _on_fusebox_checked() -> void:
	GameState.set_flag("fusebox_checked")
	if not _once("bang"):
		return
	await _wait(1.2)
	GameState.play_3d("metal_bang", level.bang_position, 4.0, 1.0, 6.0, 35.0)
	player.flicker_flashlight(1.4)
	_fear = maxf(_fear, 0.5)


# ================================================================ 6. VELKÝ jumpscare ve vyšetřovně
func _on_fuse() -> void:
	if not _once("exam_lunge"):
		return
	await _wait(0.5)
	player.flicker_flashlight(0.6)
	await _wait(0.6)
	player.kill_flashlight(true)
	player.look_enabled = true
	_fear = 0.8
	GameState.play_2d("whisper", -8.0, 0.9)
	await _wait(1.4)
	var behind := player.global_position - (-player.cam.global_transform.basis.z) * 1.5
	GameState.play_3d("breath", behind + Vector3(0, 1.6, 0), 2.0)
	await _wait(1.3)
	# baterka se vrátí – duch je přímo před tebou
	player.set_controls(false)
	ghost.place_in_front(player.cam, 1.45)
	player.kill_flashlight(false)
	player.flashlight.light_energy = 9.0
	await _wait(0.1)
	_scare(1.0)
	await _wait(0.3)
	ghost.lunge(player.cam, 0.18, 0.6)
	await _wait(0.4)
	hud.blackout(0.35)
	await _wait(0.2)
	ghost.vanish()
	player.flashlight.light_energy = 7.5
	(level.doors["exam"] as HingedDoor).slam()
	await _wait(0.5)
	player.set_controls(true)
	GameState.show_message("...", 1.5)


# ================================================================ proud na oddělení A
func _on_power_a() -> void:
	GameState.set_flag("power_a")
	var delay := 0.6
	for n: String in level.light_groups["A"]:
		(level.lights[n] as CeilingLight).power_on(delay)
		delay += randf_range(0.08, 0.25)
	level.exit_sign_mat.emission_energy_multiplier = 3.5
	level.exit_sign_light.light_energy = 0.7
	level.exit_door.fault_message = "Na panelu bliká: PORUCHA HLAVNÍ SÍTĚ – SPUSŤTE ZÁLOŽNÍ ZDROJ (odd. B)."
	get_tree().call_group("ambience", "power_restored")
	await _wait(3.5)
	GameState.show_message("Světla naskočila... ale panel vstupních dveří hlásí poruchu sítě.", 4.5)


# ================================================================ 7. praskající zářivka (chodba A)
func _on_corridor_north() -> void:
	if GameState.has_flag("power_a") and _once("phone"):
		await _wait(1.5)
		level.phone.ring()
		await _wait(25.0)
		if level.phone.ringing:
			level.phone.ringing = false
	if GameState.has_flag("power_a") and _once("lights_out"):
		await _wait(4.0)
		(level.lights["corrA_6"] as CeilingLight).kill()
		await _wait(0.9)
		(level.lights["corrA_4"] as CeilingLight).flicker = true


# ================================================================ 8. invalidní vozík na 103
func _on_room103() -> void:
	if not _once("wheelchair"):
		return
	await _wait(1.2)
	var wc := level.wheelchair103
	var p := GameState.play_3d("wheelchair_roll", wc.global_position + Vector3(0, 0.4, 0), 0.0)
	var tw := wc.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(wc, "position", Vector3(0.6, 0, -12.9), 3.6)
	tw.parallel().tween_property(wc, "rotation_degrees:y", 40.0, 3.6)
	if p:
		p.create_tween().tween_property(p, "global_position", Vector3(0.6, 0.4, -12.9), 3.6)
	_fear = maxf(_fear, 0.45)


# ================================================================ řetěz na oddělení B
func _on_chain() -> void:
	if GameState.has_flag("chain_cut"):
		return
	if not GameState.has_item("cutters"):
		GameState.play_3d("door_locked", Vector3(14.0, 1.1, 10.0), -2.0)
		GameState.show_message("Dveře na oddělení B drží řetěz s visacím zámkem.", 3.5)
		GameState.set_flag("tried_chain")
		return
	GameState.set_flag("chain_cut")
	player.set_controls(false)
	player.look_toward(Vector3(13.8, 1.05, 10.0), 0.4)
	await _wait(0.5)
	GameState.play_3d("chain_snap", Vector3(13.85, 1.05, 10.0), 2.0)
	player.shake(0.35, 0.3)
	GameState.remove_item("cutters")
	var ch := level.chain_node
	var tw := ch.create_tween().set_parallel()
	tw.tween_property(ch, "position:y", 0.17, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(ch, "position:x", ch.position.x - 0.22, 0.45)
	tw.tween_property(ch, "rotation_degrees:z", 7.0, 0.45)
	await _wait(0.45)
	GameState.play_3d("chain_fall", Vector3(13.8, 0.1, 10.0), 0.0)
	player.set_controls(true)
	for door: HingedDoor in level.chained:
		door.interact_override = Callable()
		door.prompt_override = ""
		door.locked = false
	await _wait(0.6)
	GameState.play_2d("wind_gust", -4.0)
	for door: HingedDoor in level.chained:
		door.set_open(true, 0.45, false)
	GameState.play_3d("door_open", Vector3(14.2, 1.1, 10.0), 0.0, 0.75)
	GameState.show_message("Řetěz povolil. Z oddělení B táhne studený vzduch.", 3.5)


# ================================================================ oddělení B
func _on_corridor_b() -> void:
	if _once("wing_b"):
		await _wait(2.0)
		GameState.play_3d("door_slam", Vector3(32.0, 1.2, 10.0), 0.0, 0.85)
		_fear = maxf(_fear, 0.45)
		var l: HingedDoor = level.doors["or_l"]
		l.set_open(true, 0.35, false)
		GameState.play_3d("door_open", l.handle_pos(), -2.0, 0.8)
	if GameState.has_flag("gen_on") and not _chase and not fired.has("chase"):
		_start_chase()


func _on_or() -> void:
	if not _once("or_lamp"):
		return
	await _wait(1.0)
	var lamp := level.surgical_lamp
	var spot := SpotLight3D.new()
	spot.light_color = Color(1.0, 0.97, 0.9)
	spot.spot_range = 5.0
	spot.spot_angle = 30.0
	spot.shadow_enabled = true
	spot.light_energy = 0.0
	level.add_child(spot)
	spot.global_position = Vector3(24.0, 1.95, 3.2)
	spot.rotation_degrees = Vector3(-90, 0, 0)
	GameState.play_3d("lamp_creak", lamp.global_position + Vector3(0, -0.8, 0), 0.0)
	var sw := lamp.create_tween().set_loops(4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	sw.tween_property(lamp, "rotation_degrees:z", 9.0, 0.8)
	sw.tween_property(lamp, "rotation_degrees:z", -9.0, 0.8)
	for i in 22:
		var on := randf() > 0.4
		SurgicalLampFx.set_energy(4.0 if on else 0.0)
		spot.light_energy = 6.0 if on else 0.0
		if i == 12:
			ghost.appear(Vector3(24.0, 0.0, 0.7), player.cam)
		if i == 14:
			ghost.vanish()
		await _wait(randf_range(0.05, 0.18))
	SurgicalLampFx.set_energy(0.0)
	spot.queue_free()
	_fear = maxf(_fear, 0.6)


func _on_morgue() -> void:
	if not _once("drawer"):
		return
	await _wait(1.5)
	var dr := level.morgue_drawer
	var target := dr.global_position + dr.global_transform.basis.z * 1.25
	GameState.play_3d("drawer_slide", dr.global_position, 0.0)
	dr.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).tween_property(dr, "global_position", target, 2.6)
	_fear = maxf(_fear, 0.55)


# ================================================================ 12. tělo v márnici (VELKÝ)
func _on_tech_key() -> void:
	if not _once("body"):
		return
	await _wait(0.9)
	GameState.play_3d("sheet_rustle", level.body_upper.global_position, 0.0)
	await _wait(0.5)
	var b := level.body_upper
	player.look_toward(b.global_position + Vector3(-0.6, 0.6, 0), 0.25)
	var tw := b.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(b, "rotation_degrees:x", 78.0, 0.35)
	await _wait(0.1)
	_scare(0.9)
	_flicker_lights(["morgue_a", "morgue_b"], 1.5)
	player.flicker_flashlight(1.2)
	GameState.show_message("Utíkej. Technická místnost je na konci chodby.", 3.0)


func _on_cutters() -> void:
	if not _once("janitor"):
		return
	await _wait(1.0)
	var d: HingedDoor = level.doors["janitor"]
	if d.is_open:
		d.slam()
	await _wait(1.6)
	GameState.play_3d("knock", d.handle_pos() + Vector3(-0.3, 0, 0), 2.0)
	_fear = maxf(_fear, 0.5)


# ================================================================ 13. generátor a honička
func _on_generator() -> void:
	GameState.set_flag("gen_on")
	level.exit_door.set_powered(true)
	level.exit_door.fault_message = ""
	var delay := 0.4
	for n: String in level.light_groups["B"]:
		(level.lights[n] as CeilingLight).power_on(delay)
		delay += randf_range(0.1, 0.3)
	GameState.show_message("Generátor běží. Vstupní dveře mají proud – ZPÁTKY DO RECEPCE!", 4.0)


func _start_chase() -> void:
	if not _once("chase"):
		return
	_chase = true
	GameState.set_flag("chase")
	await _wait(1.0)
	(level.lights["corrB_4"] as CeilingLight).kill()
	await _wait(0.5)
	ghost.appear(Vector3(32.8, 0.0, 10.0), player.cam)
	GameState.play_2d("stinger", -4.0)
	_fear = 1.0
	_music.play()
	_music.create_tween().tween_property(_music, "volume_db", -2.0, 1.5)
	await _wait(1.2)
	ghost.stalk(player.cam, 2.9)
	GameState.show_message("BĚŽ!  (Shift)", 2.0)


func _chase_update() -> void:
	_fear = maxf(_fear, 0.85)
	# zářivky zhasínají za duchem
	if _chase_light >= 0:
		var l: CeilingLight = level.lights["corrB_%d" % _chase_light]
		if ghost.global_position.x < l.global_position.x + 1.0:
			l.kill()
			_chase_light -= 1
	ghost.stalk_speed = minf(ghost.stalk_speed + get_process_delta_time() * 0.05, 3.6)


func _on_caught() -> void:
	if not _chase:
		return
	_scare(1.0)
	ghost.vanish()
	hud.blackout(0.5)
	player.set_controls(false)
	await _wait(1.2)
	player.set_controls(true)
	# duch se objeví znovu o kus dál
	var back := player.global_position + (player.global_position - Vector3(6, 0, 10)).normalized() * 7.0
	if level.room_name_at(back) == "":
		back = Vector3(26.0, 0, 10.0)
	back.y = 0.0
	ghost.appear(back, player.cam)
	await _wait(0.8)
	if _chase:
		ghost.stalk(player.cam, 3.0)


func _on_lobby() -> void:
	if _chase and _once("chase_end"):
		_chase = false
		GameState.set_flag("chase", false)
		ghost.vanish()
		(level.doors["b_left"] as HingedDoor).slam()
		(level.doors["b_right"] as HingedDoor).slam()
		_music.create_tween().tween_property(_music, "volume_db", -30.0, 4.0)
		await _wait(0.6)
		level.nurse_bell.ring_once(8.0)
		if GameState.has_flag("case_solved"):
			GameState.show_message("Vynes podepsaný spis z nemocnice.", 4.0)
		else:
			GameState.show_message("Teď můžeš odejít. Pokud chceš dokončit spis, vrať se do vyšetřovny.", 5.0)


# ================================================================ 14. finále
func _on_exit() -> void:
	if not GameState.has_flag("exit_open") or not _once("escaped"):
		return
	player.set_controls(false)
	if GameState.has_flag("case_solved"):
		ghost.vanish()
		_music.stop()
		level.nurse_bell.stop()
		GameState.play_3d("nurse_bell", level.nurse_bell.global_position, -14.0, 0.85)
		await _wait(1.3)
		escaped.emit()
		return
	await _wait(0.6)
	player.look_toward(player.global_position + Vector3(0, 1.6, -3.0), 0.35)
	await _wait(0.4)
	ghost.place_in_front(player.cam, 1.2)
	await _wait(0.05)
	_scare(1.0)
	await _wait(0.25)
	ghost.lunge(player.cam, 0.16, 0.55)
	await _wait(0.3)
	hud.blackout(3.0)
	ghost.vanish()
	_music.stop()
	escaped.emit()


# ================================================================ úkoly
func _update_objective() -> void:
	var g := GameState
	var t := ""
	if g.has_flag("escaped"):
		return
	if g.has_flag("exit_open"):
		t = "Projdi vstupními dveřmi ven."
	elif g.has_flag("chase"):
		t = "UTEČ! Běž zpátky do recepce a otevři vstupní dveře."
	elif g.has_flag("gen_on"):
		t = "Vynes podepsaný spis z nemocnice." if g.has_flag("case_solved") else "Vyřeš případ v laboratoři. Dveře v recepci už mají proud."
	elif g.has_item("tech_key") or g.has_flag("tech_unlocked"):
		t = "Odemkni technickou místnost a spusť generátor."
	elif g.has_flag("tried_tech_door"):
		t = "Najdi klíč od technické místnosti." + ("  (údržbář ho nechává na patologii)" if g.has_flag("read_janitor") else "")
	elif g.has_flag("chain_cut"):
		t = "Najdi technickou místnost na oddělení B."
	elif g.has_item("cutters"):
		t = "Přestřihni řetěz na dveřích oddělení B (recepce)."
	elif g.has_flag("tried_chain"):
		t = "Najdi něco, čím přestřihneš řetěz. Zkus údržbu."
	elif g.has_flag("power_a"):
		t = "Vstupní dveře hlásí poruchu sítě. Spusť záložní generátor na oddělení B."
	elif g.has_flag("fuse_inserted"):
		t = "Zapni hlavní jistič v rozvaděči."
	elif g.has_item("fuse"):
		t = "Vlož pojistku do rozvaděče v sesterně."
	elif g.has_flag("exam_unlocked"):
		t = "Najdi náhradní pojistku ve vyšetřovně."
	elif g.has_flag("fusebox_checked"):
		if g.has_flag("read_note"):
			t = "Zjisti čtyřmístný kód k vyšetřovně (čas HHMM, na který nikdo nezapomene)."
		else:
			t = "Najdi náhradní pojistku. Prohledej sesternu."
	elif g.has_flag("nurse_unlocked"):
		t = "Najdi v sesterně rozvaděč."
	elif g.has_item("key"):
		t = "Odemkni sesternu."
	elif g.has_flag("tried_nurse_door"):
		t = "Najdi klíč od sesterny."
	elif g.has_flag("tried_exit"):
		t = "Obnov napájení dveří. Rozvaděč bývá v sesterně."
	elif g.has_flag("doors_closed"):
		t = "Vstupní dveře se zavřely. Zkus je otevřít."
	else:
		t = "Prohlédni pult recepce a zjisti, kdo zvonil z pokoje 104."
	g.set_objective(t)
