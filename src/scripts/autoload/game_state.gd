extends Node
## Globální stav hry (autoload "GameState").
## Drží příznaky postupu, inventář, nastavení, měření času a pomocné funkce pro zvuk.

signal flags_changed
signal objective_changed(text: String)
signal notify(text: String, duration: float)
signal inventory_changed

const SETTINGS_PATH := "user://settings.cfg"
const RESULTS_PATH := "user://playtests.csv"
const SND := "res://assets/sounds/"
const OCCLUDED_AUDIO := preload("res://scripts/events/occluded_audio.gd")

const ITEM_NAMES := {
	"key": "Klíč od sesterny",
	"fuse": "Náhradní pojistka",
	"cutters": "Štípací kleště",
	"tech_key": "Klíč od technické místnosti",
	"karta": "Služební karta laboratoře",
	"opis": "Opis klíče od archivu",
}

var field_address := ""
func item_name(id: String) -> String:
	# The internal token is shared with the hospital. Its role is different
	# at the other addresses, including in the inventory and the key register.
	if field_address in ["hudba","provoz","zasobovani"]:
		if id=="karta":return tr("blue staff access card")
		if id=="opis":return tr("yellow records key")
	return tr("inventory." + id) if ITEM_NAMES.has(id) else id

# --- nastavení
var master_volume := 0.8
var music_volume := 0.7
var mouse_sensitivity := 1.0
var sfx_volume := 1.0
var fullscreen := true
const PRESETS := [[false, false, false, false, 0], [true, false, false, true, 1], [true, true, true, true, 2], [true, true, true, true, 3]]
var multisample := 2
var frame_limit := 0
var window_resolution := Vector2i.ZERO
var high_quality := true
const RENDER_SCALE := [1.0, .90, .80, .67]
const DETAIL := [2.4,1.55,1.0,.62]
const LOD_BIAS := [0.65,0.,-.35]
var render_scale_index:=0
var detail_index:=2
var texture_index:=1
var local_shadows:=true
var volume_mist:=true
var safe_video:=false
var gi := true            # globální osvětlení (SDFGI) – světlo se odráží od stěn
var reflections := true   # odrazy na podlaze (SSR) a odrazové sondy
var dust := true          # prach poletující ve světle
var auto_resolution := true   # při poklesu pod 60 FPS snížit vnitřní rozlišení 3D (FSR 2)
var vsync := true
var fov := 75.0
var brightness := 1.0
var invert_y := false
var calibrated := false
# --- přístupnost (samostatně od obtížnosti)
# Keep the original boolean for older settings and both boards.
var close_reading := false
var text_large := false:
	set(value):
		text_large = value
		if not value: close_reading = false

func reading_level() -> int:
	return 2 if close_reading and text_large else int(text_large)

func set_reading_level(level: int) -> void:
	text_large = level > 0
	close_reading = level >= 2

func reading_points(regular:int,large:int,close:int) -> int:
	if not text_large:return regular
	return close if close_reading else large
var subtitles := true         # titulky zvuků a hlasů se zdrojem
var horror := 1               # intenzita hororu: 0 klidný, 1 běžný, 2 silný
var calm_motion := false      # omezit blikání a pohyb kamery
var last_level := -1          # poslední vědomá volba obtížnosti

# --- stav jednoho průchodu
var flags := {}
var inventory: Array[String] = []
var play_time := 0.0
var timing := false
var reading_case := false
var objective := ""

var _sound_cache := {}
var _fade_layer: CanvasLayer
var _fade_rect: ColorRect


const WriterLock := preload("res://scripts/cases/career_store.gd")


var profile_ready := false


func _exit_tree() -> void:
	# Autoload exits after the active scene drained its writers.
	WriterLock.release_writer()


func _ready() -> void:
	if not WriterLock.lock_writer():
		if DisplayServer.get_name() == "headless":
			printerr(WriterLock.last_error)
		else:
			OS.alert(WriterLock.last_error,"Shelved Files")
		get_tree().quit(17)
		return
	profile_ready = true
	TranslationServer.set_locale("en")
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_audio_buses()
	_setup_fade()
	_match_physics_to_display()
	_migrate_user_data()
	load_settings()
	safe_video = "--safe-video" in OS.get_cmdline_user_args()
	if safe_video:
		set_preset(0)
		fullscreen=false
		window_resolution=Vector2i(1280,720)
		auto_resolution=false
		frame_limit=60
	apply_settings()


