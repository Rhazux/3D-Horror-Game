extends Node3D
## Hlavní scéna hry: načítací obrazovka, stavba nemocnice, hráč, UI a úvod.

var level: HospitalLevel
var player: Player
var hud: HUD
var director: HorrorDirector
var end_screen: EndScreen
var loading: LoadingScreen
var investigation := preload("res://scripts/investigation/field_investigation.gd").new()


func _ready() -> void:
	GameState.reset_run()
	get_tree().paused = false
	loading = LoadingScreen.new()
	add_child(loading)
	GameState.set_fade(0.0)
	await get_tree().process_frame
	level = HospitalLevel.new()
	level.name = "Hospital"
	add_child(level)
	await level.build_async(loading.set_progress)

	player = Player.new()
	player.name = "Player"
	add_child(player)
	player.global_transform = level.spawn

	hud = HUD.new()
	add_child(hud)
	hud.bind(player)
	add_child(NoteView.new())
	add_child(KeypadView.new())
	add_child(PauseMenu.new())
	end_screen = EndScreen.new()
	add_child(end_screen)

	var amb := Ambience.new()
	add_child(amb)
	amb.setup(level, player)

	director = HorrorDirector.new()
	add_child(director)
	director.setup(level, player, hud)
	director.escaped.connect(_on_escaped)
	add_child(investigation)
	investigation.setup(level, player, hud)

	await get_tree().create_timer(0.6).timeout
	loading.finish()
	hud.show_title("POSLEDNÍ SLUŽBA", "Nemocnice sv. Anny   /   Spis pokoje 104")
	GameState.show_message("Rodina zítra dostane úmrtní spis. Máš jednu noc prověřit, co se stalo na pokoji 104.", 7.5)
	GameState.timing = true
	if OS.has_feature("editor") and "--benchmark" in OS.get_cmdline_user_args():
		for z in level.zones.values():
			z.monitoring = false
		var stops := []
		for id: String in HospitalLevel.ROOMS:
			var r: Array = HospitalLevel.ROOMS[id]
			stops.append([id, Vector3(r[0] + 1.0, 0.05, r[1] + 1.0)])
		await load("res://scripts/dev/benchmark.gd").run(get_tree(), player, stops, "pribeh")
		return
	director.start_intro()


func _on_escaped() -> void:
	GameState.timing = false
	GameState.set_flag("escaped")
	GameState.record_result(true)
	player.set_controls(false)
	end_screen.show_end(investigation.file.solved)
