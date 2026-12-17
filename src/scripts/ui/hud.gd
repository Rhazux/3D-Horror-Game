class_name HUD
extends CanvasLayer
## Herní rozhraní: zaměřovací bod, výzva k interakci, aktuální úkol, zprávy, inventář a post-processing.

var _post: ColorRect
var _dot: Control
var _prompt: Label
var _obj_box: VBoxContainer
var _obj_label: Label
var _msg: Label
var _notices: VBoxContainer
var _inv: VBoxContainer
var _title: VBoxContainer
var _title_bg: TextureRect   # tmavá skvrna za titulkem (čitelnost proti světlu)
var _msg_tween: Tween
var _focused := false
var _field_kit: Control
var _case_status: Label


func _ready() -> void:
	layer = 5
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = UITheme.get_theme()
	add_child(root)

	_post = ColorRect.new()
	_post.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_post.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sm := ShaderMaterial.new()
	sm.shader = load("res://assets/shaders/post.gdshader")
	_post.material = sm
	root.add_child(_post)

	_dot = Control.new()
	_dot.set_anchors_preset(Control.PRESET_CENTER)
	_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dot.draw.connect(_draw_dot)
	root.add_child(_dot)

	_prompt = Label.new()
	_prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_prompt.offset_left = -400
	_prompt.offset_right = 400
	# Keep inspection targets clear, including the lever on the ward call box.
	_prompt.anchor_top = .62
	_prompt.anchor_bottom = .62
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.visible=false
	_prompt.add_theme_font_size_override("font_size", GameState.reading_points(25,28,31))
	_prompt.add_theme_font_override("font", preload("res://assets/fonts/LiberationSans-Bold.ttf"))
	_prompt.add_theme_color_override("font_color", Color("#fff9e8"))
	_prompt.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_prompt.add_theme_constant_override("shadow_offset_x", 2)
	_prompt.add_theme_constant_override("shadow_offset_y", 2)
	_prompt.add_theme_color_override("font_outline_color", Color(0.035,0.025,0.018,0.92))
	_prompt.add_theme_constant_override("outline_size", 6)
	_backing(_prompt)
	_prompt.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_prompt.offset_top=0
	_prompt.offset_bottom=10
	_prompt.grow_horizontal=Control.GROW_DIRECTION_BOTH
	root.add_child(_prompt)
	if DisplayServer.get_name() != "headless":
		_prime_prompt.call_deferred()

	_obj_box = VBoxContainer.new()
	_obj_box.position = Vector2(48, 40)
	_obj_box.add_theme_constant_override("separation", 7)
	root.add_child(_obj_box)
	var head := UITheme.label(tr("hud.current_objective").to_upper(), 21, Color("#ffcf83"))
	head.add_theme_font_override("font", load("res://assets/fonts/Anton-Regular.ttf"))
	_obj_box.add_child(head)
	_obj_label = UITheme.label("", GameState.reading_points(23,26,29), Color("#fff9e8"))
	_obj_label.add_theme_font_override("font", preload("res://assets/fonts/LiberationSans-Bold.ttf"))
	_obj_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_obj_label.custom_minimum_size.x = 564
	_obj_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_obj_label.add_theme_constant_override("shadow_offset_x", 2)
	_obj_label.add_theme_constant_override("shadow_offset_y", 2)
	for element in [head, _obj_label]:
		element.add_theme_color_override("font_outline_color", Color(0,0,0,.9))
		element.add_theme_constant_override("outline_size", 4)
	_obj_box.add_child(_obj_label)
	_obj_box.modulate.a = 0.0

	# A single bottom-up column owns notifications and diegetic captions.
	_notices = VBoxContainer.new()
	_notices.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_notices.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_notices.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_notices.anchor_left = .065
	_notices.anchor_right = .935
	_notices.offset_left = 0
	_notices.offset_right = 0
	_notices.offset_top = -126
	_notices.offset_bottom = -126
	_notices.add_theme_constant_override("separation", 13)
	root.add_child(_notices)
	_msg = Label.new()
	_msg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_msg.vertical_alignment=VERTICAL_ALIGNMENT_BOTTOM
	_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_msg.add_theme_font_size_override("font_size", GameState.reading_points(27,30,33))
	_msg.add_theme_font_override("font", load("res://assets/fonts/CrimsonText-SemiBold.ttf"))
	_msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_msg.add_theme_color_override("font_color", Color("#fff9e8"))
	_msg.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 1))
	_msg.add_theme_constant_override("shadow_offset_x", 2)
	_msg.add_theme_constant_override("shadow_offset_y", 2)
	_msg.modulate.a = 0.0
	_msg.add_theme_color_override("font_outline_color", Color(0,0,0,.94))
	_msg.add_theme_constant_override("outline_size", 4)
	_backing(_msg)
	_notices.add_child(_msg)
	_msg.hide()
	_notices.resized.connect(_fit_prompt)
	_obj_box.item_rect_changed.connect(_fit_prompt)

	_case_status = UITheme.label("", GameState.reading_points(18,21,24), Color("#fff5db"))
	_case_status.add_theme_font_override("font",preload("res://assets/fonts/LiberationSans-Bold.ttf"))
	_case_status.add_theme_color_override("font_outline_color", Color("#071517e8"))
	_case_status.add_theme_constant_override("outline_size",5)
	_case_status.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	_case_status.offset_left = 48
	_case_status.offset_top = -72
	_case_status.offset_right = 48
	_case_status.add_theme_color_override("font_shadow_color", Color.BLACK)
	_case_status.add_theme_constant_override("shadow_offset_y", 2)
	root.add_child(_case_status)
	case_status(0, false)

	# Keep access items independent of the bottom tool tray at every text scale.
	_inv = VBoxContainer.new()
	_inv.name = "AccessItems"
	_inv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_inv)
	_inv.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_inv.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_inv.offset_right = -48
	_inv.offset_left = -600
	_inv.offset_top = 40
	_inv.offset_bottom = 40
	_inv.add_theme_constant_override("separation", 6)

	_title_bg = TextureRect.new()
	var g := GradientTexture2D.new()
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(1.0, 0.5)
	var gr := Gradient.new()
	gr.set_color(0, Color(0, 0, 0, 0.66))
	gr.set_color(1, Color(0, 0, 0, 0))
	g.gradient = gr
	_title_bg.texture = g
	_title_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	# arrival title sits high and small, so the room and the crosshair stay free
	_title_bg.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_title_bg.offset_left = -700
	_title_bg.offset_right = 700
	_title_bg.offset_top = -40
	_title_bg.offset_bottom = 200
	_title_bg.modulate.a = 0.0
	_title_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title = VBoxContainer.new()
	_title.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_title.offset_left = -600
	_title.offset_right = 600
	_title.offset_top = 40
	_title.offset_bottom = 150
	_title.alignment = BoxContainer.ALIGNMENT_CENTER
	_title.modulate.a = 0.0
	_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_title_bg)
	root.add_child(_title)

	GameState.objective_changed.connect(_on_objective)
	GameState.notify.connect(_on_notify)
	GameState.inventory_changed.connect(_on_inventory)
	_on_inventory() # Restored inventory can precede HUD construction.
	if GameState.objective != "":
		_on_objective(GameState.objective)


