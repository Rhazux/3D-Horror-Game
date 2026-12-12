extends Node
## Technical route recorded from walks through production colliders and interactions.
## Only movement, aim, use and normal field menus are replayed. Never reposition the player.
var gs
var grid := AStarGrid2D.new()
const STEP := .22
var space:PhysicsDirectSpaceState3D
var used := {}
var last_reason := ""
var walked := 0.0
var navigator_us:=0
var journey_finished:=false
var evidence_log:PackedStringArray=[]
var game
var actor
var code: String
var out: String
var path: Array
var cursor := 0
var count := 0
var rows := PackedStringArray(["draw_frame,wall_usec,frame,tick,wall_ms,root_gpu_ms,root_render_cpu_ms,physics_ms,process_ms,draws,triangles,vram_bytes,static_bytes,pipeline_total,assets,journal,tool,storm,action,metres,navigation_us"])
var last := 0
var rendered_count := 0
var start := 0
var active := false
var hold := 0
var stuck := 0
var progress_tick := 0
var action := "walk"
var metres := 0.
var previous := Vector3.ZERO
var last_room := ""
var last_fire := -1000
var last_assets := 0
var trial_duration := 130
var capture := false
var cap_tags := {}
var rid: RID
var samples := 0
var opened := 0
var missed := 0

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	process_physics_priority=-100
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.substr(6)
		if arg.begins_with("--solve="):code=arg.substr(8)
		if arg.begins_with("--duration="):trial_duration=int(arg.substr(11))
		if arg=="--screens":capture=true
	go.call_deferred()

func go():
	gs=get_node("/root/GameState")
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
	if DisplayServer.get_name()!="headless":
		var warm=Time.get_ticks_msec()+30000
		while Time.get_ticks_msec()<warm:await get_tree().process_frame
	game._intro._take()
	await get_tree().create_timer(1.0).timeout
	game.dread._rng.seed=14450001
	game.dread.storm._rng.seed=14450002
	game.dread.storm._next=18.
	game.dread._next_event=12.
	space=game.get_world_3d().direct_space_state
	build_grid()
	navigator_us=0
	previous=actor.global_position
	last=Time.get_ticks_usec()
	start=last
	game._equip("print")
	print("SETTINGS native ",get_viewport().get_visible_rect().size," ratio ",get_viewport().scaling_3d_scale," FOV ",actor.cam.fov," vsync ",gs.vsync," cap ",gs.frame_limit," MSAA ",get_viewport().msaa_3d," fog ",game.level.env.volumetric_fog_enabled," SSR ",game.level.env.ssr_enabled," SDFGI ",game.level.env.sdfgi_enabled)
	print("CAMERA_START ",get_viewport().get_camera_3d()==actor.cam," ",get_viewport().get_camera_3d().get_path())
	print("BEGIN_UNIX ",Time.get_unix_time_from_system())
	active=true
	journey.call_deferred()

func stop_walk():
	for a in ["move_forward","move_back","move_left","move_right","sprint"]:Input.action_release(a)

func photo(tag: String):
	if not capture or cap_tags.has(tag):return
	cap_tags[tag]=true
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join(tag+".png"))

func _physics_process(_dt:float):
	if not active:return
	count+=1
	metres+=actor.global_position.distance_to(previous)
	previous=actor.global_position
	var room:String=game.level.room_name_at(previous)
	if last_room!=room:
		print("ROOM ",count," ",room)
		last_room=room
	if count>=trial_duration*60 :
		active=false
		stop_walk()
		finish.call_deferred()
		return
	if count==2400:game.dread._drop_prop.call_deferred()

func journey():
	if code.begins_with("N1"):
		await walk_to(cell(Vector3(8.781,0,7.265)))
		await face(Vector3(12.527,1.42,-2.007))
		action="rapid_turn"
		actor.rotation.y+=PI
		await get_tree().create_timer(.25).timeout
		actor.rotation.y-=PI
		await get_tree().create_timer(.25).timeout
		last_fire=count
		game.dread.storm.strike(1.)
		photo("counter-flash")
		await walk_to(cell(Vector3(11.075,0,11.352)))
		photo("counter-after")
	await search_floor()
	journey_finished=true
