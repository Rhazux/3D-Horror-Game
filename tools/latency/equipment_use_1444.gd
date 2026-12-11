extends Node
## A controlled spawn pose followed by genuine input and uncut exported frames.
var task:=""
var out:=""
var game
var actor
func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--task="):task=a.substr(7)
		if a.begins_with("--out="):out=a.substr(6)
	go.call_deferred()
func tick(n):
	for i in n:await get_tree().process_frame
func push(action):
	for down in [true,false]:
		var e=InputEventAction.new()
		e.action=action
		e.pressed=down
		get_tree().root.push_input(e,true)
func aim(n)->bool:
	var hit=n.global_position
	for pass_ in 3:
		if pass_==0:
			for shape:CollisionShape3D in n.find_children("*","CollisionShape3D",true,false):
				if not shape.disabled:hit=shape.global_position;break
		else:hit=n.global_position+Vector3.UP*(.025 if pass_==1 else .13)
		for i in 36:
			var a=float(i%12)*TAU/12.
			var p=hit+Vector3(sin(a),0,cos(a))*(.86+.25*floorf(i/12.))
			actor.position=Vector3(p.x,.012,p.z)
			actor.velocity=Vector3.ZERO
			actor.reset_physics_interpolation()
			await tick(3)
			var dir=(hit-actor.head.global_position).normalized()
			actor.rotation.y=atan2(-dir.x,-dir.z)
			actor.head.rotation.x=asin(dir.y)
			await tick(4)
			if actor._focus==n:return true
	return false
func go():
	await tick(3)
	var gs=get_node("/root/GameState")
	gs.calibrated=true
	gs.set_preset(2)
	gs.fullscreen=false
	gs.window_resolution=Vector2i(1280,720)
	gs.apply_settings()
	var gen=load("res://scripts/cases/nc_gen_v3.gd")
	var c:Dictionary
	for i in range(5600,5680):
		c=gen.generate_new(3,2,i)
		if task!="camera" or c.evidence.any(func(e):return e.kind=="trait" and e.get("method","")=="photo"):break
	if task=="ap2":c=load("res://scripts/cases/nc_generator.gd").from_code("N413-AAFRB-A")
	if task=="phone":c=load("res://scripts/cases/case_generator.gd").generate_new(1,5600)
	load("res://scripts/cases/case_session.gd").pending_case=c
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	for i in 2000:
		await tick(1)
		game=get_tree().current_scene
		if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
	game._intro._take()
	actor=game.player
	actor.look_enabled=false
	await tick(60)
	var item=null
	if task=="key":
		for n in game.level.pickup_nodes.values():
			if n.model=="key":item=n;break
	elif task not in ["torch","terminal"]:
		for n in game.level.evidence_nodes.values():
			if task=="camera" and n.kind=="trait" and n.data.get("method","")=="photo":item=n;break
			if task=="ap2" and n.data.has("recording"):item=n;break
			if task==n.kind:item=n;break
	if item==null and task not in ["torch","terminal"]:
		print("NO TARGET ",task," ",c.code)
		gs.quit_game(2);return
	if item and not await aim(item):print("AIM FAILED ",task);gs.quit_game(3);return
	game._equip("")
	await tick(32)
	var seen={}
	var duplicate:=false
	var start_y:float=actor.rotation.y
	for i in 108:
		if i==10:
			if item:push("interact")
			elif task=="terminal":push("journal")
			else:Input.action_press("sprint");Input.action_press("move_forward")
		if task=="torch":
			if i==20 or i==34:push("flashlight")
			if i==45:Input.action_release("move_forward");Input.action_release("sprint")
			actor.rotation.y=start_y+PI*smoothstep(42.,65.,float(i))
		if i==75 and task=="ap2" and game._player_ui.visible:game._player_ui.close_player()
		if i==72 and task=="terminal" and game.desk.visible:game.desk.open_desk("terminal")
		await tick(1)
		await RenderingServer.frame_post_draw
		var grip=game.held_model
		if grip.art.is_visible_in_tree():
			seen[grip.rig.kind]=true
			if grip.rig.handle.get_children().filter(func(n):return n.visible).size()!=1:duplicate=true
		if game.desk.visible:seen["desk"]=true
		if game._player_ui.visible:seen["AP-2"]=true
		if DisplayServer.get_name()!="headless":get_viewport().get_texture().get_image().save_jpg(out.path_join("frame%04d.jpg"%i),.92)
	print("TAKE ",task," ",c.code," visible ",seen," duplicate ",duplicate)
	gs.quit_game(4 if duplicate else 0)
