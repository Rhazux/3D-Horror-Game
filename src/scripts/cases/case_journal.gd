extends Control
## Vyšetřovatelský deník (J) ve stylu fyzického zápisníku: kožené desky, dvě papírové
## stránky, záložky. Laboratorní terminál má vlastní obrazovku s fosforovým písmem.
## Pauzu a myš spravuje řadič scény (case_game.gd).

signal edited
signal closed
signal shelve_requested
signal finished_requested(action: String)
signal player_requested(id: String)
signal replay_requested(id: String, index: int)

const UI := "res://assets/ui/"
const F := "res://assets/fonts/"
const DESIGN := Vector2(1720, 1000)
const INK := Color("#191612")
const INK_SOFT := Color("#352a1e")
const INK_BLUE := Color("#1f3550")
const RED := Color("#852216")
const PAPER := Color("#e8dfc8")
const Glass := preload("res://scripts/cases/terminal_palette.gd")
const CRT := Glass.WHITE
const CRT_DIM := Glass.SOFT
const CRT_BG := Glass.BG
## All real paper pages, including the destinations under Field tools.
const BOOK_PAGES := ["spis", "dukazy", "podezreli", "tools", "osa", "souvislosti", "vyslech", "help", "notes"]
const PRIMARY_TABS := [["spis", "Case"], ["dukazy", "Evidence"], ["podezreli", "People"], ["notes", "Notes"], ["zaver", "Final Report"], ["tools", "Field tools"]]
const TraitBadge := preload("res://scripts/cases/trait_badge.gd")
# Paper dividers keep their ink regardless of the open spread.
const TAB_COLORS := {
	"spis": Color("#a83d2d"), "dukazy": Color("#406b43"), "podezreli": Color("#8c5819"),
	"notes": Color("#2d5074"), "zaver": Color("#754360"), "tools": Color("#23636c"),
	"osa": Color("#3f6385"), "souvislosti": Color("#7a4f7a"), "vyslech": Color("#5f5f52"),
}

var f
var mode := "journal"
var _tab := "spis"
var _book_tab := "spis"
var _sel := ""
var _flip := false
var _person := ""
var _sample := ""
var _link_a := ""
var _link_b := ""
var field_level: Node3D
var field_actor: Node3D
var _category := "All types"
var _state := "All states"
var _filter := ""
var _timeline_source := ""

var _hint_level := 0
var _hint_text := ""
var _status_text := ""
var _dirty := true
var _drawn_page: Array = []
var _drawn_tabs: Array = []
var _sfilter := "all"     # nové spisy: filtr jmen (all/open/check/out)
var _sgroup := "odd"      # seskupení: oddělení / směna
var _cmp := ""            # druhá osoba pro porovnání vedle sebe
var _people_scroll: ScrollContainer
var _people_rows: VBoxContainer
var _people_controls := {}
var _sscroll := 0         # poloha v seznamu jmen (zachová se při návratu z detailu)
var _pair: Array = []     # dva podklady otevřené vedle sebe (stopa a reference)
var _trace := ""          # vybraná stopa v laboratoři
var _notebook := preload("res://scripts/cases/investigation_notes.gd").new()
var _career: Dictionary = {}
var _as_cards := false
var _tabs_open := false
var _question_pin:Label
var _transcript := false
var _undo_citation := {}
var _note_from_map := {}
var _opened := false      # karta důkazu otevřená hráčem (teprve to ji označí jako přečtenou)
var _back_person := ""    # návrat z originálu podkladu ke stejné osobě (filtr i poloha seznamu zůstanou)
var _escroll := 0         # poloha v mřížce důkazů
var _turned := {}         # v3: dokumenty otočené na rub (otočení patří k rozpoznání znaku F)
var _show_not_involved := true

var carrier := Control.new()
var shell := preload("res://scripts/cases/field_terminal_shell.gd").new()
var motion: Tween
var stowing := false
var _root := Control.new()
var _book := Control.new()
var _left := VBoxContainer.new()
var _right := VBoxContainer.new()
var _tabbar := VBoxContainer.new()
var _crt := Control.new()
var _crt_body := VBoxContainer.new()
var _crt_tabs := HBoxContainer.new()
var _f_title: Font
var _f_body: Font
var _f_italic: Font
var _f_semi: Font
var _f_type: Font
var _f_type_b: Font
var _f_mono: Font
var _tex := {}
var profile_redraw := false
var redraw_times := {}
var _stamp_usec := 0

func _measure_phase(label: String) -> void:
	if profile_redraw:
		var now := Time.get_ticks_usec()
		redraw_times[label] = (now - _stamp_usec) / 1000.0
		_stamp_usec = now



const Brief := preload("res://scripts/cases/case_brief.gd")

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready() and visible and f != null:
		_redraw.call_deferred()

func setup(case_file) -> void:
	f = case_file
	_career = Career.load_profile()
	_timeline_source = f.terminal_view.get("timeline_source","")
	_report_offsets = Vector2i(int(f.terminal_view.get("report_left",0)),int(f.terminal_view.get("report_right",0)))
	_hint_level = clampi(int(f.terminal_view.get("hint_level",0)),0,3)
	var view: Dictionary = f.terminal_view
	_turned = view.get("turned",{}).duplicate()
	_faces=view.get("comparison_faces",{}).duplicate()
	_as_cards=view.get("cards",false)
	_transcript=view.get("transcript",false)
	_reading_size=clampi(int(view.get("magnify",GameState.reading_points(26,30,34))),24,42)
	_query=view.get("query","")
	_category=view.get("category","All types")
	_filter=view.get("room_filter","")
	_state=view.get("state_filter","All states")
	_escroll=int(view.get("grid",0))
	_link_a=view.get("link_a","")
	_link_b=view.get("link_b","")
	_return_record=view.get("return_record",{}).duplicate()
	_tab = view.get("tab","spis")
	_book_tab = view.get("book_tab", _tab)
	if _book_tab not in BOOK_PAGES: _book_tab = "spis"
	if _tab in ["lab","zaver"]: _tab = _book_tab
	mode = "journal"
	_sel = view.get("selected","")
	_opened = f.has(_sel) and view.get("opened",false)
	_flip = view.get("reverse",false)
	_report_step = clampi(int(view.get("report_step",0)),0,2)
	_report_question = view.get("report_question","")
	_trace = view.get("trace","")
	_person = view.get("person","")
	f.changed.connect(func() -> void: _dirty = true)


func _t(name: String) -> Texture2D:
	if not _tex.has(name):
		_tex[name] = load(UI + name)
	return _tex[name]


func _compact_view() -> bool:
	return is_inside_tree() and get_window().size.y < 900

func _sz(n: int) -> int:
	# The physical LS-3 window occupies only part of the application viewport.
	var unit := 1 if _compact_view() else 0
	var large := 3 if GameState.text_large else 0
	return maxi(24+3*unit, n + (3 if n<28 else 0) + unit) + large

func save_started() -> void:
	_notebook.begin_write()

func save_finished(ok: bool) -> void:
	_notebook.finish_write(ok)

func _is_field_case() -> bool:
	return int(f.c.get("gen_version",0)) in [6,7,8,9]


func _ready() -> void:
	hide()
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_f_title = load(F + "Anton-Regular.ttf")
	_f_body = load(F + "CrimsonText-SemiBold.ttf")
	_f_italic = load(F + "CrimsonText-Italic.ttf")
	_f_semi = load(F + "CrimsonText-SemiBold.ttf")
	_f_type = load(F + "texgyrecursor-bold.otf")
	_f_type_b = load(F + "texgyrecursor-bold.otf")
	_f_mono = load(F + "LiberationMono-Regular.ttf")
	theme = _paper_theme()
	var shade := ColorRect.new()
	shade.color = Color(0.0, 0.0, 0.0, 0.44)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	_root.size = DESIGN
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	carrier.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(carrier)
	carrier.add_child(shell)
	carrier.add_child(_root)
	_build_book()
	_build_crt()
	_prepare_filters()
	resized.connect(_fit)
	get_window().size_changed.connect(_reading_frame_changed)
	_fit()


var _small_frame := false

func _reading_frame_changed() -> void:
	if _small_frame == _compact_view(): return
	_small_frame = _compact_view()
	_drawn_tabs.clear()
	_filter_style.clear()
	_dirty = true

func _fit() -> void:
	_small_frame = _compact_view()
	shell.fit_to(get_viewport_rect().size, _root, mode == "terminal")


# ------------------------------------------------------------ kostra deníku
func _build_book() -> void:
	_book.size = DESIGN
	_root.add_child(_book)
	var cover := NinePatchRect.new()
	cover.texture = _t("leather.png")
	cover.position = Vector2(20, 18)
	cover.size = Vector2(1520, 964)
	_book.add_child(cover)
	var stitch := ReferenceRect.new()
	stitch.border_color = Color(0.55, 0.45, 0.32, 0.5)
	stitch.border_width = 2.0
	stitch.editor_only = false
	stitch.position = cover.position + Vector2(10, 10)
	stitch.size = cover.size - Vector2(20, 20)
	_book.add_child(stitch)
	for i in 2:
		var page := TextureRect.new()
		page.texture = _t("page_plain.png" if i == 0 else "page_ruled.png")
		page.stretch_mode = TextureRect.STRETCH_SCALE
		page.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		page.position = Vector2(40 + i * 740, 34)
		page.size = Vector2(740, 932)
		_book.add_child(page)
	# hřbet – stín mezi stránkami
	var spine := TextureRect.new()
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	g.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0.32), Color(0, 0, 0, 0)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.width = 64
	gt.height = 8
	spine.texture = gt
	spine.stretch_mode = TextureRect.STRETCH_SCALE
	spine.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	spine.position = Vector2(740, 34)
	spine.size = Vector2(80, 932)
	spine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book.add_child(spine)
	for side in 2:
		var sc := ScrollContainer.new()
		sc.position = Vector2(70 + side * 742, 59)
		sc.size = Vector2(680, 886)
		sc.follow_focus = true
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		_book.add_child(sc)
		var box: VBoxContainer = _left if side == 0 else _right
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		box.add_theme_constant_override("separation", 12)
		sc.add_child(box)
	_tabbar.position = Vector2(1520, 70)
	_tabbar.add_theme_constant_override("separation", 8)
	_book.add_child(_tabbar)


func _build_crt() -> void:
	_crt.size = DESIGN
	_crt.visible = false
	_root.add_child(_crt)
	var screen := Panel.new()
	var ss := StyleBoxFlat.new()
	ss.bg_color = CRT_BG
	ss.set_corner_radius_all(40)
	ss.border_color = Color("#141410")
	ss.set_border_width_all(5)
	screen.add_theme_stylebox_override("panel", ss)
	screen.position = Vector2(170, 70)
	screen.size = Vector2(1380, 820)
	_crt.add_child(screen)
	_crt_tabs.position = Vector2(216, 96)
	_crt_tabs.size.x=1288
	_crt_tabs.add_theme_constant_override("separation", 14)
	_crt.add_child(_crt_tabs)
	var sc := ScrollContainer.new()
	sc.position = Vector2(216, 163)
	sc.follow_focus = true
	sc.size = Vector2(1288, 702)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_crt.add_child(sc)
	_crt_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_crt_body.add_theme_constant_override("separation", 10)
	sc.add_child(_crt_body)
	var ruler:=ColorRect.new()
	ruler.position=Vector2(216,150)
	ruler.size=Vector2(1288,2)
	ruler.color=Glass.LINE
	ruler.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_crt.add_child(ruler)
	var thumb:=Glass.panel(Color("#8abdb4"),Glass.LINE,7,0)
	sc.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	var rail:=Theme.new()
	rail.set_stylebox("grabber","VScrollBar",thumb)
	rail.set_stylebox("grabber_highlight","VScrollBar",Glass.panel(Glass.GOLD,Glass.GOLD,7,0))
	rail.set_stylebox("scroll","VScrollBar",Glass.panel(Glass.INK,Glass.DECK,7,0))
	_crt.theme=rail


# ------------------------------------------------------------ otevření a zavření
# Layout while hidden. Selecting twice would overwrite the user's return tab.
var _primed := false
var _map_origin := ""
func request_map() -> void:
	if not _map_origin.is_empty():return
	_map_origin = _tab if mode=="journal" and _tab in BOOK_PAGES else _book_tab
	mode="journal"
	_tab="help"
	_status_text=""

func prime_journal(focus:String) -> bool:
	if visible:return false
	_select_page("journal",focus)
	_primed=true
	if _tab=="help" or _dirty or _drawn_page!=_page_key():
		if _tab != "dukazy":
			_redraw()
			return true
		# Hidden, with field input locked. Finish each panel before showing
		# the desk. Visible edits and the headless path stay synchronous.
		_prepare_page()
		await get_tree().process_frame
		if not is_inside_tree() or GameState._quitting:return false
		if visible or _dirty or _drawn_page != _page_key():return false
		if profile_redraw:_stamp_usec = Time.get_ticks_usec()
		await _page_evidence(true)
		_measure_phase("page_body")
		return true
	return false

func _select_page(m:String,focus:String) -> void:
	if motion: motion.kill()
	stowing = false
	if mode == "journal" and _tab not in ["lab", "zaver"]:
		_book_tab = _tab
	if m == "protocol":
		mode = "terminal"
		_tab = "zaver"
	elif m == "terminal":
		mode = "terminal"
		_tab = "lab"
	elif m == "phone":
		mode = "phone"
		_tab = "vyslech"
	elif focus != "":
		mode = "journal"
		_tab = "dukazy"
		if _sel != focus or not _opened: _flip = _faces.get(focus,false)
		_reset_filters()
		_return_record.clear()
		_back_person = ""
		_sel = focus
		_opened = true
	elif m == "journal" and (mode != "journal" or _tab in ["lab", "zaver"]):
		mode = "journal"
		_tab = _book_tab
		_status_text = ""

func open_desk(m: String, focus := "") -> void:
	var opening := not visible
	var resume:bool = focus=="" and m=="journal" and f.terminal_view.get("tab","")==_tab
	if not _primed or m!="journal":
		_select_page(m,focus)
	if (_tab=="help" and not _primed) or _dirty or _drawn_page != _page_key():
		_redraw()
	_primed=false
	show()
	_record_visible_faces()
	if resume:
		_restore_offset(Vector2i(f.terminal_view.get("page_left",0),f.terminal_view.get("page_right",0)))
	elif not focus.is_empty(): _restore_offset(Vector2i.ZERO)
	if opening:
		GameState.play_2d("paper", -12.0, 0.9)
		carrier.position.y = size.y*.80 if not GameState.calm_motion else 0.0
		motion = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		motion.tween_property(carrier,"position:y",0.0,.29 if not GameState.calm_motion else .01).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func stow() -> void:
	if stowing: return
	stowing = true
	if motion: motion.kill()
	motion = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	motion.tween_property(carrier,"position:y",size.y,.22 if not GameState.calm_motion else .01).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	motion.tween_callback(close_desk)

func _page_key() -> Array:
	return [mode, _tab, _sel, _opened, _flip, _filter, _back_person, TranslationServer.get_locale(), GameState.text_large]


func remember() -> void:
	var position_on_page := _page_offset()
	f.terminal_view.merge({"cards":_as_cards, "timeline_source":_timeline_source, "report_step":_report_step,
		"report_question":_report_question, "report_left":_report_offsets.x, "report_right":_report_offsets.y,
		"hint_level":_hint_level},true)
	if _tab != "help":
		f.terminal_view.page_left = position_on_page.x
		f.terminal_view.page_right = position_on_page.y
	f.terminal_view.merge({"comparison_faces":_faces.duplicate(),"magnify":_reading_size,
		"query":_query,"category":_category,"room_filter":_filter,"state_filter":_state,
		"grid":_escroll,"link_a":_link_a,"link_b":_link_b,"return_record":_return_record.duplicate()},true)
	f.terminal_view.merge({"book_tab":_book_tab if mode == "terminal" else _tab,"turned":_turned.duplicate(),"tab":_tab,"selected":_sel,"opened":_opened,"reverse":_flip,"trace":_trace,"person":_person},true)

func _page_offset() -> Vector2i:
	return Vector2i(_left.get_parent().scroll_vertical,_right.get_parent().scroll_vertical)

func _restore_offset(pos:Vector2i) -> void:
	_left.get_parent().set_deferred("scroll_vertical", pos.x)
	_right.get_parent().set_deferred("scroll_vertical", pos.y)

func close_desk() -> void:
	if _map_tab!="":
		if _tab=="help":
			mode=_map_mode
			_tab=_map_tab
			_restore_map_origin()
		_map_tab=""
	if _map_origin!="":
		if _tab=="help":
			_tab=_map_origin
			_book_tab=_map_origin
		_map_origin=""
	remember()
	stowing = false
	hide()
	closed.emit()


func _return_to_book(page := "") -> void:
	if stowing: return
	mode = "journal"
	_tab = _book_tab if page.is_empty() else page
	_status_text = ""
	GameState.play_2d("paper", -12.0)
	_redraw()
	remember()
	for button in _tabbar.get_children():
		if button.get_meta("book_id", "") == _tab:
			button.grab_focus()
			break

func _remember_map_origin() -> void:
	_note_from_map = {"offset":_page_offset(), "book":_book_tab}
	if mode == "terminal" and _tab == "zaver" and _crt_body.get_child_count() > 0:
		var report = _crt_body.get_child(0)
		if "scrolls" in report and report.scrolls.size()==2:
			_report_offsets = Vector2i(report.scrolls[0].scroll_vertical,report.scrolls[1].scroll_vertical)

func _restore_map_origin() -> void:
	if _note_from_map.is_empty():return
	_book_tab = _note_from_map.book
	_restore_offset(_note_from_map.offset)
	_note_from_map.clear()

func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed:
		var editing:=get_viewport().gui_get_focus_owner()
		if editing is LineEdit or editing is TextEdit:
			if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
				editing.release_focus()
			get_viewport().set_input_as_handled()
			return
	if visible and event.is_action_pressed("field_map"):
		var current := get_viewport().gui_get_focus_owner()
		if current is LineEdit or current is TextEdit:return
		get_viewport().set_input_as_handled()
		if _tab=="help":
			if _map_tab!="":
				mode=_map_mode
				_tab=_map_tab
				_map_tab=""
				_redraw()
				_restore_map_origin()
				remember()
			else:stow()
		else:
			_remember_map_origin()
			_map_tab=_tab
			_map_mode=mode
			_navigate("help")
		return
	if visible and mode == "terminal" and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_BACKSPACE:
		var owner := get_viewport().gui_get_focus_owner()
		if owner is LineEdit or owner is TextEdit: return
		get_viewport().set_input_as_handled()
		_return_to_book()
		return
	if visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause") or event.is_action_pressed("journal")):
		var focus := get_viewport().gui_get_focus_owner()
		if event.is_action_pressed("journal") and (focus is LineEdit or focus is TextEdit): return
		get_viewport().set_input_as_handled()
		stow()


func _process(_d: float) -> void:
	if visible and _dirty:
		_dirty = false
		_redraw()


func _has_unanalysed() -> bool:
	if f.is_new():
		for e: Dictionary in f.display_evidence():
			if e["kind"] in ["sample", "print"] and (not f.processed.has(e["id"]) or not f.lab_results.any(func(r: Dictionary) -> bool: return r["trace"] == e["id"])):
				return true
		return false
	for e: Dictionary in f.display_evidence():
		if e["kind"] == "sample" and not f.analysed.has(e["id"]):
			return true
	return false


func _clear(box: Container) -> void:
	for ch in box.get_children():
		if ch == _people_scroll or ch == _filter_bar:
			ch.hide()
			continue
		box.remove_child(ch)
		ch.queue_free()


func _prepare_page() -> void:
	_dirty = false
	if profile_redraw:
		redraw_times.clear()
		_stamp_usec = Time.get_ticks_usec()
	var terminal := mode == "terminal"
	_fit()
	_book.visible = not terminal
	_crt.visible = terminal
	if terminal:
		_drawn_page = _page_key()
		_draw_crt()
		return
	if _tab == "dukazy" and _opened and f.has(_sel):
		f.mark_read(_sel)
		_dirty = false
	var tabs_key := [_tab, _sel, _opened, mode == "phone" or not f.heard.is_empty() or f.is_new(), f.unread.size(), TranslationServer.get_locale(), GameState.text_large]
	if _drawn_tabs != tabs_key:
		_drawn_tabs = tabs_key
		_clear(_tabbar)
		for entry: Array in PRIMARY_TABS:
			_tabbar.add_child(_tab_button(entry[0], tr(entry[1])))
		if _tab=="dukazy" and _opened and f.has(_sel):
			var quick := _tab_button("quick","Add note")
			quick.pressed.connect(func(): _notebook.open_for(self,_sel,_flip))
			quick.tooltip_text="Edit your own hypothesis about the open record"
			_tabbar.add_child(quick)
		if _is_field_case() and _tab!="spis":
			var pin := _lbl(str(f.field_question()).split(" — ")[-1],20,Glass.PAPER,Glass.BOLD)
			pin.size_flags_horizontal=Control.SIZE_FILL
			pin.custom_minimum_size.x=202
			pin.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			pin.max_lines_visible=7
			_question_pin=pin
			pin.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
			pin.tooltip_text=pin.text
			pin.mouse_filter=Control.MOUSE_FILTER_PASS
			_tabbar.add_child(pin)
	_drawn_page = _page_key()
	_measure_phase("tabs")
	_clear(_left)
	_clear(_right)
	_measure_phase("remove_previous_page")


