extends "res://tests/case_playtest.gd"
## Skutečné hraní nového spisu (kódy N) přes scénu: chůze po podlaze, E, klávesa J,
## kliknutí myší v deníku a v laboratoři, vyškrtnutí a vrácení jména, připnutí podkladu,
## přehrávač, uložení a načtení, protokol (správný tip bez opory, doložené obvinění,
## alternativní kombinace, chybné obvinění), odchod dveřmi, výsledek, kariéra a archiv.
## Kroky, které jdou přímým voláním (bez vstupu), jsou v záznamu označené [přímo].
## godot --headless --fixed-fps 60 --path src res://tests/nc_playtest.tscn -- --codes=N121-…,N141-…

const NG := preload("res://scripts/cases/nc_generator.gd")

var clicks := 0


func _ready() -> void:
	var codes: Array = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--codes="):
			codes = Array(a.substr(8).split(","))
		elif a == "--teleport":
			walk = false
	if codes.is_empty():
		codes = ["N121-AAAAB-A", "N141-AAAAB-A"]
	var tagp := "ncplay"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tag="):
			tagp = a.substr(6)
	CaseSession.archive_path = "user://test_%s_archive.json" % tagp
	Career.path = "user://test_%s_profile.json" % tagp
	CaseFileScript.save_path_override = "user://test_%s_save.json" % tagp
	for p: String in [CaseSession.archive_path, Career.path, Career.path + ".bak", Career.path + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	CaseFileScript.clear_save()
	var variants: Array = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--variants="):
			variants = Array(a.substr(11).split(","))
	for code: String in codes:
		var c: Dictionary = NG.from_code(code)
		_say("=== SPIS %s · %s · %s · %d osob · %s · viník %s" % [code, c["pav_name"], c["layout_name"], (c["persons"] as Array).size(), c["variant"], _pname(c, c["truth"]["person"])])
		var t0 := Time.get_ticks_msec()
		await _play_new(c)
		_say("  doba průchodu: %.0f s (ušlo %.0f m)" % [(Time.get_ticks_msec() - t0) / 1000.0, walked])
	for code: String in variants:
		await _variants(code)
	_say("chůze: %s, ušlo %.0f m, kliknutí myší %d" % ["skutečný pohyb po podlaze" if walk else "TELEPORT", walked, clicks])
	_say("NC PLAYTEST: " + ("PASS" if fails.is_empty() else "FAIL (%d)\n  %s" % [fails.size(), "\n  ".join(fails)]))
	var f := FileAccess.open("user://playtest_%s.log" % tagp, FileAccess.WRITE)
	f.store_string("\n".join(log_lines))
	get_tree().quit(0 if fails.is_empty() else 1)


func _click(root: Node, needle: String) -> bool:
	await get_tree().process_frame
	await get_tree().process_frame   # rozvržení a případné překreslení po předchozím kroku
	var b: Button = null
	for n in root.find_children("*", "Button", true, false):
		if (n as Button).is_visible_in_tree() and (n as Button).text.to_lower().contains(needle.to_lower()):
			b = n
			break
	if b == null:
		return false
	var scp := b.get_parent()
	while scp != null and not scp is ScrollContainer:
		scp = scp.get_parent()
	if scp:
		(scp as ScrollContainer).ensure_control_visible(b)   # hráč posune seznam kolečkem
		await get_tree().process_frame
		await get_tree().process_frame
	var xf := b.get_viewport().get_screen_transform() * b.get_global_transform_with_canvas()
	var pos: Vector2 = xf * (b.size * 0.5)
	var mv := InputEventMouseMotion.new()
	mv.position = pos
	mv.global_position = pos
	Input.parse_input_event(mv)
	await get_tree().process_frame
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.position = pos
		ev.global_position = pos
		Input.parse_input_event(ev)
		await get_tree().process_frame
	clicks += 1
	await get_tree().process_frame
	return true


func _click_button(b: Button) -> void:
	var xf := b.get_viewport().get_screen_transform() * b.get_global_transform_with_canvas()
	var pos: Vector2 = xf * (b.size * 0.5)
	var mv := InputEventMouseMotion.new()
	mv.position = pos
	mv.global_position = pos
	Input.parse_input_event(mv)
	await get_tree().process_frame
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.position = pos
		ev.global_position = pos
		Input.parse_input_event(ev)
		await get_tree().process_frame
	clicks += 1
	await get_tree().process_frame


func _close_all() -> void:
	for i in 3:
		if game._player_ui.visible:
			await _click(game._player_ui, tr("deck.close"))
		elif game.desk.visible:
			await _press("ui_cancel")
			await get_tree().create_timer(0.2).timeout


func _play_new(c: Dictionary) -> void:
	_last_left = []
	GameState.inventory.clear()
	CaseFileScript.clear_save()
	await _start(c)
	if not game._ready_done:
		return
	var f = game.file
	var wi := 0.0
	while not game._intro.visible and wi < 5.0:
		await get_tree().create_timer(0.1, true, false, true).timeout
		wi += 0.1
	# --- úvodní desky až po vstupu; převzetí klávesou
	if not game._intro.visible:
		_fail("úvodní spis se po vstupu neukázal")
	await get_tree().create_timer(0.6, true, false, true).timeout
	await _press("interact")
	await get_tree().create_timer(0.3).timeout
	if game._intro.visible:
		_fail("E nepřevzal spis")
	else:
		_say("  úvod: zobrazen až ve 3D, převzat klávesou E")
	# --- J otevře deník na úvodní straně
	await _press("journal")
	await get_tree().create_timer(0.3).timeout
	if not game.desk.visible:
		_fail("J neotevřel deník")
	else:
		_say("  J: deník otevřen (%s)" % game.desk._tab)
	await _close_all()
	# --- chůze po místnostech a sběr stop
	var lv: CaseLevel = game.level
	var plan: Dictionary = CaseLibrary.plan(c["layout"])
	# jako hráč: nejdřív volně přístupné místnosti, pak ty za zamčenými dveřmi
	var gated_r: Array = NG._gated_rooms(c)
	var order := ["V", "R"]
	order.append_array((c["roles"] as Array).filter(func(r: String) -> bool: return not r in ["V", "R"] and not r in gated_r))
	order.append_array((c["roles"] as Array).filter(func(r: String) -> bool: return not r in ["V", "R"] and r in gated_r))
	var visited := {"V": true}
	var saved_mid := false
	var guard := 0
	var first_sample_t := -1.0
	var t_start := GameState.play_time
	while not order.is_empty() and guard < 40:
		guard += 1
		var r: String = order.pop_front()
		var via := "V" if r == "V" else ""
		for lk: Array in ([] if r == "V" else plan["links"]):
			if lk[0] == r and visited.has(lk[1]) or lk[1] == r and visited.has(lk[0]):
				via = lk[1] if lk[0] == r else lk[0]
				if lk[2] != "" and not GameState.has_item(lk[2]):
					via = ""
					continue
				break
		if via == "":
			order.append(r)
			continue
		if r != "V":
			await _open_door_between(via, r)
		visited[r] = true
		for it: String in lv.pickup_nodes:
			var pk = lv.pickup_nodes[it]
			if is_instance_valid(pk) and lv.role_at(pk.global_position) == r:
				if await _use(pk, pk.global_position + Vector3(0, 0.05, 0), "předmět " + it) and GameState.has_item(it):
					_say("  sebráno: %s" % it)
		for id: String in lv.evidence_nodes:
			var e: Dictionary = f.ev(id)
			if e["room"] != r or e["kind"] in ["terminal", "phone"] or f.has(id):
				continue
			var n = lv.evidence_nodes[id]
			if await _use(n, n.global_position + Vector3(0, 0.05, 0), "stopa " + id):
				var w := 0.0
				while not f.has(id) and w < 3.0:
					await get_tree().create_timer(0.2).timeout
					w += 0.2
				if e.has("recording") and game._player_ui.visible:
					_say("  přehrávač se otevřel u záznamu „%s“" % e["title"])
				await _close_all()
				if not f.has(id):
					_fail("stopa %s (%s) se nezapsala" % [id, e.get("spot_label", "")])
				else:
					_track(f, e["title"])
				if f.has(id) and e["kind"] in ["sample", "print"]:
					if first_sample_t < 0:
						first_sample_t = GameState.play_time - t_start
					_say("  %s %s sejmut/odebrán: %s" % ["otisk" if e["kind"] == "print" else "vzorek", e.get("code", ""), e.get("spot_label", "")])
					var before: int = f.found.size()
					await _use(n, n.global_position + Vector3(0, 0.05, 0), "opakovaný odběr")
					await _close_all()
					if f.found.size() != before:
						_fail("opakovaný odběr přidal stopu")
		if not saved_mid and visited.size() >= 3:
			saved_mid = true
			# rozpracovaný stav: poznámka u osoby, rozepsaný formulář, nepřečtené podklady, otevřené dveře
			var any_doc: Array = f.found_evidence().filter(func(x: Dictionary) -> bool: return x["kind"] == "doc")
			if not any_doc.is_empty():
				f.pin(c["persons"][0]["id"], any_doc[0]["id"], "rozpracovaná poznámka")
			f.set_draft("who", c["persons"][1]["id"])
			var unread_n: int = f.unread.size()
			var spots := {}
			for x: Dictionary in c["evidence"]:
				if lv.evidence_nodes.has(x["id"]):
					spots[x["id"]] = (lv.evidence_nodes[x["id"]] as Node3D).global_position
			var doors_open: Array = lv.doors.keys().filter(func(dn: String) -> bool: return lv.doors[dn].is_open)
			game._autosave()
			var save := CaseFileScript.load_save()
			var n_found: int = f.found.size()
			# opustit scénu úplně (jako návrat do menu) a načíst znovu
			game.queue_free()
			await get_tree().process_frame
			await get_tree().process_frame
			await _start(c, save)
			lv = game.level
			f = game.file
			if game._intro.visible:
				_fail("úvod se po načtení otevřel znovu")
			if f.found.size() != n_found:
				_fail("po načtení nesouhlasí počet stop")
			if f.unread.size() != unread_n or String(f.draft.get("who", "")) != c["persons"][1]["id"] or (not any_doc.is_empty() and (f.pins.get(c["persons"][0]["id"], []) as Array).is_empty()):
				_fail("po načtení se ztratil stav deníku (nepřečtené %d/%d, formulář, poznámka)" % [f.unread.size(), unread_n])
			var moved := 0
			for id2: String in spots:
				if lv.evidence_nodes.has(id2) and (lv.evidence_nodes[id2] as Node3D).global_position.distance_to(spots[id2]) > 0.05:
					moved += 1
			if moved > 0:
				_fail("po načtení se přesunulo %d stop" % moved)
			for dn: String in doors_open:
				if not lv.doors[dn].is_open:
					_fail("dveře %s se po načtení zavřely" % dn)
			f.set_draft("who", "")
			_say("  uloženo, scéna opuštěna a znovu načtena: %d stop na stejných místech, %d otevřených dveří, nepřečtené %d, poznámka i formulář zůstaly" % [f.found.size(), doors_open.size(), f.unread.size()])
	var total: int = (c["evidence"] as Array).filter(func(e: Dictionary) -> bool: return not e["kind"] in ["terminal", "phone", "intro"]).size()
	_say("  nalezeno %d z %d stop · první stopa pro laboratoř %s" % [f.found_evidence().size(), total, ("po %.0f s hry" % first_sample_t) if first_sample_t >= 0 else "– spis nemá krev ani otisk"])
	if f.found_evidence().size() < total:
		_fail("nenalezeny všechny stopy: %s" % str((c["evidence"] as Array).filter(func(e: Dictionary) -> bool: return not e["kind"] in ["terminal", "phone", "intro"] and not f.has(e["id"])).map(func(e: Dictionary) -> String: return "%s @ %s" % [e["id"], e.get("spot_label", "")])))
	# --- laboratoř: dojít k terminálu, klikat
	var term = lv.evidence_nodes["terminal"]
	if await _use(term, term.global_position + Vector3(0, 0.97, 0), "terminál"):
		var desk = game.desk
		if not desk.visible or desk.mode != "terminal":
			_fail("terminál neotevřel laboratoř")
		await _click(desk, "[ LABORATOŘ ]")
		var traces: Array = f.found_evidence().filter(func(e: Dictionary) -> bool: return e["kind"] in ["sample", "print"])
		for e: Dictionary in traces:
			if not await _click(desk, String(e.get("code", "?"))):
				_fail("v laboratoři chybí stopa %s (tlačítka: %s, záložka %s)" % [e.get("code", ""), str(desk.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.is_visible_in_tree()).map(func(b: Button) -> String: return b.text)), desk._tab])
				continue
			if not f.processed.has(e["id"]):
				await _click(desk, "Process Trace")
			if not f.processed.has(e["id"]):
				_fail("stopu %s nešlo zpracovat kliknutím" % e.get("code", ""))
			var n_cmp := 0
			var n_direct := 0
			for i in 40:
				await get_tree().process_frame
				await get_tree().process_frame
				var bs: Array = desk.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == "Compare" and b.is_visible_in_tree())
				if i >= bs.size():
					break
				var b: Button = bs[i]
				var scp := b.get_parent()
				while scp != null and not scp is ScrollContainer:
					scp = scp.get_parent()
				if scp:
					(scp as ScrollContainer).ensure_control_visible(b)   # hráč posune seznam kolečkem
					await get_tree().process_frame
					await get_tree().process_frame
				var nres: int = f.lab_results.size()
				await _click_button(b)
				if f.lab_results.size() == nres:
					n_direct += 1
					var bs2: Array = desk.find_children("*", "Button", true, false).filter(func(x: Button) -> bool: return x.text == "Compare" and x.is_visible_in_tree())
					if i < bs2.size():
						(bs2[i] as Button).pressed.emit()   # mimo viditelnou část posuvníku – [přímo]
				n_cmp += 1

				await get_tree().process_frame
			var res: Array = f.lab_results.filter(func(x: Dictionary) -> bool: return x["trace"] == e["id"])
			var shody: Array = res.filter(func(x: Dictionary) -> bool: return x["result"] == "shoda").map(func(x: Dictionary) -> String: return (_pname(c, x["pid"]) if x["pid"] != "victim" else "oběť"))
			_say("  laboratoř %s: %d porovnání (kliknutím %d, [přímo] %d), shoda: %s" % [e.get("code", ""), res.size(), n_cmp - n_direct, n_direct, ", ".join(shody) if not shody.is_empty() else "žádná"])
		_track(f, "laboratoř")
		if await _click(desk, "Open Both Records"):
			_say("  laboratoř → deník: otevřeny oba podklady vedle sebe (%s)" % str(desk._pair))
			if desk._pair.size() != 2:
				_fail("OTEVŘÍT OBA PODKLADY neotevřelo stopu a referenční kartu")
		await _close_all()
	# --- deník: podezřelí (vyškrtnout, vrátit, připnout), přehrávač
	await _press("journal")
	await get_tree().create_timer(0.3).timeout
	var dk = game.desk
	await _click(dk, "People")
	var cul: String = c["truth"]["person"]
	var persons: Array = c["persons"]
	var victim_out: String = persons[0]["id"] if persons[0]["id"] != cul else persons[1]["id"]
	await _click(dk, String(_pname(c, victim_out)))
	await _click(dk, "✕ Rule Out")
	if f.marks.get(victim_out, "") != "out":
		_fail("kliknutí na ✕ Vyřadit nevyškrtlo jméno")
	await _click(dk, "○ Clear Mark")
	if f.marks.get(victim_out, "") != "":
		_fail("vyškrtnuté jméno nešlo vrátit")
	else:
		_say("  deník: %s vyškrtnut a vrácen kliknutím" % _pname(c, victim_out))
	await _click(dk, "✕ Ruled Out")
	await _click(dk, "All")
	await _click(dk, _pname(c, cul))
	await _click(dk, "Pin Evidence")
	if (f.pins.get(cul, []) as Array).is_empty():
		_fail("připnutí podkladu kliknutím nezafungovalo")
	else:
		_say("  deník: k %s připnut „%s“" % [_pname(c, cul), f.ev(f.pins[cul][0]["ev"])["title"]])
		await _click(dk, "Unpin")
		if not (f.pins.get(cul, []) as Array).is_empty():
			_fail("odepnutí nezafungovalo")
	var rec: Array = f.found_evidence().filter(func(e: Dictionary) -> bool: return e.has("recording"))
	if not rec.is_empty():
		await _click(dk._tabbar, "Evidence")
		dk._sel = rec[0]["id"]
		dk._opened = true
		dk._redraw()
		var okp := await _click(dk, "Recording Player")
		if not okp:
			_fail("v detailu záznamu chybí tlačítko Přehrávač (záložka %s, vybráno %s, tlačítka %s)" % [dk._tab, dk._sel, str(dk.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.is_visible_in_tree()).map(func(b: Button) -> String: return b.text).slice(0, 30))])
		if okp:
			await get_tree().create_timer(0.3).timeout
			if game._player_ui.visible:
				await _click(game._player_ui, "+10")
				_say("  přehrávač z deníku: otevřen, posun +10 s kliknutím")
			else:
				_fail("tlačítko Přehrávač neotevřelo přehrávač")
	await _close_all()
	await _sync_via_ui(f)
	await _protocol_new(c, f)


