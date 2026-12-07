extends SceneTree
var game
var errors:Array=[]
var mode:=""
var capture:=""
var large:=false
var surface:Viewport
var requested:=Vector2i.ZERO
func _initialize():run.call_deferred()
func expect(b:bool,label:String) -> void:
	if not b:errors.append(label);printerr("FAIL ",label)
func wait_for_file():
	while game.ui.page!="Opening file":await process_frame
	game.free_look()
func action(name:String):
	var e:=InputEventAction.new();e.action=name;e.pressed=true;surface.push_input(e,true);await process_frame
	e=InputEventAction.new();e.action=name;e.pressed=false;surface.push_input(e,true);await process_frame
func snap(name:String):
	if capture=="" or DisplayServer.get_name()=="headless":return
	await process_frame;await RenderingServer.frame_post_draw;surface.get_texture().get_image().save_jpg(capture+"/"+name+".jpg",.9)
func run():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--mode="):mode=arg.substr(7)
		if arg.begins_with("--capture="):capture=arg.substr(10)
		if arg=="--large":large=true
		if arg.begins_with("--render-size="):
			var xy:=arg.trim_prefix("--render-size=").split("x")
			requested=Vector2i(int(xy[0]),int(xy[1]))
	var gs=root.get_node("GameState")
	gs.text_large=large;gs.calm_motion=true
	surface=root
	if requested!=Vector2i.ZERO:
		var render:=SubViewport.new()
		render.size=requested
		render.size_2d_override=Vector2i(1600,900)
		render.size_2d_override_stretch=true
		render.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		root.add_child(render)
		surface=render
	game=load("res://scenes/records_office.tscn").instantiate();surface.add_child(game)
	await process_frame
	if mode=="archive":
		game.interact("folder")
		expect(game.ui.page=="Filed report" and game.ui.archive_item.code=="SF1-52-00000","last filed cinema report")
		await snap("SPOILER-archive")
	elif mode=="seed":
		game.depart("SF1-52-00000");await wait_for_file()
		game.interact("roster");game.free_look()
		game.run.notes.roster="Česká poznámka J a mezera"
		game.run.pins["Ada Shaw"]=[{"id":"roster","reason":"Původní důvod."}]
		game.run.draft[1]="Projection Booth";game.run.links[1]=["roster"];game.run.theory="Ellis Ward";game.save()
	elif mode=="reopen":
		expect(not game.state.attempt.is_empty(),"lost attempt")
		game.enter_field(true);await wait_for_file()
		expect(game.run.notes.roster=="Česká poznámka J a mezera" and game.run.found==["roster"] and game.run.pins["Ada Shaw"][0].reason=="Původní důvod." and game.run.theory=="Ellis Ward" and game.run.links[1]==["roster"],"restart state")
		game.ui.open("Leave the address");game.ui.go("Confirm submission");game.ui.submit()
		expect(game.last_result.score==0 and game.last_result.rows[1].state=="Correct, insufficient support","weak cited answer")
		game.office()
		game.interact("folder")
		expect(game.ui.page=="Filed report" and game.ui.archive_item.run==game.state.archive[0].run,"physical folder")
	elif mode=="views":
		game.ui.open("Equipment Counter")
		var edit:LineEdit=game.ui.left.find_children("*","LineEdit",true,false)[0]
		edit.grab_focus()
		for character in ["J"," ","K"]:
			var ev:=InputEventKey.new();ev.keycode=KEY_SPACE if character==" " else KEY_J if character=="J" else KEY_K
			ev.physical_keycode=ev.keycode;ev.unicode=character.unicode_at(0);ev.pressed=true;surface.push_input(ev,true);await process_frame
			ev.pressed=false;surface.push_input(ev,true);await process_frame
		expect(edit.text=="J K" and game.ui.page=="Equipment Counter","typing J and space")
		game.free_look()
		var pos:Vector3=game.player.position;game.player.rotation.y=PI
		await action("planning_board")
		expect(game.ui.page=="Planning Board" and game.office_cam.current and game.player.position.is_equal_approx(pos),"camera physical pose")
		await snap("board-"+str(surface.get_texture().get_height()))
		game.free_look()
		expect(is_equal_approx(game.player.rotation.y,PI) and game.cam.current,"look restored")
		var previous_text:=""
		for seed_value in [0,1]:
			game.ui.open("Planning Board")
			var values:PackedStringArray=[]
			for n in game.ui.find_children("*","Label",true,false):values.append(n.text)
			for n in game.ui.find_children("*","Button",true,false):values.append(n.text)
			var public_copy="|".join(values)
			if seed_value:expect(public_copy==previous_text,"board leak")
			previous_text=public_copy
			game.depart("SF1-54-%05d"%seed_value)
			var loading:String=""
			for n in game.ui.find_children("*","Label",true,false):loading+=n.text
			expect(not loading.contains(game.c.story.title) and not loading.contains(game.c.story.victim),"loading leak")
			await wait_for_file()
			game.run.found=game.c.records.keys()
			game.ui.open("Evidence & Suspects");await process_frame;await process_frame
			expect(game.ui.foot.get_global_rect().end.y<=game.ui.size.y+2,"footer clipped")
			expect(game.ui.right.find_children("*","Button",true,false).size()>=20,"people missing")
			game.ui.rscroll.scroll_vertical=9999
			await snap("people-"+str(surface.get_texture().get_height())+("-large" if large else ""))
			game.state.attempt={};game.run={};game.office()
		game.depart("SF1-52-00000");await wait_for_file()
		game.ui.open("Confirm submission");game.ui.submit()
		expect(game.last_result.score==0 and game.last_result.rows[0].state=="Unanswered","empty report")
		game.office()
	print("DISTRICT EDGES ",mode," failures ",errors.size())
	game.queue_free()
	for i in 5:await process_frame
	quit(0 if errors.is_empty() else 1)
