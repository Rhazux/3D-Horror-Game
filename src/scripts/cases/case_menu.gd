class_name CaseMenu
extends Control
## Služebna: volba obtížnosti, převzetí spisu (briefing) a archiv spisů.
## Vzhled: otevřená papírová složka na stole – štítky, strojopis, razítka, polaroid oběti.

const Terms := preload("res://scripts/cases/case_terms.gd")

const G := preload("res://scripts/cases/case_generator.gd")
const NG := preload("res://scripts/cases/nc_generator.gd")
const V6 := preload("res://scripts/cases/nc_gen_v6.gd")
var selected_aid:=""
const V3 := preload("res://scripts/cases/nc_gen_v3.gd")
const ND := preload("res://scripts/cases/nc_data.gd")
const CaseFileScript := preload("res://scripts/cases/case_file.gd")
const UI := "res://assets/ui/"
const F := "res://assets/fonts/"
const DESIGN := Vector2(1600, 940)
const INK := Color("#191612")
const INK_SOFT := Color("#403326")
const INK_BLUE := Color("#1f3550")
const RED := Color("#a3241c")
const LEVEL_COLORS := [Color("#4f7a4a"), Color("#3f6385"), Color("#b5822c"), Color("#a3241c")]

static var open_new_on_menu := false
static var prepared: Dictionary = {}     # připravený spis (opakované otevření náhledu = stejný obsah)

signal dispatch_requested
signal practice_requested
signal equipment_changed
signal closed
signal shelve_failed

var _level := 0
var handbook_shell: TextureRect
var _root := Control.new()
var _left := VBoxContainer.new()
var _right := VBoxContainer.new()
var _busy := false
var _job: Thread

func _exit_tree() -> void:
	if _job and _job.is_started():
		_job.wait_to_finish()

var _f_title: Font
var _f_body: Font
var _f_italic: Font
var _f_semi: Font
var _f_type: Font
static var issued_tool := ""
static var _tex := {}
static var _pending_photos := {}
# The paper and frame are required by the menu shell. The four larger photographs
# are requested on arrival and assigned to their own card only when ready.
const BOARD_PHOTOS := ["pavilon_prijem.jpg", "pavilon_provoz.jpg", "pavilon_zasobovani.jpg", "pavilon_hudba.jpg"]
var retained := false
var _photo_slots: Dictionary = {}
var board_locale := ""
var board_large := false

static func warm_board_art() -> void:
	for art in BOARD_PHOTOS:
		var path := UI + str(art)
		if not _tex.has(art) and not _pending_photos.has(art):
			# RendererDummy texture allocation can race between the four worker loads.
			# Load the same art serially there. Keep async loading for graphical play.
			if DisplayServer.get_name() == "headless":
				_tex[art] = load(path)
			elif ResourceLoader.load_threaded_request(path) == OK:
				_pending_photos[art] = true

static func collect_art(wait:bool=false)->void:
	for key:String in _pending_photos.keys():
		var path:=UI+key
		var status:=ResourceLoader.load_threaded_get_status(path)
		if status==ResourceLoader.THREAD_LOAD_IN_PROGRESS and not wait:continue
		_pending_photos.erase(key)
		if status==ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:continue
		var texture:=ResourceLoader.load_threaded_get(path)
		if texture is Texture2D:_tex[key]=texture

func _t(n: String) -> Texture2D:
	if not _tex.has(n):
		_tex[n] = load(UI + n)
	return _tex[n]

func _process(_delta: float) -> void:
	collect_art()
	for key: String in _photo_slots.keys():
		if not is_instance_valid(_photo_slots[key]) or not _photo_slots[key].is_inside_tree():
			_photo_slots.erase(key)
			continue
		var slot: TextureRect = _photo_slots[key]
		if _tex.has(key):
			slot.texture=_tex[key]
			_photo_slots.erase(key)
			continue
		if not _pending_photos.has(key):
			push_error("Could not load address photograph: " + UI + key)
			_photo_slots.erase(key)
	set_process(not _photo_slots.is_empty())

func open_board() -> void:
	GameState.prepare_case_scene()
	show()
	if _language_page != show_maps or board_locale != TranslationServer.get_locale() or board_large != GameState.text_large:
		show_maps()
	else:
		var next_button := _right.find_child("NextAddress", true, false) as Button
		if next_button:
			next_button.grab_focus()

func _sz(n: int) -> int:
	return n + (4 if GameState.text_large else 0)


func _ready() -> void:
	set_process(false)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_f_title = load(F + "Anton-Regular.ttf")
	_f_body = load(F + "CrimsonText-SemiBold.ttf")
	_f_italic = load(F + "CrimsonText-Italic.ttf")
	_f_semi = load(F + "CrimsonText-SemiBold.ttf")
	_f_type = load(F + "texgyrecursor-bold.otf")
	theme = _theme()
	var shade := ColorRect.new()
	shade.color = Color(0.0, 0.0, 0.0, 0.8)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	_root.size = DESIGN
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	var tab := Panel.new()
	var tsb := StyleBoxTexture.new()
	tsb.texture = _t("folder_manila.png")
	tab.add_theme_stylebox_override("panel", tsb)
	tab.position = Vector2(80, 6)
	tab.size = Vector2(420, 70)
	_root.add_child(tab)
	var tl := _lbl(tr("select.unit"), 20, INK_SOFT, _f_title)
	tl.position = Vector2(100, 20)
	_root.add_child(tl)
	var back := TextureRect.new()
	back.texture = _t("folder_manila.png")
	back.stretch_mode = TextureRect.STRETCH_SCALE
	back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	back.position = Vector2(40, 50)
	back.size = Vector2(1520, 880)
	_root.add_child(back)
	for i in 2:
		var sheet := TextureRect.new()
		sheet.texture = _t("sheet_typed.png" if i == 1 else "page_plain.png")
		sheet.stretch_mode = TextureRect.STRETCH_SCALE
		sheet.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sheet.position = Vector2(76 + i * 744, 80 + i * 6)
		sheet.size = Vector2(716, 830)
		sheet.rotation = deg_to_rad(-0.6 if i == 0 else 0.5)
		_root.add_child(sheet)
	for side in 2:
		var sc := ScrollContainer.new()
		sc.position = Vector2(116 + side * 744, 110)
		sc.size = Vector2(640, 780)
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		_root.add_child(sc)
		var box: VBoxContainer = _left if side == 0 else _right
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		box.add_theme_constant_override("separation", 12)
		sc.add_child(box)
	resized.connect(_fit)
	_fit()
	_level = GameState.last_level if GameState.last_level >= 0 else 0


