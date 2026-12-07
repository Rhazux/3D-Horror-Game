extends Node

const File := preload("res://scripts/cases/case_file.gd")
const Evidence := preload("res://scripts/cases/evidence_text.gd")
const Result := preload("res://scripts/cases/result_text.gd")

var errors := PackedStringArray()

func check(ok: bool, label: String) -> void:
	if not ok:
		errors.append(label)
		printerr("FAIL ", label)

func has_text(node: Node, words: String) -> bool:
	for child in node.find_children("*", "", true, false):
		if (child is Label or child is Button) and String(child.text).contains(words):
			return true
	return false

func _ready() -> void:
	check(TranslationServer.get_locale() == "en", "English wins over the operating system locale")
	for n: int in [0,1,2]:
		var form := tr_n("journal.unread_count.one", "journal.unread_count.other", n).format({"count": n})
		check(form == ("● %d new record" % n if n == 1 else "● %d new records" % n), "plural %d: %s" % [n, form])
	for filename: String in ["admissions_clock","exchange_fan","stores_vent","chapel_air"]:
		var sound := GameState.sound(filename) as AudioStreamWAV
		check(sound != null and sound.loop_mode == AudioStreamWAV.LOOP_FORWARD, "loop " + filename)
	var file := File.new(Evidence.Brief.Generator.from_code("N222-AAAAB-A"))
	var canonical := JSON.stringify(file.c)
	check(file.display_ev("vydejka_klic").front.contains("20:21"), "original key issue")
	check(file.display_ev("vraceni").front.contains("21:20"), "key return")
	check(file.display_ev("predani").front.contains("22:25"), "subsequent issue")
	var blank := Result.view(file.grade(), file.c)
	check(blank.dims[0].state == file.ST_EMPTY and blank.story.contains("22:35"), "unanswered report and attack time")
	for row: Dictionary in blank.dims:
		check(row.answer == "" and row.answer_text == "—", "archive preserves blank choices")
	check(canonical == JSON.stringify(file.c), "projection leaves the recorded case untouched")
	var clock := File.new(Evidence.Brief.Generator.from_code("N322-AAABE-A"))
	check(Evidence.sync_option(clock.c, "spravne").contains("4 min 52 s ahead"), "clock direction")
	for id: String in ["zaznam_mista","zaznam_recepce"]:
		var events: Array = clock.display_ev(id).recording.events.filter(func(x: Dictionary) -> bool: return x.get("common", false))
		check(events.size() == 1 and events[0].text.contains("buzzes twice"), "unique common event in " + id)
	var blood := File.new(Evidence.Brief.Generator.from_code("N422-AAABD-A"))
	var matching := 0
	var trace := blood.ev("krev_utocnika")
	for id: String in ["karty_krev1", "karty_krev2"]:
		for markers: Array in blood.ev(id).facts[0].map.values():
			if trace.marks.all(func(marker: String) -> bool: return marker in markers):
				matching += 1
	check(matching == 2, "readable blood markers allow precisely two people")
	for idx in 4:
		GameState.set_preset(idx)
		GameState.apply_settings()
		check(GameState.preset_index() == idx, "quality preset %d" % idx)
	GameState.set_preset(2)
	GameState.apply_settings()
	var journal := preload("res://scripts/cases/case_journal.gd").new()
	add_child(journal)
	journal.setup(file)
	journal.open_desk("journal")
	check(has_text(journal, "Samples to Compare"), "case overview counters")
	check(has_text(journal, "Your marks · Investigating: 0"), "case overview hypotheses")
	check(has_text(journal, "CASE N222-AAAAB-A"), "case file heading")
	check(GameState.item_name("karta") == tr("inventory.karta"), "displayed laboratory access card")
	var selection := CaseMenu.new()
	add_child(selection)
	selection.show_maps()
	var level := CaseLevel.new()
	add_child(level)
	level._localized_sign(level, "sign.exchange", Vector3.ZERO, Vector3.ZERO, 44)
	var pseudo := Translation.new()
	pseudo.locale = "fr"
	var probes := {"journal.tab.spis": "[JOURNAL]", "sign.exchange": "[SWITCHBOARD]", "archive.heading": "[ARCHIVE]", "pavilion.prijem.name": "[ADMISSIONS]", "claim.denied": "[DENIAL] {room}"}
	for key: String in probes:
		pseudo.add_message(key, probes[key])
	TranslationServer.add_translation(pseudo)
	TranslationServer.set_locale("fr")
	await get_tree().process_frame
	await get_tree().process_frame
	check(has_text(journal, "[JOURNAL]"), "open journal redraw")
	check(has_text(selection, "[ADMISSIONS]"), "map selection redraw")
	check((level.get_child(0) as Label3D).text == "[SWITCHBOARD]", "in-world sign redraw")
	var suspect: Dictionary = file.person(file.c.truth.person)
	check(Evidence.statement(file.c, suspect, suspect.statement[0]).begins_with("[DENIAL]"), "dynamic witness statement")
	selection.show_archive()
	check(has_text(selection, "[ARCHIVE]"), "archive view")
	TranslationServer.set_locale("en")
	TranslationServer.remove_translation(pseudo)
	print("ENGLISH REFERENCE: ", "PASS" if errors.is_empty() else "FAIL", " (", errors.size(), ")")
	get_tree().quit(0 if errors.is_empty() else 1)
