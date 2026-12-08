extends SceneTree
# Time from an action to completion of the next rendered frame.
var game
var timings:Array=[]
var output:=""
func _initialize():run.call_deferred()
func settle(n:int):
	for i in n:await process_frame
func measure(label:String, action:Callable):
	await settle(12)
	var begin:=Time.get_ticks_usec()
	action.call()
	var built:=Time.get_ticks_usec()
	await RenderingServer.frame_post_draw
	timings.append({"action":label,"cpu_ms":(built-begin)/1000.0,"to_draw_ms":(Time.get_ticks_usec()-begin)/1000.0})
func gaze():
	game.player.position=game.world.centres[0]+Vector3(-3.4,.02,1.30)
	game.player.rotation.y=0
	game.pitch=.09
func wall():
	game.player.position=game.world.centres[0]+Vector3(-game.world.span.x*.5+.35,.02,1.0)
	game.player.rotation.y=PI*.5
	game.pitch=0
func site(code:String):
	game.depart(code)
	while game.ui.page!="Opening file":await process_frame
	game.free_look()
	await settle(18)
func run():
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--json="):output=a.trim_prefix("--json=")
	game=load("res://scenes/records_office.tscn").instantiate()
	root.add_child(game)
	current_scene=game
	await settle(6)
	await site("SF3-34-00000")
	await measure("Light through the post-office counter glass",gaze)
	await measure("Torch near plaster",wall)
	await settle(28)
	if game.torch_hand.rotation.x>-.30:quit(1);return
	await measure("First local mechanism with spatial sound",game.supply.operate)
	game.office()
	await site("SF3-54-00000")
	game.run.found=["copy","original","cards"]
	game.run.packed=["Light frame"]
	game.ui.chosen_tool="Light frame"
	await measure("Open mounted film",game.ui.open.bind("Tool"))
	var sliders:Array=game.ui.find_children("*","HSlider",true,false)
	if sliders.size()!=3:quit(1);return
	await measure("Change film opacity",sliders[0].set_value.bind(62))
	if not is_equal_approx(game.ui.opacity,.62):quit(1);return
	var f:=FileAccess.open(output,FileAccess.WRITE)
	f.store_string(JSON.stringify(timings))
	f.close()
	print("DRAW EVENTS ",JSON.stringify(timings))
	root.get_node("GameState").quit_game()
