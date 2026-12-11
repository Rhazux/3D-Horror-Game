extends Node

const F := preload("res://scripts/cases/case_file.gd")
const NG := preload("res://scripts/cases/nc_generator.gd")

func _ready() -> void:
	var c := NG.from_code("N322-AAABE-A")
	var f = F.new(c)
	var player := CasePlayer.new()
	player.setup(f,true)
	add_child(player)
	for e: Dictionary in c.evidence:
		if e.has("recording"): f.collect(e.id,e.room,0)
	var tracks := player.recordings()
	var common := []
	player.open_player()
	player.set_process(false)
	for e: Dictionary in tracks:
		for event: Dictionary in e.recording.events:
			if event.get("common",false): common.append([e,event])
	var ok := common.size()==2
	for i in common.size():
		var pair: Array = common[i]
		player._load_deck(i,pair[0].id)
		var d: Dictionary = player._decks[i]
		var at := float(pair[1].t)
		d.t = at + 1.94
		d.a = at
		d.b = at + 2.0
		d.loop = true
		d.playing = true
		player._process(0.10)
		var clock := NG.tstr(int(d.rec.start+at),true).replace(".",":")
		ok = ok and absf(d.t-(at+0.04))<0.0001 and String(d.ui.sound.text).contains(clock)
		ok = ok and d.ui.cue.stream == GameState.sound("switchboard_double_relay")
		print("LOOP ",d.title," event ",clock," replay ",d.t," caption ",d.ui.sound.text)
		d.playing = false
	player.close_player()
	await get_tree().create_timer(0.35,true).timeout
	for d: Dictionary in player._decks:
		ok = ok and not d.playing and d.ui.sound.text == ""
	print("RECORDER A-B ", "PASS" if ok else "FAIL", " paired tracks ",common.size())
	GameState.quit_game(0 if ok else 1)
