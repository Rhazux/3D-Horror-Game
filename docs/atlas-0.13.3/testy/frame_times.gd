extends SceneTree
var gs
func _initialize():
	run.call_deferred()
func frames(n:int):
	for i in n:await process_frame
func action(name:String):
	var ev:=InputEventAction.new()
	ev.action=name
	ev.pressed=true
	root.push_input(ev,true)
	await process_frame
	ev.pressed=false
	root.push_input(ev,true)
	await process_frame
func dist(a:Vector3,b:Vector3)->float:return Vector2(a.x-b.x,a.z-b.z).length()
func run():
	gs=root.get_node("GameState")
	change_scene_to_file("res://scenes/records_office.tscn")
	await frames(120)
	var o=current_scene
	var times:Array[float]=[]
	var start:Vector3=o.player.position
	var ticks:=Time.get_ticks_usec()
	var last:=ticks
	var turnaround:=false
	Input.action_press("move_forward")
	for i in 2000:
		await RenderingServer.frame_post_draw
		var now:=Time.get_ticks_usec()
		times.append((now-last)/1000.0)
		last=now
		if not turnaround and dist(o.player.position,start)>=2.30:
			Input.action_release("move_forward")
			Input.action_press("move_back")
			turnaround=true
		elif turnaround and dist(o.player.position,start)<=.09:break
	Input.action_release("move_forward")
	Input.action_release("move_back")
	if not turnaround or dist(o.player.position,start)>.18:push_error("Incomplete walk");quit(2);return
	times.sort()
	print("PERF ",RenderingServer.get_video_adapter_name()," texture ",root.get_texture().get_size()," scale3D ",root.scaling_3d_scale," frames ",times.size()," p50 p95 p99 ",[times[ceili(times.size()*.50)-1],times[ceili(times.size()*.95)-1],times[ceili(times.size()*.99)-1]]," return metres ",dist(o.player.position,start))
	for menu in ["board","kit"]:
		await frames(12)
		ticks=Time.get_ticks_usec()
		o.open_station(menu)
		await RenderingServer.frame_post_draw
		print("OPEN ",menu," ",(Time.get_ticks_usec()-ticks)/1000.0)
		o.close_page()
	var session=load("res://scripts/cases/case_session.gd")
	session.pending_case=load("res://scripts/cases/nc_generator.gd").from_code("N142-7MK3V-D")
	change_scene_to_file("res://scenes/case_game.tscn")
	for i in 1800:
		await process_frame
		if current_scene and current_scene.get("_ready_done") and current_scene._intro.visible and not current_scene._intro._locked:break
	var game=current_scene
	await action("interact")
	await frames(55)
	ticks=Time.get_ticks_usec()
	var ev:=InputEventAction.new()
	ev.action="journal"
	ev.pressed=true
	root.push_input(ev,true)
	await RenderingServer.frame_post_draw
	print("OPEN journal ",(Time.get_ticks_usec()-ticks)/1000.0)
	if not game.desk.visible:push_error("Journal did not open");quit(3);return
	print("PERF PASS")
	gs.quit_game()
