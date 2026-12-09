class_name EndScreen
extends CanvasLayer
## Závěrečná obrazovka po útěku z nemocnice.

var _root: Control
var _box: VBoxContainer
var _music: AudioStreamPlayer


func _ready() -> void:
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.theme = UITheme.get_theme()
	_root.visible = false
	add_child(_root)
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 1)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(bg)
	_box = VBoxContainer.new()
	_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_box.offset_left = -500
	_box.offset_right = 500
	_box.offset_top = -260
	_box.offset_bottom = 300
	_box.add_theme_constant_override("separation", 10)
	_root.add_child(_box)


func show_end(solved: bool) -> void:
	await GameState.fade_to(1.0, 2.5).finished
	_root.visible = true
	_root.modulate.a = 0.0
	for c in _box.get_children():
		c.queue_free()
	var t := UITheme.title_label("SPIS 104 UZAVŘEN" if solved else "OTEVŘENÝ PŘÍPAD", 74, Color(0.88, 0.88, 0.84))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.add_child(t)
	var epilogue := "Za dveřmi ještě jednou zaslechneš zvonek. Rodina dostane původní zprávu a ve spise zůstane jediná věta: selhání srdce."
	if solved:
		epilogue = "V 06:12 předáváš dceři Josefa Nováka obálku, kterou měl její otec ráno odnést komisi. Čte poslední řádek dvakrát. „Tohle je jeho podpis.“ Poprvé za celou noc je na lince 104 ticho."
	var s := UITheme.label(epilogue, 23, UITheme.TEXT_DIM)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_box.add_child(s)
	var tm := UITheme.label("Čas průchodu: " + GameState.format_time(GameState.play_time), 26, Color(0.85, 0.5, 0.45))
	tm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.add_child(tm)
	var sp := Control.new()
	sp.custom_minimum_size.y = 40
	_box.add_child(sp)
	var center := CenterContainer.new()
	var buttons := VBoxContainer.new()
	center.add_child(buttons)
	_box.add_child(center)
	buttons.add_child(UITheme.button("Play Again", func() -> void: GameState.change_scene("res://scenes/game.tscn")))
	buttons.add_child(UITheme.button("Return to Office", func() -> void: GameState.change_scene("res://scenes/records_office.tscn")))
	buttons.add_child(UITheme.button(tr("menu.quit"), func() -> void: GameState.quit_game()))
	var credit := UITheme.label("Odložené spisy  ·  Daniel Verner  ·  2026", 16, Color(0.4, 0.42, 0.4))
	credit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.add_child(credit)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	GameState.set_fade(0.0)
	_music = AudioStreamPlayer.new()
	_music.stream = load("res://assets/music/end_theme.ogg")
	_music.bus = "Music"
	_music.volume_db = -4.0
	add_child(_music)
	_music.play()
	if not solved:
		GameState.play_2d("nurse_bell", -18.0)
	var tw := create_tween()
	tw.tween_property(_root, "modulate:a", 1.0, 2.0)
	await tw.finished
	(buttons.get_child(0) as Button).grab_focus()