func _fit() -> void:
	var vp := get_viewport_rect().size
	var s := minf(vp.x / DESIGN.x, vp.y / (DESIGN.y + 30)) * 0.97
	if is_instance_valid(handbook_shell) and handbook_shell.visible:
		handbook_shell.fit_to(vp,_root,false)
		var fit := minf(vp.x / 1920.0,vp.y / 1080.0)
		s = fit * minf(1330.0 / DESIGN.x, 775.0 / DESIGN.y)
	_root.scale = Vector2(s, s)
	_root.position = (vp - DESIGN * s) * 0.5


func _unhandled_input(e: InputEvent) -> void:
	if visible and e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


func _close() -> void:
	closed.emit()
	if not retained:
		queue_free()


func _clear() -> void:
	if is_instance_valid(handbook_shell) and handbook_shell.visible:
		handbook_shell.hide()
		_fit()
	for box: VBoxContainer in [_left, _right]:
		for ch in box.get_children():
			box.remove_child(ch)
			ch.queue_free()


# ------------------------------------------------------------ volba obtížnosti
static var _typical := {}   # typický půdorys pro kartu (počítá se jednou)
## Kept for old callers; there is one shared atmosphere and no mode to choose.
static var field_mode := "cold"
static var sel_map := 0     # poslední volba mapy (návrat o krok zpět ji zachová)
static var sel_diff := 0


## Nový případ: 1) mapa → 2) obtížnost → vstup. Mapa ani obtížnost nic nevyzradí o případu.
func show_difficulty() -> void:
	show_maps()


func _choice(title: String, sub: String, sel: bool, col: Color, cb: Callable) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(600, 96)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1, 0.0) if not sel else Color(col, 0.14)
	sb.border_color = col if sel else Color(0.15, 0.13, 0.1, 0.35)
	sb.set_border_width_all(3 if sel else 1)
	sb.border_width_left = 14
	sb.set_corner_radius_all(4)
	sb.set_content_margin_all(12)
	sb.content_margin_left = 28
	sb.content_margin_bottom = 36
	var hv := sb.duplicate() as StyleBoxFlat
	hv.bg_color = Color(col, 0.1)
	hv.border_color = col
	for st: String in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(st, sb if st == "normal" else hv)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_override("font", _f_title)
	b.add_theme_font_size_override("font_size", _sz(30))
	b.add_theme_color_override("font_color", INK)
	b.add_theme_color_override("font_hover_color", col)
	b.add_theme_color_override("font_focus_color", INK)
	b.text = title.to_upper()
	var sl := _lbl(sub, 18, INK_SOFT, _f_italic)
	sl.position = Vector2(30, 58)
	sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(sl)
	b.pressed.connect(func() -> void:
		GameState.play_2d("paper", -12.0, randf_range(0.95, 1.1))
		cb.call())
	return b


var _language_page: Callable

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready() and visible and _language_page.is_valid():
		_language_page.call_deferred()

func show_maps() -> void:
	_language_page = show_maps
	board_locale = TranslationServer.get_locale()
	board_large = GameState.text_large
	_clear()
	_left.add_child(_heading(tr("select.new"), 60))
	_left.add_child(_lbl(tr("select.choose"), 22, INK_SOFT, _f_title))
	for i in ND.MAPS.size():
		var m: Dictionary = ND.MAPS[i]
		var mi := i
		_left.add_child(_choice(Terms.pavilion(m["id"]), Terms.pavilion(m["id"], "landmark"), i == sel_map, Color("#403326"), func() -> void:
			sel_map = mi
			show_maps()))
	var M: Dictionary = ND.MAPS[sel_map]
	_right.add_child(_lbl(Terms.pavilion(M["id"]).to_upper(), 46, INK, _f_title))
	var shot := "pavilon_%s.jpg" % M["id"]
	warm_board_art()
	_right.add_child(_polaroid(_tex.get(shot), 542, -.45, true, shot))
	_right.add_child(_typed(Terms.pavilion(M["id"], "layout"), 20))
	_right.add_child(_para(Terms.pavilion(M["id"], "landmark"), 19, INK_SOFT))
	var pl: Array = (M["plans"] as Array).map(func(x: String) -> String: return tr("plan." + x))
	_right.add_child(_para(tr("select.plans").format({"first": pl[0], "second": pl[1]}), 18, INK_SOFT))
	_right.add_child(_rule())
	var bh := HBoxContainer.new()
	bh.add_theme_constant_override("separation", 14)
	var ok := _big_button(tr("select.next"), Color("#403326"))
	ok.name = "NextAddress"
	ok.pressed.connect(show_diffs)
	bh.add_child(ok)
	var back := _ink_button(tr("select.back"), 24)
	back.pressed.connect(_close)
	bh.add_child(back)
	_right.add_child(bh)
	if ok.is_visible_in_tree():
		ok.grab_focus()


