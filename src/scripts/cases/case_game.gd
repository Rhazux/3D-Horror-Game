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

const FieldEdition:=preload("res://scripts/cases/nc_gen_v6.gd")
const FieldService:=preload("res://scripts/cases/field_service.gd")

func _cannot_start(reason:String)->void:
	_ready_done=false
	push_warning(reason)
	GameState.show_message(reason,6.)
	GameState.change_scene("res://scenes/records_office.tscn")

# The previous save remains live until a complete replacement is on disk.
func _take_custody(fresh:bool,service:String)->bool:
	for e in file.c.evidence:
		if e.kind!="intro" and not is_instance_valid(level.evidence_nodes.get(e.id)):
			return false
	var previous:=CaseFileScript.load_save()
	if previous.is_empty() and CaseFileScript.has_save():return false
	if not previous.is_empty() and not CaseSession.archive_put(previous,"uzavřený" if previous.get("solved",false) else "rozpracovaný"):return false
	if not Career.pin_schedule(file.run_id,str(file.c.code)):return false
	if service!="":
		if not Career.reserve_aid(file.run_id,service):return false
		file.inquiry.aid=service
	if fresh and file.c.get("gen_version")==9:file.inquiry.dispatch_origin=true
	if not _autosave():
		if service!="":Career.release_aid(file.run_id)
		return false
	if fresh:FieldEdition.push_history(file.c)
	return true

func _ready() -> void:
	if not GameState.profile_ready:
		return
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
		if not OS.has_feature("editor"):break
		if a.begins_with("--case-code=") and pending.is_empty() and save.is_empty():
			var code := a.substr(12)
			pending = NG.from_code(code) if NG.is_code(code) else G.from_code(code)
	var fresh:=bool(pending.get("_new_dispatch",false))
	var service:=str(pending.get("_service",""))
	pending.erase("_new_dispatch")
	pending.erase("_service")
	if pending.has("error"):
		CaseSession.pending_case={}
		_cannot_start(str(pending.error))
		return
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
	var field_case:bool=int(file.c.get("gen_version",0)) in [6,7,8,9]
	var errs: Array = preload("res://scripts/cases/nc_gen_v9.gd").validate(file.c) if file.c.get("gen_version")==9 else preload("res://scripts/cases/nc_gen_v8.gd").validate(file.c) if file.c.get("gen_version")==8 else (FieldEdition.validate(file.c) if field_case else file.gen().validate(file.c))
	if file.c.get("gen_version")==7:errs=preload("res://scripts/cases/nc_gen_v7.gd").validate(file.c)
	if field_case and not errs.is_empty():
		_cannot_start("Case validation failed. Your previous file was kept.")
		return
	if not save.is_empty() and file.c.get("gen_version")==9 and file.inquiry.get("dispatch_origin",false):
		# If the first autosave survived a crash before history was committed,
		# recover a real dispatch exactly once. Manual code replays never set this flag.
		if not FieldEdition.load_history().seen.has(file.c.code):FieldEdition.push_history(file.c)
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
	work_wallet=Career.load_profile()
	photo_key=work_wallet.get("photo_key","")
	_equip("camera" if file.field_camera_active else file.held_tool)
	if is_instance_valid(held_model):
		held_model.has_shutter=Career.level_number(int(work_wallet.xp))>=2
		held_model.has_stop=Career.fitted(work_wallet,"stop")
		held_model.rig.fit_shutter(held_model.has_shutter,held_model.has_stop,0)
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
	pause.departure = _pause_departure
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
	terminal_save.timeout.connect(_save_in_background)
	# Regular safety save while walking: a closed window or a crash loses at most a few seconds.
	var safety := Timer.new()
	safety.wait_time = 15.0
	safety.autostart = true
	add_child(safety)
	safety.timeout.connect(func() -> void:
		if _ready_done and file.intro_seen and file.result.is_empty(): _save_in_background())
	desk.edited.connect(terminal_save.start)
	desk.closed.connect(_desk_closed)
	desk.shelve_requested.connect(_shelve)
	desk.finished_requested.connect(_finished)
	desk.player_requested.connect(_record_from_journal)
	desk.replay_requested.connect(_record_from_journal)
	file.changed.connect(_on_case_changed)
	_caption = Label.new()
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.add_theme_font_size_override("font_size", GameState.reading_points(23,27,31))
	_caption.add_theme_color_override("font_color", Color("#fff9e6"))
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
	if field_case:dread.resume_clock(file.inquiry.get("atmosphere",{}))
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
	if not is_inside_tree() or GameState._quitting:return
	if field_case and not save.is_empty() and file.inquiry.has("aid") and not file.inquiry.has("effect"):
		var paid:=Career.aid_state(Career.load_profile(),file.run_id)
		if paid.is_empty():file.inquiry.erase("aid")
		else:FieldService.restore(file,paid)
	if field_case and save.is_empty() and not _take_custody(fresh,service):
		_cannot_start("Could not start this file. Your previous case was kept. "+Career.last_error)
		return
	loading.finish()
	GameState.play_time = file.play_time   # Continue Case keeps the time spent on this case
	GameState.timing = true
	_old_auto_quit=get_tree().auto_accept_quit
	_own_close=true
	get_tree().auto_accept_quit=false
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
	if OS.has_feature("editor") and "--benchmark" in OS.get_cmdline_user_args():
		_benchmark()
	elif OS.has_feature("editor") and "--walk" in OS.get_cmdline_user_args():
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
		load("res://scripts/dev/benchmark.gd").moments.append(["první otevření úvodních desek", intro_ms[0], intro_ms[1]])
	var passes := 1
	for a in OS.get_cmdline_user_args():
		if not OS.has_feature("editor"):break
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
		load("res://scripts/dev/benchmark.gd").moments.append([name, first, worst])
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
	await load("res://scripts/dev/benchmark.gd").walk(get_tree(), player, route, "prochazka", extra, ui_end, passes)


