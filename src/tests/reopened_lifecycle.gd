extends SceneTree
# Exercise repeated room lifetimes and a rebound key in a disposable profile.
var game
var failures:Array=[]
func _initialize():run.call_deferred()
func wait_frames(n:int):
	for i in n:await process_frame
func check(ok:bool,label:String):
	if not ok:failures.append(label)
func key(code:int):
	var e:=InputEventKey.new()
	e.physical_keycode=code
	e.keycode=code
	e.pressed=true
	root.push_input(e,true)
	await process_frame
	e.pressed=false
	root.push_input(e,true)
	await process_frame
func run():
	game=load("res://scenes/records_office.tscn").instantiate()
	root.add_child(game)
	current_scene=game
	await wait_frames(4)
	game.ui.open("Office menu")
	game.remapping="journal"
	await key(KEY_K)
	game.free_look()
	for i in 12:
		await key(KEY_K)
		check(game.ui.page=="Field Manual" and game.held,"journal "+str(i))
		var focus:=root.gui_get_focus_owner()
		if focus:focus.release_focus()
		await key(KEY_K)
		check(not game.held,"close "+str(i))
	var mem:Array=[]
	for i in 20:
		var site:int=[0,1,2,4][i%4]
		var code:String="SF3-%d2-%05d"%[site+1,i]
		game.depart(code)
		for frame in 200:
			await process_frame
			if game.ui.page=="Opening file":break
		check(game.c.code==code,"code "+code)
		game.free_look()
		game.state.attempt={}
		game.run={}
		game.office()
		await wait_frames(10)
		mem.append([Performance.get_monitor(Performance.OBJECT_NODE_COUNT),Performance.get_monitor(Performance.MEMORY_STATIC)])
	print("CYCLES ",JSON.stringify(mem))
	check(mem[-1][0]<=mem[3][0]+2,"node growth")
	print("SOAK failures ",failures)
	if failures.is_empty():root.get_node("GameState").quit_game()
	else:quit(1)