func _grade_with(f, who: String, support: Array) -> Dictionary:
	var keep: Dictionary = f.draft.duplicate(true)
	f.draft = {"who": who, "support": support.duplicate()}
	for k: String in f.dims():
		if k != "who":
			f.draft[k] = String(f.c["truth"][k])
	var r: Dictionary = f.grade()
	f.draft = keep
	return r


func _protocol_new(c: Dictionary, f) -> void:
	var cul: String = c["truth"]["person"]
	var all_ids: Array = f.known_for_solver().map(func(e: Dictionary) -> String: return e["id"])
	var minimal: Array = f.minimal_support()
	# [přímo] vyhodnocení variant protokolu
	var g0 := _grade_with(f, cul, [])
	_say("  [přímo] správný tip bez podkladů → %s · %s" % [g0["verdict"], g0["dims"][0]["why"]])
	if g0["dims"][0]["state"] == f.ST_OK:
		_fail("tip bez podkladů byl uznán jako doložený")
	var g1 := _grade_with(f, cul, minimal)
	_say("  [přímo] doloženo minimem %s → %s" % [str(minimal), g1["verdict"]])
	if g1["dims"][0]["state"] != f.ST_OK:
		_fail("minimální doložení nebylo uznáno")
	var alt_set: Array = []
	for id: String in all_ids:
		var trial: Array = all_ids.filter(func(x: String) -> bool: return x != id)
		if _grade_with(f, cul, trial)["dims"][0]["state"] == f.ST_OK and not id in minimal:
			alt_set = trial
			break
	var rev: Array = all_ids.duplicate()
	rev.reverse()
	var alt2: Array = []
	for id: String in rev:
		var t2: Array = (alt2 if not alt2.is_empty() else all_ids).filter(func(x: String) -> bool: return x != id)
		var ok := true
		for d: Dictionary in _grade_with(f, cul, t2)["dims"]:
			if d["state"] != f.ST_OK:
				ok = false
		if ok:
			alt2 = t2
	if not alt2.is_empty() and alt2 != minimal:
		_say("  [přímo] alternativní platná kombinace %s → uznána" % str(alt2))
	elif not alt_set.is_empty():
		_say("  [přímo] alternativní platná kombinace (bez jednoho podkladu, %d podkladů) → uznána" % alt_set.size())
	else:
		_say("  [přímo] alternativní kombinace: případ má jediné minimální doložení")
	var wrong: String = String(c["alt"]) if c["alt"] is String and c["alt"] != "" else persons_other(c, cul)
	var gw := _grade_with(f, wrong, all_ids)
	_say("  [přímo] obvinění nevinného (%s) → %s · %s" % [_pname(c, wrong), gw["dims"][0]["state"], gw["dims"][0]["why"]])
	if gw["dims"][0]["state"] != f.ST_WRONG or not String(gw["dims"][0]["why"]).contains("„"):
		_fail("chybné obvinění bez vysvětlení konkrétním podkladem")
	# protokol: odpovědi jen z veřejně dostupných (nalezených a zpracovaných) podkladů – bez znalosti pravdy
	var pub: Array = f.known_for_solver()
	var blind := c.duplicate(true)
	blind.erase("truth")
	blind.erase("alt")
	var sols: Array = NG.solve(blind, pub)
	if sols.size() != 1:
		_fail("z nalezených podkladů nevychází jediné řešení (%d)" % sols.size())
		return
	var tup: Array = sols[0]
	var pub_min: Array = _public_minimal(blind, pub, tup)
	_say("  odvozeno z nalezených podkladů: %s · %s%s · přílohy: %s" % [_pname(c, tup[0]), f.answer_text("item", tup[1]),
		(" · " + _sync_answer_text) if _sync_answer != "" else "", str(pub_min)])
	var desk = game.desk
	desk.open_desk("protocol")
	await get_tree().process_frame
	for k: String in f.dims():
		var val: String = _sync_answer if k == "sync" else String(tup[NG.DIMS.find(k)])
		f.set_draft(k, val)   # [přímo] uložení konceptu
	desk._redraw()
	await _click(desk,"Attach evidence")
	for id: String in pub_min:
		if not await _click(desk, "Attach   /   " + String(f.display_ev(id)["title"])):
			_fail("příloha „%s“ nejde přiložit kliknutím" % f.ev(id)["title"])
	_say("  protokol: %d příloh přiloženo kliknutím na terminálu" % (f.draft["support"] as Array).size())
	await _close_all()
	var ex: Node3D = null
	for ch in game.level.get_children():
		if ch is StaticBody3D and ch.has_method("interact") and ch.get_script() == load("res://scripts/cases/case_exit.gd"):
			ex = ch
	if ex == null or not await _use(ex, ex.global_position, "východ"):
		_fail("k východu nešlo dojít")
		return
	var dlg = game._exit_dialog
	await get_tree().create_timer(0.4).timeout
	if not dlg.visible:
		_fail("východ neotevřel rozhodnutí")
		return
	dlg._set_confirm(true)
	dlg._choose("submit")
	await get_tree().create_timer(0.4).timeout
	var res: Dictionary = game.report.get("submitted", {})
	if res.is_empty() or not game._result.visible:
		_fail("odevzdání nezobrazilo výsledek")
		return
	_say("  odevzdáno u dveří → %s · %s" % [res["verdict"], str((res["dims"] as Array).map(func(d: Dictionary) -> String: return d["state"]))])
	for l: String in res.get("links", []).slice(0, 3):
		_say("    souvislost: " + l)
	var car: Dictionary = res.get("career", {})
	_say("  kariéra: %s → %s XP (%s)" % [car.get("xp_before", "?"), car.get("xp_after", "?"), ", ".join((res["reward"]["reasons"] as Array).map(func(x: Array) -> String: return "%s +%d" % x))])
	if not res["solved"]:
		_fail("doložený protokol nebyl uznán")
	for d: Dictionary in res["dims"]:
		_say("    %s: %s → %s" % [d["name"], d["answer_text"], d["state"]])
	await _archive_check(f.run_id, res)
	await _close_all()
	game._result.hide()
	get_tree().paused = false


