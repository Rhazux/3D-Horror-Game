class_name HingedDoor
extends Node3D
## Otočné dveře. Počátek uzlu = pant u podlahy, zavřené křídlo leží v lokální ose +X.
## Dveře mohou být zamčené na klíč (key_item) nebo trvale zamčené (key_item prázdný).

signal opened
signal closed
signal locked_attempt
signal unlocked

@export var width := 1.1
@export var height := 2.19
@export var open_angle := 90.0
@export var locked := false
@export var key_item := ""
@export var locked_message := "Zamčeno."
@export var model := "door_leaf"
## Klíč se po odemčení spotřebuje (příběh). Služební karta v samostatných případech ne.
@export var consume_key := true
## Skutečné rozměry křídla v modelu (šířka, výška); kování přesahuje do pantů a klik.
const SLAB := {"door_leaf": Vector2(1.096, 2.191), "door_leaf_wide": Vector2(1.296, 2.281), "or_door_leaf": Vector2(0.885, 2.28), "ward_door_leaf": Vector2(1.035, 2.38)}
const HALF_THICK := 0.025
## Osa otáčení leží v hraně líce křídla na straně, kam se otevírá (jako u skutečného pantu),
## takže otevřené křídlo nikdy nezajede do zárubně.
## Pokud je nastaveno, volá se místo běžné interakce (např. dveře s řetězem).
var interact_override: Callable
var prompt_override := ""

var is_open := false
## Dveře se otevírají od hráče (ne proti němu) – křídlo ho nikdy nevtlačí do kouta.
@export var swing_away := false
# A wide-throw hinge sits on the face of the frame. The closed leaf
# stays centred in the reveal. Other door models keep their own pivot.
var wide_throw := false
var brush_joint := false
const PARK_ANGLE := 171.0
const JAMB_OFFSET := .127
var swing := 0.0                 # skutečný úhel otevření (znaménko podle strany hráče)
var _pivot: Node3D
var _body: AnimatableBody3D
var _tween: Tween
var _busy := false
var hinge_material := "wood"
var _motion: AudioStreamPlayer3D
var _occlusion:OccluderInstance3D


func slab() -> Vector2:
	var v: Vector2 = SLAB.get(model, Vector2(width - 0.02, height))
	return Vector2(minf(v.x, width), minf(v.y, height))


## Přesune osu na líc křídla podle směru otevírání (jen u zavřeného křídla – bez skoku).
func _set_axis(angle_deg: float) -> void:
	if not is_instance_valid(_pivot) or absf(_pivot.rotation.y) > 0.001 or not SLAB.has(model):
		return
	var z := -(JAMB_OFFSET if wide_throw else HALF_THICK) * signf(angle_deg) if angle_deg != 0.0 else 0.0
	_pivot.position.z = z
	_body.position.z = -z


# Double-action offset hinge. The leaf first clears the rebate on its own
# edge, then the second knuckle carries it out past the face of the frame.
# At rest both offsets cancel. The body, hardware, occluder and collider travel together.
func set_leaf_angle(rad: float) -> void:
	if wide_throw:
		var extension := smoothstep(deg_to_rad(15.), deg_to_rad(58.), absf(rad))
		var z := -signf(rad) * lerpf(HALF_THICK, JAMB_OFFSET, extension)
		_pivot.position.z = z
		_body.position.z = -z
	# At the stile the square outer corner sweeps almost 1.4 mm further
	# than the centre line. A small lift-off cam clears the other leaf
	# and its rubber seal before the main swing, in either direction.
	if brush_joint or model in ["ward_door_leaf","or_door_leaf"]:
		var angle := absf(rad)
		var takeup := minf(.0029,.088*sin(angle))
		_body.position.x = -takeup*(1.0-smoothstep(.053,.21,angle))
	_pivot.rotation.y = rad

func _ready() -> void:
	_pivot = Node3D.new()
	add_child(_pivot)
	_body = AnimatableBody3D.new()
	_body.sync_to_physics = false
	_pivot.add_child(_body)
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(width - 0.04, height, 0.07)
	cs.shape = sh
	cs.position = Vector3(width * 0.5, height * 0.5, 0)
	_body.add_child(cs)
	if Props.has_model(model):
		Props.spawn(_body, model, Vector3.ZERO, 0.0, false)
		if model=="or_door_leaf":
			# Twin theatre leaves meet on a flexible dark edge, carried by
			# each moving body so the seal travels with the door.
			Geo.box(_body, Vector3(.009,2.274,.026),Vector3(.881,1.14,0),Mats.rubber())
	else:
		Geo.box(_body, Vector3(width - 0.02, height, 0.05), Vector3(width * 0.5, height * 0.5, 0), Mats.metal_cream())


	# Only the opaque kick panel contributes. The glazing and its complete
	# sight line remain open; the occluder is disabled throughout every swing.
	if SLAB.has(model) and not "--qa-no-door-occlusion" in OS.get_cmdline_user_args():
		_occlusion=OccluderInstance3D.new()
		var box:=BoxOccluder3D.new()
		box.size=Vector3(slab().x-.09,1.10,.012)
		_occlusion.occluder=box
		_occlusion.position=Vector3(slab().x*.5,.60,0)
		_body.add_child(_occlusion)

