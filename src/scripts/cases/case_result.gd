class_name CaseResult
extends Control
## Výsledek odevzdaného protokolu. Stejná obrazovka se otevírá po odchodu z nemocnice
## i z archivu. Obsahuje rozuzlení – je to spoiler.

signal action(act: String)   # novy / menu / zpet

const P := preload("res://scripts/cases/case_paper_ui.gd")
const STATE_COL := {"Správně doloženo": Color("#1e5a3c"), "Správně, chybí opora": Color("#8a5a12"), "Chybný závěr": Color("#a3241c"), "Bez odpovědi": Color("#5b5246")}
const STATUS_TXT := {"cited": ["✔", "nalezeno a přiloženo"], "found": ["◐", "nalezeno, nepřiloženo"], "missed": ["✗", "nenalezeno"]}

var _scroll: ScrollContainer
var _box: VBoxContainer
var _first_btn: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP


## r = výsledek z CaseFile.grade(); meta = {title, code, attempt_no, pav_name}; from_archive mění tlačítka.
func show_result(r: Dictionary, meta: Dictionary, from_archive := false, note := "") -> void:
	for ch in get_children():
		remove_child(ch)
		ch.queue_free()
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.03, 0.03, 0.94)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 160)
	for side: String in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 40)
	add_child(margin)
	var pan := P.panel(P.PAPER, P.INK, 0)
	margin.add_child(pan)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pan.add_child(_scroll)
	var inner := MarginContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side: String in ["left", "right", "top", "bottom"]:
		inner.add_theme_constant_override("margin_" + side, 44)
	_scroll.add_child(inner)
	_box = VBoxContainer.new()
	_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_box.add_theme_constant_override("separation", 14)
	inner.add_child(_box)
	_header(r, meta)
	if note != "":
		_box.add_child(P.lbl(note, 22, P.RED, "semi", true))
	for d: Dictionary in r.get("dims", []):
		_dim(d)
	_box.add_child(P.rule())
	_reconstruction(r)
	_box.add_child(P.rule())
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	var acts := [["zpet", "Zpět do archivu"]] if from_archive else [["novy", "Nový případ"], ["menu", "Hlavní menu"]]
	_first_btn = null
	for a: Array in acts:
		var b := P.button(a[1], 26, a[0] == "novy")
		var act: String = a[0]
		b.pressed.connect(func() -> void: action.emit(act))
		row.add_child(b)
		if _first_btn == null:
			_first_btn = b
	_box.add_child(row)
	show()
	_first_btn.call_deferred("grab_focus")


func _header(r: Dictionary, meta: Dictionary) -> void:
	_box.add_child(P.lbl("VÝSLEDEK SPISU · OBSAHUJE ROZUZLENÍ", 18, P.RED, "type"))
	_box.add_child(P.lbl(String(meta.get("title", "")).to_upper(), 50, P.INK, "title"))
	var sub := "Spis %s" % meta.get("code", "")
	if int(meta.get("attempt_no", 0)) > 0:
		sub += " · pokus %d" % int(meta["attempt_no"])
	if String(meta.get("pav_name", "")) != "":
		sub += " · " + String(meta["pav_name"])
	sub += " · odevzdáno " + String(r.get("date", "")).left(16).replace("T", " ")
	_box.add_child(P.lbl(sub, 20, P.INK_SOFT, "type"))
	var ok := int(r.get("ok", 0))
	var of := int(r.get("of", 4))
	if r.has("verdict"):
		_box.add_child(P.lbl(String(r["verdict"]).to_upper(), 40, P.GREEN if r["verdict"] == "Doložené obvinění" else P.RED, "title"))
		_box.add_child(P.lbl("Hledaná osoba: %s" % r.get("culprit", ""), 28, P.INK, "semi"))
	var verdict := ("Všechny odpovědi (%d) jsou správné a doložené." % of) if ok == of else "Doloženo %d z %d odpovědí." % [ok, of]
	_box.add_child(P.lbl(verdict, 30, P.GREEN if ok == of else P.INK, "semi"))
	_box.add_child(P.lbl("Nalezeno %d z %d podkladů · přiloženo %d · vyplněno %d z %d odpovědí" % [int(r.get("found", 0)), int(r.get("total", 0)),
		(r.get("support", []) as Array).size(), int(r.get("answered", 0)), of], 20, P.INK_SOFT, "type"))
	var sup: Array = r.get("support", [])
	_box.add_child(P.lbl("Přiložil/a jsi: " + (", ".join(sup.map(func(x: String) -> String: return "„%s“" % x)) if not sup.is_empty() else "nic"), 20, P.INK_SOFT, "body", true))
	_box.add_child(P.rule())


