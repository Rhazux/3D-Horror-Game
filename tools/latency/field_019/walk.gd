extends Node
# Technical traversal. Uses the solver on acquired records and authored world geometry.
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
var capture_visit := false
const PHOTOS := ["entry", "station_O", "service_audio"]

func take_frame(stem:String, quality:=.97) -> bool:
	if not active_scene():return false
	var image:=get_viewport().get_texture().get_image()
	if image==null or image.is_empty() or image.save_jpg(OS.get_environment("FIELD_TAKE").path_join(stem+".jpg"),quality)!=OK:
		problem("failed capture "+stem)
		return false
	return true

# Pickup.interact() queues the key for deletion. Only a value may cross the input await.
func capture_id(target) -> String:
	if not is_instance_valid(target) or target.is_queued_for_deletion():return ""
	var id=target.get("evidence_id")
	return id if id in PHOTOS else ""


## Optional visibility probe for matrix.gd. Signatures do not prove that the
## camera saw an unoccluded surface. Use the paired captures for pixel review.
var known_assets := {}
var tracked_assets := {}
var seen_assets := {}
func note_entry(on:Node):
	if not on is Node3D:return
	var p:String=on.scene_file_path
	if on is MeshInstance3D and on.mesh and on.mesh.resource_path.begins_with("res://assets/models/grip_"):p=on.mesh.resource_path
	if not (p.ends_with(".glb") or p.ends_with(".res")):return
	if not known_assets.has(p):
		known_assets[p]=true
		print("ADDED_ASSET ",p)
	if not seen_assets.has(p):tracked_assets[on.get_instance_id()]=p

func poll_assets():
	for k in tracked_assets.keys():
		var p:String=tracked_assets[k]
		if seen_assets.has(p) or not is_instance_id_valid(k):tracked_assets.erase(k);continue
		var m:=instance_from_id(k) as Node3D
		if m and m.is_inside_tree() and m.is_visible_in_tree():
			seen_assets[p]=true
			tracked_assets.erase(k)
			print("VISIBLE_TREE ",p)

func _ready():
	if "--assets" in OS.get_cmdline_user_args():
		get_tree().node_added.connect(note_entry)
		get_tree().process_frame.connect(poll_assets)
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
			for delay in 320:
				if not is_instance_valid(b) or not b.is_visible_in_tree():return false
				if not b.disabled:break
				await frames(1)
			if b.disabled:return false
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

var stopped:=false
func abort_route(reason:String)->bool:
	Input.action_release("move_forward")
	if not stopped:
		stopped=true
		print("ROUTE CANCELLED ",code," ",reason)
		get_tree().quit(7)
	return false

func active_scene()->bool:
	if stopped:return false
	if not is_instance_valid(game) or get_tree().current_scene!=game or not game.is_inside_tree() or game.is_queued_for_deletion():
		return abort_route("scene replaced")
	if not is_instance_valid(actor) or not actor.is_inside_tree() or actor!=game.player or not actor.get_rid().is_valid():
		return abort_route("invalid actor")
	if not is_instance_valid(game.level) or game.level.room_rects.is_empty() or not is_instance_valid(game.file):
		return abort_route("empty floor or case")
	return true

func build_grid():
	if not active_scene():return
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
	print("GRID ",grid.region," rooms ",game.level.room_rects.size()," actor ",actor.position)
	var omit:Array[RID]=[actor.get_rid()]
	for leaf in game.level.doors.values():
		if not is_instance_valid(leaf) or not is_instance_valid(leaf._body) or not leaf._body.get_rid().is_valid():
			abort_route("missing door body")
			return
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
	actor.rotation.y=atan2(-dir.x,-dir.z)
	actor.head.rotation.x=asin(clampf(dir.y,-1,1))
	await frames(3)

