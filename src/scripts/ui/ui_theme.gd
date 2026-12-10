class_name UITheme
extends RefCounted
## Společný vzhled rozhraní (tlačítka, posuvníky, písmo).

const FONT_REGULAR := "res://assets/fonts/LiberationSans-Regular.ttf"
const FONT_BOLD := "res://assets/fonts/LiberationSans-Bold.ttf"
const FONT_TITLE := "res://assets/fonts/Anton-Regular.ttf"
const FONT_NOTE := "res://assets/fonts/LiberationMono-Regular.ttf"
const TEXT := Color(0.96, 0.97, 0.93)
const TEXT_DIM := Color(0.78, 0.83, 0.79)
const ACCENT := Color(0.75, 0.16, 0.12)

const INK := Color("#191612")
const INK_DIM := Color("#3c342b")
const PAPER := Color("#ece2c8")
const SEAL := Color("#8e2a20")

static var _theme: Theme
static var _paper: Theme


## Paper-and-folder look shared by the office board, the Esc menus and their side panels.
static func paper_theme() -> Theme:
	if _paper != null:
		return _paper
	var t := get_theme().duplicate(true) as Theme
	t.default_font = load("res://assets/fonts/CrimsonText-SemiBold.ttf")
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0, 0, 0, 0)
	normal.border_width_bottom = 1
	normal.border_color = Color(INK, .25)
	normal.content_margin_left = 18
	normal.content_margin_right = 18
	normal.content_margin_top = 8
	normal.content_margin_bottom = 8
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(.45, .30, .15, .10)
	hover.border_width_left = 5
	hover.border_color = SEAL
	var pressed := hover.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(.45, .30, .15, .20)
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.set_border_width_all(2)
	focus.border_color = INK
	for side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]: focus.set_expand_margin(side, 3)
	var disabled := normal.duplicate() as StyleBoxFlat
	for type in ["Button", "OptionButton", "CheckBox"]:
		t.set_stylebox("normal", type, normal)
		t.set_stylebox("hover", type, hover)
		t.set_stylebox("pressed", type, pressed)
		t.set_stylebox("hover_pressed", type, pressed)
		t.set_stylebox("focus", type, focus)
		t.set_stylebox("disabled", type, disabled)
		t.set_color("font_color", type, INK)
		t.set_color("font_hover_color", type, Color.BLACK)
		t.set_color("font_focus_color", type, Color.BLACK)
		t.set_color("font_pressed_color", type, SEAL)
		t.set_color("font_hover_pressed_color", type, SEAL)
		t.set_color("font_disabled_color", type, Color(INK, .70))
	t.set_color("checkbox_checked_color", "CheckBox", SEAL)
	t.set_color("checkbox_unchecked_color", "CheckBox", INK)
	t.set_color("font_color", "Label", INK)
	t.set_type_variation("DimLabel", "Label")
	t.set_color("font_color", "DimLabel", INK_DIM)
	t.set_type_variation("KeyLabel", "Label")
	t.set_color("font_color", "KeyLabel", SEAL)
	t.set_type_variation("ErrorLabel", "Label")
	t.set_color("font_color", "ErrorLabel", SEAL)
	var panel := StyleBoxFlat.new()
	panel.bg_color = PAPER
	panel.border_color = Color("#a98a4f")
	panel.border_width_left = 12
	panel.shadow_color = Color(0, 0, 0, .45)
	panel.shadow_size = 10
	panel.shadow_offset = Vector2(4, 6)
	panel.content_margin_left = 44
	panel.content_margin_right = 40
	panel.content_margin_top = 30
	panel.content_margin_bottom = 30
	t.set_stylebox("panel", "PanelContainer", panel)
	var slider := StyleBoxFlat.new()
	slider.bg_color = Color(INK, .22)
	slider.content_margin_top = 3
	slider.content_margin_bottom = 3
	t.set_stylebox("slider", "HSlider", slider)
	var tab_sel := StyleBoxFlat.new()
	tab_sel.bg_color = Color(.45, .30, .15, .12)
	tab_sel.border_width_bottom = 3
	tab_sel.border_color = SEAL
	tab_sel.set_content_margin_all(10)
	var tab_un := StyleBoxFlat.new()
	tab_un.bg_color = Color(0, 0, 0, 0)
	tab_un.set_content_margin_all(10)
	var tab_panel := StyleBoxFlat.new()
	tab_panel.bg_color = Color(1, 1, 1, .35)
	t.set_stylebox("tab_selected", "TabContainer", tab_sel)
	t.set_stylebox("tab_unselected", "TabContainer", tab_un)
	t.set_stylebox("tab_hovered", "TabContainer", tab_sel)
	t.set_stylebox("tab_focus", "TabContainer", focus)
	t.set_stylebox("panel", "TabContainer", tab_panel)
	t.set_color("font_selected_color", "TabContainer", INK)
	t.set_color("font_unselected_color", "TabContainer", INK_DIM)
	t.set_color("font_hovered_color", "TabContainer", Color.BLACK)
	var popup := StyleBoxFlat.new()
	popup.bg_color = Color("#f3ecda")
	popup.border_color = Color("#a98a4f")
	popup.set_border_width_all(2)
	popup.set_content_margin_all(8)
	t.set_stylebox("panel", "PopupMenu", popup)
	t.set_color("font_color", "PopupMenu", INK)
	t.set_color("font_hover_color", "PopupMenu", Color.BLACK)
	var hover_item := StyleBoxFlat.new()
	hover_item.bg_color = Color(.45, .30, .15, .18)
	t.set_stylebox("hover", "PopupMenu", hover_item)
	_paper = t
	return t