func get_prompt() -> String:
	if _busy:
		return ""
	if prompt_override != "":
		return prompt_override
	return "Close door" if is_open else ("Check locked door" if locked else "Open door")


func interact(_player: Node) -> void:
	if _busy:
		return
	if interact_override.is_valid():
		interact_override.call()
		return
	if locked:
		if key_item != "" and GameState.has_item(key_item):
			locked = false
			if consume_key:
				GameState.remove_item(key_item)
			GameState.play_3d("door_unlock", handle_pos(), -2.0)
			GameState.show_message(tr("door.unlocked"))
			unlocked.emit()
			_busy = true
			await get_tree().create_timer(0.7, false).timeout
			_busy = false
			_aim_swing(_player)
			set_open(true)
		else:
			GameState.play_3d("door_locked", handle_pos(), -3.0)
			GameState.show_message(tr(locked_message))
			locked_attempt.emit()
		return
	if not is_open:
		_aim_swing(_player)
	set_open(not is_open)


func _aim_swing(p: Node) -> void:
	swing = open_angle
	if not swing_away or not (p is Node3D):
		return
	# zavřené křídlo leží v lokální +X; kladný úhel ho otočí do lokální −Z
	var side := (global_transform.affine_inverse() * (p as Node3D).global_position).z
	swing = absf(open_angle) * (1.0 if side > 0.0 else -1.0)


func set_open(v: bool, speed: float = 1.0, sound: bool = true) -> void:
	if _tween:
		_tween.kill()
	is_open = v
	if _occlusion:_occlusion.hide()
	_busy = true
	_stop_motion()
	if sound:
		GameState.play_3d("latch_press",handle_pos(),-11,randf_range(.92,1.06),1.4,11)
		var clip := "foley_swing_c" if hinge_material=="metal" else ("foley_swing_a" if v else "foley_swing_b")
		_motion=GameState.OCCLUDED_AUDIO.new()
		_motion.stream=GameState.sound(clip)
		_motion.bus="SFX"
		_motion.unit_size=1.6
		_motion.max_distance=16
		_motion.volume_db = -16.0 if clip == "foley_swing_b" else -13.0
		_motion.pitch_scale=randf_range(.91,1.08)*clampf(speed,.64,1.6)
		_pivot.add_child(_motion)
		_motion.position=Vector3(.035,height*.58,0)
		_motion.play()
	_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if v and swing == 0.0:
		swing = open_angle
	if v:
		_set_axis(swing)
	_tween.tween_method(set_leaf_angle,_pivot.rotation.y,deg_to_rad(swing if v else 0.0),(1.49 if wide_throw else 1.2)/speed)
	_tween.tween_callback(func() -> void:
		_busy=false
		if _occlusion:_occlusion.show()
		_stop_motion()
		if sound and not v:GameState.play_3d("latch_close",handle_pos(),-8,randf_range(.94,1.05),1.8,14))
	if v:
		opened.emit()
	else:
		closed.emit()


## Obnovení z uložené hry: otevřít okamžitě, bez zvuku a bez signálů (kolize se otočí s křídlem).
func _stop_motion() -> void:
	if is_instance_valid(_motion):
		_motion.stop()
		_motion.queue_free()
	_motion=null

func restore_closed() -> void:
	if _occlusion:_occlusion.show()
	_stop_motion()
	if _tween:
		_tween.kill()
	is_open = false
	_busy = false
	swing = 0.0
	set_leaf_angle(0.0)
	_set_axis(0.0)


func restore_open(angle := 0.0) -> void:
	if _occlusion:_occlusion.show()
	_stop_motion()
	if _tween:
		_tween.kill()
	is_open = true
	_busy = false
	swing = angle if angle != 0.0 else open_angle
	# Upgrade a saved square opening without changing its handing.
	if wide_throw: swing = signf(swing) * PARK_ANGLE
	set_leaf_angle(0.0)
	_set_axis(swing)
	set_leaf_angle(deg_to_rad(swing))


## Prudké zabouchnutí (hororová událost).
func slam() -> void:
	set_open(false, 5.0, false)
	GameState.play_3d("door_slam", handle_pos(), 2.0)


## Pomalé samovolné zavření se skřípěním.
func creak_shut() -> void:
	set_open(false, 0.3, true)


func handle_pos() -> Vector3:
	return _body.global_transform * Vector3(width - 0.1, 1.05, 0)