func _benchmark() -> void:
	var stops := []
	for r: String in level.room_rects:
		var rect: Rect2 = level.room_rects[r]
		var p := Vector3(rect.position.x + 1.2, 0.05, rect.position.y + 1.2)
		if not _floor_ok(p):
			p = Vector3(rect.get_center().x, 0.05, rect.get_center().y)
		stops.append([file.room_name(r), p])
	await load("res://scripts/dev/benchmark.gd").run(get_tree(), player, stops, "pripad", "spis " + String(file.c.get("code", "")))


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
		if file.c.has("record_scene") and file.result.is_empty():_save_in_background()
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


func _record_from_journal(id:String, index:=-1)->void:
	_return_to_tape_card=true
	desk.remember()
	desk.hide()
	# The journal already holds the pause. Open the deck before selecting
	# the line so a rebuild cannot replace the requested position.
	await _open("recording",id)
	if index<0 or not is_instance_valid(_player_ui) or not _player_ui.visible:return
	var panel=_player_ui.conversation
	if not is_instance_valid(panel) or panel.eid!=id or index>=panel.track.cues.size():return
	panel.choose(index)
	if panel.player.stream:panel.replay()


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
	if _depart!="" or not file.result.is_empty():return
	_depart="submitting"
	var filed:=await _save_before_leave()
	if not is_inside_tree():return
	_depart=""
	if not filed:
		_depart="submit"
		_failure_message="The report draft could not be saved. Check disk space and write access."
		report["archive_ok"]=false
		_show_save_failure()
		return
	if not file.result.is_empty():
		return   # dvojí odevzdání
	var r: Dictionary = file.submit()
	r["reward"] = Career.compute(r, file, String(file.c.get("code", "")))
	if r.reward.is_empty():
		file.result = {}
		file.solved = false
		GameState.show_message("Report could not be verified. Your draft is still open.",6.)
		return
	var d: Dictionary = file.to_dict()
	d["board"]=preload("res://scripts/cases/unit_wall.gd").snapshot(file)
	var ok: bool = CaseSession.archive_put(d, "uzavřený", r)
	# Only an isolated editor fixture may simulate an interrupted award.
	var interrupted:bool=OS.has_feature("editor") and not DataDir.is_default() and ("--crash-before-profile" in OS.get_cmdline_user_args() or report.get("crash_before_profile", false))
	if ok and not interrupted:
		r["career"] = Career.claim(file.run_id, r["reward"])
	var note := ""
	if ok and r.has("career") and not r.career.get("saved",true):note=Career.last_error
	if ok:
		CaseFileScript.clear_save()
	else:
		file.result={}
		file.solved=false
		report["archive_ok"]=false
		_depart="submit"
		_failure_message="The report was not filed. Your saved draft is still available."
		_show_save_failure()
		return
	report["submitted"] = r
	report["archive_ok"] = ok
	var attempt_no := 0
	for x: Dictionary in CaseSession.archive():
		if x.get("run_id", "") == file.run_id:
			attempt_no = int(x.get("attempt_no", 0))
			break
	GameState.play_2d("nurse_bell" if r["solved"] else "paper", -12.0, 0.85)
	_result.show_result(r, {"can_revise":ok and r.get("career",{}).get("saved",false),"case": file.c, "title": file.c["title"], "code": file.c.get("code", ""), "attempt_no": attempt_no, "pav_name": file.c.get("pav_name", "")}, false, note)


