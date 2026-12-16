extends Node
func _ready():
	call_deferred("test_streams")

func test_streams():
	var out := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="): out = arg.substr(6)
	var report := FileAccess.open(out.path_join("audio.csv"), FileAccess.WRITE)
	report.store_line("asset,position,sha256,seek_us")
	for key in ["sounds/weather_rain","sounds/weather_wind","sounds/drone_loop","sounds/wind_loop","sounds/rain_loop","music/menu_theme","music/chase_theme","music/end_theme"]:
		var clip := (load("res://assets/" + key + ".ogg") as AudioStreamOggVorbis).duplicate() as AudioStreamOggVorbis
		clip.loop = true
		var duration := clip.get_length()
		var positions := [0.0, 0.0001, .801, 1.0, 1.006, 1.013, 1.05, duration-.095, duration-.001, duration, duration+.1]
		for i in 160: positions.append(fposmod(i * 8.652 + 4.143, duration))
		for pos in positions:
			var playback := clip.instantiate_playback()
			var us := Time.get_ticks_usec()
			playback.start(pos)
			var cost := Time.get_ticks_usec() - us
			var data := playback.mix_audio(1.0,8192)
			assert(data.size() == 8192)
			var h := HashingContext.new()
			h.start(HashingContext.HASH_SHA256)
			h.update(data.to_byte_array())
			report.store_csv_line(PackedStringArray([key,str(pos),h.finish().hex_encode(),str(cost)]))
			playback.stop()
	report.close()
	print("AUDIO_DONE")
	for tick in 8: await get_tree().process_frame
	get_node("/root/GameState").quit_game()