func walk_to(dest:Vector2i)->bool:
	if not active_scene():return false
	if not grid.is_in_boundsv(dest):return abort_route("target %s outside %s, point %s"%[dest,grid.region,point(dest)])
	if game.desk.visible or game._player_ui.visible:
		print("CLOSE PREVIOUS PANEL ",game.desk._tab)
		await close_panels()
	for settle in 280:
		if not active_scene():return false
		if actor.controls_enabled and not game.item_transition:break
		await frames(1)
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
	if not active_scene() or not grid.is_in_boundsv(dest):return abort_route("target changed before path")
	var path:=grid.get_id_path(start,dest)
	# Near a hinge the capsule can stand between grid cells. Try a short step
	# onto the adjacent reachable floor; the player still walks it with collision.
	if path.is_empty():
		for dz in range(-2,3):
			for dx in range(-2,3):
				var alt:=start+Vector2i(dx,dz)
				if not grid.is_in_boundsv(alt) or grid.is_point_solid(alt):continue
				if Vector2(point(alt).x-actor.position.x,point(alt).z-actor.position.z).length()>.47:continue
				if not active_scene() or not grid.is_in_boundsv(dest):return abort_route("target changed before alternate path")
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
		var step_budget:=ceili(Engine.physics_ticks_per_second*32.0/60.0)
		for tick in step_budget:
			var diff:Vector3=step-actor.global_position
			diff.y=0
			if diff.length()<.080 or (c==start and diff.length()<.158):break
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
				for idle in 480:
					if not active_scene() or not is_instance_valid(node):return abort_route("door expired")
					if node.is_open and (not node._tween or not node._tween.is_running()):break
					await frames(1)
				await get_tree().physics_frame
				await get_tree().physics_frame
				if not active_scene() or not is_instance_valid(node):return abort_route("door removed during opening")
				if not node.is_open:return false
				grid.set_point_solid(c,false)
				build_grid()
				return await walk_to(dest)
			Input.action_press("move_forward")
			await get_tree().physics_frame
			if not active_scene():return false
			walked+=actor.global_position.distance_to(old)
			old=actor.global_position
			if tick+1==step_budget:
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
	if not is_instance_valid(n) or n.is_queued_for_deletion():return false
	var subject:=capture_id(n) if capture_visit else ""
	var label:String=n.name
	var id=n.get("evidence_id")
	var taken=n.get("item_id")
	var points:Array[Vector2i]=[]
	var cc:=cell(aim)
	var physical:bool=(n.get("data") is Dictionary and n.data.get("apparatus","")=="lift") or n.get("kind") in ["sample","print"] or (n.get("kind")=="trait" and n.data.get("method","")=="sample")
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
		if not active_scene() or not is_instance_valid(n):return false
		if actor._focus!=n and physical:await face(n.global_position)
		if actor._focus!=n:continue
		if not subject.is_empty():
			await frames(9)
			if not take_frame(subject+"-site"):return false
		if not active_scene() or not is_instance_valid(n) or n.is_queued_for_deletion() or actor._focus!=n:return false
		await key("interact")
		if not subject.is_empty():
			await frames(26)
			if not take_frame(subject+"-action"):return false
		await frames(4)
		# animated actions (brush, swab, flash) finish in real time; wait for them
		for w in 600:
			if not is_instance_valid(n) or not n.get("_busy"):break
			await frames(1)
		for settle in 480:
			if not active_scene():return false
			if game.desk.visible or game._player_ui.visible:break
			if settle>12 and not game.item_transition and actor.controls_enabled:break
			await frames(1)
		await frames(15)
		if not active_scene():return false
		if taken!=null:
			var accepted:bool=gs.has_item(taken)
			print("PICKUP ",taken," received ",accepted," retired ",not is_instance_valid(n))
			return accepted
		if physical and not game.file.has(id) and (game.desk.visible or game._player_ui.visible):
			print("FOLLOW UP ",label," ",game.desk._tab)
			await close_panels()
		if physical and not game.file.has(id) and is_instance_valid(n) and actor._focus==n and game.file.held_tool in ["sample","print","tweezers","lift_tape"]:
			await key("interact")
			for i in 230:
				if not is_instance_valid(n) or not n._busy:break
				await frames(1)
			await frames(32)
			if not game.file.has(id):
				await close_panels()
				continue
		if physical and not game.file.has(id):
			await close_panels()
			continue
		return true
	print("MISS ",label," ",cell(actor.position)," target ",cell(aim)," stances ",points.size()," ",last_reason)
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
		var heading:String = str(row.name) if row.key=="record" else tr("report."+str(row.key))
		if not body.contains(heading.to_upper()):return false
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
		if game._player_ui.visible:
			var deck=game._player_ui
			if is_instance_valid(deck.get("conversation")):await button(deck,"Close  [X]")
			else:await button(deck,tr("deck.close"))
		elif game.desk.visible:await key("ui_cancel")
		else:break
		await frames(14)

var resume_first:=false
var resume_second:=false
var with_aid:=false
var restoring:Dictionary={}
var initial_credits:=-1
const FIXTURE_NOTE:="j e m q 123  marker\nCheck the time on the other record."

# Archive dispatch starts from a known code. Never create or alter the wallet.
func dispatch_aid(page)->bool:
	var career=load("res://scripts/cases/career.gd")
	initial_credits=career.credits(career.load_profile())
	if initial_credits<career.AID_PRICES.reference:return false
	for b:Button in page.find_children("*","Button",true,false):
		if b.is_visible_in_tree() and b.get_meta("service_id","")=="reference":
			b.grab_focus()
			await frames(2)
			if not b.has_focus():return false
			await key("ui_accept")
			await frames(6)
			return page.selected_aid=="reference"
	return false

func dialog_press(popup:AcceptDialog,control:Button)->void:
	control.grab_focus()
	await frames(3)
	for down in [true,false]:
		if not is_instance_valid(popup) or not popup.visible:break
		var ev:=InputEventAction.new()
		ev.action="ui_accept"
		ev.pressed=down
		popup.push_input(ev,true)
	await frames(12)

