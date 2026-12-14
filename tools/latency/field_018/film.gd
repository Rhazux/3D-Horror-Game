extends Node
## Spoiler. Rehearsed case from the published archive. Mouse and action events,
## keyboard traversal of focusable buttons, no teleports or writes to game state.
## The stage manager knows where the set and the seven props are.
## It does not discover a solution and must never be scored as a blind run.
const CITATIONS={"who":["alibi0","alibi1","alibi_svedek"],"item":["record_0","record_2","record_1","predmet"]}
var rehearsal:=false
func linger(seconds:float):
	if rehearsal:return
	await get_tree().create_timer(seconds,true).timeout

func turn(yaw:float,pitch:float):
	var motion:=InputEventMouseMotion.new()
	motion.relative=Vector2(wrapf(actor.rotation.y-yaw,-PI,PI),actor.head.rotation.x-pitch)/(.0022*gs.mouse_sensitivity)
	get_tree().root.push_input(motion,true)
func plain_input(field:LineEdit,value:String):
	field.grab_focus()
	await frames(2)
	for c in value:
		for down in [true,false]:
			var e:=InputEventKey.new()
			e.keycode=c.unicode_at(0)
			e.unicode=c.unicode_at(0)
			e.pressed=down
			get_tree().root.push_input(e,true)
		await frames(2)
func cue(tag:String):
	print("TAKE ",tag," ",Engine.get_frames_drawn())

var game
var actor
var grid := AStarGrid2D.new()
const STEP := .20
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

func build_grid():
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

func trace(a:Vector3,b:Vector3):
	var q:=PhysicsRayQueryParameters3D.create(a,b,3,[actor.get_rid()])
	return space.intersect_ray(q).get("collider")

func belongs(n,target)->bool:
	return n and (n==target or target.is_ancestor_of(n))

func face(v:Vector3):
	var dir:Vector3=(v-actor.head.global_position).normalized()
	var target_y:=atan2(-dir.x,-dir.z)
	var target_x:=asin(clampf(dir.y,-1,1))
	var source_y:float=actor.rotation.y
	var source_x:float=actor.head.rotation.x
	var span:=wrapf(target_y-source_y,-PI,PI)
	var count:=maxi(8,int(absf(span)*7.))
	for k in count:
		var t:=smoothstep(0.,1.,float(k+1)/count)
		turn(source_y+span*t,lerpf(source_x,target_x,t))
		await frames(1)
	await frames(4)
	await linger(.33)


func release_stick():
	for action in ["move_left","move_right","move_forward","move_back"]:Input.action_release(action)

func stick(v:Vector3):
	var local=actor.global_basis.inverse()*v.normalized()
	release_stick()
	if absf(local.x)>.002:Input.action_press("move_right" if local.x>0 else "move_left",absf(local.x))
	if absf(local.z)>.002:Input.action_press("move_back" if local.z>0 else "move_forward",absf(local.z))

func walk_to(dest:Vector2i)->bool:
	if game.desk.visible or game._player_ui.visible:
		print("CLOSE PREVIOUS PANEL ",game.desk._tab)
		await close_panels()
	if not actor.controls_enabled:return false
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
	for position in path.size():
		var c:=path[position]
		var step:=point(c)
		for tick in 32:
			var diff:Vector3=step-actor.global_position
			diff.y=0
			var last:=position==path.size()-1
			if diff.length()<(.088 if last else .164):break
			var gaze=point(path[mini(position+4,path.size()-1)])-actor.global_position
			var heading:float=actor.rotation.y
			if Vector2(gaze.x,gaze.z).length()>.35:
				var yaw:float=atan2(-gaze.x,-gaze.z)
				heading+=clampf(wrapf(yaw-heading,-PI,PI)*.084,-.033,.033)
			turn(heading,lerpf(actor.head.rotation.x,-.094,.12))
			var node=trace(actor.head.global_position,actor.head.global_position+diff.normalized()*.96)
			while node and node!=game.level and not node.has_method("handle_pos"):node=node.get_parent()
			if node and node.has_method("handle_pos") and not node.is_open:
				release_stick()
				await face(node.handle_pos())
				if actor._focus!=node:
					last_reason="door focus "+str(node.name)+" saw "+str(actor._focus)
					return false
				await key("interact")
				await frames(124)
				if not node.is_open:return false
				grid.set_point_solid(c,false)
				build_grid()
				return await walk_to(dest)
			stick(diff)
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
				release_stick()
				return false
	release_stick()
	await frames(4)
	return true

