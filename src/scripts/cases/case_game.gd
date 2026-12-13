extends Node3D
const OriginalHospital = preload("res://scripts/cases/original_case_hospital.gd")
## Scéna samostatného případu: ověření spisu, stavba mapy, hráč, stopy, zápisník,
## laboratoř, výslechy, strašidelné momenty, ukládání a závěr.

const G := preload("res://scripts/cases/case_generator.gd")
const CaseFileScript := preload("res://scripts/cases/case_file.gd")
const Desk := preload("res://scripts/cases/case_journal.gd")
const NG := preload("res://scripts/cases/nc_generator.gd")

var dread: DreadAtmosphere
var level: CaseLevel
var player: Player
const FieldKit := preload("res://scripts/cases/field_kit.gd")
var explained_focus := false
var kit: PanelContainer
var hud: HUD
var loading: LoadingScreen
var file
var desk
var pause: PauseMenu
var _canvas: CanvasLayer
var _caption: Label
var _caption_t := 0.0
var _save_t := 0.0
var _seat_cam: Camera3D
var _seat_moving := false
var _seated := false
var _ready_done := false
var _exit_dialog: CaseExitDialog
var _result: CaseResult
var _player_ui: CasePlayer
var _return_to_tape_card := false
var _intro: CaseIntro
var lifted_carrier:Node3D
var item_transition:=false
var field_camera:=false
var held_model: Node3D
var return_to_exit := false
var terminal_save := Timer.new()
var _pending_scare := ""
var _ambience: Ambience
var _last_role := ""
var report: Dictionary = {}     # diagnostika pro testy
var leave_scene := true         # testy: po odložení spisu nepřepínat scénu


var _t_scene := 0   # ms od startu scény (měření načítání)
var _t_ready := 0


const Brief := preload("res://scripts/cases/case_brief.gd")