func _on_result_action(act: String) -> void:
	if act=="revise":
		if file.result.is_empty() or file.solved or not file.result.get("career",{}).get("saved",false):return
		_join_save()
		var old_id:String=file.run_id
		var submitted:Dictionary=file.result
		file.inquiry.get_or_add("photo_ancestors",[]).append(old_id)
		file.run_id=Crypto.new().generate_random_bytes(16).hex_encode()
		file.result={}
		var aid:String=file.inquiry.get("aid","")
		file.inquiry.erase("aid")
		if not Career.pin_schedule(file.run_id,file.c.code) or not file.save():
			file.result=submitted
			file.run_id=old_id
			file.inquiry.photo_ancestors.pop_back()
			if aid!="":file.inquiry.aid=aid
			GameState.show_message("Could not save your revision. The submitted report remains in the archive.",5.)
			return
		_result.hide()
		return_to_exit=true
		_open("protocol")
		return
	if act in ["workshop","try"]:CaseSession.return_station=act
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
	if file.ev(id).get("seal",false) and not file.has(id):
		if file.field_pending()!="" and not file.ev(id).has("fit_test"):
			GameState.show_message("Detail sealed. "+file.field_lead(),5.)
			return
		var method:String=file.ev(id).get("apparatus","light")
		if method=="light" and (not file.held_tool.is_empty() or field_camera or not player.flashlight_on or player.flashlight_dead):
			GameState.show_message("Take out your flashlight (1) and switch it on (F). Check the edge with E.",5.)
			return
		if (method=="frame" and not field_camera) or (method=="lift" and file.held_tool!="tweezers"):
			GameState.show_message(file.c.final_instruction,5.)
			return
		dread.quiet_detail()
		item_transition=true
		if method=="lift":
			if not await node.lift_guard(held_model):
				item_transition=false
				GameState.show_message("Move closer to the loose edge. Keep it in view while lifting.",4.)
				return
		else:
			await node.reveal_edge()
		if method=="frame" and is_inside_tree() and player.controls_enabled and not get_tree().paused:
			if is_instance_valid(held_model):held_model.shutter=1.
			GameState.play_3d("flashlight_click",node.global_position,-9.,.7)
			if DisplayServer.get_name()!="headless":await capture_field(id)
		item_transition=false
		if not is_inside_tree() or not _can_act():return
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
				_save_in_background()
			_open("journal", id)
		"trait":
			if file.collect(id, e["room"], GameState.play_time):
				node.collected = true
				GameState.show_message("Evidence added — press %s to review" % Brief.key_name("journal"), 5.0)
				_save_in_background()
			_open("journal", id)
		"sample":
			if file.is_new() and file.collect(id, e["room"], GameState.play_time):
				node.collected = true
				GameState.show_message(tr("trace.taken").format({"code": e.get("code", "K"), "place": e.get("spot_label", Brief.Terms.room(file.c, e.room))}), 7.0)
				_save_in_background()
			elif file.is_new():
				GameState.show_message(tr("trace.already"), 3.0)
			elif file.collect(id, e["room"], GameState.play_time):
				node.collected = true
				GameState.show_message(tr("sample.sealed").format({"code": e.get("code", "A"), "room": Brief.Terms.room(file.c, e.room)}), 6.0)
				_save_in_background()
			else:
				GameState.show_message(tr("sample.already"), 3.5)
			if file.is_new(): _open("journal", id)
		_:
			var first: bool = file.collect(id, e["room"], GameState.play_time)
			node.collected = true
			if e.has("recording"):
				GameState.play_3d("tape_start", node.global_position, -6.0)
				if first:
					_save_in_background()
				open_player(id)
				return
			if e["kind"] == "tape":
				GameState.play_3d("tape_start", node.global_position, -6.0)
				var lines: Array = e.get("lines", [String(e["front"])])
				_caption_show(tr("caption.record") + String(e["title"]), String(lines[0]).left(220))
			else:
				GameState.play_2d("paper", -10.0)
			if first:
				_save_in_background()
			_open("journal", id)