## Frees the cursor for a desk, the field computer or a menu. On Windows the
## window can miss the cursor entering it once capture ends, and the first click
## then only re-arms the window. A one-pixel warp produces a real OS mouse move.
func free_cursor() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_rearm_cursor.call_deferred()


func _rearm_cursor() -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_VISIBLE or DisplayServer.get_name() == "headless":
		return
	var w := get_window()
	var p := Vector2(DisplayServer.mouse_get_position() - DisplayServer.window_get_position())
	if not Rect2(Vector2.ZERO, Vector2(w.size)).has_point(p):
		return
	Input.warp_mouse(p + Vector2(1, 0))
	Input.warp_mouse(p)
	var m := InputEventMouseMotion.new()
	m.position = p
	m.global_position = p
	Input.parse_input_event(m)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_IN and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		_rearm_cursor.call_deferred()


func _process(delta: float) -> void:
	if not _kit_requests.is_empty():_poll_kit()
	if timing and (not get_tree().paused or reading_case):
		play_time += delta


# ------------------------------------------------------------------ průchod
func reset_run() -> void:
	field_address=""
	flags.clear()
	inventory.clear()
	play_time = 0.0
	timing = false
	reading_case = false
	objective = ""


func set_flag(flag: String, value: bool = true) -> void:
	if flags.get(flag, false) == value:
		return
	flags[flag] = value
	flags_changed.emit()


func has_flag(flag: String) -> bool:
	return flags.get(flag, false)


func add_item(id: String) -> void:
	if id in inventory:
		return
	inventory.append(id)
	inventory_changed.emit()
	flags_changed.emit()


func remove_item(id: String) -> void:
	inventory.erase(id)
	inventory_changed.emit()
	flags_changed.emit()


func has_item(id: String) -> bool:
	return id in inventory


func set_objective(text: String) -> void:
	if text == objective:
		return
	objective = text
	objective_changed.emit(text)


func show_message(text: String, duration: float = 3.0) -> void:
	notify.emit(text, duration)


func format_time(t: float) -> String:
	var s := int(t)
	return "%d:%02d" % [floori(s / 60.0), s % 60]


## Čas zahrnuje čtení spisu a laboratorní práci i při pozastaveném světě.
func record_result(completed: bool) -> void:
	var exists := FileAccess.file_exists(DataDir.p("playtests.csv"))
	var f := FileAccess.open(DataDir.p("playtests.csv"), FileAccess.READ_WRITE if exists else FileAccess.WRITE)
	if f == null:
		return
	if exists:
		f.seek_end()
	else:
		f.store_line("datum;cas_s;cas;dokonceno")
	f.store_line("%s;%.1f;%s;%s" % [Time.get_datetime_string_from_system(), play_time, format_time(play_time), "ano" if completed else "ne"])
	f.close()


# ------------------------------------------------------------------ nastavení
var dim_field_kit := true
var assist_tools := true
var field_hints := true
const FIELD_ACTIONS := ["move_forward","move_back","move_left","move_right","sprint","interact","flashlight","journal","planning_board","tool_torch","tool_sample","tool_print","tool_camera","tool_tweezers","tool_lift_tape","field_kit","field_map","cycle_record"]
var custom_keys := {}

func bind_field_key(action: String, code: Key) -> bool:
	if not action in FIELD_ACTIONS or code in [KEY_NONE,KEY_ESCAPE,KEY_BACKSPACE,KEY_X,KEY_ENTER]:return false
	for other: String in FIELD_ACTIONS:
		if other==action:continue
		for key in InputMap.action_get_events(other):
			if key is InputEventKey and key.physical_keycode==code:return false
	_set_field_key(action,code)
	return true

func _set_field_key(action: String, code: Key) -> void:
	var key:=InputEventKey.new()
	key.physical_keycode=code
	for original in InputMap.action_get_events(action):
		if original is InputEventKey:InputMap.action_erase_event(action,original)
	InputMap.action_add_event(action,key)
	custom_keys[action]=int(code)