var composition := PackedInt32Array([0,0,0,0,0,0])
var wrong_camera_frames := 0
var wrong_camera_terrain := 0
func _process(_dt:float):
	if not active:return
	# Observe layout only. No viewport reads, visibility changes or composition diagnostics in timed runs.
	if game.desk.visible:
		var shell = game.desk.shell
		if is_instance_valid(shell.view) and shell.is_visible_in_tree():
			composition[3]+=1
			var surround:Control=shell.view.get_parent()
			if surround.size.x<=0.0 or surround.size.y<=0.0:composition[4]+=1
			if shell.view.render_target_update_mode==SubViewport.UPDATE_DISABLED:composition[5]+=1
	else:
		var grip=game.held_model
		if is_instance_valid(grip) and grip.art.is_visible_in_tree():
			composition[0]+=1
			if grip.panel.size.x<=0.0 or grip.panel.size.y<=0.0:composition[1]+=1
			if grip.view.render_target_update_mode==SubViewport.UPDATE_DISABLED:composition[2]+=1
	if get_viewport().get_camera_3d() != actor.cam:
		wrong_camera_frames+=1
		if not game.desk.visible:wrong_camera_terrain+=1
	var now=Time.get_ticks_usec()
	var pipelines=0
	for k in range(Performance.PIPELINE_COMPILATIONS_CANVAS, Performance.PIPELINE_COMPILATIONS_SPECIALIZATION+1):pipelines+=int(Performance.get_monitor(k))
	var tag="storm" if game.dread.storm._busy else ("post_storm" if count-last_fire<150 else "")
	rows.append("%d,%d,%d,%d,%.3f,%.3f,%.3f,%.3f,%.3f,%d,%d,%d,%d,%d,%d,%d,%s,%s,%s,%.2f,%d"%[Engine.get_frames_drawn(),now,rendered_count,count,(now-last)*.001,RenderingServer.viewport_get_measured_render_time_gpu(rid),RenderingServer.viewport_get_measured_render_time_cpu(rid),Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000,Performance.get_monitor(Performance.TIME_PROCESS)*1000,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED),int(Performance.get_monitor(Performance.MEMORY_STATIC)),pipelines,int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),int(game.desk.visible),game.file.held_tool,tag,action,metres,navigator_us])
	navigator_us=0
	rendered_count+=1
	last=now

func finish():
	while not journey_finished:await get_tree().process_frame
	await get_tree().physics_frame
	var fp=FileAccess.open(out.path_join("samples.csv"),FileAccess.WRITE)
	fp.store_string("\n".join(rows)+"\n")
	fp.close()
	print("LAYOUT_END ",JSON.stringify(Array(composition)))
	print("CAMERA_END ",wrong_camera_frames," ",wrong_camera_terrain)
	print("FOUND ",JSON.stringify(game.file.found.keys()) if game.file.found is Dictionary else str(game.file.found))
	print("END ",count," rendered_count ",rendered_count," m ",metres," events ",cursor," collected ",game.file.found.size()," inspections ",samples," missed ",missed," J ",opened)
	get_node("/root/GameState").quit_game()

func frames(count:int):
	for i in count:
		if not active:return
		await get_tree().physics_frame

func key(action_name:String):
	if action!="door":action="input_"+action_name
	for down in [true,false]:
		await get_tree().process_frame
		var ev:=InputEventAction.new()
		ev.action=action_name
		ev.pressed=down
		get_tree().root.push_input(ev,true)
		await frames(2)

func button(panel, label:String) -> bool:
	for b in panel.find_children("*","Button",true,false):
		if b.is_visible_in_tree() and b.text.trim_prefix("›  ")==label:
			b.grab_focus()
			await frames(2)
			await key("ui_accept")
			await frames(4)
			return true
	return false

func cell(v:Vector3)->Vector2i:return Vector2i(roundi(v.x/STEP),roundi(v.z/STEP))

func point(c:Vector2i)->Vector3:return Vector3(c.x*STEP,0,c.y*STEP)

func trace(a:Vector3,b:Vector3):
	var q:=PhysicsRayQueryParameters3D.create(a,b,3,[actor.get_rid()])
	return space.intersect_ray(q).get("collider")

func belongs(n,target)->bool:
	return n and (n==target or target.is_ancestor_of(n))

func face(v:Vector3):
	var dir:Vector3=(v-actor.head.global_position).normalized()
	actor.rotation.y=atan2(-dir.x,-dir.z)
	actor.head.rotation.x=asin(clampf(dir.y,-1,1))
	await frames(3)

