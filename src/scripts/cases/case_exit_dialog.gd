class_name CaseExitDialog
extends Control
## Rozhodnutí u venkovních dveří vestibulu: zůstat, upravit protokol, odložit, nebo odevzdat.
## Výchozí výběr je vždy bezpečný („Zůstat“); odevzdání vyžaduje druhé potvrzení.

signal chosen(action: String)   # stay / edit / shelve / submit

const P := preload("res://scripts/cases/case_paper_ui.gd")

var _box: VBoxContainer
var _buttons: HBoxContainer
var _confirm := false
var _locked := false
var _file


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	hide()


func open(file) -> void:
	_file = file
	_confirm = false
	_locked = false
	_build()
	show()
	# jedno stisknutí E / dvojklik nesmí hned vybrat tlačítko
	_locked = true
	await get_tree().create_timer(0.25, true, false, true).timeout
	_locked = false


func _build() -> void:
	for ch in get_children():
		remove_child(ch)
		ch.queue_free()
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.72)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var pan := P.panel(P.PAPER, P.INK, 40)
	pan.custom_minimum_size = Vector2(980, 0)
	center.add_child(pan)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 14)
	pan.add_child(_box)
	var c: Dictionary = _file.c
	_box.add_child(P.lbl("VENKOVNÍ DVEŘE · ODCHOD Z NEMOCNICE", 20, P.INK_SOFT, "type"))
	_box.add_child(P.lbl(String(c["title"]).to_upper(), 46, P.INK, "title"))
	_box.add_child(P.lbl("Spis %s · %s" % [c.get("code", ""), c.get("pav_name", "")], 20, P.INK_SOFT, "type"))
	_box.add_child(P.rule())
	var n: int = _file.draft_filled()
	var sup: int = (_file.draft["support"] as Array).size()
	var stats := GridContainer.new()
	stats.columns = 2
	stats.add_theme_constant_override("h_separation", 30)
	stats.add_theme_constant_override("v_separation", 4)
	stats.add_child(P.lbl("Závěrečný protokol:", 26, P.INK, "semi"))
	stats.add_child(P.lbl("Vyplněny %d ze 4 odpovědí" % n, 26, P.GREEN if n == 4 else P.RED, "semi"))
	stats.add_child(P.lbl("Přílohy:", 26, P.INK, "semi"))
	stats.add_child(P.lbl("%d %s" % [sup, _podklad(sup)], 26, P.INK, "semi"))
	stats.add_child(P.lbl("Nalezené stopy:", 26, P.INK, "semi"))
	stats.add_child(P.lbl("%d" % _file.found_evidence().size(), 26, P.INK, "semi"))
	_box.add_child(stats)
	if n < 4:
		_box.add_child(P.lbl("Prázdné odpovědi se při odevzdání hodnotí jako „Bez odpovědi“.", 22, P.INK_SOFT, "italic", true))
	_box.add_child(P.lbl("Pozor: po odevzdání se dozvíš, co se skutečně stalo. Protokol pak už nepůjde změnit a spis se uzavře.", 22, P.RED, "italic", true))
	_box.add_child(P.rule())
	_buttons = HBoxContainer.new()
	_buttons.add_theme_constant_override("separation", 14)
	_buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	_box.add_child(_buttons)
	_fill_buttons()


static func _podklad(n: int) -> String:
	if n == 1:
		return "podklad"
	return "podklady" if n >= 2 and n <= 4 else "podkladů"


func _fill_buttons() -> void:
	for ch in _buttons.get_children():
		_buttons.remove_child(ch)
		ch.queue_free()
	var first: Button
	if _confirm:
		var q := P.lbl("Opravdu odevzdat a odejít?", 26, P.RED, "semi")
		_buttons.add_child(q)
		first = P.button("Zpět", 24)
		first.pressed.connect(func() -> void: _set_confirm(false))
		_buttons.add_child(first)
		var yes := P.button("Ano, odevzdat", 24, true)
		yes.pressed.connect(func() -> void: _choose("submit"))
		_buttons.add_child(yes)
	else:
		for a: Array in [["stay", "Zůstat"], ["edit", "Upravit protokol"], ["shelve", "Odložit na později"], ["ask", "Odevzdat a odejít"]]:
			var b := P.button(a[1], 24, a[0] == "ask")
			var act: String = a[0]
			b.pressed.connect(func() -> void:
				if act == "ask":
					_set_confirm(true)
				else:
					_choose(act))
			_buttons.add_child(b)
			if first == null:
				first = b
	first.call_deferred("grab_focus")


func _set_confirm(v: bool) -> void:
	if _locked:
		return
	_confirm = v
	_fill_buttons()


func _choose(act: String) -> void:
	if _locked or not visible:
		return
	_locked = true
	hide()
	chosen.emit(act)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		if _confirm:
			_set_confirm(false)
		else:
			_choose("stay")
	elif event.is_action_pressed("interact") or event.is_action_pressed("journal"):
		# opakované E nebo deník nic nevybírá
		get_viewport().set_input_as_handled()