# Apply saved choices together. A key deliberately rebound in an older
# profile takes precedence over a newly introduced default for another tool.
func _load_field_bindings(cfg: ConfigFile) -> void:
	var assigned := {}
	var occupied := {}
	var defaults := {}
	for action: String in FIELD_ACTIONS:
		var events: Array = ProjectSettings.get_setting("input/"+action)["events"]
		for event in events:
			if event is InputEventKey:
				defaults[action]=int(event.physical_keycode if event.physical_keycode else event.keycode)
				break
		var saved:=int(cfg.get_value("bindings",action,0))
		if saved>0 and not occupied.has(saved):
			assigned[action]=saved
			occupied[saved]=true
	for action: String in FIELD_ACTIONS:
		if assigned.has(action) or not defaults.has(action):continue
		var preferred:int=defaults[action]
		if not occupied.has(preferred):
			assigned[action]=preferred
			occupied[preferred]=true
	for action: String in FIELD_ACTIONS:
		if assigned.has(action):continue
		for fallback: int in defaults.values():
			if not occupied.has(fallback):
				assigned[action]=fallback
				occupied[fallback]=true
				break
	var previous:=custom_keys.duplicate()
	custom_keys.clear()
	for action: String in assigned:
		if cfg.has_section_key("bindings",action) or assigned[action]!=defaults.get(action):
			_set_field_key(action,assigned[action])
		elif previous.has(action):
			for event in InputMap.action_get_events(action):
				if event is InputEventKey:InputMap.action_erase_event(action,event)
			for event in ProjectSettings.get_setting("input/"+action)["events"]:
				if event is InputEventKey:InputMap.action_add_event(action,event)

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(DataDir.p("settings.cfg")) != OK:
		return
	dim_field_kit=cfg.get_value("access","dim_field_kit",true)
	assist_tools=cfg.get_value("access","assist_tools",true)
	field_hints=cfg.get_value("access","field_hints",true)
	_load_field_bindings(cfg)
	master_volume = cfg.get_value("audio", "master", master_volume)
	music_volume = cfg.get_value("audio", "music", music_volume)
	mouse_sensitivity = cfg.get_value("input", "sensitivity", mouse_sensitivity)
	fullscreen = cfg.get_value("video", "fullscreen", fullscreen)
	frame_limit = maxi(0, int(cfg.get_value("video", "frame_limit", 0)))
	window_resolution = cfg.get_value("video", "window_resolution", Vector2i.ZERO)
	multisample = clampi(int(cfg.get_value("video", "multisample", 2 if cfg.get_value("video", "high_quality", true) else 0)), 0, 3)
	high_quality = cfg.get_value("video", "high_quality", high_quality)
	auto_resolution = cfg.get_value("video", "auto_resolution", auto_resolution)
	gi = cfg.get_value("video", "gi", gi)
	reflections = cfg.get_value("video", "reflections", reflections)
	dust = cfg.get_value("video", "dust", dust)
	sfx_volume = cfg.get_value("audio", "sfx", sfx_volume)
	vsync = cfg.get_value("video", "vsync", vsync)
	local_shadows=bool(cfg.get_value("video","local_shadows",high_quality))
	volume_mist=bool(cfg.get_value("video","volume_mist",high_quality))
	var inherited:=PRESETS.find([high_quality,gi,reflections,dust,multisample])
	detail_index=clampi(int(cfg.get_value("video","detail_index",inherited if inherited>=0 else 2)),0,3)
	texture_index=clampi(int(cfg.get_value("video","texture_index",1)),0,2)
	render_scale_index=clampi(int(cfg.get_value("video","render_scale_index",0)),0,3)
	fov = cfg.get_value("video", "fov", fov)
	brightness = cfg.get_value("video", "brightness", brightness)
	invert_y = cfg.get_value("input", "invert_y", invert_y)
	text_large = cfg.get_value("access", "text_large", text_large)
	close_reading = text_large and bool(cfg.get_value("access","close_reading",false))
	subtitles = cfg.get_value("access", "subtitles", subtitles)
	horror = cfg.get_value("access", "horror", horror)
	calm_motion = cfg.get_value("access", "calm_motion", calm_motion)
	last_level = cfg.get_value("cases", "last_level", last_level)
	calibrated = cfg.get_value("video", "calibrated", calibrated)


