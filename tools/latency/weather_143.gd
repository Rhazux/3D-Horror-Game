extends Node
# Export-only sound probe on isolated data. Run without --fixed-fps.
var code := ""
var out := ""
var game
var start := 0
var frozen := false
var pause_time := 0
var rolls := []
var failures := []
func _ready():
	process_mode=PROCESS_MODE_ALWAYS
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.substr(6)
		if arg.begins_with("--solve="):code=arg.substr(8)
	run.call_deferred()
func added(n):
	if n is AudioStreamPlayer3D and n.stream and n.stream.resource_path.contains("field_storm"):
		var elapsed=Time.get_ticks_msec()-start-pause_time
		print("ROLL ",n.stream.resource_path.get_file()," ms ",elapsed," frozen ",frozen," bus ",n.bus)
		if frozen or n.bus!="Ambient" or elapsed<460 or elapsed>1650: failures.append("delay")
		rolls.append(n)
func inspect_windows():
	var a=game._ambience
	var active=[]
	var voices=0
	for slot in a._weather:
		if slot.pane<0:continue
		if slot.pane in active: failures.append("duplicate")
		active.append(slot.pane)
		for v in slot.voices:
			if not v.playing:failures.append("silent")
			if not v.global_position.is_equal_approx(a._glass[slot.pane]): failures.append("source moved")
			if v.stream.get_length()<40:failures.append("loop")
			voices+=1
	if voices>8 or a._glass.is_empty():failures.append("budget")
	print("WINDOWS ",a._glass.size()," active ",active.size()," voices ",voices)
	return voices
func run():
	var gs=get_node("/root/GameState")
	gs.calibrated=true
	var session=load("res://scripts/cases/case_session.gd")
	session.pending_case=load("res://scripts/cases/nc_generator.gd").from_code(code)
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	while true:
		await get_tree().process_frame
		game=get_tree().current_scene
		if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
	game._intro._take()
	var storm=game.dread.storm
	storm._next=500
	game.dread._next_event=500
	game.child_entered_tree.connect(added)
	await get_tree().create_timer(1.3).timeout
	inspect_windows()
	var old=0
	for label in game.level.find_children("*","Label3D",true,false):
		if label.text.begins_with("→ ") and label.font_size==60:old+=1
	print("LEGACY ARROWS ",old)
	if old: failures.append("old arrow")
	var chosen=storm._window_near_camera()
	var at=chosen.centre+chosen.outward*6.0+Vector3.UP*2
	if "--listen" in OS.get_cmdline_user_args():
		var recorder=AudioEffectRecord.new()
		recorder.format=AudioStreamWAV.FORMAT_16_BITS
		AudioServer.add_bus_effect(0,recorder)
		recorder.set_recording_active(true)
		await get_tree().create_timer(2.5).timeout
		start=Time.get_ticks_msec()
		storm.strike(1.,chosen)
		await get_tree().create_timer(18.0).timeout
		recorder.set_recording_active(false)
		var pcm=recorder.get_recording()
		var status=pcm.save_to_wav(out.path_join("storm.wav"))
		print("STORM ",rolls.size()," save ",status," failures ",failures)
		gs.quit_game(0 if status==OK and failures.is_empty() and rolls.size()==1 else 1)
		return
	start=Time.get_ticks_msec()
	storm.strike(1.,chosen)
	await get_tree().create_timer(.15).timeout
	var pause_start=Time.get_ticks_msec()
	frozen=true
	game._pause_for_ui()
	await get_tree().create_timer(1.9,true,false,true).timeout
	if rolls.size()>0:failures.append("started during pause")
	pause_time=Time.get_ticks_msec()-pause_start
	frozen=false
	game._resume()
	await get_tree().create_timer(2.).timeout
	if rolls.size()!=1 or not is_instance_valid(rolls[0]) or at.distance_to(rolls[0].global_position)>.03:failures.append("origin")
	var player=game.player
	var nearest=game._ambience._glass[0]
	var position=nearest
	position.y=player.cam.global_position.y
	# Technical listener check only. Do not change gameplay or submit a report.
	player.set_controls(false)
	player.cam.set_as_top_level(true)
	player.set_process(false)
	player.set_physics_process(false)
	player.cam.global_position=position
	await get_tree().create_timer(1.85).timeout
	if inspect_windows()<2:failures.append("near glass")
	print("WEATHER ",code," failures ",failures)
	gs.quit_game(0 if failures.is_empty() else 1)
