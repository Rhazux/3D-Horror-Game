class_name Ambience
extends Node
## Zvuková atmosféra: hluboký drone, vítr a déšť za okny, bouřka s blesky, kapání vody a občasné vzdálené zvuky.

var level: HospitalLevel
var player: Player
var _drips: Array[Vector3] = []
var _drip_t := 2.0
var _distant_t := 25.0
var _storm_t := 18.0
var _drone: AudioStreamPlayer


func setup(l: HospitalLevel, p: Player) -> void:
	add_to_group("ambience")
	level = l
	player = p
	_drips = l.drip_positions
	_drone = AudioStreamPlayer.new()
	_drone.stream = GameState.loop_stream("drone_loop")
	_drone.bus = "Ambient"
	_drone.volume_db = -11.0
	add_child(_drone)
	_drone.play()
	for wp: Vector3 in l.window_positions:
		var w := AudioStreamPlayer3D.new()
		w.stream = GameState.loop_stream("wind_loop")
		w.bus = "Ambient"
		w.volume_db = -9.0
		w.unit_size = 2.5
		w.max_distance = 16.0
		add_child(w)
		w.global_position = wp
		w.play(randf_range(0.0, 20.0))
		# déšť bubnující do skla
		var rn := AudioStreamPlayer3D.new()
		rn.stream = GameState.loop_stream("rain_loop")
		rn.bus = "Ambient"
		rn.volume_db = -13.0
		rn.unit_size = 2.0
		rn.max_distance = 12.0
		add_child(rn)
		rn.global_position = wp
		rn.play(randf_range(0.0, 18.0))


func _process(delta: float) -> void:
	_drip_t -= delta
	if _drip_t <= 0.0 and _drips.size() > 0:
		_drip_t = randf_range(1.8, 4.5)
		var p: Vector3 = _drips[randi() % _drips.size()]
		GameState.play_3d("drip_%d" % randi_range(1, 3), Vector3(p.x, 0.05, p.z), -8.0, randf_range(0.85, 1.15), 2.0, 14.0)
	_storm_t -= delta
	if _storm_t <= 0.0:
		_storm_t = randf_range(35.0, 75.0)
		level.lightning_flash(randf_range(0.45, 1.0))
	_distant_t -= delta
	if _distant_t <= 0.0:
		_distant_t = randf_range(28.0, 50.0)
		_distant_sound()


func _distant_sound() -> void:
	var spots: Array[Vector3] = [Vector3(0.5, 1.5, -5.0), Vector3(11, 1.5, -9), Vector3(11, 1.5, 0), Vector3(6, 1.5, -11),
		Vector3(13, 1.5, 12), Vector3(-2, 1.5, 12), Vector3(0.5, 1.5, -21), Vector3(10.5, 1.5, -21), Vector3(6, 1.5, -24),
		Vector3(17, 1.5, 5), Vector3(24, 1.5, 3), Vector3(31, 1.5, 5), Vector3(27, 1.5, 15), Vector3(17, 1.5, 15)]
	var far: Array[Vector3] = []
	for s in spots:
		if s.distance_to(player.global_position) > 9.0:
			far.append(s)
	if far.is_empty():
		return
	var pos: Vector3 = far[randi() % far.size()]
	var snd: String = ["distant_metal", "knock", "door_close", "breath", "whisper", "ghost_steps"][randi() % 6]
	GameState.play_3d(snd, pos, -10.0, randf_range(0.8, 1.0), 3.0, 30.0)


func power_restored() -> void:
	var hum := AudioStreamPlayer3D.new()
	hum.stream = GameState.loop_stream("power_hum_loop")
	hum.bus = "Ambient"
	hum.volume_db = -12.0
	hum.unit_size = 2.0
	hum.max_distance = 12.0
	add_child(hum)
	hum.global_position = level.fuse_box.global_position
	hum.play()