func _ready() -> void:
	_t_scene = Time.get_ticks_msec()
	GameState.request_door_sounds()
	GameState.reset_run()
	get_tree().paused = false
	loading = LoadingScreen.new()
	add_child(loading)
	GameState.set_fade(0.0)
	await get_tree().process_frame
	# --- 1. příprava ověřeného spisu
	loading.set_progress(0.02, "Ověřuji spis")
	var save: Dictionary = CaseSession.pending_save
	var pending: Dictionary = CaseSession.pending_case
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--case-code=") and pending.is_empty() and save.is_empty():
			var code := a.substr(12)
			pending = NG.from_code(code) if NG.is_code(code) else G.from_code(code)
	if not save.is_empty():
		file = CaseFileScript.from_dict(save)
	else:
		file = CaseFileScript.new(pending)
	CaseSession.pending_save = {}
	CaseSession.pending_case = {}
	if file.c.is_empty():
		GameState.change_scene("res://scenes/records_office.tscn")
		return
	if file.run_id == "":
		# nový pokus; starší uložená hra bez čísla pokusu navazuje na svůj archivní záznam
		file.run_id = ("legacy-" + String(file.c.get("code", ""))) if not save.is_empty() else "%d-%d" % [int(Time.get_unix_time_from_system()), randi() % 100000]
	var errs: Array = file.gen().validate(file.c)
	report["validate"] = errs
	if not errs.is_empty():
		push_warning("Spis neprošel kontrolou: %s" % "; ".join(errs))
	# --- 2. stavba mapy
	level = OriginalHospital.new() if file.c.get("pavilion","prijem")=="prijem" else CaseLevel.new()
	level.name = "CaseHospital"
	GameState.field_address=file.c.get("pavilion","")
	level.setup_case(file.c)
	var stream=null
	if DisplayServer.get_name()!="headless" and not "--qa-eager" in OS.get_cmdline_user_args():
		stream=preload("res://scripts/cases/detail_cells.gd").new()
		stream.name="DetailCells"
		level.add_child(stream)
		level.set_meta("detail_cells",stream)
	add_child(level)
	await level.build_async(func(p: float, t: String) -> void: loading.set_progress(0.05 + p * 0.85, "Stavím mapu: " + t))
	preload("res://scripts/cases/recovery_scene.gd").install(level,file)
	loading.set_progress(0.92, "Připravuji dveře a stopy")
	for id: String in level.evidence_nodes:
		var n = level.evidence_nodes[id]
		n.used.connect(_on_used)
		if file.has(id):
			n.collected = true
	for pickup in level.pickup_nodes.values():
		if pickup is Pickup and pickup.model=="key":pickup.picked.connect(_key_turn.bind(false))
	for door in level.doors.values():
		if door is HingedDoor and door.consume_key and not door.key_item.is_empty():door.unlocked.connect(_key_turn.bind(true,door))
	# předměty už sebrané v uloženém stavu
	if not save.is_empty():
		GameState.inventory.clear()
		for it: String in save.get("inventory", []):
			GameState.inventory.append(it)
		for it: String in level.pickup_nodes:
			if it in GameState.inventory:
				level.pickup_nodes[it].queue_free()
		for dn: String in file.opened_doors:
			if level.doors.has(dn):
				level.doors[dn].locked = false
		# The pair at Ward B starts open on a new visit. A saved list of
		# open doors is authoritative, including when both leaves were closed.
		if save.has("door_open"):
			for dn: String in level.doors:
				var leaf: HingedDoor = level.doors[dn]
				if leaf.is_open and not file.door_open.has(dn):
					leaf.restore_closed()
		for dn: String in file.door_open:
			if level.doors.has(dn) and not level.doors[dn].locked:
				var ang: Variant = file.door_open[dn]
				level.doors[dn].restore_open(float(ang) if (ang is float or ang is int) else 0.0)
	# Every address and difficulty shares one dark atmosphere. Saves from 0.14
	# development builds may still carry field_mode = "night": it is ignored.
	_exit_point()
	await get_tree().physics_frame
	await get_tree().physics_frame
	# --- 3. hráč na pevné podlaze
	player = Player.new()
	for plate in level._room_plates:
		player.sign_centers.append(plate.node.global_position)
	player.name = "Player"
	add_child(player)
	if save.is_empty():
		file.held_tool=CaseMenu.issued_tool
		file.packed_deck=Career.deck_packed(Career.load_profile())
	_equip("camera" if file.field_camera_active else file.held_tool)
	var tf: Transform3D = level.spawn
	var matching_layout:bool = not level is OriginalHospital or file.map_revision=="hospital-original"
	var restored := _near_free(file.player_pos) if not save.is_empty() and matching_layout else Vector3.INF
	if restored != Vector3.INF:
		tf = Transform3D(Basis(Vector3.UP, file.player_yaw), restored)
	elif not _floor_ok(tf.origin):
		report["spawn_fallback"] = true
	player.teleport(Transform3D(Basis(Vector3.UP, tf.basis.get_euler().y), tf.origin))
	report["spawn"] = player.global_position
	hud = HUD.new()
	add_child(hud)
	var inset := MarginContainer.new()
	inset.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inset.mouse_filter=Control.MOUSE_FILTER_IGNORE
	inset.add_theme_constant_override("margin_bottom",16)
	hud.add_child(inset)
	var dock:=VBoxContainer.new()
	dock.mouse_filter=Control.MOUSE_FILTER_IGNORE
	dock.alignment=BoxContainer.ALIGNMENT_END
	inset.add_child(dock)
	kit=FieldKit.new()
	dock.add_child(kit)
	hud.attach_field_kit(kit)
	kit.select("camera" if field_camera else ("torch" if file.held_tool.is_empty() else file.held_tool),false)
	player.field_records = get_tree().get_nodes_in_group("field_records")
	hud.bind(player)
	hud.case_label = String(file.c.get("code", ""))
	hud.case_total = 0
	pause = PauseMenu.new()
	pause.case_mode = true
	pause.before_leave = _autosave
	add_child(pause)
	_canvas = CanvasLayer.new()
	_canvas.layer = 28
	add_child(_canvas)
	desk = Desk.new()
	desk.setup(file)
	desk.field_level = level
	desk.field_actor = player
	_canvas.add_child(desk)
	terminal_save.one_shot = true
	terminal_save.wait_time = .34
	terminal_save.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(terminal_save)
	terminal_save.timeout.connect(_autosave)
	# Regular safety save while walking: a closed window or a crash loses at most a few seconds.
	var safety := Timer.new()
	safety.wait_time = 15.0
	safety.autostart = true
	add_child(safety)
	safety.timeout.connect(func() -> void:
		if _ready_done and file.intro_seen and file.result.is_empty(): _autosave())
	desk.edited.connect(terminal_save.start)
	desk.closed.connect(_desk_closed)
	desk.shelve_requested.connect(_shelve)
	desk.finished_requested.connect(_finished)
	desk.player_requested.connect(func(id: String) -> void:
		_return_to_tape_card = true
		desk.remember()
		desk.hide()
		open_player(id))
	file.changed.connect(_on_case_changed)
	_caption = Label.new()
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.add_theme_font_size_override("font_size", 26 if GameState.text_large else 21)
	_caption.add_theme_color_override("font_color", Color(0.95, 0.93, 0.86))
	_caption.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	_caption.add_theme_constant_override("outline_size", 6)
	var cl := CanvasLayer.new()
	cl.layer = 27
	add_child(cl)
	hud.attach_caption(_caption)
	_ambience = Ambience.new()
	add_child(_ambience)
	_ambience.paced_elsewhere = true
	dread = DreadAtmosphere.new()
	add_child(dread)
	dread.setup(level, player, file.c)
	if is_instance_valid(held_model):
		held_model.bind_lighting(level,dread.storm)
	_ambience.setup(level, player, dread.storm.windows)
	loading.set_progress(0.97, "Hotovo")
	await _prewarm()
	if stream:
		level.remove_meta("detail_cells")
		stream.arm(level.to_local(player.global_position))
		if "--qa-stream" in OS.get_cmdline_user_args():
			print("DETAILS ",stream.created,"/",stream.total," ready at spawn, max cell us ",stream.max_us)
	GameState.finish_door_sounds()
	loading.set_progress(1.0, "Hotovo")
	await get_tree().create_timer(0.3).timeout
	loading.finish()
	GameState.play_time = file.play_time   # Continue Case keeps the time spent on this case
	GameState.timing = true
	_ready_done = true
	_t_ready = Time.get_ticks_msec()
	var lv: Dictionary = CaseLibrary.LEVELS[int(file.c["level"])]
	if file.is_new():
		# nový spis: případ se poprvé ukáže až tady, v deskách po vstupu do mapy
		if not file.intro_seen:
			_pause_for_ui()
			if is_instance_valid(loading) and loading.is_inside_tree():
				await loading.tree_exited   # desky až po doznění načítací obrazovky
			# Unloading the scene can itself emit loading.tree_exited.
			if not is_inside_tree() or not _intro.is_inside_tree() or GameState._quitting:
				return
			_intro.open(file)
		else:
			hud.show_title(String(Brief.view(file.c).title).to_upper(), tr("brief.saved"))
			GameState.set_objective(Brief.view(file.c).open)
	elif save.is_empty():
		var old_brief := Brief.view(file.c)
		hud.show_title(String(old_brief.title).to_upper(), tr("s.hud.entry").format({"level": Brief.Terms.difficulty(file.c.level), "room": old_brief.room_names.R, "code": file.c.code}))
		GameState.set_objective(old_brief.first_task if int(file.c.level) <= 1 else old_brief.open)
		GameState.show_message(tr("hud.entrance").format({"key":Brief.key_name("journal"),"room": Brief.Terms.room(file.c, "R")}), 7.0)
		_autosave()
	else:
		hud.show_title(String(Brief.view(file.c).title).to_upper(), tr("brief.saved"))
		GameState.set_objective(Brief.view(file.c).open)
	_on_case_changed()
	if "--benchmark" in OS.get_cmdline_user_args():
		_benchmark()
	elif "--walk" in OS.get_cmdline_user_args():
		_walk_benchmark()