func save_settings() -> void:
	# A recovery boot must leave the saved display configuration intact.
	if safe_video:return
	var cfg := ConfigFile.new()
	for action in custom_keys:cfg.set_value("bindings",action,custom_keys[action])
	cfg.set_value("access","dim_field_kit",dim_field_kit)
	cfg.set_value("access","assist_tools",assist_tools)
	cfg.set_value("access","field_hints",field_hints)
	cfg.set_value("audio", "master", master_volume)
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("input", "sensitivity", mouse_sensitivity)
	cfg.set_value("video", "fullscreen", fullscreen)
	cfg.set_value("video", "frame_limit", frame_limit)
	cfg.set_value("video", "multisample", multisample)
	cfg.set_value("video", "window_resolution", window_resolution)
	cfg.set_value("video", "high_quality", high_quality)
	cfg.set_value("video", "auto_resolution", auto_resolution)
	cfg.set_value("video", "gi", gi)
	cfg.set_value("video", "reflections", reflections)
	cfg.set_value("video", "dust", dust)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.set_value("video", "vsync", vsync)
	for property in ["local_shadows","volume_mist","detail_index","texture_index","render_scale_index"]:
		cfg.set_value("video",property,get(property))
	cfg.set_value("video", "fov", fov)
	cfg.set_value("video", "brightness", brightness)
	cfg.set_value("input", "invert_y", invert_y)
	cfg.set_value("access", "text_large", text_large)
	cfg.set_value("access", "close_reading", reading_level()==2)
	cfg.set_value("access", "subtitles", subtitles)
	cfg.set_value("access", "horror", horror)
	cfg.set_value("access", "calm_motion", calm_motion)
	cfg.set_value("cases", "last_level", last_level)
	cfg.set_value("video", "calibrated", calibrated)
	cfg.save(DataDir.p("settings.cfg"))


func preset_index() -> int:
	var idx := PRESETS.find([high_quality, gi, reflections, dust, multisample])
	if idx<0 or render_scale_index!=0 or local_shadows!=high_quality or volume_mist!=high_quality or texture_index!=1 or detail_index!=idx:
		return PRESETS.size()
	return idx

func set_preset(index: int) -> void:
	if index < 0 or index >= PRESETS.size():
		return
	var profile: Array = PRESETS[index]
	high_quality = profile[0]
	gi = profile[1]
	reflections = profile[2]
	dust = profile[3]
	multisample = profile[4]
	local_shadows=high_quality
	volume_mist=high_quality
	detail_index=index
	texture_index=1
	render_scale_index=0

func video_advice() -> String:
	var name_:=RenderingServer.get_video_adapter_name()
	var method:=RenderingServer.get_current_rendering_method()
	if method!="forward_plus":return name_+"  /  "+method+"  ·  Try Low first"
	var hint:="Medium"
	for family in ["GTX 9","GTX 10","Intel(R) UHD","Intel(R) HD","Vega 8","Radeon(TM) Graphics"]:
		if name_.contains(family):hint="Low"
	for family in ["RTX 30","RTX 40","RTX 50","RX 67","RX 68","RX 69","RX 77","RX 78","RX 79"]:
		if name_.contains(family):hint="High"
	return name_.replace("NVIDIA GeForce ","")+"  ·  Suggested starting point: "+hint

