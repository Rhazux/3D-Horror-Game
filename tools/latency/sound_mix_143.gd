extends Node
var out := ""
var code := ""
var game
var d
var gs
var master:AudioEffectRecord
var event:AudioEffectRecord
var prior_caption:=""
var start:=0
var stopped:=false
var seen:={}
var captions:=[]
func _ready():
	process_mode=PROCESS_MODE_ALWAYS
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.substr(6)
		if arg.begins_with("--solve="):code=arg.substr(8)
	run.call_deferred()
func capture(bus:String)->AudioEffectRecord:
	var rec=AudioEffectRecord.new()
	rec.format=AudioStreamWAV.FORMAT_16_BITS
	AudioServer.add_bus_effect(AudioServer.get_bus_index(bus),rec)
	return rec
func _process(_dt):
	if not is_instance_valid(game) or not is_instance_valid(d) or stopped:return
	if not is_instance_valid(game._caption):return
	if not game._caption.text.is_empty() and prior_caption!=game._caption.text:
		captions.append([Time.get_ticks_msec()-start,game._caption.text])
		print("CAP ",Time.get_ticks_msec()-start," ",game._caption.text)
	prior_caption=game._caption.text
	for node in game.get_children():
		if node is AudioStreamPlayer3D and node.bus==d.bus and node.playing and node.stream:
			if seen.has(node.get_instance_id()):continue
			seen[node.get_instance_id()]=true
			print("SOUND ",Time.get_ticks_msec()-start," ",node.stream.resource_path.get_file()," dist ",snapped(node.global_position.distance_to(game.player.cam.global_position),0.01)," gain ",snapped(node.volume_db,.1)," unit ",node.unit_size," filter ",int(node.attenuation_filter_cutoff_hz))
func wait_s(sec):
	await get_tree().create_timer(sec,true,false,true).timeout
func run():
	gs=get_node("/root/GameState")
	await wait_s(.1)
	gs.calibrated=true
	gs.subtitles=true
	var session=load("res://scripts/cases/case_session.gd")
	session.pending_case=load("res://scripts/cases/nc_generator.gd").from_code(code)
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	while true:
		await get_tree().process_frame
		game=get_tree().current_scene
		if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
	game._intro._take()
	d=game.dread
	d._next_event=500.0
	Engine.max_fps=60
	await wait_s(.6)
	print("MIX ",code," ",AudioServer.get_driver_name()," rate ",AudioServer.get_mix_rate()," master ",gs.master_volume," sfx ",gs.sfx_volume)
	master=capture("Master")
	event=capture(d.bus)
	var pts=d._fall_points() if d.has_method("_fall_points") else d._room_points(12.,40.,.3)
	var index=0
	for i in pts.size():
		if abs(pts[i].distance_to(game.player.cam.global_position)-13.81)<.1:
			index=i
			break
	print("LOCATION ",pts.size()," index ",index)
	for seed_ in range(1,1000):
		d._rng.seed=seed_
		if d._rng.randi()%maxi(1,pts.size())==index:
			d._rng.seed=seed_
			break
	master.set_recording_active(true)
	event.set_recording_active(true)
	start=Time.get_ticks_msec()
	await wait_s(1.25)
	var kinds=["fall_far"]
	if "--suite" in OS.get_cmdline_user_args():kinds+=["fall_far","metal","door","steps","whisper","pipes","creak","light","prop"]
	for kind in kinds:
		print("CUE ",kind," ",Time.get_ticks_msec()-start)
		game._caption.text=""
		await get_tree().process_frame
		var ok=await d._play(kind)
		print("DONE ",kind," ",ok," ",Time.get_ticks_msec()-start)
		await wait_s(.8)
	await wait_s(.6)
	stopped=true
	for pair in [[master,"master"],[event,"event"]]:
		pair[0].set_recording_active(false)
		var stream=pair[0].get_recording()
		print("SAVE ",pair[1]," ",stream.data.size()," ",stream.save_to_wav(out.path_join(pair[1]+".wav")))
	print("FINISH ",code," caps ",captions.size())
	gs.quit_game()
