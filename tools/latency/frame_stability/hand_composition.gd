extends Node
# Windows white-box capture. Spawn placement is automated, interactions are real.
var game
var actor
var folder:=""
var task:=""
var errors:=0
var frames:=0
var log_file:FileAccess
var capture_motion:=false
func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	capture_motion="--motion" in OS.get_cmdline_user_args()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):folder=a.substr(6)
		if a.begins_with("--task="):task=a.substr(7)
	run.call_deferred()
func ticks(n):
	for i in n:await get_tree().process_frame
func check(ok,what):
	if not ok:print("FAIL ",what);errors+=1
func send():
	for down in [true,false]:
		var ev:=InputEventAction.new()
		ev.action="interact"
		ev.pressed=down
		get_tree().root.push_input(ev,true)
func number(k):
	for down in [true,false]:
		var e:=InputEventKey.new()
		e.pressed=down
		e.physical_keycode=k
		e.keycode=k
		get_tree().root.push_input(e,true)
func sample(section:String,kind:String):
	await get_tree().process_frame
	if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
	var pose=game.held_model
	var is_view:bool=game.desk.visible
	var active:=0
	for child in actor.cam.get_children():
		if child.name.begins_with("FieldGrip") and child.art.is_visible_in_tree():active+=1
	if not is_view:
		check(active==1 and pose.tool==kind and pose.art.visible,"hands "+section+" "+str(frames))
	else:check(active==0,"occluded by desk")
	var point:Vector2=pose.art.position
	log_file.store_line("%d,%s,%s,%d,%d,%.2f,%.2f,%.4f,%.4f,%.3f"%[frames,section,kind,active,int(is_view),point.x,point.y,pose.art.rotation,pose.art.scale.x,pose.exposure])
	if DisplayServer.get_name()!="headless":
		var image:=get_viewport().get_texture().get_image()
		if image.save_jpg(folder.path_join("frame%04d.jpg"%frames),.94)!=OK:errors+=1
		if section=="still":image.save_jpg(folder.path_join(kind+".jpg"),.98)
	frames+=1
func run():
	await ticks(4)
	var gs=get_node("/root/GameState")
	gs.calibrated=true
	await ticks(5)
	# Modern Beginner cases teach simpler comparisons. An original six-person
	# blood case exercises the same one-press collection on an existing save.
	var gen=load("res://scripts/cases/nc_gen_v1.gd") if task=="sample" else load("res://scripts/cases/nc_gen_v3.gd")
	var c:Dictionary=load("res://scripts/cases/nc_generator.gd").from_code("N413-AED43-A")
	if task in ["sample","print"]:
		for seed_v in range(5600,5680):
			c=gen.generate_new(0,0,seed_v)
			if c.evidence.any(func(e):return e.kind==task):break
	print("CASE ",task," ",c.code)
	load("res://scripts/cases/case_session.gd").pending_case=c
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	for i in 1500:
		await get_tree().process_frame
		game=get_tree().current_scene
		if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
		if i%240==239:print("WAIT ",i," ",game)
	if not game or not game.get("_ready_done"):print("FAIL ready");gs.quit_game();return
	game._intro._take()
	game.dread._next_event=999.
	actor=game.player
	actor.look_enabled=false # only the recorded rotations, no desktop mouse events
	await ticks(20)
	log_file=FileAccess.open(folder.path_join("motion.csv"),FileAccess.WRITE)
	log_file.store_line("frame,section,tool,visible,journal,x,y,rotation,scale,exposure")
	game._equip("torch")
	if task in ["lift_tape","tweezers","sample","print"]:
		var n=null
		for obj in game.level.evidence_nodes.values():
			if obj.kind==task or (obj.kind=="trait" and obj.data.get("trait","")=={"lift_tape":"C","tweezers":"B"}.get(task,"*")):
				n=obj;break
		if not n:print("FAIL no trace");gs.quit_game(1);return
		var aim:Vector3=n.global_position+Vector3.UP*.028
		for i in 36:
			var a:=float(i%12)*TAU/12.
			if task=="print":a+=PI
			var pos:=aim+Vector3(sin(a),0,cos(a))*(.76+.22*floorf(i/12.))
			actor.position=Vector3(pos.x,.01,pos.z)
			actor.velocity=Vector3.ZERO
			actor.reset_physics_interpolation()
			await ticks(4)
			var dir:Vector3=(aim-actor.head.global_position).normalized()
			actor.rotation.y=atan2(-dir.x,-dir.z)
			actor.head.rotation.x=asin(dir.y)
			await ticks(6)
			if actor._focus==n:
				print("AIM ",i," ",actor.position," target ",aim)
				break
		if actor._focus!=n:print("FAIL aim");gs.quit_game(1);return
		print("TARGET_EVIDENCE ",JSON.stringify({"id":n.evidence_id,"room":n.data.get("room",""),"title":n.data.get("title",""),"kind":n.kind,"world_position":[n.global_position.x,n.global_position.y,n.global_position.z]}))
		var found:int=game.file.found.size()
		if capture_motion:
			await ticks(12)
			await triplet("tool-at-evidence",game.held_model.panel,game.held_model.view)
			for i in 8:await sample("before",game.held_model.tool)
		send()
		if capture_motion:
			for i in 4:await sample("draw",task)
		else:await ticks(4)
		check(game.file.held_tool==task,"Beginner selects real tool")
		number(KEY_4)
		send()
		if capture_motion:
			var start:float=actor.rotation.y
			for i in 77:
				actor.rotation.y=start+.022*sin(PI*clampf(i/28.,0.,1.))
				await sample("journal" if game.desk.visible else "action",task)
		else:await ticks(110)
		check(n.collected and game.file.found.size()==found+1 and game.desk.visible,"single collection while switching")
		print("TAKEN ",task," ",n.collected," ",game.file.found.size()-found)
	if game.desk.visible:
		await ticks(24)
		var shell=game.desk.shell
		await triplet("journal-at-evidence",shell.view.get_parent(),shell.view)
		game.desk.open_desk("terminal")
		await ticks(12)
		await triplet("laboratory-at-evidence",shell.view.get_parent(),shell.view)
	log_file.close()
	print("COMPLETE ",task," ",frames," errors ",errors)
	gs.quit_game(1 if errors else 0)

