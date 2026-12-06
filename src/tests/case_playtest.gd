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
var walk := true                 # hráč chodí po podlaze (bez teleportu); --teleport vypne
var walked := 0.0                # ušlá vzdálenost v metrech
var _nav := {}                   # buňka -> průchozí (líně počítané fyzikálními dotazy)
const NAV := 0.2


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
		elif a == "--teleport": walk = false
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
	_say("chůze: %s, ušlo %.0f m" % ["skutečný pohyb po podlaze (bez teleportu)" if walk else "TELEPORT (rychlý režim)", walked])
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
			if line.begins_with("Průchodnost"):
				_say("  " + line)
			if line.begins_with("Málo místa") or line.begins_with("Nedosažitelné"):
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
			if not (_free_floor(stand, 0.32) if walk else game._floor_ok(stand)):
				continue
			if walk:
				if not await _walk_to(stand):
					continue
			else:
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


# ------------------------------------------------------------ chůze po podlaze
func _cell(p: Vector3) -> Vector2i:
	return Vector2i(roundi(p.x / NAV), roundi(p.z / NAV))


func _cpos(c: Vector2i) -> Vector3:
	return Vector3(c.x * NAV, 0.0, c.y * NAV)


func _ok(c: Vector2i) -> bool:
	if not _nav.has(c):
		# u startu a cíle stačí skutečný poloměr hráče (0,30 m), jinde rezerva 0,34 m
		var p := _cpos(c)
		var near := Vector2(p.x - _nav_a.x, p.z - _nav_a.z).length() < 0.9 or Vector2(p.x - _nav_b.x, p.z - _nav_b.z).length() < 0.6
		_nav[c] = _free_floor(p, 0.29 if near else 0.31)
	return _nav[c]


var _trail: Array = []          # posledních pár metrů skutečné chůze (pro vycouvání z úzkého místa)
var _nav_a := Vector3.INF
var _nav_b := Vector3.INF


var _shape: CapsuleShape3D


## Stejná zkouška jako výchozí bod hry (podlaha pod nohama, kapsle nekoliduje), jen bez hráče samotného.
func _free_floor(p: Vector3, radius: float) -> bool:
	var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	var ex := [game.player.get_rid()]
	var q := PhysicsRayQueryParameters3D.create(p + Vector3(0, 1.0, 0), p + Vector3(0, -0.6, 0), 1, ex)
	var hit := space.intersect_ray(q)
	if hit.is_empty():
		return false
	if _shape == null:
		_shape = CapsuleShape3D.new()
	_shape.radius = radius
	_shape.height = 1.7
	var sq := PhysicsShapeQueryParameters3D.new()
	sq.shape = _shape
	sq.transform = Transform3D(Basis.IDENTITY, Vector3(p.x, float(hit["position"].y) + 0.9, p.z))
	sq.collision_mask = 1
	sq.exclude = ex
	return space.intersect_shape(sq, 1).is_empty()


func _line_ok(a: Vector3, b: Vector3) -> bool:
	var d := Vector2(b.x - a.x, b.z - a.z).length()
	var n := maxi(1, int(d / 0.12))
	for i in n + 1:
		if not _ok(_cell(a.lerp(b, float(i) / n))):
			return false
	return true


## A* po mřížce 25 cm; průchodnost = kapsle hráče bez kolize s nábytkem, zdmi a zavřenými dveřmi.
func _find_path(from: Vector3, to: Vector3) -> Array:
	if _nav_a != from or _nav_b != to:
		_nav.clear()
		_nav_a = from
		_nav_b = to
	var start := _cell(from)
	var goal := _cell(to)
	if not _ok(start):
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]:
			if _ok(start + d):
				start = start + d
				break
	if not _ok(goal):
		var alt := goal
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]:
			if _ok(goal + d):
				alt = goal + d
				break
		if alt == goal:
			return []
		goal = alt
	var heap: Array = [[0.0, start]]
	var g := {start: 0.0}
	var came := {}
	var dirs := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]
	var expanded := 0
	if OS.get_cmdline_user_args().has("--navdump"):
		_dbg_last = "start %s ok %s goal %s ok %s" % [start, _ok(start), goal, _ok(goal)]
	while not heap.is_empty() and expanded < 30000:
		var cur: Vector2i = _heap_pop(heap)[1]
		if cur == goal:
			var path := [cur]
			while came.has(cur):
				cur = came[cur]
				path.push_front(cur)
			return path.map(func(c: Vector2i) -> Vector3: return _cpos(c))
		expanded += 1
		for d: Vector2i in dirs:
			var nb: Vector2i = cur + d
			if not _ok(nb):
				continue
			if d.x != 0 and d.y != 0 and (not _ok(cur + Vector2i(d.x, 0)) or not _ok(cur + Vector2i(0, d.y))):
				continue
			var ng: float = g[cur] + (1.414 if d.x != 0 and d.y != 0 else 1.0)
			if ng < g.get(nb, INF):
				g[nb] = ng
				came[nb] = cur
				_heap_push(heap, [ng + Vector2(nb - goal).length(), nb])
	if OS.get_cmdline_user_args().has("--navdump"):
		_dbg_last += " expanded %d heap %d" % [expanded, heap.size()]
	return []


