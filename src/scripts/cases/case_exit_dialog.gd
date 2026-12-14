class_name CaseExitDialog
extends Control
## Rozhodnutí u venkovních dveří vestibulu: zůstat, upravit protokol, odložit, nebo odevzdat.
## Výchozí výběr je vždy bezpečný („Zůstat“); odevzdání vyžaduje druhé potvrzení.

signal chosen(action: String)   # stay / edit / shelve / submit

const Brief := preload("res://scripts/cases/case_brief.gd")
const P := preload("res://scripts/cases/case_paper_ui.gd")

var _box: VBoxContainer
var _buttons: HFlowContainer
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
	var c: Dictionary = Brief.view(_file.c)
	_box.add_child(P.lbl(tr("exit.header"), 20, P.INK_SOFT, "type"))
	_box.add_child(P.lbl(String(c["title"]).to_upper(), 46, P.INK, "title"))
	_box.add_child(P.lbl(tr("exit.file").format({"code": c.get("code", ""), "pavilion": c.get("pav_name", "")}), 20, P.INK_SOFT, "type"))
	_box.add_child(P.rule())
	var n: int = _file.draft_filled()
	var total: int = _file.dims().size()
	var sup: int = (_file.draft["support"] as Array).size()
	var stats := GridContainer.new()
	stats.columns = 2
	stats.add_theme_constant_override("h_separation", 30)
	stats.add_theme_constant_override("v_separation", 4)
	stats.add_child(P.lbl(tr("exit.stats"), 26, P.INK, "semi"))
	stats.add_child(P.lbl(tr("exit.progress").format({"filled": n, "total": total}), 26, P.GREEN if n == total else P.RED, "semi"))
	stats.add_child(P.lbl(tr("exit.attachments"), 26, P.INK, "semi"))
	stats.add_child(P.lbl(str(sup), 26, P.INK, "semi"))
	stats.add_child(P.lbl(tr("exit.collected"), 26, P.INK, "semi"))
	stats.add_child(P.lbl("%d" % _file.found_evidence().size(), 26, P.INK, "semi"))
	_box.add_child(stats)
	if sup==0:
		_box.add_child(P.lbl("No evidence attached. Edit the Final Report to cite your sources.",20,P.RED,"semi",true))
	if n < total:
		_box.add_child(P.lbl(tr("exit.empty"), 22, P.INK_SOFT, "italic", true))
	_box.add_child(P.lbl(tr("exit.final"), 22, P.RED, "italic", true))
	_box.add_child(P.rule())
	_buttons = HFlowContainer.new()
	_buttons.add_theme_constant_override("h_separation", 14)
	_buttons.add_theme_constant_override("v_separation", 8)
	_buttons.alignment = FlowContainer.ALIGNMENT_CENTER
	_box.add_child(_buttons)
	_fill_buttons()


func _fill_buttons() -> void:
	for ch in _buttons.get_children():
		_buttons.remove_child(ch)
		ch.queue_free()
	var first: Button
	if _confirm:
		var q := P.lbl(tr("exit.confirm"), 26, P.RED, "semi")
		_buttons.add_child(q)
		first = P.button(tr("exit.back"), 24)
		first.pressed.connect(func() -> void: _set_confirm(false))
		_buttons.add_child(first)
		var yes := P.button(tr("exit.yes"), 24, true)
		# The release from a double click must not confirm an irreversible submission.
		yes.disabled=true
		var timer:=get_tree().create_timer(.45,true)
		timer.timeout.connect(func():
			if is_instance_valid(yes) and _confirm and not _locked:yes.disabled=false)
		yes.pressed.connect(func() -> void: _choose("submit"))
		_buttons.add_child(yes)
	else:
		for a: Array in [["stay", tr("exit.stay")], ["edit", tr("exit.edit")], ["shelve", tr("exit.shelve")], ["ask", tr("exit.ask")]]:
			var caption:String=a[1]
			if TranslationServer.get_locale().begins_with("en"):
				if a[0]=="shelve":caption="Save & return to office"
				if a[0]=="ask":caption="Submit final report…"
			var b := P.button(caption, 24, a[0] == "ask")
			b.set_meta("exit_action",a[0])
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