var case_label := "104"
var case_total := 7


func case_status(count: int, solved: bool) -> void:
	# U nového případu hráč celkový počet stop nezná – ukazuje se jen to, co už má.
	var tail := (tr("hud.secured") % [count, case_total]) if case_total > 0 else (tr("hud.found") % count)
	_case_status.text = "[%s]  %s   /   %s" % [preload("res://scripts/cases/case_brief.gd").key_name("journal"),tr("hud.case_id").format({"code": case_label}), tr("hud.closed") if solved else tail]

	_layout_case_status()

func attach_field_kit(kit:Control) -> void:
	_field_kit=kit
	kit.item_rect_changed.connect(_layout_case_status)
	_case_status.get_parent_control().resized.connect(_layout_case_status)
	_layout_case_status.call_deferred()

func _layout_case_status() -> void:
	if not is_instance_valid(_field_kit):return
	var font:=_case_status.get_theme_font("font")
	var points:=_case_status.get_theme_font_size("font_size")
	var text_end:=_case_status.global_position.x+font.get_string_size(_case_status.text,HORIZONTAL_ALIGNMENT_LEFT,-1,points).x
	_case_status.offset_right = ceilf(text_end) + 2.0
	var dock:=_field_kit.get_global_rect()
	var top:float=-72.0
	if text_end+14.0>dock.position.x:
		top=minf(top,dock.position.y-_case_status.get_parent_control().size.y-font.get_height(points)-10.0)
	_case_status.offset_top=top
	_case_status.offset_bottom=top+font.get_height(points)
	# The case label moves above the tray on narrow screens. Reserve both
	# footprints, including the outline and the selected pocket's short lift.
	var bottom := _notices.get_parent_control().get_global_rect().end.y
	var safe_edge := minf(dock.position.y, _case_status.global_position.y) - bottom - 18.0
	_notices.offset_top = safe_edge
	_notices.offset_bottom = safe_edge
	_fit_prompt()