func paid_question()->bool:
	var desk=game.desk
	var f=game.file
	if f.inquiry.get("aid","")!="reference":return false
	var career=load("res://scripts/cases/career.gd")
	var before:Dictionary=career.load_profile()
	var state:=str(career.aid_state(before,f.run_id).get("status",""))
	if state!=("used" if resume_second else "reserved"):return false
	if not await button(desk._tabbar,"Case"):return false
	if not await button(desk,"Field assistance"):return false
	var popup:AcceptDialog
	for child in desk.get_children():
		if child is AcceptDialog and child.visible:popup=child
	if popup and not resume_second:
		for option in popup.find_children("*","Button",true,false):
			if option.text.begins_with("Use for "):
				await dialog_press(popup,option)
				break
		popup=null
		for child in desk.get_children():
			if child is AcceptDialog and child.visible:popup=child
	if not popup or not f.inquiry.has("effect") or popup.dialog_text!=f.inquiry.effect.body:return false
	await dialog_press(popup,popup.get_ok_button())
	if is_instance_valid(popup) and popup.visible:return false
	var after:Dictionary=career.load_profile()
	var fee:int=career.AID_PRICES.reference
	if career.aid_state(after,f.run_id).get("status","")!="used":return false
	if int(after.coins)!=int(before.coins)-(0 if resume_second else fee):return false
	if not after.ledger.has("aid:"+f.run_id):return false
	if not resume_second and career.credits(after)!=initial_credits-fee:return false
	print("AID RECEIPT ",f.run_id," before ",before.coins," after ",after.coins," restored ",resume_second)
	return true

func checkpoint()->bool:
	var f=game.file
	var d=game.desk
	var selected:=""
	for id in f.found:
		if f.inquiry.get("backs",{}).has(id):
			selected=id
			break
	if selected=="":print("CHECKPOINT step 404 failed");return false
	await key("journal")
	await frames(26)
	if not d.visible or not await button_prefix(d._tabbar,tr("journal.tab.dukazy")):print("CHECKPOINT step 407 failed");return false
	if not await record_key("record_id",selected):print("CHECKPOINT step 408 failed");return false
	if not d._flip and not await record_key("flip_record",selected):print("CHECKPOINT step 409 failed");return false
	if not await button(d._tabbar,"Add note"):print("CHECKPOINT step 410 failed");return false
	var editor:=get_tree().root.gui_get_focus_owner() as TextEdit
	if not editor or editor.name!="EvidenceNote" or not editor.text.is_empty():print("CHECKPOINT step 412 failed");return false
	# Type real shortcut keys while the editor has focus. No direct file writes.
	for character in FIXTURE_NOTE:
		for down in [true,false]:
			var ev:=InputEventKey.new()
			ev.keycode=KEY_ENTER if character=="\n" else character.to_upper().unicode_at(0)
			ev.physical_keycode=ev.keycode
			ev.unicode=character.unicode_at(0) if down else 0
			ev.pressed=down
			get_tree().root.push_input(ev,true)
		await frames(1)
	if d._tab!="notes" or not editor.has_focus() or editor.text!=FIXTURE_NOTE or f.notes.get(selected,"")!=FIXTURE_NOTE:
		print("SHORTCUT INTERFERENCE ",d._tab," focus ",get_tree().root.gui_get_focus_owner())
		return false
	if not await button(d,"Pin"):print("CHECKPOINT step 426 failed");return false
	if not f.inquiry.journal_notes[selected].pinned:print("CHECKPOINT step 427 failed");return false
	await key("field_map")
	await frames(6)
	if d._tab!="help":print("CHECKPOINT step 430 failed");return false
	await key("field_map")
	await frames(9)
	if d._tab!="notes":print("CHECKPOINT step 433 failed");return false
	if not await button(d,"Open reverse") or d._sel!=selected or not d._flip:print("CHECKPOINT step 434 failed");return false
	if with_aid and not await paid_question():print("CHECKPOINT step 435 failed");return false
	await close_panels()
	print("NOTE CHECKPOINT ",code," ",selected," on reverse, pinned, ",f.found.size()," records")
	return true

func restart_check()->bool:
	var f=game.file
	if f.c.code!=code or f.run_id!=restoring.run_id or f.found!=restoring.found or JSON.stringify(f.draft)!=JSON.stringify(restoring.draft):return false
	var id:=""
	for source in f.notes:
		if f.notes[source]==FIXTURE_NOTE:id=source
	if id=="" or not f.inquiry.get("backs",{}).has(id) or not f.inquiry.get("journal_notes",{}).get(id,{}).get("pinned",false):return false
	if f.notes!=restoring.notes or f.inquiry.get("backs",{})!=restoring.inquiry.get("backs",{}):return false
	await key("journal")
	await frames(24)
	var d=game.desk
	if not d.visible or not await button(d._tabbar,"Notes"):return false
	if not await record_key("note_id",id):return false
	var editor:=d.find_child("EvidenceNote",true,false) as TextEdit
	if not editor or editor.text!=FIXTURE_NOTE:return false
	if not await button(d,"Open reverse") or d._sel!=id or not d._flip:return false
	if with_aid and not await paid_question():return false
	print("RESUMED ",code," ",f.run_id," ",f.found.size()," pinned note on reverse ",id)
	await close_panels()
	return true