func _redraw() -> void:
	_prepare_page()
	if mode == "terminal":return
	match _tab:
		"notes": _notebook.build(self)
		"tools": _page_tools()
		"help":
			_left.add_child(_heading("Field Guide",48))
			_left.add_child(_hand("Read the case → Find evidence → Compare and connect → Prepare your report → Submit at the exit",20,INK_BLUE))
			_left.add_child(_typed(_field_guide_v3() if f.is_v3() else FIELD_GUIDE,19))
			if f.is_v3():
				_guide_traits()
			_right.add_child(_heading("Finding your way   ["+Brief.key_name("field_map")+"]",34))
			if is_instance_valid(field_level) and is_instance_valid(field_actor):
				var plan := preload("res://scripts/cases/field_plan.gd").new()
				plan.survey(field_level,field_actor)
				_right.add_child(plan)
				_right.add_child(_para("North ↑    Blue · you    Red · exit    Gaps · doors",17,INK_BLUE))
				var doors := _para("Select a room below to trace its doorways on the plan. A locked door still needs its key.",17,INK_BLUE)
				if not _is_field_case() and plan.recovery!="":
					var site:=plan.names.find(plan.recovery)
					if site>=0:
						_right.add_child(_para("Gold   /   %02d   %s   ·   place of discovery"%[site+1,plan.recovery],19,RED))
						doors.text=plan.directions(site)
						plan.queue_redraw()
				_right.add_child(doors)
				var key := GridContainer.new()
				key.columns = 2
				key.add_theme_constant_override("h_separation",5)
				key.add_theme_constant_override("v_separation",2)
				for n in plan.names.size():
					var visited:bool=f.inquiry.get("visited",{}).has(plan.names[n])
					var status:="  ·  Here" if n==plan.current else ("  ·  Visited" if visited else "")
					var entry := _ink_button("%02d   %s" % [n+1,plan.names[n]]+status,16)
					entry.alignment=HORIZONTAL_ALIGNMENT_LEFT
					entry.pressed.connect(func():doors.text=plan.directions(n))
					entry.custom_minimum_size.x=300
					entry.clip_text=false
					entry.tooltip_text=plan.names[n]
					key.add_child(entry)
				_right.add_child(key)
				var checked := {}
				for entry:Dictionary in f.display_evidence():
					var room := _where(entry)
					if not checked.has(room): checked[room] = PackedStringArray()
					checked[room].append(str(entry.title))
					if not str(f.notes.get(entry.id,"")).is_empty():
						var reminder:=_ink_button("My note   /   "+room+"   ·   "+str(f.notes[entry.id]).left(72),20)
						reminder.pressed.connect(_notebook.open_for.bind(self,entry.id,_faces.get(entry.id,false)))
						_right.add_child(reminder)
				if not checked.is_empty():
					_right.add_child(_heading("Filed on this visit",26))
				for room:String in checked:
					_right.add_child(_para(room+"   /   "+", ".join(checked[room]),20,INK_BLUE))
				var register := plan.key_register()
				if not register.is_empty():
					_right.add_child(_heading(tr("Facilities key register"), 26))
					_right.add_child(_para(register, 19, INK))
			_right.add_child(_para(ROUTE_NOTES.get(f.c.get("pavilion",""),"Return to the public entrance to submit your report."),23,INK))
			_right.add_child(_heading("Blood and prints",28))
			_right.add_child(_para("In Laboratory, prepare the trace. Choose a reference of the same type from a record you collected. An inconclusive comparison leaves the person in play.",19,INK))
			_right.add_child(_heading("First lead",30))
			_right.add_child(_hand(f.field_lead() if _is_field_case() else Brief.view(f.c).first_task,27,INK_BLUE))
		"spis": _page_spis()
		"podezreli": _page_suspects()
		"dukazy": _page_evidence()
		"osa": _page_timeline()
		"souvislosti": _page_links()
		"vyslech": _page_interview()
		_: _page_spis()
	_measure_phase("page_body")
	_record_visible_faces()


func _record_visible_faces() -> void:
	# A primed journal can be built while still hidden. Only credit an actual view.
	if not is_visible_in_tree() or not _is_field_case() or mode!="journal":return
	if _tab=="dukazy" and _opened and _flip and f.has(_sel):
		f.note_reverse(_sel)
	elif _tab=="souvislosti":
		for id:String in [_link_a,_link_b]:
			if f.has(id) and _faces.get(id,false):f.note_reverse(id)
	if is_instance_valid(_question_pin) and _question_pin.is_inside_tree():
		var question:=str(f.field_question()).split(" — ")[-1]
		_question_pin.text=question.left(1).to_upper()+question.substr(1)
		_question_pin.tooltip_text=f.field_question()


func _tab_button(id: String, text: String) -> Control:
	var b := Button.new()
	b.set_meta("book_id", id)
	var active := _tab == id or (id == "tools" and _tab in ["help","osa","souvislosti","vyslech"])
	var col: Color = TAB_COLORS.get(id,Color("#3c6567"))
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.corner_radius_top_right = 10
	sb.corner_radius_bottom_right = 10
	sb.content_margin_left = 16
	sb.content_margin_right = 9
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(3, 3)
	for st: String in ["normal", "hover", "pressed", "focus"]:
		var s2 := sb.duplicate() as StyleBoxFlat
		if st=="focus":
			s2.bg_color=Color.TRANSPARENT
			s2.set_border_width_all(2)
			s2.border_color=Color("#ffe7aa")
		elif st=="hover":
			s2.bg_color = col.lightened(.055)
		elif st == "pressed":
			s2.bg_color = col.darkened(.10)
		if active and st!="focus":
			s2.border_width_left=8
			s2.border_color=Color("#fff3d7")
		b.add_theme_stylebox_override(st, s2)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.custom_minimum_size = Vector2(192 if active else 184, 78)
	b.text = text
	if id == "dukazy" and not f.unread.is_empty():
		b.text += "  •%d" % f.unread.size()
	b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_override("font", _f_title)
	b.add_theme_font_size_override("font_size", mini(29,_sz(24)))
	b.add_theme_color_override("font_color", Color("#fff9eb"))
	b.add_theme_color_override("font_focus_color", Color("#fff9eb"))
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", Color.WHITE)
	if id!="quick": b.pressed.connect(_navigate.bind(id))

	return b


## Primary tabs and contextual links use the same return path on the physical terminal.
func _navigate(id: String) -> void:
	if stowing: return
	if mode == "journal": _book_tab = _tab
	mode = "terminal" if id in ["lab","zaver"] else "journal"
	_tab = id
	if _tab!="help": _map_tab=""
	if id=="dukazy" and _opened: _flip=_faces.get(_sel,_flip)
	_status_text = ""
	GameState.play_2d("paper", -12.0)
	_redraw()
	_restore_offset(Vector2i.ZERO)
	remember()
	for b in _tabbar.get_children():
		if b.get_meta("book_id","") == id:
			b.grab_focus()
			break

func _book_link(parent: Container, title: String, id: String) -> Button:
	var b := _ink_button(tr(title), 23)
	b.alignment=HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size.y=54
	var paper:=Glass.panel(Color("#194345"), Color("#0e3032"),18,8)
	paper.border_width_left=7
	paper.border_color=Color("#b07633")
	b.add_theme_stylebox_override("normal",paper)
	b.add_theme_color_override("font_color",Glass.PAPER)
	b.add_theme_color_override("font_focus_color",Glass.GOLD)
	b.pressed.connect(_navigate.bind(id))
	parent.add_child(b)
	return b

func _page_tools() -> void:
	_left.add_child(_heading(tr("Field tools"), 48))
	for entry: Array in [["lab","Laboratory","Prepare a trace and compare it with a reference card."],["osa","Timeline","Put events and clock readings in order."],["souvislosti","Connections","Compare two original records side by side."],["vyslech","Statements","Call a witness or check a previous account."],["help","Field Guide","Find a room or look up a characteristic."]]:
		if entry[0] == "vyslech" and mode != "phone" and f.heard.is_empty() and not f.is_new(): continue
		_book_link(_left, entry[1], entry[0])
		_left.add_child(_para(tr(entry[2]), 18, INK_SOFT))
	preload("res://scripts/cases/field_sheets.gd").add(self)
	_right.add_child(_heading(tr("Current lead"), 34))
	_right.add_child(_hand(_next_lead() if f.is_v3() or not f.display_evidence().is_empty() else Brief.view(f.c).first_task, 25, INK_BLUE))

# ------------------------------------------------------------ stránka SPIS
const FIELD_GUIDE_V3 := "1   {kit} shows the kit. Use the wheel or pick a slot. {torch} flashlight · {light} switch · {camera} camera (left click). Aim until you see {use}. Move closer if the key disappears.\n\n2   {swab} swab · {brush} brush · {tweezers} tweezers · {tape} fibre tape. Press {use} at the mark. Open Evidence in {journal} and pick Next check. Use Laboratory for blood and prints.\n\n3   Compare a characteristic. Test it in People. Check the time against records and alibis. Remove a filter to test another idea.\n\n4   Use in report cites a record. Support each answer in Final Report and submit at the exit."

func _guide_traits() -> void:
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(0, 470)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(_lbl("REFERENCE PATTERNS · GENERAL, NOT FROM THIS CASE", 16, RED, _f_title))
	for code: String in V3D.TRAIT_ORDER:
		var t: Dictionary = V3D.TRAITS[code]
		var row := HBoxContainer.new()
		row.add_child(TraitBadge.new(code))
		row.add_child(_lbl(t.name, 21, INK, _f_semi))
		box.add_child(row)
		box.add_child(_para("What it is: %s" % t.what, 16, INK))
		box.add_child(_para("Valid match: %s" % t.valid, 16, INK_BLUE))
		box.add_child(_para("Looks similar: %s" % t.similar, 16, INK_SOFT))
		box.add_child(_para("How: %s" % t.action, 16, INK))
	sc.add_child(box)
	_left.add_child(sc)


const ROUTE_NOTES := {
	"prijem":"Face Corridor A from the chequered reception. The first door on the right is the nurses’ station, opposite Room 104. Go through the nurses’ station to reach the examination room. Corridor B branches off reception beside the desk and serves Medical Records, the operating theatre and the store. To leave, return to the chequered floor and use the glass entrance doors.",
	"hudba":"From the service rooms return through the nave, past the pews, into the narthex. Continue into the west porch for the street door. The choir rehearsal room opens off the narthex and connects to the robing room.",
	"zasobovani":"From the service rooms cross the sorting floor to parcel acceptance. The weighing bay opens off parcel acceptance. For the street door, go from parcel acceptance into the street entrance.",
	"provoz":"From the service rooms cross the auditorium into the foyer. The film inspection bench stands near the stage. From the foyer, go through the ticket lobby to reach the street door. The interval lounge connects the foyer to the public film library."
}
const FIELD_GUIDE := "Read the case and visit the place named in the opening lead. Inspect documents on both sides. Take a swab or lift a print at the scene. In Laboratory, prepare the trace and compare it with a reference card you have found. Use Suspects and Timeline to check your account. Choose your answers in Final Report and attach the records that support them. At the building exit, select Submit and leave."
func _field_guide_v3() -> String:
	return tr(FIELD_GUIDE_V3).format({"kit":Brief.key_name("field_kit"), "torch":Brief.key_name("tool_torch"), "camera":Brief.key_name("tool_camera"), "light":Brief.key_name("flashlight"), "journal":Brief.key_name("journal"), "use":Brief.key_name("interact"), "swab":Brief.key_name("tool_sample"), "brush":Brief.key_name("tool_print"), "tweezers":Brief.key_name("tool_tweezers"), "tape":Brief.key_name("tool_lift_tape")})

func _page_spis() -> void:
	var c: Dictionary = Brief.view(f.c)
	var top := HBoxContainer.new()
	top.add_child(_lbl(tr("hud.case_id").format({"code": c.get("code", "")}).to_upper(), 20, INK_SOFT, _f_type_b))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)
	top.add_child(_lbl(Brief.Terms.difficulty(int(c["level"])).to_upper(), 20, RED, _f_title))
	_left.add_child(top)
	_left.add_child(_heading(String(c["title"]).to_upper(), 58))
	_left.add_child(_lbl(("%s  ·  %s" % [c["family_title"], c.get("pav_name",c["layout_name"]) if f.is_v3() else c["layout_name"]]) + ("" if f.is_v3() else "  ·  Legacy Case"), 19, INK_SOFT, _f_italic))
	var vrow := HBoxContainer.new()
	vrow.add_theme_constant_override("separation", 18)
	var v: Dictionary = c["victim"]
	var protected_card:Control=_polaroid(Faces.portrait("victim_redacted"), "", 150, -3.0, false)
	vrow.add_child(protected_card)
	Faces.stamp(protected_card,"victim_redacted")
	var vcol := VBoxContainer.new()
	vcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vcol.add_child(_lbl(tr("journal.victim"), 18, RED, _f_title))
	vcol.add_child(_lbl(v["name"], 34, INK, _f_semi))
	vcol.add_child(_lbl(String(v["role"]), 22, INK_SOFT, _f_italic))
	vrow.add_child(vcol)
	_left.add_child(vrow)
	_service_card()
	if _is_field_case():
		if f.c.has("record_scene"):_left.add_child(_para(f.field_lead(),22,INK_BLUE))
		else:_left.add_child(_para("Follow the container seal. Read the %s on the edge, then check whether the inventory had already changed." % f.c.get("edge_label","marks"),24,INK_BLUE))
		if not str(f.inquiry.get("aid","")).is_empty():
			var service:=_ink_button("Field assistance",24)
			service.pressed.connect(func(): preload("res://scripts/cases/field_service.gd").open(self,f))
			_left.add_child(service)
	_left.add_child(_typed(c["report"], 19))
	if String(c.get("original", "")) != "":
		_left.add_child(_para(String(c["original"]), 18, INK_SOFT))
	_left.add_child(_para(tr("journal.known_start") + c["known"], 21, INK_SOFT))
	if f.solved:
		_left.add_child(_stamp_img("stamp_uzavreno.png", 260))
	# pravá stránka – otevřená otázka, úkol, nápověda
	_right.add_child(_heading(tr("journal.question"), 34))
	_right.add_child(_hand(f.field_question() if _is_field_case() else c["open"], 34, INK_BLUE))
	_right.add_child(_para(c["reason"], 21, INK))
	if f.is_new():
		var to_do := PackedStringArray()
		for k: String in f.dims():
			to_do.append(("✓ " if String(f.draft.get(k, "")) != "" else "○ ") + f.dim_name(k))
		_right.add_child(_lbl("TO ESTABLISH", 20, RED, _f_title))
		_right.add_child(_para("   ·   ".join(to_do), 21, INK))
	_right.add_child(_lbl(tr("OPENING LEAD"), 20, RED, _f_title))
	_right.add_child(_para(f.field_lead() if _is_field_case() else c.first_task,21,INK_BLUE))
	if not _is_field_case() and not f.display_evidence().is_empty():
		_right.add_child(_lbl(tr("FOLLOW UP"), 20, RED, _f_title))
		_right.add_child(_para(_next_lead(),21,INK_BLUE))
	if not f.notes.is_empty():
		var notebook:=_ink_button("My hypotheses   /   Review notes",22)
		notebook.pressed.connect(_navigate.bind("notes"))
		_right.add_child(notebook)
	if f.has(_sel):
		var resume:=_ink_button("Continue reading   /   "+str(f.display_ev(_sel).title),22)
		resume.pressed.connect(_read_source.bind(_sel))
		_right.add_child(resume)
	var recent: Array = f.display_evidence().slice(-3)
	if not recent.is_empty():
		_right.add_child(_lbl("LAST COLLECTED   /   OPEN RECORD",17,RED,_f_title))
		recent.reverse()
		for record: Dictionary in recent:
			var jump := _ink_button(String(record.title).left(52) + "  ·  " + _evidence_state(record),16)
			jump.pressed.connect(_read_source.bind(record.id))
			_right.add_child(jump)
	_right.add_child(_rule())
	_book_link(_right, "Map & field guide", "help")
	_right.add_child(_heading(tr("journal.hint"), 28))
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	for i in [1, 2, 3]:
		var b := _ink_button([tr("journal.hint_question"), tr("journal.hint_place"), tr("journal.hint_compare")][i - 1], 22)
		b.disabled = i > _hint_level + 1
		b.pressed.connect(func() -> void:
			_hint_level = maxi(_hint_level, i)
			_hint_text = _field_hint(i) if f.is_v3() else f.hint(i)
			edited.emit()
			_redraw())
		hb.add_child(b)
	_right.add_child(hb)
	if _hint_text != "":
		_right.add_child(_note_card(_hint_text))
	_right.add_child(_rule())
	if f.solved:
		_right.add_child(_heading(tr("journal.reconstruction"), 28))
		_right.add_child(_para(c["story"], 22, INK))
		_right.add_child(_hand(c["consequence"], 26, INK_BLUE))
		var hb2 := HBoxContainer.new()
		hb2.add_theme_constant_override("separation", 14)
		for a: Array in [["novy", "New Case"], ["menu", "Return to Office"]]:
			var b := _ink_button(a[1], 24)
			b.pressed.connect(func() -> void: finished_requested.emit(a[0]))
			hb2.add_child(b)
		_right.add_child(hb2)
	else:
		_overview()
		var shelve := _ink_button(tr("journal.shelve"), 22)
		shelve.pressed.connect(func() -> void: shelve_requested.emit())
		_right.add_child(shelve)


## The next step that follows from what the player has, without naming an answer.
func _next_lead() -> String:
	if _is_field_case(): return f.field_lead()
	if f.is_v3() and not f.has("ohledani"):
		return f.Survey.start(f.c)
	if f.is_v3() and not f.has("soupis"):
		return "Check the attendance list in the %s. Follow the staff door at the far end of the main hall. Use the floor plan in Field Guide." % Brief.Terms.room(f.c,"R") if f.c.pavilion!="prijem" else "Check the attendance list in Corridor A. Use Field Guide for the floor plan."
	if f.is_new() and f.draft_filled()==f.dims().size():
		if f.draft.get("support",[]).is_empty():
			return "Your answers are saved. Attach supporting records in Final Report before leaving."
		return "Check that each answer has support. Use the exit in Field Guide to submit your report."
	for e:Dictionary in f.display_evidence():
		if e.kind in ["sample","print"] and not f.processed.has(e.id) and f.is_new():
			return "Open Laboratory and prepare the trace from %s." % Brief.Terms.room(f.c,e.room)
	if f.is_v3():
		for id:String in f.found:
			if String(f.ev(id).get("trait",""))!="" and not f.recognised(id):
				return "Open the trace in Evidence. Check both sides and compare it with the Field Guide."
		if f.filter_codes().is_empty():
			return "Check which characteristics belong to this incident. Use a verified trace to filter People."
		return "Check your remaining names against Statements and Timeline. Cite the records that settle each question."
	for e:Dictionary in f.display_evidence():
		if e.kind=="sample" and not f.analysed.has(e.id):return "A sample is waiting in Laboratory."
	return "Choose your answers in Final Report and attach the records that support them."


## Přehled stavu vyšetřování: počitadla, místnosti s počtem nalezených podkladů a hráčova
## vlastní rozhodnutí o podezřelých. Jen to, co hráč už ví – nic neprozrazuje.
func _service_card() -> void:
	var service := Glass.box(_left, Glass.panel(Glass.DECK,Glass.LINE,16,12),6)
	var data:Dictionary = Career.progress(_career)
	Glass.note(service, "Level %d    /    %s    ·    %d Coins" % [data.level,data.rank,Career.credits(_career)],27,Glass.GOLD,Glass.BOLD)
	var progress := ProgressBar.new()
	progress.custom_minimum_size.y=12
	progress.show_percentage=false
	progress.add_theme_stylebox_override("background",Glass.panel(Color("#486064"),Glass.LINE))
	progress.add_theme_stylebox_override("fill",Glass.panel(Glass.SEA,Glass.SEA))
	progress.value=100*float(data.ratio)
	service.add_child(progress)
	Glass.note(service, "%d XP   ·   %d / %d   ·   %d to next level" % [data.xp, data.current, data.needed, data.remaining],24,Glass.WHITE)

func _overview() -> void:
	_right.add_child(_heading(tr("overview.heading"), 28))
	var found: Array = f.display_evidence()
	var waiting := 0
	for e: Dictionary in found:
		if e.kind in ["print","sample"] and not (f.processed if f.is_new() else f.analysed).has(e.id):
			waiting += 1
	var tiles := HBoxContainer.new()
	tiles.add_theme_constant_override("separation", 12)
	tiles.add_child(_tile(tr("overview.records"), str(found.size()), INK))
	tiles.add_child(_tile(tr("overview.unread"), str(f.unread.size()), RED if f.unread.size() > 0 else INK_SOFT))
	tiles.add_child(_tile(tr("overview.samples"), str(waiting), RED if waiting > 0 else INK_SOFT))
	_right.add_child(tiles)
	# Do not reveal a room's unused evidence slots.
	var located := {}
	for e: Dictionary in found:
		var room := _where(e)
		located[room] = int(located.get(room,0))+1
	for room: String in located:
		_right.add_child(_para("%s   ·   %d filed" % [room,located[room]],17,INK_SOFT))
	var sus := 0
	var out := 0
	var known: Array = f.known_persons()
	for p: Dictionary in known:
		match String(f.marks.get(p["id"], "")):
			"sus": sus += 1
			"out": out += 1
	if not known.is_empty():
		_right.add_child(_para(tr("overview.marks").format({"checking": sus, "out": out, "open": known.size() - sus - out}), 19, INK_SOFT))


func _tile(title: String, value: String, col: Color) -> Control:
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.15, 0.12, 0.08, 0.06)
	sb.border_color = Color(0.15, 0.12, 0.08, 0.35)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 4
	sb.content_margin_bottom = 6
	pc.add_theme_stylebox_override("panel", sb)
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -4)
	v.add_child(_lbl(title, 14, INK_SOFT, _f_title))
	v.add_child(_lbl(value, 30, col, _f_title))
	pc.add_child(v)
	return pc


