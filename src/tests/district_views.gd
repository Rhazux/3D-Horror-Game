extends SceneTree
# Capture the actual game viewport with its production camera and HUD.
const Files=preload("res://shelved/district_case.gd")
var dest:=""
func _initialize():run.call_deferred()
func shot(name:String) -> void:
	for i in 12:await process_frame
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	im.save_jpg(dest+"/"+name+".jpg",.90)
	print("CAPTURE ",name)
func run():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):dest=arg.trim_prefix("--capture=")
	if dest=="":quit(2);return
	var game=load("res://scenes/records_office.tscn").instantiate()
	root.add_child(game)
	await shot("office")
	game.focus_board();await shot("board")
	game.ui.open("Field Manual");await shot("manual")
	game.ui.open("Equipment Counter");await shot("counter")
	game.free_look()
	for i in 5:
		game.depart(Files.code_for(i,1,0,2))
		while game.ui.page!="Opening file":await process_frame
		game.free_look()
		await shot(Files.addresses()[i].id+"-entry")
		# Fixed normal-height viewpoint in the occupied main room for address cards.
		game.player.position=game.world.centres[1]+Vector3(0,.01,game.world.span.y*.41)
		game.cam.look_at(game.world.centres[1]+Vector3(-1.3,1.36,-1.7))
		game.pitch=game.cam.rotation.x
		await shot(Files.addresses()[i].id)
		var survey=load("res://shelved/district_world.gd").new()
		var empty_case:Dictionary=game.c.duplicate()
		empty_case.records={}
		game.world.hide()
		game.add_child(survey)
		survey.field(empty_case)
		game.hud.hide()
		await shot("survey-"+str(Files.addresses()[i].id))
		game.hud.show()
		survey.queue_free()
		game.world.show()
		game.office()
	game.queue_free()
	for i in 5:await process_frame
	quit()