var _dbg_last := ""


func _heap_push(h: Array, item: Array) -> void:
	h.append(item)
	var i := h.size() - 1
	while i > 0:
		var parent := (i - 1) / 2
		if h[parent][0] <= h[i][0]:
			break
		var t: Array = h[parent]
		h[parent] = h[i]
		h[i] = t
		i = parent


func _heap_pop(h: Array) -> Array:
	var top: Array = h[0]
	var last: Array = h.pop_back()
	if not h.is_empty():
		h[0] = last
		var i := 0
		while true:
			var l := i * 2 + 1
			var r := l + 1
			var m := i
			if l < h.size() and h[l][0] < h[m][0]:
				m = l
			if r < h.size() and h[r][0] < h[m][0]:
				m = r
			if m == i:
				break
			var t: Array = h[m]
			h[m] = h[i]
			h[i] = t
			i = m
	return top


## Dojde na místo simulovaným stiskem „vpřed“ a natáčením hráče (žádný teleport).
func _walk_to(dest: Vector3) -> bool:
	var p: Player = game.player
	for attempt in 5:
		_nav.clear()
		var path := _find_path(p.global_position, dest)
		if path.is_empty():
			if attempt == 0:
				await get_tree().create_timer(0.6).timeout   # dveře se mohou ještě otáčet
				continue
			if attempt == 1 and _trail.size() > 2:
				await _backtrack()
				continue
			return false
		var i := 0
		var last_check := p.global_position
		var t_check := 0.0
		var t_total := 0.0
		var stuck := false
		while i < path.size():
			# vyhlazení: míř na nejvzdálenější bod, na který je volná přímá cesta
			var j := mini(path.size() - 1, i + 12)
			while j > i and not _line_ok(p.global_position, path[j]):
				j -= 1
			i = maxi(i, j)
			var wp: Vector3 = path[i]
			var to := Vector3(wp.x - p.global_position.x, 0, wp.z - p.global_position.z)
			if to.length() < (0.18 if i == path.size() - 1 else 0.3):
				i += 1
				continue
			p.rotation.y = atan2(-to.x, -to.z)
			p.head.rotation.x = 0.0
			Input.action_press("move_forward")
			var before := p.global_position
			await get_tree().physics_frame
			walked += Vector2(p.global_position.x - before.x, p.global_position.z - before.z).length()
			if _trail.is_empty() or (_trail[-1] as Vector3).distance_to(p.global_position) > 0.25:
				_trail.append(p.global_position)
				if _trail.size() > 40:
					_trail.pop_front()
			var dt := get_physics_process_delta_time()
			t_check += dt
			t_total += dt
			if t_check > 1.2:
				if p.global_position.distance_to(last_check) < 0.2:
					stuck = true
					break
				last_check = p.global_position
				t_check = 0.0
			if t_total > 60.0:
				stuck = true
				break
		Input.action_release("move_forward")
		for k in 6:
			await get_tree().physics_frame
		if not stuck and Vector2(p.global_position.x - dest.x, p.global_position.z - dest.z).length() < 0.5:
			return true
		# zaseknutí: krok zpět a nový plán
		Input.action_press("move_back")
		for k in 12:
			await get_tree().physics_frame
		Input.action_release("move_back")
	return false


## Vycouvání po vlastní stopě (stejnou cestou, kudy hráč přišel).
func _backtrack() -> void:
	var p: Player = game.player
	var pts := _trail.duplicate()
	pts.reverse()
	for wp: Vector3 in pts.slice(0, 14):
		var t := 0.0
		while t < 2.0:
			var to := Vector3(wp.x - p.global_position.x, 0, wp.z - p.global_position.z)
			if to.length() < 0.15:
				break
			p.rotation.y = atan2(-to.x, -to.z)
			Input.action_press("move_forward")
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
		Input.action_release("move_forward")
	_trail.clear()


