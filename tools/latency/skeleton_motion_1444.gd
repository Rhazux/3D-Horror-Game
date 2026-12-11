extends Node
# Windows white-box capture. Spawn placement is automated, interactions are real.
var game
var actor
var folder:=""
var task:=""
var errors:=0
var frames:=0
var joints:FileAccess
var log_file:FileAccess
func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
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
	var rig=pose.rig
	var sk=rig.skeleton
	check(sk.get_bone_count()==16 and rig.handle.get_children().filter(func(n):return n.visible).size()==1,"3D skeleton and tool")
	if section!="draw" and not is_view:check(rig.kind==kind,"tool mesh")
	var angles:=PackedStringArray()
	for i in range(1,16):
		var angle:float=sk.get_bone_pose_rotation(i).get_angle()
		check(is_finite(angle),"finite rotation")
		angles.append("%.6f"%angle)
	var thumb:Vector3=sk.get_bone_global_pose(3).origin
	var pt:Vector2=rig.camera.unproject_position(rig.hand.transform*thumb)
	var thumb_pixel:Vector2=point+(pt+pose.panel.position)*pose.art.scale
	var tip:Vector2=rig.camera.unproject_position(rig.hand.transform*rig.tip)+pose.panel.position
	if frames==0:print("OFFSET ",tip," ",pose.panel.position)
	if rig.kind in ["sample","lift_tape","print","tweezers"]:check(tip.length()<1.2,"working tip anchor")
	joints.store_line("%d,%s,%s,%.2f,%.2f,%.3f,%.3f,%s"%[frames,section,rig.kind,thumb_pixel.x,thumb_pixel.y,pose.reach,rig.jaw_pressure,",".join(angles)])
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
	gs.set_preset(2)
	gs.auto_resolution=false
	gs.vsync=false
	gs.frame_limit=0
	gs.fullscreen=false
	gs.window_resolution=Vector2i(1600,900)
	gs.apply_settings()
	await ticks(5)
	var gen=load("res://scripts/cases/nc_gen_v3.gd")
	var c:Dictionary=load("res://scripts/cases/nc_generator.gd").from_code("N413-AED43-A")
	if task in ["sample","print"]:
		for i in range(5600,5680):
			c=gen.generate_new(3,2,i)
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
	joints=FileAccess.open(folder.path_join("joints.csv"),FileAccess.WRITE)
	joints.store_line("frame,section,mesh,thumb_x,thumb_y,reach,jaw_pressure,thumb1,thumb2,thumb3,index1,index2,index3,middle1,middle2,middle3,ring1,ring2,ring3,little1,little2,little3")
	log_file=FileAccess.open(folder.path_join("motion.csv"),FileAccess.WRITE)
	log_file.store_line("frame,section,tool,visible,journal,x,y,rotation,scale,exposure")
	if task=="walk":
		var base:float=actor.rotation.y
		var meters:=0.
		var old:Vector3=actor.position
		for tool in ["lift_tape","tweezers","sample","print"]:
			game._equip(tool)
			for i in 120:
				if i==36:Input.action_press("move_forward")
				if i==67:Input.action_release("move_forward");Input.action_press("move_back")
				if i==98:Input.action_release("move_back")
				actor.rotation.y=base+.67*sin(TAU*maxf(0.,i-32.)/87.)
				actor.head.rotation.x=.18*sin(TAU*maxf(0.,i-32.)/87.)
				await sample("still" if i==31 else ("draw" if i<31 else "walk"),tool)
				meters+=actor.position.distance_to(old)
				old=actor.position
		print("WALK ",meters)
	else:
		var n=null
		for obj in game.level.evidence_nodes.values():
			if obj.kind==task or (obj.kind=="trait" and obj.data.get("trait","")=={"lift_tape":"C","tweezers":"B"}.get(task,"*")):
				n=obj;break
		if not n:print("FAIL no trace");gs.quit_game();return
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
		if actor._focus!=n:print("FAIL aim");gs.quit_game();return
		game._equip("")
		send()
		await ticks(2)
		print("READY ",task," ",n.get_prompt())
		if game.file.held_tool!=task:print("FAIL ready");gs.quit_game();return
		for i in 38:await sample("draw",task)
		var found:int=game.file.found.size()
		send()
		var start_y:float=actor.rotation.y
		for i in 98:
			if "--qa-turn" in OS.get_cmdline_user_args():
				actor.rotation.y=start_y+1.9*sin(PI*clampf((i-4.)/33.,0.,1.))
			if i==8:number(KEY_2 if task!="print" else KEY_1)
			if i==10:send()
			await sample("contact" if not game.desk.visible else "journal",task)
		check(n.collected and game.file.found.size()==found+1 and game.desk.visible,"single record")
		game.desk.close_desk()
		for i in 26:await sample("return",task)
		print("TAKEN ",task," ",n.collected," ",game.file.found.size()-found)
	joints.close()
	log_file.close()
	print("COMPLETE ",task," ",frames," errors ",errors)
	gs.quit_game()