func _open(mode: String, focus := "") -> void:
	# Menu paths can already be suspended, for instance on the way back
	# from the archive recorder. They must not re-enter the field transition.
	var recorder := mode=="recording"
	if (mode=="journal" or recorder) and DisplayServer.get_name()!="headless" and not get_tree().paused:
		# Acquisition is already in the case and its save snapshot. Lock input
		# immediately and distribute scene suspension, cursor capture, layout
		# and showing the completed surface over successive idle frames.
		item_transition=true
		var restore_pause := pause.is_processing_unhandled_input()
		pause.set_process_unhandled_input(false)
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
			var rebuilt: bool = await desk.prime_journal(focus)
			if not is_inside_tree() or GameState._quitting:return
			if rebuilt:
				await get_tree().process_frame
				if not is_inside_tree() or GameState._quitting:return
		pause.set_process_unhandled_input(restore_pause)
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
	_save_in_background()
	if _pending_scare != "":
		var s := _pending_scare
		_pending_scare = ""
		_scare(s)


func _equip(kind: String) -> void:
	if _taking_sample():return
	_clear_trace()
	field_camera=kind=="camera"
	file.field_camera_active=field_camera
	file.held_tool=kind if kind in ["sample","print","tweezers","lift_tape"] else ""
	var visual:String=("camera" if field_camera else "torch") if file.held_tool.is_empty() else file.held_tool
	if is_instance_valid(kit):kit.select(visual)
	if is_instance_valid(held_model):
		held_model.change_tool(visual)
	else:
		held_model=preload("res://scripts/cases/pavilion_fittings.gd").handheld(player.cam,visual)

const Photos:=preload("res://scripts/cases/field_photo.gd")
var photo_key:=""
var ghost:TextureRect
var reference_shot:Dictionary={}
func _clear_trace()->void:
	if is_instance_valid(ghost):ghost.queue_free()
	ghost=null
	reference_shot={}

func _viewfinder(slot:int)->void:
	if is_instance_valid(ghost):
		var same:bool=ghost.get_meta("slot")==slot
		_clear_trace()
		if same:return
	if Career.level_number(work_wallet.xp)<3 or (slot==1 and not Career.fitted(work_wallet,"twin")):
		GameState.show_message("Viewfinder trace requires Level 3." if slot==0 else "Fit Twin frame to use a second trace.",3.)
		return
	var room:String=level.room_name_at(player.global_position)
	var view:=Photos.capture(file,player.cam,room,photo_key)
	var picks:Dictionary=file.inquiry.get("work",{}).get("frames",{}).get(room,{})
	for i in range(file.field_photos.size()-1,-1,-1):
		var shot:Dictionary=file.field_photos[i]
		if not Photos.belongs(shot,file,photo_key) or not Photos.compatible(shot,view):continue
		if shot.file!=picks.get(str(slot),shot.file if slot==0 else ""):continue
		var pic:=Photos.texture(shot)
		if pic==null:continue
		ghost=TextureRect.new()
		ghost.set_meta("slot",slot)
		ghost.texture=pic
		ghost.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		ghost.mouse_filter=Control.MOUSE_FILTER_IGNORE
		ghost.modulate.a=clampf(float(picks.get("opacity",.35)),.1,.8)
		hud.add_child(ghost)
		hud.move_child(ghost,0)
		ghost.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		reference_shot=shot
		GameState.show_message("Frame %s   ·   Line up by hand. Press %s again to clear."%["AB"[slot],"GH"[slot]],3.)
		return
	GameState.show_message("Choose a photograph from this room and field of view in J. Other views stay in the album.",4.)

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
	_clear_trace()
	if photo_key.is_empty():photo_key=Photos.account(true)
	if photo_key.is_empty():
		GameState.show_message("Could not save your camera identity.",3.)
		if subject.is_empty():item_transition=false
		return
	var exposure:=Photos.capture(file,player.cam,level.room_name_at(player.global_position),photo_key)
	var overlays:Array=[]
	for layer in [hud,held_model,kit,_caption]:
		if is_instance_valid(layer) and layer.visible:
			overlays.append(layer)
			layer.hide()
	await RenderingServer.frame_post_draw
	if not is_inside_tree():return
	for layer in overlays:
		if is_instance_valid(layer):layer.show()
	await store_photo(subject,exposure)