func operate(n, aim:Vector3)->bool:
	var points:Array[Vector2i]=[]
	var cc:=cell(aim)
	var physical:bool=n.get("kind") in ["sample","print"] or (n.get("kind")=="trait" and n.data.get("method","")=="sample")
	for dz in range(-8,9):
		for dx in range(-8,9):
			var c:=cc+Vector2i(dx,dz)
			if not grid.is_in_boundsv(c) or grid.is_point_solid(c):continue
			var eye:=point(c)+Vector3.UP*1.6
			if eye.distance_to(aim)>2.02 or Vector2(dx,dz).length()*STEP<.52:continue
			if physical and Vector2(dx,dz).length()*STEP>1.10:continue
			if belongs(trace(eye,aim+(aim-eye).normalized()*.15),n):
				points.append(c)
			elif physical and n.global_position.y<.3 and belongs(trace(eye,n.global_position),n):
				points.append(c)
	points.sort_custom(func(a,b):return point(a).distance_squared_to(actor.position)<point(b).distance_squared_to(actor.position))
	for c in points:
		if not await walk_to(c):continue
		await face(aim)
		if actor._focus!=n and physical:await face(n.global_position)
		if actor._focus!=n:continue
		await key("interact")
		await frames(4)
		# animated actions (brush, swab, flash) finish in real time; wait for them
		for w in 600:
			if not is_instance_valid(n) or not n.get("_busy"):break
			await frames(1)
		await frames(95)
		cue(str(n.name) if is_instance_valid(n) else "key")
		if game.desk.visible:await linger(3.4)
		if physical and not game.file.has(n.evidence_id) and (game.desk.visible or game._player_ui.visible):
			print("FOLLOW UP ",n.name," ",game.desk._tab)
			await close_panels()
		if physical and not game.file.has(n.evidence_id) and actor._focus==n and game.file.held_tool in ["sample","print","tweezers","lift_tape"]:
			await key("interact")
			for i in 230:
				if not n._busy:break
				await frames(1)
			await frames(32)
			if not game.file.has(n.evidence_id):
				await close_panels()
				continue
		if physical and not game.file.has(n.evidence_id):
			await close_panels()
			continue
		return true
	print("MISS ",n.name," ",cell(actor.position)," target ",cell(aim)," stances ",points.size()," ",last_reason)
	return false

func visible_report(panel: Node, expected: Dictionary) -> bool:
	var text := PackedStringArray()
	for l: Label in panel.find_children("*","Label",true,false):
		text.append(l.text)
	var body := "\n".join(text)
	for token in ["Tvé přílohy", "Odpověď sedí", "Přiložené podklady", "Společná událost", "Otázka zůstala", "Posun sedí", "item.", "result.explain.", "report.who"]:
		if body.contains(token):
			print("UNTRANSLATED ",token)
			return false
	var progress := tr("result.progress").format({"found":expected.found, "total":expected.total, "cited":expected.support.size(), "answered":expected.answered, "questions":expected.of})
	if not body.contains(progress):return false
	for row in expected.dims:
		if not body.contains(tr("report."+str(row.key)).to_upper()):return false
	print("ENGLISH ",code," result counts ",progress)
	return true

