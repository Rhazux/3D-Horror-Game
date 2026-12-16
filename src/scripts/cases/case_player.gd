class_name CasePlayer
extends Control
## Archivní přehrávač AP-2. Základní: přehrát, ručně procházet (±1 s, ±10 s, posuvník),
## odečítat hodiny záznamu a zapsat pozorování na časovou osu. Vylepšený (profil):
## úsek A–B ve smyčce a druhý záznam vedle. Přístroj nic nevyhodnocuje – jen ukazuje.

signal closed

const P := preload("res://scripts/cases/case_paper_ui.gd")
const NG := preload("res://scripts/cases/nc_generator.gd")
const MON_BG := Color(0.03, 0.06, 0.05)
const MON_FG := Color(0.74, 1.0, 0.82)

var f
var upgraded := false
var _decks: Array = []      # [{id, t, playing, speed, a, b, loop, ui:{...}}]
var _list: VBoxContainer
var _decks_box: HBoxContainer
var _show_sound := true
var _shell
var _layout:MarginContainer
var conversation

func voiced(id:String)->bool:
	return not id.is_empty() and f.ev(id).get("recording",{}).get("kind","")=="dialogue"

func _fit_shell()->void:
	if is_instance_valid(_shell) and is_instance_valid(_layout):_shell.fit_to(size,_layout,true)


func setup(case_file, is_upgraded: bool) -> void:
	f = case_file
	upgraded = is_upgraded


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(_fit_shell)
	hide()


func recordings() -> Array:
	return f.display_evidence().filter(func(e: Dictionary) -> bool: return e.has("recording"))


# Prepare only the display hardware at load time. No case data is opened.
func warm_hardware() -> void:
	if not is_instance_valid(_shell):
		_mount_shell()
		# Prime the actual deck controls, symbol fallback and clock glyphs
		# under the loading cover. The inert panel never gets a case id.
		var old_mouse := mouse_behavior_recursive
		var old_focus := focus_behavior_recursive
		mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
		focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
		set_process_input(false)
		_build()
		var panel := _deck_ui(0, {"title":"AP-2", "rec":{"device":"AP-2","clock":"", "length":1.0}})
		panel.clock.text = "0123456789:  ▶  ❚❚"
		panel.state.text = "ABCDEFGHIJKLMNOPQRSTUVWXYZ\nabcdefghijklmnopqrstuvwxyz 0123456789"
		show()
		await get_tree().process_frame
		hide()
		set_process_input(true)
		mouse_behavior_recursive = old_mouse
		focus_behavior_recursive = old_focus


func _mount_shell() -> void:
	_shell=preload("res://scripts/cases/field_terminal_shell.gd").new()
	_shell.recorder=true
	_shell.dual_deck=upgraded
	add_child(_shell)


var _preparing := 0
var _ready_id := ""

func cancel_prepare() -> void:
	_preparing += 1
	_ready_id = ""


# Spend two different frames of the existing lift on layout and deck UI.
# No inventory, read flags, clock, playback or save changes before collection.
func prepare_lift(id: String) -> void:
	cancel_prepare()
	if voiced(id):return
	var token := _preparing
	await get_tree().process_frame
	if token != _preparing or visible: return
	_show_sound = GameState.subtitles
	_build(id)
	await get_tree().process_frame
	if token != _preparing or visible: return
	_load_deck(0, id, false)
	_ready_id = id


func open_player(focus := "") -> void:
	if focus=="" and not recordings().is_empty():focus=recordings()[0].id
	if voiced(focus) and f.has(focus):
		cancel_prepare()
		f.mark_read(focus)
		_build(focus)
		show()
		return
	var use_ready: bool = focus != "" and _ready_id == focus and f.has(focus) and _show_sound == GameState.subtitles
	cancel_prepare()
	if use_ready:
		f.mark_read(focus)
		_fit_shell()
		show()
		return
	_show_sound = GameState.subtitles
	_build()
	var recs := recordings()
	if focus == "" and not recs.is_empty():
		focus = recs[0]["id"]
	if focus != "":
		_load_deck(0, focus)
	show()


