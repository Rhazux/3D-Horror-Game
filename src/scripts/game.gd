extends Node3D
## Hlavní scéna hry: sestaví nemocnici, hráče, UI a spustí úvod.

var level: HospitalLevel
var player: Player
var hud: HUD
var director: HorrorDirector
var end_screen: EndScreen


func _ready() -> void:
	GameState.reset_run()
	get_tree().paused = false
	level = HospitalLevel.new()
	level.name = "Hospital"
	add_child(level)
	level.build()

	player = Player.new()
	player.name = "Player"
	add_child(player)
	player.global_transform = level.spawn

	hud = HUD.new()
	add_child(hud)
	hud.bind(player)
	add_child(NoteView.new())
	add_child(PauseMenu.new())
	end_screen = EndScreen.new()
	add_child(end_screen)

	var amb := Ambience.new()
	add_child(amb)
	amb.setup(level, player)

	director = HorrorDirector.new()
	add_child(director)
	director.setup(level, player)
	director.escaped.connect(_on_escaped)

	await get_tree().process_frame
	GameState.set_fade(1.0)
	GameState.fade_to(0.0, 2.5)
	hud.show_title("NEMOCNICE SV. ANNY", "Oddělení A  ·  23:47")
	GameState.timing = true
	director.start_intro()


func _on_escaped() -> void:
	GameState.timing = false
	GameState.set_flag("escaped")
	GameState.record_result(true)
	player.set_controls(false)
	end_screen.show_end()
