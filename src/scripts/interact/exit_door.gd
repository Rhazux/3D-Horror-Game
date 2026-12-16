class_name ExitDoor
extends Node3D
## Elektrické posuvné vstupní dveře. Počátek = střed otvoru na podlaze, vnitřek budovy je v -Z.

signal tried_without_power
signal opened

const PANEL_W := 1.3
const TRACK_Z := -0.19   # křídla jezdí 19 cm před osou zdi (uvnitř budovy)
var is_open := true
var powered := false
var fault_message := ""
var before_open: Callable
var submit_case: Callable
var _left: AnimatableBody3D
var _right: AnimatableBody3D
var _lamp_mat: StandardMaterial3D
var _busy := false


func _ready() -> void:
	_left = _make_panel(-1)
	_right = _make_panel(1)
	_place(1.0)
	# ovládací panel vedle dveří (uvnitř)
	# lišta s pojezdem nad dveřmi (dveře jezdí před zdí, ne skrz zárubeň)
	Geo.box(self, Vector3(PANEL_W * 4.0 + 0.2, 0.16, 0.12), Vector3(0, 2.70, TRACK_Z), Mats.solid(Color(0.3, 0.31, 0.31), 0.45, 0.7))
	var panel := Geo.node(self, Vector3(2.85, 1.25, -0.12))
	Geo.box(panel, Vector3(0.22, 0.32, 0.05), Vector3.ZERO, Mats.metal_white())
	Geo.box(panel, Vector3(0.12, 0.08, 0.01), Vector3(0, 0.07, -0.03), Mats.solid(Color(0.05, 0.05, 0.05), 0.3))
	_lamp_mat = Mats.emissive_unique(Color(1.0, 0.1, 0.05), 0.0)
	Geo.cyl(panel, 0.018, 0.02, Vector3(0, -0.06, -0.03), _lamp_mat, Vector3(90, 0, 0), 12)
	Geo.cyl(panel, 0.035, 0.02, Vector3(0, -0.06, -0.026), Mats.chrome(), Vector3(90, 0, 0), 16)
	var sb := Geo.collider(panel, Vector3(0.24, 0.34, 0.08), Vector3.ZERO)
	sb.set_meta("interact_target", self)
	Geo.label(panel, "OTEVŘÍT", Vector3(0, 0.12, -0.03), Vector3(0, 180, 0), 32, 0.0012, Color(0.15, 0.15, 0.15))


func _make_panel(side: int) -> AnimatableBody3D:
	var b := AnimatableBody3D.new()
	b.sync_to_physics = false
	add_child(b)
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(PANEL_W, 2.6, 0.06)
	cs.shape = sh
	cs.position = Vector3(0, 1.3, 0)
	b.add_child(cs)
	var fm := Mats.solid(Color(0.32, 0.33, 0.33), 0.45, 0.7)
	Geo.box(b, Vector3(PANEL_W, 0.08, 0.06), Vector3(0, 0.04, 0), fm)
	Geo.box(b, Vector3(PANEL_W, 0.06, 0.06), Vector3(0, 2.57, 0), fm)
	Geo.box(b, Vector3(0.06, 2.6, 0.06), Vector3(-PANEL_W * 0.5 + 0.03, 1.3, 0), fm)
	Geo.box(b, Vector3(0.06, 2.6, 0.06), Vector3(PANEL_W * 0.5 - 0.03, 1.3, 0), fm)
	Geo.box(b, Vector3(PANEL_W - 0.1, 2.45, 0.015), Vector3(0, 1.3, 0), Mats.glass())
	Geo.box(b, Vector3(PANEL_W - 0.1, 0.04, 0.07), Vector3(0, 1.0, 0), fm)
	# A folded lip on the active leaf seals the centre from both sides.
	# Front and back overlap the other frame in X only. Neither collides with it.
	if side == -1:
		var gasket := Mats.solid(Color(.067,.071,.074),.81)
		for face in [-1,1]:
			Geo.box(b,Vector3(.026,2.60,.005),Vector3(PANEL_W*.5,1.30,face*.038),gasket)
			Geo.box(b,Vector3(.010,2.60,.008),Vector3(PANEL_W*.5-.008,1.30,face*.033),gasket)
	b.set_meta("side", side)
	return b


func _place(t: float) -> void:
	# t = 0 zavřeno, 1 otevřeno
	var off := PANEL_W * 0.5 + t * (PANEL_W - 0.1)
	_left.position = Vector3(-off, 0, TRACK_Z)
	_right.position = Vector3(off, 0, TRACK_Z)


func get_prompt() -> String:
	if submit_case.is_valid():
		return tr("exit.prompt")
	if _busy or is_open:
		return ""
	return "Otevřít vstupní dveře"


func interact(_player: Node) -> void:
	if submit_case.is_valid():
		submit_case.call()
		return
	if _busy or is_open:
		return
	if not powered:
		GameState.play_3d("door_locked", global_position + Vector3(0, 1.1, -0.1), -4.0, 0.8)
		GameState.show_message(fault_message if fault_message != "" else "Dveře nereagují. Ovládání je bez proudu.", 4.0)
		tried_without_power.emit()
		return
	if before_open.is_valid() and not before_open.call():
		return
	open_doors()


func open_doors() -> void:
	_busy = true
	GameState.play_3d("sliding_door", global_position + Vector3(0, 2.3, -0.2), 0.0)
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_method(_place, 0.0, 1.0, 1.8)
	await tw.finished
	is_open = true
	_busy = false
	opened.emit()


## Zavření na začátku hry – rychlé a hlasité.
func slam_shut() -> void:
	_busy = true
	GameState.play_3d("sliding_door", global_position + Vector3(0, 2.3, -0.2), 0.0, 1.35)
	var tw := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_method(_place, 1.0, 0.0, 0.7)
	await tw.finished
	GameState.play_3d("door_slam", global_position + Vector3(0, 1.2, 0), 0.0, 1.2)
	is_open = false
	_busy = false
	_set_lamp(Color(1.0, 0.1, 0.05), 3.0)


func set_powered(v: bool) -> void:
	powered = v
	if v:
		_set_lamp(Color(0.1, 1.0, 0.3), 3.5)


func _set_lamp(c: Color, e: float) -> void:
	_lamp_mat.emission = c
	_lamp_mat.albedo_color = c.darkened(0.3)
	_lamp_mat.emission_energy_multiplier = e
