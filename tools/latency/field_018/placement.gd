extends Node
## Isolated QA only. First record placement bounds and test sight lines in
## unbatched levels. Replay the same eyes in both normal Windows exports.
var out: String
var sources: PackedStringArray
var plan: Dictionary
var level
var space: PhysicsDirectSpaceState3D
var cam: Camera3D
var torch: Node3D
var route: String
var scan:=false

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	var isolated:=false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):out=a.trim_prefix("--out=")
		if a=="--no-batch":scan=true
		if a.begins_with("--data-dir="):isolated=true
	if isolated and not out.is_empty():run.call_deferred()

func frames(n:int):
	for i in n:await get_tree().process_frame

func triple(p:Vector3):
	return [p.x,p.y,p.z]

func pos(a:Array)->Vector3:
	return Vector3(a[0],a[1],a[2])

func record(node:Node3D,id:int):
	var box:AABB
	var first:=true
	var meshes:=node.find_children("*","MeshInstance3D",true,false)
	if node is MeshInstance3D:meshes.append(node)
	for mesh in meshes:
		if not mesh.mesh or not mesh.is_visible_in_tree() or mesh.get_viewport()!=cam.get_viewport():continue
		var part:AABB=mesh.global_transform*mesh.get_aabb()
		if first:box=part
		else:box=box.merge(part)
		first=false
	if first:return
	var center:=box.get_center()
	var longest:=box.size[box.size.max_axis_index()]
	if longest<=.002:return
	var horizontal:=maxf(.46,minf(2.94,longest*1.27))
	var y:=clampf(1.60-center.y,-horizontal*.7,horizontal*.73)
	if box.size.y<longest*.34:y=horizontal*.85
	var front:=node.global_basis.z.normalized()
	front.y=0.
	if front.length_squared()<.3:front=Vector3.BACK
	front=front.normalized()
	var key:="%03d"%id
	var best:float=plan.get(key,{}).get("score",-10.)
	if best>=1.13:return
	for turn in [0.,.39,-.61,1.23,-1.23,1.79,-1.79,2.4,-2.4,PI]:
		var axis:=front.rotated(Vector3.UP,turn)
		var eye:=center+axis*horizontal+Vector3.UP*y
		eye.y=clampf(eye.y,.27,2.3)
		var clear:=0
		for point in [center,center+box.size*.21,center-box.size*.21]:
			var hit:=space.intersect_ray(PhysicsRayQueryParameters3D.create(eye,point))
			if not hit.is_empty() and hit.position.distance_to(point) > .05+longest*.53:continue
			var reverse:=space.intersect_ray(PhysicsRayQueryParameters3D.create(point,eye))
			if not reverse.is_empty() and reverse.position.distance_to(point) > .05+longest*.53:continue
			clear+=1
		var quality:=clear/3.+axis.dot(front)*.092-absf(eye.y-1.6)*.04
		if absf(turn)<.06 and longest>.2:quality-=.037
		if route=="HQ":quality+=.06
		if quality<=best:continue
		best=quality
		var room:="Office"
		if level and level.has_method("room_name_at"):room=str(level.room_name_at(center))
		plan[key]={"code":route,"room":room,"path":sources[id-1],"center":triple(center),"size":triple(box.size),"eye":triple(eye),"rays":clear,"score":quality}

func visit(scene:Node, tag:String):
	route=tag
	cam=scene.player.cam
	space=cam.get_world_3d().direct_space_state
	level=null if tag=="HQ" else scene.level
	if scan:
		for n:Node3D in scene.find_children("*","Node3D",true,false):
			if n.scene_file_path.ends_with(".glb") and sources.has(n.scene_file_path):
				record(n,sources.find(n.scene_file_path)+1)
		print("PLANNED ",tag," ",plan.size())
		return
	for cl in scene.find_children("*","CanvasLayer",true,false):cl.visible=false
	scene.player.set_process(false)
	scene.player.set_physics_process(false)
	if tag!="HQ":
		scene.dread.set_process(false)
		scene.dread.storm.set_process(false)
	torch=scene.player._flash_pivot
	scene.player.set_flashlight(true)
	cam.fov=56
	cam.make_current()
	var diagnosis:bool="--study" in OS.get_cmdline_user_args()
	var lamp:=SpotLight3D.new()
	if diagnosis:
		cam.add_child(lamp)
		lamp.spot_angle=53.0
		lamp.spot_attenuation=1.5
		lamp.light_color=Color("#ffefd9")
		lamp.shadow_enabled=true
		scene.player.set_flashlight(false)
	else:lamp.free()
	for key in plan:
		var s=plan[key]
		if s.code!=route:continue
		cam.global_position=pos(s.eye)
		cam.look_at(pos(s.center))
		cam.reset_physics_interpolation()
		torch.global_transform=cam.global_transform.translated_local(Vector3(.10,-.12,-.06))
		torch.visible=cam.global_position.distance_to(pos(s.center))>1.10
		if diagnosis:
			var dist:=cam.global_position.distance_to(pos(s.center))
			lamp.spot_range=maxf(1.6,dist*2.9)
			lamp.light_energy=clampf(dist*dist*1.12,.18,8.)
			lamp.position=Vector3(-dist*.16,dist*.06,0.)
			lamp.look_at(pos(s.center))
			torch.visible=false
		await frames(9)
		await RenderingServer.frame_post_draw
		var img:=get_viewport().get_texture().get_image()
		if img.save_jpg(out.path_join(key+".jpg"),.93)!=OK:push_error("write");get_tree().quit(4);return
		print("EYE ",key," ",cam.global_position)

func run():
	sources=FileAccess.get_file_as_string(out.path_join("models.txt")).split("\n",false)
	if not scan:plan=JSON.parse_string(FileAccess.get_file_as_string(out.path_join("plan.json")))
	var gs=get_node("/root/GameState")
	gs.calibrated=true
	gs.set_preset(2)
	gs.auto_resolution=false
	gs.fullscreen=false
	gs.window_resolution=Vector2i(1280,720)
	gs.apply_settings()
	get_window().size=Vector2i(1280,720)
	get_viewport().scaling_3d_scale=1.
	if not scan:Engine.max_fps=36
	await frames(140)
	await visit(get_tree().current_scene,"HQ")
	for code in OS.get_cmdline_user_args():
		if not code.begins_with("N"):continue
		if not scan and plan.values().all(func(x):return x.code!=code):continue
		var session=load("res://scripts/cases/case_session.gd")
		session.pending_case=load("res://scripts/cases/nc_generator.gd").from_code(code)
		get_tree().change_scene_to_file("res://scenes/case_game.tscn")
		var game
		for i in 2400:
			await frames(1)
			game=get_tree().current_scene
			if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
		game._intro._take()
		await frames(72)
		await visit(game,code)
		gs.reading_case=false
		get_tree().paused=false
	if scan:
		var f:=FileAccess.open(out.path_join("plan.json"),FileAccess.WRITE)
		f.store_string(JSON.stringify(plan,"  "))
		f.close()
	print("PLACEMENT PASS ",plan.size())
	gs.quit_game()
