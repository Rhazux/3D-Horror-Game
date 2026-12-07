extends SceneTree
var game
var failures:Array=[]

func _initialize():run.call_deferred()
func check(ok:bool,label:String):
	if not ok:failures.append(label);push_error(label)
func frames(n:int):
	for i in n:await physics_frame
func click(label:String):
	for b in game.ui.find_children("*","Button",true,false):
		if b.text==label and b.is_visible_in_tree():
			b.pressed.emit()
			await process_frame
			return true
	return false
func run():
	game=load("res://scenes/records_office.tscn").instantiate()
	root.add_child(game)
	await frames(5)
	check(game.lamp.shadow_enabled,"Solid-door shadows disabled")
	var light_before:bool=game.lamp.visible
	game.toggle_torch();game.toggle_torch()
	check(game.lamp.visible==light_before and game.torch_hand.find_child("Thumb_Pad",true,false)!=null,"Switch or thumb")
	game.depart("SF2-32-00000")
	while game.ui.page!="Opening file":await process_frame
	game.free_look()
	for id in ["blood","trace"]:
		game.interact(id)
		check(game.ui.page=="Collect sample" and id not in game.run.found,"Premature collection")
		game.ui.back()
		check(id not in game.run.found and not game.held,"Cancelled collection")
		game.interact(id)
		check(await click("Seal and file sample"),"Missing seal action")
		check(game.run.found.count(id)==1 and game.ui.record_id==id,"Sample label or quantity")
		game.free_look()
		game.interact(id)
		check(game.ui.page=="Record" and game.run.found.count(id)==1,"Duplicate sample")
		game.free_look()
	var c:Vector3=game.world.centres[0]
	game.player.position=c+Vector3(-game.world.span.x*.5+.35,.02,1.0)
	game.player.rotation.y=PI*.5;game.pitch=0;game.cam.rotation.x=0
	await frames(25)
	check(game.torch_hand.rotation.x<-.30,"Torch did not withdraw at wall")
	game.player.position=c+Vector3(0,.02,1.0)
	await frames(28)
	check(absf(game.torch_hand.rotation.x)<.12,"Torch did not return")
	print("FIELD HANDLING ",failures.size()," failures")
	game.queue_free()
	await frames(4)
	quit(0 if failures.is_empty() else 1)
