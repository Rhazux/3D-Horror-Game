class_name LoadingScreen
extends CanvasLayer
## Načítací obrazovka s průběhem stavby nemocnice a tipy.

const TIPS := [
	"J otevře deník: podezřelí, důkazy, časová osa a souvislosti na jednom místě.",
	"Koho podklady vylučují, si v deníku sám přeškrtni razítkem VYLOUČEN.",
	"Kdo zamlčel návštěvu, nemusel vraždit. Hledej vysvětlení ve světě.",
	"Každý list jde obrátit. Na rubu bývá to podstatné.",
	"Laboratorní shoda říká, komu vzorek patří – ne kdy a proč se tam dostal.",
	"Závěr podepíšeš na laboratorním terminálu: kdo, kde, kdy a proč.",
	"Hraj se sluchátky. Zvuky prozradí, odkud se co ozývá.",
	"Baterku zapneš a vypneš klávesou F.",
]

var _bar: ProgressBar
var _status: Label
var _tip: Label
var _root: Control
var _t := 0.0
var _spinner: Control


func _ready() -> void:
	layer = 95
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.theme = UITheme.get_theme()
	add_child(_root)
	var bg := ColorRect.new()
	bg.color = Color(0.01, 0.012, 0.012)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(bg)
	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	vb.offset_left = -500
	vb.offset_right = 500
	vb.offset_top = -260
	vb.offset_bottom = -80
	vb.add_theme_constant_override("separation", 14)
	_root.add_child(vb)
	var title := UITheme.title_label("NEMOCNICE SV. ANNY", 54, Color(0.82, 0.82, 0.78))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(title)
	_tip = UITheme.label(TIPS[randi() % TIPS.size()], 20, Color(0.62, 0.64, 0.6))
	_tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(_tip)
	_bar = ProgressBar.new()
	_bar.show_percentage = false
	_bar.custom_minimum_size = Vector2(0, 6)
	var bgs := StyleBoxFlat.new()
	bgs.bg_color = Color(1, 1, 1, 0.08)
	var fs := StyleBoxFlat.new()
	fs.bg_color = UITheme.ACCENT
	_bar.add_theme_stylebox_override("background", bgs)
	_bar.add_theme_stylebox_override("fill", fs)
	_bar.max_value = 1.0
	vb.add_child(_bar)
	_status = UITheme.label("", 15, UITheme.TEXT_DIM)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(_status)
	_spinner = Control.new()
	_spinner.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_spinner.offset_left = -90
	_spinner.offset_top = -90
	_spinner.draw.connect(_draw_spinner)
	_root.add_child(_spinner)


func _process(delta: float) -> void:
	_t += delta
	_spinner.queue_redraw()


func _draw_spinner() -> void:
	var c := Vector2(30, 30)
	for i in 8:
		var a := _t * 4.0 + i * TAU / 8.0
		var alpha := float(i) / 8.0
		_spinner.draw_circle(c + Vector2(cos(a), sin(a)) * 16.0, 3.0, Color(0.8, 0.25, 0.2, alpha))


func set_progress(v: float, text: String) -> void:
	_bar.value = v
	_status.text = "Načítání: " + text + "…"


func finish() -> void:
	var tw := create_tween()
	tw.tween_property(_root, "modulate:a", 0.0, 1.2)
	await tw.finished
	queue_free()
