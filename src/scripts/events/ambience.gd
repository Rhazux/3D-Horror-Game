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


func setup(l: HospitalLevel, p: Player, panes: Array[Dictionary] = []) -> void:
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
	# Use the exact glazing chosen by StormWindows, grouping neighbouring panes.
	for window: Dictionary in panes:
		var center: Vector3 = window.centre
		if _glass.all(func(other: Vector3) -> bool: return other.distance_squared_to(center)>2.25):
			_glass.append(center)
	if _glass.is_empty(): _glass.assign(l.window_positions)
	var wind := GameState.loop_stream("weather_wind")
	var rain := GameState.loop_stream("weather_rain")
	for i in mini(4,_glass.size()):
		var pair: Array[AudioStreamPlayer3D] = []
		for stream in [wind,rain]:
			var voice := AudioStreamPlayer3D.new()
			voice.stream = stream
			voice.bus = "Ambient"
			voice.unit_size = 2.65 if stream == wind else 2.2
			voice.max_distance = 16.0 if stream == wind else 12.0
			voice.volume_db = -72.0
			add_child(voice)
			pair.append(voice)
		_weather.append({"voices":pair, "pane":-1, "fade":null})
	_update_windows()


var _glass: Array[Vector3] = []
var _weather: Array[Dictionary] = []
var _last_ear := Vector3.INF
var _check_weather := 0.0


# Each window keeps a timeline even while its decoder is idle. Crossfade on
# entry and exit. A voice is moved to a different pane only after fading out.
func _update_windows() -> void:
	if _weather.is_empty() or not is_instance_valid(player): return
	var ear := player.cam.global_position if is_instance_valid(player.cam) else player.global_position
	if ear.distance_squared_to(_last_ear) < .16: return
	_last_ear = ear
	var candidates: Array[int] = []
	var distance: Dictionary = {}
	for i in _glass.size():
		var d := ear.distance_to(_glass[i])
		if d > 16.5: continue
		for slot in _weather:
			if slot.pane == i: d -= .9
		distance[i] = d
		candidates.append(i)
	candidates.sort_custom(func(a: int,b: int) -> bool: return distance[a] < distance[b])
	candidates.resize(mini(_weather.size(),candidates.size()))
	for slot in _weather:
		if slot.pane < 0 or slot.get("leaving",false): continue
		if candidates.has(slot.pane):
			candidates.erase(slot.pane)
			continue
		slot.leaving = true
		if slot.fade and slot.fade.is_valid(): slot.fade.kill()
		var fade := create_tween().set_parallel()
		slot.fade = fade
		for v: AudioStreamPlayer3D in slot.voices:
			fade.tween_property(v,"volume_db",-72.0,.42)
		fade.chain().tween_callback(_sleep_window.bind(slot))
	for slot in _weather:
		if candidates.is_empty(): break
		if slot.pane >= 0: continue
		var pane: int = candidates.pop_front()
		slot.leaving = false
		slot.pane = pane
		var fade := create_tween().set_parallel()
		slot.fade = fade
		for j in 2:
			var v: AudioStreamPlayer3D = slot.voices[j]
			v.global_position = _glass[pane]
			var position := fposmod(GameState.play_time + pane*8.652 + j*4.143, v.stream.get_length())
			v.play(position)
			fade.tween_property(v,"volume_db",-11.5 if j == 0 else -14.0,.68)


func _sleep_window(slot: Dictionary) -> void:
	for v: AudioStreamPlayer3D in slot.voices: v.stop()
	slot.pane = -1
	slot.leaving = false
	slot.fade = null
	_last_ear = Vector3.INF


func _process(delta: float) -> void:
	_check_weather -= delta
	if _check_weather <= 0.0:
		_check_weather = .22
		_update_windows()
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