func _dim(d: Dictionary) -> void:
	var st: String = d["state"]
	var col: Color = STATE_COL.get(st, P.INK)
	var pan := P.panel(Color(P.PAPER_DARK, 0.55), col, 18, 2)
	_box.add_child(pan)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	pan.add_child(v)
	var head := HBoxContainer.new()
	head.add_child(P.lbl(String(d["name"]).to_upper(), 28, P.INK, "title"))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(sp)
	head.add_child(P.lbl(st.to_upper(), 24, col, "title"))
	v.add_child(head)
	var ans := "Tvoje odpověď: " + String(d["answer_text"])
	if st != "Správně doloženo" and st != "Správně, chybí opora":
		ans += "   ·   Správně: " + String(d["truth_text"])
	v.add_child(P.lbl(ans, 24, P.INK, "semi", true))
	if String(d.get("proves", "")) != "" and st != "Bez odpovědi":
		v.add_child(P.lbl(String(d["proves"]), 20, P.INK_SOFT, "italic", true))
	v.add_child(P.lbl(String(d["why"]), 22, P.INK_BLUE, "body", true))
	var dec: Array = d.get("decisive", [])
	if dec.is_empty():
		return
	var tog := P.button("Rozhodující podklady (%d) ▸" % dec.size(), 18)
	v.add_child(tog)
	var list := VBoxContainer.new()
	list.visible = st != "Správně doloženo"   # u mezery ukaž rovnou, co chybělo a kde to leželo
	tog.text = "Rozhodující podklady (%d) %s" % [dec.size(), "▾" if list.visible else "▸"]
	list.add_theme_constant_override("separation", 6)
	v.add_child(list)
	for e: Dictionary in dec:
		var s: Array = STATUS_TXT.get(e["status"], ["·", ""])
		list.add_child(P.lbl("%s  „%s“ – %s · %s" % [s[0], e["title"], s[1], e.get("where", "místnost " + String(e["room"]))], 21, P.INK, "semi", true))
		list.add_child(P.lbl(String(e["excerpt"]), 19, P.INK_SOFT, "italic", true))
	tog.pressed.connect(func() -> void:
		list.visible = not list.visible
		tog.text = "Rozhodující podklady (%d) %s" % [dec.size(), "▾" if list.visible else "▸"])


func _reconstruction(r: Dictionary) -> void:
	_box.add_child(P.lbl("REKONSTRUKCE", 34, P.INK, "title"))
	if String(r.get("report", "")) != "":
		_box.add_child(P.lbl("Co se léta tvrdilo", 22, P.INK_SOFT, "type"))
		_box.add_child(P.lbl(String(r["report"]), 22, P.INK, "body", true))
	if r.has("links"):
		_box.add_child(P.lbl("Souvislosti, které případ rozhodly", 22, P.INK_SOFT, "type"))
		for ln: String in r["links"]:
			_box.add_child(P.lbl("• " + ln, 22, P.INK, "body", true))
	_box.add_child(P.lbl("Co se skutečně stalo", 22, P.INK_SOFT, "type"))
	_box.add_child(P.lbl(String(r.get("story", "")), 24, P.INK, "body", true))
	if String(r.get("decisive_text", "")) != "":
		_box.add_child(P.lbl("Proč stará verze působila věrohodně a co ji vyvrací", 22, P.INK_SOFT, "type"))
		_box.add_child(P.lbl(String(r["decisive_text"]), 22, P.INK, "body", true))
	_box.add_child(P.lbl(String(r.get("consequence", "")), 24, P.INK_BLUE, "italic", true))
	var rw: Dictionary = r.get("reward", {})
	if not rw.is_empty():
		_box.add_child(P.rule())
		_box.add_child(P.lbl("KARIÉRA VYŠETŘOVATELE", 30, P.INK, "title"))
		for x: Array in rw.get("reasons", []):
			_box.add_child(P.lbl("+%d  %s" % [int(x[1]), x[0]], 22, P.GREEN, "semi", true))
		var cr: Dictionary = r.get("career", {})
		var prof := Career.load_profile()
		var xp := int(prof["xp"])
		var nx := Career.next_at(xp)
		_box.add_child(P.lbl("Celkem %d zkušeností · %s%s" % [xp, Career.level_name(xp), ("" if nx < 0 else " · další úroveň při %d" % nx)], 22, P.INK, "body", true))
		for u: String in cr.get("unlocked", []):
			_box.add_child(P.lbl("Nové vybavení: %s – použiješ ho v dalším spisu (přehrávač záznamů)." % u, 24, P.RED, "semi", true))


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("journal") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
