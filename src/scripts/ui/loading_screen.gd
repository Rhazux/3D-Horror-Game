class_name LoadingScreen
extends CanvasLayer
## Načítací obrazovka: jen název spisu, tenký pruh průběhu a procenta.

var _bar: Control
var _pct: Label
var _root: Control
var _value := 0.0
var _shown := 0.0
var _t := 0.0


func _ready() -> void:
	layer = 95
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.theme = UITheme.get_theme()
	add_child(_root)
	var bg := ColorRect.new()
	bg.color = Color(0.012, 0.011, 0.01)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(bg)
	# jemná vinětace a teplé světlo uprostřed, aby černá nebyla plochá
	var glow := TextureRect.new()
	var g := GradientTexture2D.new()
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(1.0, 0.5)
	var gr := Gradient.new()
	gr.set_color(0, Color(0.16, 0.12, 0.09, 0.55))
	gr.set_color(1, Color(0, 0, 0, 0))
	g.gradient = gr
	glow.texture = g
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(glow)

	var c: Dictionary = CaseSession.pending_case if CaseSession.pending_case is Dictionary else {}
	var save: Dictionary = CaseSession.pending_save if CaseSession.pending_save is Dictionary else {}
	if c.is_empty() and save.has("case"):
		c = save["case"]
	var name := String(c.get("title", "Odložené spisy")).to_upper()
	if String(c.get("type", "")) == "nove":
		# nový spis: případ (oběť, název) se smí ukázat až v úvodních deskách po vstupu
		name = String(c.get("pav_name", "Odložené spisy")).to_upper()

	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	vb.offset_left = -560
	vb.offset_right = 560
	vb.offset_top = -110
	vb.offset_bottom = 110
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 22)
	_root.add_child(vb)
	if String(c.get("type", "")) == "nove":
		# kam jdu a jak náročnou službu jsem zvolil: fotografie pavilonu a rozsah (nic o případu)
		var shot := "res://assets/ui/pavilon_%s.jpg" % c.get("pavilion", "")
		if ResourceLoader.exists(shot):
			var bg2 := TextureRect.new()
			bg2.texture = load(shot)
			bg2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			bg2.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			bg2.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			bg2.modulate = Color(0.32, 0.3, 0.28, 1.0)
			_root.add_child(bg2)
			_root.move_child(bg2, 1)
	var title := UITheme.title_label(name, 76, Color(0.9, 0.88, 0.82))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(title)
	if String(c.get("type", "")) == "nove":
		var dnames := ["Začátečník", "Vyšetřovatel", "Specialista", "Expert"]
		var sub := UITheme.title_label("%s  ·  %d jmen ve službě" % [dnames[clampi(int(c.get("diff", 0)), 0, 3)], (c.get("persons", []) as Array).size()], 28, Color(0.8, 0.76, 0.68))
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vb.add_child(sub)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	vb.add_child(row)
	_bar = Control.new()
	_bar.custom_minimum_size = Vector2(520, 3)
	_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_bar.draw.connect(_draw_bar)
	row.add_child(_bar)
	_pct = UITheme.title_label("0 %", 22, Color(0.78, 0.22, 0.17))
	_pct.custom_minimum_size.x = 64
	row.add_child(_pct)
	_root.modulate.a = 0.0
	create_tween().tween_property(_root, "modulate:a", 1.0, 0.4)


func _process(delta: float) -> void:
	_t += delta
	_shown = move_toward(_shown, _value, delta * 1.5)
	_pct.text = "%d %%" % int(round(_shown * 100.0))
	_bar.queue_redraw()


func _draw_bar() -> void:
	var w := _bar.size.x
	_bar.draw_rect(Rect2(0, 1, w, 1), Color(1, 1, 1, 0.12))
	var fill := w * _shown
	_bar.draw_rect(Rect2(0, 0, fill, 3), Color(0.78, 0.2, 0.15))
	# jiskra na konci pruhu
	var a := 0.55 + 0.45 * sin(_t * 6.0)
	_bar.draw_circle(Vector2(fill, 1.5), 3.5, Color(1.0, 0.45, 0.35, a))


func set_progress(v: float, _text: String) -> void:
	_value = clampf(v, 0.0, 1.0)


func finish() -> void:
	_value = 1.0
	_shown = 1.0
	var tw := create_tween()
	tw.tween_property(_root, "modulate:a", 0.0, 1.0)
	await tw.finished
	queue_free()