## Záznam služby: co bylo nalezeno, kde a kdy (herní čas od vstupu), nejnovější nahoře.
func _duty_log(limit: int) -> void:
	_right.add_child(_heading(tr("overview.log"), 34))
	if f.found.is_empty():
		_right.add_child(_hand(tr("overview.empty"), 24, INK_SOFT))
		return
	var ids: Array = f.found.duplicate()
	ids.reverse()
	for id: String in ids.slice(0, limit):
		var e: Dictionary = f.display_ev(id)
		var info: Dictionary = f.found_info.get(id, {})
		var t := int(float(info.get("t", 0.0)))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var tl := _lbl("%02d:%02d" % [t / 60, t % 60], 17, RED, _f_type_b)
		tl.custom_minimum_size.x = 64
		row.add_child(tl)
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", -2)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_child(_lbl(String(e["title"]), 19, INK, _f_semi))
		col.add_child(_lbl(Brief.Terms.room(f.c, String(info.get("room", e["room"]))) + (tr("overview.new") if f.unread.has(id) else ""), 15, INK_SOFT, _f_italic))
		row.add_child(col)
		_right.add_child(row)
	if ids.size() > limit:
		_right.add_child(_lbl(tr("overview.older").format({"count": ids.size() - limit}), 15, INK_SOFT, _f_italic))


# ------------------------------------------------------------ stránka PODEZŘELÍ
func _page_suspects() -> void:
	if f.is_v3():
		_page_people_v3()
		return
	if f.is_new():
		_page_suspects_new()
		return
	var known: Array = f.known_persons()
	_left.add_child(_heading(tr("s.ui.people"), 52))
	if known.is_empty():
		_left.add_child(_hand(tr("s.ui.unknown"), 28, INK_BLUE))
		return
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 10)
	if _person == "" or f.person(_person).is_empty():
		_person = known[0]["id"]
	var i := 0
	for p: Dictionary in known:
		var card := _polaroid(_portrait_for(p["name"], p["gender"]), "%s\n%s" % [p["name"], Brief.Terms.Legacy.text(p.role)], 168, [-3.0, 2.0, -1.0, 3.0, -2.0, 1.5][i % 6], true, f.marks.get(p["id"], ""), p["id"] == _person)
		card.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				_person = p["id"]
				GameState.play_2d("paper", -14.0)
				_redraw())
		grid.add_child(card)
		i += 1
	_left.add_child(grid)
	var remaining: int = (f.c["persons"] as Array).size() - known.size()
	if remaining > 0 and not f.has("soupis"):
		_left.add_child(_hand(tr("s.ui.another"), 24, INK_SOFT))
	# pravá stránka – karta osoby
	var p: Dictionary = f.person(_person)
	_right.add_child(_heading(String(p["name"]).to_upper(), 42))
	_right.add_child(_lbl(Brief.Terms.Legacy.text(p.role), 24, INK_SOFT, _f_italic))
	var marks := HBoxContainer.new()
	marks.add_theme_constant_override("separation", 10)
	for mk: Array in [["sus", tr("s.ui.sus")], ["out", tr("s.ui.rule")], ["", tr("s.ui.clear")]]:
		var b := _ink_button(mk[1], 21)
		b.toggle_mode = true
		b.button_pressed = f.marks.get(_person, "") == mk[0]
		b.pressed.connect(func() -> void:
			f.set_mark(_person, mk[0])
			GameState.play_2d("keypad_beep", -20.0, 0.6))
		marks.add_child(b)
	_right.add_child(marks)
	_right.add_child(_rule())
	_right.add_child(_heading(tr("s.ui.statement"), 26))
	if f.heard.has(_person):
		for line: String in p["statement"]:
			_right.add_child(_typed("“%s”" % f.EvidenceText.statement(f.c, p, line), 18))
	else:
		_right.add_child(_hand(tr("s.ui.call"), 24, INK_BLUE))
	for k: String in f.asked:
		if k.begins_with(_person + "|"):
			_right.add_child(_para(tr("s.ui.about") % f.display_ev(k.get_slice("|", 1))["title"], 18, INK_SOFT))
			_right.add_child(_typed("“%s”" % (tr("phone.nothing") if f.asked[k] == "K tomu nemám co dodat. Na tom papíře nic o mně není." else Brief.Terms.Legacy.text(f.asked[k])), 18))
	var mentions := []
	for e: Dictionary in f.display_evidence():
		if (e["front"] + e["back"]).contains(p["name"]):
			mentions.append(e)
	if not mentions.is_empty():
		_right.add_child(_heading(tr("s.ui.mentions"), 24))
		for e: Dictionary in mentions:
			var b := _ink_button("→  " + e["title"], 21)
			b.pressed.connect(func() -> void:
				_tab = "dukazy"
				_sel = e["id"]
				_flip = false
				_redraw())
			_right.add_child(b)


# ------------------------------------------------------------ stránka DŮKAZY
func _where(e: Dictionary) -> String:
	if e.has("field_location"):
		return String({"hudba":"Public sanctuary","provoz":"Public cinema","zasobovani":"Parcel concourse"}.get(f.c.pavilion,Brief.Terms.room(f.c,e.room)))
	return Brief.Terms.room(f.c,e.room)

func _field_hint(stage: int) -> String:
	if _is_field_case(): return f.hint(stage)
	f.hints_used += 1
	var guidance := _next_lead()
	if not f.has("ohledani"):
		return guidance+(" Open Field Guide and select the room where the victim was found. Aim at the numbered exhibits, then follow the tool prompt." if stage>1 else "")
	var first := String(Brief.view(f.c).first_task)
	if f.display_evidence().is_empty() or not f.has("soupis"):
		if stage == 1: return first
		var route := String(ROUTE_NOTES.get(f.c.pavilion,""))
		if stage == 2: return route
		return first + "  " + ("Follow the chequered floor to Corridor A." if f.c.pavilion=="prijem" else "Cross the large public hall. Use the staff door near the far right corner, then follow the side plates.") + " Sweep the desk and shelves with your torch. Look for the red stripe on a buff tab. Aim at the paper until Read document appears."
	# A location request should use the physical shelf, even for an unread tape.
	# Never read the offset, which statement is correct or the solution here.
	var recordings := 0
	var missing := ""
	for e: Dictionary in f.c.evidence:
		if e.kind != "tape": continue
		recordings += 1
		if missing.is_empty() and not f.has(e.id): missing = e.id
	if recordings >= 2:
		if not missing.is_empty():
			if stage == 1: return "Which recordings cover the same event? Check the two clocks independently."
			var tape: Dictionary = f.display_ev(missing)
			var spot := String(tape.get("spot_label",""))
			if spot.is_empty(): spot = _where(tape)
			return "Look for a cassette at %s. Aim at the cassette itself and press E." % spot if stage == 2 else "Open the collected tapes in Evidence. Mark the same distinctive sound on both clocks and put both times on Timeline."
		if stage == 3:
			return "Compare one shared sound on Timeline. The clock showing the later time at that instant is ahead. Use the same clock for both alibis."
	if stage == 1: return guidance
	if _has_unanalysed():
		return guidance + (" Compare like with like. Blood cards cannot identify a print." if stage==2 else " Open Evidence, choose Samples and select the record. Open Laboratory, prepare it, then choose Compare beside a name. A question mark is unreadable. Check more than one reference.")
	if stage == 2: return guidance + " Open a dated source in Timeline. Compare the interval it covers with the witness statement."
	return guidance + " In Evidence, turn a record over. Use the Field Guide comparison for a characteristic, then test that filter in People. In Final Report, attach the original records that let you reject other explanations."

const CLAIMS := {"record":"Tape","who":"Accused","item":"Object","place":"Location","window":"Time","dispute":"Dispute","sync":"Clocks"}
var _query := ""
var _reading_size := 26
var _faces := {}
var _return_record := {}
var _map_mode := ""
var _map_tab := ""

func _searchable(e: Dictionary) -> String:
	# Never search annotations, concealed sides or analysis fields by accident.
	var parts := PackedStringArray([str(e.title),_where(e),str(e.get("code","")),str(f.notes.get(e.id,""))])
	if e.id not in f.unread:
		parts.append(str(e.get("front","")))
		parts.append(str(f.display_origin(e)))
		if _turned.has(e.id):parts.append(str(e.get("back","")))
	return " ".join(parts).to_lower()

func _search_box() -> void:
	var row:=HBoxContainer.new()
	var input:=LineEdit.new()
	input.text=_query
	input.placeholder_text="Search records"
	input.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	input.add_theme_font_size_override("font_size",_sz(24))
	input.clear_button_enabled=true
	var submit:=func():
		_query=input.text.strip_edges().to_lower()
		_escroll=0
		_redraw()
		remember()
	input.text_submitted.connect(func(_value):submit.call())
	row.add_child(input)
	var find:=_ink_button("Find",22)
	find.size_flags_horizontal=Control.SIZE_SHRINK_END
	find.pressed.connect(submit)
	row.add_child(find)
	if not _query.is_empty():
		var clear:=_ink_button("Clear",22)
		clear.pressed.connect(func():_query="";_redraw())
		row.add_child(clear)
	_left.add_child(row)

func _cite_sources(key:String, ids:Array, attach:bool) -> void:
	if not f.result.is_empty():return
	# Keep individual membership so undoing a pair keeps the previously cited half.
	var changes:={}
	for id:String in ids:
		if f.has(id) and (id in f.cited_for(key))!=attach:
			changes[id]=not attach
			f.cite(key,id,attach)
	if changes.is_empty():return
	_undo_citation={"key":key, "sources":changes, "attached":attach}
	edited.emit()
	_redraw()

func _undo_sources() -> void:
	if _undo_citation.is_empty():return
	var old:Dictionary=_undo_citation
	_undo_citation={}
	for id:String in old.sources:
		if (id in f.cited_for(old.key))==old.attached:
			f.cite(old.key,id,old.sources[id])
	edited.emit()
	_redraw()

func _claim_picker(box:Control, ids:Array) -> void:
	var row:=HFlowContainer.new()
	row.add_theme_constant_override("h_separation",6)
	box.add_child(_hand("Cite for an answer",23,INK_BLUE))
	box.add_child(row)
	for k:String in f.dims():
		var all_in:=ids.all(func(id):return id in f.cited_for(k))
		var b:=_ink_button(("✓  " if all_in else "+  ")+str(CLAIMS.get(k,k)),21)
		b.autowrap_mode=TextServer.AUTOWRAP_OFF
		b.tooltip_text=("Remove from " if all_in else "Attach to ")+str(CLAIMS.get(k,k))
		b.pressed.connect(_cite_sources.bind(k,ids,not all_in))
		row.add_child(b)
	if not _undo_citation.is_empty() and ids.any(func(id):return _undo_citation.sources.has(id)):
		var label:=str(CLAIMS.get(_undo_citation.key,_undo_citation.key))
		var undo:=_ink_button(("Attached to " if _undo_citation.attached else "Removed from ")+label+"    /    Undo",20)
		undo.pressed.connect(_undo_sources)
		box.add_child(undo)

func _note_action(row:Control,id:String,back:bool) -> void:
	var note := _ink_button("Edit note" if not str(f.notes.get(id,"")).is_empty() else "Add note",22)
	note.pressed.connect(_notebook.open_for.bind(self,id,back))
	row.add_child(note)


func _read_actions(box:Control,id:String,paired:bool,row:=HFlowContainer.new()) -> void:
	row.add_theme_constant_override("h_separation",8)
	if paired:
		var flip:=_ink_button("Show front" if _faces.get(id,false) else "Turn over",23)
		flip.set_meta("flip_record",id)
		flip.pressed.connect(func():
			_faces[id]=not _faces.get(id,false)
			if _faces[id]:_turned[id]=true
			if id==_sel:_flip=_faces[id]
			remember()
			edited.emit()
			_redraw())
		row.add_child(flip)
	for size_step in [-1,1]:
		var zoom:=_ink_button("A−" if size_step<0 else "A+",23)
		zoom.custom_minimum_size.x=65
		zoom.disabled=(_reading_size<=24 if size_step<0 else _reading_size>=42)
		zoom.pressed.connect(func():
			_reading_size=clampi(_reading_size+size_step*4,24,42)
			remember()
			_redraw())
		row.add_child(zoom)
	if paired:
		var original:=_ink_button("Open",22)
		original.tooltip_text="Open original"
		original.pressed.connect(_read_source.bind(id))
		row.add_child(original)
		_note_action(row,id,_faces.get(id,false))
	var plain:=_ink_button("Original" if _transcript else "Transcript",21)
	plain.pressed.connect(func():
		_transcript=not _transcript
		f.terminal_view.transcript=_transcript
		edited.emit()
		_redraw())
	row.add_child(plain)
	for action:Button in row.get_children(): action.autowrap_mode=TextServer.AUTOWRAP_OFF
	box.add_child(row)

func _compare_side(box:Control,id:String) -> void:
	if not f.has(id):return
	var entry:Dictionary=f.display_ev(id)
	f.mark_read(id)
	var back:bool=_faces.get(id,false)
	box.add_child(_heading(str(entry.title),30))
	box.add_child(_para(_where(entry)+"    ·    "+f.display_origin(entry),21,INK_BLUE))
	_read_actions(box,id,true)
	box.add_child(_sheet(str(entry.back if back else entry.front),back,_reading_size))
	var memo:String=f.notes.get(id,"")
	if not memo.is_empty():box.add_child(_hand("My hypothesis   /   "+memo,24,INK_BLUE))

func _save_record_view() -> void:
	_return_record={"from":_tab,"mode":mode,"record":_sel,"open":_opened,"flip":_flip,
		"room":_filter,"category":_category,"state":_state,"query":_query,"grid":_escroll,
		"left":_left.get_parent().scroll_vertical,"right":_right.get_parent().scroll_vertical,
		"person":_back_person,"viewing":_person,"report_step":_report_step,"report_question":_report_question,
		"note":f.terminal_view.get("note_id",""),"book":_book_tab}

func _go_back() -> void:
	var old:=_return_record
	if old.is_empty():return
	_return_record={}
	_tab=old.from
	mode=old.mode
	_sel=old.record
	_opened=old.open
	_flip=old.flip
	_filter=old.room
	_category=old.category
	_state=old.state
	_query=old.query
	_escroll=int(old.grid)
	_back_person=old.person
	_person=old.get("viewing",_person)
	_book_tab=old.get("book",_book_tab)
	_report_step=int(old.get("report_step",_report_step))
	_report_question=old.get("report_question",_report_question)
	_redraw()
	_left.get_parent().set_deferred("scroll_vertical",int(old.left))
	_right.get_parent().set_deferred("scroll_vertical",int(old.right))
	remember()

func _reset_filters() -> void:
	_query=""
	_category = "All types"
	_state = "All states"
	_filter = ""
	_escroll = 0

func _read_source(id: String) -> void:
	if not f.has(id):return
	_save_record_view()
	_reset_filters()
	mode="journal"
	_tab="spis" if id=="uvod" else "dukazy"
	_sel=id
	_opened=true
	_flip=_faces.get(id,false)
	_back_person=""
	_redraw()
	_restore_offset(Vector2i.ZERO)

func _type_of(e: Dictionary) -> String:
	if e.kind in ["sample","print"]: return "Samples"
	if e.has("recording") or e.kind=="tape": return "Recordings"
	if e.get("trait","")!="": return "Traits"
	if e.kind=="photo": return "Photos"
	return "Documents"

func _cards_left(trace: String) -> int:
	var refs:Dictionary=f.references(f.trace_kind(trace))
	return refs.size()-f.comparison_rows(trace,refs).size()

func _evidence_state(e: Dictionary) -> String:
	if f.unread.has(e.id): return "Unread"
	if e.kind in ["sample","print"]:
		if not (f.processed if f.is_new() else f.analysed).has(e.id): return "Needs lab"
		if f.is_new() and f.comparison_rows(e.id,f.references(f.trace_kind(e.id))).is_empty(): return "Prepared"
		if f.is_new() and _cards_left(e.id)>0:return "Partly compared"
		return "Compared"
	if e.get("trait","")!="": return "Compared" if f.recognised(e.id) else "Check trait"
	return "Both sides" if _turned.has(e.id) else "Opened"

# PopupMenu creation registers a Window. Keep these three attached to the
# journal rather than allocating and tearing down native menu resources per find.
var _filter_bar: HFlowContainer
var _filter_choices := {}
var _filter_style := []

func _make_filter(field: String) -> void:
	var pick := OptionButton.new()
	pick.fit_to_longest_item=false
	pick.custom_minimum_size.x = 175 if field!="_filter" else 216
	_filter_bar.add_child(pick)
	pick.item_selected.connect(func(idx:int):
		set(field,_filter_choices[field][idx])
		_escroll=0
		_opened=false
		_sel=""
		_redraw())

func _prepare_filters() -> void:
	if _filter_bar:return
	_filter_bar=HFlowContainer.new()
	_filter_bar.hide()
	_left.add_child(_filter_bar)
	for field: String in ["_category","_state","_filter"]:
		_make_filter(field)

func _set_filters(categories: Array,states: Array,rooms: Array) -> void:
	_prepare_filters()
	var style := [GameState.text_large,TranslationServer.get_locale(),_compact_view()]
	var restyle := _filter_style!=style
	if restyle:
		_filter_style=style
		_filter_choices.clear()
	var i:=0
	for field: String in ["_category","_state","_filter"]:
		var pick:=_filter_bar.get_child(i) as OptionButton
		var values:Array=[categories,states,rooms][i]
		if restyle:
			pick.theme=theme if not GameState.text_large else _paper_theme()
			pick.add_theme_font_size_override("font_size",_sz(18))
			pick.clip_text=true
		if _filter_choices.get(field,[])!=values:
			pick.clear()
			for s: String in values:
				pick.add_item(s if not s.is_empty() else "All rooms")
			_filter_choices[field]=values
		pick.select(maxi(0,values.find(get(field))))
		pick.tooltip_text=pick.text
		i+=1
	_left.move_child(_filter_bar,-1)
	_filter_bar.show()

func _open_check(record: Dictionary) -> void:
	_read_source(record.id)
	if record.kind in ["sample","print"]:
		_trace = record.id
		_navigate("lab")
	else:
		remember()

func _pending_checks(records: Array) -> Array:
	var pending := []
	for record: Dictionary in records:
		if record.kind in ["sample","print"]:
			if not f.processed.has(record.id) or f.comparison_rows(record.id,f.references(f.trace_kind(record.id))).is_empty():
				pending.append(record)
		elif record.get("trait","") != "" and not f.recognised(record.id):
			pending.push_front(record)
	return pending