func _backing(label:Label) -> void:
	var paper:=StyleBoxFlat.new()
	paper.bg_color=Color("#081312d9")
	paper.set_corner_radius_all(6)
	paper.content_margin_top=4
	paper.content_margin_bottom=5
	paper.content_margin_left=12
	paper.content_margin_right=12
	label.add_theme_stylebox_override("normal",paper)

func attach_caption(label: Label) -> void:
	_backing(label)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.hide()
	_notices.add_child(label)

func _fit_prompt() -> void:
	# Interaction hints are redundant when the open tray covers the reticle.
	if not is_instance_valid(_field_kit): return
	var ceiling := _notices.get_global_rect().position.y - 12.0
	_prompt.visible = not _prompt.text.is_empty() and _notices.visible and _prompt.get_global_rect().end.y < ceiling
	# On a tall open tray, the short-lived notice takes priority. The current
	# objective returns with the same tween and text as soon as space allows.
	_obj_box.visible = _notices.visible and _obj_box.get_global_rect().end.y < ceiling


# Prepare the interaction typeface while the case file is opening. The
# label draws three independent glyph caches (fill, edge, drop shadow).
# Use the actual theme metrics, including accessibility sizes. No UI input
# or extra draw commands are attached to a viewport.
func _prime_prompt() -> void:
	var font := _prompt.get_theme_font("font")
	var points := _prompt.get_theme_font_size("font_size")
	var outlines := [0, _prompt.get_theme_constant("outline_size"), _prompt.get_theme_constant("shadow_outline_size")]
	var server := TextServerManager.get_primary_interface()
	for fid: RID in font.get_rids():
		for outline: int in outlines:
			var size := Vector2i(points, outline)
			for first in range(32, 127, 24):
				if not is_inside_tree() or _prompt.visible:
					return
				server.font_render_range(fid, size, first, mini(first + 23, 126))
				await get_tree().process_frame
			server.font_render_range(fid, size, 8211, 8212)
			server.font_render_range(fid, size, 8217, 8217)
			server.font_render_range(fid, size, 183, 183)


func bind(p: Player) -> void:
	p.focus_changed.connect(_on_focus)


func _draw_dot() -> void:
	var centre := _dot.size*.5
	if _focused:
		_dot.draw_arc(centre,7.0,0.0,TAU,24,Color("#201d19dc"),3.0,true)
		_dot.draw_arc(centre,7.0,0.0,TAU,24,Color("#f4cf8b"),1.5,true)
	_dot.draw_circle(centre,1.8 if _focused else 1.4,Color("#f4efe3dd"))


func _on_focus(prompt: String) -> void:
	_focused = prompt != "" and prompt != "Move closer"
	_prompt.self_modulate = Color.WHITE if _focused else Color("#ffdda1")
	_prompt.text = preload("res://scripts/cases/case_brief.gd").key_name("interact") + " — " + prompt.trim_prefix("[E] ") if _focused else prompt
	if not prompt.is_empty():
		var length:=_prompt.get_theme_font("font").get_string_size(_prompt.text,HORIZONTAL_ALIGNMENT_LEFT,-1,_prompt.get_theme_font_size("font_size")).x
		var span:=minf(605.,maxf(92.,length*.5+22.))
		_prompt.offset_left=-span
		_prompt.offset_right=span
	_prompt.visible=not _prompt.text.is_empty()
	_fit_prompt()
	_dot.queue_redraw()


func _on_objective(text: String) -> void:
	var tw := create_tween()
	tw.tween_property(_obj_box, "modulate:a", 0.0, 0.25)
	tw.tween_callback(func() -> void: _obj_label.text = text)
	tw.tween_property(_obj_box, "modulate:a", 1.0, 0.6)
	tw.tween_property(_obj_label, "modulate", Color(1.4, 1.2, 1.0), 0.2)
	tw.tween_property(_obj_label, "modulate", Color.WHITE, 0.8)


func _on_notify(text: String, duration: float) -> void:
	if _msg_tween:
		_msg_tween.kill()
	_msg.text = text
	_msg.visible = not text.is_empty()
	_msg_tween = create_tween()
	_msg_tween.tween_property(_msg, "modulate:a", 1.0, 0.25)
	_msg_tween.tween_interval(duration)
	_msg_tween.tween_property(_msg, "modulate:a", 0.0, 0.8)
	_msg_tween.tween_callback(_msg.hide)


