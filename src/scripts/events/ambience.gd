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
	_whisper_wait=next_whisper()
	_distant_t=randf_range(28,85)
	_drips = l.drip_positions
	_drone = AudioStreamPlayer.new()
	_drone.stream = GameState.loop_stream("drone_loop")
	_drone.bus = "Ambient"
	_drone.volume_db = -17.5
	add_child(_drone)
	_drone.play()
	for wp: Vector3 in l.window_positions:
		var w := AudioStreamPlayer3D.new()
		w.stream = GameState.loop_stream("wind_loop")
		w.bus = "Ambient"
		w.volume_db = -12.5
		w.unit_size = 2.5
		w.max_distance = 16.0
		add_child(w)
		w.global_position = wp
		w.play(randf_range(0.0, 20.0))
		# déšť bubnující do skla
		var rn := AudioStreamPlayer3D.new()
		rn.stream = GameState.loop_stream("rain_loop")
		rn.bus = "Ambient"
		rn.volume_db = -16.5
		rn.unit_size = 2.0
		rn.max_distance = 12.0
		add_child(rn)
		rn.global_position = wp
		rn.play(randf_range(0.0, 18.0))


func _process(delta: float) -> void:
	if not quiet_play():
		if is_instance_valid(_foreground): _foreground.stop(); _foreground.queue_free()
		return
	_whisper_wait-=delta*maxi(1,GameState.horror)
	_drip_t -= delta
	if _drip_t <= 0.0 and _drips.size() > 0:
		_drip_t = randf_range(1.8, 4.5)
		var p: Vector3 = _drips[randi() % _drips.size()]
		GameState.play_3d("drip_%d" % randi_range(1, 3), Vector3(p.x, 0.05, p.z), -8.0, randf_range(0.85, 1.15), 2.0, 14.0)
	_storm_t -= delta
	if _storm_t <= 0.0 and not paced_elsewhere:
		_storm_t = randf_range(35.0, 75.0)
		level.lightning_flash(randf_range(0.45, 1.0))
	_distant_t -= delta
	if _distant_t <= 0.0:
		_distant_t = randf_range(42.0, 118.0)
		if not paced_elsewhere: _distant_sound()


var _whisper_wait := 0.0
## DreadAtmosphere paces the distant sounds; Ambience keeps drone, rain, drips and story beats.
var paced_elsewhere := false
var _foreground: AudioStreamPlayer3D

func quiet_play() -> bool:
	var scene := get_tree().current_scene
	return not get_tree().paused and not GameState.reading_case and is_instance_valid(player) and player.controls_enabled and (not scene or not scene.has_method("_can_act") or scene._can_act())

func next_whisper() -> float:
	# A refractory period plus an exponential wait avoids a recognisable pulse.
	return 210.0-420.0*log(maxf(.0001,randf()))

func spatial_event(request_whisper := false) -> bool:
	if not quiet_play() or GameState.horror==0 or (is_instance_valid(_foreground) and _foreground.playing):
		return false
	var candidates:Array[Node3D]=[]
	for leaf in level.doors.values():
		if not is_instance_valid(leaf) or not leaf is HingedDoor:continue
		var distance:float=player.global_position.distance_to(leaf.global_position)
		if distance>=3.0 and distance<=16.0:candidates.append(leaf)
	if candidates.is_empty():return false
	var door:Node3D=candidates.pick_random()
	var listener:=door.to_local(player.global_position)
	var pos:=door.to_global(Vector3(.45,1.56,-signf(listener.z)*.85))
	var whisper:bool=_whisper_wait<=0.0 and (request_whisper or randf()<.33)
	var clip:="foley_pipe_b"
	var caption:="A pipe ticks in the distance."
	if whisper:
		clip="foley_voice%d" % randi_range(1,4)
		caption="Faint whisper beyond the doorway."
		_whisper_wait=next_whisper()
	elif request_whisper:
		return false
	elif level is CaseLevel:
		var hall:Node3D=level.public_hall
		match str(level.case_data.get("pavilion","prijem")):
			"hudba":
				pos=hall.to_global(Vector3(-2.2,4.35,6.45))
				clip="foley_frame_a";caption="Timber creaks overhead."
			"zasobovani":
				pos=hall.to_global(Vector3(0,1.25,1.2))
				clip="foley_clang_b";caption="Metal shifts at the loading bay."
			"provoz":
				pos=hall.to_global(Vector3(-1.3,1.9,.55))
				clip="breath";caption="Air stirs the screen curtain."
			_:
				if not level.drip_positions.is_empty():
					pos=level.drip_positions.pick_random()+Vector3.UP*1.9
	var distance:=player.global_position.distance_to(pos)
	if distance>23.0:return false
	_foreground=GameState.play_3d(clip,pos,-7.0 if whisper else -5.0,randf_range(.94,1.04),10.0,42.0,"Ambient")
	if not is_instance_valid(_foreground) or not _foreground.playing:return false
	var scene:=get_tree().current_scene
	if scene and scene.has_method("_caption_show") and distance<14 and AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Ambient"))>-45:
		scene._caption_show(tr("Sound"),tr(caption))
	return true

func _distant_sound() -> void:
	spatial_event()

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