func triplet(label: String, panel: SubViewportContainer, target: SubViewport) -> void:
	var was_paused := get_tree().paused
	var was_visible := panel.visible
	get_tree().paused = true
	await RenderingServer.frame_post_draw
	var original:Image = get_viewport().get_texture().get_image()
	var alpha:Image = target.get_texture().get_image()
	var pose := panel.get_global_transform_with_canvas()
	var dims := panel.size
	panel.hide()
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var hidden:Image = get_viewport().get_texture().get_image()
	panel.visible = was_visible
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var restored:Image = get_viewport().get_texture().get_image()
	get_tree().paused = was_paused
	var opaque := 0
	var confirmed := 0
	var logical_size := get_viewport().get_visible_rect().size
	var scale_pixels := Vector2(original.get_size()) / logical_size
	for y in range(2,alpha.get_height(),4):
		for x in range(2,alpha.get_width(),4):
			if alpha.get_pixel(x,y).a < 0.90:continue
			var screen_pixel := Vector2i((pose * Vector2(x,y)) * scale_pixels)
			if not Rect2i(Vector2i.ZERO,original.get_size()).has_point(screen_pixel):continue
			opaque+=1
			var a := original.get_pixelv(screen_pixel)
			var b := hidden.get_pixelv(screen_pixel)
			var c := restored.get_pixelv(screen_pixel)
			var change := maxf(absf(a.r-b.r),maxf(absf(a.g-b.g),absf(a.b-b.b)))
			var residual := maxf(absf(a.r-c.r),maxf(absf(a.g-c.g),absf(a.b-c.b)))
			if change > 0.07 and residual < maxf(0.045,0.5*change):confirmed+=1
	original.save_png(folder.path_join(label+"-actual.png"))
	hidden.save_jpg(folder.path_join(label+"-hidden.jpg"),0.92)
	restored.save_jpg(folder.path_join(label+"-restored.jpg"),0.92)
	print("COMPOSITE ",JSON.stringify({"label":label,"panel_visible":was_visible,"panel":[dims.x,dims.y],"texture":[target.size.x,target.size.y],"root":[original.get_width(),original.get_height()],"opaque_samples":opaque,"confirmed_samples":confirmed,"room":game.level.room_name_at(actor.position),"found":game.file.found.size()}))