func _use(target_node: Node3D, aim: Vector3, label: String) -> bool:
	if not await _approach(target_node, aim):
		if walk:
			var pp: Vector3 = game.player.global_position
			var closed := []
			for dn: String in game.level.doors:
				if not game.level.doors[dn].is_open:
					closed.append(dn + ("(zamč.)" if game.level.doors[dn].locked else ""))
			_say("    [chůze] hráč v %s, cíl v %s, zavřené dveře: %s" % [game.level.role_at(pp), game.level.role_at(aim), ", ".join(closed)])
			var free_n := 0
			for k in 12:
				var st := aim + Vector3(cos(k * TAU / 12.0), 0, sin(k * TAU / 12.0))
				st.y = 0
				if _free_floor(st, 0.32):
					free_n += 1
					_nav.clear()
					var eye := st + Vector3(0, 1.62, 0)
					var rq2 := PhysicsRayQueryParameters3D.create(eye, aim, 1 | 2, [game.player.get_rid()])
					var rh2: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(rq2)
					var what := "nic"
					if not rh2.is_empty():
						var cn: Node = rh2["collider"]
						what = "%s/%s @%s" % [cn.get_parent().name if cn.get_parent() else "", cn.name, rh2["position"]]
					_say("      stání %s cesta %d  %s  paprsek→ %s (cíl %s)" % [st, _find_path(pp, st).size(), _dbg_last, what, aim])
			_say("      volných stání %d" % free_n)
			if OS.get_cmdline_user_args().has("--navdump"):
				var ra: Rect2 = game.level.room_rects[game.level.role_at(pp)].merge(game.level.room_rects[game.level.role_at(aim)])
				_nav.clear()
				for zi in range(int(ra.position.y / NAV), int(ra.end.y / NAV) + 1):
					var row := ""
					for xi in range(int(ra.position.x / NAV), int(ra.end.x / NAV) + 1):
						var cc := Vector2i(xi, zi)
						row += "P" if cc == _cell(pp) else ("A" if cc == _cell(aim) else ("." if _ok(cc) else "#"))
					_say("      " + row)
				for q in [Vector3(8.6, 0, 12.4), Vector3(9.0, 0, 12.4), Vector3(9.6, 0, 12.4), Vector3(9.6, 0, 11.4)]:
					var sp: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
					var shp := CapsuleShape3D.new()
					shp.radius = 0.31
					shp.height = 1.7
					var sq := PhysicsShapeQueryParameters3D.new()
					sq.shape = shp
					sq.transform = Transform3D(Basis.IDENTITY, q + Vector3(0, 0.9, 0))
					sq.exclude = [game.player.get_rid()]
					var rq := PhysicsRayQueryParameters3D.create(q + Vector3(0, 1.0, 0), q + Vector3(0, -0.6, 0), 1, [game.player.get_rid()])
					var rh := sp.intersect_ray(rq)
					_say("      %s free %s ray %s" % [q, _free_floor(q, 0.31), (str(rh["position"]) + " " + str(rh["collider"].name)) if not rh.is_empty() else "NIC"])
					for h: Dictionary in sp.intersect_shape(sq, 6):
						var col: Node = h["collider"]
						_say("      %s koliduje s %s (%s) rodič %s" % [q, col.name, col.global_position, col.get_parent().name if col.get_parent() else ""])
				for dn: String in game.level.doors:
					var dd: HingedDoor = game.level.doors[dn]
					_say("      dveře %s pos %s open %s pivot %.0f°" % [dn, dd.global_position, dd.is_open, rad_to_deg(dd._pivot.rotation.y)])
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
			# počkat, až se křídlo dotočí (hráč by jinak narazil do pohybujících se dveří)
			var w := 0.0
			while d._busy and w < 3.0:
				await get_tree().create_timer(0.1).timeout
				w += 0.1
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
	# (při chůzi se zkouší, až když hráč dojde do sousední místnosti)
	var locked_checked := false
	for lk: Array in ([] if walk else plan["links"]):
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
		if walk and not locked_checked:
			for lk: Array in plan["links"]:
				if lk[2] != "" and lk[0] in c["roles"] and lk[1] in c["roles"] and (visited.has(lk[0]) != visited.has(lk[1])) and not GameState.has_item(lk[2]):
					var dn := "%s_%s" % [lk[0], lk[1]]
					if lv.doors.has(dn):
						locked_checked = true
						var d: HingedDoor = lv.doors[dn]
						await _use(d, d.global_position + d.global_basis.x * 0.55 + Vector3(0, 1.1, 0), "zamčené " + dn)
						if d.is_open:
							_fail("dveře %s jdou otevřít bez předmětu" % dn)
						else:
							_say("  zamčené dveře %s odmítly vstup bez předmětu" % dn)
						break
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
			var open_before: Array = (save.get("door_open", {}) as Dictionary).keys()
			await _start(c, save)
			for dn: String in open_before:
				if not game.level.doors[dn].is_open:
					_fail("dveře %s se po načtení neobnovily otevřené" % dn)
			lv = game.level
			f = game.file
			if f.found.size() != n_found:
				_fail("po načtení nesouhlasí počet stop (%d vs %d)" % [f.found.size(), n_found])
			if game.player.global_position.distance_to(pos) > 0.6:
				_fail("po načtení nesouhlasí poloha hráče")
			for it: String in GameState.inventory:
				if lv.pickup_nodes.has(it) and is_instance_valid(lv.pickup_nodes[it]) and not lv.pickup_nodes[it].is_queued_for_deletion():
					_fail("sebraný předmět %s je po načtení znovu ve světě" % it)
			_say("  uloženo a znovu načteno: %d stop, poloha OK, otevřené dveře %d" % [f.found.size(), open_before.size()])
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
		var pp: Vector3 = game.player.global_position
		_say("  DEBUG východ %s, hráč %s (%s), V=%s" % [ex.global_position, pp, game.level.role_at(pp), game.level.room_rects["V"]])
		for k in 12:
			var ang := k * TAU / 12.0
			var st := Vector3(ex.global_position.x + cos(ang), 0, ex.global_position.z + sin(ang))
			_nav.clear()
			_say("    stand %s free %s path %d" % [st, _free_floor(st, 0.32), _find_path(pp, st).size()])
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
