extends StaticBody3D
## Interakční objem a výstavní předmět mají společný lokální počátek.

signal inspected(id: String)

const PRINTS := "res://assets/investigation/"
const PROMPTS := {
	"transfer": "Prohlédnout převozní lístek",
	"blood_room": "Odebrat vzorek z bočnice",
	"carbon": "Zajistit průklep formuláře",
	"recording": "Převinout služební záznamník",
	"blood_archive": "Odebrat vzorek z úchytu",
	"statement": "Zajistit výpověď a rozpis",
	"ledger": "Prozkoumat provozní výpis",
	"terminal": "Použít laboratorní terminál"
}

var evidence_id: String
var case_file
var cover: Node3D
var revealed := false
var _busy := false


func configure(id: String, model) -> void:
	evidence_id = id
	case_file = model
	name = "Evidence_" + id
	collision_layer = 2
	collision_mask = 0


func _ready() -> void:
	match evidence_id:
		"terminal":
			Props.spawn(self, "case_terminal", Vector3.ZERO, 0, false)
			_print("terminal", Vector2(0.284, 0.171), Vector3(-0.11, 1.062, 0.110), false)
			Geo.collider(self, Vector3(0.69, 0.875, 0.49), Vector3(0, 0.4375, 0))
			_hit(Vector3(0.73, 0.49, 0.52), Vector3(0, 0.97, 0))
		"recording":
			Props.spawn(self, "case_recorder", Vector3.ZERO, 0, false)
			_hit(Vector3(0.27, 0.085, 0.19), Vector3(0, 0.043, 0))
		"blood_room", "blood_archive":
			if evidence_id == "blood_room":
				# Kovová objímka na skutečné posuvné bočnici v pokoji 104.
				Geo.box(self, Vector3(0.14, 0.052, 0.037), Vector3.ZERO, Mats.metal_cream())
			_print("trace", Vector2(0.14, 0.068), Vector3(0, 0, 0.020) if evidence_id == "blood_room" else Vector3.ZERO, false)
			_hit(Vector3(0.31, 0.16, 0.15), Vector3(0, 0.02, 0.02))
		_:
			var is_folder := evidence_id == "statement"
			Props.spawn(self, "case_folio" if is_folder else "case_board", Vector3.ZERO, 0, false)
			_print(evidence_id, Vector2(0.201, 0.277), Vector3(0.001, 0.0123, 0.002), true)
			_hit(Vector3(0.26, 0.065, 0.32), Vector3(0, 0.0325, 0))
			if evidence_id in ["carbon", "statement"]:
				cover = Geo.node(self, Vector3(0, 0.020, -0.14))
				var binding: Material = Mats.leather(Color(0.16, 0.22, 0.17)) if evidence_id == "carbon" else Mats.solid(Color(0.49, 0.41, 0.29), 0.96)
				Geo.box(cover, Vector3(0.218, 0.006, 0.28), Vector3(0, 0, 0.14), binding)
				if evidence_id == "statement":
					Geo.label(cover, "B / 17", Vector3(-0.055, 0.0034, 0.075), Vector3(-90, 0, 0), 32, 0.00064)
					Geo.box(cover, Vector3(0.037, 0.0008, 0.019), Vector3(0.07, 0.0036, 0.235), Mats.solid(Color(0.57, 0.21, 0.13), 0.92))
			elif evidence_id == "transfer":
				# Stolní závěs na klíče za kartou příjmu.
				for x in [-0.106, 0.106]:
					Geo.cyl(self, 0.005, 0.145, Vector3(x, 0.073, -0.15), Mats.chrome(), Vector3.ZERO, 8)
				Geo.box(self, Vector3(0.225, 0.018, 0.014), Vector3(0, 0.143, -0.15), Mats.wood())
				for x in [-0.054, 0.039]:
					Geo.torus(self, 0.009, 0.012, Vector3(x, 0.124, -0.141), Mats.chrome(), Vector3(90, 0, 0))
					Geo.box(self, Vector3(0.008, 0.031, 0.004), Vector3(x, 0.104, -0.14), Mats.chrome())


func _hit(dimensions: Vector3, center: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = dimensions
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = center
	add_child(collision)


func _print(file: String, size_m: Vector2, center: Vector3, flat: bool) -> void:
	var image: Texture2D = load(PRINTS + file + ".png")
	var paper := StandardMaterial3D.new()
	paper.albedo_texture = image
	paper.roughness = 0.88
	if file == "trace":
		paper.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		paper.alpha_scissor_threshold = 0.33
	if file == "terminal":
		paper.emission_enabled = true
		paper.emission_texture = image
		paper.emission_energy_multiplier = 0.65
	var quad := QuadMesh.new()
	quad.size = size_m
	var surface := Geo.mesh(self, quad, paper, center, Vector3(-90, 0, 0) if flat else Vector3.ZERO, false)
	surface.visibility_range_end = 16.0


func get_prompt() -> String:
	if _busy:
		return ""
	if cover and not revealed:
		return "Nadzvednout kožený savák" if evidence_id == "carbon" else "Prohlédnout obálku B/17"
	if case_file.has_evidence(evidence_id):
		return "Otevřít záznam ve spise"
	return PROMPTS[evidence_id]


func interact(_player: Node) -> void:
	if _busy:
		return
	if cover and not revealed:
		_busy = true
		GameState.play_3d("paper", global_position, -10.0)
		var flip := create_tween().set_trans(Tween.TRANS_SINE)
		flip.tween_property(cover, "rotation:x", deg_to_rad(-108), 0.38)
		await flip.finished
		revealed = true
		_busy = false
		var finding := "Na savý papír se otisklo číslo převozu. Pod ním leží průklep." if evidence_id == "carbon" else "Pod chlopní obálky je přeložený rozpis směn a dopis pro komisi."
		GameState.show_message(finding, 3.5)
		return
	if case_file.SAMPLES.has(evidence_id) and not case_file.has_evidence(evidence_id):
		_busy = true
		GameState.play_3d("sample_seal", global_position, -6.0)
		# Krátký viditelný odběr v místě zásahu, bez procesu běžícího každý snímek.
		var swab := Geo.node(self, Vector3(0.06, 0.05, 0.21))
		swab.rotation_degrees = Vector3(70, 15, -12)
		Geo.cyl(swab, 0.0025, 0.12, Vector3.ZERO, Mats.wood(), Vector3.ZERO, 8)
		Geo.cyl(swab, 0.006, 0.024, Vector3(0, -0.067, 0), Mats.sheet(), Vector3.ZERO, 8)
		var motion := create_tween().set_trans(Tween.TRANS_SINE)
		motion.tween_property(swab, "position", Vector3(0.02, 0.02, 0.081), 0.28)
		motion.tween_property(swab, "position:x", -0.026, 0.24)
		motion.tween_property(swab, "position:z", 0.21, 0.26)
		await motion.finished
		swab.queue_free()
		_busy = false
	inspected.emit(evidence_id)
