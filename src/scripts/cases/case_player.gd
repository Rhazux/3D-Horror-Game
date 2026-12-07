class_name CasePlayer
extends Control
## Archivní přehrávač AP-2. Základní: přehrát, ručně procházet (±1 s, ±10 s, posuvník),
## odečítat hodiny záznamu a zapsat pozorování na časovou osu. Vylepšený (profil):
## úsek A–B ve smyčce a druhý záznam vedle. Přístroj nic nevyhodnocuje – jen ukazuje.

signal closed

const P := preload("res://scripts/cases/case_paper_ui.gd")
const NG := preload("res://scripts/cases/nc_generator.gd")
const MON_BG := Color(0.03, 0.06, 0.05)
const MON_FG := Color(0.62, 0.95, 0.72)

var f
var upgraded := false
var _decks: Array = []      # [{id, t, playing, speed, a, b, loop, ui:{...}}]
var _list: VBoxContainer
var _decks_box: HBoxContainer
var _show_sound := true


func setup(case_file, is_upgraded: bool) -> void:
	f = case_file
	upgraded = is_upgraded


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	hide()


func recordings() -> Array:
	return f.display_evidence().filter(func(e: Dictionary) -> bool: return e.has("recording"))


func open_player(focus := "") -> void:
	_show_sound = GameState.subtitles
	_build()
	var recs := recordings()
	if focus == "" and not recs.is_empty():
		focus = recs[0]["id"]
	if focus != "":
		_load_deck(0, focus)
	show()


func _build() -> void:
	for ch in get_children():
		remove_child(ch)
		ch.queue_free()
	_decks.clear()
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.02, 0.02, 0.92)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, 50)
	add_child(m)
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
	_list.add_child(P.lbl(tr("deck.list"), 20, Color("#c8bfa8"), "type"))
	var recs := recordings()
	if recs.is_empty():
		_list.add_child(P.lbl(tr("deck.empty"), 18, Color("#c8bfa8"), "italic", true))
	for e: Dictionary in recs:
		var row := HBoxContainer.new()
		var b := _btn(String(e["title"]))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void: _load_deck(0, e["id"]))
		row.add_child(b)
		if upgraded:
			var b2 := _btn("▶ 2")
			b2.tooltip_text = tr("deck.second")
			b2.pressed.connect(func() -> void: _load_deck(1, e["id"]))
			row.add_child(b2)
		_list.add_child(row)
	if not upgraded:
		_list.add_child(P.lbl(tr("deck.upgrade_hint"), 16, Color("#8c836f"), "italic", true))
	_decks_box = HBoxContainer.new()
	_decks_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_decks_box.add_theme_constant_override("separation", 14)
	body.add_child(_decks_box)


func _btn(t: String) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_override("font", P.font("type"))
	b.add_theme_font_size_override("font_size", P.sz(17))
	return b


func _load_deck(i: int, id: String) -> void:
	if i == 1 and not upgraded:
		return
	while _decks.size() <= i:
		_decks.append({})
	var e: Dictionary = f.display_ev(id)
	var d := {"id": id, "t": 0.0, "playing": false, "speed": 1.0, "a": -1.0, "b": -1.0, "loop": false, "rec": e["recording"], "title": e["title"],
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
	col.add_child(P.lbl(tr("deck.device") % [d["rec"]["device"], d["rec"]["clock"]], 15, Color("#a89f88"), "italic", true))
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
	state.add_theme_font_size_override("font_size", P.sz(19))
	state.add_theme_color_override("font_color", MON_FG)
	state.custom_minimum_size = Vector2(300, 150)
	mv.add_child(state)
	ui["state"] = state
	var snd := Label.new()
	snd.add_theme_font_size_override("font_size", P.sz(17))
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
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 6)
	var note := _btn(tr("deck.log"))
	note.pressed.connect(func() -> void:
		f.timeline_notes.append({"recording_id": d.id, "t": _clock_val(d), "text": "%s: %s (odečteno z přehrávače)" % [d["title"], _clock(d)], "source": "pozorování", "precision": "hodiny záznamu, posun neověřen"})
		f.changed.emit()
		(ui["sound"] as Label).text = tr("deck.added") + _clock(d))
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
	col.add_child(row2)
	var ab := P.lbl("", 15, Color("#a89f88"), "type")
	col.add_child(ab)
	ui["ab"] = ab
	return ui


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


func bookmark() -> Array:
	var saved:Array=[]
	for track:Dictionary in _decks:
		if track.is_empty():continue
		saved.append({"id":track.id,"t":track.t,"a":track.a,"b":track.b,"loop":track.loop})
	return saved

func restore_bookmark(saved:Array,focus:String) -> void:
	if saved.is_empty() or saved[0].get("id","")!=focus:return
	for i in mini(saved.size(),2 if upgraded else 1):
		var item:Dictionary=saved[i]
		var id:String=item.get("id","")
		if f.display_ev(id).is_empty():continue
		if i>0:_load_deck(i,id)
		var track:Dictionary=_decks[i]
		var length:float=track.rec.length
		track.t=clampf(float(item.get("t",0)),0,length)
		track.a=clampf(float(item.get("a",-1)),-1,length)
		track.b=clampf(float(item.get("b",-1)),-1,length)
		track.loop=upgraded and item.get("loop",false) and track.a>=0 and track.b>track.a
		_refresh(track)

func close_player() -> void:
	hide()
	for d: Dictionary in _decks:
		if not d.is_empty():
			_cancel_cues(d)
			d["playing"] = false
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")):
		get_viewport().set_input_as_handled()
		close_player()
