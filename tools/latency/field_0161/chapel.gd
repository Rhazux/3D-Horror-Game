extends Node
## Staged approach, actual door crossing and contact probes.
## Calls plan without starting a stroke to compare the actual acceptance gate.
var gs
var game
var actor
var code: String
var out: String
var rid:RID
func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	process_physics_priority=-100
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.substr(6)
		if arg.begins_with("--solve="):code=arg.substr(8)
	go.call_deferred()

func go():
	gs=get_node("/root/GameState")
	seed(154)
	gs.calibrated=true
	gs.set_preset(2)
	gs.auto_resolution=false
	gs.vsync=false
	gs.frame_limit=0
	gs.fullscreen=false
	gs.window_resolution=Vector2i(1920,1080)
	gs.apply_settings()
	var vp=get_viewport()
	vp.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	if DisplayServer.get_name()!="headless":DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS,true)
	for j in 3:
		get_window().size=Vector2i(1920,1080)
		await get_tree().process_frame
	vp.scaling_3d_scale=1.0
	Engine.physics_ticks_per_second=60
	rid=vp.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid,true)
	var t=Time.get_ticks_msec()
	var ses=load("res://scripts/cases/case_session.gd")
	ses.pending_case=load("res://scripts/cases/nc_generator.gd").from_code(code)
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	while true:
		await get_tree().process_frame
		game=get_tree().current_scene
		if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
	print("READY ",Time.get_ticks_msec()-t," ",vp.get_visible_rect().size," scale ",vp.scaling_3d_scale," preset ",gs.preset_index())
	actor=game.player
	RenderingServer.viewport_set_measure_render_time(rid,true)
	if DisplayServer.get_name()!="headless":
		var warm=Time.get_ticks_msec()+1800
		while Time.get_ticks_msec()<warm:await get_tree().process_frame
	await shot("brief")
	game._intro._take()
	await get_tree().create_timer(1.0).timeout
	game.dread._rng.seed=14450001
	game.dread.storm._rng.seed=14450002
	game.dread.storm._next=18.
	game.dread._next_event=12.

	var site=game.level
	var door
	for rec in site._door_record:
		var name1=site.room_name_at(rec[0]+Vector3.RIGHT)
		var name2=site.room_name_at(rec[0]-Vector3.RIGHT)
		print("DOOR ",rec[2]," ",rec[0]," ",name1," / ",name2)
		if ("Nave" in [name1,name2] and "Side chapel" in [name1,name2]):
			door=site.doors[rec[2][0]+"_"+rec[2][1]]
	if door==null:push_error("No Nave return");get_tree().quit(4);return
	var pass_count:=0
	var center:Vector3=door.to_global(Vector3(.548,.01,0))
	print("AT ",center, " locked ",door.locked," basis ",door.global_basis)
	# Exercise the real latch and approach the jamb from the hinge side.
	for sign0 in [1.,-1.]:
		var side:Vector3=door.global_basis.z*sign0
		var lateral:Vector3=door.global_basis.x
		var name0="east" if sign0>0 else "west"
		door.restore_closed()
		await stand(center+side*1.72,center+Vector3.UP*1.16)
		await shot(name0+"-closed")
		print("AIM ",actor._focus_prompt)
		await action("interact")
		await get_tree().create_timer(1.65).timeout
		print("OPEN ",door.swing," ",door.is_open)
		if not door.is_open:push_error("Latch");get_tree().quit(5);return
		await shot(name0+"-open")
		await walk(center-side*1.67,2.)
		if (actor.global_position-center).dot(-side)>1.3:pass_count+=1
		await stand(center-side*1.75-lateral*1.37,center+Vector3.UP*1.02)
		await shot(name0+"-return")
		await walk(center-side*.79-lateral*1.12,1.)
		await walk(center-side*.79,.94)
		await walk(center+side*1.56,1.52)
		var d=(actor.global_position-center).dot(side)
		print("RETURN ",name0," ",d," ",actor.global_position)
		if d>1.24:pass_count+=1
		door.restore_open(90.*sign0)
		await tick(3)
		print("RESTORED ",door.swing)
		await shot(name0+"-restored")
	print("PASSAGES ",pass_count,"/4")
	var mismatches:=0
	var valid:=0
	var blocked:=0
	var labels:=0
	for plate in site.get_node("Discovery").find_children("Exhibit*","Node3D",false,false):
		var id=plate.get_meta("record")
		var r=site.evidence_nodes[id]
		var ask=r.get_prompt()
		if not (ask.begins_with("Swab") or ask.begins_with("Brush") or ask.begins_with("Take cord") or ask.begins_with("Lift")):continue
		print("MARK ",id, " ",ask)
		var pos:Vector3=r.global_position
		var last:=""
		for distance in [1.71,1.46,1.30,1.26,1.2,1.06,.87,.63]:
			var hit:=false
			for i in 8:
				var p=pos+Vector3.FORWARD.rotated(Vector3.UP,i*TAU/8)*distance
				p.y=.012
				if not game._floor_ok(p,.32):continue
				await stand(p,pos+Vector3.UP*.012)
				actor.ray.force_raycast_update()
				actor._update_focus()
				if actor.ray.get_collider()!=r and actor._focus!=r:continue
				hit=true
				break
			if not hit:continue
			var offer=actor._focus==r
			var allowed:bool=game.held_model.plan(r)
			if allowed:
				game.held_model.moving=false
				game.held_model.point_owner=null
				game.held_model.posture="stand"
				game.held_model.offset=Vector3.ZERO
			if offer!=allowed:mismatches+=1
			if allowed:valid+=1
			else:blocked+=1
			print("CONTACT ",id," ",distance," ",offer," ",allowed," ",actor._focus_prompt)
			if last!=str(allowed):
				await shot(id+("-near" if allowed else "-far"))
				last=str(allowed)
		labels+=1
	print("CHECKED ",labels," REACHABLE ",valid," BLOCKED ",blocked," MISMATCH ",mismatches)
	gs.quit_game()

func stand(p:Vector3,aim:Vector3):
	actor.teleport(Transform3D(Basis.IDENTITY,p))
	actor.velocity=Vector3.ZERO
	look(aim)
	actor.reset_physics_interpolation()
	await tick(6)

func look(aim:Vector3):
	var delta:Vector3=(aim-actor.head.global_position).normalized()
	actor.rotation.y=atan2(-delta.x,-delta.z)
	actor.head.rotation.x=asin(delta.y)

func walk(goal:Vector3,limit:float):
	look(goal+Vector3.UP*1.4)
	Input.action_press("move_forward")
	for i in int(limit*60):
		await get_tree().physics_frame
		if actor.global_position.distance_to(goal)<.13:break
	Input.action_release("move_forward")
	await tick(10)

func tick(n:int):
	for i in n:await get_tree().physics_frame

func action(key:String):
	for pressed in [true,false]:
		var e=InputEventAction.new()
		e.action=key
		e.pressed=pressed
		get_viewport().push_input(e,true)
		await tick(2)
func shot(label:String):
	for i in 3:await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(out.path_join(label+".jpg"),.95)
