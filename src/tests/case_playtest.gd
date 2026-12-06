extends Node
## Průchod samostatným případem přes skutečnou scénu: hráč stojí na podlaze, míří
## běžným paprskem, mačká E, otevírá dveře, sbírá klíčové předměty, čte stopy,
## porovnává vzorek (nejdřív chybně), vyslýchá, podává chybný i správný závěr,
## ukládá a znovu načítá rozehraný spis.
## godot --headless --path src res://tests/case_playtest.tscn -- --level=1 --seed=5 [--order=reverse] [--cases=2]

const G := preload("res://scripts/cases/case_generator.gd")
const CaseFileScript := preload("res://scripts/cases/case_file.gd")

var game: Node
var fails: Array[String] = []
var log_lines: Array[String] = []


func _ready() -> void:
	var lvl := 1
	var seed_v := 5
	var reverse := false
	var cases := 1
	var codes: Array = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--level="): lvl = int(a.substr(8))
		elif a.begins_with("--seed="): seed_v = int(a.substr(7))
		elif a == "--order=reverse": reverse = true
		elif a.begins_with("--cases="): cases = int(a.substr(8))
		elif a.begins_with("--codes="): codes = a.substr(8).split(",")
	CaseFileScript.clear_save()
	var history := []
	var prev: Dictionary = {}
	for k in (codes.size() if not codes.is_empty() else cases):
		var c := G.from_code(codes[k]) if not codes.is_empty() else G.generate_new(lvl, seed_v + k * 101, history)
		history.append(G.signature(c))
		_say("=== SPIS %s  %s/%s  mapa %s  mechanismus %s  viník %s  místo %s" % [c["code"], c["family"], c["variant"], c["layout"], c["mechanism"],
			_pname(c, c["truth"]["person"]), c["truth"]["place"]])
		if not prev.is_empty():
			var why := G.similarity_reject(c, G.signature(prev))
			_say("různost vůči předchozímu: %s" % ("OK" if why == "" else "PORUŠENA – " + why))
		await _play(c, reverse)
		prev = c
	_say("PLAYTEST: " + ("PASS" if fails.is_empty() else "FAIL (%d)\n  %s" % [fails.size(), "\n  ".join(fails)]))
	var f := FileAccess.open("user://playtest_case.log", FileAccess.WRITE)
	f.store_string("\n".join(log_lines))
	get_tree().quit()


func _say(t: String) -> void:
	print(t)
	log_lines.append(t)


func _fail(t: String) -> void:
	fails.append(t)
	_say("  CHYBA: " + t)


func _pname(c: Dictionary, pid: String) -> String:
	for p: Dictionary in c["persons"]:
		if p["id"] == pid:
			return p["name"]
	return pid


func _start(c: Dictionary, save := {}) -> void:
	if is_instance_valid(game):
		game.queue_free()
		await get_tree().process_frame
	get_tree().paused = false
	if save.is_empty():
		CaseSession.pending_case = c
	else:
		CaseSession.pending_save = save
	game = load("res://scenes/case_game.tscn").instantiate()
	get_tree().root.add_child.call_deferred(game)
	await get_tree().process_frame
	var t := 0.0
	while not game._ready_done and t < 30.0:
		await get_tree().create_timer(0.25).timeout
		t += 0.25
	if not game._ready_done:
		_fail("scéna se nenačetla")
	else:
		for line: String in game.level.build_log:
			if line.begins_with("Málo místa"):
				_fail("%s: %s" % [game.file.c.get("code", ""), line])


func _press(action: String) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	Input.parse_input_event(ev)
	await get_tree().process_frame
	var up := InputEventAction.new()
	up.action = action
	up.pressed = false
	Input.parse_input_event(up)
	await get_tree().process_frame