## Trasa přes všechny místnosti (do hloubky, s návratem přes stejné dveře).
## Nový spis: nejdřív se změří první otevření úvodních desek, desky se převezmou a teprve pak
## se chodí (jinak by se měřilo s deskami přes obraz). Průchodů je --passes=N (1. = první po startu).
func _walk_benchmark() -> void:
	var intro_ms := [-1.0, 0.0]
	if file.is_new():
		var w := 0.0
		while not _intro.visible and w < 10.0:
			await get_tree().process_frame
			w += get_tree().root.get_process_delta_time()
		for k in 12:
			await get_tree().process_frame
			var d := get_tree().root.get_process_delta_time() * 1000.0
			if k == 0:
				intro_ms[0] = d
			intro_ms[1] = maxf(intro_ms[1], d)
		while _intro._locked:
			await get_tree().process_frame
		_intro._take()
		for k in 5:
			await get_tree().process_frame
	if intro_ms[0] >= 0.0:
		Benchmark.moments.append(["první otevření úvodních desek", intro_ms[0], intro_ms[1]])
	var passes := 1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--passes="):
			passes = maxi(1, int(a.substr(9)))
	for d: HingedDoor in level.doors.values():
		d.locked = false
		d.set_open(true, 20.0, false)
	var centers := {}
	for r: String in level.room_rects:
		var rc: Rect2 = level.room_rects[r]
		centers[r] = Vector3(rc.get_center().x, 0.05, rc.get_center().y)
	var route := [["start", player.global_position]]
	var seen := {}
	var visit := func(self_ref: Callable, r: String) -> void:
		seen[r] = true
		route.append([file.room_name(r), centers[r], true])
		for dp: Vector3 in level.room_doors[r]:
			var other := ""
			for o: String in level.room_doors:
				if o != r and dp in level.room_doors[o]:
					other = o
			if other == "" or seen.has(other):
				continue
			route.append([file.room_name(r), dp + Vector3(0, 0.05, 0)])
			self_ref.call(self_ref, other)
			route.append([file.room_name(r), dp + Vector3(0, 0.05, 0)])
			route.append([file.room_name(r), centers[r]])
	var start_role := level.role_at(player.global_position)
	visit.call(visit, start_role if start_role != "" else "V")
	var moment := func(rec: Callable, name: String, action: Callable) -> void:
		action.call()
		var first := -1.0
		var worst := 0.0
		for k in 12:
			await get_tree().process_frame
			var d := get_tree().root.get_process_delta_time() * 1000.0
			rec.call("rozhraní", name)
			if k == 0:
				first = d
			worst = maxf(worst, d)
		Benchmark.moments.append([name, first, worst])
	var journal := func(rec: Callable) -> void:
		await moment.call(rec, "první otevření deníku", func() -> void: desk.open_desk("journal", ""))
		desk.close_desk()
		for page: String in desk.BOOK_PAGES:
			desk.open_desk("journal", "")
			desk._tab = page
			desk._redraw()
			for k in 20:
				await get_tree().process_frame
				rec.call("deník", page)
			desk.close_desk()
			for k in 10:
				await get_tree().process_frame
				rec.call("deník", "zavřeno")
	var ui_end := func(rec: Callable) -> void:
		await journal.call(rec)
		if file.is_new():
			# deník s plným okruhem jmen, laboratorní porovnání, dva záznamy vedle sebe
			for e: Dictionary in file.c["evidence"]:
				if not e["kind"] in ["terminal", "phone", "intro"]:
					file.collect(e["id"], e["room"], 0.0)
			await moment.call(rec, "deník – podezřelí (%d jmen)" % (file.c["persons"] as Array).size(), func() -> void:
				desk.open_desk("journal", "")
				desk._tab = "podezreli"
				desk._redraw())
			desk.close_desk()
			await moment.call(rec, "otevření nalezeného dokumentu", func() -> void: desk.open_desk("journal", "soupis"))
			desk.close_desk()
			var traces: Array = file.found_evidence().filter(func(x: Dictionary) -> bool: return x["kind"] in ["sample", "print"])
			if not traces.is_empty():
				file.processed[traces[0]["id"]] = true
				await moment.call(rec, "laboratoř – porovnání se všemi kartami", func() -> void:
					desk.open_desk("terminal", "")
					desk._tab = "lab"
					desk._trace = traces[0]["id"]
					for pid: String in file.references(file.trace_kind(traces[0]["id"])):
						file.lab_compare_ref(traces[0]["id"], pid)
					desk._redraw())
				desk.close_desk()
			var recs: Array = file.found_evidence().filter(func(x: Dictionary) -> bool: return x.has("recording"))
			if recs.size() >= 2:
				_player_ui.upgraded = true
				await moment.call(rec, "přehrávač – dva záznamy vedle sebe", func() -> void:
					_player_ui.open_player(recs[0]["id"])
					_player_ui._load_deck(1, recs[1]["id"]))
				_player_ui.close_player()
		await moment.call(rec, "první otevření terminálu (protokol)", func() -> void: desk.open_desk("protocol", ""))
		desk.close_desk()
		await moment.call(rec, "rozhodnutí u venkovních dveří", func() -> void: _exit_dialog.open(file))
		_exit_dialog.hide()
		await moment.call(rec, "otevření výsledku", func() -> void:
			_result.show_result(file.grade(), {"case": file.c, "title": file.c["title"], "code": file.c.get("code", "")}))
		_result.hide()
		var holder := {}
		await moment.call(rec, "výběr pavilonu (karty)", func() -> void:
			var cl := CanvasLayer.new()
			cl.layer = 40
			add_child(cl)
			holder["m"] = cl
			var cm := CaseMenu.new()
			cl.add_child(cm)
			cm.show_difficulty())
		if holder.has("m"):
			holder["m"].queue_free()
	var extra := "spis %s · načítání %.1f s (scéna → ovládání)" % [String(file.c.get("code", "")), (_t_ready - _t_scene) / 1000.0]
	await Benchmark.walk(get_tree(), player, route, "prochazka", extra, ui_end, passes)


