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
var fixture:=""
var contacts:=0
func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	capture_motion="--motion" in OS.get_cmdline_user_args()
	# Final tip seating runs after the tween in RenderingServer.frame_pre_draw.
	if capture_motion and DisplayServer.get_name()=="headless":
		push_error("--motion requires a rendered frame. Run windowed with --fixed-fps 60.")
		get_tree().quit(2)
		return
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):folder=a.substr(6)
		if a.begins_with("--task="):task=a.substr(7)
		if a.begins_with("--fixture="):fixture=a.substr(10)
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
# Verify actual pixels in the final window, not only visibility flags on the rig.
func check_composite() -> void:
	var pose=game.held_model
	var panel:SubViewportContainer=pose.panel
	check(panel.size.is_equal_approx(Vector2(pose.view.size)), "cold-start hand surface occupies its render target")
	await ticks(18)
	pose.set_process(false)
	await RenderingServer.frame_post_draw
	var hand:Image=pose.view.get_texture().get_image()
	var original:Image=get_viewport().get_texture().get_image()
	var previous:=panel.self_modulate
	panel.self_modulate=Color(0,1,0,1)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var tinted:Image=get_viewport().get_texture().get_image()
	panel.self_modulate=previous
	pose.set_process(true)
	var changed:=0
	var tested:=0
	var canvas:=panel.get_global_transform_with_canvas()
	var area:=Rect2i(Vector2i.ZERO,tinted.get_size())
	for y in range(0,hand.get_height(),5):
		for x in range(0,hand.get_width(),5):
			if hand.get_pixel(x,y).a<.98:continue
			var point:=Vector2i(canvas*Vector2(x,y))
			if not area.has_point(point):continue
			var before:=original.get_pixelv(point)
			if before.r<.15:continue
			var after:=tinted.get_pixelv(point)
			tested+=1
			if after.r<before.r*.4:changed+=1
	print("COMPOSITE visible pixels ",changed," of ",tested)
	check(changed>40 and changed>tested/3, "actual hand pixels reach the final image")
	await ticks(2)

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
	if is_instance_valid(pose.target) and not pose.target.is_queued_for_deletion() and pose.reach>=.999:
		var end:Vector3=pose.rig.hand.transform*pose.rig.tip
		var goal:Vector3=actor.cam.to_local(pose.target.global_position)
		var shadow:Vector2=actor.cam.unproject_position(actor.cam.to_global(end))
		var actual:Vector2=actor.cam.unproject_position(pose.target.global_position)
		check(goal.distance_to(end)<.001,"true contact")
		check(absf(pose.rig.shoulder.distance_to(pose.rig.elbow)-.318)<.0002 and absf(pose.rig.elbow.distance_to(pose.rig.wrist)-.268)<.0002,"bones")
		contacts+=1
		if not fixture.is_empty():check(pose.posture==fixture,"surface posture")
		print("POSTURE ",frames," ",pose.posture," ",actor.field_offset," ",pose.rig.reach_error)
		print("CONTACT ",frames," ",goal.distance_to(end)*1000.," mm ",actual.distance_to(shadow)," px ",-goal.z)
	if not is_view:
		var arm:Basis=pose.rig.hand.basis*pose.rig.sleeve.basis
		var axis:=Vector3(.05,-1.,.18)
		var angle:float=rad_to_deg((pose.rig.hand.basis*axis).angle_to(arm*axis))
		check(angle<=12.02 and is_finite(angle),"wrist angle")
		print("ARM ",frames," ",pose.rig.kind," ",angle)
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
	gs.set_preset(2)
	gs.auto_resolution=false
	gs.vsync=false
	gs.frame_limit=0
	gs.fullscreen=false
	gs.window_resolution=Vector2i(1600,900)
	gs.apply_settings()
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
	var settings:=ConfigFile.new()
	settings.set_value("bindings","tool_print",KEY_1)
	settings.set_value("bindings","tool_sample",KEY_V)
	gs._load_field_bindings(settings)
	var binding=load("res://scripts/cases/case_brief.gd")
	check(binding.key_name("tool_print")=="1" and binding.key_name("tool_sample")=="V" and binding.key_name("tool_torch")!="1","old custom profile retained")
	var numbers:={}
	for id in ["torch","sample","print","camera","tweezers","lift_tape"]:
		var key:String=binding.key_name("tool_"+id)
		check(not numbers.has(key),"unique bound slot "+id)
		numbers[key]=id
	gs._load_field_bindings(ConfigFile.new())
	var slots=["torch","sample","print","camera","tweezers","lift_tape"]
	for k in 6:
		number(KEY_1+k)
		await ticks(3)
		check(game.kit.active==k and game.held_model.tool==slots[k],"key %d selects %s"%[k+1,slots[k]])
	number(KEY_TAB)
	await ticks(4)
	check(game.kit.expanded and game.kit.details.visible,"kit overview")
	number(KEY_TAB)
	await ticks(4)
	var wheel:=InputEventMouseButton.new()
	wheel.button_index=MOUSE_BUTTON_WHEEL_DOWN
	wheel.pressed=true
	get_tree().root.push_input(wheel,true)
	await ticks(3)
	check(game.kit.active==0,"wheel wraps")
	check(gs.bind_field_key("tool_tweezers",KEY_V),"remap")
	check(not gs.bind_field_key("tool_lift_tape",KEY_V),"reject collision")
	gs.save_settings()
	gs.load_settings()
	number(KEY_V)
	await ticks(4)
	check(game.kit.active==4,"remapped key")
	number(KEY_4)
	await ticks(4)
	game._autosave()
	var saved=load("res://scripts/cases/case_file.gd").from_dict(game.file.to_dict())
	check(saved.field_camera_active,"camera persists")
	game._equip("torch")
	if task in ["lift_tape","tweezers","sample","print"]:
		var n=null
		for obj in game.level.evidence_nodes.values():
			if obj.kind==task or (obj.kind=="trait" and obj.data.get("trait","")=={"lift_tape":"C","tweezers":"B"}.get(task,"*")):
				n=obj;break
		if not n:print("FAIL no trace");gs.quit_game(1);return
		# Optional QA placements on a duplicate test profile only.
		# Leave the case evidence untouched for all four published traces.
		if not fixture.is_empty():
			check(task=="sample" and fixture in ["crouch","wall"],"fixture arguments")
			n.global_position.y=.44 if fixture=="crouch" else 1.16
			if fixture=="wall":n.rotation.x=PI*.5
			await ticks(6)
		var aim:Vector3=n.global_position+n.global_basis.y*.028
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
		var found:int=game.file.found.size()
		if "--interrupt" in OS.get_cmdline_user_args():
			var initial:Vector3=actor.global_position
			var gaze:float=actor.rotation.y
			send()
			await ticks(13)
			check(game.held_model.moving and actor.field_offset.length()>.01,"start descent")
			actor.rotation.y+=.61
			await ticks(95)
			check(not game.held_model.moving and not n.collected and game.file.found.size()==found and actor.field_offset.length()<.001,"interrupted")
			actor.rotation.y=gaze
			await ticks(6)
			var stop:=StaticBody3D.new()
			var shape:=CollisionShape3D.new()
			shape.shape=BoxShape3D.new()
			shape.shape.size=Vector3(.32,.08,.32)
			stop.add_child(shape)
			game.add_child(stop)
			stop.global_position=actor.head.global_position.lerp(aim,.33)
			await ticks(6)
			n.interact(actor)
			check(not game.held_model.moving and not n.collected,"blocked")
			stop.queue_free()
			await ticks(5)
			actor.position=initial+Vector3(1.7,0,0)
			n.interact(actor)
			check(not game.held_model.moving and not n.collected,"out of range")
			actor.position=initial
			actor.reset_physics_interpolation()
			await ticks(10)
			gs.calm_motion=true
			print("RETRY after turn, obstruction and distance in calm mode")
		if capture_motion:
			if DisplayServer.get_name()!="headless":await check_composite()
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
			for i in 157:
				actor.rotation.y=start+.022*sin(PI*clampf(i/28.,0.,1.))
				await sample("journal" if game.desk.visible else "action",task)
		else:await ticks(192)
		check(n.collected and game.file.found.size()==found+1 and game.desk.visible,"single collection while switching")
		check(actor.field_offset.length()<.001,"returned")
		if capture_motion:check(contacts>0,"contact frames present")
		print("TAKEN ",task," ",n.collected," ",game.file.found.size()-found)
	log_file.close()
	print("COMPLETE ",task," ",frames," errors ",errors)
	gs.quit_game(1 if errors else 0)