func _page_evidence(stagger := false) -> void:
	var list: Array = f.display_evidence()
	var title := HBoxContainer.new()
	var name_label := _heading(tr("journal.tab.dukazy"), 44)
	name_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	title.add_child(name_label)
	var toggle := _ink_button("List" if _as_cards else "Cards",21)
	toggle.autowrap_mode=TextServer.AUTOWRAP_OFF
	toggle.size_flags_horizontal=Control.SIZE_SHRINK_END
	toggle.pressed.connect(func():
		_as_cards = not _as_cards
		_escroll=0
		f.terminal_view.cards=_as_cards
		edited.emit()
		_redraw())
	title.add_child(toggle)
	_left.add_child(title)
	if not list.is_empty() and Career.owns_extra(_career,"tabs"): _index_tabs(title)
	if f.field_photos.size():
		var album:=_ink_button("Field photographs  (%d)"%f.field_photos.size(),18)
		album.pressed.connect(_photo_sheet.bind(f.field_photos.size()-1))
		_left.add_child(album)
	if list.is_empty():
		_left.add_child(_hand(tr("journal.empty_evidence"), 28, INK_BLUE))
		_right.add_child(_hand(tr("journal.torch"), 26, INK_SOFT))
		return
	if f.is_v3():
		var pending := _pending_checks(list)
		var assignment:String=f.field_pending() if _is_field_case() else ""
		if not assignment.is_empty() and f.has(assignment):
			var record:Dictionary=f.display_ev(assignment)
			var next_side:=_ink_button("Read both sides   /   "+str(record.title),21)
			next_side.pressed.connect(_open_check.bind(record))
			_left.add_child(next_side)
		elif not pending.is_empty():
			var next: Dictionary = pending[0]
			var check_link := _ink_button("Next check  (%d)   ·   %s" % [pending.size(), String(next.title).left(44)], 19)
			check_link.pressed.connect(_open_check.bind(next))
			_left.add_child(check_link)
		else:
			for trace: Dictionary in list:
				if trace.kind not in ["sample","print"] or _cards_left(trace.id) <= 0: continue
				var optional := _ink_button("Optional   /   Compare more cards",20)
				optional.pressed.connect(_open_check.bind(trace))
				_left.add_child(optional)
				break
	var rooms := [""]
	var categories := ["All types"]
	var states := ["All states","Cited"]
	if f.is_v3(): states.append("To analyse")
	for e: Dictionary in list:
		if _where(e) not in rooms: rooms.append(_where(e))
		if _type_of(e) not in categories: categories.append(_type_of(e))
		if _evidence_state(e) not in states: states.append(_evidence_state(e))
	if _state not in states: _state="All states"
	if _filter not in rooms: _filter=""
	_search_box()
	_set_filters(categories,states,rooms)
	var n_new := 0
	var filtered := []
	for record:Dictionary in list:
		if not _query.is_empty() and not _searchable(record).contains(_query):continue
		if _filter!="" and _where(record)!=_filter:continue
		if _category!="All types" and _type_of(record)!=_category:continue
		if _state=="Cited" and record.id not in f.draft.support:continue
		if _state=="To analyse" and _pending_checks([record]).is_empty():continue
		if _state not in ["All states","Cited","To analyse"] and _state!=_evidence_state(record) and record.id!=_sel:continue
		filtered.append(record)
		if f.unread.has(record.id):n_new+=1
	list=filtered
	if list.is_empty():
		var reset := _ink_button("No matches  ·  Clear filters",20)
		reset.pressed.connect(func(): _reset_filters(); _redraw())
		_left.add_child(reset)
		return
	var grid := GridContainer.new()
	grid.columns = 2 if _as_cards else 1
	grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	if _sel != "" and not f.has(_sel):
		_sel = ""
	for e: Dictionary in list:
		grid.add_child(_evidence_card(e) if _as_cards else _record_row(e))
	var gsc := ScrollContainer.new()
	gsc.follow_focus=true
	gsc.custom_minimum_size = Vector2(0, 500)
	gsc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	gsc.add_child(grid)
	_left.add_child(gsc)
	gsc.set_deferred("scroll_vertical", _escroll)
	gsc.get_v_scroll_bar().value_changed.connect(func(v2: float) -> void: _escroll = int(v2))
	if stagger:
		_measure_phase("evidence_list")
		await get_tree().process_frame
		if profile_redraw:_stamp_usec = Time.get_ticks_usec()
		if not is_inside_tree() or GameState._quitting:return
		if visible or _dirty or _drawn_page != _page_key():return
	if _back_person != "":
		var bp := _ink_button(tr("journal.back_person") % f.person(_back_person).get("name", ""), 19)
		bp.pressed.connect(func() -> void:
			_tab = "podezreli"
			_person = _back_person
			_back_person = ""
			_redraw())
		_right.add_child(bp)
	if _sel == "" or not _opened:
		# nic se samo neoznačí jako přečtené: hráč vybere kartu
		_right.add_child(_heading(tr("journal.select"), 34))
		if n_new > 0:
			_right.add_child(_para(tr("journal.unread_hint") % n_new, 19, INK))
			for x: Dictionary in list.filter(func(x2: Dictionary) -> bool: return f.unread.has(x2["id"])).slice(0, 8):
				var nb := _ink_button("● %s – %s" % [x["title"], x.get("spot_label", Brief.Terms.room(f.c, x["room"]))], 17)
				nb.alignment = HORIZONTAL_ALIGNMENT_LEFT
				nb.pressed.connect(func() -> void:
					_sel = x["id"]
					_opened = true
					_flip = false
					_redraw())
				_right.add_child(nb)
		else:
			_right.add_child(_para(tr("journal.select_left"), 19, INK_SOFT))
		return
	# pravá stránka – list dokumentu (otevřený hráčem → přečteno)
	var e: Dictionary = f.display_ev(_sel)
	if not _return_record.is_empty():
		var back:=_ink_button("‹  Return to report" if _return_record.mode=="terminal" else "‹  Return to previous view",23)
		back.pressed.connect(_go_back)
		_right.add_child(back)
	var head := HBoxContainer.new()
	var ic := TextureRect.new()
	ic.texture = _t("icon_%s.png" % _icon_kind(e["kind"]))
	ic.custom_minimum_size = Vector2(54, 54)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	head.add_child(ic)
	var hc := VBoxContainer.new()
	hc.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	hc.add_child(_heading(String(e["title"]).to_upper(), 30))
	hc.add_child(_para(tr("journal.origin").format({"room": _where(e), "source": f.display_origin(e)}), 23, INK_BLUE))
	head.add_child(hc)
	_right.add_child(head)
	var bar := HFlowContainer.new()
	var cite := _ink_button("Sources by answer" if e.id in f.draft.support else tr("Use in report"),20)
	cite.pressed.connect(func():
		f.terminal_view.claim_for="" if f.terminal_view.get("claim_for","")==e.id else e.id
		_redraw())
	bar.add_child(cite)
	var timeline := _ink_button("Timeline",17)
	timeline.pressed.connect(func(): _timeline_source=e.id; _tab="osa"; _redraw())
	bar.add_child(timeline)
	if f.display_evidence().size() > 1:
		var connect_record := _ink_button("Compare", 17)
		connect_record.pressed.connect(func():
			_save_record_view()
			_link_a = e.id
			_faces[e.id]=_flip
			if _link_b == e.id: _link_b = ""
			_navigate("souvislosti"))
		bar.add_child(connect_record)
	_right.add_child(bar)
	if f.terminal_view.get("claim_for","")==e.id:_claim_picker(_right,[e.id])
	if e.has("trace_model") and f.has(e.id) and not _flip:
		# From the same mesh the player sampled. The printed scale is part of
		# the photograph so it cannot drift when font size or aspect changes.
		var specimen:=TextureRect.new()
		specimen.name="TransferDetail"
		specimen.texture=load("res://assets/unit16/trace19_sheet%d.png"%int(e.trace_model))
		specimen.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		specimen.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		specimen.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		specimen.custom_minimum_size=Vector2(0,218)
		specimen.mouse_filter=Control.MOUSE_FILTER_IGNORE
		_right.add_child(specimen)
	var hb := HFlowContainer.new()
	hb.add_theme_constant_override("separation", 12)
	var flip := _ink_button(tr("journal.hand") if not _flip else tr("journal.front"), 22)
	flip.set_meta("flip_record",e.id)
	flip.pressed.connect(func() -> void:
		_flip = not _flip
		if _flip: _turned[_sel] = true
		_faces[_sel]=_flip
		remember()
		edited.emit()
		GameState.play_2d("paper", -10.0)
		_redraw())
	hb.add_child(flip)
	if e.has("recording"):
		var pl := _ink_button(tr("journal.player"), 22)
		pl.pressed.connect(func() -> void: player_requested.emit(e["id"]))
		hb.add_child(pl)
	elif e["kind"] == "tape":
		var play := _ink_button(tr("journal.play_excerpt"), 22)
		play.pressed.connect(func() -> void: GameState.play_2d("tape_start", -8.0))
		hb.add_child(play)
	_read_actions(_right,e.id,false,hb)
	_right.add_child(_sheet(e["back"] if _flip else e["front"], _flip,_reading_size))
	if e.get("watch_packet",false):
		if _flip:_watch_card(e.id)
		else:_right.add_child(_hand("Turn over to check the witness against the duty note.",19,INK_BLUE))
	_excerpt_list(_right,e)
	var memo := str(f.notes.get(e.id,""))
	if not memo.is_empty():_right.add_child(_hand("My hypothesis   /   "+memo,24,INK_BLUE))
	if e.get("source_edition",0)==2 and e.kind in ["print","sample"]:
		var needed: String=e.facts[0].ref
		var prompt: String="Find "+("the attendance list" if needed=="soupis" else "the examiner’s report")+" to unlock reference cards."
		if f.has(needed):prompt="Sample collected   ·   Laboratory comparison available"
		for comparison in f.lab_results:
			if comparison.trace==e.id and comparison.result=="shoda":
				prompt=f.display_comparison(comparison)+" Compare the time against an independent record."
				break
		_right.add_child(_para(prompt,18,INK_BLUE))
	if f.is_new():
		_evidence_new_extra(e)
	if e["kind"] == "sample" and not f.is_new():
		var res := "Vzorek zatím nebyl porovnán. Odnes ho k laboratornímu terminálu."
		if f.analysed.has(_sel):
			var who: String = f.analysed[_sel]
			res = tr("s.ui.sample_owner") % (f.c["victim"]["name"] if who == "victim" else f.person(who)["name"])
		_right.add_child(_hand(res, 24, RED))


func _icon_kind(k: String) -> String:
	return {"doc": "doc", "photo": "photo", "tape": "tape", "sample": "sample", "seat": "seat", "overlay": "overlay", "print": "sample"}.get(k, "doc")


func _index_tabs(title:Control) -> void:
	var tabs: Array = f.inquiry.get_or_add("journal_tabs",[])
	var launcher:=_ink_button("Index",21)
	launcher.autowrap_mode=TextServer.AUTOWRAP_OFF
	launcher.size_flags_horizontal=Control.SIZE_SHRINK_END
	launcher.pressed.connect(func():
		_tabs_open=not _tabs_open
		_redraw())
	title.add_child(launcher)
	if not _tabs_open: return
	var create:=HBoxContainer.new()
	var label:=LineEdit.new()
	label.placeholder_text="Name this view"
	label.max_length=28
	label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	create.add_child(label)
	var add:=_ink_button("Save index tab",21)
	add.size_flags_horizontal=Control.SIZE_SHRINK_END
	add.autowrap_mode=TextServer.AUTOWRAP_OFF
	add.pressed.connect(func():
		var tab_name:=label.text.strip_edges()
		if tab_name.is_empty():
			label.grab_focus()
			return
		tabs.append({"name":tab_name,"filter":_filter,"category":_category,"state":_state,"query":_query,
			"id":_sel if _opened else "","reverse":_flip,"cards":_as_cards})
		edited.emit()
		_redraw())
	create.add_child(add)
	_left.add_child(create)
	for i in tabs.size():
		var slot:Dictionary=tabs[i]
		var row:=HBoxContainer.new()
		var apply:=_ink_button(slot.name,21)
		apply.pressed.connect(func():
			_filter=slot.filter
			_category=slot.category
			_state=slot.state
			_query=slot.query
			_sel=slot.id if f.has(slot.id) else ""
			_opened=not _sel.is_empty()
			_flip=slot.reverse
			_as_cards=slot.cards
			_tabs_open=false
			_escroll=0
			_redraw()
			remember())
		row.add_child(apply)
		var erase:=_ink_button("Remove",21)
		erase.size_flags_horizontal=Control.SIZE_SHRINK_END
		erase.pressed.connect(func():
			tabs.remove_at(i)
			edited.emit()
			_redraw())
		row.add_child(erase)
		_left.add_child(row)


func _watch_card(id:String)->void:
	var senses:=preload("res://scripts/cases/night_senses.gd")
	if not f.has("entry"):
		_right.add_child(_para(f.c.leads.entry,18,INK_BLUE))
		return
	if not f.inquiry.get("backs",{}).has("entry") or f.unread.has("entry"):
		var go:=_ink_button("Open duty note   /   Read both sides",18)
		go.pressed.connect(_select_record.bind("entry"))
		_right.add_child(go)
		return
	var note:=senses.words(f.c,f.c.night.history)
	_right.add_child(_hand("What could "+note.person+" confirm?",22,RED))
	_right.add_child(_para(note.slip.strip_edges(),18,INK))
	var guide:=_ink_button("Inspect the station test",17)
	_right.add_child(guide)
	var limits:=_para(senses.CHECKS,18,INK_BLUE)
	limits.hide()
	guide.toggle_mode=true
	guide.toggled.connect(limits.set_visible)
	_right.add_child(limits)
	for channel:String in ["see","hear"]:
		var group:=ButtonGroup.new()
		var bar:=HFlowContainer.new()
		var labels:Array=senses.SIGHT if channel=="see" else senses.SOUND
		_right.add_child(_para("Sight" if channel=="see" else "Hearing",17,INK_SOFT))
		for i in labels.size():
			var btn:=_ink_button(labels[i],17)
			btn.toggle_mode=true
			btn.button_group=group
			btn.set_meta("watch_choice",channel+str(i))
			btn.button_pressed=f.inquiry.get("watch_note",{}).get(channel,-1)==i
			btn.disabled=not f.result.is_empty()
			btn.pressed.connect(func():
				if f.save_observation(id,channel,i):edited.emit())
			bar.add_child(btn)
		_right.add_child(bar)
	_right.add_child(_para("Optional field note. Saved with the case. Compare it with the reconstruction after filing.",16,INK_SOFT))

func _select_record(id:String) -> void:
	_sel = id
	_opened = true
	_flip = _faces.get(id,false)
	GameState.play_2d("paper", -14)
	_redraw()
	_right.get_parent().set_deferred("scroll_vertical",0)
	remember()


func _record_row(e:Dictionary) -> Button:
	var active:bool=_opened and _sel==e.id
	var button:=_ink_button("",22)
	button.set_meta("record_id",e.id)
	var body:=VBoxContainer.new()
	body.mouse_filter=Control.MOUSE_FILTER_IGNORE
	button.add_child(body)
	body.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	body.offset_left=17
	body.offset_right=-12
	body.offset_top=10
	body.offset_bottom=-10
	var heading:=_para(str(e.title),25,INK)
	heading.add_theme_font_override("font",Glass.BOLD)
	heading.mouse_filter=Control.MOUSE_FILTER_IGNORE
	body.add_child(heading)
	var details:=PackedStringArray([_where(e),_evidence_state(e)])
	var number:=str(e.get("code",""))
	if not number.is_empty() and not str(e.title).contains(number):details.insert(0,number)
	if e.id in f.draft.support:details.append("Cited")
	if not str(f.notes.get(e.id,"")).is_empty():details.append("My note")
	var meta:=_para("   ·   ".join(details),20,INK_BLUE)
	meta.mouse_filter=Control.MOUSE_FILTER_IGNORE
	body.add_child(meta)
	button.custom_minimum_size.y=95
	body.minimum_size_changed.connect(func():
		button.custom_minimum_size.y=maxf(95,body.get_combined_minimum_size().y+20))
	var style:=button.get_theme_stylebox("normal") as StyleBoxFlat
	style.border_width_left=7
	style.border_color=RED if active else (INK_BLUE if f.unread.has(e.id) else Color("#897d63"))
	if active:style.bg_color=Color("#ffe5a7")
	button.pressed.connect(_select_record.bind(e.id))
	return button


func _evidence_card(e: Dictionary) -> Control:
	var card := PanelContainer.new()
	var sb := StyleBoxTexture.new()
	sb.texture = _t("polaroid.png")
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 10
	sb.content_margin_bottom = 8
	card.add_theme_stylebox_override("panel", sb)
	card.custom_minimum_size = Vector2(196, 150)
	card.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	if e["id"] == _sel:
		card.modulate = Color(1.08, 1.04, 0.92)
		card.add_theme_stylebox_override("panel", _outline_box(sb, RED))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	card.add_child(v)
	var ic := TextureRect.new()
	ic.texture = _t("sheet_back.png") if _opened and _flip and e.id==_sel else _t("icon_%s.png" % _icon_kind(e["kind"]))
	ic.custom_minimum_size = Vector2(0, 60)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	v.add_child(ic)
	var t := _lbl(e["title"], 18, INK, _f_semi)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.custom_minimum_size.x = 170
	v.add_child(t)
	var r := _para(_where(e), 15, INK_SOFT)
	r.custom_minimum_size.x=125
	var state := _lbl(_evidence_state(e) + ("  ·  Cited" if e.id in f.draft.support else ""),15,RED,_f_semi)
	state.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	state.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	v.add_child(state)
	r.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(r)
	if f.unread.has(e["id"]):
		var st := _stamp_img("stamp_nove.png", 74)
		st.position = Vector2(126, -18)
		st.set_as_top_level(false)
		card.add_child(st)
		st.size_flags_horizontal = Control.SIZE_SHRINK_END
		st.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	card.focus_mode = Control.FOCUS_ALL
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.gui_input.connect(func(ev: InputEvent) -> void:
		if (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT) or ev.is_action_pressed("ui_accept"):
			card.accept_event()
			_select_record(e.id))
	return card


# ------------------------------------------------------------ ČASOVÁ OSA
func _excerpt_list(parent:Container,e:Dictionary)->void:
	if e.get("recording",{}).get("kind","")=="dialogue":
		var tape:=preload("res://scripts/cases/ap2_tape.gd")
		var logbook:=tape.state(f,e.id)
		for cue:Array in tape.quoted(f,e.id):
			var excerpt:=_ink_button("▶  "+tape.timecode(cue[0])+"   "+tape.role_name(cue[2]),21)
			excerpt.pressed.connect(func():
				replay_requested.emit(e.id,tape.master(e.recording.asset).cues.find(cue)))
			parent.add_child(excerpt)
			parent.add_child(_typed(cue[3],21))
			if logbook.get("notes",{}).has(cue[5]):parent.add_child(_hand(logbook.notes[cue[5]],23,INK_BLUE))

func _page_timeline() -> void:
	if f.is_new():
		_page_timeline_new()
		return
	_left.add_child(_heading(tr("journal.tab.osa"), 52))
	_left.add_child(_para(tr("s.ui.timeline"), 19, INK_SOFT))
	var rows := []
	for e: Dictionary in f.display_evidence():
		for fa: Dictionary in e["facts"]:
			match String(fa["t"]):
				"window":
					rows.append([fa["window"], e["title"], tr("s.ui.event")])
				"alibi":
					var nm: Array = (fa["persons"] as Array).map(func(pid: String) -> String: return f.person(pid)["name"])
					rows.append([fa["window"], e["title"], tr("s.ui.elsewhere") + ", ".join(nm)])
	if rows.is_empty():
		_left.add_child(_hand(tr("s.ui.no_times"), 26, INK_BLUE))
	rows.sort_custom(func(a: Array, b: Array) -> bool: return String(a[0]) < String(b[0]))
	var last := ""
	for r: Array in rows:
		if r[0] != last:
			last = r[0]
			var h := HBoxContainer.new()
			var dot := _lbl("●", 26, RED, _f_title)
			h.add_child(dot)
			h.add_child(_lbl(Brief.Terms.Legacy.text(r[0]), 30, INK, _f_title))
			_left.add_child(h)
		var row := HBoxContainer.new()
		var bar := ColorRect.new()
		bar.color = Color(0.64, 0.14, 0.11, 0.6)
		bar.custom_minimum_size = Vector2(3, 0)
		row.add_child(bar)
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_child(_lbl("  " + r[1], 21, INK, _f_semi))
		var d := _para("  " + r[2], 19, INK_SOFT)
		col.add_child(d)
		row.add_child(col)
		_left.add_child(row)
	_duty_log(7)
	_right.add_child(_rule())
	_right.add_child(_heading(tr("s.ui.notes"), 28))
	var any := false
	for id: String in f.notes:
		if String(f.notes[id]).strip_edges() == "":
			continue
		any = true
		_right.add_child(_lbl(f.display_ev(id)["title"], 19, INK_SOFT, _f_semi))
		_right.add_child(_hand(f.notes[id], 26, INK_BLUE))
	if not any:
		_right.add_child(_hand(tr("s.ui.notes_help"), 24, INK_SOFT))


# ------------------------------------------------------------ SOUVISLOSTI
func open_record_pair(a:String,b:String) -> void:
	if a==b or not f.has(a) or not f.has(b): return
	_save_record_view()
	_link_a=a
	_link_b=b
	_navigate("souvislosti")


func _page_links() -> void:
	var list: Array = f.display_evidence()
	_left.add_child(_heading(tr("s.ui.connections"), 52))
	_left.add_child(_para(tr("s.ui.connect_help"), 19, INK_SOFT))
	if f.has("service_audio"):_excerpt_list(_left,f.ev("service_audio"))
	if list.size() < 2:
		_left.add_child(_hand(tr("s.ui.two"),26,INK_BLUE))
		_left.add_child(_para(tr("links.available").format({"count":list.size()}),20,INK))
		var records:=_ink_button(tr("journal.tab.dukazy"),22)
		records.pressed.connect(func():
			_tab="dukazy"
			_redraw())
		_left.add_child(records)
		return
	if not _return_record.is_empty():
		var back:=_ink_button("‹  Back to original",22)
		back.pressed.connect(_go_back)
		_left.add_child(back)
	_left.add_child(_picker(list, _link_a, func(id: String) -> void: _link_a = id))
	if _link_a != "":
		_compare_side(_left,_link_a)
	_right.add_child(_heading("Compare with", 42))
	_right.add_child(_picker(list, _link_b, func(id: String) -> void: _link_b = id))
	if _link_b != "":
		_compare_side(_right,_link_b)
	if _link_a != "" and _link_b != "" and _link_a != _link_b:
		_claim_picker(_right,[_link_a,_link_b])
		var vb := HBoxContainer.new()
		vb.add_theme_constant_override("separation", 10)
		var relation:=""
		for pair:Dictionary in f.links:
			if pair.a in [_link_a,_link_b] and pair.b in [_link_a,_link_b]:relation=pair.verdict
		_right.add_child(_hand("My reading of these records",24,INK_BLUE))
		for v: String in ["podporuje", "odporuje", "zatím nejasné"]:
			var b := _ink_button({"podporuje":"Supports","odporuje":"Contradicts","zatím nejasné":"Uncertain"}[v], 22)
			if relation==v: Glass.key(b,true,true)
			b.pressed.connect(func() -> void:
				f.link(_link_a, _link_b, v)
				_redraw()
				GameState.play_2d("paper", -12.0))
			vb.add_child(b)
		_right.add_child(vb)
		_notebook.edit_reason(self,_right,_link_a,_link_b)
	elif _link_a!="" and _link_a==_link_b:
		_right.add_child(_para("Choose a different second record.",24,RED))
	if not f.links.is_empty():_left.add_child(_heading("My links",34))
	for i in f.links.size():
		var l: Dictionary = f.links[i]
		var row := HBoxContainer.new()
		var col := INK_BLUE if l["verdict"] == "podporuje" else (RED if l["verdict"] == "odporuje" else INK_SOFT)
		if not f.has(l.a) or not f.has(l.b):continue
		var text:="%s   /   %s   /   %s" % [f.display_ev(l.a).title,Brief.Terms.Legacy.text(l.verdict),f.display_ev(l.b).title]
		var open:=_ink_button(text,22)
		open.add_theme_color_override("font_color",col)
		open.pressed.connect(open_record_pair.bind(l.a,l.b))
		row.add_child(open)
		var key:=JSON.stringify([l.a,l.b] if l.a<l.b else [l.b,l.a])
		var reason:String=f.inquiry.get("journal_reasons",{}).get(key,"")
		var x := _ink_button("Unlink", 20)
		x.size_flags_horizontal=Control.SIZE_SHRINK_END
		x.pressed.connect(func():
			if f.inquiry.has("journal_reasons"):f.inquiry.journal_reasons.erase(key)
			f.unlink(i)
			_redraw())
		row.add_child(x)
		_left.add_child(row)
		if not reason.is_empty():_left.add_child(_hand(reason,24,INK_BLUE))


func _picker(list: Array, current: String, on_pick: Callable) -> OptionButton:
	var ob := OptionButton.new()
	ob.fit_to_longest_item=false
	ob.clip_text=true
	ob.add_item(tr("s.ui.select"))
	ob.set_item_metadata(0, "")
	var i := 1
	for e: Dictionary in list:
		ob.add_item(e["title"])
		ob.set_item_metadata(i, e["id"])
		if e["id"] == current:
			ob.select(i)
		i += 1
	ob.item_selected.connect(func(idx: int) -> void:
		on_pick.call(String(ob.get_item_metadata(idx)))
		remember()
		edited.emit()
		_redraw())
	return ob