func _benchmark() -> void:
	var stops := []
	for r: String in level.room_rects:
		var rect: Rect2 = level.room_rects[r]
		var p := Vector3(rect.position.x + 1.2, 0.05, rect.position.y + 1.2)
		if not _floor_ok(p):
			p = Vector3(rect.get_center().x, 0.05, rect.get_center().y)
		stops.append([file.room_name(r), p])
	await Benchmark.run(get_tree(), player, stops, "pripad", "spis " + String(file.c.get("code", "")))


## Uložená poloha, případně nejbližší volné místo do 0,6 m (hráč mohl stát těsně u nábytku).
func _near_free(p: Vector3) -> Vector3:
	if p == Vector3.ZERO:
		return Vector3.INF
	if _floor_ok(p, 0.26):
		return p
	for r: float in [0.2, 0.4, 0.6]:
		for k in 8:
			var a := TAU * float(k) / 8.0
			var q := p + Vector3(cos(a), 0, sin(a)) * r
			if _floor_ok(q, 0.26):
				return q
	return Vector3.INF


func _floor_ok(p: Vector3, radius := 0.32) -> bool:
	if p == Vector3.ZERO:
		return false
	var q := PhysicsRayQueryParameters3D.create(p + Vector3(0, 1.0, 0), p + Vector3(0, -0.6, 0))
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return false
	# nesmí stát v nábytku: kapsle od podlahy do 1,7 m
	var shape := CapsuleShape3D.new()
	shape.radius = radius
	shape.height = 1.7
	var sq := PhysicsShapeQueryParameters3D.new()
	sq.shape = shape
	sq.transform = Transform3D(Basis.IDENTITY, Vector3(p.x, float(hit["position"].y) + 0.9, p.z))
	sq.collision_mask = 1
	return get_world_3d().direct_space_state.intersect_shape(sq, 4).is_empty()


## Venkovní dveře vestibulu: odchod z nemocnice.
func _exit_point() -> void:
	var leaf: Node3D = level.get_node_or_null("VchodZvenku")
	if leaf == null:
		return
	var sb := StaticBody3D.new()
	sb.collision_layer = 2
	sb.collision_mask = 0
	sb.set_script(load("res://scripts/cases/case_exit.gd"))
	sb.position = leaf.position + leaf.basis * Vector3(0.65, 1.1, 0.06)
	sb.rotation = leaf.rotation
	level.add_child(sb)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(1.3, 2.2, 0.15)
	cs.shape = bs
	sb.add_child(cs)
	sb.set("game", self)
	# The original sliding panels and wall switch must submit the same case
	# as the entrance hotspot, including after loading an existing save.
	if is_instance_valid(level.exit_door):
		level.exit_door.submit_case = request_exit
	var cl := CanvasLayer.new()
	cl.layer = 30
	add_child(cl)
	_exit_dialog = CaseExitDialog.new()
	cl.add_child(_exit_dialog)
	_exit_dialog.chosen.connect(_on_exit_choice)
	_result = CaseResult.new()
	_result.hide()
	cl.add_child(_result)
	_result.action.connect(_on_result_action)
	_player_ui = CasePlayer.new()
	_player_ui.setup(file, file.packed_deck)
	cl.add_child(_player_ui)
	_player_ui.closed.connect(func() -> void:
		if _return_to_tape_card:
			_return_to_tape_card = false
			_open("journal")
		else:
			_resume())
	_intro = CaseIntro.new()
	cl.add_child(_intro)
	_intro.taken.connect(_on_intro_taken)


func _on_intro_taken() -> void:
	file.intro_seen = true
	_resume()
	var brief := Brief.view(file.c)
	hud.show_title(brief.title.to_upper(), tr("brief.enter").format({"pavilion": brief.pav_name, "difficulty": Brief.Terms.difficulty(brief.diff), "code": brief.code}))
	GameState.set_objective(brief.open)
	var task:String=tr("brief.task_hud").format({"task": file.Survey.start(file.c) if not file.survey.is_empty() else brief.first_task,"key":Brief.key_name("journal")})
	if int(file.c.get("diff",file.c.get("level",0)))==0 and GameState.field_hints:
		task += "\n"+tr("%s   Inspect a find      %s   Map & guide      %s   Field kit")%[Brief.key_name("interact"),Brief.key_name("field_map"),Brief.key_name("field_kit")]
	GameState.show_message(task,8.0)
	_autosave()


const DiffName := {0: "Začátečník", 1: "Vyšetřovatel", 2: "Specialista", 3: "Expert"}