# The renderer owns the readback. Nothing here dereferences the player or
# viewport from the rendering thread, including during scene teardown.
class Exposure extends RefCounted:
	# Freeze every row at exposure time, but retire only one strip per frame.
	# This bounds the CPU staging copy without resampling the photograph.
	const STRIPS := 6
	var received := false
	var asynchronous := false
	var fallback: Image
	var size: Vector2i
	var parts: Array[PackedByteArray] = []
	var delivered := 0
	# Render thread only. There is one temporary texture, never a second viewport.
	var _array := RID()
	var _next := 0

	func enqueue(view: RID) -> void:
		var rd := RenderingServer.get_rendering_device()
		if rd:
			var texture := RenderingServer.texture_get_rd_texture(view)
			if texture.is_valid() and rd.texture_is_valid(texture):
				var fmt := rd.texture_get_format(texture)
				if fmt and fmt.format in [RenderingDevice.DATA_FORMAT_R8G8B8A8_UNORM, RenderingDevice.DATA_FORMAT_R8G8B8A8_SRGB] \
						and fmt.usage_bits & RenderingDevice.TEXTURE_USAGE_CAN_COPY_FROM_BIT \
						and fmt.mipmaps == 1 and fmt.array_layers == 1 and fmt.height >= STRIPS * STRIPS:
					if _freeze(rd, texture, fmt):
						advance()
						return
		# Compatibility path always reads the original shutter frame.
		_fallback.call_deferred(RenderingServer.texture_2d_get(view))

	func _freeze(rd: RenderingDevice, source: RID, fmt: RDTextureFormat) -> bool:
		var desc := RDTextureFormat.new()
		desc.texture_type = RenderingDevice.TEXTURE_TYPE_2D_ARRAY
		desc.array_layers = STRIPS
		desc.format = fmt.format
		desc.width = fmt.width
		desc.height = ceili(float(fmt.height) / STRIPS)
		desc.usage_bits = RenderingDevice.TEXTURE_USAGE_CAN_COPY_TO_BIT | RenderingDevice.TEXTURE_USAGE_CAN_COPY_FROM_BIT | RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT
		_array = rd.texture_create(desc, RDTextureView.new())
		if not _array.is_valid():
			return false
		size = Vector2i(fmt.width, fmt.height)
		for index in STRIPS:
			var y := index * desc.height
			var rows := mini(desc.height, size.y - y)
			if rd.texture_copy(source, _array, Vector3(0, y, 0), Vector3.ZERO, Vector3(size.x, rows, 1), 0, 0, 0, index) != OK:
				release()
				return false
		return true

	func advance() -> void:
		if not _array.is_valid() or _next >= STRIPS:
			return
		var rd := RenderingServer.get_rendering_device()
		if rd.texture_get_data_async(_array, _next, _receive.bind(_next)) != OK:
			release()
			_fallback.call_deferred(null)
			return
		_next += 1

	func release() -> void:
		if _array.is_valid():
			RenderingServer.get_rendering_device().free_rid(_array)
			_array = RID()

	func _receive(bytes: PackedByteArray, index: int) -> void:
		_deliver.call_deferred(bytes, index)

	func _deliver(bytes: PackedByteArray, index: int) -> void:
		if received:
			return
		if parts.is_empty():
			parts.resize(STRIPS)
		parts[index] = bytes
		delivered += 1
		if delivered == STRIPS:
			asynchronous = true
			received = true

	func _fallback(image: Image) -> void:
		fallback = image
		received = true

	func save(path: String) -> Error:
		var photo := fallback
		if asynchronous:
			var pixels := PackedByteArray()
			var stride := size.x * 4 * ceili(float(size.y) / STRIPS)
			for strip in parts:
				if strip.size() != stride:
					return ERR_INVALID_DATA
				pixels.append_array(strip)
			# The final array layer may have unused rows at non-divisible heights.
			pixels.resize(size.x * size.y * 4)
			photo = Image.create_from_data(size.x, size.y, false, Image.FORMAT_RGBA8, pixels)
		if photo == null or photo.is_empty():
			return ERR_INVALID_DATA
		return photo.save_jpg(path, .94)


var _photo_thread: Thread
var _pending_photo: Dictionary = {}
var _readback: Exposure
var _restore_auto_quit := false
var _last_photo_async := false