func show_diffs() -> void:
	_language_page = show_diffs
	_clear()
	var M: Dictionary = ND.MAPS[sel_map]
	_left.add_child(_heading(tr("select.new"), 60))
	_left.add_child(_lbl(tr("select.diff_heading").format({"pavilion": Terms.pavilion(M["id"])}), 22, INK_SOFT, _f_title))
	for i in ND.DIFFS.size():
		var d: Dictionary = ND.DIFFS[i]
		var di := i
		_left.add_child(_choice(Terms.difficulty(i), tr("select.roster").format({"count": d["people"], "duration": d["est"]}), i == sel_diff, LEVEL_COLORS[i], func() -> void:
			sel_diff = di
			show_diffs()))
	var D: Dictionary = ND.DIFFS[sel_diff]
	_right.add_child(_lbl(Terms.difficulty(sel_diff).to_upper(), 50, LEVEL_COLORS[sel_diff], _f_title))
	_right.add_child(_typed(Terms.difficulty(sel_diff, "rules"), 20))
	var facts := GridContainer.new()
	facts.columns = 2
	facts.add_theme_constant_override("h_separation", 26)
	for row: Array in [[tr("select.suspects"), str(D["people"])], [tr("select.time"), tr("select.known") if D["time"] == "exact" else tr("select.found")],
			[tr("select.place"), tr("select.same") if not D["place_split"] else tr("select.different")], [tr("select.duration"), D["est"]]]:
		facts.add_child(_lbl(row[0], 20, INK_SOFT, _f_italic))
		facts.add_child(_lbl(row[1], 22, INK, _f_title))
	_right.add_child(facts)
	_right.add_child(_para(tr("select.note"), 18, INK_SOFT))
	_right.add_child(_rule())
	for opt: Array in [[tr("select.captions"), GameState.subtitles, func(v: bool) -> void: GameState.subtitles = v],
			[tr("select.large"), GameState.text_large, func(v: bool) -> void: GameState.text_large = v]]:
		var cb := CheckBox.new()
		cb.text = opt[0]
		cb.button_pressed = opt[1]
		cb.toggled.connect(func(v: bool) -> void:
			(opt[2] as Callable).call(v)
			GameState.save_settings())
		_right.add_child(cb)
	var bh := HBoxContainer.new()
	bh.add_theme_constant_override("separation", 14)
	var back := _ink_button(tr("select.back_maps"), 22)
	back.pressed.connect(show_maps)
	bh.add_child(back)
	var go := _big_button(tr("select.enter"), RED)
	go.pressed.connect(_enter_new)
	bh.add_child(go)
	_right.add_child(bh)
	_right.add_child(_profile_card())
	if go.is_inside_tree():
		go.grab_focus()


func _profile_card() -> Control:
	var p := Career.load_profile()
	var xp := int(p["xp"])
	var nx := Career.next_at(xp)
	var progress := Career.progress(p)
	var rank := "%s · Level %d" % [progress.rank, progress.level]
	var player := tr("career.player.upgraded") if int(p["equipment"].get("prehravac", 1)) >= 2 else tr("career.player.standard")
	var values := {"rank": rank, "xp": xp, "next": nx, "player": player}
	var t := tr("career.summary.top" if nx < 0 else "career.summary").format(values)
	return _para(t, 17, INK_SOFT)


var last_gen_log: Array = []


func _generation_failed() -> void:
	_right.add_child(_para(tr("select.failure"), 18, RED))

func _enter_new() -> void:
	if _busy:
		return
	_busy = true
	GameState.last_level = sel_diff
	GameState.save_settings()
	last_gen_log = []
	var history := V6.load_history()
	var starter: bool = sel_diff == 0 and history.get("recent", []).is_empty() and CaseSession.archive().is_empty() and not preload("res://scripts/cases/case_file.gd").has_save()
	var recipe := preload("res://scripts/cases/nc_gen_v9.gd").generate_new.bind(sel_map,sel_diff,randi()%33554432,history,last_gen_log,starter)
	_job = Thread.new()
	var job:=_job
	var c: Dictionary
	if job.start(recipe)==OK:
		while job.is_alive():await get_tree().process_frame
		c=job.wait_to_finish()
	else:
		c=recipe.call()
	CaseSession.gen_log = last_gen_log
	if c.is_empty():
		_busy = false
		_generation_failed()
		return
	_enter(c, true)


func show_difficulty_legacy() -> void:
	_clear()
	_left.add_child(_heading(tr("select.new"), 64))
	for i in CaseLibrary.LEVELS.size():
		_left.add_child(_level_card(i))
	var lv: Dictionary = CaseLibrary.LEVELS[_level]
	_right.add_child(_lbl(String(lv["name"]).to_upper(), 52, LEVEL_COLORS[_level], _f_title))
	_right.add_child(_lbl(String(lv.get("pav_name", "")).to_upper(), 26, INK_SOFT, _f_title))
	var shot_row := HBoxContainer.new()
	shot_row.add_theme_constant_override("separation", 16)
	var shot_path := UI + "pavilon_%s.jpg" % lv.get("pavilion", "")
	if ResourceLoader.exists(shot_path):
		shot_row.add_child(_polaroid(load(shot_path), 250, -2.0))
	if not _typical.has(_level):
		_typical[_level] = G.build_case(_level, 1, 0)
	var typical: Dictionary = _typical[_level]
	if not typical.is_empty():
		var mv := VBoxContainer.new()
		var m := _MiniMap.new()
		m.case_data = typical
		m.custom_minimum_size = Vector2(280, 170)
		mv.add_child(m)
		mv.add_child(_lbl("Typický půdorys – každý spis má vlastní", 16, INK_SOFT, _f_italic))
		shot_row.add_child(mv)
	_right.add_child(shot_row)
	_right.add_child(_typed(String(lv.get("pav_line", lv["text"])), 20))
	if lv.has("pav_work"):
		_right.add_child(_lbl("Co tu budeš dělat: " + String(lv["pav_work"]), 19, INK_SOFT, _f_italic))
	var facts := GridContainer.new()
	facts.columns = 2
	facts.add_theme_constant_override("h_separation", 26)
	facts.add_theme_constant_override("v_separation", 4)
	for row: Array in [["Podezřelí", str(lv["suspects"])], ["Místnosti s vyšetřováním", str(lv["rooms"])], ["Zavádějící linie", str(lv["decoys"])], [tr("select.duration"), lv["time"]]]:
		facts.add_child(_lbl(row[0], 22, INK_SOFT, _f_italic))
		facts.add_child(_lbl(row[1], 26, INK, _f_title))
	_right.add_child(facts)
	_right.add_child(_rule())
	_right.add_child(_lbl("PŘÍSTUPNOST", 22, INK, _f_title))
	for opt: Array in [["Titulky se zdrojem", GameState.subtitles, func(v: bool) -> void: GameState.subtitles = v],
			[tr("select.large"), GameState.text_large, func(v: bool) -> void: GameState.text_large = v],
			["Klidný režim (méně blikání a lekaček)", GameState.calm_motion, func(v: bool) -> void:
				GameState.calm_motion = v
				GameState.horror = 0 if v else 1]]:
		var cb := CheckBox.new()
		cb.text = opt[0]
		cb.button_pressed = opt[1]
		cb.toggled.connect(func(v: bool) -> void:
			(opt[2] as Callable).call(v)
			GameState.save_settings())
		_right.add_child(cb)
	_right.add_child(_rule())
	var bh := HBoxContainer.new()
	bh.add_theme_constant_override("separation", 14)
	var ok := _big_button("PŘEVZÍT SPIS", LEVEL_COLORS[_level])
	ok.pressed.connect(_confirm_level)
	bh.add_child(ok)
	var back := _ink_button(tr("select.back"), 24)
	back.pressed.connect(_close)
	bh.add_child(back)
	_right.add_child(bh)
	if ok.is_visible_in_tree():
		ok.grab_focus()