func open_player(focus := "") -> void:
	_open("recording",focus)


## Venkovní dveře: rozhodnutí o odchodu (bez okamžitého vyhodnocení).
func request_exit() -> void:
	if _exit_dialog.visible or _result.visible or desk.visible:
		return
	_pause_for_ui()
	_exit_dialog.open(file)


func _on_exit_choice(act: String) -> void:
	match act:
		"edit":
			return_to_exit = true
			_open("protocol")
		"shelve":
			_shelve()
		"submit":
			_submit()
		_:
			_resume()


## Odevzdání protokolu: vyhodnotit, zapsat výsledek do archivu a teprve potom smazat rozehranou pozici.
func _submit() -> void:
	_autosave()
	if not file.result.is_empty():
		return   # dvojí odevzdání
	var r: Dictionary = file.submit()
	r["reward"] = Career.compute(r, file, String(file.c.get("code", "")))
	var d: Dictionary = file.to_dict()
	d["board"]=preload("res://scripts/cases/unit_wall.gd").snapshot(file)
	var ok: bool = CaseSession.archive_put(d, "uzavřený", r)
	if ok and not "--crash-before-profile" in OS.get_cmdline_user_args() and not report.get("crash_before_profile", false):
		r["career"] = Career.claim(file.run_id, r["reward"])
	var note := ""
	if ok:
		CaseFileScript.clear_save()
	else:
		# zápis selhal: pozice zůstane ve stavu před odevzdáním, aby šlo odevzdat znovu
		var keep_r: Dictionary = file.result
		file.result = {}
		file.solved = false
		file.save()
		file.result = keep_r
		note = tr("archive.write_failed")
	report["submitted"] = r
	report["archive_ok"] = ok
	var attempt_no := 0
	for x: Dictionary in CaseSession.archive():
		if x.get("run_id", "") == file.run_id:
			attempt_no = int(x.get("attempt_no", 0))
			break
	GameState.play_2d("nurse_bell" if r["solved"] else "paper", -12.0, 0.85)
	_result.show_result(r, {"case": file.c, "title": file.c["title"], "code": file.c.get("code", ""), "attempt_no": attempt_no, "pav_name": file.c.get("pav_name", "")}, false, note)


func _on_result_action(act: String) -> void:
	get_tree().paused = false
	GameState.reading_case = false
	if act == "novy":
		CaseMenu.open_new_on_menu = true
	GameState.change_scene("res://scenes/records_office.tscn")


# ------------------------------------------------------------ interakce se stopami
func _can_act() -> bool:
	return not item_transition and _ready_done and player.controls_enabled and not get_tree().paused and not _seated and not _taking_sample()


func _taking_sample()->bool:
	return is_instance_valid(held_model) and is_instance_valid(held_model.target) and not held_model.target.is_queued_for_deletion()

func _on_used(id: String) -> void:
	if not _can_act():
		if OS.is_debug_build():
			print_verbose("Stopa %s nepoužita: ovládání %s, pauza %s, sedí %s" % [id, player.controls_enabled, get_tree().paused, _seated])
		return
	var e: Dictionary = file.display_ev(id)
	var node = level.evidence_nodes[id]
	# Inspect the actual carrier before its record opens. Interruption gives
	# control back without collecting evidence or changing the saved tool slot.
	var carrier:String={"doc":"folio","overlay":"folio","photo":"photo","tape":"cassette","phone":"handset"}.get(str(e.kind),"")
	if e.has("recording"):carrier="cassette"
	if not carrier.is_empty() and is_instance_valid(held_model):
		item_transition=true
		var restore:String=held_model.tool
		held_model.rig.inscription=String(e.get("title",""))
		held_model.rig.abstract=String(e.get("front","")).strip_edges()
		lifted_carrier=node.receiver if carrier=="handset" else node
		if is_instance_valid(lifted_carrier):lifted_carrier.hide()
		held_model.change_tool(carrier)
		if e.has("recording"):
			_player_ui.prepare_lift(id)
		await get_tree().create_timer(.69,true).timeout
		if not is_inside_tree() or not is_instance_valid(held_model):return
		held_model.change_tool(restore)
		item_transition=false
		if not _can_act():
			_player_ui.cancel_prepare()
			_return_carrier()
			return
	match String(e["kind"]):
		"terminal":
			GameState.play_2d("keypad_beep", -15.0)
			_open("terminal")
		"phone":
			GameState.play_3d("phone_ring", node.global_position, -16.0, 1.3)
			_caption_show(tr("phone.name"), tr("phone.connected"))
			_open("phone")
		"seat":
			get_viewport().set_input_as_handled()
			_sit(id)
		"print":
			if file.collect(id, e["room"], GameState.play_time):
				node.collected = true
				GameState.show_message(tr("trace.lifted").format({"code": e.get("code", "O"), "object": e.title, "place": e.get("spot_label", Brief.Terms.room(file.c, e.room))}), 7.0)
				_autosave()
			_open("journal", id)
		"trait":
			if file.collect(id, e["room"], GameState.play_time):
				node.collected = true
				GameState.show_message("Evidence added — press %s to review" % Brief.key_name("journal"), 5.0)
				_autosave()
			_open("journal", id)
		"sample":
			if file.is_new() and file.collect(id, e["room"], GameState.play_time):
				node.collected = true
				GameState.show_message(tr("trace.taken").format({"code": e.get("code", "K"), "place": e.get("spot_label", Brief.Terms.room(file.c, e.room))}), 7.0)
				_autosave()
			elif file.is_new():
				GameState.show_message(tr("trace.already"), 3.0)
			elif file.collect(id, e["room"], GameState.play_time):
				node.collected = true
				GameState.show_message(tr("sample.sealed").format({"code": e.get("code", "A"), "room": Brief.Terms.room(file.c, e.room)}), 6.0)
				_autosave()
			else:
				GameState.show_message(tr("sample.already"), 3.5)
			if file.is_new(): _open("journal", id)
		_:
			var first: bool = file.collect(id, e["room"], GameState.play_time)
			node.collected = true
			if e.has("recording"):
				GameState.play_3d("tape_start", node.global_position, -6.0)
				if first:
					_autosave()
				open_player(id)
				return
			if e["kind"] == "tape":
				GameState.play_3d("tape_start", node.global_position, -6.0)
				var lines: Array = e.get("lines", [String(e["front"])])
				_caption_show(tr("caption.record") + String(e["title"]), String(lines[0]).left(220))
			else:
				GameState.play_2d("paper", -10.0)
			if first:
				_autosave()
			_open("journal", id)