func store_photo(subject: String,exposure:Dictionary={}) -> void:
	if exposure.is_empty():
		if photo_key.is_empty():photo_key=Photos.account(true)
		if photo_key.is_empty():return
		exposure=Photos.capture(file,player.cam,level.room_name_at(player.global_position),photo_key)
	var folder := DataDir.p("field_photos")
	if not _pending_photo.is_empty():
		return
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder)) != OK:
		GameState.show_message(tr("Unable to save photograph"), 2.)
		if subject.is_empty():
			item_transition = false
		return
	var filename := "%s-%d-%d.jpg" % [file.c.code, int(Time.get_unix_time_from_system()), Time.get_ticks_msec()]
	var path := ProjectSettings.globalize_path(folder.path_join(filename))
	_pending_photo = exposure.merged({"file":filename,"id":subject})
	var shot := Exposure.new()
	_readback = shot
	_restore_auto_quit = get_tree().auto_accept_quit
	get_tree().auto_accept_quit = false
	RenderingServer.call_on_render_thread(shot.enqueue.bind(get_viewport().get_texture().get_rid()))
	# A driver which never delivers a frame (e.g. a lost device) must not
	# trap the player. A late callback only owns its private Exposure.
	var deadline := Time.get_ticks_msec() + 3000
	var queued := 1
	while not shot.received and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
		if not is_inside_tree() or _readback != shot:
			return
		if queued < Exposure.STRIPS and not shot.received:
			RenderingServer.call_on_render_thread(shot.advance)
			queued += 1
	RenderingServer.call_on_render_thread(shot.release)
	_readback = null
	_last_photo_async = shot.asynchronous
	var worker := Thread.new()
	if not shot.received:
		await _record_photo(false)
	elif worker.start(shot.save.bind(path)) == OK:
		_photo_thread = worker
		while worker.is_alive():
			await get_tree().process_frame
			if not is_inside_tree() or worker != _photo_thread:
				return
		await _finish_photo()
	else:
		await _record_photo(shot.save(path) == OK)


func _save_before_leave() -> bool:
	while not _pending_photo.is_empty():
		await get_tree().process_frame
		if not is_inside_tree():
			return false
	return _autosave()


func _finish_photo() -> void:
	if _photo_thread==null:return
	var success:bool=_photo_thread.wait_to_finish()==OK
	_photo_thread=null
	await _record_photo(success)

func _record_photo(success:bool)->void:
	var manual:bool=str(_pending_photo["id"]).is_empty()
	success=success and Photos.belongs(_pending_photo,file,photo_key) and _pending_photo.run==file.run_id
	if success:
		file.field_photos.append(_pending_photo)
		await _save_in_background()
		if not is_inside_tree():return
	_pending_photo={}
	get_tree().auto_accept_quit = _restore_auto_quit
	GameState.show_message(tr("Field photograph saved") if success else tr("Unable to save photograph"),2.)
	if manual:item_transition=false

func _exit_tree() -> void:
	_join_save()
	if not _pending_photo.is_empty():
		get_tree().auto_accept_quit = _restore_auto_quit
	if _own_close:get_tree().auto_accept_quit=_old_auto_quit
	if _readback:
		RenderingServer.call_on_render_thread(_readback.release)
		_readback = null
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

var work_wallet:Dictionary
var grazing:=false
var beam_angle:=12
func _side_light(event:InputEventKey)->bool:
	if event.keycode not in [KEY_R,KEY_BRACKETLEFT,KEY_BRACKETRIGHT,KEY_T,KEY_Y]:return false
	if field_camera or not file.held_tool.is_empty() or _taking_sample() or not is_instance_valid(held_model):return false
	if Career.level_number(int(work_wallet.xp))<2:return false
	if event.alt_pressed or event.ctrl_pressed or event.meta_pressed:return false
	for action in InputMap.get_actions():
		if not action.begins_with("ui_") and event.is_action_pressed(action):return false
	var stop:=Career.fitted(work_wallet,"stop")
	var note:=""
	match event.keycode:
		KEY_R:grazing=not grazing
		KEY_BRACKETLEFT,KEY_BRACKETRIGHT:
			grazing=true
			beam_angle=clampi(beam_angle+(2 if event.keycode==KEY_BRACKETRIGHT else -2),-24,24)
		KEY_T:
			if not stop or not grazing:return false
			if not Career.remember_angle(beam_angle):
				GameState.show_message(Career.last_error,3.)
				return true
			work_wallet.adjustments.stop=beam_angle
			note="Stop set   ·   "
		KEY_Y:
			if not stop:return false
			if not work_wallet.adjustments.has("stop"):
				GameState.show_message("Use R for side light and T to set your first stop.",3.)
				return true
			grazing=true
			beam_angle=int(work_wallet.adjustments.stop)
			note="Stop recalled   ·   "
	held_model.switch_pulse=1.
	held_model.side_light=grazing
	held_model.beam_angle=beam_angle
	if held_model.rig.kind=="torch":
		held_model.rig.fit_shutter(true,stop,beam_angle if grazing else 0)
	if not player.flashlight_on:player.set_flashlight(true)
	var hint:="Side light   ·   %d°    [ / ] Adjust    R Normal"%beam_angle if grazing else "Normal beam    R Side light"
	if stop and grazing:hint+="    T Set    Y Recall"
	GameState.show_message(note+hint,3.8)
	return true

