extends Node
## The same equipment, route and wall in baseline and candidate Windows builds.
var failed := false
var code:=""
var out:=""
func _ready():
	process_mode=PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):out=a.substr(6)
		if a.begins_with("--solve="):code=a.substr(8)
	go.call_deferred()
func go():
	seed(14450001)
	var gs=get_node("/root/GameState")
	gs.calibrated=true;gs.frame_limit=0;gs.vsync=false;gs.set_preset(2);gs.auto_resolution=false;gs.fullscreen=false;gs.window_resolution=Vector2i(1920,1080);gs.apply_settings()
	var session=load("res://scripts/cases/case_session.gd")
	session.pending_case=load("res://scripts/cases/nc_generator.gd").from_code(code)
	await get_tree().process_frame
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	var game
	while true:
		await get_tree().process_frame
		game=get_tree().current_scene
		if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
	game._intro._take()
	var vp=get_viewport()
	vp.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	get_window().size=Vector2i(1280,720)
	await get_tree().create_timer(1.0).timeout
	game.dread._next_event=999.
	game.dread.storm._next=999.
	game.hud._title_bg.hide()
	game.hud._title.hide()
	game.hud._msg.hide()
	game.player.look_enabled=false
	game.kit.hide()
	for id in ["sample","print","tweezers","lift_tape","camera","torch"]:
		game._equip(id)
		game.kit.collapse()
		for frame in 44:await get_tree().process_frame
		await snap(id)
	if game.held_model.get("player_projection")!=null:
		game.held_model.rig.inscription="Item 7 / County records"
		for id in ["key","photo","folio","cassette","handset"]:
			game.held_model.change_tool(id)
			game.kit.collapse()
			for frame in 44:await get_tree().process_frame
			await snap(id)
		game.held_model.change_tool("torch")
		for frame in 44:await get_tree().process_frame
	if game.held_model.rig.get("variant")!=null:
		for v in [1,2,0]:
			game.held_model.rig.variant=v
			for i in 12:await get_tree().process_frame
			await snap("carry%d"%v)
	for angle in [60.,100.,75.]:
		game.player.cam.fov=angle
		game.player.set_physics_process(false)
		for i in 8:await get_tree().process_frame
		await snap("angle%d"%angle)
	game.player.set_physics_process(true)
	game._open("journal")
	for frame in 44:await get_tree().process_frame
	await snap("terminal")
	game.desk.close_desk()
	for frame in 28:await get_tree().process_frame
	var actor=game.player
	for f in 100:
		if f==0:Input.action_press("move_forward")
		if f==32:Input.action_press("sprint")
		if f==64:Input.action_release("sprint");Input.action_release("move_forward")
		actor.rotation.y+=.004
		await get_tree().process_frame
		if f in [8,42,88]:await snap("walk%d"%f)
	# Approach an actual opaque wall until the player ray reports it at arm's length.
	# Isolate wall handling in corridor A. Start in its centre and walk toward
	# a real side wall; only a verified nearby physics hit counts.
	var reached := false
	for z in [-9.0,-13.0,-19.0,-23.0]:
		actor.global_position=Vector3(6,0.02,z)
		actor.reset_physics_interpolation()
		actor.rotation.y=-PI/2
		actor.head.rotation.x=0.
		actor.velocity=Vector3.ZERO
		for i in 12:await get_tree().physics_frame
		Input.action_press("move_forward")
		for tick in 105:
			await get_tree().physics_frame
			if game.held_model.near_wall>.48:break
		Input.action_release("move_forward")
		for i in 35:await get_tree().process_frame
		actor.ray.force_raycast_update()
		if actor.ray.is_colliding() and game.held_model.near_wall>.3:
			reached=true
			break
	print("WALL RESPONSE ",reached," blend ",game.held_model.near_wall," distance ",actor.ray.global_position.distance_to(actor.ray.get_collision_point()))
	if not reached:
		get_tree().quit(1)
		return
	await snap("lower")
	if game.get("kit"):
		game.kit.show()
		game.kit.toggle()
		await snap("kit")
		game.kit.toggle()
	for aspect:Vector2i in [Vector2i(1024,768),Vector2i(1600,720)]:
		get_window().size=aspect
		for i in 24:await get_tree().process_frame
		await snap("wall-%dx%d"%[aspect.x,aspect.y])
	print("GRIP COMPLETE errors ",int(failed))
	gs.quit_game(1 if failed else 0)