func leave_open(session)->bool:
	var f=game.file
	for n in game.level.get_children():
		if n.get_script()==load("res://scripts/cases/case_exit.gd"):
			exits=n
			break
	if exits==null or not await operate(exits,exits.position):return false
	if not await button(game._exit_dialog,"Save & return to office"):return false
	for i in 1500:
		await frames(1)
		if get_tree().current_scene and get_tree().current_scene.get("world"):break
	if not get_tree().current_scene or not get_tree().current_scene.get("world"):return false
	var rows:Array=session.archive()
	if rows.is_empty() or rows[0].get("save",{}).is_empty():return false
	var saved:Dictionary=rows[0].save
	if saved.found!=f.found or saved.run_id!=f.run_id or saved.notes!=f.notes or saved.inquiry.get("backs",{})!=f.inquiry.get("backs",{}):return false
	print("SHELVED ",code," ",f.run_id," ",f.found.size()," ",f.notes.size()," note")
	return true

func search_floor():
	var todo:Array=[]
	for n in game.level.pickup_nodes.values():
		if is_instance_valid(n):todo.append([n,n.position+Vector3.UP*.05,"key"])
	for n in game.level.evidence_nodes.values():
		if is_instance_valid(n) and n.kind not in ["terminal","phone","intro"]:todo.append([n,n.position+Vector3.UP*(.50 if n.kind=="seat" else .035),n.evidence_id])
	if capture_visit:
		todo=todo.filter(func(pair):return pair[2] in ["entry","control","route_book","station_O","service_audio","key"])
	print("FLOOR ",todo.size()," objects, ",game.file.found.size()," on file")
	var progress:=true
	while progress and not todo.is_empty():
		progress=false
		todo.sort_custom(func(a,b):return a[1].distance_squared_to(actor.position)<b[1].distance_squared_to(actor.position))
		for pair in todo.duplicate():
			var n=pair[0]
			if not is_instance_valid(n) or game.file.has(pair[2]):
				todo.erase(pair)
				continue
			if pair[2] in ["station_X","station_O"]:
				if game.file.field_pending()!="":continue
				var instrument:String={"light":"torch","frame":"camera","lift":"tweezers"}.get(n.data.get("apparatus","light"),"torch")
				await key("tool_"+instrument)
				await frames(32)
				if not actor.flashlight_on and instrument=="torch":await key("flashlight")
				print("FINAL ACTION ",instrument," held ",game.file.held_tool," camera ",game.field_camera)
			if not active_scene():return
			print("TARGET ",pair[2]," ",pair[1]," cell ",cell(pair[1]))
			if not await operate(n,pair[1]):continue
			if not active_scene():return
			if capture_visit and pair[2] in PHOTOS:
				await frames(32)
				if not take_frame(pair[2],.96):return
				if pair[2]=="service_audio":
					var panel=game._player_ui.get("conversation")
					if not is_instance_valid(panel):problem("service deck");return
					panel.seek(8650,true)
					await frames(9)
					if not take_frame("call"):return
					await frames(18)
					if not await button(panel,"Transcript"):problem("no transcript");return
					for line in panel.track.cues.size():
						panel.shown[line].pressed.emit()
						await frames(2)
						if not panel.cite.disabled:panel.cite.pressed.emit()
					print("EXCERPTS ",panel.ledger.cites.size())
			if pair[2] in ["entry","control","route_book","issue","transfer","index_card"]:
				for wait_frame in 360:
					if not active_scene():return
					if game.desk.visible and game.desk.find_children("*","Button",true,false).any(func(x):return x.is_visible_in_tree() and x.get_meta("flip_record","")==pair[2]):break
					await frames(1)
				for b in game.desk.find_children("*","Button",true,false):
					if b.is_visible_in_tree() and b.get_meta("flip_record","")==pair[2]:
						b.grab_focus()
						await frames(3)
						await key("ui_accept")
						await frames(12)
						break
				print("REVERSE ",pair[2]," ",game.file.inquiry.get("backs",{}))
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
			if resume_first and (not with_aid or (game.file.has("entry") and game.file.has("control"))) and game.file.display_evidence().size()>=3 and not game.file.inquiry.get("backs",{}).is_empty():return
	if capture_visit and not todo.is_empty():
		problem("incomplete visit")
		return
	if not todo.is_empty():print("REMAIN ",todo.map(func(pair):return pair[2]))

