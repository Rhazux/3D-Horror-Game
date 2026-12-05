extends SceneTree
## Regrese pro sestavování polí po volbě, dvě analýzy a uzavření otevřeného spisu.
## godot --headless --path src --script res://tests/investigation_ui_test.gd

const Desk := preload("res://scripts/investigation/investigation_desk.gd")
const CaseFile := preload("res://scripts/investigation/investigation_case.gd")

var desk := Desk.new()
var file := CaseFile.new()
var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	root.add_child(desk)
	desk.setup(file)
	for id in file.EVIDENCE:
		if file.EVIDENCE[id].has("pickup"):
			file.collect(id)
	desk.open_entry("transfer")
	_check(desk.visible and desk._evidence == "transfer", "Opakovaná prohlídka konkrétní stopy")
	_tab("lab")
	_check(_button("Porovnat profily") == null, "V terénu nelze analyzovat")
	desk.close_desk()
	paused = true
	desk.open_desk(true)
	_select("Odebraný vzorek", "blood_room")
	_select("Srovnávací karta", "mala")
	_press("Porovnat profily")
	_check(file.matches.is_empty() and desk._status.visible, "Odmítnutí neshody")
	_select("Srovnávací karta", "novak")
	_press("Porovnat profily")
	await process_frame
	_select("Odebraný vzorek", "blood_archive")
	_select("Srovnávací karta", "havel")
	_press("Porovnat profily")
	await process_frame
	_check(file.matches.size() == 2, "Dvě analýzy přes formulář")
	_tab("links")
	for link in file.LINK_PAIRS:
		_select("Otázka případu", link)
		_select("První podklad", file.LINK_PAIRS[link][0])
		_select("Druhý podklad", file.LINK_PAIRS[link][1])
		_press("Zapsat souvislost")
		await process_frame
		_check(file.links.has(link), "Doložení otázky " + str(link))
	_tab("verdict")
	_select("Koho označuješ za pachatele?", "kral")
	_press("Podepsat závěr")
	_check(not file.solved and desk._status.visible, "Oprava chybného obvinění")
	_select("Koho označuješ za pachatele?", "havel")
	_press("Podepsat závěr")
	await process_frame
	_check(file.solved, "Podpis závěru")
	var cancel := InputEventAction.new()
	cancel.action = "ui_cancel"
	cancel.pressed = true
	root.push_input(cancel)
	await process_frame
	_check(not desk.visible, "Esc zavře zápisník i při pozastavené hře")
	paused = false
	if failures.is_empty():
		print("PASS: vyšetřovací rozhraní")
	else:
		printerr(failures)
	quit(0 if failures.is_empty() else 1)


func _tab(id: String) -> void:
	desk._tab_buttons[id].pressed.emit()


func _button(caption: String) -> Button:
	for button in desk._page.find_children("*", "Button", true, false):
		if button.text == caption:
			return button
	return null


func _press(caption: String) -> void:
	var button := _button(caption)
	if button != null and not button.disabled:
		button.pressed.emit()
	else:
		failures.append("Nedostupné tlačítko: " + caption)


func _select(field: String, id: String) -> void:
	for menu in desk._page.find_children("*", "OptionButton", true, false):
		if menu.get_meta("field", "") != field:
			continue
		for i in menu.item_count:
			if menu.get_item_metadata(i) == id:
				menu.select(i)
				menu.item_selected.emit(i)
				return
	failures.append("Chybějící možnost %s v poli %s" % [id, field])


func _check(ok: bool, description: String) -> void:
	if not ok:
		failures.append(description)