func _open(mode: String, focus := "") -> void:
	# Menu paths can already be suspended, for instance on the way back
	# from the archive recorder. They must not re-enter the field transition.
	var recorder := mode=="recording"
	if (mode=="journal" or recorder) and DisplayServer.get_name()!="headless" and not get_tree().paused:
		# Acquisition is committed synchronously before this point. Lock input
		# immediately and distribute scene suspension, cursor capture, layout
		# and showing the completed surface over successive idle frames.
		item_transition=true
		player.set_controls(false)
		if not focus.is_empty():
			await get_tree().process_frame
			if not is_inside_tree() or GameState._quitting:return
		GameState.reading_case=true
		get_tree().paused=true
		await get_tree().process_frame
		if not is_inside_tree() or GameState._quitting:return
		if is_instance_valid(kit):kit.collapse()
		if is_instance_valid(held_model):held_model.hide()
		GameState.free_cursor()
		if not recorder:hud.hide()
		await get_tree().process_frame
		if not is_inside_tree() or GameState._quitting:return
		if not recorder:
			desk.prime_journal(focus)
			await get_tree().process_frame
			if not is_inside_tree() or GameState._quitting:return
		item_transition=false
	else:
		_pause_for_ui()
		if not recorder:hud.hide()
	if recorder:
		_player_ui.open_player(focus)
	else:
		desk.open_desk(mode,focus)
		# mark_read can run while the page is still hidden.
		if not focus.is_empty():terminal_save.start()

func _desk_closed() -> void:
	if return_to_exit:
		return_to_exit = false
		_autosave()
		_exit_dialog.open(file)
	else:
		_resume()


func _pause_for_ui() -> void:
	if is_instance_valid(kit):kit.collapse()
	if is_instance_valid(held_model):held_model.hide()
	player.set_controls(false)
	GameState.reading_case = true
	get_tree().paused = true
	GameState.free_cursor()


func _return_carrier()->void:
	if is_instance_valid(lifted_carrier):lifted_carrier.show()
	lifted_carrier=null

func _resume() -> void:
	_return_carrier()
	hud.show()
	if is_instance_valid(held_model): held_model.show()
	GameState.reading_case = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	player.set_controls(true)
	_autosave()
	if _pending_scare != "":
		var s := _pending_scare
		_pending_scare = ""
		_scare(s)


func _equip(kind: String) -> void:
	if _taking_sample():return
	field_camera=kind=="camera"
	file.field_camera_active=field_camera
	file.held_tool=kind if kind in ["sample","print","tweezers","lift_tape"] else ""
	var visual:String=("camera" if field_camera else "torch") if file.held_tool.is_empty() else file.held_tool
	if is_instance_valid(kit):kit.select(visual)
	if is_instance_valid(held_model):
		held_model.change_tool(visual)
	else:
		held_model=preload("res://scripts/cases/pavilion_fittings.gd").handheld(player.cam,visual)

func _field_exposure()->void:
	if DisplayServer.get_name()=="headless":return
	item_transition=true
	held_model.shutter=1.
	await get_tree().create_timer(.225).timeout
	if not is_inside_tree():return
	GameState.play_2d("flashlight_click",-15.)
	await capture_field("")

func capture_field(subject:String) -> void:
	# Expose the scene alone for the shutter frame. Preserve the visibility of
	# every layer, including the player's own HUD preferences.
	var overlays:Array=[]
	for layer in [hud,held_model,kit,_caption]:
		if is_instance_valid(layer) and layer.visible:
			overlays.append(layer)
			layer.hide()
	await RenderingServer.frame_post_draw
	if not is_inside_tree():return
	for layer in overlays:
		if is_instance_valid(layer):layer.show()
	await store_photo(subject)

# The worker owns a detached image only. Keep the scene, save and feedback
# on the main thread. Finishing a shot must precede saving or leaving a case.
var _photo_thread:Thread
var _pending_photo:Dictionary={}

func store_photo(subject:String) -> void:
	var folder:=DataDir.p("field_photos")
	var err:=DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	if err==OK and _photo_thread==null:
		var photo:=get_viewport().get_texture().get_image()
		if photo!=null and not photo.is_empty():
			var filename := "%s-%d-%d.jpg"%[file.c.code,int(Time.get_unix_time_from_system()),Time.get_ticks_msec()]
			var path:=ProjectSettings.globalize_path(folder.path_join(filename))
			_pending_photo={"file":filename,"id":subject,"room":level.room_name_at(player.global_position)}
			var worker:=Thread.new()
			if worker.start(photo.save_jpg.bind(path,.94))==OK:
				_photo_thread=worker
				while worker.is_alive():
					await get_tree().process_frame
				if not is_inside_tree() or worker!=_photo_thread:return
				_finish_photo()
			else:
				_record_photo(photo.save_jpg(path,.94)==OK)
			return
	GameState.show_message(tr("Unable to save photograph"),2.)
	if subject.is_empty():item_transition=false