func problem(reason:String):
	if game and game.get("level"):
		for dn in game.level.doors:
			var d=game.level.doors[dn]
			print("DOOR ",dn," open ",d.is_open," locked ",d.locked," key ",d.key_item," has ",gs.has_item(d.key_item) if d.key_item!="" else "-"," at ",d.global_position)
		print("ITEMS ",gs.inventory," ACTOR ",actor.global_position if actor else "-")
	print("CASE FAIL ",code," ",mode," ",reason," distance ",walked)
	get_tree().quit(1)

func _retired_pickups()->void:
	for tick in 130:await frames(1)
	for batch in 12:
		var list:=[]
		var tags:=[]
		for i in 128:
			var node=load("res://scripts/interact/pickup.gd").new()
			tags.append(capture_id(node))
			list.append(node)
			node.queue_free()
		await frames(4)
		for index in list.size():
			if is_instance_valid(list[index]) or tags[index]!="" or capture_id(list[index])!="":
				print("FAIL pickup lifetime")
				get_tree().root.get_node("GameState").quit_game(1)
				return
	print("PICKUP LIFETIME 1536 OK")
	get_tree().root.get_node("GameState").quit_game()

func run():
	await frames(3)
	var isolated:=false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--data-dir="):isolated=true
		if a.begins_with("--solve="):code=a.trim_prefix("--solve=")
		if a=="--night":mode="night"
		if a.begins_with("--negative="):negative=a.trim_prefix("--negative=")
	resume_first="--resume-first" in OS.get_cmdline_user_args()
	resume_second="--resume-second" in OS.get_cmdline_user_args()
	with_aid="--with-aid" in OS.get_cmdline_user_args()
	if resume_first and resume_second:problem("conflicting restart phases");return
	if mode=="night" and (resume_first or resume_second or with_aid):problem("restart needs normal archive entry");return
	if not isolated or load("res://scripts/autoload/data_dir.gd").is_default():
		get_tree().quit(4)
		return
	if "--pickup-lifetime" in OS.get_cmdline_user_args():
		await _retired_pickups()
		return
	if code=="":problem("profile or code");return
	capture_visit="--capture-record" in OS.get_cmdline_user_args()
	if capture_visit and (DisplayServer.get_name()=="headless" or not OS.get_environment("FIELD_TAKE").is_absolute_path()):
		problem("record capture needs a window and FIELD_TAKE");return
	gs=get_tree().root.get_node("GameState")
	var session=load("res://scripts/cases/case_session.gd")
	var gen=load("res://scripts/cases/nc_generator.gd")
	if mode=="night":
		# Old night fixtures require a specific mode. Archive replays use standard dispatch.
		var selected:Dictionary=gen.from_code(code)
		if selected.has("error") or selected.is_empty():problem("invalid fixture");return
		selected.field_mode=mode
		session.pending_case=selected
		get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	else:
		await frames(120)
		var room=get_tree().current_scene
		if room==null or not room.get("world"):problem("no office");return
		await key("ui_cancel")
		if not await button(room.page,tr("menu.archive")):problem("start archive");return
		await frames(15)
		if resume_second:
			var rows:Array=session.archive()
			if rows.is_empty() or rows[0].get("save",{}).is_empty():problem("resume snapshot");return
			restoring=rows[0].save
			if not await button(room.page,tr("archive.resume")):problem("missing resume");return
		else:
			var field:LineEdit=room.page._right.find_child("*",true,false) as LineEdit
			for edit:LineEdit in room.page._right.find_children("*","LineEdit",true,false):
				if edit.is_visible_in_tree():field=edit
			if not field:problem("entry");return
			field.grab_focus()
			field.insert_text_at_caret(code)
			if not await button(room.page,tr("archive.button")):problem("archive lookup");return
			if with_aid and not await dispatch_aid(room.page):problem("aid selection");return
			if not await button(room.page,tr("select.enter")):problem("dispatch");return
			print("OFFICE DISPATCH ",code," physics ",Engine.physics_ticks_per_second)
	for i in 2000:
		await get_tree().process_frame
		game=get_tree().current_scene
		if game and game.get("_ready_done") and (resume_second or (game._intro.visible and not game._intro._locked)):break
	if not resume_second and not await button(game._intro,tr("brief.take")):problem("intro");return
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
	if "--door-test" in OS.get_cmdline_user_args():
		await check_doors(session)
		return
	await key("field_map")
	await frames(29)
	if not game.desk.visible or game.desk._tab!="help":problem("field map shortcut");return
	await key("field_map")
	await frames(32)
	if game.desk.visible or not actor.controls_enabled:problem("map return");return
	if resume_second and not await restart_check():problem("restored archive, note or service");return
	if capture_visit and not take_frame("arrival"):return
	await search_floor()
	if not active_scene():return
	if capture_visit:
		for id in ["entry","control","route_book","service_audio","station_O"]:
			if not game.file.has(id):problem("missing "+id);return
		if not game.file.field_pending().is_empty():problem("incomplete observation");return
		print("VISIT COMPLETE ",game.file.found)
		gs.quit_game()
		return
	await close_panels()
	if not resume_second:
		if not await checkpoint():problem("pinned record or consultation");return
		if resume_first:
			if not await leave_open(session):problem("save request or archive snapshot");return
			gs.quit_game()
			return
	var f=game.file
	await key("journal")
	await frames(24)
	if not game.desk.visible:problem("portable field computer");return
	var navigation: Control = game.desk._crt_tabs if game.desk.mode == "terminal" else game.desk._tabbar
	if game.desk.mode != "terminal":
		if not await button(navigation,"Field tools"):problem("field tools");return
		navigation = game.desk._left
	if not await button(navigation,tr("report.lab")):problem("portable Laboratory");return
	for e in f.display_evidence():
		if e.kind not in ["sample","print"]:continue
		if game.desk._trace!=e.id and not await button(game.desk,str(e.code)+"   /   "+("Print" if f.trace_kind(e.id)=="otisk" else "Blood")):problem("trace selection");return
		if not f.processed.has(e.id) and not await button(game.desk,tr("journal.process")):problem("trace processing");return
		var cards:Dictionary=f.references(f.trace_kind(e.id))
		var remaining:int=cards.size()-f.comparison_rows(e.id,cards).size()
		for comparison in remaining:
			var count:int=f.lab_results.size()
			if not await button(game.desk,tr("journal.compare")) or f.lab_results.size()!=count+1:problem("compare "+e.id);return
			print("LAB ",code," ",e.id," ",f.lab_results.back().result)
	# Technical replay. Navigate the visible list and both faces with UI controls only.
	if game.desk.mode=="terminal":
		if not await button_prefix(game.desk._crt_tabs,"‹  Back to journal"):problem("return from lab");return
	if not await button_prefix(game.desk._tabbar,tr("journal.tab.dukazy")):problem("evidence tab "+game.desk.mode+" "+str(game.desk._tabbar.get_children().map(func(b):return b.text)));return
	for e in f.display_evidence():
		if not await record_key("record_id",e.id) or game.desk._sel!=e.id or e.id in f.unread:problem("open "+e.id);return
		if not game.desk._flip and not str(e.get("back","")).strip_edges().is_empty():
			if not await record_key("flip_record",e.id) or not game.desk._flip:problem("turn "+e.id);return
			print("REVERSE ",code," ",e.title)
		if str(e.get("trait",""))=="" or f.recognised(e.id):continue
		if not await button(game.desk,"Compare with the Field Guide reference"):problem("recognise "+e.id);return
		if not f.recognised(e.id):problem("not recognised "+e.id);return
		if not e.get("ambient",false) and not await button(game.desk,"Use in profile filter"):problem("filter "+e.id);return
	if int(f.c.get("gen_version",0)) in [6,7] and f.field_pending()!="":problem("unresolved record "+f.field_pending());return
	print("FILTER ",code," ",f.filter_codes()," matching ",f.c.persons.filter(func(p):return f.matches_filter(p.id)).map(func(p):return p.name))
	if not await button(game.desk._tabbar,"Field tools"):problem("field tools again");return
	if not await button(game.desk._left,tr("report.lab")):problem("portable Laboratory again");return
	var known:Array=f.known_for_solver()
	var options:Array=f.gen().solve(f.c,known)
	if options.is_empty():problem("inconsistent evidence");return
	var answers:Dictionary={}
	for k:String in f.dims():
		if k=="sync":continue
		var ix:int=["who","item","place","window"].find(k)
		if ix<0:problem("unknown question");return
		for h:Array in options:
			if answers.has(k) and answers[k]!=h[ix]:problem("ambiguous "+k);return
			answers[k]=h[ix]
	if not await button(game.desk,tr("report.report")):problem("report tab");return
	for i in f.dims().size():
		var k:String=f.dims()[i]
		if not await report_action("question/"+k):problem("question "+k);return
		var choices=game.desk._crt_body.find_children("*","Button",true,false).filter(func(b):return b.has_meta("answer"))
		var idx:=-1
		if k=="sync":
			var cam=null
			var rec=null
			var unique:=false
			for e in known:
				for fact in e.facts:
					if fact.t=="cam":cam=fact.flicker
					if fact.t=="sync":rec=fact.flicker
					if fact.t=="flicker_unique":unique=true
			if cam==null or rec==null or not unique:problem("clock evidence");return
			var off:int=int(cam)-int(rec)
			for j in choices.size():
				var label:String=choices[j].text.to_lower()
				if label.contains("%d min %02d s" % [absi(off)/60,absi(off)%60]) and label.contains("ahead" if off>0 else "behind"):idx=j
		else:
			for j in choices.size():
				if str(choices[j].get_meta("answer"))==str(answers[k]):idx=j
		if negative=="empty":continue
		if idx<0:problem("missing answer "+k);return
		if negative=="wrong" and k=="who":idx=(idx+1)%choices.size()
		var expected:=str(choices[idx].get_meta("answer"))
		if not await report_action("answer/"+expected):problem("answer "+k);return
		if str(f.draft.get(k,""))!=expected:problem("selection "+k);return
	if "--layout" in OS.get_cmdline_user_args() and not await geometry_check(false):problem("large text or CRT geometry");return
	if not await report_action("page/1"):problem("evidence page");return
	for k:String in f.dims():
		if negative in ["empty","weak"]:break
		if not await report_action("question/"+k):problem("sources "+k);return
		var exhibits:Array=["zaznam_mista","zaznam_recepce","vypadky"] if k=="sync" else f.sufficient_exhibits(known,f._tix(k),answers[k])
		for id:String in exhibits:
			if f.ev(id).kind=="intro":continue
			if not await report_action("attach/"+id) or id not in f.cited_for(k):problem("attachment "+k+"/"+id);return
		print("SOURCES ",k," ",f.cited_for(k))
	if not await report_action("page/2"):problem("review page");return
	await close_panels()
	for n in game.level.get_children():
		if n.get_script()==load("res://scripts/cases/case_exit.gd"):exits=n;break
	if exits==null or not await operate(exits,exits.position):problem("exit");return
	if not await button(game._exit_dialog,"Submit final report…"):problem("submit confirmation");return
	await frames(40)
	if not await button(game._exit_dialog,tr("exit.yes")):problem("submission");return
	for wait_frame in 420:
		if not active_scene():return
		if not game.report.get("submitted",{}).is_empty() and game._result.visible:break
		await frames(1)
	var result:Dictionary=game.report.get("submitted",{})
	if result.is_empty():problem("missing result");return
	if result.found!=f.display_evidence().size() or not visible_report(game._result,result):problem("English result or evidence count");return
	if negative!="":
		var who:Dictionary=result.dims.filter(func(row):return row.key=="who")[0]
		var expected_state={"empty":f.ST_EMPTY,"wrong":f.ST_WRONG,"weak":f.ST_WEAK}
		if who.state!=expected_state[negative]:problem("negative state "+who.state);return
	elif result.ok!=result.of:problem("unsupported submission "+str(result.dims.map(func(row):return [row.key,row.state]))+" acquired "+str(f.found));return
	var report={"code":code,"mode":mode,"metres":walked,"evidence":f.display_evidence().map(func(e):return e.title),"dimensions":result.dims,"score":[result.ok,result.of],"run_id":f.run_id}
	if not await button(game._result,tr("result.menu")):problem("office return");return
	for i in 1200:
		await get_tree().process_frame
		if get_tree().current_scene and get_tree().current_scene.get("world"):break
	await key("ui_cancel")
	if not await button(get_tree().current_scene.page,tr("menu.archive")):problem("archive");return
	if "--layout" in OS.get_cmdline_user_args() and not await geometry_check(true):problem("archive geometry");return
	if session.archive()[0].run_id!=report.run_id or not await button(get_tree().current_scene.page,tr("archive.result")):problem("archived result");return
	var snapshot:Dictionary=session.archive()[0].get("locations",{})
	var matched:=0
	for e in f.c.evidence:
		for k in ["field_location","field_sector","field_model"]:
			if e.has(k):
				if snapshot.get(e.id,{}).get(k)!=e[k]:problem("location changed in archive");return
				matched+=1
	print("ARCHIVED FIELD KEYS ",matched)
	if int(session.archive()[0].found)!=int(result.found) or not visible_report(get_tree().current_scene.page,result):problem("archive language or count");return
	print("SOLVED " if negative=="" else "NEGATIVE "+negative+" ",JSON.stringify(report))
	gs.quit_game()