func _build(incoming := "") -> void:
	if is_instance_valid(conversation):conversation.shutdown()
	conversation=null
	for old in _decks:
		if not old.is_empty():_cancel_cues(old)
	for ch in get_children():
		if ch==_shell:continue
		remove_child(ch)
		ch.queue_free()
	_decks.clear()
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.02, 0.02, 0.92)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	move_child(shade,0)
	if not is_instance_valid(_shell):
		_mount_shell()
	var m := MarginContainer.new()
	_layout=m
	for side: String in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, 9)
	add_child(m)
	if voiced(incoming):
		var face:=P.panel(Color("#1f2c27"),Color("#7f775b"),12)
		m.add_child(face)
		conversation=preload("res://scripts/cases/ap2_dialogue.gd").new()
		face.add_child(conversation)
		conversation.setup(f,incoming,self)
		_fit_shell()
		return
	var pan := P.panel(Color("#2a2620"), Color("#5a5040"), 18)
	m.add_child(pan)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	pan.add_child(root)
	var head := HBoxContainer.new()
	var title := P.lbl(tr("deck.title") + (tr("deck.upgrade") if upgraded else tr("deck.basic")), 30, Color("#e8dfc8"), "title")
	head.add_child(title)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(sp)
	var cb := CheckBox.new()
	cb.text = tr("deck.captions")
	cb.button_pressed = _show_sound
	cb.add_theme_color_override("font_color", Color("#e8dfc8"))
	cb.toggled.connect(func(v: bool) -> void: _show_sound = v)
	head.add_child(cb)
	var close := _btn(tr("deck.close"))
	close.add_theme_color_override("font_color", Color("#ffdf99"))
	close.custom_minimum_size = Vector2(142,48)
	close.pressed.connect(close_player)
	head.add_child(close)
	root.add_child(head)
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 14)
	root.add_child(body)
	_list = VBoxContainer.new()
	_list.custom_minimum_size = Vector2(300, 0)
	body.add_child(_list)
	_list.add_child(P.lbl(tr("deck.list"), 20, Color("#f0e5cc"), "type"))
	var recs := recordings()
	if not incoming.is_empty() and not f.has(incoming):
		recs.append(f.display_ev(incoming))
	if recs.is_empty():
		_list.add_child(P.lbl(tr("deck.empty"), 18, Color("#f0e5cc"), "semi", true))
	for e: Dictionary in recs:
		var row := HBoxContainer.new()
		var b := _btn(String(e["title"]))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.pressed.connect(func() -> void: _load_deck(0, e["id"]))
		row.add_child(b)
		if upgraded:
			var b2 := _btn("▶ 2")
			b2.tooltip_text = tr("deck.second")
			b2.pressed.connect(func() -> void: _load_deck(1, e["id"]))
			row.add_child(b2)
		_list.add_child(row)
	if not upgraded:
		_list.add_child(P.lbl(tr("deck.upgrade_hint"), 18, Color("#dbcdb2"), "semi", true))
	_decks_box = HBoxContainer.new()
	_decks_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_decks_box.add_theme_constant_override("separation", 14)
	body.add_child(_decks_box)
	_fit_shell()


func _btn(t: String) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_override("font", preload("res://assets/fonts/LiberationSans-Bold.ttf"))
	b.add_theme_font_size_override("font_size", P.sz(18))
	return b


# Playback boundaries are not clock evidence. Offset only the empty lead-in.
# Always keep the absolute timestamp of every event and timeline note.
func _playback_copy(id: String, recording: Dictionary) -> Dictionary:
	if not f.is_v3() or id not in ["zaznam_mista", "zaznam_recepce"]: return recording
	var rec := recording.duplicate(true)
	var leader := (81 if id == "zaznam_mista" else 14) + absi(hash(str(f.c.get("code", "")) + id)) % 53
	rec.start = int(rec.start) - leader
	rec.length = int(rec.length) + leader
	for event: Dictionary in rec.events: event.t = int(event.t) + leader
	return rec

func _next_change(d: Dictionary) -> void:
	var target := INF
	var first := INF
	for event: Dictionary in d.rec.events:
		var t := float(event.t)
		first = minf(first, t)
		if t > float(d.t) + .1: target = minf(target, t)
	if first == INF: return
	if target == INF: target = first
	_cancel_cues(d)
	d.playing = false
	d.t = target
	if upgraded and d.loop:
		d.loop = false
		d.ui.repeat_button.set_pressed_no_signal(false)
	_cross(d, target, target, true)
	_refresh(d)