# ------------------------------------------------------------ VÝSLECH (služební linka)
func _page_interview() -> void:
	var known: Array = f.known_persons()
	var live: bool = mode == "phone" or f.is_new()   # the field device carries the radio-telephone
	_left.add_child(_heading("Statements" if f.is_new() else tr("phone.interviews"), 52))
	if known.is_empty():
		_left.add_child(_hand(tr("phone.nobody"), 26, INK_BLUE))
		return
	if f.is_new():
		_left.add_child(_para("Select a person to call them on the field telephone and record their statement. Present a record you have found to ask a follow-up question.", 17, INK_SOFT))
	elif mode != "phone":
		_left.add_child(_para(tr("phone.transcripts"), 19, INK_SOFT))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 12)
	for p: Dictionary in known:
		var card := _polaroid(_portrait_for(p["name"], p["gender"]), p["name"], 182, [-1.,1.,-.7][int(absi(String(p["name"]).hash())%3)], true, f.marks.get(p["id"], ""), p["id"] == _person)
		card.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				_person = p["id"]
				if live:
					f.hear(p["id"])
					GameState.play_2d("phone_ring", -22.0, 1.3)
				_redraw())
		grid.add_child(card)
	_left.add_child(grid)
	if _person == "" or f.person(_person).is_empty():
		_right.add_child(_hand(tr("phone.pick"), 28, INK_SOFT))
		return
	var p: Dictionary = f.person(_person)
	_right.add_child(_lbl(tr("phone.transcript"), 20, RED, _f_title))
	_right.add_child(_heading("%s" % String(p["name"]).to_upper(), 36))
	if not f.heard.has(_person):
		_right.add_child(_hand(tr("phone.empty"), 26, INK_SOFT))
		return
	for line: String in p["statement"]:
		_right.add_child(_typed("%s:  “%s”" % [String(p["short"]).to_upper(), f.EvidenceText.statement(f.c, p, line)], 18))
	for k: String in f.asked:
		if k.begins_with(_person + "|"):
			_right.add_child(_para(tr("s.ui.offered") % f.display_ev(k.get_slice("|", 1))["title"], 18, INK_BLUE))
			_right.add_child(_typed("%s:  “%s”" % [String(p["short"]).to_upper(), tr("phone.nothing") if f.asked[k] == "K tomu nemám co dodat. Na tom papíře nic o mně není." else Brief.Terms.Legacy.text(f.asked[k])], 18))
	if live:
		_right.add_child(_rule())
		_right.add_child(_lbl(tr("phone.present"), 22, INK, _f_semi))
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 8)
		for e: Dictionary in f.display_evidence():
			var key := "%s|%s" % [_person, e["id"]]
			var b := _ink_button(("✓ " if f.asked.has(key) else "") + e["title"], 18)
			b.pressed.connect(func() -> void:
				f.ask(_person, e["id"])
				GameState.play_2d("paper", -14.0)
				edited.emit()
				_redraw())
			flow.add_child(b)
		_right.add_child(flow)


# ------------------------------------------------------------ TERMINÁL
func _draw_crt() -> void:
	_clear(_crt_tabs)
	var back := _crt_button("‹  Back to journal    [Backspace]")
	back.name = "BackToJournal"
	back.pressed.connect(_return_to_book)
	_crt_tabs.add_child(back)
	for t: Array in [["lab", tr("report.lab")], ["zaver", "Final Report"]]:
		var b:=_crt_button(t[1])
		Glass.key(b,_tab==t[0])
		b.custom_minimum_size.x=204
		b.pressed.connect(func() -> void:
			mode = "terminal"
			_tab = t[0]
			_status_text = ""
			GameState.play_2d("keypad_beep", -18.0)
			_redraw())
		_crt_tabs.add_child(b)
	var device:=Glass.label("LS-3" if GameState.text_large or _compact_view() else "LS-3    /    FIELD UNIT",20,Glass.SOFT)
	device.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	device.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	_crt_tabs.add_child(device)
	var close := _crt_button("Close  [%s]" % Brief.key_name("journal"))
	close.pressed.connect(stow)
	_crt_tabs.add_child(close)
	_clear(_crt_body)
	_crt_body.get_parent().scroll_vertical=0
	if _tab == "zaver":
		_crt_verdict()
	else:
		_crt_lab()
	if _status_text != "":
		_crt_body.add_child(_crt_text(_status_text, 22, Glass.GOLD))


func _crt_text(t: String, size: int, col: Color = CRT) -> Label:
	var l:=Glass.label(t,maxi(22,size),col,Glass.BOLD if size>=24 else Glass.TEXT)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


func _crt_button(t: String) -> Button:
	var b := Button.new()
	b.text = t
	Glass.key(b)
	b.add_theme_font_size_override("font_size", _sz(23))
	b.custom_minimum_size.y=44
	return b


func _crt_lab() -> void:
	if f.is_new():
		_crt_lab_new()
		return
	var samples: Array = f.display_evidence().filter(func(e: Dictionary) -> bool: return e["kind"] == "sample")
	_crt_body.add_child(_crt_text(tr("s.ui.lab"), 18, CRT_DIM))
	if samples.is_empty():
		_crt_body.add_child(_crt_text(tr("s.ui.empty_lab"), 26))
		return
	if _sample == "" or not f.has(_sample):
		_sample = samples[0]["id"]
	var a: Array = f.sample_profile(_sample)
	var big := _crt_text(tr("s.ui.sample") % [f.display_ev(_sample).get("code", "A"), a[0], a[1], a[2], Brief.Terms.room(f.c, f.display_ev(_sample)["room"]).to_upper()], 34)
	_crt_body.add_child(big)
	var cards := [["victim", f.c["victim"]["name"] + tr("journal.victim_suffix")]]
	for p: Dictionary in f.known_persons():
		cards.append([p["id"], p["name"]])
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 30)
	grid.add_theme_constant_override("v_separation", 8)
	for card: Array in cards:
		var pr: Array = f.profile(card[0])
		grid.add_child(_crt_text(String(card[1]).to_upper(), 22))
		var prof := _crt_text("[ %s | %s | %s ]" % pr, 26)
		prof.custom_minimum_size.x = 260
		grid.add_child(prof)
		var b := _crt_button(tr("journal.compare"))
		b.pressed.connect(func() -> void:
			var r: Dictionary = f.lab_compare(_sample, card[0])
			GameState.play_2d("keypad_ok" if r["ok"] else "keypad_err", -12.0)
			_status_text = Brief.Terms.Legacy.text(r["text"]))
		grid.add_child(b)
	_crt_body.add_child(grid)
	for t: String in f.lab_log.slice(maxi(0, f.lab_log.size() - 3)):
		_crt_body.add_child(_crt_text("· " + Brief.Terms.Legacy.text(t), 17, CRT_DIM))


var _report_step := 0
var _report_question := ""
var _report_focus := ""
var _report_offsets := Vector2i.ZERO

func _crt_verdict() -> void:
	var known: Array = f.known_persons()
	var opts := {
		"who": known.map(func(p: Dictionary) -> Array: return [p["id"], p["name"]]),
		"place": (f.c["places"] as Array).map(func(r: String) -> Array: return [r, Brief.Terms.room(f.c, r)]),
		"window": (f.c["windows"] as Array).map(func(w: String) -> Array: return [w, w.replace(" až ", "–").replace(".", ":")]),
		"dispute": (f.c.get("disputes", []) as Array).map(func(d: Dictionary) -> Array: return [d.id, Brief.Terms.Legacy.text(d.text)]),
		"item": (f.c.get("items_list", []) as Array).map(func(d: Dictionary) -> Array: return [d.id, preload("res://scripts/cases/result_text.gd").answer(f.c,"item",d.id) if f.is_new() else d.text]),
		"sync": (f.c.get("sync_options", []) as Array).map(func(d: Dictionary) -> Array: return [d["id"], f.EvidenceText.sync_option(f.c, d.id) if f.c.has("sync_info") else d.text]),
	}
	opts["record"]=f.c.get("record_options",[]).map(func(a):return [a.id,a.text])
	var labels := {"record":f.c.get("record_prompt",""),"who": tr("report.perp"), "place": tr("report.place"), "window": tr("report.window"), "dispute": tr("report.dispute"), "item": tr("report.item"), "sync": tr("report.sync")}
	var order: Array = ["who", "place", "window", "dispute"]
	if f.is_new():
		labels["who"] = tr("report.who")
		order = ["who"] + (f.dims() as Array).filter(func(k: String) -> bool: return k != "who")
	var report := preload("res://scripts/cases/report_desk.gd").new()
	_crt_body.add_child(report)
	report.build(f,_report_step,_report_question,opts,labels,order,_report_focus,_report_offsets)
	_report_question = report.question
	_report_focus = ""
	report.inspect.connect(func(id:String):
		_report_offsets=Vector2i(report.scrolls[0].scroll_vertical,report.scrolls[1].scroll_vertical)
		_report_focus="read/"+id if _report_step==1 else ""
		_read_source(id))
	report.annotated.connect(func(): _notebook.queue_change(); edited.emit())
	report.navigate.connect(_report_navigate.bind(report))

func _report_navigate(step: int, question: String, target: String, report: Control) -> void:
	if step == _report_step:
		_report_offsets = Vector2i(report.scrolls[0].scroll_vertical, report.scrolls[1].scroll_vertical if question == _report_question else 0)
	else:
		_report_offsets = Vector2i.ZERO
	_report_question = question
	_report_step = step
	_report_focus = target
	f.terminal_view.report_step = step
	f.terminal_view.report_question = question
	edited.emit()
	_redraw()

# ------------------------------------------------------------ nové spisy: podezřelí
const MARK_TXT := {"": "○ open", "check": "? checking", "out": "✕ ruled out", "sus": "? checking"}


func _shifts_known() -> bool:
	for id: String in f.found:
		for fa: Dictionary in f.ev(id).get("facts", []):
			if fa["t"] == "roster":
				return true
	return false


func _mark_of(pid: String) -> String:
	var m: String = f.marks.get(pid, "")
	return "check" if m == "sus" else m


func _page_suspects_new() -> void:
	var persons: Array = f.c["persons"]
	var roster_known := _shifts_known()
	var cnt := {"all": persons.size(), "open": 0, "check": 0, "out": 0}
	for p: Dictionary in persons:
		var m := _mark_of(p["id"])
		cnt["open" if m == "" else m] += 1
	_left.add_child(_heading(tr("journal.people_count") % persons.size(), 46))
	var chips := HFlowContainer.new()
	chips.add_theme_constant_override("h_separation", 6)
	for fl: Array in [["all", tr("journal.all")], ["open", tr("journal.open_filter")], ["check", tr("journal.investigating")], ["out", tr("journal.out_filter")]]:
		var b := _ink_button("%s %d" % [fl[1], cnt[fl[0]]], 17)
		b.toggle_mode = true
		b.button_pressed = _sfilter == fl[0]
		b.pressed.connect(func() -> void:
			_sfilter = fl[0]
			_redraw())
		b.autowrap_mode=TextServer.AUTOWRAP_OFF
		b.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
		chips.add_child(b)
	var gb := _ink_button(tr("journal.group_by") % (tr("journal.shift") if _sgroup == "smena" else tr("journal.department")), 17)
	gb.pressed.connect(func() -> void:
		if _shifts_known():
			_sgroup = "odd" if _sgroup == "smena" else "smena"
		_redraw())
	chips.add_child(gb)
	_left.add_child(chips)
	if not roster_known:
		_left.add_child(_para(tr("journal.shifts"), 16, INK_SOFT))
	if cnt["out"] == persons.size():
		var back := _ink_button(tr("journal.clear_all"), 19)
		back.pressed.connect(func() -> void:
			for p: Dictionary in persons:
				f.set_mark(p["id"], "")
			_redraw())
		_left.add_child(back)
	if _people_scroll == null:
		_people_scroll = ScrollContainer.new()
		_people_scroll.custom_minimum_size = Vector2(0, 560)
		_people_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		_people_rows = VBoxContainer.new()
		_people_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_people_scroll.add_child(_people_rows)
		_people_scroll.get_v_scroll_bar().value_changed.connect(func(value: float) -> void:
			if _people_scroll.is_visible_in_tree(): _sscroll = int(value))
		_left.add_child(_people_scroll)
	_left.move_child(_people_scroll, -1)
	var groups := {}
	var dept_known: bool = f.has("soupis")   # oddělení uvádí až soupis na vrátnici
	if not dept_known:
		_left.add_child(_para(tr("journal.roles"), 16, INK_SOFT))
	for p: Dictionary in persons:
		var m := _mark_of(p["id"])
		if _sfilter != "all" and _sfilter != ("open" if m == "" else m):
			continue
		var g: String = (p["group"] if _sgroup == "smena" and roster_known else (p["dept"] if dept_known else tr("journal.people_intro")))
		if not groups.has(g): groups[g] = []
		groups[g].append(p)
	var keys := groups.keys()
	keys.sort()
	if _person == "" or f.person(_person).is_empty():
		_person = persons[0]["id"]
	_measure_phase("group_and_filters")
	var order := 0
	var present := {}
	for g: String in keys:
		var section_key := "section/" + g
		var heading: Label = _people_controls.get(section_key)
		if heading == null:
			heading = _lbl("", 17, RED, _f_title)
			_people_rows.add_child(heading)
			_people_controls[section_key] = heading
		heading.text = Brief.Terms.section(g).to_upper()
		heading.add_theme_font_size_override("font_size", _sz(17))
		heading.show()
		if heading.get_index() != order: _people_rows.move_child(heading, order)
		order += 1
		present[section_key] = true
		for p: Dictionary in groups[g]:
			var pid: String = p.id
			var b: Button = _people_controls.get(pid)
			if b == null:
				b = Button.new()
				b.alignment = HORIZONTAL_ALIGNMENT_LEFT
				b.add_theme_font_override("font", _f_body)
				b.add_theme_color_override("font_hover_color", RED)
				b.pressed.connect(func() -> void:
					_person = pid
					GameState.play_2d("paper", -16.0)
					_redraw())
				_people_rows.add_child(b)
				_people_controls[pid] = b
			var m := _mark_of(pid)
			var pins: int = f.pins.get(pid, []).size()
			b.flat = pid != _person
			b.text = "%s  %s%s%s" % [MARK_TXT[m].left(1), p.name, (" — %s, %s" % [Brief.Terms.staff(p,"role"), Brief.Terms.staff(p,"duty")]) if dept_known else "", ("   📌%d" % pins) if pins > 0 else ""]
			if b.get_theme_font_size("font_size") != _sz(19):
				b.add_theme_font_size_override("font_size", _sz(19))
			var colour := Color("#fff9e8") if pid==_person else (INK_SOFT if m=="out" else INK)
			var selected := pid==_person
			b.flat=not selected
			if selected:
				var fill:=StyleBoxFlat.new()
				fill.bg_color=Color("#453b32")
				fill.set_content_margin_all(4)
				for state in ["normal","hover","pressed"]:
					b.add_theme_stylebox_override(state,fill)
			else:
				for state in ["normal","hover","pressed"]:
					b.remove_theme_stylebox_override(state)
			b.add_theme_color_override("font_hover_color",Color.WHITE if selected else RED)
			if b.get_theme_color("font_color") != colour:
				b.add_theme_color_override("font_color", colour)
			b.show()
			if b.get_index() != order: _people_rows.move_child(b, order)
			order += 1
			present[pid] = true
	for key: String in _people_controls:
		if not present.has(key): _people_controls[key].hide()
	_people_scroll.show()
	_people_scroll.set_deferred("scroll_vertical", _sscroll)
	_measure_phase("person_buttons")
	if _cmp != "" and _cmp != _person:
		_compare_page(_person, _cmp)
	else:
		_person_page(_person)


func _person_page(pid: String) -> void:
	var p: Dictionary = f.person(pid)
	_right.add_child(_heading(String(p["name"]).to_upper(), 38))
	_right.add_child(_lbl(("%s · %s" % [Brief.Terms.staff(p, "role"), Brief.Terms.staff(p, "duty")]) if f.has("soupis") else tr("journal.role_unknown"), 21, INK_SOFT, _f_italic))
	if _shifts_known():
		_right.add_child(_lbl(tr("journal.rostered").format({"shift": Brief.Terms.section(p.group)}), 19, INK_SOFT, _f_italic))
	if f.is_new():
		var reasons:Array=f.read_record_reason(pid)
		if reasons.is_empty():
			_right.add_child(_para(tr("The records you have read still allow this person."),17,INK_SOFT))
		else:
			_right.add_child(_heading(tr("Ruled out by these records"),20))
			for id: String in reasons:
				var entry:=_ink_button(f.display_ev(id).title,17)
				entry.pressed.connect(func():
					_back_person=pid
					_tab="dukazy"
					_sel=id
					_opened=true
					_filter=""
					_redraw())
				_right.add_child(entry)
	var marks := HBoxContainer.new()
	marks.add_theme_constant_override("separation", 8)
	for mk: Array in [["", tr("journal.clear")], ["check", tr("journal.investigating")], ["out", tr("journal.out")]]:
		var b := _ink_button(mk[1], 19)
		b.toggle_mode = true
		b.button_pressed = _mark_of(pid) == mk[0]
		b.pressed.connect(func() -> void:
			f.set_mark(pid, mk[0])
			GameState.play_2d("keypad_beep", -20.0, 0.6)
			_redraw())
		marks.add_child(b)
	_right.add_child(marks)
	_right.add_child(_rule())
	_right.add_child(_heading(tr("journal.testimony"), 22))
	if f.heard.has(pid):
		for line: String in p["statement"]:
			_right.add_child(_typed(tr("claim.unverified").format({"statement": f.EvidenceText.statement(f.c, p, line)}), 17))
	else:
		_right.add_child(_hand(tr("journal.unheard"), 22, INK_BLUE))
	_right.add_child(_heading(tr("journal.pins"), 22))
	_right.add_child(_para(tr("journal.pin_help"), 15, INK_SOFT))
	for x: Dictionary in f.pins.get(pid, []):
		var row := HBoxContainer.new()
		var t := _para("📌 %s – %s" % [f.display_ev(x["ev"]).get("title", x["ev"]), x["reason"] if String(x["reason"]) != "" else tr("journal.no_reason")], 18, INK)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(t)
		var op := _ink_button(tr("journal.original"), 16)
		op.pressed.connect(func() -> void:
			_sscroll = _sscroll
			_back_person = pid
			_tab = "dukazy"
			_sel = x["ev"]
			_opened = true
			_filter = ""
			_pair = []
			_redraw())
		row.add_child(op)
		var un := _ink_button(tr("journal.unpin"), 16)
		un.pressed.connect(func() -> void:
			f.unpin(pid, x["ev"])
			_redraw())
		row.add_child(un)
		_right.add_child(row)
	var found: Array = f.display_evidence()
	if not found.is_empty():
		var pick := OptionButton.new()
		pick.fit_to_longest_item=false
		pick.clip_text=true
		for e: Dictionary in found:
			pick.add_item(String(e["title"]))
			pick.set_item_metadata(pick.item_count - 1, e["id"])
		_right.add_child(pick)
		var reason := LineEdit.new()
		reason.placeholder_text = tr("journal.pin_reason")
		reason.text=f.pin_drafts.get(pid,"")
		reason.text_changed.connect(func(value:String):
			f.pin_drafts[pid]=value
			edited.emit())
		reason.add_theme_font_size_override("font_size", _sz(18))
		_right.add_child(reason)
		var pb := _ink_button(tr("journal.pin"), 18)
		pb.pressed.connect(func() -> void:
			f.pin(pid, String(pick.get_item_metadata(pick.selected)), reason.text.strip_edges())
			f.pin_drafts.erase(pid)
			_redraw())
		_right.add_child(pb)
	var cmp := OptionButton.new()
	cmp.fit_to_longest_item=false
	cmp.clip_text=true
	cmp.add_item(tr("journal.compare_people"))
	cmp.set_item_metadata(0, "")
	for q: Dictionary in f.c["persons"]:
		if q["id"] != pid:
			cmp.add_item(String(q["name"]))
			cmp.set_item_metadata(cmp.item_count - 1, q["id"])
	cmp.item_selected.connect(func(ix: int) -> void:
		_cmp = String(cmp.get_item_metadata(ix))
		_redraw())
	_right.add_child(cmp)


func _compare_page(a: String, b: String) -> void:
	_right.add_child(_heading(tr("journal.compare_heading"), 30))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	for pid: String in [a, b]:
		var p: Dictionary = f.person(pid)
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_child(_lbl(String(p["name"]), 24, INK, _f_title))
		col.add_child(_para("%s · %s" % [Brief.Terms.staff(p, "role"), Brief.Terms.staff(p, "duty")], 17, INK_SOFT))
		col.add_child(_para(tr("s.ui.mark." + _mark_of(pid)), 17, INK))
		if _shifts_known():
			col.add_child(_para(String(p["group"]), 16, INK_SOFT))
		if f.heard.has(pid):
			col.add_child(_para(tr("claim.says").format({"statement": f.EvidenceText.statement(f.c, p, p.statement[0])}), 16, INK_BLUE))
		for x: Dictionary in f.pins.get(pid, []):
			col.add_child(_para("📌 %s – %s" % [f.display_ev(x["ev"]).get("title", ""), x["reason"]], 16, INK))
		row.add_child(col)
	_right.add_child(row)
	var close := _ink_button(tr("s.ui.close_compare"), 19)
	close.pressed.connect(func() -> void:
		_cmp = ""
		_redraw())
	_right.add_child(close)


# ------------------------------------------------------------ nové spisy: důkazy, laboratoř, osa
## A dated source can name an item that has since moved to another room.
## The optional slip repeats the noun in the source, without exposing its
## identifying mark, the suspect, or a point on the map.
func _location_slip(source: Dictionary) -> PackedStringArray:
	var rooms := PackedStringArray()
	if _is_field_case() or not GameState.field_hints or not f.is_v3() or int(f.c.get("diff", -1)) != 0:
		return rooms
	if not f.has(source.id) or source.id in f.unread:
		return rooms
	var map_index := int(f.c.get("map", -1))
	for fact: Dictionary in source.get("facts", []):
		if fact.get("t") != "sig_link": continue
		for id: String in fact.get("traces", []):
			var record: Dictionary = f.ev(id)
			var labels: Array = preload("res://scripts/cases/nc_data_v3.gd").TRACES.get(record.get("trait", ""), [])
			if map_index < 0 or map_index >= labels.size() or not record.has("room"): continue
			var label: String = labels[map_index][1]
			rooms.append("%s   ·   %s" % [label.capitalize(), _where(record)])
	return rooms