func _finish_photo() -> void:
	if _photo_thread==null:return
	var success:bool=_photo_thread.wait_to_finish()==OK
	_photo_thread=null
	_record_photo(success)

func _record_photo(success:bool)->void:
	var manual:bool=str(_pending_photo["id"]).is_empty()
	if success:
		file.field_photos.append(_pending_photo)
		_autosave()
	_pending_photo={}
	GameState.show_message(tr("Field photograph saved") if success else tr("Unable to save photograph"),2.)
	if manual:item_transition=false

func _exit_tree() -> void:
	# A forced scene change can outlive the camera or the UI. Never touch
	# freed nodes, and never leave the JPEG encoder running after shutdown.
	if _photo_thread!=null:
		_photo_thread.wait_to_finish()
		_photo_thread=null

func _key_turn(unlock:=true,door:HingedDoor=null)->void:
	if not is_instance_valid(held_model) or not _can_act():return
	var previous:String=held_model.tool
	item_transition=true
	held_model.rig.turning_key=unlock
	if door:held_model.lock_point=door.handle_pos()-Vector3.UP*.072
	held_model.change_tool("key")
	await get_tree().create_timer(.62,true).timeout
	if is_instance_valid(held_model):held_model.change_tool(previous)
	item_transition=false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and not player.out_of_reach and not explained_focus and GameState.field_hints and _can_act() and int(file.c.get("diff",file.c.get("level",0)))==0 and not is_instance_valid(player._focus):
		explained_focus=true
		GameState.show_message(tr("Move close and aim at a single item. A usable find shows an action beside the crosshair."),4.0)