## Najde místo na podlaze, odkud hráč na cíl dosáhne paprskem, a zamíří.
func _approach(target_node: Node3D, aim: Vector3) -> bool:
	var p: Player = game.player
	var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	for radius in [1.0, 1.35, 0.75, 1.7]:
		for k in 12:
			var ang := k * TAU / 12.0
			var stand := Vector3(aim.x + cos(ang) * radius, 0.0, aim.z + sin(ang) * radius)
			if not game._floor_ok(stand):
				continue
			p.global_position = stand
			p.velocity = Vector3.ZERO
			await get_tree().physics_frame
			var eye: Vector3 = p.cam.global_position
			var dir := (aim - eye).normalized()
			if eye.distance_to(aim) > Player.REACH - 0.05:
				continue
			p.rotation.y = atan2(-dir.x, -dir.z)
			p.head.rotation.x = asin(clampf(dir.y, -1, 1))
			await get_tree().physics_frame
			await get_tree().physics_frame
			var q := PhysicsRayQueryParameters3D.create(eye, eye + dir * Player.REACH, 1 | 2, [p.get_rid()])
			var hit: Dictionary = space.intersect_ray(q)
			if hit.is_empty():
				continue
			var n: Node = hit["collider"]
			while n != null and n != target_node:
				n = n.get_parent()
			if n == target_node and p._focus == target_node:
				return true
	return false


func _use(target_node: Node3D, aim: Vector3, label: String) -> bool:
	if not await _approach(target_node, aim):
		_fail("nelze zaměřit z podlahy: %s (ovládání %s, pauza %s, spis %s, sedí %s, prompt '%s')" % [label, game.player.controls_enabled, get_tree().paused, game.desk.visible, game._seated, game.player._focus_prompt])
		return false
	await _press("interact")
	await get_tree().create_timer(0.9).timeout
	return true


func _close_ui() -> void:
	for i in 3:
		if game.desk.visible:
			await _press("ui_cancel")
			await get_tree().create_timer(0.2).timeout
	if game._seated:
		await _press("interact")
		await get_tree().create_timer(0.9).timeout


func _open_door_between(a: String, b: String) -> void:
	var lv: CaseLevel = game.level
	for dn: String in lv.doors:
		if dn == "%s_%s" % [a, b] or dn == "%s_%s" % [b, a]:
			var d: HingedDoor = lv.doors[dn]
			if d.is_open:
				return
			var center: Vector3 = d.global_position + d.global_basis.x * 0.55 + Vector3(0, 1.1, 0)
			var was_locked := d.locked
			if await _use(d, center, "dveře " + dn):
				if was_locked and d.key_item != "" and not GameState.has_item(d.key_item) and not d.locked:
					_fail("zamčené dveře %s se otevřely bez klíče" % dn)
				if d.key_item != "" and GameState.has_item(d.key_item) and not d.is_open:
					await _press("interact")
					await get_tree().create_timer(0.9).timeout
			return