func walk_to(dest:Vector2i)->bool:
	var start:=cell(actor.global_position)
	if not grid.is_in_boundsv(start):return false
	if grid.is_point_solid(start):
		var candidate:=start
		var nearest:=INF
		for dz in range(-2,3):
			for dx in range(-2,3):
				var c:=start+Vector2i(dx,dz)
				var dist:=point(c).distance_squared_to(actor.position)
				if grid.is_in_boundsv(c) and not grid.is_point_solid(c) and dist<nearest:
					nearest=dist
					candidate=c
		start=candidate
	var plan_start:=Time.get_ticks_usec()
	var path:=grid.get_id_path(start,dest)
	# Near a hinge the capsule can stand between grid cells. Try a short step
	# onto the adjacent reachable floor; the player still walks it with collision.
	if path.is_empty():
		for dz in range(-2,3):
			for dx in range(-2,3):
				var alt:=start+Vector2i(dx,dz)
				if not grid.is_in_boundsv(alt) or grid.is_point_solid(alt):continue
				if Vector2(point(alt).x-actor.position.x,point(alt).z-actor.position.z).length()>.47:continue
				path=grid.get_id_path(alt,dest)
				if not path.is_empty():break
			if not path.is_empty():break
	navigator_us+=Time.get_ticks_usec()-plan_start
	if path.is_empty():
		last_reason="no path from %s (blocked %s)" % [start,grid.is_point_solid(start)]
		if not used.has("doors_dumped"):
			used["doors_dumped"]=true
			for dn in game.level.doors:
				var d=game.level.doors[dn]
				if d.global_position.distance_to(actor.global_position)<6.0:
					print("NEAR DOOR ",dn," open ",d.is_open," locked ",d.locked," key ",d.key_item," at ",d.global_position)
			print("ACTOR AT ",actor.global_position," room ",game.level.room_name_at(actor.global_position))
		return false
	var old:Vector3=actor.global_position
	for c in path:
		if not active:return false
		var step:=point(c)
		for tick in 32:
			if not active:return false
			var diff:Vector3=step-actor.global_position
			diff.y=0
			if diff.length()<.080:break
			actor.rotation.y=atan2(-diff.x,-diff.z)
			actor.head.rotation.x=0
			var node=trace(actor.head.global_position,actor.head.global_position+diff.normalized()*.96)
			while node and node!=game.level and not node.has_method("handle_pos"):node=node.get_parent()
			if node and node.has_method("handle_pos") and not node.is_open:
				Input.action_release("move_forward")
				await face(node.handle_pos())
				if actor._focus!=node:
					last_reason="door focus "+str(node.name)+" saw "+str(actor._focus)
					return false
				action="door"
				print("DOOR ",count," ",node.name)
				await key("interact")
				photo("door")
				await frames(124)
				if not node.is_open:return false
				grid.set_point_solid(c,false)
				build_grid()
				return await walk_to(dest)
			action="sprint" if count%1380>1000 else "walk"
			if action=="sprint":Input.action_press("sprint")
			else:Input.action_release("sprint")
			Input.action_press("move_forward")
			await get_tree().physics_frame
			walked+=actor.global_position.distance_to(old)
			old=actor.global_position
			if tick==31:
				var hit=actor.get_last_slide_collision()
				var item=hit.get_collider() if hit else null
				last_reason="stuck at %s toward %s hit %s control %s desk %s pause %s get_tree().paused %s exit %s player_ui %s" % [actor.position,step,item.get_path() if item else "-",actor.controls_enabled,game.desk.visible,game.pause.is_open,game.get_tree().paused,game._exit_dialog.visible,game._player_ui.visible]
				if not used.has(str(c)):
					print("BLOCK ",last_reason)
					used[str(c)]=true
				if c!=cell(actor.position):grid.set_point_solid(c,true)
				Input.action_release("move_forward")
				return false
	Input.action_release("move_forward")
	await frames(4)
	return true