func apply_settings() -> void:
	Engine.max_fps = frame_limit
	var vp:=get_viewport()
	vp.mesh_lod_threshold=DETAIL[detail_index]
	vp.texture_mipmap_bias=LOD_BIAS[texture_index]
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(master_volume, 0.0001)))
	var mi := AudioServer.get_bus_index("Music")
	if mi >= 0:
		AudioServer.set_bus_volume_db(mi, linear_to_db(maxf(music_volume, 0.0001)))
	for b in ["SFX", "Ambient"]:
		var bi := AudioServer.get_bus_index(b)
		if bi >= 0:
			AudioServer.set_bus_volume_db(bi, linear_to_db(maxf(sfx_volume, 0.0001)))
	if DisplayServer.get_name() != "headless":
		# Non-exclusive fullscreen follows the primary desktop, even after moving
		# the window between monitors. Isolated QA may request the same mode.
		var borderless := fullscreen or ("--primary-borderless" in OS.get_cmdline_user_args() and not DataDir.is_default())
		var primary := DisplayServer.get_primary_screen()
		if borderless and DisplayServer.window_get_current_screen() != primary:
			DisplayServer.window_set_current_screen(primary)
		var exact := OS.get_name() == "Windows" and borderless
		var want := DisplayServer.WINDOW_MODE_FULLSCREEN if borderless and not exact else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode() != want:
			DisplayServer.window_set_mode(want)
		if OS.get_name() == "Windows":
			if DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_BORDERLESS) != exact:
				DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS,exact)
			if exact:
				var origin := DisplayServer.screen_get_position(primary)
				var extent := DisplayServer.screen_get_size(primary)
				if DisplayServer.window_get_size() != extent: DisplayServer.window_set_size(extent)
				if DisplayServer.window_get_position() != origin: DisplayServer.window_set_position(origin)
			elif DisplayServer.window_get_size() == DisplayServer.screen_get_size(primary):
				DisplayServer.window_set_size(Vector2i(1280,720))
				DisplayServer.window_set_position(DisplayServer.screen_get_position(primary) + (DisplayServer.screen_get_size(primary)-Vector2i(1280,720))/2)
		if not borderless and window_resolution.x > 0 and window_resolution.y > 0 and DisplayServer.window_get_size() != window_resolution:
			DisplayServer.window_set_size(window_resolution)
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
	get_tree().call_group("quality_listeners", "apply_quality", high_quality)
	get_tree().call_group("settings_listeners", "apply_settings")


# ------------------------------------------------------------------ zvuk
func _setup_audio_buses() -> void:
	if AudioServer.get_bus_index("SFX") != -1:
		return
	for bus_name in ["Music", "SFX", "Ambient"]:
		AudioServer.add_bus()
		var idx := AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, bus_name)
		AudioServer.set_bus_send(idx, "Master")
	var rev := AudioEffectReverb.new()
	rev.room_size = 0.6
	rev.damping = 0.55
	rev.spread = 0.9
	rev.wet = 0.16
	rev.dry = 1.0
	rev.predelay_msec = 30.0
	AudioServer.add_bus_effect(AudioServer.get_bus_index("SFX"), rev)
	var comp := AudioEffectCompressor.new()
	comp.threshold = -8.0
	comp.ratio = 3.0
	AudioServer.add_bus_effect(0, comp)


const DOOR_SOUNDS := [
	"field_storm1","field_storm2","field_storm3","field_tube1","field_tube2","field_tube3",
	"field_tick1","field_tick2","foley_pipe_c","foley_knock",
	"foley_carpet1", "foley_carpet2", "foley_carpet3", "foley_carpet4",
	"foley_boot1", "foley_boot2", "foley_boot3", "foley_boot4",
	"foley_clang_a", "foley_clang_b", "foley_clang_c", "foley_frame_a",
	"foley_frame_b", "foley_frame_c", "foley_pipe_a", "foley_pipe_b",
	"foley_shoe1", "foley_shoe2", "foley_shoe3", "foley_shoe4",
	"foley_slam", "foley_swing_a", "foley_swing_b", "foley_swing_c",
	"foley_voice1", "foley_voice2", "foley_voice3", "foley_voice4",
	"foley_wood1", "foley_wood2", "foley_wood3", "foley_wood4",
	"foley_tray","foley_trolley","foley_steel","foley_case","foley_box",
	"foley_boards","foley_panel","foley_rattle","foley_tin_a","foley_tin_b","foley_rod_a","foley_rod_b",
	"latch_press", "hinge_wood", "hinge_metal", "latch_close",
	"paper", "flashlight_click", "tape_start", "sample_seal", "pickup_item",
	"bar_hit_1","bar_hit_2","bar_hit_3","bar_hit_4","can_hit_1","can_hit_2",
	"light_crackle_1","light_crackle_2","metal_bang","door_slam","impact"]

var _sound_requests := {}