func _unhandled_input(event: InputEvent) -> void:
	if field_camera and _can_act() and event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		get_viewport().set_input_as_handled()
		_field_exposure()
		return
	if _can_act() and not event.is_echo():
		if event.is_action_pressed("field_kit"):
			kit.toggle()
			get_viewport().set_input_as_handled()
			return
		var slot := -1
		for i in FieldKit.IDS.size():
			if event.is_action_pressed("tool_"+FieldKit.IDS[i]):
				slot=i
				break
		if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			var direction := 1 if event.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1
			slot=posmod(kit.active+direction,FieldKit.IDS.size())
		if slot>=0:
			_equip(FieldKit.IDS[slot])
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("field_map") and _can_act():
		get_viewport().set_input_as_handled()
		desk.request_map()
		_open("journal")
		return
	if event.is_action_pressed("journal") and _can_act():
		get_viewport().set_input_as_handled()
		_open("journal")
	elif _seated and not _seat_moving and (event.is_action_pressed("interact") or event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		_stand_up()


## Předem vykresli deník a vstup do mapy. Úplný průlet zůstává pro srovnávací měření.
func _prewarm() -> void:
	if DisplayServer.get_name() == "headless":
		return
	# The first physical sheet otherwise loads its paper texture on the input frame.
	desk._t("sheet_typed.png")
	desk._t("sheet_back.png")
	if is_instance_valid(held_model):
		await held_model.warm_document()
	for record: Dictionary in file.c.evidence:
		if record.has("recording"):
			await _player_ui.warm_hardware()
			break
	# The player camera warms the arrival view. Do not render four hidden
	# viewpoints per room while the loading screen covers the whole scene.
	if "--qa-eager" in OS.get_cmdline_user_args():
		var cam:=Camera3D.new()
		cam.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
		cam.fov=GameState.fov
		cam.far=90.
		add_child(cam)
		cam.current=true
		for r:String in level.room_rects:
			var rc:Rect2=level.room_rects[r]
			for k in 4:
				cam.global_transform=Transform3D(Basis(Vector3.UP,k*PI*.5),Vector3(rc.get_center().x,1.6,rc.get_center().y))
				await get_tree().process_frame
		cam.queue_free()
		player.cam.current=true
	# Submit the reverse view behind the loading screen, then return to the
	# player's actual view while the remaining journal pages are warmed.
	var reverse_view: Camera3D
	if level.get_script() == preload("res://scripts/cases/original_case_hospital.gd"):
		reverse_view = Camera3D.new()
		reverse_view.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		reverse_view.fov = player.cam.fov
		reverse_view.far = player.cam.far
		reverse_view.near = player.cam.near
		add_child(reverse_view)
		reverse_view.global_transform = player.cam.global_transform
		reverse_view.rotate_object_local(Vector3.UP, PI)
		reverse_view.make_current()
	var keep: String = desk._tab
	var keep_mode: String = desk.mode
	var selected: String = desk._sel
	var person: String = desk._person
	var trace: String = desk._trace
	var opened: bool = desk._opened
	desk._opened = false # Building an evidence card must not mark a saved record as read.
	desk.mode = "journal"
	for page: String in desk.BOOK_PAGES:
		desk._tab = page
		desk.show()
		desk._redraw()
		await get_tree().process_frame
		if is_instance_valid(reverse_view):
			player.cam.make_current()
			reverse_view.queue_free()
			reverse_view = null
	desk._tab = keep
	for t2 in ["lab", "zaver"]:
		desk.mode = "terminal"
		desk._tab = t2
		desk._redraw()
		await get_tree().process_frame
	desk.mode = keep_mode
	desk._tab = keep
	desk._sel = selected
	desk._person = person
	desk._trace = trace
	desk._opened = opened
	desk._drawn_page.clear()
	desk.hide()
	# rozhodnutí u dveří a obrazovka výsledku (písma, styly) – za načítací obrazovkou, nic se neukládá
	_exit_dialog.open(file)
	await get_tree().process_frame
	_exit_dialog.hide()
	# The actual report is evaluated only when the player confirms submission.
	player.cam.current = true


# ------------------------------------------------------------ místo svědka
func _sit(id: String) -> void:
	_seat_moving = true
	_seated = true
	player.set_controls(false)
	_seat_cam = Camera3D.new()
	_seat_cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_seat_cam.fov = GameState.fov
	add_child(_seat_cam)
	_seat_cam.global_transform = player.cam.global_transform
	_seat_cam.current = true
	var target: Transform3D = level.seat_eye
	target = target.looking_at(level.seat_target, Vector3.UP)
	var tw := create_tween().set_trans(Tween.TRANS_SINE)
	tw.tween_property(_seat_cam, "global_transform", target, 0.9)
	await tw.finished
	_seat_moving = false
	# skutečná kontrola výhledu: paprsek z výšky očí svědka k místu činu
	var q := PhysicsRayQueryParameters3D.create(target.origin, level.seat_target)
	q.collision_mask = 1
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	var blocked := not hit.is_empty() and Vector3(hit["position"]).distance_to(level.seat_target) > 0.3
	report["seat_blocked"] = blocked
	if blocked:
		file.collect(id, file.ev(id)["room"], GameState.play_time)
		level.evidence_nodes[id].collected = true
		GameState.show_message(tr("view.blocked"), 7.0)
	else:
		GameState.show_message(tr("view.clear"), 5.0)
	_autosave()


func _stand_up() -> void:
	_seat_moving = true
	if _seat_cam:
		var tw := create_tween()
		tw.tween_property(_seat_cam, "global_transform", player.cam.global_transform, 0.6)
		await tw.finished
		_seat_cam.queue_free()
		_seat_cam = null
	player.cam.current = true
	_seated = false
	_seat_moving = false
	player.set_controls(true)


# ------------------------------------------------------------ průběh, události, uložení
func _notification(what: int) -> void:
	# Closing the window (title bar X, Alt+F4) keeps the case: save before the engine quits.
	if what == NOTIFICATION_WM_CLOSE_REQUEST and _ready_done and file != null and file.intro_seen:
		_finish_photo()
		_autosave()


func _process(delta: float) -> void:
	if not _ready_done:
		return
	file.play_time += delta if GameState.timing else 0.0
	_save_t += delta
	if _save_t > 20.0 and _can_act():
		_save_t = 0.0
		_autosave()
	if _caption_t > 0.0:
		_caption_t -= delta
		if _caption_t <= 0.0:
			_caption.text = ""
			_caption.hide()
	var role := level.role_at(player.global_position)
	if role != _last_role:
		_last_role = role
		_entered(role)


func _entered(role: String) -> void:
	if role == "":
		return
	for dn: String in level.doors:
		var d: HingedDoor = level.doors[dn]
		if not d.locked and not file.opened_doors.has(dn) and d.key_item != "":
			file.opened_doors[dn] = true
	# druhá strašidelná situace: při prvním návratu na místo činu po poslechu oběti
	if file.has("diktafon") and not file.played_events.has("navrat"):
		_queue_scare("navrat")


func _on_case_changed() -> void:
	if not _ready_done:
		return
	if desk.visible: terminal_save.start()
	hud.case_status(file.found_evidence().size(), file.solved)
	# první strašidelná situace: když hráč získá obě části rozhodného porovnání
	var pairs := [["znak", "znaky"], ["veta", "rozdelovnik"], ["karta_vlastnik", "karta_predani"], ["hlaseni", "pas"], ["svedek", "vyhled"], ["alibi1", "alibi2"]]
	for p: Array in pairs:
		if file.has(p[0]) and file.has(p[1]) and not file.played_events.has("zvonek"):
			_queue_scare("zvonek")


func _queue_scare(id: String) -> void:
	file.played_events[id] = true
	if get_tree().paused:
		_pending_scare = id      # počká, až hráč zavře zápisník
	else:
		_scare(id)


func _scare(id: String) -> void:
	if is_instance_valid(_ambience):
		_ambience.spatial_event(id=="navrat")
	_autosave()


func _caption_show(source: String, text: String) -> void:
	if not GameState.subtitles:
		return
	_caption.text = "[%s]  %s" % [source, text]
	_caption.show()
	_caption_t = 2.8 if source == tr("Sound") else 6.0


func _autosave() -> bool:
	if not terminal_save.is_stopped(): terminal_save.stop()
	if file == null or player == null or not file.result.is_empty():
		return true   # odevzdaný spis se už neukládá (pozice se po zápisu do archivu maže)
	if desk and desk.visible: desk.remember()
	file.map_revision = "hospital-original" if level is OriginalHospital else "pavilion"
	file.player_pos = player.global_position
	file.player_yaw = player.rotation.y
	file.last_room = level.room_name_at(player.global_position)
	file.door_open = {}
	for dn: String in level.doors:
		if level.doors[dn].is_open:
			file.door_open[dn] = level.doors[dn].swing
	var saved: bool = file.save()
	if saved: _save_t = 0.0
	return saved


func _shelve() -> void:
	_autosave()
	report["shelved"] = CaseSession.archive_put(file.to_dict(), "rozpracovaný")
	if leave_scene:
		GameState.change_scene("res://scenes/records_office.tscn")


func _finished(action: String) -> void:
	_autosave()
	CaseSession.archive_put(file.to_dict(), "rozpracovaný")
	get_tree().paused = false
	match action:
		"novy":
			CaseMenu.open_new_on_menu = true
			GameState.change_scene("res://scenes/records_office.tscn")
		_:
			GameState.change_scene("res://scenes/records_office.tscn")