func snap(id:String)->void:
	await RenderingServer.frame_post_draw
	var game=get_tree().current_scene
	var grip=game.held_model
	var pixel=get_viewport().get_texture().get_image()
	pixel.resize(1200,roundi(pixel.get_height()*1200.0/pixel.get_width()),Image.INTERPOLATE_LANCZOS)
	pixel.save_jpg(out.path_join(id+".jpg"),.93)
	if id=="terminal":return
	if grip.rig.kind=="torch" and game.get("kit"):
		var t:Transform3D=grip.rig.hand.transform*grip.rig.handle.transform
		var lens:Vector3=t*grip.HAND.TORCH_LENS
		var world:Vector3=game.player.cam.to_local(game.player.flashlight.global_position)
		var beam:Vector3=game.player.cam.global_basis.inverse()*(-game.player.flashlight.global_basis.z)
		print("POSE ",id," origin error ",lens.distance_to(world)," axis agreement ",beam.dot(t.basis.y.normalized()))

	if grip.get("player_projection")==true and grip.player_projection:
		var rig=grip.rig
		if rig.get("wrist_angle")!=null:
			print("BEND ",id," ",rig.wrist_angle)
			if rig.wrist_angle>12.01:failed=true
		var layer:Image=grip.view.get_texture().get_image()
		var border:int=0
		for x in range(0,layer.get_width(),2):
			if layer.get_pixel(x,0).a>.5:
				print("CHECK TOP ",id)
				failed=true
				break
		var left_edge:int=0
		for row in range(0,layer.get_height(),2):
			if layer.get_pixel(0,row).a>.5:left_edge+=1
			if layer.get_pixel(layer.get_width()-1,row).a>.5:border+=1
		if left_edge>0:print("LEFT EDGE ",id," rows ",left_edge)
		if left_edge>0 or (border>0 and grip.art.position.x+grip.art.scale.x*layer.get_width()/2.<get_viewport().get_visible_rect().size.x):
			print("CHECK CROP ",id," rows ",border)
			failed=true
		var point:Vector3=rig.hand.transform*Vector3(0,0,.009)
		var rendered:Vector2=grip.art.position+grip.art.scale*(grip.panel.position+rig.camera.unproject_position(point))
		var expected:Vector2=game.player.cam.unproject_position(game.player.cam.to_global(point))
		var gap:float=rendered.distance_to(expected)
		var uv:Vector2=rendered/get_viewport().get_visible_rect().size
		print("WRIST ",id," projection_delta_px ",gap," location ",uv)
		if gap>1.0 or (id in ["sample","print","camera","torch","lift_tape","tweezers"] and uv.y<.64):failed=true
		var cuff_end:Vector3=rig.shoulder
		print("CHAIN ",id," ",rig.wrist," ",rig.elbow," ",rig.shoulder," ",rig.reach_error)
		if not game.player.cam.is_position_behind(game.player.cam.to_global(cuff_end)):
			var end:Vector2=game.player.cam.unproject_position(game.player.cam.to_global(cuff_end))/get_viewport().get_visible_rect().size
			if Rect2(Vector2(-.04,-.04),Vector2(1.08,1.08)).has_point(end):failed=true;print("FAIL sleeve end ",id," ",end)
		if rig.kind in ["torch","camera"]:
			var first:int=1 if rig.kind=="torch" else 4
			var pose:Transform3D=rig.skeleton.get_bone_global_pose(first+2)
			var finger:Vector3=rig.handle.transform.affine_inverse()*(pose*(rig.rest[first+2]*.001))
			var surface:Vector3=Vector3(0,.036,.0174) if first==1 else Vector3(.005,.039,0)
			var gap_mm:float=finger.distance_to(surface)*1000.0
			print("PAD ",id," mm from button centre ",gap_mm)
			if gap_mm>10.0:failed=true