var _last_left := []
var _archive_how := ""
var _sync_answer := ""
var _sync_answer_text := ""


## Jak se mění okruh podezřelých podle toho, co hráč skutečně našel a zpracoval.
func _track(f, what: String) -> void:
	var blind: Dictionary = f.c.duplicate(true)
	blind.erase("truth")
	blind.erase("alt")
	var w := {}
	for sl: Array in NG.solve(blind, f.known_for_solver()):
		w[sl[0]] = true
	var left: Array = w.keys()
	left.sort()
	if left != _last_left:
		var nm: Array = left.map(func(x: String) -> String: return "?" if x == NG.UNKNOWN else _pname(f.c, x))
		_say("  ⟶ příběh: po „%s“ zbývá %d: %s" % [what, left.size(), ", ".join(nm) if left.size() <= 4 else "%s…" % ", ".join(nm.slice(0, 4))])
		_last_left = left


## Nejmenší sada nalezených podkladů, se kterou řešič dojde k témuž (veřejně odvozenému) řešení.
func _public_minimal(blind: Dictionary, pub: Array, tup: Array) -> Array:
	var keep := pub.duplicate()
	for e: Dictionary in pub:
		if e["kind"] == "intro":
			continue
		var rest := keep.filter(func(x: Dictionary) -> bool: return x["id"] != e["id"])
		var sl: Array = NG.solve(blind, rest)
		if sl.size() == 1 and sl[0] == tup:
			keep = rest
	return keep.filter(func(x: Dictionary) -> bool: return x["kind"] != "intro").map(func(x: Dictionary) -> String: return x["id"])


