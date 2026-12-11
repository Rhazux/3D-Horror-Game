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
	await tick(4)
	var gs=get_node("/root/GameState")
	gs.calibrated=true
	gs.set_preset(2)
	gs.auto_resolution=false
	gs.vsync=false
	gs.frame_limit=0
	gs.fullscreen=false
	gs.window_resolution=Vector2i(1920,1080)
	gs.apply_settings()
	get_window().content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	get_window().size=Vector2i(1920,1080)
	var gen=load("res://scripts/cases/nc_gen_v3.gd")
	var map=int(task)
	var c:Dictionary
	for seed_ in range(5600,5680):
		c=gen.generate_new(map,1,seed_)
		if c.evidence.any(func(e):return e.kind in ["sample","print"]):break
	load("res://scripts/cases/case_session.gd").pending_case=c
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	for i in 2000:
		await tick(1)
		game=get_tree().current_scene
		if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
	game._intro._take()
	actor=game.player
	actor.look_enabled=false
	await tick(14)
	var item=null
	for n in game.level.evidence_nodes.values():
		if n.kind in ["sample","print"]:item=n;break
	if not item or not await aim(item):print("AIM FAILED ",map);gs.quit_game(2);return
	var samples=PackedStringArray(["phase,frame_ms"])
	var last:=Time.get_ticks_usec()
	var begin=last
	var before:int=game.file.found.size()
	game._equip("")
	var step:=0
	while Time.get_ticks_usec()-begin<5000000:
		var t:float=(Time.get_ticks_usec()-begin)*.000001
		if t>.25 and step==0:push("interact");step=1
		if t>1.18 and step==1:push("interact");step=2
		if t>3.1 and step==2 and game.desk.visible:game.desk.close_desk();step=3
		await get_tree().process_frame
		var now:=Time.get_ticks_usec()
		var phase="draw" if step<=1 else ("journal" if game.desk.visible else ("collect" if step==2 else "return"))
		samples.append("%s,%.3f"%[phase,(now-last)*.001])
		last=now
	var f=FileAccess.open(out.path_join("pickup.csv"),FileAccess.WRITE)
	f.store_string("\n".join(samples)+"\n");f.close()
	print("PICKUP ",c.code," ",item.kind," count ",game.file.found.size()-before," phase ",step," resolution ",get_viewport().get_texture().get_size())
	gs.quit_game(0 if item.collected and game.file.found.size()==before+1 and step==3 else 3)
