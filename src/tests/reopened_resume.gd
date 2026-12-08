extends SceneTree
# Run once with --prepare, then again with the same isolated profile.
const Files=preload("res://shelved/district_case.gd")
var game
var failures:Array[String]=[]

func _initialize():run.call_deferred()

func check(ok:bool, message:String):
	if not ok:
		failures.append(message)
		push_error(message)

func ready_field():
	for i in 200:
		await process_frame
		if not game.transferring and not game.c.is_empty():return
	check(false,"Address failed to open")

func run():
	var site:=0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--site="):site=int(arg.substr(7))
	game=load("res://scenes/records_office.tscn").instantiate()
	root.add_child(game)
	current_scene=game
	await process_frame
	var gs=root.get_node("GameState")
	gs.calm_motion=true
	gs.subtitles=true
	AudioServer.set_bus_mute(0,true)
	var code:=Files.code_for(site,2,41,3)
	if "--prepare" in OS.get_cmdline_user_args():
		game.mode="night"
		game.depart(code)
		await ready_field()
		game.free_look()
		var id:String=game.supply.details[2]
		game.interact(id)
		check(id not in game.run.found,"Unpowered instrument gave the original")
		game.interact("supply")
		game.interact(id)
		game.supply.advance()
		check(game.run.work_step==1 and not game.run.get("reconstructed",false),"Partial inspection")
		game.ui.back()
		game.interact("supply")
		game.run.notes["_notebook"]="Moje vlastní poznámka."
		game.save()
	else:
		check(game.state.attempt.get("mode")=="night","Night Shift lost on disk")
		game.enter_field(false)
		await ready_field()
		check(game.c.code==code and game.run.notes.get("_notebook")=="Moje vlastní poznámka.","Wrong saved file or note")
		check(not game.supply.powered() and game.run.work_step==1,"Power or tool reset")
		var id:String=game.supply.details[2]
		game.interact("supply")
		game.interact(id)
		game.supply.advance()
		game.supply.advance()
		check(game.run.found.count(id)==1 and game.run.reconstructed,"Original not recovered exactly once")
		game.free_look()
		game.interact("supply")
		game.interact(id)
		check(game.ui.page=="Record","Filed record lost when current interrupted")
	print("RESUME ",code," failures ",failures)
	if failures.is_empty():gs.quit_game()
	else:quit(1)