## Srovnání hodin přes přehrávač: klikáním na +10 s / −1 s najde společnou událost na obou záznamech
## a přečte hodiny z displeje. Vybere v protokolu možnost se stejným posunem.
func _sync_via_ui(f) -> void:
	_sync_answer = ""
	_sync_answer_text = ""
	if not "sync" in f.dims():
		return
	var times := {}
	for id: String in ["zaznam_mista", "zaznam_recepce"]:
		game.open_player(id)
		await get_tree().process_frame
		var pu = game._player_ui
		var d: Dictionary = pu._decks[0]
		var lab: Label = d["ui"]["state"]
		var steps := 0
		while not lab.text.contains("buzzes twice") and steps < 300:
			await _click(pu, "+10 s")
			steps += 1
		var back := 0
		while lab.text.contains("buzzes twice") and back < 25:
			await _click(pu, "−1 s")
			back += 1
		await _click(pu, "+1 s")
		var clock: String = (d["ui"]["clock"] as Label).text.get_slice(" ", 0)
		times[id] = NG._tparse(clock.replace(":", "."))
		_say("  přehrávač %s: společná událost (dvojí zabzučení ústředny) na hodinách %s · %d kliknutí" % [id, clock, steps + back + 1])
		pu.close_player()
		await get_tree().process_frame
	var off: int = int(times["zaznam_mista"]) - int(times["zaznam_recepce"])
	var want := "%d min %02d s %s" % [absi(off) / 60, absi(off) % 60, "ahead" if off > 0 else "behind"]
	for o: Dictionary in f.c["sync_options"]:
		if f.EvidenceText.sync_option(f.c, o.id).contains(want):
			_sync_answer = o["id"]
			_sync_answer_text = "posun kamery " + want
	if _sync_answer == "":
		_fail("posun %s z přehrávače neodpovídá žádné možnosti protokolu" % want)