func build_grid():
	var _plan_start:=Time.get_ticks_usec()
	var bounds:Rect2=game.level.room_rects.values()[0]
	for r:Rect2 in game.level.room_rects.values():bounds=bounds.merge(r)
	var hall=game.level.public_hall
	if hall:
		for row:Array in hall.wing.ROOMS[hall.wing.address]:
			var r:Array=row[1]
			for x in [r[0],r[0]+r[2]]:
				for z in [r[1],r[1]+r[3]]:
					var g:Vector3=hall.wing.to_global(Vector3(x,0,z))
					bounds=bounds.expand(Vector2(g.x,g.z))
	grid.region=Rect2i(Rect2(bounds.position/STEP,bounds.size/STEP).grow(18))
	grid.cell_size=Vector2.ONE*STEP
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	var omit:Array[RID]=[actor.get_rid()]
	for leaf in game.level.doors.values():
		if not leaf.locked or (leaf.key_item!="" and gs.has_item(leaf.key_item)):
			if not leaf.is_open:omit.append(leaf._body.get_rid())
	var shape:=CapsuleShape3D.new()
	shape.radius=.298
	shape.height=1.72
	var sq:=PhysicsShapeQueryParameters3D.new()
	sq.shape=shape
	sq.collision_mask=1
	sq.exclude=omit
	var ray:=PhysicsRayQueryParameters3D.new()
	ray.collision_mask=1
	ray.exclude=omit
	for z in range(grid.region.position.y,grid.region.end.y):
		for x in range(grid.region.position.x,grid.region.end.x):
			var c:=Vector2i(x,z)
			var pos:=point(c)
			ray.from=pos+Vector3.UP*.17
			ray.to=pos-Vector3.UP*.12
			var floor_hit:=space.intersect_ray(ray)
			var solid:=floor_hit.is_empty()
			if not solid:
				sq.transform.origin=Vector3(pos.x,floor_hit.position.y+.88,pos.z)
				solid=not space.intersect_shape(sq,1).is_empty()
			grid.set_point_solid(c,solid)
	navigator_us+=Time.get_ticks_usec()-_plan_start

func operate(n, aim:Vector3)->bool:
	var _plan_start:=Time.get_ticks_usec()
	var points:Array[Vector2i]=[]
	var cc:=cell(aim)
	for dz in range(-8,9):
		for dx in range(-8,9):
			var c:=cc+Vector2i(dx,dz)
			if not grid.is_in_boundsv(c) or grid.is_point_solid(c):continue
			var eye:=point(c)+Vector3.UP*1.6
			if eye.distance_to(aim)>2.02 or Vector2(dx,dz).length()*STEP<.52:continue
			if belongs(trace(eye,aim+(aim-eye).normalized()*.15),n):points.append(c)
	points.sort_custom(func(a,b):return point(a).distance_squared_to(actor.position)<point(b).distance_squared_to(actor.position))
	navigator_us+=Time.get_ticks_usec()-_plan_start
	for c in points:
		if not active:return false
		if not await walk_to(c):continue
		await face(aim)
		if actor._focus!=n:continue
		await key("interact")
		await frames(4)
		# animated actions (brush, swab, flash) finish in real time; wait for them
		for w in 600:
			if not is_instance_valid(n) or not n.get("_busy"):break
			await frames(1)
		await frames(95)
		return true
	print("MISS ",n.name," ",cell(actor.position)," target ",cell(aim)," stances ",points.size()," ",last_reason)
	return false

func close_panels():
	for i in 4:
		if game._player_ui.visible:await button(game._player_ui,tr("deck.close"))
		elif game.desk.visible:await key("ui_cancel")
		else:break
		await frames(14)

func search_floor():
	var todo:Array=[]
	for n in game.level.pickup_nodes.values():todo.append([n,n.position+Vector3.UP*.05,"key"])
	for n in game.level.evidence_nodes.values():
		if n.kind not in ["terminal","phone","intro"]:todo.append([n,n.position+Vector3.UP*(.50 if n.kind=="seat" else .035),n.evidence_id])
	var progress:=true
	while progress and not todo.is_empty():
		progress=false
		todo.sort_custom(func(a,b):return a[1].distance_squared_to(actor.position)<b[1].distance_squared_to(actor.position))
		for pair in todo.duplicate():
			if not active:return
			var n=pair[0]
			if not is_instance_valid(n) or game.file.has(pair[2]):
				todo.erase(pair)
				continue
			if not active:return
			if not await operate(n,pair[1]):continue
			if is_instance_valid(n) and n.get("kind") in ["sample","print"] and not game.file.has(pair[2]):
				if not active:return
				if not await operate(n,pair[1]):continue
			if game.desk.visible:opened+=1
			await close_panels()
			if game._seated:
				await key("interact")
				await frames(50)
			if pair[2]=="key":build_grid()
			if game.file.has(pair[2]):samples+=1
			if samples%3==1 and not game.desk.visible:
				await key("journal");opened+=1
				await get_tree().create_timer(1.75).timeout
				await close_panels()
			print("INSPECT ",code," ",pair[2]," ",game.file.found.size())
			if pair[2]=="key" or game.file.has(pair[2]):
				todo.erase(pair)
				progress=true
	if not todo.is_empty():print("REMAIN ",todo.map(func(pair):return pair[2]))