func _play(c: Dictionary, reverse: bool) -> void:
	GameState.inventory.clear()
	CaseFileScript.clear_save()
	await _start(c)
	if not game._ready_done:
		return
	var lv: CaseLevel = game.level
	var f = game.file
	if game.report.get("spawn_fallback", false):
		_fail("výchozí bod nebyl na volné podlaze")
	# pořadí místností podle dosažitelnosti (klíče se sbírají cestou)
	var plan: Dictionary = CaseLibrary.plan(c["layout"])
	var order := ["R"]
	var rooms_left: Array = (c["roles"] as Array).filter(func(r: String) -> bool: return not r in ["V", "R"])
	if reverse:
		rooms_left.reverse()
	# zamčené dveře před sebráním klíče musí zůstat zavřené
	for lk: Array in plan["links"]:
		if lk[2] != "" and lk[0] in c["roles"] and lk[1] in c["roles"]:
			var dn := "%s_%s" % [lk[0], lk[1]]
			if lv.doors.has(dn):
				var d: HingedDoor = lv.doors[dn]
				await _use(d, d.global_position + d.global_basis.x * 0.55 + Vector3(0, 1.1, 0), "zamčené " + dn)
				if d.is_open:
					_fail("dveře %s jdou otevřít bez předmětu" % dn)
				else:
					_say("  zamčené dveře %s odmítly vstup bez předmětu" % dn)
			break
	order.append_array(rooms_left)
	var visited := {"V": true}
	var used := 0
	var saved_mid := false
	var guard := 0
	while not order.is_empty() and guard < 40:
		guard += 1
		var r: String = order.pop_front()
		# najdi soused, přes který vedou dveře
		var via := ""
		for lk: Array in plan["links"]:
			if lk[0] == r and visited.has(lk[1]) or lk[1] == r and visited.has(lk[0]):
				via = lk[1] if lk[0] == r else lk[0]
				var need: String = lk[2]
				if need != "" and not GameState.has_item(need):
					via = ""
					continue
				break
		if via == "":
			order.append(r)
			continue
		await _open_door_between(via, r)
		visited[r] = true
		# klíčové předměty
		for it: String in lv.pickup_nodes:
			var pk = lv.pickup_nodes[it]
			if is_instance_valid(pk) and lv.role_at(pk.global_position) == r:
				if await _use(pk, pk.global_position + Vector3(0, 0.05, 0), "předmět " + it) and GameState.has_item(it):
					_say("  sebráno: %s" % it)
		for id: String in lv.evidence_nodes:
			var e: Dictionary = f.ev(id)
			if e["room"] != r or e["kind"] in ["terminal", "phone"]:
				continue
			var n = lv.evidence_nodes[id]
			var aim: Vector3 = n.global_position + Vector3(0, 0.05, 0)
			if e["kind"] == "seat":
				aim = n.global_position + Vector3(0, 0.6, 0)
			if await _use(n, aim, "stopa " + id):
				var wait := 0.0
				while not f.has(id) and wait < 3.0:
					await get_tree().create_timer(0.2).timeout
					wait += 0.2
				if not f.has(id):
					# Hráči se může stát, že během lekačky (otřes kamery) mine – zkusí to znovu.
					_say("  stopa %s: první stisk minul (otřes kamery při události), druhý pokus" % id)
					await _use(n, aim, "stopa %s (2. pokus)" % id)
					await get_tree().create_timer(1.0).timeout
				await _close_ui()
				if e["kind"] == "seat" and not game.report.get("seat_blocked", false):
					_fail("z místa svědka je vidět – paraván nezakrývá")
				if f.has(id):
					used += 1
				else:
					_fail("stopa %s se nezapsala" % id)
				# druhý pokus nesmí přidat další vzorek
				if e["kind"] == "sample":
					var before: int = f.found.size()
					await _use(n, aim, "opakovaný odběr")
					await _close_ui()
					if f.found.size() != before:
						_fail("opakovaný odběr přidal stopu")
		# uložení v půli a obnovení
		if not saved_mid and visited.size() >= 3:
			saved_mid = true
			game._autosave()
			var save := CaseFileScript.load_save()
			var n_found: int = f.found.size()
			var pos: Vector3 = game.player.global_position
			await _start(c, save)
			lv = game.level
			f = game.file
			if f.found.size() != n_found:
				_fail("po načtení nesouhlasí počet stop (%d vs %d)" % [f.found.size(), n_found])
			if game.player.global_position.distance_to(pos) > 0.6:
				_fail("po načtení nesouhlasí poloha hráče")
			for it: String in GameState.inventory:
				if lv.pickup_nodes.has(it) and is_instance_valid(lv.pickup_nodes[it]) and not lv.pickup_nodes[it].is_queued_for_deletion():
					_fail("sebraný předmět %s je po načtení znovu ve světě" % it)
			_say("  uloženo a znovu načteno: %d stop, poloha OK" % f.found.size())
	var total: int = (c["evidence"] as Array).filter(func(e: Dictionary) -> bool: return not e["kind"] in ["terminal", "phone"]).size()
	_say("  nalezeno %d z %d stop" % [f.found_evidence().size(), total])
	if f.found_evidence().size() < total:
		_fail("nenalezeny všechny stopy")
	# laboratoř přes terminál: nejprve chybná karta
	var term = lv.evidence_nodes["terminal"]
	if await _use(term, term.global_position + Vector3(0, 0.97, 0), "terminál"):
		if not game.desk.visible or game.desk.mode != "terminal":
			_fail("terminál neotevřel laboratoř")
		for e: Dictionary in f.found_evidence():
			if e["kind"] != "sample":
				continue
			var owner: String = e.get("sample_of", "victim")
			var wrong: String = c["persons"][0]["id"] if owner != c["persons"][0]["id"] else c["persons"][1]["id"]
			var r1: Dictionary = f.lab_compare(e["id"], wrong)
			var r2: Dictionary = f.lab_compare(e["id"], owner)
			_say("  laboratoř: chybná karta → %s" % r1["text"])
			_say("  laboratoř: správná karta → %s" % r2["text"])
			if r1["ok"] or not r2["ok"]:
				_fail("laboratoř vyhodnotila porovnání špatně")
		await _close_ui()
	# výslech přes služební linku
	var ph = lv.evidence_nodes["linka"]
	if await _use(ph, ph.global_position + Vector3(0, 0.1, 0.05), "služební linka"):
		for p: Dictionary in f.known_persons():
			f.hear(p["id"])
			for fu: Dictionary in p.get("followups", []).slice(0, 1):
				if f.has(fu["evidence"]):
					_say("  výslech %s k „%s“: %s" % [p["name"], f.ev(fu["evidence"])["title"], f.ask(p["id"], fu["evidence"])])
		await _close_ui()
	await _protocol_checks(c, f)


