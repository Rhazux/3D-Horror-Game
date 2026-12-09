extends StaticBody3D
## Fyzická stopa samostatného případu. Interakční objem a model sdílejí počátek.
## Co se stane po použití, rozhoduje řadič vyšetřování (signál `used`).

signal used(id: String)

const PRINTS := "res://assets/investigation/"

var data: Dictionary
var evidence_id := ""
var kind := ""
var collected := false
var _busy := false


func configure(e: Dictionary) -> void:
	data = e
	evidence_id = e["id"]
	kind = e["kind"]
	name = "Stopa_" + evidence_id
	collision_layer = 2
	collision_mask = 0


func _ready() -> void:
	match kind:
		"terminal":
			Props.spawn(self, "case_terminal", Vector3.ZERO, 0, false)
			_print("terminal", Vector2(0.284, 0.171), Vector3(-0.11, 1.062, 0.110), false, true)
			Geo.collider(self, Vector3(0.69, 0.875, 0.49), Vector3(0, 0.4375, 0))
			_hit(Vector3(0.73, 0.49, 0.52), Vector3(0, 0.97, 0))
		"phone":
			# nástěnný služební telefon se seznamem linek
			Geo.box(self, Vector3(0.2, 0.28, 0.08), Vector3(0, 0, 0.04), Mats.solid(Color(0.52, 0.5, 0.42), 0.5))
			Geo.box(self, Vector3(0.05, 0.22, 0.06), Vector3(-0.06, 0.0, 0.11), Mats.solid(Color(0.12, 0.12, 0.11), 0.35))
			Geo.cyl(self, 0.035, 0.012, Vector3(0.04, 0.02, 0.085), Mats.chrome(), Vector3(90, 0, 0), 12)
			Geo.box(self, Vector3(0.32, 0.2, 0.004), Vector3(0, 0.3, 0.003), Mats.sheet())
			Geo.label(self, tr("sign.phone"), Vector3(0, 0.3, 0.007), Vector3.ZERO, 32, 0.0011, Color(0.15, 0.15, 0.15))
			_hit(Vector3(0.36, 0.6, 0.2), Vector3(0, 0.12, 0.08))
		"tape":
			Props.spawn(self, "case_recorder", Vector3.ZERO, 0, false)
			_hit(Vector3(0.3, 0.12, 0.22), Vector3(0, 0.05, 0))
		"sample":
			_print("trace", Vector2(0.24, 0.12), Vector3(0, 0.006, 0), true, false, true)
			# žlutý stanovací štítek s kódem vzorku
			Geo.box(self, Vector3(0.07, 0.05, 0.003), Vector3(0.22, 0.025, 0.0), Mats.solid(Color(0.95, 0.78, 0.12), 0.6), Vector3(-25, 0, 0))
			Geo.label(self, String(data.get("code", "A")), Vector3(0.22, 0.03, 0.012), Vector3(-25, 0, 0), 48, 0.0012, Color(0.1, 0.1, 0.1))
			_hit(Vector3(0.6, 0.16, 0.4), Vector3(0.05, 0.06, 0))
		"seat":
			Geo.label(self, tr("interact.seat_sign"), Vector3(0, 0.95, 0), Vector3(0, 0, 0), 40, 0.0014, Color(0.95, 0.8, 0.3)).billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
			_hit(Vector3(0.6, 1.0, 0.6), Vector3(0, 0.5, 0))
		"photo":
			var card := Geo.node(self)
			Geo.box(card, Vector3(0.16, 0.003, 0.115), Vector3(0, 0.0015, 0), Mats.solid(Color(0.92, 0.9, 0.84), 0.6))
			Geo.box(card, Vector3(0.14, 0.002, 0.09), Vector3(0, 0.0035, -0.004), Mats.solid(Color(0.18, 0.19, 0.18), 0.35))
			Geo.box(card, Vector3(0.06, 0.0015, 0.035), Vector3(0.025, 0.0048, 0.004), Mats.solid(Color(0.42, 0.42, 0.4), 0.4))
			_hit(Vector3(0.26, 0.06, 0.2), Vector3(0, 0.02, 0))
		"print":
			# kovové pouzdro služebního klíče se štítkem otisku
			Geo.box(self, Vector3(0.11, 0.025, 0.06), Vector3(0, 0.0125, 0), Mats.chrome(), Vector3.ZERO, false)
			Geo.box(self, Vector3(0.05, 0.006, 0.018), Vector3(0.075, 0.006, 0), Mats.solid(Color(0.7, 0.6, 0.3), 0.4, 0.8), Vector3.ZERO, false)
			Geo.box(self, Vector3(0.05, 0.035, 0.003), Vector3(-0.1, 0.02, 0.0), Mats.solid(Color(0.85, 0.85, 0.8), 0.6), Vector3(-25, 0, 0))
			Geo.label(self, String(data.get("code", "O")), Vector3(-0.1, 0.024, 0.004), Vector3(-25, 0, 0), 40, 0.0011, Color(0.1, 0.1, 0.1))
			_hit(Vector3(0.3, 0.1, 0.22), Vector3(0, 0.03, 0))
		"overlay":
			Geo.paper(self, Vector3(0, 0.002, 0), 0.0, "paper_a.png", 0.24)
			_hit(Vector3(0.3, 0.06, 0.34), Vector3(0, 0.02, 0))
		_:
			Props.spawn(self, "case_folio", Vector3.ZERO, 0, false)
			var cover := Mats.solid(Color(0.21,0.24,0.23),0.97)
			Geo.box(self,Vector3(0.193,0.0012,0.101),Vector3(0,0.0128,0.045),cover,Vector3.ZERO,false)
			var t := Geo.label(self, String(data.get("title", "")).to_upper(), Vector3(0, 0.0142, 0.045), Vector3(-90, 0, 0), 28, 0.0006, Color(0.94,0.91,0.80))
			t.shaded = false
			t.width = 300
			t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			if kind == "doc" and not str(data.get("front", "")).is_empty():
				var slip := Mats.solid(Color("#cec5ac"), 0.96)
				Geo.box(self, Vector3(.195, .0007, .125), Vector3(0, .0135, -.077), slip, Vector3.ZERO, false)
				var excerpt := str(data.front).replace("\n", " ").strip_edges()
				if excerpt.length() > 235:
					excerpt = excerpt.left(232).rsplit(" ", true, 1)[0] + "…"
				var ink := Geo.label(self, excerpt, Vector3(0, .0142, -.077), Vector3(-90, 0, 0), 24, .00028, Color("#24221f"))
				ink.width = 650
				ink.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				ink.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			_hit(Vector3(0.28, 0.07, 0.34), Vector3(0, 0.03, 0))