func _on_inventory() -> void:
	for child in _inv.get_children():
		_inv.remove_child(child)
		child.queue_free()
	for id: String in GameState.inventory:
		var chip := PanelContainer.new()
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chip.size_flags_horizontal = Control.SIZE_SHRINK_END
		var backing := StyleBoxFlat.new()
		backing.bg_color = Color("#091615df")
		backing.set_border_width_all(1)
		backing.border_color = Color("#96aaa461")
		backing.set_corner_radius_all(6)
		backing.content_margin_left = 10
		backing.content_margin_right = 14
		backing.content_margin_top = 3
		backing.content_margin_bottom = 3
		chip.add_theme_stylebox_override("panel", backing)
		var box := HBoxContainer.new()
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_theme_constant_override("separation", 10)
		var icon := TextureRect.new()
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.texture = load("res://assets/textures/icon_%s.png" % id)
		icon.custom_minimum_size = Vector2(44, 44)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		box.add_child(icon)
		var label := UITheme.label(GameState.item_name(id), GameState.reading_points(18,21,24), Color("#fff5db"))
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		box.add_child(label)
		chip.add_child(box)
		_inv.add_child(chip)


var _arrival: Tween

func show_title(title: String, sub: String) -> void:
	if _arrival: _arrival.kill()
	# Keep the live objective intact underneath the title transition.
	_obj_box.position.y = 184.0
	_inv.position.y = 184.0
	for c in _title.get_children():
		c.queue_free()
	var t := UITheme.title_label(title, 52, Color(0.93, 0.91, 0.85))
	t.add_theme_font_override("font", load("res://assets/fonts/Anton-Regular.ttf"))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var available:=minf(1200.0,get_viewport().get_visible_rect().size.x-96)
	_title.offset_left=-available*.5
	_title.offset_right=available*.5
	var text_width:=t.get_theme_font("font").get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,52).x
	t.add_theme_font_size_override("font_size",clampi(int(52*available/maxf(text_width,1.0)),34,52))
	t.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.55))
	t.add_theme_constant_override("outline_size", 10)
	_title.add_child(t)
	var s := UITheme.label(sub, 21, Color(0.86, 0.8, 0.7))
	s.add_theme_font_override("font", load("res://assets/fonts/CrimsonText-SemiBold.ttf"))
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	s.add_theme_constant_override("outline_size", 6)
	_title.add_child(s)
	var tw := create_tween()
	_arrival=tw
	tw.tween_interval(0.5)
	tw.tween_property(_title, "modulate:a", 1.0, 0.8)
	tw.parallel().tween_property(_title_bg, "modulate:a", 0.7, 0.8)
	tw.tween_interval(2.0)
	tw.tween_property(_title, "modulate:a", 0.0, 1.0)
	tw.parallel().tween_property(_title_bg, "modulate:a", 0.0, 1.0)
	var settle := 0.0 if GameState.calm_motion else 0.26
	tw.tween_property(_obj_box, "position:y", 40.0, settle).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(_inv, "position:y", 40.0, settle).set_trans(Tween.TRANS_SINE)


func _post_mat() -> ShaderMaterial:
	return _post.material as ShaderMaterial


## Záblesk, zkreslení a aberace při jumpscaru.
func fx_scare(intensity: float = 1.0) -> void:
	if GameState.calm_motion:
		intensity *= 0.25
	intensity *= [0.4, 1.0, 1.3][clampi(GameState.horror, 0, 2)]
	var m := _post_mat()
	var tw := create_tween().set_parallel()
	m.set_shader_parameter("flash", 0.55 * intensity)
	m.set_shader_parameter("distortion", 1.0 * intensity)
	tw.tween_method(func(v: float) -> void: m.set_shader_parameter("flash", v), 0.55 * intensity, 0.0, 0.35)
	tw.tween_method(func(v: float) -> void: m.set_shader_parameter("distortion", v), 1.0 * intensity, 0.0, 1.2)


func set_fear(v: float) -> void:
	_post_mat().set_shader_parameter("fear", clampf(v, 0.0, 1.0))


## Krátké zatmění obrazovky.
func blackout(duration: float) -> void:
	var m := _post_mat()
	m.set_shader_parameter("blackout", 1.0)
	await get_tree().create_timer(duration).timeout
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void: m.set_shader_parameter("blackout", v), 1.0, 0.0, 0.25)


func set_hud_visible(v: bool) -> void:
	_obj_box.visible = v
	_prompt.visible = v
	_dot.visible = v
	_inv.visible = v
	_notices.visible = v
	if v: _fit_prompt()