func _evidence_new_extra(e: Dictionary) -> void:
	var rooms := _location_slip(e)
	if not rooms.is_empty():
		var tab := _ink_button("Check current filing locations", 17)
		var slip := _para("\n".join(rooms), 20, INK_BLUE)
		slip.hide()
		tab.toggle_mode = true
		tab.toggled.connect(slip.set_visible)
		_right.add_child(tab)
		_right.add_child(slip)
	if f.is_v3() and e.get("trait", "") != "":
		_trait_panel(e)
	var fi: Dictionary = f.found_info.get(e["id"], {})
	var when := ""
	if fi.has("t"):
		when = tr("journal.time_found") % (int(float(fi["t"]) / 60.0) + 1)
	if e.has("spot_label"):
		_right.add_child(_para(tr("journal.found_at") + String(e["spot_label"]) + when, 17, INK_SOFT))
	if e["kind"] in ["sample", "print"]:
		var st := tr("journal.raw_trace")
		if f.processed.has(e["id"]):
			st = tr("journal.processed_trace") % " · ".join(f.EvidenceText.marks_text(e.get("marks", [])))
		var res: Array = f.comparison_rows(e.id,f.references(f.trace_kind(e.id))).values()
		if not res.is_empty():
			st += tr("journal.compared_trace") % res.size()
		if e.id in f.draft.support: st += " · Cited in report"
		_right.add_child(_hand(st, 20, RED))
		var open_lab := _ink_button(tr("Open Laboratory"), 19)
		open_lab.pressed.connect(func() -> void:
			_trace = e.id
			_navigate("lab"))
		_right.add_child(open_lab)
		if not res.is_empty():
			var rows := VBoxContainer.new()
			for r: Dictionary in res:
				var who: String = f.c["victim"]["name"] + tr("journal.victim_suffix") if r["pid"] == "victim" else String(f.person(r["pid"]).get("name", r["pid"]))
				var row := HBoxContainer.new()
				row.add_theme_constant_override("separation", 8)
				var lab := _para("%s  %s" % [{"shoda": tr("lab.match"), "rozpor": tr("lab.no_match"), "nedostatek": tr("lab.inconclusive")}.get(r["result"], r["result"]), who], 16, INK_BLUE if r["result"] == "shoda" else INK)
				lab.custom_minimum_size.x = 260
				row.add_child(lab)
				var ref_doc := _ref_doc(r["pid"],f.trace_kind(e.id))
				if ref_doc != "":
					var kb := _ink_button(tr("journal.ref_card"), 15)
					kb.pressed.connect(func() -> void:
						_pair = [e["id"], ref_doc]
						_redraw())
					row.add_child(kb)
				var note := LineEdit.new()
				note.placeholder_text = tr("journal.result_note")
				note.text = String(r.get("note", ""))
				note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				note.add_theme_font_size_override("font_size", _sz(15))
				note.text_changed.connect(func(t: String) -> void:
					r["note"] = t
					edited.emit())
				row.add_child(note)
				rows.add_child(row)
			var rsc := ScrollContainer.new()
			rsc.custom_minimum_size = Vector2(0, mini(325, 128 * res.size() + 4))
			rsc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
			rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			rsc.add_child(rows)
			_right.add_child(rsc)
		_right.add_child(_para(tr("journal.weight"), 15, INK_SOFT))
	if _pair.size() == 2 and _pair[0] == e["id"]:
		var other: Dictionary = f.display_ev(_pair[1])
		_right.add_child(_lbl(tr("journal.alongside") + String(other.get("title", "")), 20, INK, _f_semi))
		_right.add_child(_sheet(other.get("front", ""), false, 15))


## Podklad s referenční kartou dané osoby (krev / otisk), pokud ho hráč má.
func _ref_doc(pid: String, kind: String) -> String:
	for id: String in f.found:
		for fa: Dictionary in f.ev(id).get("facts", []):
			if fa["t"] == "profiles" and fa["kind"] == kind and (fa["map"] as Dictionary).has(pid):
				return id
	return ""


var _lab_scroll:=0
var _review_pid:=""
func _crt_lab_new() -> void:
	var traces: Array = []
	for id: String in f.found:
		if f.ev(id).get("kind","") in ["sample","print"]: traces.append(f.display_ev(id))
	if traces.is_empty():
		var intro:=Glass.box(_crt_body,Glass.panel(Glass.DECK,Glass.LINE,32,28),16)
		intro.add_child(Glass.label("LABORATORY    /    SAMPLE TRAY",22,Glass.SEA))
		intro.add_child(Glass.label("No samples in the tray",42,Glass.WHITE))
		Glass.note(intro,"Aim at a trace and press %s to collect it. Choose the matching tool first." % Brief.key_name("interact"),25)
		var paths:=Glass.line(intro,16)
		for entry:Array in [["tool_sample","Blood swab","Collect a stain and look for the examiner’s report."],["tool_print","Fingerprint brush","Lift a print and look for staff reference cards."]]:
			var station:=Glass.box(paths,Glass.panel(Glass.BG,Glass.LINE,18,18))
			Glass.note(station,Brief.key_name(entry[0])+"    /    "+entry[1],28,Glass.GOLD,Glass.BOLD)
			Glass.note(station,entry[2],24,Glass.WHITE)
		Glass.note(intro,"For cord and fibres, use the Field Guide. Some cases need no lab work.",23)
		var routes:=Glass.line(intro,18)
		for route: Array in [["dukazy", "Review evidence"], ["help", "Open field guide"]]:
			var go := _crt_button(route[1])
			go.pressed.connect(_return_to_book.bind(route[0]))
			routes.add_child(go)
		return
	if not traces.any(func(record:Dictionary)->bool:return record.id==_trace):
		_trace=traces[0].id
		_review_pid=""
		_lab_scroll=0
	var tabs:=HFlowContainer.new()
	tabs.add_theme_constant_override("h_separation",12)
	_crt_body.add_child(tabs)
	var tray_label:=Glass.label("SAMPLES",21,Glass.SOFT)
	tray_label.custom_minimum_size=Vector2(133,44)
	tabs.add_child(tray_label)
	for entry:Dictionary in traces:
		var b:=_crt_button("%s   /   %s" % [entry.get("code","?"),"Print" if f.trace_kind(entry.id)=="otisk" else "Blood"])
		Glass.key(b,entry.id==_trace,true)
		b.pressed.connect(func():
			_trace=entry.id
			_review_pid=""
			_lab_scroll=0
			_redraw())
		tabs.add_child(b)
	var make_note:=_crt_button("Edit note" if not str(f.notes.get(_trace,"")).is_empty() else "Add note")
	make_note.pressed.connect(_notebook.open_for.bind(self,_trace,false))
	tabs.add_child(make_note)
	var e:Dictionary=f.display_ev(_trace)
	var kind:String=f.trace_kind(_trace)
	var is_print:=kind=="otisk"
	var marks:Array=e.get("marks",[])
	var prepared:bool=f.processed.has(_trace)
	var refs:Dictionary=f.references(kind)
	var done:Dictionary=f.comparison_rows(_trace,refs)
	var latest:Dictionary={} if done.is_empty() else done.values().back()
	if done.has(_review_pid):latest=done[_review_pid]
	var selected:String=latest.get("pid","")
	var body:=Glass.line(_crt_body,16)
	body.custom_minimum_size.y=617
	var scan:=ScrollContainer.new()
	scan.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scan.follow_focus=true
	scan.custom_minimum_size.x=442
	body.add_child(scan)
	var side:=Glass.box(scan,Glass.panel(Glass.DECK,Glass.LINE,18,15),10)
	var headline:=Glass.line(side)
	var emblem:=Glass.Seal.new()
	emblem.print_mode=is_print
	emblem.custom_minimum_size=Vector2(62,68)
	headline.add_child(emblem)
	var info:=VBoxContainer.new()
	info.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	headline.add_child(info)
	info.add_child(Glass.label("TRACE   /   "+str(e.get("code","")),20,Glass.GOLD))
	info.add_child(Glass.label("Fingerprint" if is_print else "Blood stain",33))
	Glass.note(side,e.get("spot_label",Brief.Terms.room(f.c,e.room)),22,Glass.SOFT,Glass.BOLD)
	if not prepared:
		Glass.note(side,"Prepare this sample to reveal its readable markers.",25,Glass.WHITE)
		var pb:=_crt_button(tr("journal.process"))
		Glass.key(pb,true,true)
		pb.pressed.connect(func():
			f.processed[_trace]=true
			f.changed.emit()
			GameState.play_2d("keypad_beep",-14.0)
			_redraw())
		side.add_child(pb)
	else:
		var shown:=f.EvidenceText.marks_text(marks) as PackedStringArray
		var other:Array=refs.get(selected,[])
		var plate:=Glass.box(side,Glass.panel(Glass.BG,Glass.LINE,12,10),6)
		for k in 3:
			var field:=Glass.line(plate,5)
			var title:=Glass.label((["Pattern","Ridges","Feature"] if is_print else ["Group","Index","Factor"])[k],21,Glass.SOFT)
			title.custom_minimum_size.x=99
			field.add_child(title)
			var readable:=k<marks.size() and k<shown.size()
			var color:=Glass.WHITE if readable else Glass.GOLD
			if readable and k<other.size():
				color=Glass.SEA if marks[k]==other[k] else Glass.CORAL
			Glass.note(field,shown[k] if readable else "Unreadable",23,color,Glass.BOLD)
		if selected.is_empty():
			Glass.note(side,"Compare one card at a time. A difference rules out the source of this trace only.",23)
		else:
			var who_name:String=f.c.victim.name if selected=="victim" else f.person(selected).get("name",selected)
			var same:bool=latest.result=="shoda"
			var banner:=Glass.box(side,Glass.panel(Color("#193736") if same else Glass.BG,Glass.SEA if same else Glass.LINE,12,8),5)
			Glass.note(banner,who_name,25,Glass.WHITE,Glass.BOLD)
			var flags:=PackedStringArray()
			for k in 3:
				flags.append("%d %s"%[k+1,"?" if k>=marks.size() or k>=other.size() else ("Match" if marks[k]==other[k] else "Differs")])
			Glass.note(banner,"    ".join(flags),20,Glass.SEA if same else Glass.CORAL,Glass.BOLD)
			var compatible:=PackedStringArray()
			for pid:String in done:
				if done[pid].result=="shoda":
					compatible.append(f.c.victim.name if pid=="victim" else str(f.person(pid).get("name",pid)))
			var caution:="One difference rules out this card as the source. It cannot close the case."
			if latest.result=="nedostatek":caution="Too few readable features. This card remains possible."
			if same:
				caution="This print shows contact. It cannot date it." if is_print else "A compatible blood profile alone cannot identify the offender."
				if selected=="victim":caution="The victim’s profile fits. This alone cannot identify the offender."
			Glass.note(side,caution,23,Glass.WHITE,Glass.BOLD)
			if not compatible.is_empty():
				var heading:="Compatible so far"
				if refs.size()==done.size() and not done.values().any(func(row):return row.result=="nedostatek"):heading="Only compatible card on file" if compatible.size()==1 else "Compatible cards on file"
				Glass.note(side,heading+"  ·  "+", ".join(compatible),22,Glass.SEA)
			var actions:=Glass.line(side,6)
			var ob:=_crt_button(tr("journal.both"))
			var source:=_ref_doc(selected,kind)
			if source=="" and is_print and f.has("soupis") and _trace=="unit16_print":source="soupis"
			if source!="":Glass.note(side,"Source   /   "+str(f.display_ev(source).title),21,Glass.GOLD)
			ob.disabled=source.is_empty()
			ob.add_theme_font_size_override("font_size",_sz(20))
			ob.pressed.connect(func():
				mode="journal"
				_tab="dukazy"
				_reset_filters()
				_sel=_trace
				_opened=true
				_pair=[_trace,source] if source!="" else []
				_link_a=_trace
				_link_b=source
				_tab="souvislosti"
				_redraw())
			actions.add_child(ob)
			var cite:=_crt_button("Cite pair")
			cite.add_theme_font_size_override("font_size",_sz(20))
			cite.disabled=source.is_empty() or (_trace in f.cited_for("who") and source in f.cited_for("who"))
			if not source.is_empty() and cite.disabled:cite.text="Cited"
			cite.tooltip_text="Attach both records to Accused. You can also cite them for another answer in Final Report."
			cite.pressed.connect(func():
				for evidence_id:String in [_trace,source]:
					if f.has(evidence_id):f.cite("who",evidence_id)
				edited.emit()
				_redraw())
			actions.add_child(cite)

			if not f.person(selected).is_empty():
				var pb:=_crt_button("Open profile")
				pb.pressed.connect(func():
					_person=selected
					_cmp=""
					_sfilter="all"
					_return_to_book("podezreli"))
				pb.tooltip_text=f.display_comparison(latest)
				side.add_child(pb)
	var shelf:=VBoxContainer.new()
	shelf.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	shelf.add_theme_constant_override("separation",10)
	body.add_child(shelf)
	var head:=Glass.line(shelf)
	var caption:=Glass.label("Reference cards",31,Glass.PAPER)
	caption.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	head.add_child(caption)
	head.add_child(Glass.label("%d / %d  compared" % [done.size(),refs.size()],22,Glass.SEA))
	if refs.is_empty():
		var empty:=Glass.box(shelf,Glass.panel(Glass.DECK,Glass.LINE,25,24),17)
		Glass.note(empty,"No cards on file",29,Glass.WHITE,Glass.BOLD)
		Glass.note(empty,"Look for attendance records or fingerprint folders in the building." if is_print else "Look for the examiner’s report or blood profiles in the building.",24)
		var evidence:=_crt_button("Review evidence")
		evidence.pressed.connect(_return_to_book.bind("dukazy"))
		empty.add_child(evidence)
		return
	var sc:=ScrollContainer.new()
	sc.size_flags_vertical=Control.SIZE_EXPAND_FILL
	sc.follow_focus=true
	sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	shelf.add_child(sc)
	var grid:=VBoxContainer.new()
	grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("separation",7)
	sc.add_child(grid)
	var keys:Array=refs.keys()
	keys.sort_custom(func(x:String,y:String)->bool:return (x=="victim" and y!="victim") or (y!="victim" and String(f.person(x).get("name",""))<String(f.person(y).get("name",""))))
	for who:String in keys:
		var record:Dictionary=done.get(who,{})
		var examined:=not record.is_empty()
		var current:=who==selected
		var tone:=Glass.SEA if record.get("result","")=="shoda" else Glass.CORAL
		if record.get("result","")=="nedostatek":tone=Glass.GOLD
		var st:=Glass.panel(Color("#193b3c") if current else Glass.DECK,tone if current else Color("#30494c"),16,9)
		st.border_width_left=5
		if not current:st.border_color=Color("#354d50")
		var block:=Glass.box(grid,st,0)
		var row:=Glass.line(block,12)
		row.set_meta("reference_row",true)
		row.custom_minimum_size.y=64
		var content:=VBoxContainer.new()
		content.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		row.add_child(content)
		var name_row:=Glass.line(content)
		Glass.note(name_row,(f.c.victim.name+tr("journal.victim_suffix")) if who=="victim" else String(f.person(who).get("name",who)),25,Glass.WHITE,Glass.BOLD)
		var result:="Not compared"
		if examined:result={"shoda":tr("lab.match"),"rozpor":tr("lab.no_match"),"nedostatek":tr("lab.inconclusive")}[record.result]
		var status:=Glass.label(result,20,tone if examined else Glass.SOFT)
		name_row.add_child(status)
		var columns:=Glass.line(content,7)
		var values:=f.EvidenceText.marks_text(refs[who]) as PackedStringArray
		for k in 3:
			var color:=Glass.SOFT
			if examined and k<marks.size() and k<refs[who].size():color=Glass.SEA if marks[k]==refs[who][k] else Glass.CORAL
			var col:=Glass.note(columns,values[k] if k<values.size() else "—",22,color,Glass.BOLD if examined else Glass.TEXT)
			col.size_flags_stretch_ratio=[.26,.27,.47][k]
		var b:=_crt_button("Review" if examined else tr("journal.compare"))
		b.custom_minimum_size.x=152
		b.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		b.disabled=not prepared
		b.tooltip_text="Process this trace first." if not prepared else (f.c.victim.name if who=="victim" else str(f.person(who).get("name",who)))
		Glass.key(b,current)
		b.pressed.connect(func():
			if not examined:
				var r:Dictionary=f.lab_compare_ref(_trace,who)
				GameState.play_2d("keypad_ok" if r.ok else "keypad_err",-12.0)
			_lab_scroll=sc.scroll_vertical
			_review_pid=who
			_status_text=""
			_redraw())
		row.add_child(b)
	sc.set_deferred("scroll_vertical",_lab_scroll)


func _page_timeline_new() -> void:
	_left.add_child(_heading(tr("journal.tab.osa"), 50))
	_left.add_child(_para(tr("timeline.help"), 17, INK_SOFT))
	var night_shift:=int(f.c.get("gen_version",0))==9
	if not night_shift and f.has("service_audio"):_excerpt_list(_left,f.ev("service_audio"))
	# řádek: [čas události (sekundy od 21.00), text, zdroj, přesnost / hodiny, kdy nalezeno (s hry nebo -1), id podkladu, index hypotézy]
	var rows := []
	rows.append([int(f.c["found_time"]), tr("timeline.discovery"), tr("timeline.brief"), tr("timeline.official"), -1.0, "uvod", -1])
	for k: String in f.c.get("known_facts", {}):
		if k == "window":
			rows.append([NG_tparse(String(f.c["known_facts"]["window"]).get_slice(" až ", 0)), tr("timeline.interval").format({"window": String(f.c.known_facts.window).replace(" až ", "–").replace(".", ":")}), tr("timeline.brief"), tr("timeline.official"), -1.0, "uvod", -1, "front", true])
	var rx := RegEx.new()
	rx.compile("\\b([01]?[0-9]|2[0-3])[:.]([0-5][0-9])(?:[:.]([0-5][0-9]))?\\b")
	for e: Dictionary in f.found_evidence():
		var found_t := float(f.found_info.get(e["id"], {}).get("t", -1.0))
		if f.unread.has(e.id): continue
		var shown: Dictionary = f.display_ev(e.id)
		if e.has("recording"):
			# události ze záznamu: čas podle hodin zařízení, ne čas nemocnice
			var rec: Dictionary = e["recording"]
			if night_shift and rec.get("kind","")=="dialogue":
				# The device can be wrong. Never substitute the internal event time.
				var tape:=preload("res://scripts/cases/ap2_tape.gd")
				for cue:Array in tape.quoted(f,e.id):
					var wall:=int(rec.get("wall_ms",-1))
					var stamp:=NOTIME if wall<0 else floori((wall+int(cue[0]))/1000.)-21*3600
					var who:String=tape.role_name(cue[2])
					var source:String="AP-2   /   tape "+tape.timecode(cue[0])
					rows.append([stamp,who+"   ·   "+cue[3],source,rec.clock,found_t,e.id,-1,"front",false,cue])
				continue
			for index in rec.events.size():
				var ev: Dictionary = rec.events[index]
				if not String(shown.recording.events[index].text).strip_edges().is_empty():
					rows.append([int(rec["start"]) + int(ev["t"]), String(shown.recording.events[index].text), shown.title, tr("timeline.camera").format({"clock": shown.recording.clock}), found_t, e["id"], -1])
			continue
		if e["kind"] in ["sample", "print"]:
			continue
		for face: String in ["front","back"]:
			if face=="back" and not _turned.has(e.id): continue
			var txt := String(shown.get(face,""))
			for m in rx.search_all(txt):
				var t := (int(m.get_string(1))-21)*3600+int(m.get_string(2))*60+int(m.get_string(3))
				var prec := tr("timeline.incomplete" if e.get("incomplete",false) else "timeline.entry")
				rows.append([t,_snip(txt,m.get_start()),String(shown.title)+(" · reverse" if face=="back" else ""),prec,found_t,e.id,-1,face,m.get_string(3).is_empty()])
	for pid: String in f.heard:
		var p: Dictionary = f.person(pid)
		rows.append([NOTIME, tr("timeline.says").format({"person": p.name, "statement": f.EvidenceText.statement(f.c, p, p.statement[0])}), tr("timeline.testimony"), tr("timeline.allegation"), -1.0, "", -1])
	for i in f.timeline_notes.size():
		var n: Dictionary = f.timeline_notes[i]
		rows.append([int(n.get("t", NOTIME)), tr("timeline.read_time").format({"record": f.display_ev(n.recording_id).title, "time": NG.tstr(n.t, true).replace(".", ":")}) if n.has("recording_id") else String(n.text), tr("timeline.observation" if n.get("source", "") == "pozorování" else "timeline.hypothesis"), tr("timeline.clock_note" if n.get("source", "") == "pozorování" else "timeline.personal"), -1.0, n.get("source_id",n.get("recording_id","")), i, "back" if n.get("reverse",false) else "front", n.get("minute_only",false)])
	if night_shift:
		# Normalise rows only. Preserve old archives and handwritten notes verbatim.
		for row:Array in rows:
			if int(row[0])!=NOTIME:row[0]=Clocks.night_second(int(row[0]))
	rows.sort_custom(func(a2: Array, b2: Array) -> bool: return int(a2[0]) < int(b2[0]))
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(0, 600)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(v)
	for r: Array in rows:
		var t := "—" if int(r[0]) == NOTIME else NG.tstr(int(r[0]), int(r[0])%60!=0 or String(r[3]).contains(tr("timeline.camera").format({"clock": ""}).strip_edges())).replace(".", ":")
		if night_shift and int(r[0])!=NOTIME:t=Clocks.on_paper(int(r[0]),not _minute_stamp(r))
		var head := HBoxContainer.new()
		if r.size()>9:
			var play:=_ink_button("▶  Replay line",16)
			play.custom_minimum_size.x=110
			play.pressed.connect(func():
				var tape:=preload("res://scripts/cases/ap2_tape.gd")
				replay_requested.emit(r[5],tape.master(f.ev(r[5]).recording.asset).cues.find(r[9])))
			head.add_child(play)
		var title := _para("%s   [%s · %s]" % [t,r[3],r[2]],16,RED if r[3]==tr("timeline.official") else INK_SOFT)
		title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		title.custom_minimum_size.x=96
		head.add_child(title)
		if r[5]!="" and f.has(r[5]):
			var origin := _ink_button("Source",16)
			origin.pressed.connect(func():
				_read_source(r[5])
				if r.size()>7 and r[7]=="back":
					_flip=true
					_redraw())
			head.add_child(origin)
			if not str(f.notes.get(r[5],"")).is_empty():
				var memo:=_ink_button("My note",16)
				memo.pressed.connect(_notebook.open_for.bind(self,r[5],r.size()>7 and r[7]=="back"))
				head.add_child(memo)
		if int(r[6]) >= 0:
			var idx: int = r[6]
			var del := _ink_button(tr("timeline.remove"), 14)
			del.pressed.connect(func() -> void:
				f.timeline_notes.remove_at(idx)
				f.changed.emit()
				_redraw())
			head.add_child(del)
		v.add_child(head)
		v.add_child(_para(String(r[1]), 18, INK))
		if float(r[4]) >= 0.0:
			v.add_child(_para(tr("timeline.collected") % (int(float(r[4]) / 60.0) + 1), 14, INK_SOFT))
	_left.add_child(sc)
	_compare_times(rows)
	_right.add_child(_heading(tr("timeline.hypotheses"), 28))
	_right.add_child(_para(tr("timeline.hypotheses_help"), 17, INK_SOFT))
	var sources := OptionButton.new()
	sources.theme=_paper_theme()
	sources.fit_to_longest_item=false
	sources.clip_text=true
	sources.add_item("My observation · no record")
	sources.set_item_metadata(0,"")
	for entry: Dictionary in f.display_evidence():
		sources.add_item(entry.title)
		sources.set_item_metadata(sources.item_count-1,entry.id)
		if _timeline_source==entry.id: sources.select(sources.item_count-1)
	sources.item_selected.connect(func(idx:int): _timeline_source=sources.get_item_metadata(idx))
	_right.add_child(sources)
	var error := _para("",16,RED)
	_right.add_child(error)
	var tin := LineEdit.new()
	tin.text = f.terminal_view.get("time_draft","")
	tin.text_changed.connect(func(value: String): f.terminal_view.time_draft=value; edited.emit())
	tin.placeholder_text = tr("timeline.time_hint")
	_right.add_child(tin)
	var hin := LineEdit.new()
	hin.text = f.terminal_view.get("hypothesis_draft","")
	hin.text_changed.connect(func(value: String): f.terminal_view.hypothesis_draft=value; edited.emit())
	hin.placeholder_text = tr("timeline.note_hint")
	_right.add_child(hin)
	var add := _ink_button(tr("timeline.add"), 19)
	add.pressed.connect(func() -> void:
		var tt := NOTIME
		if hin.text.strip_edges()=="":
			error.text="Add an observation or a contradiction to check."
			return
		if tin.text.strip_edges() != "":
			var check := rx.search(tin.text.strip_edges())
			if not check or check.get_string()!=tin.text.strip_edges():
				error.text="Use a 24-hour time such as 21:05, or leave the time blank."
				return
			var parts := tin.text.strip_edges().replace(":", ".").split(".")
			if parts.size() >= 2:
				tt = (int(parts[0]) - 21) * 3600 + int(parts[1]) * 60 + (int(parts[2]) if parts.size() > 2 else 0)
				if night_shift:tt=Clocks.night_second(tt)
		f.terminal_view.erase("time_draft")
		f.terminal_view.erase("hypothesis_draft")
		f.timeline_notes.append({"t": tt, "minute_only":tin.text.strip_edges().replace(":",".").get_slice_count(".")==2, "text": hin.text.strip_edges(), "source_id":_timeline_source, "reverse":_faces.get(_timeline_source,false), "source": "hypotéza", "precision": "vlastní hypotéza"})
		f.changed.emit()
		_redraw())
	_right.add_child(add)