func _unhandled_input(event: InputEvent) -> void:
	if field_camera and event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_G,KEY_H] and _can_act():
		_viewfinder(int(event.keycode==KEY_H))
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and _can_act() and _side_light(event):
		get_viewport().set_input_as_handled()
		return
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
	if what == NOTIFICATION_WM_CLOSE_REQUEST and _own_close and is_inside_tree():
		_departure("quit")


func _process(delta: float) -> void:
	if is_instance_valid(ghost) and (not field_camera or not _can_act() or not Photos.compatible(reference_shot,Photos.capture(file,player.cam,level.room_name_at(player.global_position),photo_key))):_clear_trace()
	if not _ready_done:
		return
	file.play_time += delta if GameState.timing else 0.0
	_save_t += delta
	if _save_t > 20.0 and _can_act():
		_save_t = 0.0
		_save_in_background()
	if _caption_t > 0.0:
		_caption_t -= delta
		if _caption_t <= 0.0:
			_caption.text = ""
			_caption.hide()
	var role := level.role_at(player.global_position)
	if role != _last_role:
		_last_role = role
		if role!="":
			file.inquiry.get_or_add("visited",{})[level.room_name_at(player.global_position)]=true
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
	if int(file.c.get("gen_version",0)) in [6,7,8,9]:
		GameState.set_objective(file.field_question())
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
	if int(file.c.get("gen_version",0)) in [6,7,8,9]:
		dread.request_room_event()
	elif is_instance_valid(_ambience):
		_ambience.spatial_event(id=="navrat")
	_autosave()


func _caption_show(source: String, text: String) -> void:
	if not GameState.subtitles:
		return
	_caption.text = "[%s]  %s" % [source, text]
	_caption.show()
	_caption_t = 2.8 if source == tr("Sound") else 6.0


# One writer per open case. Scene changes, submission, normal quit and all
# explicit checkpoints drain it before writing or deleting either generation.
# Keep one durable write in flight. Pool threads outlive a snapshot, so a
# short write never leaves the main thread waiting for Windows thread teardown.
class CaseWrite extends RefCounted:
	var job := -1
	var saved := false

	func run(path: String, snapshot: Dictionary) -> void:
		saved = CaseFileScript.write_snapshot(path, snapshot)


var _save_writer: CaseWrite


func _join_save() -> void:
	if not _save_writer:
		return
	var result := WorkerThreadPool.wait_for_task_completion(_save_writer.job)
	var saved := result == OK and _save_writer.saved
	_save_writer = null
	if is_instance_valid(desk) and desk.has_method("save_finished"):desk.save_finished(saved)
	if not saved and is_inside_tree() and not GameState._quitting:
		GameState.show_message("Case save failed. Check free disk space before leaving.", 4.0)


func _save_in_background() -> void:
	if _depart!="" and _pending_photo.is_empty():return
	if DisplayServer.get_name() == "headless":
		_autosave()
		return
	_join_save()
	if not _prepare_save():
		return
	var snapshot: Dictionary = file.to_dict().duplicate(true)
	var path := ProjectSettings.globalize_path(CaseFileScript.save_path())
	var writer := CaseWrite.new()
	writer.job = WorkerThreadPool.add_task(writer.run.bind(path, snapshot), false, "Case snapshot")
	if writer.job < 0:
		_autosave()
		return
	_save_writer = writer
	_save_t = 0.0
	while writer == _save_writer and not WorkerThreadPool.is_task_completed(writer.job):
		await get_tree().process_frame
		if not is_inside_tree():
			return
	if writer == _save_writer:
		_join_save()


func _prepare_save() -> bool:
	if not terminal_save.is_stopped(): terminal_save.stop()
	if file == null or player == null or not file.result.is_empty():
		return false   # odevzdaný spis se už neukládá (pozice se po zápisu do archivu maže)
	if desk and desk.visible: desk.remember()
	if desk and desk.has_method("save_started"):desk.save_started()
	if dread and int(file.c.get("gen_version",0)) in [6,7,8,9]:file.inquiry.atmosphere=dread.snapshot_clock()
	file.map_revision = "hospital-original" if level is OriginalHospital else "pavilion"
	file.player_pos = player.global_position
	file.player_yaw = player.rotation.y
	file.last_room = level.room_name_at(player.global_position)
	file.door_open = {}
	for dn: String in level.doors:
		if level.doors[dn].is_open:
			file.door_open[dn] = level.doors[dn].swing
	return true


