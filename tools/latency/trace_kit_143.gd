extends Node
## Isolated Windows export check. Tests real interactions, separate from player-only runs.
var gs
var game
var out := ""
var photos := false
var fails := 0

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.substr(6)
	photos=DisplayServer.get_name()!="headless"
	run.call_deferred()

func require_pass(ok:bool,label:String):
	if not ok:
		print("PICKUP FAIL ",label)
		fails+=1

func picture(label:String):
	if not photos:return
	for i in 12:await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(out.path_join(label+".jpg"),.95)

func run():
	gs=get_node("/root/GameState")
	gs.calibrated=true
	gs.set_preset(2)
	gs.auto_resolution=false
	gs.vsync=false
	gs.fullscreen=false
	gs.window_resolution=Vector2i(1600,900)
	if photos:gs.frame_limit=20
	gs.apply_settings()
	var session=load("res://scripts/cases/case_session.gd")
	var gen=load("res://scripts/cases/nc_gen_v3.gd")
	var c:Dictionary={}
	for seed_v in range(4200,4270):
		c=gen.generate_new(3,0,seed_v)
		var traits=c.evidence.map(func(e):return e.get("trait",""))
		if "B" in traits and "C" in traits:break
	print("PICKUP CODE ",c.code)
	session.pending_case=c
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	while true:
		await get_tree().process_frame
		game=get_tree().current_scene
		if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
	game._intro._take()
	game.dread._next_event=500.0
	await get_tree().create_timer(.7).timeout
	game._equip("sample")
	for mark in ["B","C"]:
		var key="tweezers" if mark=="B" else "lift_tape"
		var active=null
		for node in game.level.evidence_nodes.values():
			if node.kind=="trait" and node.data.get("trait","")==mark:
				active=node
				break
		if active==null:
			require_pass(false,"missing "+mark)
			continue
		var id=active.evidence_id
		var before=game.file.found.size()
		var prompt=active.get_prompt()
		require_pass(prompt.contains("tweezers" if mark=="B" else "tape"),"specific prompt")
		active.interact(game.player)
		require_pass(game.file.held_tool==key and game.file.found.size()==before,"ready only")
		await get_tree().create_timer(.55).timeout
		require_pass(game.held_model.has_node("TraceTool") and game.held_model.art.is_visible_in_tree() and game.held_model.tool==key,"visible tool")
		var restored=load("res://scripts/cases/case_file.gd").from_dict(game.file.to_dict())
		require_pass(restored.held_tool==key,"restored tool")
		await picture(key)
		active.interact(game.player)
		active.interact(game.player)
		require_pass(active._busy,"debounce")
		await get_tree().create_timer(1.1,true).timeout
		require_pass(active.collected and game.file.found.size()==before+1 and game.desk.visible,"one entry")
		require_pass(active.get_prompt()=="Review evidence","review")
		print("PICKUP ",mark," ",key," ",prompt," ",game.file.found.size())
		await picture(key+"_entry")
		game.desk.close_desk()
		await get_tree().process_frame
	game._equip("sample")
	await get_tree().create_timer(.55).timeout
	require_pass(game.file.held_tool=="sample" and game.held_model.has_node("SamplingTool") and game.held_model.art.is_visible_in_tree() and game.held_model.tool=="sample","blood swab")
	game._equip("print")
	await get_tree().create_timer(.55).timeout
	require_pass(game.file.held_tool=="print" and game.held_model.has_node("SamplingTool") and game.held_model.art.is_visible_in_tree() and game.held_model.tool=="print","brush")
	print("PICKUP FINISH ",fails)
	gs.quit_game()