const NG := preload("res://scripts/cases/nc_generator.gd")
const NOTIME := 999999   # záznam bez času (výpověď, hypotéza bez hodiny) – řadí se na konec


func NG_tparse(s2: String) -> int:
	return NG._tparse(s2)


func _snip(t: String, at: int) -> String:
	var a := maxi(0, at - 40)
	return ("…" if a > 0 else "") + t.substr(a, 110).strip_edges() + "…"


# ------------------------------------------------------------ prvky papíru
func _lbl(t: String, size: int, col: Color, font: Font = null) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", _sz(size))
	l.add_theme_color_override("font_color", col)
	if font:
		l.add_theme_font_override("font", font)
	return l


func _para(t: String, size: int, col: Color) -> Label:
	var l := _lbl(t, maxi(26 if _compact_view() else 24,size), col, Glass.TEXT if size < 24 else _f_body)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.custom_minimum_size.x = 300
	return l


func _hand(t: String, size: int, col: Color) -> Label:
	var l := _para(t, size, col)
	l.add_theme_font_override("font", _f_semi)
	return l


func _heading(t: String, size: int) -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	var l := _lbl(t, size, INK, _f_title)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 300
	v.add_child(l)
	var line := ColorRect.new()
	line.color = RED
	line.custom_minimum_size = Vector2(110, 4)
	line.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(line)
	return v


func _rule() -> Control:
	var r := ColorRect.new()
	r.color = Color(0.15, 0.13, 0.1, 0.25)
	r.custom_minimum_size = Vector2(0, 2)
	return r


func _typed(t: String, size: int) -> Label:
	var l := _para(t, size, INK)
	l.add_theme_font_override("font", Glass.TEXT)
	return l


func _sheet(text: String, back: bool, size := 22) -> Control:
	var pc := PanelContainer.new()
	if _transcript:
		pc.add_theme_stylebox_override("panel",Glass.panel(Color("#fffdf4"),INK_SOFT,18,18))
		var content:=_typed(("REVERSE" if back else "FRONT")+"    /    TRANSCRIPT\n\n"+text,maxi(30,size))
		content.add_theme_constant_override("line_spacing",5)
		pc.add_child(content)
		return pc
	var sb := StyleBoxTexture.new()
	sb.texture = _t("sheet_back.png" if back else "sheet_typed.png")
	sb.content_margin_left = 28
	sb.content_margin_right = 28
	sb.content_margin_top = 26
	sb.content_margin_bottom = 26
	pc.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	pc.add_child(v)
	if back:
		v.add_child(_lbl(tr("journal.flip_heading"), 16, RED, _f_title))
	v.add_child(_typed(text, size))
	var tape := TextureRect.new()
	tape.texture = _t("tape.png")
	tape.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tape.rotation = deg_to_rad(-3)
	tape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# PanelContainer stretches direct children over the text. Keep the tape on the margin.
	var edge := Control.new()
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(edge)
	edge.add_child(tape)
	tape.size = Vector2(138, 25)
	tape.position = Vector2(195, -34)
	return pc


func _note_card(t: String) -> Control:
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#f3e9a6")
	sb.set_content_margin_all(18)
	sb.shadow_color = Color(0, 0, 0, 0.3)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(3, 4)
	pc.add_theme_stylebox_override("panel", sb)
	pc.rotation = deg_to_rad(-1.2)
	pc.add_child(_hand(t, 25, INK_BLUE))
	return pc


func _ink_button(t: String, size: int) -> Button:
	var b := Button.new()
	b.text = t
	b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size=Vector2(105,40)
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	b.add_theme_font_override("font", Glass.BOLD)
	b.add_theme_font_size_override("font_size", _sz(size))
	b.add_theme_color_override("font_color", INK)
	b.add_theme_color_override("font_focus_color", INK_BLUE)
	b.add_theme_color_override("font_hover_color", RED)
	b.add_theme_color_override("font_pressed_color", RED)
	b.add_theme_color_override("font_disabled_color", Color("#675d4e"))
	var n := StyleBoxFlat.new()
	n.bg_color = Color("#fffaeadf")
	n.set_corner_radius_all(4)
	n.set_border_width_all(1)
	n.border_color = Color(0.15, 0.13, 0.1, 0.55)
	n.border_width_bottom = 2
	n.set_content_margin_all(8)
	n.content_margin_left = 14
	n.content_margin_right = 14
	var h := n.duplicate() as StyleBoxFlat
	h.bg_color = Color("#ffe4ac")
	h.border_color = RED
	var p := h.duplicate() as StyleBoxFlat
	p.bg_color = Color(0.64, 0.14, 0.11, 0.2)
	p.set_border_width_all(2)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", p)
	var ring:=StyleBoxFlat.new()
	ring.bg_color=Color.TRANSPARENT
	ring.border_color=INK_BLUE
	ring.set_border_width_all(2)
	b.add_theme_stylebox_override("focus",ring)
	b.add_theme_stylebox_override("disabled", n)
	return b


func _stamp_img(file: String, w: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = _t(file)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	var tex: Texture2D = t.texture
	t.custom_minimum_size = Vector2(w, w * tex.get_height() / tex.get_width())
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


const Faces:=preload("res://scripts/cases/archive_faces.gd")
func _portrait_for(full_name:String,_gender:String)->Texture2D:
	return Faces.portrait(Faces.face_id(full_name))


func _polaroid(img: Texture2D, caption: String, w: float, tilt: float, clickable: bool, mark := "", selected := false) -> Control:
	var holder := Control.new()
	var h := w * 1.18 + ((132.0 if caption.contains("\n") else 82.0) if caption != "" else 10.0)
	holder.custom_minimum_size = Vector2(w + 16, h + 12)
	var card := PanelContainer.new()
	var sb := StyleBoxTexture.new()
	sb.texture = _t("polaroid.png")
	sb.content_margin_left = 9
	sb.content_margin_right = 9
	sb.content_margin_top = 9
	sb.content_margin_bottom = 6
	card.add_theme_stylebox_override("panel", sb if not selected else _outline_box(sb, RED))
	# rám nese kartu i lepicí pásku a razítko (PanelContainer by je roztáhl přes celou fotku)
	var frame := Control.new()
	frame.position = Vector2(6, 6)
	frame.size = Vector2(w, h)
	frame.pivot_offset = frame.size * 0.5
	frame.rotation = deg_to_rad(tilt)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(frame)
	card.size = Vector2(w, h)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(card)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	card.add_child(v)
	var pic := TextureRect.new()
	pic.texture = img
	pic.custom_minimum_size = Vector2(w - 18, (w - 18) * 1.13)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if mark == "out":
		pic.modulate = Color(0.6, 0.6, 0.6)
	v.add_child(pic)
	if caption != "":
		var parts := caption.split("\n")
		var l := _lbl(parts[0], 20 if w > 150 else 17, INK, _f_semi)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = w - 18
		v.add_child(l)
		if parts.size() > 1:
			var r := _lbl(parts[1], 15, INK_SOFT, _f_italic)
			r.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			r.clip_text = true
			r.custom_minimum_size.x = w - 18
			v.add_child(r)
	var tape := TextureRect.new()
	tape.texture = _t("tape.png")
	tape.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tape.position = Vector2(w * 0.5 - 40, -12)
	tape.size = Vector2(90, 28)
	tape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(tape)
	if mark != "":
		var st := _stamp_img("stamp_vyloucen.png" if mark == "out" else "stamp_podezrely.png", w * 0.95)
		st.position = Vector2(4, w * 0.4)
		frame.add_child(st)
	holder.mouse_filter = Control.MOUSE_FILTER_STOP if clickable else Control.MOUSE_FILTER_IGNORE
	if clickable:
		holder.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		holder.mouse_entered.connect(func() -> void: frame.scale = Vector2(1.04, 1.04))
		holder.mouse_exited.connect(func() -> void: frame.scale = Vector2.ONE)
	return holder


func _outline_box(base: StyleBoxTexture, col: Color) -> StyleBoxTexture:
	var s := base.duplicate() as StyleBoxTexture
	s.modulate_color = Color(1.0, 0.93, 0.85)
	return s


func _paper_theme() -> Theme:
	var t := Theme.new()
	t.default_font = load(F + "CrimsonText-SemiBold.ttf")
	t.default_font_size = _sz(23)
	t.set_color("font_color", "Label", INK)
	var le := StyleBoxFlat.new()
	le.bg_color = Color(1, 1, 1, 0.0)
	le.border_color = Color(0.12, 0.2, 0.32, 0.6)
	le.border_width_bottom = 2
	le.set_content_margin_all(6)
	t.set_stylebox("normal", "LineEdit", le)
	t.set_stylebox("focus", "LineEdit", le)
	t.set_color("font_color", "LineEdit", INK_BLUE)
	t.set_font("font","LineEdit",Glass.TEXT)
	t.set_color("font_placeholder_color", "LineEdit", Color(0.19, 0.18, 0.15, 0.85))
	var ob := StyleBoxFlat.new()
	ob.bg_color = Color("#fff6e2aa")
	ob.border_color = Color(0.15, 0.13, 0.1, 0.6)
	ob.border_width_bottom = 2
	ob.set_content_margin_all(8)
	for st: String in ["normal", "hover", "pressed", "focus"]:
		t.set_stylebox(st, "OptionButton", ob)
	t.set_color("font_color", "OptionButton", INK)
	t.set_color("font_hover_color", "OptionButton", RED)
	t.set_font("font", "OptionButton", Glass.BOLD)
	t.set_font_size("font_size", "OptionButton", _sz(22))
	var pm := StyleBoxFlat.new()
	pm.bg_color = Color("#efe6cf")
	pm.border_color = Color("#5b5246")
	pm.set_border_width_all(2)
	pm.set_content_margin_all(8)
	t.set_stylebox("panel", "PopupMenu", pm)
	t.set_color("font_color", "PopupMenu", INK)
	t.set_color("font_hover_color", "PopupMenu", RED)
	t.set_font("font", "PopupMenu", Glass.BOLD)
	t.set_font_size("font_size", "PopupMenu", _sz(22))
	var hov := StyleBoxFlat.new()
	hov.bg_color = Color(0.64, 0.14, 0.11, 0.15)
	t.set_stylebox("hover", "PopupMenu", hov)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.15, 0.12, 0.08, 0.25)
	sb.content_margin_left = 10
	t.set_stylebox("scroll", "VScrollBar", sb)
	var gr := StyleBoxFlat.new()
	gr.bg_color = Color(0.3, 0.25, 0.2, 0.6)
	gr.set_corner_radius_all(3)
	gr.content_margin_left = 10
	t.set_stylebox("grabber", "VScrollBar", gr)
	t.set_stylebox("grabber_highlight", "VScrollBar", gr)
	t.set_stylebox("grabber_pressed", "VScrollBar", gr)
	return t


# ------------------------------------------------------------ v3: charakteristiky a lidé
const V3D := preload("res://scripts/cases/nc_data_v3.gd")

func _trait_name(code: String) -> String:
	return String(V3D.TRAITS[code]["name"])

## Collected → Compared (recognised) → In profile filter → Cited in report.
func _trait_panel(e: Dictionary) -> void:
	var id: String = e["id"]
	var code: String = e["trait"]
	var info: Dictionary = V3D.TRAITS[code]
	var heading := HBoxContainer.new()
	heading.add_child(TraitBadge.new(code))
	heading.add_child(_lbl(String(info.name), 24, INK, _f_semi))
	_right.add_child(heading)
	_right.add_child(_para(String(info.what), 18, INK_SOFT))
	var rec: bool = f.recognised(id)
	var states := ["Collected"]
	if rec: states.append("Compared with the reference")
	if f.trait_filter.has(id): states.append("In profile filter")
	if id in f.draft.support: states.append("Cited in report")
	_right.add_child(_hand(" · ".join(states), 20, RED))
	if not rec:
		var need := ""
		match String(e.get("method", "")):
			"turn":
				if not _turned.has(id): need = "Turn the record over first: this characteristic has to be checked on both sides."
			"compare":
				need = "Read the original beside its copy before comparing."
		if need != "":
			_right.add_child(_para(need, 17, INK_SOFT))
		var cb := _ink_button("Compare with the Field Guide reference", 19)
		cb.disabled = String(e.get("method", "")) == "turn" and not _turned.has(id)
		cb.pressed.connect(func() -> void:
			f.recognise(id)
			GameState.play_2d("paper", -12.0)
			edited.emit()
			_redraw())
		_right.add_child(cb)
		return
	_right.add_child(_para("Reference %s · %s. Valid match: %s" % [code, info["name"], info["valid"]], 17, INK))
	var links: Array = f.trait_links(id)
	if e.get("ambient", false) or links.is_empty():
		_right.add_child(_para("Not yet connected to the attack. Using it in the filter is your hypothesis, not proof.", 17, RED))
	else:
		var names := PackedStringArray()
		for rid: String in links:
			names.append(String(f.display_ev(rid).get("title", rid)))
		_right.add_child(_para("Connected to the attack by: " + ", ".join(names) + ".", 17, INK_BLUE))
	var on: bool = f.trait_filter.has(id)
	var ub := _ink_button("Remove from profile filter" if on else "Use in profile filter", 19)
	ub.pressed.connect(func() -> void:
		f.set_in_filter(id, not on)
		GameState.play_2d("keypad_beep", -20.0, 0.7)
		edited.emit()
		_redraw())
	_right.add_child(ub)
	var people := _ink_button(tr("View matching profiles") if on else tr("Test this trait in People"), 19)
	people.pressed.connect(func():
		if not on:
			f.set_in_filter(id, true)
			edited.emit()
		_sfilter = "match"
		_cmp = ""
		for person: Dictionary in f.c.persons:
			if f.matches_filter(person.id):
				_person = person.id
				break
		_navigate("podezreli"))
	_right.add_child(people)


func _row_text(p: Dictionary, prefix: String) -> String:
	var pins: int = f.pins.get(p.id, []).size()
	return "%s %s — %s%s" % [prefix, p.name, String(p.role), ("   📌%d" % pins) if pins > 0 else ""]


func _people_row(pid: String, text: String, colour: Color, strike := false) -> Control:
	var b := Button.new()
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_override("font", Glass.BOLD)
	b.add_theme_font_size_override("font_size", _sz(21))
	b.custom_minimum_size.y=41
	b.text = text
	b.tooltip_text = text
	b.clip_text = true
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.flat = pid != _person
	b.add_theme_color_override("font_color", Color("#fff9e8") if pid == _person else colour)
	b.add_theme_color_override("font_hover_color", Color.WHITE if pid == _person else RED)
	if pid == _person:
		var fill := StyleBoxFlat.new()
		fill.bg_color = Color("#194345")
		fill.set_content_margin_all(4)
		for state in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(state, fill)
	b.pressed.connect(func() -> void:
		_person = pid
		GameState.play_2d("paper", -16.0)
		_redraw())
	if strike:
		var line := ColorRect.new()
		line.color = Color(colour, 0.85)
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.set_anchors_and_offsets_preset(Control.PRESET_HCENTER_WIDE)
		line.offset_left = 30
		line.offset_right = -6
		line.offset_top = -1
		line.offset_bottom = 1
		b.add_child(line)
	return b