func report_action(id:String) -> bool:
	for b in game.desk._crt_body.find_children("*","Button",true,false):
		if b.get_meta("report_action","")!=id:continue
		b.grab_focus()
		await frames(2)
		await key("ui_accept")
		await frames(5)
		return true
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
		if n.evidence_id not in CITATIONS.who and n.evidence_id not in CITATIONS.item:continue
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
			await close_panels()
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
	var session=load("res://scripts/cases/case_session.gd")
	rehearsal="--rehearse" in OS.get_cmdline_user_args()
	if code!="N215-AF7BQ-A":problem("unrehearsed");return
	if mode=="standard":
		cue("office")
		await linger(2.2)
		await frames(120)
		var room=get_tree().current_scene
		if room==null or not room.get("world"):problem("no office");return
		await key("ui_cancel")
		if not await button(room.page,tr("menu.archive")):problem("start archive");return
		await frames(15)
		var field:LineEdit=room.page._right.find_child("*",true,false) as LineEdit
		for edit:LineEdit in room.page._right.find_children("*","LineEdit",true,false):
			if edit.is_visible_in_tree():field=edit
		if not field:problem("entry");return
		await plain_input(field,code)
		await linger(.9)
		if not await button(room.page,tr("archive.button")):problem("archive lookup");return
		if not await button(room.page,tr("select.enter")):problem("dispatch");return
		print("OFFICE DISPATCH ",code)
	for i in 2000:
		await get_tree().process_frame
		game=get_tree().current_scene
		if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
	cue("brief")
	await linger(4.4)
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
	cue("map")
	await key("field_map")
	await frames(29)
	await linger(1.7)
	if not game.desk.visible or game.desk._tab!="help":problem("field map shortcut");return
	await key("field_map")
	await frames(32)
	if game.desk.visible or not actor.controls_enabled:problem("map return");return
	await search_floor()
	await close_panels()
	var f=game.file
	await key("journal")
	await frames(24)
	if not game.desk.visible:problem("portable field computer");return
	cue("journal")
	await linger(2.)
	if not await button(game.desk._tabbar,"Final Report"):problem("report tab");return
	await linger(1.)
	for k in ["who","item"]:
		if not await report_action("question/"+k):problem("question");return
		await linger(1.)
		if not await report_action("answer/"+str({"who":"person_10","item":"crank"}[k])):problem("answer");return
		await linger(1.)
	if not await report_action("page/1"):problem("evidence page");return
	for k:String in f.dims():
		if negative in ["empty","weak"]:break
		if not await report_action("question/"+k):problem("sources "+k);return
		var exhibits:Array=CITATIONS[k]
		cue("cite "+k)
		for id:String in exhibits:
			await linger(.65)
			if not await report_action("attach/"+id) or id not in f.cited_for(k):problem("attachment "+k+"/"+id);return
		print("SOURCES ",k," ",f.cited_for(k))
	if not await report_action("page/2"):problem("review page");return
	await linger(3.8)
	cue("exit")
	await close_panels()
	for n in game.level.get_children():
		if n.get_script()==load("res://scripts/cases/case_exit.gd"):exits=n;break
	if exits==null or not await operate(exits,exits.position):problem("exit");return
	await linger(2.2)
	if not await button(game._exit_dialog,"Submit final report…"):problem("submit confirmation");return
	await frames(40)
	await linger(1.5)
	if not await button(game._exit_dialog,tr("exit.yes")):problem("submission");return
	var result:Dictionary=game.report.get("submitted",{})
	if result.is_empty():problem("missing result");return
	if result.found!=f.display_evidence().size() or not visible_report(game._result,result):problem("English result or evidence count");return
	if negative!="":
		var who:Dictionary=result.dims.filter(func(row):return row.key=="who")[0]
		var expected_state={"empty":f.ST_EMPTY,"wrong":f.ST_WRONG,"weak":f.ST_WEAK}
		if who.state!=expected_state[negative]:problem("negative state "+who.state);return
	elif result.ok!=result.of:problem("unsupported submission "+str(result.dims.map(func(row):return [row.key,row.state]))+" acquired "+str(f.found));return
	var report={"code":code,"mode":mode,"metres":walked,"evidence":f.display_evidence().map(func(e):return e.title),"dimensions":result.dims,"score":[result.ok,result.of],"run_id":f.run_id}
	cue("result")
	await linger(5.)
	if not await button(game._result,tr("result.menu")):problem("office return");return
	for i in 1200:
		await get_tree().process_frame
		if get_tree().current_scene and get_tree().current_scene.get("world"):break
	await key("ui_cancel")
	if not await button(get_tree().current_scene.page,tr("menu.archive")):problem("archive");return
	cue("archive")
	await linger(3.)
	if session.archive()[0].run_id!=report.run_id or not await button(get_tree().current_scene.page,tr("archive.result")):problem("archived result");return
	await linger(4.)
	print("SOLVED ",JSON.stringify(report))
	gs.quit_game()
