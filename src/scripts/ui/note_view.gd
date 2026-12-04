class_name NoteView
extends CanvasLayer
## Zobrazení poznámky na papíře. Zavírá se klávesou E nebo Esc.

var _root: Control
var _title: Label
var _text: Label
var is_open := false


func _ready() -> void:
	layer = 20
	add_to_group("note_view")
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.theme = UITheme.get_theme()
	_root.visible = false
	add_child(_root)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.7)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(dim)
	var paper := TextureRect.new()
	paper.texture = load("res://assets/textures/note_paper.png")
	paper.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	paper.offset_left = -320
	paper.offset_right = 320
	paper.offset_top = -410
	paper.offset_bottom = 410
	paper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	paper.rotation_degrees = -1.2
	paper.pivot_offset = Vector2(320, 410)
	_root.add_child(paper)
	var vb := VBoxContainer.new()
	vb.position = Vector2(56, 60)
	vb.size = Vector2(530, 700)
	vb.add_theme_constant_override("separation", 22)
	paper.add_child(vb)
	_title = Label.new()
	_title.add_theme_font_override("font", load(UITheme.FONT_NOTE))
	_title.add_theme_font_size_override("font_size", 24)
	_title.add_theme_color_override("font_color", Color(0.12, 0.1, 0.08))
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title.custom_minimum_size.x = 530
	vb.add_child(_title)
	_text = Label.new()
	_text.add_theme_font_override("font", load(UITheme.FONT_NOTE))
	_text.add_theme_font_size_override("font_size", 19)
	_text.add_theme_color_override("font_color", Color(0.16, 0.14, 0.18))
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size.x = 530
	vb.add_child(_text)
	var hint := UITheme.label("[E] / [Esc]  Zavřít", 18, UITheme.TEXT_DIM)
	hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	hint.offset_top = -60
	hint.offset_left = -150
	hint.offset_right = 150
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_root.add_child(hint)


func open_note(title: String, text: String) -> void:
	_title.text = title
	_text.text = text
	_root.visible = true
	is_open = true
	_set_player(false)


func close_note() -> void:
	_root.visible = false
	is_open = false
	GameState.play_2d("paper", -10.0, 1.2)
	_set_player(true)


func _set_player(enabled: bool) -> void:
	for p in get_tree().get_nodes_in_group("player"):
		(p as Player).set_controls(enabled)


func _input(event: InputEvent) -> void:
	if not is_open:
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close_note()