func _load_deck(i: int, id: String, mark := true) -> void:
	if voiced(id):
		open_player(id)
		return
	if i == 1 and not upgraded:
		return
	while _decks.size() <= i:
		_decks.append({})
	var e: Dictionary = f.display_ev(id)
	if mark: f.mark_read(id)
	var d := {"id": id, "t": 0.0, "playing": false, "speed": 1.0, "a": -1.0, "b": -1.0, "loop": false, "rec": _playback_copy(id, e["recording"]), "title": e["title"],
		"flash": 0.0, "cue_epoch": 0, "dark": 0}
	if not _decks[i].is_empty() and _decks[i].has("ui"):
		(_decks[i]["ui"]["root"] as Control).queue_free()
	_decks[i] = d
	d["ui"] = _deck_ui(i, d)
	_refresh(d)


func _deck_ui(i: int, d: Dictionary) -> Dictionary:
	var ui := {}
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 8)
	_decks_box.add_child(col)
	ui["root"] = col
	var cue := AudioStreamPlayer.new()
	cue.bus = "SFX"
	cue.volume_db = -12.0
	col.add_child(cue)
	ui["cue"] = cue
	col.add_child(P.lbl(tr("deck.track") % [i + 1, d["title"]], 18, Color("#e8dfc8"), "type", true))
	col.add_child(P.lbl(tr("deck.device") % [d["rec"]["device"], d["rec"]["clock"]], 18, Color("#e0d6bd"), "semi", true))
	var mon := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = MON_BG
	sb.border_color = Color("#5a5040")
	sb.set_border_width_all(6)
	sb.set_content_margin_all(18)
	mon.add_theme_stylebox_override("panel", sb)
	mon.custom_minimum_size = Vector2(0, 300)
	col.add_child(mon)
	ui["mon_sb"] = sb
	var mv := VBoxContainer.new()
	mon.add_child(mv)
	var clock := Label.new()
	clock.add_theme_font_override("font", load("res://assets/fonts/LiberationMono-Regular.ttf"))
	clock.add_theme_font_size_override("font_size", P.sz(40))
	clock.add_theme_color_override("font_color", MON_FG)
	mv.add_child(clock)
	ui["clock"] = clock
	var state := Label.new()
	state.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	state.add_theme_font_override("font", load("res://assets/fonts/LiberationMono-Regular.ttf"))
	state.add_theme_font_size_override("font_size", P.sz(21))
	state.add_theme_color_override("font_color", MON_FG)
	state.custom_minimum_size = Vector2(300, 150)
	mv.add_child(state)
	ui["state"] = state
	var snd := Label.new()
	snd.add_theme_font_size_override("font_size", P.sz(18))
	snd.add_theme_color_override("font_color", Color("#ffd28a"))
	mv.add_child(snd)
	ui["sound"] = snd
	var slider := HSlider.new()
	slider.min_value = 0
	slider.max_value = float(d["rec"]["length"])
	slider.step = 1
	slider.value_changed.connect(func(v: float) -> void:
		if absf(v - float(d["t"])) > 0.5:
			_cancel_cues(d)
			d["t"] = v
			_refresh(d))
	col.add_child(slider)
	ui["slider"] = slider
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	for a: Array in [["−10 s", -10.0], ["−1 s", -1.0], ["▶ / ❚❚", 0.0], ["+1 s", 1.0], ["+10 s", 10.0]]:
		var b := _btn(a[0])
		var step: float = a[1]
		b.pressed.connect(func() -> void:
			_cancel_cues(d)
			if step == 0.0:
				d["playing"] = not d["playing"]
			else:
				d["playing"] = false
				d["t"] = clampf(float(d["t"]) + step, 0.0, float(d["rec"]["length"]))
				_cross(d, float(d["t"]) - step, float(d["t"]))
			_refresh(d))
		row.add_child(b)
	var spd := OptionButton.new()
	for s: Array in [["1×", 1.0], ["8×", 8.0], ["30×", 30.0]]:
		spd.add_item(s[0])
		spd.set_item_metadata(spd.item_count - 1, s[1])
	spd.item_selected.connect(func(ix: int) -> void: d["speed"] = float(spd.get_item_metadata(ix)))
	row.add_child(spd)
	col.add_child(row)
	var row2 := HFlowContainer.new()
	row2.add_theme_constant_override("h_separation", 6)
	var note := _btn(tr("deck.log"))
	note.pressed.connect(func() -> void:
		if not f.timeline_notes.any(func(entry: Dictionary) -> bool: return entry.get("recording_id","") == d.id and int(entry.get("t",-1)) == _clock_val(d)):
			f.timeline_notes.append({"recording_id": d.id, "t": _clock_val(d), "text": "%s · %s" % [d.title, _clock(d)], "source": "Observation", "precision": "Recorder clock, offset unverified"})
		f.changed.emit()
		(ui["sound"] as Label).text = tr("deck.added") + _clock(d)
		_refresh_notes())
	var next := _btn("Next change")
	next.tooltip_text = "Pause at the next change in sound or picture. Compare the same event on both tapes."
	next.pressed.connect(_next_change.bind(d))
	row2.add_child(next)
	row2.add_child(note)
	if upgraded:
		var ba := _btn(tr("deck.start"))
		ba.pressed.connect(func() -> void:
			d["a"] = float(d["t"])
			_refresh(d))
		var bb := _btn(tr("deck.end"))
		bb.pressed.connect(func() -> void:
			d["b"] = float(d["t"])
			_refresh(d))
		var bl := _btn(tr("deck.repeat"))
		ui["repeat_button"] = bl
		bl.toggle_mode = true
		bl.toggled.connect(func(v: bool) -> void:
			_cancel_cues(d)
			d["loop"] = v
			if v and float(d["a"]) >= 0:
				d["t"] = float(d["a"])
				d["playing"] = true
				_cross(d, d.a, d.a, true)
			_refresh(d))
		row2.add_child(ba)
		row2.add_child(bb)
		row2.add_child(bl)
	_marks(d,row2)
	col.add_child(row2)
	var ab := P.lbl("", 18, Color("#e0d6bd"), "type")
	col.add_child(ab)
	ui["ab"] = ab
	var marked := P.lbl(_marked_times(),17,Color("#e8dfc8"),"semi",true)
	col.add_child(marked)
	ui["marked"] = marked
	return ui