func request_door_sounds() -> void:
	for clip: String in DOOR_SOUNDS:
		var path := SND + clip + ".wav"
		if not _sound_cache.has(clip) and not _sound_requests.has(path):
			if ResourceLoader.load_threaded_request(path) == OK:
				_sound_requests[path] = true

func finish_door_sounds() -> void:
	for clip: String in DOOR_SOUNDS:
		sound(clip)

func sound(sname: String) -> AudioStream:
	if _sound_cache.has(sname):
		return _sound_cache[sname]
	var path := SND + sname
	if not sname.contains("."):
		path += ".wav"
	var s:AudioStream
	if _sound_requests.erase(path):
		s=ResourceLoader.load_threaded_get(path)
	else:s=load(path)
	_sound_cache[sname] = s
	return s


## Vrátí smyčku (OGG) s nastaveným opakováním.
func loop_stream(sname: String) -> AudioStream:
	var s: AudioStream = load(SND + sname + ".ogg")
	if s is AudioStreamOggVorbis:
		s = s.duplicate()
		(s as AudioStreamOggVorbis).loop = true
	return s


## Hudební smyčka ze složky music.
func loop_stream_music(sname: String) -> AudioStream:
	var s: AudioStream = load("res://assets/music/" + sname + ".ogg")
	if s is AudioStreamOggVorbis:
		s = s.duplicate()
		(s as AudioStreamOggVorbis).loop = true
	return s


## Jednorázový prostorový zvuk na pozici (s jednoduchou okluzí přes zdi).
func play_3d(sname: String, pos: Vector3, volume_db: float = 0.0, pitch: float = 1.0, unit_size: float = 4.0, max_dist: float = 30.0, event_bus := "") -> AudioStreamPlayer3D:
	var scene := get_tree().current_scene
	if scene == null:
		return null
	var p: AudioStreamPlayer3D = OCCLUDED_AUDIO.new()
	p.stream = sound(sname)
	if p.stream == null or p.stream.get_length() <= 0.0:
		p.free()
		return null
	p.bus = event_bus if not event_bus.is_empty() else "SFX"
	if not event_bus.is_empty():
		p.set("field_event", true)
		p.max_db = minf(-1.0,volume_db)
	p.volume_db = volume_db
	p.pitch_scale = pitch
	p.unit_size = unit_size
	p.max_distance = max_dist
	scene.add_child(p)
	p.global_position = pos
	p.prime_occlusion()
	p.finished.connect(p.queue_free)
	p.play()
	return p


## Jednorázový neprostorový zvuk (UI, vlastní kroky hráče…).
var _quitting := false

func quit_game(exit_code: int = 0) -> void:
	if _quitting: return
	_quitting = true
	_finish_quit.call_deferred(exit_code)

func _finish_quit(exit_code: int) -> void:
	var tree := get_tree()
	tree.paused = true
	for type in ["AudioStreamPlayer","AudioStreamPlayer3D","AudioStreamPlayer2D"]:
		for player in tree.root.find_children("*",type,true,false):
			player.stop()
			player.stream = null
	tree.unload_current_scene()
	for clip:String in DOOR_SOUNDS:
		var path:=SND+clip+".wav"
		if _sound_requests.erase(path):
			ResourceLoader.load_threaded_get(path)
	_sound_cache.clear()
	# The audio server releases stopped playbacks on its own mix thread.
	var release_at := Time.get_ticks_msec() + maxi(120, ceili(AudioServer.get_output_latency()*2000.0))
	while Time.get_ticks_msec() < release_at:
		await tree.process_frame
	tree.quit(exit_code)


func play_2d(sname: String, volume_db: float = 0.0, pitch: float = 1.0, bus: String = "SFX") -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = sound(sname)
	p.bus = bus
	p.volume_db = volume_db
	p.pitch_scale = pitch
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
	return p


# ------------------------------------------------------------------ přechody
func _setup_fade() -> void:
	_fade_layer = CanvasLayer.new()
	_fade_layer.layer = 100
	add_child(_fade_layer)
	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0, 0, 0, 0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade_layer.add_child(_fade_rect)


func fade_to(alpha: float, time: float = 0.8) -> Tween:
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(_fade_rect, "color:a", alpha, time)
	return tw


func set_fade(alpha: float) -> void:
	_fade_rect.color.a = alpha