func _level_card(i: int) -> Control:
	var lv: Dictionary = CaseLibrary.LEVELS[i]
	var b := Button.new()
	b.custom_minimum_size = Vector2(600, 104)
	var sel := i == _level
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1, 0.0) if not sel else Color(LEVEL_COLORS[i], 0.14)
	sb.border_color = LEVEL_COLORS[i] if sel else Color(0.15, 0.13, 0.1, 0.35)
	sb.set_border_width_all(3 if sel else 1)
	sb.border_width_left = 14
	sb.set_corner_radius_all(4)
	sb.set_content_margin_all(12)
	sb.content_margin_left = 28
	sb.content_margin_bottom = 40
	var hv := sb.duplicate() as StyleBoxFlat
	hv.bg_color = Color(LEVEL_COLORS[i], 0.1)
	hv.border_color = LEVEL_COLORS[i]
	b.add_theme_stylebox_override("normal", sb)
	b.add_theme_stylebox_override("hover", hv)
	b.add_theme_stylebox_override("pressed", hv)
	b.add_theme_stylebox_override("focus", hv)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_override("font", _f_title)
	b.add_theme_font_size_override("font_size", _sz(32))
	b.add_theme_color_override("font_color", INK)
	b.add_theme_color_override("font_hover_color", LEVEL_COLORS[i])
	b.add_theme_color_override("font_focus_color", INK)
	b.text = String(lv["name"]).to_upper()
	var sub := _lbl("%s  ·  %d podezřelí  ·  %d místností  ·  ≈ %s%s" % [lv.get("pav_name", ""), lv["suspects"], lv["rooms"], lv["time"], "   —   doporučeno pro první službu" if i == 0 and GameState.last_level < 0 else ""], 19, INK_SOFT, _f_italic)
	sub.position = Vector2(30, 62)
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(sub)
	b.pressed.connect(func() -> void:
		_level = i
		GameState.play_2d("paper", -12.0, randf_range(0.95, 1.1))
		show_difficulty())
	return b


func _confirm_level() -> void:
	if _busy:
		return
	_busy = true
	GameState.last_level = _level
	GameState.save_settings()
	if prepared.is_empty() or int(prepared["level"]) != _level:
		var log := []
		var seed_v := randi() % 33554432
		var c := G.generate_new(_level, seed_v, G.load_history(), log)
		CaseSession.gen_log = log
		if c.is_empty():
			_busy = false
			_right.add_child(_para("Could not prepare this case. Details: " + "; ".join(log), 16, RED))
			return
		prepared = c
	_busy = false
	GameState.play_2d("paper", -6.0, 0.85)
	show_briefing(prepared)


# ------------------------------------------------------------ převzetí spisu
func show_briefing(original: Dictionary) -> void:
	var c := Terms.Legacy.brief(original)
	_clear()
	var lv: Dictionary = CaseLibrary.LEVELS[int(c["level"])]
	var top := HBoxContainer.new()
	top.add_child(_lbl(tr("hud.case_id").format({"code": c.code}).to_upper(), 22, INK_SOFT, _f_type))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)
	top.add_child(_lbl(Terms.difficulty(int(c.level)).to_upper(), 24, LEVEL_COLORS[int(c["level"])], _f_title))
	_left.add_child(top)
	_left.add_child(_heading(String(c["title"]).to_upper(), 60))
	var vrow := HBoxContainer.new()
	vrow.add_theme_constant_override("separation", 20)
	var protected_card:Control=_polaroid(Faces.portrait("victim_redacted"), 170, -3.0)
	vrow.add_child(protected_card)
	Faces.stamp(protected_card,"victim_redacted")
	var vc := VBoxContainer.new()
	vc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vc.add_child(_lbl(tr("s.ui.victim"), 20, RED, _f_title))
	vc.add_child(_lbl(c["victim"]["name"], 36, INK, _f_semi))
	vc.add_child(_lbl(String(c["victim"]["role"]), 24, INK_SOFT, _f_italic))
	vc.add_child(_stamp_img("stamp_duverne.png", 220))
	vrow.add_child(vc)
	_left.add_child(vrow)
	_left.add_child(_hand(tr("s.ui.why"), 24, INK_SOFT))
	_left.add_child(_para(c["reason"], 22, INK))
	_left.add_child(_hand(tr("s.ui.question") + c["open"], 30, INK_BLUE))
	if int(c["level"]) <= 1:
		_left.add_child(_hand("→ " + c["first_task"], 26, RED))
	if c.get("repeat_admitted", false):
		_left.add_child(_para(tr("s.ui.similar"), 17, RED))
	_right.add_child(_lbl(tr("s.ui.report"), 26, INK, _f_title))
	_right.add_child(_typed(c["report"], 19))
	_right.add_child(_para(tr("s.ui.known") + c["known"], 19, INK_SOFT))
	var m := _MiniMap.new()
	m.case_data = c
	m.custom_minimum_size = Vector2(560, 250)
	_right.add_child(m)
	_right.add_child(_hand(tr("s.ui.arrive") % [c["room_names"]["V"], c["room_names"]["R"]], 24, INK_BLUE))
	var bh := HBoxContainer.new()
	bh.add_theme_constant_override("separation", 12)
	var play := _ink_button(tr("s.ui.play"), 22)
	play.pressed.connect(func() -> void: _play_report(c))
	bh.add_child(play)
	var back := _ink_button(tr("select.back"), 22)
	back.pressed.connect(show_difficulty)
	bh.add_child(back)
	_right.add_child(bh)
	var go := _big_button(tr("select.enter"), RED)
	go.pressed.connect(func() -> void:
		if _busy:
			return
		_busy = true
		go.disabled = true
		_enter(original))
	_right.add_child(go)
	if go.is_inside_tree():
		go.grab_focus()