func _page_people_v3() -> void:
	var involved: Array = f.c["persons"]
	var inactive: Array = f.c.get("not_involved", [])
	var codes: Array = f.filter_codes()
	_left.add_child(_heading("People — %d involved / 20 profiles" % involved.size(), 38))
	var matching := []
	var mismatched := []
	for p: Dictionary in involved:
		(matching if f.matches_filter(p.id) else mismatched).append(p)
	var matched := matching.size()
	_left.add_child(_lbl(tr("%d of %d profiles fit your hypothesis") % [matched, involved.size()], 23, INK_BLUE, _f_semi))
	var pending := _pending_checks(f.display_evidence())
	if not pending.is_empty():
		var review := _ink_button("Next check  (%d)   ·   %s" % [pending.size(), String(pending[0].title).left(40)], 18)
		review.pressed.connect(_open_check.bind(pending[0]))
		_left.add_child(review)
	var filters := HFlowContainer.new()
	filters.add_theme_constant_override("h_separation", 6)
	for id: String in f.found:
		if not f.recognised(id): continue
		var code: String = f.trait_code(id)
		var on: bool = f.trait_filter.has(id)
		var label := ("✓ " if on else "+ ") + _trait_name(code)
		var chip := _ink_button(label, 17)
		chip.autowrap_mode=TextServer.AUTOWRAP_OFF
		chip.toggle_mode = true
		chip.button_pressed = on
		chip.tooltip_text = String(f.display_ev(id).title) + "\n" + String(V3D.TRAITS[code].what)
		chip.pressed.connect(func():
			f.set_in_filter(id, not on)
			edited.emit()
			_redraw())
		var pair := HBoxContainer.new()
		pair.add_child(TraitBadge.new(code))
		pair.add_child(chip)
		filters.add_child(pair)
	if filters.get_child_count() == 0:
		filters.free()
		_left.add_child(_para(tr("Compare a characteristic in Evidence to test it against these profiles."), 18, INK_SOFT))
	else:
		_left.add_child(filters)
		_left.add_child(_para(tr("Select the traces you think belong to one person. Select again to remove."), 17, INK_SOFT))
	var chips := HFlowContainer.new()
	chips.add_theme_constant_override("h_separation", 6)
	for fl: Array in [["all", "All"], ["match", "Matching"], ["check", tr("journal.investigating")], ["out", "Ruled out"]]:
		var b := _ink_button(fl[1], 16)
		b.toggle_mode = true
		b.button_pressed = _sfilter == fl[0]
		b.pressed.connect(func() -> void:
			_sfilter = fl[0]
			_redraw())
		b.autowrap_mode=TextServer.AUTOWRAP_OFF
		b.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
		chips.add_child(b)
	var ni := _ink_button("Hide not involved" if _show_not_involved else "Show not involved", 16)
	ni.pressed.connect(func() -> void:
		_show_not_involved = not _show_not_involved
		_redraw())
	ni.autowrap_mode=TextServer.AUTOWRAP_OFF
	ni.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	chips.add_child(ni)
	_left.add_child(chips)
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var possible: Dictionary = f.possible_from_read_records()
	if not possible.has("?"):
		var remaining: int = matching.filter(func(profile): return possible.has(profile.id)).size()
		var fits:=PackedStringArray()
		for profile:Dictionary in matching:
			if possible.has(profile.id):fits.append(profile.name)
		if remaining>0 and remaining<=3:
			rows.add_child(_para("Consistent with the filters and records   ·   "+", ".join(fits),19,INK_BLUE))
		else:
			rows.add_child(_para("%d fit both your filters and the records you read." % remaining, 19, INK_BLUE))
		if remaining == 0:
			rows.add_child(_para("Check whether each trace belongs to this incident. Remove one filter and compare again.", 17, RED))
	if _sfilter == "match" and not matching.is_empty() and not matching.any(func(p: Dictionary) -> bool: return p.id == _person):
		_person = matching[0].id
	if _person == "" or (f.person(_person).is_empty() and not _person in inactive):
		_person = involved[0]["id"]
	var section := func(title: String) -> void:
		rows.add_child(_lbl(title, 16, RED, _f_title))
	var shown := 0
	section.call("INVOLVED · MATCHING THE CURRENT HYPOTHESIS (%d)" % matching.size() if not codes.is_empty() else "INVOLVED IN THIS CASE (%d)" % involved.size())
	for p: Dictionary in matching:
		var ruled := not possible.has("?") and not possible.has(p.id)
		var m := _mark_of(p.id)
		if _sfilter == "out" and not (ruled or m == "out"): continue
		if _sfilter == "check" and m != "check": continue
		var prefix := "✕" if ruled else ("?" if m == "check" else ("✕·" if m == "out" else "○"))
		rows.add_child(_people_row(p.id, _row_text(p, prefix), INK_SOFT if ruled or m == "out" else INK, ruled))
		shown += 1
	if not mismatched.is_empty() and _sfilter != "match":
		section.call("DOES NOT MATCH CURRENT HYPOTHESIS (%d)" % mismatched.size())
		for p: Dictionary in mismatched:
			if _sfilter == "check" and _mark_of(p.id) != "check": continue
			var ruled := not possible.has("?") and not possible.has(p.id)
			var manual := _mark_of(p.id)=="out"
			if _sfilter=="out" and not (manual or ruled): continue
			rows.add_child(_people_row(p.id, _row_text(p, "✕ ≠" if ruled else ("✕· ≠" if manual else "≠")), INK_SOFT,ruled))
			shown += 1
	if not inactive.is_empty() and _show_not_involved and _sfilter == "all":
		section.call("NOT INVOLVED IN THIS CASE (%d)" % inactive.size())
		for pid: String in inactive:
			var rp: Dictionary = preload("res://scripts/cases/nc_gen_v3.gd").person(pid)
			rows.add_child(_people_row(pid, "— %s — %s · not involved" % [rp.name, rp.role], Color("#8a8072"), true))
	rows.add_child(_para("○ open   ? investigating   ✕ ruled out by records   ✕· your own mark   ≠ does not match your hypothesis   — not involved", 14, INK_SOFT))
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(0, 390) if not pending.is_empty() else Vector2(0, 448)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.add_child(rows)
	_left.add_child(sc)
	sc.set_deferred("scroll_vertical", _sscroll)
	sc.get_v_scroll_bar().value_changed.connect(func(v: float) -> void:
		if sc.is_visible_in_tree(): _sscroll = int(v))
	if _sfilter == "match" and matching.is_empty():
		_right.add_child(_heading(tr("No matching profiles"), 32))
		_right.add_child(_para(tr("Check whether the marks could come from different people. Remove a trace from your hypothesis to try again."), 20, INK_BLUE))
	elif _cmp != "" and _cmp != _person and not f.person(_cmp).is_empty() and not f.person(_person).is_empty():
		_compare_page(_person, _cmp)
	else:
		_person_page_v3(_person)


func _open_record(pid: String, id: String) -> void:
	_back_person = pid
	_tab = "dukazy"
	_sel = id
	_opened = true
	_reset_filters()
	_pair = []
	_redraw()


func _person_page_v3(pid: String) -> void:
	var V3 = preload("res://scripts/cases/nc_gen_v3.gd")
	var rp: Dictionary = V3.person(pid)
	var p: Dictionary = f.person(pid)
	var involved := not p.is_empty()
	var intro:=HBoxContainer.new()
	intro.add_theme_constant_override("separation",18)
	_right.add_child(intro)
	intro.add_child(_polaroid(_portrait_for(rp.name,rp.g),"",132,-2.,false))
	var bio:=VBoxContainer.new()
	bio.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	bio.add_theme_constant_override("separation",6)
	intro.add_child(bio)
	bio.add_child(_heading(String(rp.name).to_upper(), 36))
	bio.add_child(_para(String(rp.role), 22, RED))
	bio.add_child(_para(String(rp.bio), 20, INK))
	var sig := PackedStringArray()
	for code: String in rp.sig:
		sig.append("%s %s" % [code, _trait_name(code)])
	_right.add_child(_para("Characteristics (personal dossier): " + " · ".join(sig), 17, INK_BLUE))
	if involved:
		_right.add_child(_para("In the building that night: " + String(p.detail) + (". " + String(p.relation).left(1).to_upper() + String(p.relation).substr(1) + "." if String(p.get("relation", "")) != "" else "."), 17, INK))
	if involved and f.c.get("gen_version")==9:_shift_entries(pid)
	_right.add_child(_heading("Why?", 22))
	var reasons: Array = f.why(pid)
	if reasons.is_empty():
		_right.add_child(_para("Nothing you have read so far rules this person out, and they match your current hypothesis.", 16, INK_SOFT))
	for r: Dictionary in reasons:
		var txt := ""
		match String(r.kind):
			"not_involved": txt = "Not involved in this case: signed out before the building was closed. Not available for the accusation."
			"filter": txt = "Does not match current hypothesis: no %s in this person’s profile. %s" % [_trait_name(r.code), "The trace is connected to the attack by a record." if r.connected else "The trace is not yet connected to the attack."]
			"records":
				txt = "Ruled out by the records below."
				for ref: String in r.records:
					for fact: Dictionary in f.ev(ref).get("facts",[]):
						if fact.t=="alibi" and pid in fact.get("persons",[]):
							txt="Documented alibi · %s to %s. Check the interval in the source below." % [Brief.clock_text(fact["from"]),Brief.clock_text(fact.to)]
			"manual": txt = "Your own mark: ruled out. This does not change the case."
		_right.add_child(_para(txt, 16, RED if r.kind == "records" else INK))
		for rid: String in r.records:
			if f.has(rid):
				var b := _ink_button("Open: " + String(f.display_ev(rid).title), 15)
				b.pressed.connect(func() -> void: _open_record(pid, rid))
				_right.add_child(b)
	if not involved:
		return
	var marks := HBoxContainer.new()
	marks.add_theme_constant_override("separation", 8)
	for mk: Array in [["", tr("journal.clear")], ["check", tr("journal.investigating")], ["out", "Rule Out"]]:
		var b := _ink_button(mk[1], 17)
		b.toggle_mode = true
		b.button_pressed = _mark_of(pid) == mk[0]
		b.pressed.connect(func() -> void:
			f.set_mark(pid, mk[0])
			GameState.play_2d("keypad_beep", -20.0, 0.6)
			_redraw())
		marks.add_child(b)
	_right.add_child(marks)
	_right.add_child(_heading(tr("journal.testimony"), 20))
	if f.heard.has(pid):
		for line: String in p["statement"]:
			_right.add_child(_typed("Unverified: " + line, 16))
		for k: String in f.asked:
			if k.begins_with(pid + "|"):
				_right.add_child(_typed(String(f.asked[k]), 15))
	else:
		_right.add_child(_hand(tr("No statement recorded."), 19, INK_BLUE))
	if f.known_persons().any(func(p: Dictionary) -> bool: return p.id == pid):
		_book_link(_right, "Open statements", "vyslech")
	_right.add_child(_heading(tr("journal.pins"), 20))
	for x: Dictionary in f.pins.get(pid, []):
		var row := HBoxContainer.new()
		var t := _para("📌 %s – %s" % [f.display_ev(x["ev"]).get("title", x["ev"]), x["reason"] if String(x["reason"]) != "" else tr("journal.no_reason")], 16, INK)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(t)
		var op := _ink_button(tr("journal.original"), 15)
		op.pressed.connect(func() -> void: _open_record(pid, x["ev"]))
		row.add_child(op)
		var un := _ink_button(tr("journal.unpin"), 15)
		un.pressed.connect(func() -> void:
			f.unpin(pid, x["ev"])
			_redraw())
		row.add_child(un)
		_right.add_child(row)
	var found: Array = f.display_evidence()
	if not found.is_empty():
		var pick := OptionButton.new()
		pick.fit_to_longest_item=false
		pick.clip_text=true
		for e: Dictionary in found:
			pick.add_item(String(e["title"]))
			pick.set_item_metadata(pick.item_count - 1, e["id"])
		_right.add_child(pick)
		var reason := LineEdit.new()
		reason.placeholder_text = tr("journal.pin_reason")
		reason.text = f.pin_drafts.get(pid, "")
		reason.text_changed.connect(func(value: String):
			f.pin_drafts[pid] = value
			edited.emit())
		reason.add_theme_font_size_override("font_size", _sz(17))
		_right.add_child(reason)
		var pb := _ink_button(tr("journal.pin") + " (a pin is your note, not a verdict)", 16)
		pb.pressed.connect(func() -> void:
			f.pin(pid, String(pick.get_item_metadata(pick.selected)), reason.text.strip_edges())
			f.pin_drafts.erase(pid)
			_redraw())
		_right.add_child(pb)

const Clocks:=preload("res://scripts/cases/field_clocks.gd")
# Give the investigator the current, public floor plan. Private duty events
# and the solution never enter this control.
func _test_walk(box:VBoxContainer)->void:
	var paths:=preload("res://scripts/cases/night_travel.gd").new(f.c)
	var pair:=HBoxContainer.new()
	var selectors:Array[OptionButton]=[]
	var result:=_para("Pick two rooms to trace a walk on the current plan.",17,INK_BLUE)
	result.name="WalkingEstimate"
	for i in 2:
		var sel:=OptionButton.new()
		sel.theme=_paper_theme()
		sel.fit_to_longest_item=false
		sel.clip_text=true
		sel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		sel.add_item("Walk from…" if i==0 else "Walk to…")
		var key:="walk_"+str(i)
		for room:String in f.c.roles:
			sel.add_item(Brief.Terms.room(f.c,room))
			sel.set_item_metadata(sel.item_count-1,room)
			if f.terminal_view.get(key,"")==room:sel.select(sel.item_count-1)
		pair.add_child(sel)
		selectors.append(sel)
	var trace:=func(_index):
		var ends:=[]
		for i in 2:
			var sel:=selectors[i]
			var room:String=sel.get_item_metadata(sel.selected) if sel.selected>0 else ""
			f.terminal_view["walk_"+str(i)]=room
			ends.append(room)
		if "" in ends or ends[0]==ends[1]:
			result.text="Choose two different rooms to estimate a walk."
			return
		var leg:=paths.route(ends[0],ends[1],false,GameState.inventory)
		if leg.is_empty():
			result.text="No open route with your current keys. The locks may have been different that night."
			return
		var names:=[]
		for room in leg.via:names.append("Corridor B" if room=="B" else Brief.Terms.room(f.c,room))
		result.text=" → ".join(names)+"\nAbout %d s   ·   %.1f m   ·   doors %d\nAt a walking pace on today's plan. Furniture and stops can add time."%[leg.seconds,leg.metres,leg.doors]
	for sel in selectors:
		sel.item_selected.connect(trace)
		sel.item_selected.connect(func(_i):edited.emit())
	box.add_child(pair)
	box.add_child(result)
	trace.call(-1)

func _minute_stamp(row:Array)->bool:
	return row.size()>8 and bool(row[8])

func _compare_times(rows:Array) -> void:
	var evening:=int(f.c.get("gen_version",0))==9
	var choices:=rows.filter(func(r:Array):return r[5]!="" and r[0]!=NOTIME and r[6]==-1)
	if choices.size()<2:return
	var toggle:=_ink_button("Compare original times   /   test a correction",18)
	_right.add_child(toggle)
	var box:=VBoxContainer.new()
	box.visible=f.terminal_view.get("comparing",false)
	_right.add_child(box)
	toggle.pressed.connect(func():
		box.visible=not box.visible
		f.terminal_view.comparing=box.visible)
	var beginner:=int(f.c.get("diff",f.c.get("level",0)))==0
	if beginner:box.add_child(_para("Choose the same event on two clocks. Use A as your reference and adjust B.",17,INK_BLUE))
	var pair:=HBoxContainer.new()
	pair.add_theme_constant_override("separation",12)
	box.add_child(pair)
	var selectors: Array[OptionButton]=[]
	var description:Array[Label]=[]
	for i in 2:
		var col:=VBoxContainer.new()
		col.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		pair.add_child(col)
		var select:=OptionButton.new()
		select.theme=_paper_theme()
		select.fit_to_longest_item=false
		select.clip_text=true
		select.add_item("Choose "+("A" if i==0 else "B")+"…")
		var key:="event_"+str(i)
		for r:Array in choices:
			var id:String=str(r[5])+"@"+str(r[0])+"@"+str(r[1])
			var stamp:=Clocks.on_paper(int(r[0]),not _minute_stamp(r)) if evening else NG.tstr(int(r[0]),true).replace(".",":")
			select.add_item(stamp+"  "+String(r[2]).left(19)+" · "+String(r[1]).left(29))
			select.set_item_metadata(select.item_count-1,id)
			if f.terminal_view.get(key,"")==id:select.select(select.item_count-1)
		col.add_child(select)
		selectors.append(select)
		var details:=_para("",18,INK)
		details.custom_minimum_size.x=80
		details.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		details.add_theme_color_override("font_color",INK)
		col.add_child(details)
		description.append(details)
	var line:=HBoxContainer.new()
	box.add_child(line)
	var adjust:=_para("Adjust B (seconds)",17,INK_BLUE)
	adjust.custom_minimum_size.x=120
	line.add_child(adjust)
	var change:=SpinBox.new()
	change.min_value=-3600
	change.max_value=3600
	change.value=f.terminal_view.get("delta_b",0)
	change.theme=_paper_theme()
	line.add_child(change)
	var result:=_para("",18,RED)
	result.add_theme_color_override("font_color",RED)
	result.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	box.add_child(result)
	var update:=func(_arg):
		result.text="Pick two observations of the same event."
		for i in 2:
			var sel:=selectors[i]
			description[i].text=""
			f.terminal_view["event_"+str(i)]=sel.get_item_metadata(sel.selected) if sel.selected>0 else ""
			if sel.selected>0:
				var entry:Array=choices[sel.selected-1]
				description[i].text="%s · %s\n%s"%[entry[2],entry[3],entry[1]]
		f.terminal_view.delta_b=change.value
		if selectors[0].selected>0 and selectors[1].selected>0:
			var a:int=choices[selectors[0].selected-1][0]
			var b:int=choices[selectors[1].selected-1][0]+int(change.value)
			result.text="Your hypothesis   ·   B %s   ·   B minus A: %+d s\nMatching times alone do not prove a connection."%[Clocks.shifted(b,0),b-a]
			var coarse_a:=evening and _minute_stamp(choices[selectors[0].selected-1])
			var coarse_b:=evening and _minute_stamp(choices[selectors[1].selected-1])
			if evening:
				var b_display:=Clocks.on_paper(b,true)
				if coarse_b:
					if b>=10800:b_display=b_display.trim_suffix("  ·  next day")
					b_display+=" – "+Clocks.on_paper(b+59,true)
				result.text="Adjusted B   ·   "+b_display+"\nB minus A   ·   "+Clocks.difference(a,b,coarse_a,coarse_b)
				result.text+="\nCheck the source before treating two events as one."
			if beginner and not coarse_a and not coarse_b:
				var correction:=a-int(choices[selectors[1].selected-1][0])
				result.text+="\nIf these are the same event, "+("add %d s to B."%correction if correction>0 else ("subtract %d s from B."%(-correction) if correction<0 else "no correction is needed."))
	if beginner:
		var align:=_ink_button("Align B to my pair",16)
		box.add_child(align)
		align.pressed.connect(func():
			if selectors[0].selected<1 or selectors[1].selected<1 or selectors[0].selected==selectors[1].selected:
				result.text="Choose two different records of one event."
				return
			if evening and (_minute_stamp(choices[selectors[0].selected-1]) or _minute_stamp(choices[selectors[1].selected-1])):
				result.text="A minute stamp cannot set a clock to the second. Use two precise readings or test a correction by hand."
				return
			change.value=clampi(int(choices[selectors[0].selected-1][0])-int(choices[selectors[1].selected-1][0]),-3600,3600)
			update.call(0))
	update.call(0)
	for select in selectors:select.item_selected.connect(func(i:int):update.call(i);edited.emit())
	change.value_changed.connect(func(value:float):update.call(value);edited.emit())
	if evening:_test_walk(box)
	if Career.level_number(int(_career.get("xp",0)))>=4:Clocks.layers(self,box,selectors,change)

func _photo_sheet(i:int) -> void:
	for child in _right.get_children():
		_right.remove_child(child)
		child.queue_free()
	var item:Dictionary=f.field_photos[i]
	if not Photos.belongs(item,f,Photos.account()):
		_right.add_child(_para("This photograph belongs to a different file.",18,RED))
		return
	_right.add_child(_heading("Field camera   /   %02d"%[i+1],32))
	_right.add_child(_para(item.get("room",""),20,INK_BLUE))
	var path:=preload("res://scripts/cases/scene_manifest.gd").photo_path(item.file)
	if path!="" and FileAccess.file_exists(path):
		var pic:=Image.load_from_file(path)
		if pic:
			var frame:=TextureRect.new()
			frame.texture=ImageTexture.create_from_image(pic)
			frame.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
			frame.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			frame.custom_minimum_size.y=348
			_right.add_child(frame)
			_frame_controls(item)
	else:_right.add_child(_para("This photograph is missing from this profile.",18,RED))
	_right.add_child(_para("Field note only. Attach the original record to support a finding.",17,INK_SOFT))
	var row:=HBoxContainer.new()
	_right.add_child(row)
	for step in [-1,1]:
		var move:=_ink_button("Previous" if step<0 else "Next",18)
		move.disabled=i+step<0 or i+step>=f.field_photos.size()
		move.pressed.connect(_photo_sheet.bind(i+step))
		row.add_child(move)
	var leave:=_ink_button("Back to records",18)
	leave.pressed.connect(_redraw)
	row.add_child(leave)


const Photos:=preload("res://scripts/cases/field_photo.gd")
func _frame_controls(item:Dictionary)->void:
	var p:=Career.load_profile()
	if Career.level_number(p.xp)<3 or item.get("format")!=1:return
	var w:Dictionary=f.inquiry.get_or_add("work",{})
	var box:Dictionary=w.get_or_add("frames",{}).get_or_add(item.room,{})
	_right.add_child(_para("Choose a viewfinder trace. Hold the camera in this room and press G to line it up by hand.",18,INK_BLUE))
	var bar:=HFlowContainer.new()
	_right.add_child(bar)
	for i in (2 if Career.fitted(p,"twin") else 1):
		var slot:=str(i)
		var saved:bool=box.get(slot,"")==item.file
		var button:=_ink_button(("Clear" if saved else "Set")+" frame "+"AB"[i]+"  ["+"GH"[i]+"]",18)
		bar.add_child(button)
		button.pressed.connect(func():
			if saved:box.erase(slot)
			else:box[slot]=item.file
			f.changed.emit()
			_photo_sheet(f.field_photos.find(item)))
	var alpha:=HSlider.new()
	alpha.min_value=.1
	alpha.max_value=.8
	alpha.step=.05
	alpha.value=box.get("opacity",.35)
	alpha.custom_minimum_size=Vector2(170,32)
	bar.add_child(alpha)
	var status:=_para("Opacity %d%%"%roundi(alpha.value*100),18,INK_BLUE)
	bar.add_child(status)
	alpha.value_changed.connect(func(v):
		box.opacity=v
		status.text="Opacity %d%%"%roundi(v*100)
		f.changed.emit())

## Build the notebook solely from collected public records. Never reveal the
## private shift simulation or silently correct the recorder's clock.
func _shift_entries(pid:String)->void:
	var rows:=preload("res://scripts/cases/night_history.gd").public_rows(f,pid)
	if rows.is_empty():return
	_right.add_child(_heading("On file",22))
	_right.add_child(_para("Times as recorded. B is the tape clock. Gaps are unknown.",16,INK_SOFT))
	var notes:Dictionary=f.inquiry.get_or_add("source_notes",{})
	for row in rows:
		var record:String=row[1]
		var key:=pid+"/"+record
		var line:=_ink_button(row[2],16)
		line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		line.pressed.connect(func():_open_record(pid,record))
		_right.add_child(line)
		var bar:=HBoxContainer.new()
		_right.add_child(bar)
		for label in ["Claim","Confirmed","Doubt"]:
			var tag:=_ink_button(label,15)
			tag.toggle_mode=true
			tag.button_pressed=notes.get(key,"")==label
			tag.pressed.connect(func():
				if f.result.is_empty():
					if notes.get(key)==label:notes.erase(key)
					else:notes[key]=label
					f.changed.emit()
					_redraw())
			bar.add_child(tag)
