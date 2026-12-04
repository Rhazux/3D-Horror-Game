class_name UITheme
extends RefCounted
## Společný vzhled rozhraní (tlačítka, posuvníky, písmo).

const FONT_REGULAR := "res://assets/fonts/LiberationSans-Regular.ttf"
const FONT_BOLD := "res://assets/fonts/LiberationSans-Bold.ttf"
const FONT_TITLE := "res://assets/fonts/LiberationSansNarrow-Bold.ttf"
const FONT_NOTE := "res://assets/fonts/LiberationMono-Regular.ttf"
const TEXT := Color(0.8, 0.82, 0.78)
const TEXT_DIM := Color(0.55, 0.58, 0.55)
const ACCENT := Color(0.75, 0.16, 0.12)

static var _theme: Theme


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
	_theme = t
	return t


static func title_label(text: String, size: int = 64, color: Color = TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", load(FONT_TITLE))
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func label(text: String, size: int = 20, color: Color = TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.pressed.connect(func() -> void: GameState.play_2d("flashlight_click", -14.0, 1.3))
	b.pressed.connect(cb)
	b.mouse_entered.connect(func() -> void: b.grab_focus())
	return b