func _play_report(c: Dictionary) -> void:
	GameState.play_2d("phone_ring", -20.0, 1.25)
	var sentences: PackedStringArray = String(c["report"]).split(". ")
	var cap := _hand("", 24, RED)
	_right.add_child(cap)
	for s in sentences:
		if not is_inside_tree() or not is_instance_valid(cap):
			return
		cap.text = tr("s.ui.caption") + s.strip_edges() + ("" if s.ends_with(".") else ".")
		GameState.play_2d("sheet_rustle", -26.0)
		await get_tree().create_timer(clampf(s.length() * 0.06, 2.0, 6.0)).timeout
	if is_instance_valid(cap):
		cap.text = tr("s.ui.stop")


func _enter(c: Dictionary, fresh := false) -> void:
	if int(c.get("gen_version",0)) not in [6,7,8,9] and not CaseSession.shelve_current():
		_busy = false
		_shelve_failed()
		return
	if fresh and int(c.get("gen_version",0)) in [6,7,8,9]:
		c["_new_dispatch"]=true
	if int(c.get("gen_version",0)) in [6,7,8,9]:c["_service"]=selected_aid
	if String(c.get("type", "")) != "nove":
		G.push_history(c)
	CaseSession.pending_case = c
	prepared = {}
	GameState.change_scene("res://scenes/case_game.tscn")


## The case in progress could not be moved to the archive: nothing is replaced.
func _shelve_failed() -> void:
	push_error("Case archive could not be written; the case in progress was kept")
	shelve_failed.emit()


# ------------------------------------------------------------ archiv
func show_kit() -> void:
	_language_page=show_kit
	_clear()
	_left.add_child(_heading(tr("office.kit"),52))
	_left.add_child(_para(tr("office.kit.body"),24,INK))
	for id: String in ["sample","print",""]:
		var title:String={"sample":"Sterile swab","print":"Fingerprint brush","":"Stow tools"}[id]
		var choice:=_ink_button(("✓  " if issued_tool==id else "")+tr(title),24)
		choice.pressed.connect(func():
			var profile := Career.load_profile()
			profile.issued_tool = id
			if Career.save_profile(profile):
				issued_tool = id
				equipment_changed.emit()
				show_kit())
		_left.add_child(choice)
	var skins:=_ink_button("Equipment skins    [K]",24)
	skins.pressed.connect(func(): preload("res://scripts/cases/field_shop.gd").open(self,equipment_changed.emit,show_kit))
	_left.add_child(skins)
	var binding:=preload("res://scripts/cases/case_brief.gd")
	_left.add_child(_para(tr("%s selects the flashlight. %s opens the field kit.") % [binding.key_name("tool_torch"),binding.key_name("field_kit")],19,INK_SOFT))
	var profile := Career.load_profile()
	_right.add_child(_heading("Equipment ledger",39))
	_right.add_child(_typed("Available   /   %d Coins" % Career.credits(profile),23))
	_right.add_child(_para("All standard tools, transcripts and laboratory checks are included. Optional services are on the dispatch board.",22,INK))
	if int(profile.equipment.get("prehravac",1))>=2:
		var order:=_ink_button("Unpack archive deck" if Career.deck_packed(profile) else "Pack archive deck",23)
		order.pressed.connect(func():
			var current:=Career.load_profile()
			current.pack_deck=not Career.deck_packed(current)
			if Career.save_profile(current):
				equipment_changed.emit()
				show_kit())
		_right.add_child(order)
	_right.add_child(_profile_card())
	var back := _ink_button(tr("select.back"),24)
	back.pressed.connect(_close)
	_right.add_child(back)

static var last_method := 0

func prepare_handbook() -> void:
	if not is_instance_valid(handbook_shell):
		handbook_shell = preload("res://scripts/cases/field_terminal_shell.gd").new()
		add_child(handbook_shell)
		move_child(handbook_shell,_root.get_index())
		handbook_shell.hide()
		handbook_shell.prepare_office()

