extends Node
## Export QA only. Derived from tests/v3_acceptance.gd through the first opened record.
## --solve=CODE --out=DEST --data-dir=ISOLATED. Records frame times without image capture.
# Black-box input replay. Answer candidates come exclusively from acquired records.
var game
var actor
var grid := AStarGrid2D.new()
const STEP := .22
var gs
var space:PhysicsDirectSpaceState3D
var used := {}
var last_reason := ""
var walked := 0.0
var exits
var code := ""
var mode := "standard"
var negative := ""

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	run.call_deferred()

func frames(count:int):
	for i in count:await get_tree().process_frame

func key(action:String):
	for down in [true,false]:
		var ev:=InputEventAction.new()
		ev.action=action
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

func button_prefix(panel, label:String) -> bool:
	for b in panel.find_children("*","Button",true,false):
		if b.is_visible_in_tree() and b.text.begins_with(label):
			b.grab_focus()
			await frames(2)
			await key("ui_accept")
			await frames(4)
			return true
	return false

func cell(v:Vector3)->Vector2i:return Vector2i(roundi(v.x/STEP),roundi(v.z/STEP))
func point(c:Vector2i)->Vector3:return Vector3(c.x*STEP,0,c.y*STEP)

var qa_grid_us:int = 0

func build_grid():
	var grid_begin:=Time.get_ticks_usec()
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
	qa_grid_us += Time.get_ticks_usec() - grid_begin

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
		var step:=point(c)
		for tick in 32:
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
				await key("interact")
				phase="door"
				door_count+=1
				await get_tree().create_timer(1.45).timeout
				phase="walk"
				if not node.is_open:return false
				grid.set_point_solid(c,false)
				build_grid()
				return await walk_to(dest)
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

func operate(n, aim:Vector3)->bool:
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
	for c in points:
		if not await walk_to(c):continue
		await face(aim)
		if actor._focus!=n:continue
		phase="use"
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
		if game._player_ui.visible or game.desk.visible:await key("ui_cancel")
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
			var n=pair[0]
			if not is_instance_valid(n) or game.file.has(pair[2]):
				todo.erase(pair)
				continue
			if not await operate(n,pair[1]):continue
			if is_instance_valid(n) and n.get("kind") in ["sample","print"] and not game.file.has(pair[2]):
				if not await operate(n,pair[1]):continue
			if game.desk.visible:
				phase="reading"
				await frames(45)
				await close_panels()
				return
			await close_panels()
			phase="walk"
			if game._seated:
				await key("interact")
				await frames(50)
			if pair[2]=="key":build_grid()
			print("INSPECT ",code," ",pair[2]," ",game.file.found.size())
			if pair[2]=="key" or game.file.has(pair[2]):
				todo.erase(pair)
				progress=true
	if not todo.is_empty():print("REMAIN ",todo.map(func(pair):return pair[2]))

func problem(reason:String):
	if game and game.get("level"):
		for dn in game.level.doors:
			var d=game.level.doors[dn]
			print("DOOR ",dn," open ",d.is_open," locked ",d.locked," key ",d.key_item," has ",gs.has_item(d.key_item) if d.key_item!="" else "-"," at ",d.global_position)
		print("ITEMS ",gs.inventory," ACTOR ",actor.global_position if actor else "-")
	print("CASE FAIL ",code," ",mode," ",reason," distance ",walked)
	get_tree().quit(1)

func run():
	await frames(3)
	var isolated:=false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--data-dir="):isolated=true
		if a.begins_with("--solve="):code=a.trim_prefix("--solve=")
		if a=="--night":mode="night"
		if a.begins_with("--negative="):negative=a.trim_prefix("--negative=")
	if not isolated or code=="":problem("profile or code");return
	gs=get_tree().root.get_node("GameState")
	gs.calibrated=true
	gs.set_preset(2)
	gs.auto_resolution=false
	gs.vsync=false
	gs.frame_limit=0
	gs.fullscreen=false
	gs.window_resolution=Vector2i(1920,1080)
	gs.apply_settings()
	get_window().content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS,true)
	await frames(2)
	get_window().size=Vector2i(1920,1080)
	await frames(6)
	get_window().size=Vector2i(1920,1080)
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(),true)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.substr(6)
	var session=load("res://scripts/cases/case_session.gd")
	var gen=load("res://scripts/cases/nc_generator.gd")
	# Fixture selection only. No access to the case's solution or unrevealed facts.
	var selected:Dictionary=gen.from_code(code)
	if selected.has("error") or selected.is_empty():problem("code "+str(selected.get("error","")));return
	if mode=="night":selected.field_mode=mode
	session.pending_case=selected
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	for i in 2000:
		await get_tree().process_frame
		game=get_tree().current_scene
		if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
	if not await button(game._intro,tr("brief.take")):problem("intro");return
	await frames(45)
	actor=game.player
	game.desk.visibility_changed.connect(func(): print("DESK ", game.desk.visible, " found ", game.file.found.size(), " at ", actor.position, " walked ", walked))
	if game.file.c.pavilion=="prijem":
		if game.level.get_script()!=load("res://scripts/cases/original_case_hospital.gd"):problem("wrong hospital scene");return
	elif not is_instance_valid(game.level.public_hall) or game.level.public_hall.wing.address!=game.file.c.pavilion:
		problem("missing address or wrong public hall")
		return
	space=game.get_world_3d().direct_space_state
	build_grid()
		
	print("NATIVE ",get_viewport().get_texture().get_size()," scale ",get_viewport().scaling_3d_scale," high ",gs.preset_index())
	await frames(26)
	phase="walk"
	await search_floor()
	phase="torch"
	await key("flashlight")
	await frames(28)
	await key("flashlight")
	await frames(28)
	phase="storm"
	game.dread.storm.strike(1.0)
	await frames(102)
	phase="journal"
	await key("journal")
	await frames(52)
	print("FIELD ",code," metres ",walked," doors ",door_count," evidence ",game.file.found.size()," J ",game.desk.visible)
	await close_panels()
	phase=""
	var f:=FileAccess.open(out.path_join("interactions.csv"),FileAccess.WRITE)
	f.store_string("\n".join(samples)+"\n")
	f.close()
	gs.quit_game()

var door_count:=0
var out:=""
var phase:=""
var last:=0
var samples:=PackedStringArray(["action,frame_ms,cpu_process_ms,gpu_ms,draw_calls,qa_grid_ms"])
func _process(_dt:float)->void:
	var now:=Time.get_ticks_usec()
	if phase!="" and last>0:
		samples.append("%s,%.3f,%.3f,%.3f,%d,%.3f" % [phase,(now-last)*.001,Performance.get_monitor(Performance.TIME_PROCESS)*1000,RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),qa_grid_us*.001])
	qa_grid_us=0
	last=now