func record_key(meta_key:String,id:String) -> bool:
	for b:Button in game.desk.find_children("*","Button",true,false):
		if not b.is_visible_in_tree() or b.disabled or b.get_meta(meta_key,"")!=id:continue
		b.grab_focus()
		await frames(2)
		if not b.has_focus():return false
		await key("ui_accept")
		await frames(4)
		return true
	return false




func door_landing(leaf:Node3D,landing:Vector3)->bool:
	var side:=signf(leaf.to_local(landing).z)
	for depth in [1.32,1.10,1.53,.92]:
		for offset in [0,.23,-.23,.41,-.41]:
			var pos:=leaf.to_global(Vector3(.55+float(offset),0,side*float(depth)))
			if await walk_to(cell(pos)) and signf(leaf.to_local(actor.position).z)==side:return true
	return false

func check_doors(session):
	var leaves:Dictionary=game.level.doors if game.file.c.pavilion=="prijem" else game.level.public_hall.wing.passage_doors
	var pairs:=0
	for id:String in leaves:
		var leaf:Node3D=leaves[id]
		if leaf.locked:
			if id!="stairs":problem("unexpected locked door "+id);return
			continue
		var left:Vector3=leaf.to_global(Vector3(.55,0,1.28))
		var right:Vector3=leaf.to_global(Vector3(.55,0,-1.28))
		if left.distance_to(actor.position)>right.distance_to(actor.position):
			var swap:=left
			left=right
			right=swap
		if not await door_landing(leaf,left):problem("approach "+id);return
		if leaf.is_open:
			if not await operate(leaf,leaf.handle_pos()):problem("initial close "+id);return
			build_grid()
		if not await operate(leaf,leaf.handle_pos()) or not leaf.is_open:problem("first open "+id);return
		build_grid()
		if not await door_landing(leaf,right):problem("cross "+id);return
		if not await operate(leaf,leaf.handle_pos()) or leaf.is_open:problem("far close "+id);return
		build_grid()
		if not await operate(leaf,leaf.handle_pos()) or not leaf.is_open:problem("far open "+id);return
		build_grid()
		if not await door_landing(leaf,left):problem("return "+id);return
		if pairs%2==0:
			if not await operate(leaf,leaf.handle_pos()) or leaf.is_open:problem("near close "+id);return
			build_grid()
		pairs+=1
		print("DOOR BOTH SIDES ",id)
	var states:Dictionary={}
	for id:String in leaves:states[id]=[leaves[id].is_open,leaves[id].swing]
	await frames(1320)
	var disk=load("res://scripts/cases/case_file.gd")
	var save:Dictionary=disk.load_save()
	if save.is_empty():problem("autosave");return
	session.pending_save=save
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	for i in 2000:
		await get_tree().process_frame
		game=get_tree().current_scene
		if game and game.get("_ready_done"):break
	for id:String in states:
		var restored=game.level.doors[id]
		if restored.is_open!=states[id][0] or (restored.is_open and not is_equal_approx(restored.swing,states[id][1])):problem("resume "+id);return
	print("DOORS AND SAVE PASS ",code," ",states)
	gs.quit_game()