func show_handbook() -> void:
	_language_page = show_handbook
	_clear()
	prepare_handbook()
	handbook_shell.show()
	_fit()
	_left.add_child(_heading("Field computer · handbook",48))
	var chapters := ["Field methods","Working with traces","Characteristics","The twenty people","Making an accusation"]
	var traits := PackedStringArray()
	for code: String in V3.D.TRAIT_ORDER:
		var t: Dictionary = V3.D.TRAITS[code]
		traits.append("%s · %s\n%s Valid match: %s Looks similar: %s" % [code, t.name, t.what, t.valid, t.similar])
	var people := PackedStringArray()
	for p: Dictionary in V3.D.PEOPLE:
		people.append("%s · %s · %s" % [p.name, p.role, " ".join(p.sig)])
	var contents := [
		"Read the case → Find evidence → Compare and connect → Prepare your report → Submit at the exit. Start with the case file. Look for an identifiable room, work surface or witness position. Read both sides of a record and compare its time with another source.",
		"Tab opens the kit. Use 1 for the flashlight, 2 for blood, 3 for prints, 4 for the camera, 5 for cord and 6 for fibres. F switches the light. Use E at a mark. In J, select Evidence and choose Next check. Field tools holds the laboratory, map, statements and timeline. A fingerprint establishes contact. A dated issue record can establish when the person had access.",
		"Six working characteristics. Each is shared by ten of the twenty people; three together point to one profile. A characteristic only counts for the profile filter once you have compared it with the reference, and it says nothing about guilt until a record connects that trace to the attack.\n\n" + "\n\n".join(traits),
		"Every new case draws on the same twenty people. Their names and characteristics never change. In each case only some of them were in the building; the rest are listed as not involved.\n\n" + "\n".join(people),
		"Test a compared trait in People. Select Use in report on the records you rely on. Open Final Report in your field computer, choose your answers and attach records that support each one. Take the report to the building exit and select Submit & Leave. The archive keeps your report and explains the result."]
	for i in chapters.size():
		var item := _ink_button(chapters[i],26)
		item.pressed.connect(func(): last_method=i; show_handbook())
		_left.add_child(item)
	var try_it := _ink_button("Practise with evidence   ·   2 min",25)
	try_it.pressed.connect(func():practice_requested.emit())
	_left.add_child(try_it)
	_left.move_child(try_it,1)
	var files := _ink_button("Open case archive",25)
	files.pressed.connect(show_archive)
	_left.add_child(files)
	_right.add_child(_heading(chapters[last_method],39))
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(0, 640)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var body := _typed(contents[last_method], 20 if last_method in [2, 3] else 25)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(body)
	_right.add_child(sc)
	var back := _ink_button(tr("select.back"),24)
	back.pressed.connect(_close)
	_right.add_child(back)

func show_archive() -> void:
	_language_page = show_archive
	_clear()
	_left.add_child(_heading(tr("archive.heading"), 60))
	var a := CaseSession.archive()
	var closed := 0
	var supported := 0
	var unique_codes := {}
	var best_for_code := {}
	for entry: Dictionary in a:
		if entry.get("status", "") != "uzavřený": continue
		closed += 1
		unique_codes[entry.code] = true
		var result: Dictionary = entry.get("result", {})
		if int(result.get("of", 0)) <= 0: continue
		if int(result.get("ok", 0)) == int(result.of): supported += 1
		best_for_code[entry.code] = maxi(best_for_code.get(entry.code, 0), int(result.get("ok", 0)))
	if a.is_empty():
		_left.add_child(_hand(tr("archive.empty"), 28, INK_BLUE))
	for x: Dictionary in a:
		var box := VBoxContainer.new()
		var lvn := Terms.difficulty(int(x.get("level", 0)))
		var head := HBoxContainer.new()
		var victim: String = x.get("victim_name", x.get("save", {}).get("case", {}).get("victim", {}).get("name", ""))
		var ttl := (tr("brief.title").format({"victim": victim}) if victim != "" and String(x.code).begins_with("N") and String(x.code).substr(3,1) in ["1","2"] else (String(x.title) if String(x.code).begins_with("N") else Terms.Legacy.text(String(x.title)))).to_upper()
		if int(x.get("attempt_no", 0)) > 1:
			ttl += tr("archive.attempt").format({"number": int(x.attempt_no)})
		var tl := _lbl(ttl, 28, INK, _f_title)
		tl.clip_text = true
		tl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tl.custom_minimum_size.x = 120
		head.add_child(tl)
		head.add_child(_lbl(tr("archive.closed") if x.status == "uzavřený" else tr("archive.in_progress"), 20, Color("#1e5a3c") if x["status"] == "uzavřený" else RED, _f_title))
		box.add_child(head)
		box.add_child(_para(tr("archive.summary").format({"code": x.code, "difficulty": lvn, "count": maxi(0,int(x.get("found", 0)) - (1 if x.code.begins_with("N") and not x.get("evidence_counts",false) else 0)), "date": String(x.get("date", "")).left(16).replace("T", " ")}), 18, INK_SOFT))
		var res: Dictionary = x.get("result", {})
		if not res.is_empty():
			box.add_child(_lbl(tr("archive.supported").format({"count": int(res.get("ok", 0)), "total": int(res.get("of", 4))}), 20, Color("#1e5a3c") if int(res.get("ok", 0)) == int(res.get("of", 4)) else RED, _f_type))
			if int(x.get("attempt_no",0)) > 1 and int(res.get("of",0)) > 0 and best_for_code.has(x.code):
				box.add_child(_para(tr("Your best on this case: %d / %d supported answers") % [best_for_code[x.code], int(res.of)], 17, INK_BLUE))
		elif x["status"] == "uzavřený":
			box.add_child(_lbl(tr("archive.old"), 18, INK_SOFT, _f_italic))
		for n: String in x.get("notes", []):
			box.add_child(_hand("„%s“" % n, 22, INK_BLUE))
		var row := HFlowContainer.new()
		row.add_theme_constant_override("h_separation", 10)
		if x["status"] == "rozpracovaný" and not (x.get("save", {}) as Dictionary).is_empty():
			var b := _ink_button(tr("archive.resume"), 20)
			b.pressed.connect(func() -> void:
				if not CaseSession.shelve_current():
					_shelve_failed()
					return
				CaseSession.pending_save = x["save"]
				GameState.change_scene("res://scenes/case_game.tscn"))
			row.add_child(b)
		if not res.is_empty():
			var vb := _ink_button(tr("archive.result"), 20)
			vb.pressed.connect(func() -> void: _show_result(x))
			row.add_child(vb)
		var r := _ink_button(tr("archive.replay"), 20)
		r.pressed.connect(func() -> void: _open_code(x["code"]))
		row.add_child(r)
		box.add_child(row)
		box.add_child(_rule())
		_left.add_child(box)
	_right.add_child(_heading(tr("Service record"), 36))
	_right.add_child(_profile_card())
	if closed > 0:
		_right.add_child(_para(("   ·   ".join([
			tr("1 closed investigation") if closed==1 else tr("%d closed investigations") % closed,
			tr("1 distinct case") if unique_codes.size()==1 else tr("%d distinct cases") % unique_codes.size(),
			tr("1 fully supported report") if supported==1 else tr("%d fully supported reports") % supported])), 20, INK))
	var dispatch := _ink_button(tr("Choose next assignment"), 22)
	dispatch.pressed.connect(func(): dispatch_requested.emit())
	_right.add_child(dispatch)
	_right.add_child(_rule())
	_right.add_child(_heading(tr("archive.open"), 44))
	_right.add_child(_para(tr("archive.explain"), 20, INK_SOFT))
	var le := LineEdit.new()
	le.placeholder_text = tr("archive.example")
	le.add_theme_color_override("font_placeholder_color",Color("#817966"))
	le.add_theme_font_override("font", _f_type)
	le.add_theme_font_size_override("font_size", _sz(28))
	_right.add_child(le)
	var ob := _ink_button(tr("archive.button"), 24)
	ob.pressed.connect(func() -> void: _open_code(le.text))
	_right.add_child(ob)
	var back := _ink_button(tr("select.back"), 24)
	back.pressed.connect(_close)
	_right.add_child(back)