func _marked_times() -> String:
	var latest := {}
	for entry: Dictionary in f.timeline_notes:
		if entry.has("recording_id") and entry.has("t"): latest[entry.recording_id] = int(entry.t)
	var lines := PackedStringArray()
	for id: String in latest:
		if f.has(id): lines.append("%s   %s" % [NG.tstr(latest[id],true).replace(".",":"),f.display_ev(id).title])
	if lines.is_empty(): return "Tape starts are unrelated. Find the same event on both tapes and log each clock."
	return "Last time logged per tape  /  Check that the events match.\n" + "\n".join(lines)

func _refresh_notes() -> void:
	for deck: Dictionary in _decks:
		if deck.has("ui"): deck.ui.marked.text = _marked_times()


func _clock_val(d: Dictionary) -> int:
	return int(d["rec"]["start"]) + int(float(d["t"]))


func _clock(d: Dictionary) -> String:
	return NG.tstr(_clock_val(d), true).replace(".", ":")


## Stav obrazu v daném čase: poslední „set“ hodnoty a poslední událost do 20 s zpět.
func _refresh(d: Dictionary) -> void:
	if not d.has("ui") or not is_instance_valid(d["ui"].get("clock")):
		return
	var ui: Dictionary = d["ui"]
	var t := float(d["t"])
	(ui["clock"] as Label).text = "%s  %s" % [_clock(d), "▶" if d["playing"] else "❚❚"]
	var state := {}
	var last := ""
	var dark := 0
	var dark_text := ""
	for e: Dictionary in d["rec"]["events"]:
		if float(e["t"]) <= t:
			for k: String in e.get("set", {}):
				state[k] = e["set"][k]
			if t - float(e["t"]) < 20.0:
				last = e["text"]
			if int(e.get("flicker", 0)) > 0 and t - float(e["t"]) < 1.0:
				dark = int(e["flicker"])
				dark_text = e["text"]
	var lines := []
	for k: String in state:
		lines.append("%s: %s" % [k, state[k]])
	if dark > 0:
		lines.append("[ %s ]" % dark_text)
	elif last != "":
		lines.append(last)
	else:
		lines.append(tr("deck.still"))
	(ui["state"] as Label).text = "\n".join(lines)
	(ui["mon_sb"] as StyleBoxFlat).bg_color = Color(0, 0, 0) if (dark > 0 or float(d["flash"]) > 0.0) else MON_BG
	(ui["slider"] as HSlider).set_value_no_signal(t)
	if upgraded:
		(ui["ab"] as Label).text = "A %s · B %s%s" % [
			NG.tstr(int(d["rec"]["start"]) + int(d["a"]), true) if float(d["a"]) >= 0 else "—",
			NG.tstr(int(d["rec"]["start"]) + int(d["b"]), true) if float(d["b"]) >= 0 else "—", tr("deck.repeating") if d["loop"] else ""]