func geometry_check(office:bool)->bool:
	var gs_state=get_tree().root.get_node("GameState")
	gs_state.text_large=true
	for resolution in [Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]:
		get_tree().root.size=resolution
		await frames(9)
		if office:
			var page=get_tree().current_scene.page
			page.show_archive()
			await frames(8)
			var sc:ScrollContainer=page._left.get_parent()
			if sc.get_global_rect().end.x>page._right.get_global_rect().position.x:return false
			if page._left.size.x>sc.size.x+1:return false
			print("LAYOUT ARCHIVE ",resolution," entries ",load("res://scripts/cases/case_session.gd").archive().size()," column ",page._left.size," scroll ",sc.size)
		else:
			# Leave the CRT via its explicit return button before
			# selecting People, just like a player returning from the report.
			if game.desk.mode=="terminal" and not await button_prefix(game.desk._crt_tabs,"‹  Back to journal"):return false
			if not await button_prefix(game.desk._tabbar,tr("journal.tab.podezreli")):return false
			await frames(5)
			var longest:Dictionary=game.file.c.persons[0]
			for person:Dictionary in game.file.c.persons:
				if str(person.name).length()>str(longest.name).length():longest=person
			# V3 builds a fresh filtered list. _people_controls belongs to legacy pages.
			var row:Button
			var visible_people:=0
			for b:Button in game.desk._left.find_children("*","Button",true,false):
				if not b.is_visible_in_tree():continue
				for person:Dictionary in game.file.c.persons:
					if b.text.contains(person.name):
						visible_people+=1
						if person.id==longest.id:row=b
						break
			if visible_people!=game.file.c.persons.size():
				print("VISIBLE PEOPLE ",visible_people)
				return false
			if row==null or not row.is_visible_in_tree():return false
			row.grab_focus()
			await key("ui_accept")
			await frames(4)
			if game.desk._person!=longest.id:return false
			if not await button(game.desk._tabbar,"Final Report"):return false
			await frames(8)
			var container:ScrollContainer=game.desk._crt_body.get_parent()
			var fields=game.desk._crt_body.find_children("*","Button",true,false).filter(func(b):return b.has_meta("report_action"))
			if fields.is_empty():return false
			for menu:Button in fields:
				var r:=menu.get_global_rect()
				var viewport:=container.get_global_rect()
				if r.position.x<viewport.position.x-1 or r.end.x>viewport.end.x+1:return false
			print("LAYOUT CRT AND PEOPLE ",resolution," people ",game.file.c.persons.size()," longest ",longest.name," choices ",fields.size())
	return true