## Výsledek uloženého pokusu (stejná obrazovka jako po odchodu z nemocnice).
func _show_result(x: Dictionary) -> void:
	var rs := CaseResult.new()
	add_child(rs)
	var lv: Dictionary = CaseLibrary.LEVELS[int(x.get("level", 0))]
	rs.show_result(x["result"], {"run_id":x.get("run_id",""),"locations":x.get("locations",{}),"case": x.get("save", {}).get("case", {}), "title": x["title"], "code": x["code"], "attempt_no": int(x.get("attempt_no", 0)), "pav_name": x.get("pav_name", lv.get("pav_name", ""))}, true)
	rs.action.connect(func(_a: String) -> void: rs.queue_free())


func _open_code(code: String) -> void:
	if NG.is_code(code):
		var nc := NG.from_code(code)
		if nc.is_empty() or nc.has("error"):
			_right.add_child(_hand(tr("archive.rules_error") if String(nc.get("error", "")).begins_with("This version") else tr("archive.invalid"), 24, RED))
			return
		_clear()
		_left.add_child(_heading(tr("archive.case").format({"code": nc.code}), 54))
		_left.add_child(_typed(tr("archive.enter").format({"pavilion": Terms.pavilion(nc.pavilion), "difficulty": Terms.difficulty(nc.diff), "count": nc.persons.size()}), 22))
		var go := _big_button(tr("select.enter"), RED)
		if int(nc.get("gen_version",0)) in [6,7,8,9]:
			selected_aid=""
			var menu:=preload("res://scripts/cases/field_service.gd")
			var p:=Career.load_profile()
			var budget:=Career.credits(p)
			var line:=_para("All tools are included. Available   ·   %d Coins"%budget,21,INK)
			var key:=Career._code(str(nc.code))
			if p.get("best",{}).has(key):
				var msg:="Fully credited. Replaying earns no more Coins." if p.closures.has(key) else "Only a better supported result may pay a difference."
				_right.add_child(_para(msg,21,RED))
			var options:=HFlowContainer.new()
			options.add_theme_constant_override("h_separation",6)
			var group:=ButtonGroup.new()
			for id:String in menu.NAMES:
				var option:=_ink_button("%s  ·  %d"%[menu.NAMES[id],Career.AID_PRICES.get(id,0)],20)
				option.set_meta("service_id",id)
				option.toggle_mode=true
				option.button_group=group
				option.button_pressed=id==""
				options.add_child(option)
				option.pressed.connect(func():
					selected_aid=id
					go.disabled=budget<int(Career.AID_PRICES.get(id,0))
					line.text=menu.NAMES[id]+"   /   "+menu.DESC[id]+". "+menu.price(id,budget)+(". Pay only on confirmation in J." if id!="" else ""))
			_right.add_child(options)
			_right.add_child(line)
		go.pressed.connect(func() -> void:
			if go.disabled:return
			go.disabled=true
			_enter(nc))
		_right.add_child(go)
		var back := _ink_button(tr("select.back"), 22)
		back.pressed.connect(show_archive)
		_right.add_child(back)
		return
	var c := G.from_code(code)
	if c.is_empty() or c.has("error"):
		_right.add_child(_hand(tr("archive.rules_error") if String(c.get("error", "")).begins_with("Kód patří verzi") else tr("archive.invalid"), 24, RED))
		return
	show_briefing(c)


# ------------------------------------------------------------ prvky
func _lbl(t: String, size: int, col: Color, font: Font = null) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", _sz(size))
	l.add_theme_color_override("font_color", col)
	if font:
		l.add_theme_font_override("font", font)
	return l


func _para(t: String, size: int, col: Color) -> Label:
	var l := _lbl(t, size, col, _f_body)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.custom_minimum_size.x = 300
	return l


func _hand(t: String, size: int, col: Color) -> Label:
	var l := _para(t, size, col)
	l.add_theme_font_override("font", _f_italic)
	return l


func _typed(t: String, size: int) -> Label:
	var l := _para(t, size, INK)
	l.add_theme_font_override("font", _f_type)
	return l


func _heading(t: String, size: int) -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	var l := _lbl(t, size, INK, _f_title)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 300
	v.add_child(l)
	var line := ColorRect.new()
	line.color = Color(0.64, 0.14, 0.11, 0.85)
	line.custom_minimum_size = Vector2(minf(t.length() * size * 0.42, 600), 4)
	line.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(line)
	return v


func _rule() -> Control:
	var r := ColorRect.new()
	r.color = Color(0.15, 0.13, 0.1, 0.25)
	r.custom_minimum_size = Vector2(0, 2)
	return r


