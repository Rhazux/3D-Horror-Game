extends SceneTree
## Exercises the same field desk controls as the export; all profiles are disposable.

var game
var failures:Array=[]

func _initialize() -> void:run.call_deferred()

func frames(n:int) -> void:
	for i in n:await process_frame

func check(ok:bool,description:String) -> void:
	print("PASS " if ok else "FAIL ",description)
	if not ok:failures.append(description)

func click(caption:String) -> bool:
	for b in game.ui.find_children("*","Button",true,false):
		if b.text==caption and b.is_visible_in_tree():
			b.pressed.emit()
			await process_frame
			return true
	push_error("Missing "+caption+" on "+game.ui.page)
	failures.append(caption)
	return false

func run() -> void:
	game=load("res://scenes/records_office.tscn").instantiate()
	root.add_child(game)
	await frames(12)
	game.depart("SF2-52-00000")
	while game.ui.page!="Opening file":await process_frame
	game.ui.back()
	for id in ["blood","trace"]:
		game.interact(id)
		var rig:Node3D=game.ui.workbench
		check(is_instance_valid(rig) and rig.left.visible and rig.right.visible and not game.torch_hand.visible,"Two hands work by the mounted lamp")
		game.ui.back()
		await frames(50)
		check(id not in game.run.found and not game.held and game.torch_hand.visible,"Cancel before sealing restores the torch")
		game.interact(id)
		await click("Seal and file sample")
		check(game.run.found.count(id)==1 and game.ui.workbench.left.visible and not game.ui.workbench.right.visible,"Sealed labelled container remains in hand")
		game.free_look()
	game.interact("roster")
	await click("Put down")
	check(is_instance_valid(game.ui.workbench) and game.held,"An open folder receives the original")
	game.ui.back()
	await frames(60)
	check(not game.held and game.run.found.count("roster")==1,"Interrupted filing leaves one record")
	game.interact("first")
	await click("Load cassette")
	check(game.ui.page=="Tape transport" and is_instance_valid(game.ui.workbench),"Cassette approaches the physical transport")
	game.ui.back()
	await frames(60)
	check(game.ui.page=="Record" and not is_instance_valid(game.ui.playback),"Cancel loading starts no player")
	await click("Load cassette")
	await frames(80)
	check(is_instance_valid(game.ui.playback),"A single player opens after insertion")
	if is_instance_valid(game.ui.playback):
		game.ui.playback.close_player()
		check(game.ui.page=="Tape transport" and game.ui.ejecting_tape,"Closing the player ejects the cassette")
	await frames(85)
	check(game.ui.page=="Record" and game.run.deck_marks.has("first"),"Record view returns with the tape bookmark saved")
	game.free_look()
	for id in ["copy","original","cards"]:
		game.interact(id);game.free_look()
	game.run.packed=["Light frame","Comparison folio"]
	game.interact("lab")
	check(is_instance_valid(game.ui.workbench.lid),"The field case opens on its rear hinge")
	await click("Light frame")
	var rig:Node3D=game.ui.workbench
	check(is_instance_valid(rig.overlay) and rig.left.visible and rig.right.visible,"Both originals mount on the hand-held light frame")
	var sliders=game.ui.find_children("*","HSlider",true,false)
	if sliders.size()==3:
		sliders[0].value=37;sliders[1].value=22;sliders[2].value=-9
	var prior:Vector3=rig.overlay.position
	await click("Frame 418 · advance")
	check(game.run.light_frame.frame==1 and game.ui.workbench.overlay.position.is_equal_approx(prior),"Changing film frames preserves physical registration")
	await click("Put back in the case")
	await frames(70)
	check(game.tool_name=="" and game.ui.page=="Field kit","Tool returns to its compartment")
	await click("Comparison folio")
	var opts=game.ui.find_children("*","OptionButton",true,false)
	if opts.size()==2:
		var second:int=game.run.found.find("cards")
		opts[1].select(second);opts[1].item_selected.emit(second)
	check(game.run.get("folio",[]).has("cards"),"The selected original pair persists")
	var saved:Dictionary=load("res://shelved/district_store.gd").read()
	game.free_look()
	game.state=saved
	game.enter_field(false)
	await frames(24)
	game.interact("lab")
	await click("Light frame")
	var restored=game.ui.find_children("*","HSlider",true,false)
	check(restored.size()==3 and restored[0].value==37 and restored[1].value==22 and restored[2].value==-9 and int(game.run.light_frame.frame)==1 and game.run.folio[1]=="cards","Registration, selected frame and folio pair survive reloading the saved attempt")
	game.free_look()
	game.queue_free()
	await frames(10)
	print("WORKBENCH ",failures.size()," failures")
	quit(0 if failures.is_empty() else 1)