func _hit(dimensions: Vector3, center: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = dimensions
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = center
	add_child(collision)


func _print(file: String, size_m: Vector2, center: Vector3, flat: bool, glow := false, alpha := false) -> void:
	var image: Texture2D = load(PRINTS + file + ".png")
	var paper := StandardMaterial3D.new()
	paper.albedo_texture = image
	paper.roughness = 0.88
	if alpha:
		paper.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		paper.alpha_scissor_threshold = 0.33
	if glow:
		paper.emission_enabled = true
		paper.emission_texture = image
		paper.emission_energy_multiplier = 0.65
	var quad := QuadMesh.new()
	quad.size = size_m
	Geo.mesh(self, quad, paper, center, Vector3(-90, 0, 0) if flat else Vector3.ZERO, false)


func get_prompt() -> String:
	if _busy:
		return ""
	match kind:
		"terminal":
			return tr("interact.terminal")
		"phone":
			return tr("interact.phone")
		"seat":
			return tr("interact.seat") if not collected else tr("interact.seat_again")
		"sample":
			return tr("interact.sample").format({"code": data.get("code", "A")}) if not collected else tr("interact.sample_again")
		"print":
			return tr("interact.print").format({"code": data.get("code", "O")}) if not collected else tr("interact.print_again")
		"tape":
			return tr("interact.play") if not collected else tr("interact.replay")
		"photo":
			return tr("interact.photo") if not collected else tr("interact.see_photo")
		"overlay":
			return tr("interact.overlay") if not collected else tr("interact.see_note")
	return tr("interact.inspect").format({"document": data.get("title", "")}) if not collected else tr("interact.file")


func interact(_player: Node) -> void:
	if _busy:
		return
	if kind in ["print","sample"] and not collected:
		var scene:=get_tree().current_scene
		if scene and scene.has_method("_equip") and scene.file.held_tool!=kind:
			scene._equip(kind)
			GameState.show_message(tr("Swab ready. Interact with the stain to collect a sample.") if kind=="sample" else tr("Brush ready. Interact with the trace to lift the print."),3)
			scene._autosave()
			return
	if kind == "print" and not collected:
		_busy = true
		GameState.play_3d("paper", global_position, -10.0, 1.4)
		var brush := Geo.node(self, Vector3(0.0, 0.12, 0.0))
		Geo.cyl(brush, 0.004, 0.14, Vector3.ZERO, Mats.wood(), Vector3(30, 0, 0), 8)
		Geo.cyl(brush, 0.014, 0.04, Vector3(0, -0.08, 0.03), Mats.solid(Color(0.15, 0.15, 0.15)), Vector3(30, 0, 0), 8)
		var mo := create_tween().set_trans(Tween.TRANS_SINE)
		for k in 3:
			mo.tween_property(brush, "position:x", 0.04, 0.16)
			mo.tween_property(brush, "position:x", -0.04, 0.16)
		await mo.finished
		brush.queue_free()
		_busy = false
	if kind == "sample" and not collected:
		_busy = true
		GameState.play_3d("sample_seal", global_position, -6.0)
		var swab := Geo.node(self, Vector3(0.08, 0.12, 0.08))
		swab.rotation_degrees = Vector3(60, 15, -12)
		Geo.cyl(swab, 0.0025, 0.12, Vector3.ZERO, Mats.wood(), Vector3.ZERO, 8)
		Geo.cyl(swab, 0.006, 0.024, Vector3(0, -0.067, 0), Mats.sheet(), Vector3.ZERO, 8)
		var motion := create_tween().set_trans(Tween.TRANS_SINE)
		motion.tween_property(swab, "position", Vector3(0.02, 0.04, 0.0), 0.28)
		motion.tween_property(swab, "position:x", -0.05, 0.24)
		motion.tween_property(swab, "position:x", 0.05, 0.24)
		await motion.finished
		swab.queue_free()
		_busy = false
	if kind in ["print","sample"] and not collected:
		var scene:=get_tree().current_scene
		if scene and scene.has_method("_equip") and (scene.file.held_tool!=kind or not scene._can_act()):return
	used.emit(evidence_id)