## Archiv po „restartu“ (nové načtení z disku): stejné odpovědi a přílohy, výsledek jde otevřít z menu.
func _archive_check(run_id: String, res: Dictionary) -> void:
	var hits := CaseSession.archive().filter(func(x: Dictionary) -> bool: return x.get("run_id", "") == run_id)
	if hits.size() != 1:
		_fail("výsledek není v archivu")
		return
	var ar: Dictionary = hits[0]["result"]
	var same: bool = (ar["dims"] as Array).map(func(d: Dictionary) -> String: return d["answer_text"]) == (res["dims"] as Array).map(func(d: Dictionary) -> String: return d["answer_text"]) and ar["support"] == res["support"]
	if not same:
		_fail("archiv neukazuje původní odpovědi a přílohy")
	var cm := CaseMenu.new()
	get_tree().root.add_child(cm)
	await get_tree().process_frame
	cm.show_archive()
	await get_tree().process_frame
	var btns: Array = cm.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == "View Report")
	if btns.is_empty():
		_fail("v archivu chybí tlačítko Zobrazit výsledek")
	else:
		await _click_button(btns[0])
		await get_tree().process_frame
		var how := "kliknutím"
		if cm.find_children("*", "CaseResult", true, false).is_empty():
			(btns[0] as Button).pressed.emit()   # menu mimo běžné okno (bez hlavního menu) – [přímo]
			how = "[přímo]"
			await get_tree().process_frame
		_archive_how = how
		var shown: Array = cm.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
		var displayed := preload("res://scripts/cases/result_text.gd").view(ar, NG.from_code(hits[0].code))
		var ok := (displayed.dims as Array).all(func(d: Dictionary) -> bool: return shown.any(func(t: String) -> bool: return t.contains(tr("result.yours").format({"answer": d.answer_text}))))
		ok = ok and (displayed.support as Array).all(func(title: String) -> bool: return shown.any(func(t: String) -> bool: return t.contains(title)))
		if not ok:
			_fail("výsledek otevřený z archivu neukazuje původní odpovědi")
	_say("  archiv: pokus %d · %s · odpovědi i přílohy po novém načtení stejné, výsledek otevřen z archivu (%s)" % [int(hits[0].get("attempt_no", 0)), hits[0].get("pav_name", ""), _archive_how])
	cm.queue_free()