## Závěrečný protokol: koncept bez vyhodnocení, smíšený protokol, chybějící opora,
## alternativní kombinace, obvinění nevinného, odchod dveřmi a archiv.
func _protocol_checks(c: Dictionary, f) -> void:
	var t: Dictionary = c["truth"]
	var all_ids: Array = f.known_for_solver().map(func(e: Dictionary) -> String: return e["id"])
	# koncept na terminálu nic neprozradí
	f.set_draft("who", t["person"])
	if f.solved or not f.result.is_empty():
		_fail("koncept protokolu vyhodnotil spis")
	# uložení konceptu přežije save/load
	game._autosave()
	var re = CaseFileScript.from_dict(CaseFileScript.load_save())
	if re.draft["who"] != t["person"]:
		_fail("koncept protokolu se neuložil")
	# 1) smíšený protokol: kdo správně, místo chybně, čas prázdný, spor správně
	var wrong_place := ""
	for pl: String in c["places"]:
		if pl != t["place"]:
			wrong_place = pl
	var g: Dictionary = f.evaluate(t["person"], wrong_place, "", t["dispute"], all_ids)["result"]
	var states := (g["dims"] as Array).map(func(d: Dictionary) -> String: return d["state"])
	_say("  smíšený protokol → %s" % " | ".join(states))
	for d: Dictionary in g["dims"]:
		_say("    %s: %s – %s" % [d["name"], d["state"], d["why"]])
	if states != [f.ST_OK, f.ST_WRONG, f.ST_EMPTY, f.ST_OK]:
		_fail("smíšený protokol vyhodnocen špatně: %s" % str(states))
	# 2) správné odpovědi, ale chybí opora osoby (jen jeden podklad)
	var g2: Dictionary = f.evaluate(t["person"], t["place"], t["window"], t["dispute"], all_ids.slice(0, 1))["result"]
	_say("  správně bez opory → %s: %s" % [g2["dims"][0]["state"], g2["dims"][0]["why"]])
	if g2["dims"][0]["state"] != f.ST_WEAK:
		_fail("osoba bez opory nebyla označena „chybí opora“")
	# 3) jen krevní stopa u osoby
	if f.has("vzorek"):
		var g3: Dictionary = f.evaluate(t["person"], t["place"], t["window"], t["dispute"], ["vzorek"])["result"]
		if g3["dims"][0]["state"] == f.ST_OK:
			_fail("krevní stopa sama doložila osobu")
	# 4) alternativní platná kombinace: vynechat podklad, který není rozhodující
	var dec0: Array = f.decisive(0)
	var alt := ""
	for e: Dictionary in f.known_for_solver():
		var person_fact := false
		for fa: Dictionary in e["facts"]:
			if fa["t"] in G.PERSON_FACTS:
				person_fact = true
		if person_fact and not e["id"] in dec0:
			alt = e["id"]
			break
	if alt != "":
		var g4: Dictionary = f.evaluate(t["person"], t["place"], t["window"], t["dispute"], all_ids.filter(func(x: String) -> bool: return x != alt))["result"]
		_say("  alternativní kombinace (bez „%s“) → %s" % [f.ev(alt)["title"], g4["dims"][0]["state"]])
		if g4["dims"][0]["state"] != f.ST_OK:
			_fail("alternativní platná kombinace nebyla uznána")
	# 5) obvinění nevinného → vysvětlení alibi / konkrétního podkladu
	var wrong_p := ""
	for e: Dictionary in c["evidence"]:
		for fa: Dictionary in e["facts"]:
			if fa["t"] == "suspicion":
				wrong_p = fa["person"]
	if wrong_p == "":
		wrong_p = c["persons"][0]["id"] if c["persons"][0]["id"] != t["person"] else c["persons"][1]["id"]
	var g5: Dictionary = f.evaluate(wrong_p, t["place"], t["window"], t["dispute"], all_ids)["result"]
	_say("  obvinění nevinného (%s) → %s" % [_pname(c, wrong_p), g5["dims"][0]["why"]])
	if g5["dims"][0]["state"] != f.ST_WRONG or not String(g5["dims"][0]["why"]).contains("„"):
		_fail("obvinění nevinného nevysvětleno konkrétním podkladem")
	if f.solved:
		f.solved = false
	# 6) skutečný odchod: dveře vestibulu → dialog → Esc, Upravit, Odevzdat
	f.draft = {"who": t["person"], "place": t["place"], "window": t["window"], "dispute": "", "support": all_ids.duplicate()}
	var ex: Node3D = null
	for ch in game.level.get_children():
		if ch is StaticBody3D and ch.has_method("interact") and ch.get_script() == load("res://scripts/cases/case_exit.gd"):
			ex = ch
	if ex == null:
		_fail("chybí východ ve vestibulu")
		return
	if not await _use(ex, ex.global_position, "východ"):
		return
	var dlg = game._exit_dialog
	if not dlg.visible:
		_fail("východ neotevřel rozhodnutí")
		return
	await get_tree().create_timer(0.35).timeout
	await _press("interact")
	if not dlg.visible:
		_fail("opakované E zavřelo rozhodnutí")
	await _press("ui_cancel")
	await get_tree().create_timer(0.2).timeout
	if dlg.visible or get_tree().paused or not game.player.controls_enabled:
		_fail("Esc u východu nevrátil ovládání")
	else:
		_say("  východ: Esc = Zůstat, ovládání obnoveno")
	await _use(ex, ex.global_position, "východ 2")
	await get_tree().create_timer(0.35).timeout
	dlg._choose("edit")
	await get_tree().process_frame
	if not game.desk.visible or game.desk._tab != "zaver":
		_fail("Upravit protokol neotevřel koncept")
	else:
		_say("  východ: Upravit protokol otevřel koncept (%d ze 4)" % f.draft_filled())
	f.set_draft("dispute", t["dispute"])
	await _close_ui()
	await get_tree().create_timer(0.2).timeout
	await _use(ex, ex.global_position, "východ 3")
	await get_tree().create_timer(0.35).timeout
	dlg._set_confirm(true)
	dlg._choose("submit")
	dlg._choose("submit")   # dvojklik nesmí odevzdat dvakrát
	await get_tree().create_timer(0.3).timeout
	var res: Dictionary = game.report.get("submitted", {})
	if res.is_empty() or not game._result.visible:
		_fail("odevzdání nezobrazilo výsledek")
		return
	_say("  odevzdáno → %d ze 4 doloženo, archiv %s" % [int(res["ok"]), "OK" if game.report.get("archive_ok", false) else "SELHAL"])
	if int(res["ok"]) != 4:
		_fail("plně doložený protokol nedostal 4 ze 4")
	if CaseFileScript.has_save():
		_fail("po odevzdání zůstala rozehraná pozice")
	var hits := CaseSession.archive().filter(func(x: Dictionary) -> bool: return x.get("run_id", "") == f.run_id)
	if hits.size() != 1 or (hits[0]["result"] as Dictionary).is_empty():
		_fail("výsledek není v archivu")
	_say("  rozhodný rozpor: " + c["decisive"])


## Dva podklady z různých pramenů, z nichž aspoň jeden určuje osobu.
func _support(c: Dictionary, f) -> Array:
	var out := []
	var origins := {}
	for e: Dictionary in f.found_evidence():
		for fa: Dictionary in e["facts"]:
			if fa["t"] in G.PERSON_FACTS and not origins.has(e["origin"]):
				origins[e["origin"]] = true
				out.append(e["id"])
				break
		if out.size() >= 2:
			break
	return out