func _autosave() -> bool:
	_join_save()
	if not _prepare_save():
		return true
	var saved: bool = file.save()
	if desk and desk.has_method("save_finished"):desk.save_finished(saved)
	if saved: _save_t = 0.0
	return saved


func _shelve() -> void:
	_departure("office")


func _finished(action: String) -> void:
	_departure("novy" if action=="novy" else "office")


var _own_close := false
var _old_auto_quit := true
var _depart := ""
var _save_alert: ConfirmationDialog
var _discard_warning := false
var _failure_message := ""
var _was_captured := false


func _pause_departure(target: String) -> void:
	_departure("quit" if target.is_empty() else "office")


func _depart_forever(action: String) -> void:
	if not leave_scene:
		_depart=""
		return
	if action=="quit":
		GameState.quit_game()
		return
	get_tree().paused=false
	GameState.reading_case=false
	if action=="novy":CaseMenu.open_new_on_menu=true
	GameState.change_scene("res://scenes/records_office.tscn")


# A checkpoint and its archive entry must come from the same exact, read-back
# document. Never advance on the strength of the older recovery slot.
func _depart_write() -> bool:
	_join_save()
	if not _prepare_save():return false
	var doc:Dictionary=file.to_dict()
	doc["checkpoint_id"]=Crypto.new().generate_random_bytes(16).hex_encode()
	var path:=ProjectSettings.globalize_path(CaseFileScript.save_path())
	_failure_message="The working file could not be verified. Check disk space and write access."
	var ok:bool=CaseFileScript.write_snapshot(path,doc)
	var saved:=CaseFileScript._slot(path) if ok else {}
	ok=ok and saved.get("checkpoint_id","")==doc.checkpoint_id and saved.get("run_id","")==file.run_id
	if desk.has_method("save_finished"):desk.save_finished(ok)
	if not ok:return false
	_save_t=0.
	_failure_message="The working file was saved, but its archive copy could not be verified."
	if not CaseSession.archive_put(saved,"rozpracovaný"):return false
	var archive:=CaseSession.archive()
	if CaseSession.archive_blocked:return false
	for row:Dictionary in archive:
		if row.get("run_id","")==file.run_id and row.status=="rozpracovaný":
			return row.save==saved
	return false


func _departure(action:String) -> void:
	if _depart!="" or GameState._quitting:return
	_depart=action
	if not file.result.is_empty() and report.get("archive_ok",false):
		_depart_forever(action)
		return
	report["shelved"]=false
	while not _pending_photo.is_empty():
		await get_tree().process_frame
		if not is_inside_tree():return
	if not _depart_write():
		_show_save_failure()
		return
	report["shelved"]=true
	_depart_forever(action)


func _show_save_failure() -> void:
	if not is_instance_valid(_save_alert):
		_save_alert=ConfirmationDialog.new()
		_save_alert.process_mode=Node.PROCESS_MODE_ALWAYS
		_save_alert.theme=UITheme.paper_theme()
		_save_alert.exclusive=true
		_save_alert.unresizable=true
		_save_alert.get_cancel_button().text="Stay here"
		_save_alert.confirmed.connect(_retry_departure)
		_save_alert.canceled.connect(_stay_after_failure)
		_save_alert.add_button("Leave without saving…",true,"discard")
		_save_alert.custom_action.connect(func(_choice:String):
			_discard_warning=true
			_save_alert.title="Leave without saving?"
			_save_alert.dialog_text="Any changes since your last successful save may be lost.\nThe previous files will stay on disk."
			_save_alert.get_ok_button().text="Leave anyway"
			_save_alert.get_cancel_button().grab_focus())
		add_child(_save_alert)
	_was_captured=Input.mouse_mode==Input.MOUSE_MODE_CAPTURED
	get_tree().paused=true
	GameState.free_cursor()
	_discard_warning=false
	_save_alert.title="Your case is still open"
	_save_alert.get_ok_button().text="Retry save"
	_save_alert.dialog_text=_failure_message+"\nYou can retry or keep investigating."
	_save_alert.popup_centered()
	_save_alert.get_cancel_button().grab_focus()


func _stay_after_failure() -> void:
	_save_alert.hide()
	_depart=""
	_discard_warning=false
	if _was_captured or not (desk.visible or _player_ui.visible or pause.is_open or _intro.visible or _exit_dialog.visible or _result.visible):
		_resume()


func _retry_departure() -> void:
	_save_alert.hide()
	var action:=_depart
	if _discard_warning:
		_depart_forever(action)
		return
	_depart=""
	if action=="submit":
		_submit()
	else:
		_departure(action)
