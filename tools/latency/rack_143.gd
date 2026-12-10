extends Node
var gs
var game
var code := ""
func _ready():
	process_mode = PROCESS_MODE_ALWAYS
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--solve="): code=arg.substr(8)
	run.call_deferred()
func run():
	gs=get_node("/root/GameState")
	gs.calibrated=true
	var session=load("res://scripts/cases/case_session.gd")
	session.pending_case=load("res://scripts/cases/nc_generator.gd").from_code(code)
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	while true:
		await get_tree().process_frame
		game=get_tree().current_scene
		if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
	game._intro._take()
	game.dread._next_event=500.0
	await get_tree().create_timer(.5).timeout
	var level=game.level
	var room="R"
	var middle=level.room_rects[room].get_center()
	var overlaps=0
	var racks=0
	var seen=0
	var cuts=0
	var paths=[]
	var blocked=0
	for item in level._placed[room]:
		if item[2]!="shipping_rack":continue
		racks+=1
		var rect: Rect2 = item[0]
		for pt in level.room_doors[room]:
			var end=Vector2(pt.x,pt.z)
			var axis=end.direction_to(middle)
			var lane=Rect2(end+axis*3.0,end-end).expand(end).grow(.74)
			if rect.intersects(lane): overlaps+=1
	for label in level.find_children("*","Label3D",true,false):
		if label.get_parent().get_parent()!=level or label.font_size!=52:continue
		var pos=label.global_position
		var norm=label.global_basis.z
		var nearest=1.27
		var point:Vector3
		for pt in level.room_doors[room]:
			var dist=pos.distance_to(pt+Vector3.UP*1.55)
			if dist>=nearest:continue
			point=pt+Vector3.UP*1.55
			nearest=dist
		if nearest>=1.27 or level.role_at(point+norm*1.2)!=room:continue
		seen+=1
		var hits=0
		for length in [1.35,2.05,2.90]:
			var eye=point+norm*length+Vector3.UP*.08
			for off in [-.275,0.,.275]:
				var target=pos+label.global_basis.x*off
				var q=PhysicsRayQueryParameters3D.create(eye,target,1)
				q.exclude=[game.player.get_rid()]
				var hit=level.get_world_3d().direct_space_state.intersect_ray(q)
				if not hit.is_empty() and hit.position.distance_to(target)>.025:hits+=1
		paths.append([label.text,point,norm])
		var cuts_here=0
		for depth in [.8,1.4,2.0,2.6]:
			for height in [.48,1.48]:
				var start=point+norm*depth
				start.y=height
				var end=point+norm*.34
				end.y=height
				var q=PhysicsRayQueryParameters3D.create(start,end,1)
				q.exclude=[game.player.get_rid()]
				q.hit_from_inside=true
				if not level.get_world_3d().direct_space_state.intersect_ray(q).is_empty():cuts_here+=1
		cuts+=cuts_here
		blocked+=hits
		print("DOOR ",label.text," sign rays blocked ",hits," aisle rays blocked ",cuts_here)
	var level_doors=level.doors
	for door in level_doors.values():
		if is_instance_valid(door) and door.has_method("restore_open"):
			door.restore_open()
	for i in 4:await get_tree().physics_frame
	var straight=0
	var route_stops=0
	for route in paths:
		var norm=route[2]
		var forward=Vector3(route[1].x,.025,route[1].z)
		var tangent=Vector3.UP.cross(norm)
		var ok=false
		for offset in [0.,-.36,.36,-.70,.70,-.98,.98]:
			var entry=forward+norm*2.62+tangent*offset
			var corner=forward+norm*1.17
			var target=forward-norm*.71
			if not clear_path(entry,corner) or not clear_path(corner,target):continue
			if offset==0.:straight+=1
			else:print("SIDESTEP ",route[0]," ",offset)
			ok=true
			break
		if not ok:
			route_stops+=1
			print("BLOCKED ",route[0])
	print("RACKS ",code," doors ",seen," racks ",racks," overlaps ",overlaps," access ",cuts," signs ",blocked," straight ",straight," blocked ",route_stops)
	gs.quit_game()


# Two connected sweeps with the actual 60 cm x 175 cm player capsule.
# Open geometry only. Keys and door interactions are tested in the case runs.
func clear_path(start:Vector3,finish:Vector3) -> bool:
	var params=PhysicsTestMotionParameters3D.new()
	params.from=Transform3D(Basis.IDENTITY,start)
	params.motion=finish-start
	params.margin=.002
	params.recovery_as_collision=true
	return not PhysicsServer3D.body_test_motion(game.player.get_rid(),params)