func _exit_node() -> Node3D:
	for ch in game.level.get_children():
		if ch is StaticBody3D and ch.has_method("interact") and ch.get_script() == load("res://scripts/cases/case_exit.gd"):
			return ch
	return null


func _open_exit() -> bool:
	var ex := _exit_node()
	if ex == null or not await _use(ex, ex.global_position, "východ"):
		_fail("k východu nešlo dojít")
		return false
	await get_tree().create_timer(0.45, true, false, true).timeout
	if not game._exit_dialog.visible:
		_fail("východ neotevřel rozhodnutí")
		return false
	return true


## Další pokusy o tentýž kód u skutečných dveří: prázdný odchod (s opakovaným otevřením voleb
## Zůstat / Upravit protokol / Odložit na později), chybný závěr, správný bez opory a jiná platná cesta.
func _variants(code: String) -> void:
	var c: Dictionary = NG.from_code(code)
	_say("=== VARIANTY ODCHODU %s · %s · %s" % [code, c["pav_name"], c["variant"]])
	var before := CaseSession.archive().filter(func(x: Dictionary) -> bool: return x.get("code", "") == code).size()
	for kind: String in ["prazdny", "chybny", "bez_opory", "alternativni"]:
		CaseFileScript.clear_save()
		await _start(c)
		game.leave_scene = false
		var wi := 0.0
		while not game._intro.visible and wi < 5.0:
			await get_tree().create_timer(0.1, true, false, true).timeout
			wi += 0.1
		await get_tree().create_timer(0.5, true, false, true).timeout
		await _press("interact")
		await get_tree().create_timer(0.3).timeout
		var f = game.file
		if kind != "prazdny":
			for e: Dictionary in c["evidence"]:
				if not e["kind"] in ["terminal", "phone"]:
					f.collect(e["id"], e["room"], 0.0)   # [přímo] sběr – fyzický sběr ověřil hlavní průchod
					if e["kind"] in ["sample", "print"]:
						f.processed[e["id"]] = true
		var blind := c.duplicate(true)
		blind.erase("truth")
		blind.erase("alt")
		var pub: Array = f.known_for_solver()
		var sols: Array = NG.solve(blind, pub)
		match kind:
			"chybny":
				var tp: String = String(c.get("theory_person", ""))
				if tp == "" or tp == c["truth"]["person"]:
					tp = persons_other(c, c["truth"]["person"])
				f.set_draft("who", tp)
				for id: String in pub.map(func(e: Dictionary) -> String: return e["id"]):
					if id != "uvod":
						f.toggle_support(id)
			"bez_opory":
				f.set_draft("who", sols[0][0])
			"alternativni":
				var first: Array = _public_minimal(blind, pub, sols[0])
				var rev := pub.duplicate()
				rev.reverse()
				var second: Array = _public_minimal(blind, rev, sols[0])
				_say("  minimum A %s · minimum B %s" % [str(first), str(second)])
				var alt_set: Array = second if second != first else pub.map(func(e: Dictionary) -> String: return e["id"]).filter(func(x: String) -> bool: return x != "uvod")
				_say("  jiná platná cesta: %s" % ("jiné minimum" if second != first else "plné doložení všemi nalezenými podklady (jiné minimum spis nemá)"))
				for id: String in alt_set:
					f.toggle_support(id)
				f.set_draft("who", sols[0][0])
		if kind != "prazdny":
			for k: String in f.dims():
				if k != "who":
					f.set_draft(k, String(sols[0][NG.DIMS.find(k)]) if k != "sync" else "spravne")
		if not await _open_exit():
			return
		var dlg = game._exit_dialog
		if kind == "prazdny":
			# opakované otevření: Zůstat → znovu → Upravit protokol → znovu → Odložit na později → načíst → znovu → Odevzdat
			await _click(dlg, "Keep Investigating")
			await get_tree().create_timer(0.3).timeout
			if dlg.visible or get_tree().paused:
				_fail("Zůstat nevrátil ovládání")
			if not await _open_exit():
				return
			await _click(dlg, "Edit Final Report")
			await get_tree().create_timer(0.3).timeout
			if not game.desk.visible or game.desk._tab != "zaver":
				_fail("Upravit protokol neotevřel koncept")
			await _close_all()
			if not await _open_exit():
				return
			await _click(dlg, "Save for Later")
			await get_tree().create_timer(0.4).timeout
			if not game.report.get("shelved", false):
				_fail("Odložit na později nic neuložilo")
			var save := CaseFileScript.load_save()
			await _start(c, save)
			game.leave_scene = false
			if not await _open_exit():
				return
			dlg = game._exit_dialog
			_say("  volby u dveří: Zůstat, Upravit protokol, Odložit na později (a návrat) fungují i po opakovaném otevření")
		await _click(dlg, "Submit Report and Leave")
		await _click(dlg, "Submit Report")
		await get_tree().create_timer(0.4).timeout
		var res: Dictionary = game.report.get("submitted", {})
		if res.is_empty():
			_fail("%s: odevzdání neproběhlo" % kind)
			continue
		var st: Dictionary = {}
		for d: Dictionary in res["dims"]:
			if d["key"] == "who":
				st = d
		_say("  %-12s → %s · %s · „%s“" % [kind, res.get("verdict", "?"), st.get("state", "?"), String(st.get("why", "")).left(170)])
		var want: String = {"prazdny": "Bez odpovědi", "chybny": "Chybný závěr", "bez_opory": "Správně, chybí opora", "alternativni": "Správně doloženo"}[kind]
		if st.get("state", "") != want:
			_fail("%s: čekal jsem „%s“, je „%s“" % [kind, want, st.get("state", "")])
		await _archive_check(game.file.run_id, res)
		game._result.hide()
		get_tree().paused = false
	var after := CaseSession.archive().filter(func(x: Dictionary) -> bool: return x.get("code", "") == code)
	_say("  archiv: %d samostatných pokusů o %s (čísla %s)" % [after.size() - before, code, str(after.map(func(x: Dictionary) -> int: return int(x.get("attempt_no", 0))))])


func persons_other(c: Dictionary, cul: String) -> String:
	for p: Dictionary in c["persons"]:
		if p["id"] != cul:
			return p["id"]
	return ""
