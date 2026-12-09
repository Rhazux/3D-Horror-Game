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
## Pokud je nastaveno, volá se místo běžné interakce (např. dveře s řetězem).
var interact_override: Callable
var prompt_override := ""

var is_open := false
## Dveře se otevírají od hráče (ne proti němu) – křídlo ho nikdy nevtlačí do kouta.
@export var swing_away := false
var swing := 0.0                 # skutečný úhel otevření (znaménko podle strany hráče)
var _pivot: Node3D
var _body: AnimatableBody3D
var _tween: Tween
var _busy := false
var hinge_material := "wood"
var _motion: AudioStreamPlayer3D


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
	else:
		Geo.box(_body, Vector3(width - 0.02, height, 0.05), Vector3(width * 0.5, height * 0.5, 0), Mats.metal_cream())


func get_prompt() -> String:
	if _busy:
		return ""
	if prompt_override != "":
		return prompt_override
	return tr("door.close") if is_open else tr("door.open")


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
	_busy = true
	_stop_motion()
	if sound:
		GameState.play_3d("latch_press",handle_pos(),-11,randf_range(.92,1.06),1.4,11)
		var clip := "hinge_metal" if hinge_material=="metal" else "hinge_wood"
		_motion=GameState.OCCLUDED_AUDIO.new()
		_motion.stream=GameState.sound(clip)
		_motion.bus="SFX"
		_motion.unit_size=1.6
		_motion.max_distance=16
		_motion.volume_db=-14
		_motion.pitch_scale=randf_range(.91,1.08)*clampf(speed,.64,1.6)
		_pivot.add_child(_motion)
		_motion.position=Vector3(.035,height*.58,0)
		_motion.play()
	_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if v and swing == 0.0:
		swing = open_angle
	_tween.tween_property(_pivot, "rotation:y", deg_to_rad(swing if v else 0.0), 1.2 / speed)
	_tween.tween_callback(func() -> void:
		_busy=false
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

func restore_open(angle := 0.0) -> void:
	_stop_motion()
	if _tween:
		_tween.kill()
	is_open = true
	_busy = false
	swing = angle if angle != 0.0 else open_angle
	_pivot.rotation.y = deg_to_rad(swing)


## Prudké zabouchnutí (hororová událost).
func slam() -> void:
	set_open(false, 5.0, false)
	GameState.play_3d("door_slam", handle_pos(), 2.0)


## Pomalé samovolné zavření se skřípěním.
func creak_shut() -> void:
	set_open(false, 0.3, true)


func handle_pos() -> Vector3:
	return _pivot.global_transform * Vector3(width - 0.1, 1.05, 0)
