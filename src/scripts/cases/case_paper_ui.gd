class_name CasePaperUI
extends RefCounted
## Společné prvky „papírových“ obrazovek mimo deník: odchod z nemocnice a výsledek spisu.

const F := "res://assets/fonts/"
const INK := Color("#191612")
const INK_SOFT := Color("#3d3428")
const INK_BLUE := Color("#1f3550")
const RED := Color("#a3241c")
const GREEN := Color("#1e5a3c")
const AMBER := Color("#714406")
const PAPER := Color("#e8dfc8")
const PAPER_DARK := Color("#d9cdb0")

static var _fonts := {}


static func font(n: String) -> Font:
	if not _fonts.has(n):
		_fonts[n] = load(F + {"title": "Anton-Regular.ttf", "body": "CrimsonText-SemiBold.ttf", "semi": "CrimsonText-SemiBold.ttf",
			"italic": "CrimsonText-Italic.ttf", "type": "texgyrecursor-bold.otf"}[n])
	return _fonts[n]


static func sz(n: int) -> int:
	return n + (4 if GameState.text_large else 0)


static func lbl(t: String, size: int, col: Color = INK, f := "body", wrap := false) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", font(f))
	l.add_theme_font_size_override("font_size", sz(size))
	l.add_theme_color_override("font_color", col)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 200
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


static func panel(bg: Color, border: Color, margin := 28, bw := 2) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_content_margin_all(margin)
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 18
	p.add_theme_stylebox_override("panel", sb)
	return p


static func button(t: String, size := 24, primary := false) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_override("font", font("title"))
	b.add_theme_font_size_override("font_size", sz(size))
	for st: String in ["normal", "hover", "pressed", "focus", "disabled"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = {"normal": Color(0, 0, 0, 0.0), "hover": Color(0.15, 0.12, 0.08, 0.12), "pressed": Color(0.15, 0.12, 0.08, 0.22),
			"focus": Color(0.15, 0.12, 0.08, 0.10), "disabled": Color(0, 0, 0, 0)}[st]
		sb.border_color = RED if primary else INK
		sb.set_border_width_all(3 if st == "focus" else 2)
		sb.set_content_margin_all(12)
		sb.content_margin_left = 22
		sb.content_margin_right = 22
		b.add_theme_stylebox_override(st, sb)
	var col := RED if primary else INK
	for k: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, col)
	b.add_theme_color_override("font_disabled_color", INK_SOFT)
	return b


static func rule() -> ColorRect:
	var r := ColorRect.new()
	r.color = Color(INK, 0.35)
	r.custom_minimum_size = Vector2(0, 2)
	return r