## Události, přes které hlava prošla: výpadek obrazu, zvuk (a jeho text, je-li zapnutý).
func _cancel_cues(d: Dictionary) -> void:
	d.cue_epoch += 1
	d.flash = 0.0
	if d.has("ui") and is_instance_valid(d.ui.sound):
		d.ui.sound.text = ""
		d.ui.cue.stop()

func _cue_active(d: Dictionary, epoch: int) -> bool:
	return visible and int(d.cue_epoch) == epoch and is_instance_valid(d.ui.root) and not d.ui.root.is_queued_for_deletion()

func _second_click(d: Dictionary, epoch: int) -> void:
	if _cue_active(d, epoch):
		d.ui.cue.play()

func _cross(d: Dictionary, t0: float, t1: float, include_start := false) -> void:
	for e: Dictionary in d["rec"]["events"]:
		var te := float(e["t"])
		if (te > t0 or (include_start and te == t0)) and te <= t1:
			var n := int(e.get("flicker", 0))
			if n > 0:
				_blink(d, n)
			if e.has("sound"):
				var s: String = e["sound"]
				var cue: AudioStreamPlayer = d.ui.cue
				var common: bool = e.get("common", false)
				cue.stream = GameState.sound("switchboard_double_relay" if common else "light_on")
				cue.play()
				if s == "rele2" and not common:
					get_tree().create_timer(0.25, true).timeout.connect(_second_click.bind(d, int(d.cue_epoch)))
				if _show_sound:
					var cap := tr("deck.clicks") if s == "rele2" else tr("deck.click")
					if e.get("common", false):
						cap = tr("deck.buzz")
					(d["ui"]["sound"] as Label).text = "[%s · %s]" % [cap, NG.tstr(int(d.rec.start) + int(te), true).replace(".", ":")]


func _blink(d: Dictionary, n: int) -> void:
	for k in n:
		get_tree().create_timer(0.5 * k, true).timeout.connect(_flash_frame.bind(d, int(d.cue_epoch)))

func _flash_frame(d: Dictionary, epoch: int) -> void:
	if _cue_active(d, epoch):
		d.flash = 0.18
		_refresh(d)


func _process(delta: float) -> void:
	if not visible:
		return
	for d: Dictionary in _decks:
		if d.is_empty():
			continue
		if float(d["flash"]) > 0.0:
			d["flash"] = maxf(0.0, float(d["flash"]) - delta)
			_refresh(d)
		if not d["playing"]:
			continue
		var t0 := float(d["t"])
		var t1 := t0 + delta * float(d["speed"])
		var looping: bool = d.loop and float(d.a) >= 0.0 and float(d.b) > float(d.a)
		if looping and t1 > float(d.b):
			_cross(d, t0, d.b)
			var span := float(d.b) - float(d.a)
			t1 = float(d.a) + fposmod(t1 - float(d.b), span)
			_cross(d, d.a, t1, true)
		else:
			t1 = minf(t1, float(d.rec.length))
			_cross(d, t0, t1)
			if not looping and t1 >= float(d.rec.length):
				d.playing = false
		d["t"] = t1
		_refresh(d)


