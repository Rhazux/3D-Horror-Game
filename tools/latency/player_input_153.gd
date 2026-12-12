extends Node
## External QA input and capture only. No scene/game-state or case-data access.
var path: String
var index := 0
var recording: AudioEffectRecord
var segment := 0
var audio_start := 0
var enabled := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	run.call_deferred()

func audio_chunk() -> void:
	if not enabled: return
	recording.set_recording_active(false)
	var audio := recording.get_recording()
	if audio and audio.data.size() > 0:
		audio.save_to_wav(path.path_join("sound-%03d.wav" % segment))
	segment += 1
	audio_start = Time.get_ticks_msec()
	recording.set_recording_active(true)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	for arg in args:
		if arg.begins_with("--out="): path=arg.trim_prefix("--out=")
	if path.is_empty():return
	get_tree().root.size=Vector2i(1280,720)
	enabled = "--sound" in args
	if enabled:
		recording = AudioEffectRecord.new()
		AudioServer.add_bus_effect(0,recording)
		recording.set_recording_active(true)
		audio_start = Time.get_ticks_msec()
	await get_tree().create_timer(2.0).timeout
	while true:
		if enabled and Time.get_ticks_msec() - audio_start > 60000:
			audio_chunk()
		var command := path.path_join("%04d.json" % index)
		if FileAccess.file_exists(command):
			var actions = JSON.parse_string(FileAccess.get_file_as_string(command))
			if actions is Array:
				for item in actions:
					if item[0] == "click":
						var pos := Vector2(float(item[1]),float(item[2])) * get_viewport().get_visible_rect().size
						var hover := InputEventMouseMotion.new()
						hover.position = pos
						hover.global_position = pos
						get_viewport().push_input(hover,true)
						for state in [true,false]:
							var click := InputEventMouseButton.new()
							click.button_index = MOUSE_BUTTON_LEFT
							click.position = pos
							click.global_position = pos
							click.pressed = state
							get_viewport().push_input(click,true)
							await get_tree().process_frame
					elif item[0] == "look":
						var motion := InputEventMouseMotion.new()
						motion.relative = Vector2(float(item[1]),float(item[2]))
						motion.screen_relative = motion.relative
						get_viewport().push_input(motion,true)
					elif item[0] == "key":
						var code := OS.find_keycode_from_string(str(item[1]))
						for state in [true,false]:
							var key := InputEventKey.new()
							key.physical_keycode = code
							key.keycode = code
							key.pressed = state
							Input.parse_input_event(key)
							await get_tree().create_timer(float(item[2]) if state else .08).timeout
					elif item[0] == "wait":
						await get_tree().create_timer(float(item[1])).timeout
					elif item[0] == "end":
						audio_chunk()
						get_node("/root/GameState").quit_game()
						return
				await get_tree().create_timer(.25).timeout
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_jpg(path.path_join("%04d.jpg" % index),.91)
				print("PLAYER INPUT ",index," ",Time.get_ticks_msec()," ",JSON.stringify(actions))
				index += 1
		await get_tree().create_timer(.13).timeout