func _stamp_img(file: String, w: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = _t(file)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	t.custom_minimum_size = Vector2(w, w * t.texture.get_height() / t.texture.get_width())
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


const Faces:=preload("res://scripts/cases/archive_faces.gd")
func _portrait_for(full_name:String,_gender:String)->Texture2D:
	return Faces.portrait(Faces.face_id(full_name))


func _polaroid(img: Texture2D, w: float, tilt: float, landscape:=false, photo_key := "") -> Control:
	var holder := Control.new()
	var height:=w*.60 if landscape else w*1.2
	holder.custom_minimum_size = Vector2(w + 40,height+20)
	var card := PanelContainer.new()
	var sb := StyleBoxTexture.new()
	sb.texture = _t("polaroid.png")
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 10
	sb.content_margin_bottom = 26
	card.add_theme_stylebox_override("panel", sb)
	var frame := Control.new()
	frame.position = Vector2(6, 8)
	frame.size = Vector2(w,height)
	frame.pivot_offset = frame.size * 0.5
	frame.rotation = deg_to_rad(tilt)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(frame)
	card.size = Vector2(w,height)
	frame.add_child(card)
	var pic := TextureRect.new()
	pic.texture = img
	if img == null and photo_key != "":
		_photo_slots[photo_key] = pic
		set_process(true)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	card.add_child(pic)
	var tape := TextureRect.new()
	tape.texture = _t("tape.png")
	tape.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tape.position = Vector2(w * 0.5 - 45, -12)
	tape.size = Vector2(100, 30)
	frame.add_child(tape)
	return holder


func _ink_button(t: String, size: int) -> Button:
	var b := Button.new()
	b.text = t
	b.add_theme_font_override("font", _f_semi)
	b.add_theme_font_size_override("font_size", _sz(size))
	b.add_theme_color_override("font_color", INK)
	b.add_theme_color_override("font_hover_color", RED)
	b.add_theme_color_override("font_focus_color", RED)
	var n := StyleBoxFlat.new()
	n.bg_color = Color(0.15, 0.12, 0.08, 0.06)
	n.border_color = Color(0.15, 0.13, 0.1, 0.55)
	n.border_width_bottom = 2
	n.set_content_margin_all(8)
	n.content_margin_left = 16
	n.content_margin_right = 16
	var h := n.duplicate() as StyleBoxFlat
	h.bg_color = Color(0.64, 0.14, 0.11, 0.12)
	h.border_color = RED
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", h)
	b.add_theme_stylebox_override("focus", h)
	return b


func _big_button(t: String, col: Color) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(0, 70)
	b.add_theme_font_override("font", _f_title)
	b.add_theme_font_size_override("font_size", _sz(32))
	b.add_theme_color_override("font_color", Color("#f4ecd8"))
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_focus_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color("#f4ecd8"))
	var n := StyleBoxFlat.new()
	n.bg_color = col
	n.set_corner_radius_all(4)
	n.set_content_margin_all(12)
	n.content_margin_left = 30
	n.content_margin_right = 30
	n.shadow_color = Color(0, 0, 0, 0.35)
	n.shadow_size = 6
	n.shadow_offset = Vector2(3, 4)
	var h := n.duplicate() as StyleBoxFlat
	h.bg_color = col.lightened(0.15)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", h)
	b.add_theme_stylebox_override("focus", h)
	b.add_theme_stylebox_override("disabled", n)
	return b


func _theme() -> Theme:
	var t := Theme.new()
	t.default_font = load(F + "CrimsonText-SemiBold.ttf")
	t.default_font_size = _sz(22)
	t.set_color("font_color", "Label", INK)
	t.set_color("font_color", "CheckBox", INK)
	t.set_color("font_hover_color", "CheckBox", RED)
	t.set_color("font_pressed_color", "CheckBox", INK)
	t.set_color("font_focus_color", "CheckBox", INK)
	t.set_font("font", "CheckBox", load(F + "CrimsonText-SemiBold.ttf"))
	t.set_font_size("font_size", "CheckBox", _sz(22))
	var le := StyleBoxFlat.new()
	le.bg_color = Color(1, 1, 1, 0.25)
	le.border_color = Color(0.12, 0.2, 0.32, 0.6)
	le.border_width_bottom = 2
	le.set_content_margin_all(8)
	t.set_stylebox("normal", "LineEdit", le)
	t.set_stylebox("focus", "LineEdit", le)
	t.set_color("font_color", "LineEdit", INK_BLUE)
	return t


## Orientační plánek tužkou: známý je jen vestibul a první místnost, zbytek budovy jako obrys.
class _MiniMap extends Control:
	var case_data: Dictionary

	func _draw() -> void:
		var plan: Dictionary = CaseLibrary.plan(case_data["layout"])
		var roles: Array = case_data["roles"]
		var maxx := 0
		var maxy := 0
		for r: String in roles:
			maxx = maxi(maxx, int(plan["points"][r][0]))
			maxy = maxi(maxy, int(plan["points"][r][1]))
		var cell := minf(size.x / (maxx + 1), size.y / (maxy + 1)) - 6
		var font: Font = load("res://assets/fonts/CrimsonText-Italic.ttf")
		var ink := Color(0.15, 0.13, 0.1, 0.45)
		for r: String in roles:
			var p: Array = plan["points"][r]
			var rect := Rect2(Vector2(int(p[0]), int(p[1])) * (cell + 6), Vector2(cell, cell))
			if r in ["V", "R"]:
				draw_rect(rect, Color(0.12, 0.2, 0.32, 0.12))
				draw_rect(rect, Color(0.12, 0.2, 0.32, 0.9), false, 2.5)
				draw_multiline_string(font, rect.position + Vector2(6, 22), case_data["room_names"][r], HORIZONTAL_ALIGNMENT_LEFT, cell - 10, 14, 3, Color(0.12, 0.2, 0.32))
			else:
				var pts := [rect.position, rect.position + Vector2(rect.size.x, 0), rect.end, rect.position + Vector2(0, rect.size.y), rect.position]
				for i in 4:
					draw_dashed_line(pts[i], pts[i + 1], ink, 1.5, 8.0)
				draw_string(font, rect.get_center() + Vector2(-6, 8), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 28, ink)
			if r == "V":
				draw_circle(rect.get_center() + Vector2(0, 16), 7, Color(0.64, 0.14, 0.11))