static func get_theme() -> Theme:
	if _theme != null:
		return _theme
	var t := Theme.new()
	t.default_font = load(FONT_REGULAR)
	t.default_font_size = 22
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0, 0, 0, 0)
	normal.content_margin_left = 18
	normal.content_margin_right = 18
	normal.content_margin_top = 8
	normal.content_margin_bottom = 8
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(1, 1, 1, 0.07)
	hover.border_width_left = 3
	hover.border_color = ACCENT
	var pressed := hover.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(1, 1, 1, 0.14)
	t.set_stylebox("normal", "Button", normal)
	t.set_stylebox("hover", "Button", hover)
	t.set_stylebox("pressed", "Button", pressed)
	t.set_stylebox("focus", "Button", hover)
	t.set_font("font", "Button", load(FONT_TITLE))
	t.set_font_size("font_size", "Button", 30)
	t.set_color("font_color", "Button", TEXT)
	t.set_color("font_hover_color", "Button", Color(1, 0.92, 0.88))
	t.set_color("font_focus_color", "Button", Color(1, 0.92, 0.88))
	t.set_color("font_pressed_color", "Button", Color(1, 0.6, 0.55))
	t.set_constant("h_separation", "Button", 10)
	t.set_color("font_color", "Label", TEXT)
	t.set_type_variation("DimLabel", "Label")
	t.set_color("font_color", "DimLabel", TEXT_DIM)
	t.set_type_variation("KeyLabel", "Label")
	t.set_color("font_color", "KeyLabel", Color(0.9, 0.6, 0.5))
	t.set_type_variation("ErrorLabel", "Label")
	t.set_color("font_color", "ErrorLabel", Color(0.95, 0.45, 0.35))
	t.set_color("font_color", "CheckBox", TEXT)
	t.set_color("font_hover_color", "CheckBox", Color(1, 0.92, 0.88))
	var slider := StyleBoxFlat.new()
	slider.bg_color = Color(1, 1, 1, 0.15)
	slider.content_margin_top = 3
	slider.content_margin_bottom = 3
	var fill := StyleBoxFlat.new()
	fill.bg_color = ACCENT
	fill.content_margin_top = 3
	fill.content_margin_bottom = 3
	t.set_stylebox("slider", "HSlider", slider)
	t.set_stylebox("grabber_area", "HSlider", fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", fill)
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.03, 0.035, 0.035, 0.92)
	panel.border_width_left = 2
	panel.border_color = Color(0.4, 0.1, 0.08)
	panel.content_margin_left = 40
	panel.content_margin_right = 40
	panel.content_margin_top = 30
	panel.content_margin_bottom = 30
	t.set_stylebox("panel", "PanelContainer", panel)
	var tab_sel := StyleBoxFlat.new()
	tab_sel.bg_color = Color(1, 1, 1, 0.08)
	tab_sel.border_width_bottom = 3
	tab_sel.border_color = ACCENT
	tab_sel.set_content_margin_all(10)
	var tab_un := StyleBoxFlat.new()
	tab_un.bg_color = Color(0, 0, 0, 0)
	tab_un.set_content_margin_all(10)
	var tab_panel := StyleBoxFlat.new()
	tab_panel.bg_color = Color(0, 0, 0, 0.25)
	t.set_stylebox("tab_selected", "TabContainer", tab_sel)
	t.set_stylebox("tab_unselected", "TabContainer", tab_un)
	t.set_stylebox("tab_hovered", "TabContainer", tab_sel)
	t.set_stylebox("panel", "TabContainer", tab_panel)
	t.set_color("font_selected_color", "TabContainer", Color(1, 0.92, 0.88))
	t.set_color("font_unselected_color", "TabContainer", TEXT_DIM)
	t.set_color("font_hovered_color", "TabContainer", TEXT)
	_theme = t
	return t


## Without an explicit colour the label follows the theme (dark screens or paper).
static func title_label(text: String, size: int = 64, color: Color = Color(0, 0, 0, 0)) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", load(FONT_TITLE))
	l.add_theme_font_size_override("font_size", size)
	_tint(l, color)
	return l


static func label(text: String, size: int = 20, color: Color = Color(0, 0, 0, 0)) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	_tint(l, color)
	return l


static func _tint(l: Label, color: Color) -> void:
	if color.a == 0.0:
		return
	if color == TEXT_DIM:
		l.theme_type_variation = "DimLabel"
	elif color == TEXT:
		pass
	else:
		l.add_theme_color_override("font_color", color)


static func button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.pressed.connect(func() -> void: GameState.play_2d("flashlight_click", -14.0, 1.3))
	b.pressed.connect(cb)
	b.mouse_entered.connect(func() -> void: b.grab_focus())
	b.focus_entered.connect(func() -> void:
		b.text = "›  " + text
		GameState.play_2d("ui_hover", -18.0, randf_range(0.95, 1.05), "Music"))
	b.focus_exited.connect(func() -> void: b.text = text)
	return b