func close_player() -> void:
	if not visible: return
	if is_instance_valid(conversation):conversation.shutdown()
	hide()
	for d: Dictionary in _decks:
		if not d.is_empty():
			_cancel_cues(d)
			d["playing"] = false
	closed.emit()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree(): return
	# Consume pause before the field menu, including when a deck button has focus.
	if event.is_action_pressed("ui_cancel", true) or event.is_action_pressed("pause", true):
		get_viewport().set_input_as_handled()
		return
	if get_viewport().gui_get_focus_owner() is LineEdit:
		if event.is_action_pressed("ui_accept"):
			get_viewport().set_input_as_handled()
			get_viewport().gui_release_focus()
		return
	if event is InputEventKey and event.pressed and (event.keycode == KEY_X or event.physical_keycode == KEY_X):
		if event.ctrl_pressed or event.alt_pressed or event.meta_pressed: return
		get_viewport().set_input_as_handled()
		if not event.echo: close_player()


func _marks(d:Dictionary,row:Container)->void:
	var wallet:=Career.load_profile()
	var cue:=Career.fitted(wallet,"cue")
	var level:=Career.level_number(int(wallet.xp))
	if not cue and level<12:return
	var w:Dictionary=f.inquiry.get_or_add("work",{}).get_or_add("audio",{}).get_or_add(d.id,{})
	if cue:
		for i in 3:
			var id:=str(i)
			var mark:=_btn("Cue %d"%[i+1] if id in w else "Set %d"%[i+1])
			row.add_child(mark)
			mark.pressed.connect(func():
				if id in w:
					_cancel_cues(d)
					d.t=clampf(float(w[id]),0.,float(d.rec.length))
					d.playing=false
					_refresh(d)
				else:
					w[id]=d.t
					mark.text="Cue %d"%[i+1]
					f.changed.emit())
		var clear:=_btn("Clear cues")
		row.add_child(clear)
		clear.pressed.connect(func():
			for i in 3:w.erase(str(i))
			f.changed.emit()
			_load_deck(_decks.find(d),d.id,false))
	if level<12:return
	var clips:Array=w.get_or_add("clips",[])
	var slot:=OptionButton.new()
	var slots:=5 if Career.fitted(wallet,"splice") else 1
	for i in slots:slot.add_item("Clip %d"%[i+1])
	if slots>1:row.add_child(slot)
	else:slot.free()
	var store:=_btn("Keep A–B")
	row.add_child(store)
	store.pressed.connect(func():
		if d.a<0 or d.b<=d.a:
			d.ui.sound.text="Set a start and a later end first."
			return
		var ix:=slot.selected if slots>1 else 0
		while clips.size()<=ix:clips.append({})
		clips[ix]={"from":d.a,"to":d.b,"id":d.id}
		var stamp:=int(_clock_val(d)-int(d.t)+int(d.a))
		var note:={"recording_id":d.id,"t":stamp,"source":"AP-2   /   Clip %d"%(ix+1),"precision":"Working cut","text":"%s   /   %.1f–%.1f s"%[d.title,d.a,d.b],"clip":ix}
		var old:int=f.timeline_notes.find_custom(func(n):return n.get("recording_id","")==d.id and n.get("clip",-1)==ix)
		if old<0:f.timeline_notes.append(note)
		else:f.timeline_notes[old]=note
		_refresh_notes()
		f.changed.emit())
	var go:=_btn("Load clip")
	row.add_child(go)
	go.pressed.connect(func():
		var ix:=slot.selected if slots>1 else 0
		if ix>=clips.size() or clips[ix].is_empty():return
		_cancel_cues(d)
		d.a=clips[ix].from
		d.b=clips[ix].to
		d.t=d.a
		d.playing=false
		_refresh(d))
	var both:=_btn("Play aligned")
	row.add_child(both)
	both.pressed.connect(func():
		for deck in _decks:
			if deck.is_empty():continue
			_cancel_cues(deck)
			deck.speed=1.
			deck.playing=true
			if deck.a>=0 and deck.b>deck.a:
				deck.t=deck.a
				deck.loop=true
				deck.ui.repeat_button.set_pressed_no_signal(true)
			_cross(deck,deck.t,deck.t,true)
			_refresh(deck))