var _scene_change_pending := false
var _scene_change_sequence := 0


const CASE_SCENE:="res://scenes/case_game.tscn"
var _kit_requests:Array[String]=[]
var _kit_cache:Array[Resource]=[]
var _kit_ready:=false

func prepare_case_scene()->void:
	if _kit_ready:return
	# DummyMesh owns an unsynchronised RID pool. Do not start concurrent
	# GLB prefetches on the headless test renderer. The same models load
	# normally on demand when the scene requests them.
	if DisplayServer.get_name()=="headless":return
	_kit_ready=true
	for n in ["ls3","ap2","torch","camera","folio","key","handset","cassette","photo"]:
		var path:="res://assets/models/field_equipment/"+str(n)+".glb"
		if not ResourceLoader.has_cached(path) and ResourceLoader.load_threaded_request(path)==OK:_kit_requests.append(path)

	# Stream common furniture during the transition. Specific wings remain demand loaded.
	for n in preload("res://scripts/cases/workshop.gd").FITTINGS:
		var path:=preload("res://scripts/cases/workshop.gd").DIRECTORY+str(n)+".glb"
		if not ResourceLoader.has_cached(path) and ResourceLoader.load_threaded_request(path)==OK:_kit_requests.append(path)

func _poll_kit()->void:
	for i in range(_kit_requests.size()-1,-1,-1):
		var path:=_kit_requests[i]
		var status:=ResourceLoader.load_threaded_get_status(path)
		if status==ResourceLoader.THREAD_LOAD_IN_PROGRESS:continue
		if status==ResourceLoader.THREAD_LOAD_LOADED:_kit_cache.append(ResourceLoader.load_threaded_get(path))
		_kit_requests.remove_at(i)

func change_scene(path: String) -> void:
	if _scene_change_pending:
		return
	_scene_change_pending = true
	if path==CASE_SCENE:prepare_case_scene()
	_scene_change_sequence += 1
	var sequence := _scene_change_sequence
	var tree := get_tree()
	await fade_to(1.0, 0.7).finished
	tree.paused = false
	var error:=tree.change_scene_to_file(path)
	# The incoming scene may request its own transition during _ready().
	_scene_change_pending = false
	if error != OK:
		push_error("Cannot open %s: %s" % [path, error_string(error)])
		fade_to(0.0, 0.3)
		return
	await tree.scene_changed
	if path==CASE_SCENE:
		_poll_kit()
		_kit_cache.clear()
		_kit_ready=false
	if sequence == _scene_change_sequence:
		fade_to(0.0, 1.2)


## Do verze 0.9 se hra jmenovala „Explore Abandoned Hospital“ a ukládala do jiné složky.
## Při prvním spuštění pod novým názvem přeneseme nastavení, rozehraný spis, archiv a historii.
func _migrate_user_data() -> void:
	if not DataDir.is_default():
		return   # oddělený testovací profil se nikdy neplní daty hráče
	var engine_dir := "godot" if OS.get_name() in ["Linux", "FreeBSD"] else "Godot"
	var old_dir := OS.get_data_dir().path_join(engine_dir).path_join("app_userdata/Explore Abandoned Hospital")
	if not DirAccess.dir_exists_absolute(old_dir):
		return
	for f: String in ["settings.cfg", "case_save.json", "case_archive.json", "case_history.json"]:
		var src := old_dir.path_join(f)
		var dst := "user://" + f
		if FileAccess.file_exists(src) and not FileAccess.file_exists(dst):
			DirAccess.copy_absolute(src, ProjectSettings.globalize_path(dst))


## Pohyb hráče běží ve fyzice. Při 60 tikách a 144Hz displeji by se kamera posouvala
## jen každý druhý až třetí snímek („sekání“ i při vysokém FPS). Fyzika proto tiká
## stejně rychle jako displej (60–240 Hz); je lehká, takže to nic nestojí.
func _match_physics_to_display() -> void:
	var hz := DisplayServer.screen_get_refresh_rate()
	if hz < 30.0:
		hz = 60.0
	Engine.physics_ticks_per_second = clampi(int(round(hz)), 60, 240)
	Engine.max_physics_steps_per_frame = maxi(6, Engine.physics_ticks_per_second / 20)
