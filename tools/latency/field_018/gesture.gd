extends Node
## Staged test at physical exhibit positions.
## Tool changes and sampling use ordinary key events.
var gs
var game
var actor
var code: String
var out: String
var track: Array
var changes := 0
var count := 0
var rows := PackedStringArray(["draw_frame,wall_usec,frame,tick,wall_ms,root_gpu_ms,root_render_cpu_ms,physics_ms,process_ms,draws,triangles,vram_bytes,static_bytes,pipeline_total,assets,journal,tool,storm,action,metres,hand_gpu_ms,terminal_gpu_ms,x,y,z,yaw,pitch,room,objects,tex_bytes"])
var last := 0
var rendered_count := 0
var active := false
var action := "walk"
var metres := 0.
var previous := Vector3.ZERO
var last_room := ""
var last_fire := -1000

var rid: RID
var trace_gpu := RID()
var shell_gpu := RID()

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	process_physics_priority=-100
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.substr(6)
		if arg.begins_with("--solve="):code=arg.substr(8)
	go.call_deferred()

func go():
	gs=get_node("/root/GameState")
	seed(154)
	gs.calibrated=true
	gs.calm_motion="calm" in OS.get_cmdline_user_args()
	gs.set_preset(2)
	gs.auto_resolution=false
	gs.vsync=false
	gs.frame_limit=0
	gs.fullscreen=false
	gs.window_resolution=Vector2i(1280,720)
	gs.apply_settings()
	var vp=get_viewport()
	vp.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	if DisplayServer.get_name()!="headless":DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS,true)
	for j in 3:
		get_window().size=Vector2i(1280,720)
		await get_tree().process_frame
	vp.scaling_3d_scale=1.0
	Engine.physics_ticks_per_second=60
	rid=vp.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid,true)
	var t=Time.get_ticks_msec()
	var ses=load("res://scripts/cases/case_session.gd")
	ses.pending_case=load("res://scripts/cases/nc_generator.gd").from_code(code)
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	while true:
		await get_tree().process_frame
		game=get_tree().current_scene
		if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
	print("READY ",Time.get_ticks_msec()-t," ",vp.get_visible_rect().size," scale ",vp.scaling_3d_scale," preset ",gs.preset_index())
	actor=game.player
	RenderingServer.viewport_set_measure_render_time(rid,true)
	if DisplayServer.get_name()!="headless":
		var warm=Time.get_ticks_msec()+1800
		while Time.get_ticks_msec()<warm:await get_tree().process_frame
	await shot("brief")
	RenderingServer.frame_post_draw.connect(sample_motion)
	game._intro._take()
	await get_tree().create_timer(1.0).timeout
	game.dread._rng.seed=14450001
	game.dread.storm._rng.seed=14450002
	game.dread.storm._next=18.
	game.dread._next_event=12.

	var site=game.level
	var exhibit=site.get_node("Discovery")
	var done:={}
	for plate in exhibit.find_children("Exhibit*","Node3D",false,false):
		var id=plate.get_meta("record")
		var record=site.evidence_nodes[id]
		var ask=record.get_prompt().get_slice(" — ",record.get_prompt().count(" — ")).strip_edges()
		var slot={"Swab blood":"2","Brush for prints":"3","Take cord with tweezers":"5","Lift fibres with tape":"6"}.get(ask,"")
		if slot=="" or done.has(slot):continue
		var focus:Vector3=record.global_position
		var axis:Vector3=plate.global_basis.z
		for j in 36:
			var a:=TAU*float(j%12)/12.
			var eye:Vector3=focus+axis.rotated(Vector3.UP,a)*[.62,.82,.51][j/12]
			eye.y=actor.head.position.y+.01
			await inspect(eye,focus+Vector3.UP*.01,"check")
			if scan_text().contains(ask):break
		print(id, " ", ask," -> ",scan_text())
		if not scan_text().contains(ask):
			print("NO FOCUS ",slot," ",actor.controls_enabled," desk ",game.desk.visible," ",game._taking_sample()," ",actor.global_position)
			continue
		filming=slot
		if done.is_empty():
			await key("1",.1)
			await get_tree().create_timer(.7).timeout
			await shot("flashlight")
			await key("4",.1)
			await get_tree().create_timer(.8).timeout
			await shot("camera")
			await click(get_viewport().get_visible_rect().size/2)
			await get_tree().create_timer(.55).timeout
			print("PICTURES ",game.file.field_photos.size())
		if "assist" not in OS.get_cmdline_user_args():await key(slot,.09)
		await get_tree().create_timer(.85).timeout
		await shot("ready"+slot)
		await key("E",.12)
		await get_tree().create_timer(.17).timeout
		await shot("handling"+slot)
		await get_tree().create_timer(2.6).timeout
		filming=""
		print("USED ",id," ",game.file.found.count(id))
		if game.file.found.count(id)==1:done[slot]=true
		if game.desk.visible or Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED:
			await key("J",.1)
			await get_tree().create_timer(1.36).timeout
	var logbook:=FileAccess.open(out.path_join("points.csv"),FileAccess.WRITE)
	logbook.store_string("\n".join(points)+"\n")
	logbook.close()
	print("KIT ",done)
	gs.quit_game()
var prompt:Label
func key(k:String,seconds:float) -> void:
	var code:=OS.find_keycode_from_string(k)
	for pressed in [true,false]:
		var event:=InputEventKey.new()
		event.physical_keycode=code
		event.keycode=code
		event.pressed=pressed
		Input.parse_input_event(event)
		await get_tree().create_timer(seconds if pressed else .06).timeout

func click(pos:Vector2) -> void:
	var motion:=InputEventMouseMotion.new()
	motion.position=pos
	motion.global_position=pos
	get_viewport().push_input(motion,true)
	await frames(3)
	for pressed in [true,false]:
		var event:=InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT
		event.position=pos
		event.global_position=pos
		event.pressed=pressed
		get_viewport().push_input(event,true)
		await get_tree().process_frame

func legible(c:Control) -> bool:
	if not c.is_visible_in_tree() or c.modulate.a<.1: return false
	var centre:=c.get_global_rect().get_center()
	if not get_viewport().get_visible_rect().has_point(centre): return false
	var parent:=c.get_parent()
	while parent:
		if parent is Control and (parent.modulate.a<.1 or (parent.clip_contents and not parent.get_global_rect().has_point(centre))): return false
		parent=parent.get_parent()
	return true

func scan_text() -> String:
	if not is_instance_valid(prompt):
		for c in get_viewport().find_children("*","Label",true,false):
			if (c.text.begins_with("E — ") or c.text=="Move closer") and legible(c):
				prompt=c
				break
	return prompt.text.trim_prefix("E — ").strip_edges() if is_instance_valid(prompt) and prompt.is_visible_in_tree() else ""


func shot(tag:String):
	await RenderingServer.frame_post_draw
	pass
func inspect(eye:Vector3,target:Vector3,tag:String):
	var point:Vector3=eye-Vector3.UP*actor.head.position.y
	actor.teleport(Transform3D(Basis.IDENTITY,point))
	var delta:Vector3=(target-eye).normalized()
	actor.rotation.y=atan2(-delta.x,-delta.z)
	actor.head.rotation.x=asin(delta.y)
	actor.reset_physics_interpolation()
	await get_tree().create_timer(.29).timeout
	await shot(tag)

func frames(n:int):
	for i in n:await get_tree().process_frame

var filming := ""
var points:=PackedStringArray(["frame,us,slot,tool,phase,reach,returning,tip_x,tip_y,tip_z,wrist_x,wrist_y,wrist_z,wrist_angle,goal_error_mm,elbow_x,elbow_y,elbow_z,eye_x,eye_y,eye_z,pressure"])

func sample_motion():
	if filming.is_empty() or not is_instance_valid(game.held_model):
		return
	var arm=game.held_model
	var r=arm.rig
	var tip:Vector3=r.hand.transform*r.tip
	var hub:Vector3=r.hand.transform*r.PIVOT
	var error:float=-1.
	if is_instance_valid(arm.target) and not arm.target.is_queued_for_deletion():
		error=tip.distance_to(arm.camera.to_local(arm.target.global_position))*1000.
	var eye:Vector3=arm.camera.global_position
	points.append("%d,%d,%s,%s,%.6f,%.6f,%d,%.7f,%.7f,%.7f,%.7f,%.7f,%.7f,%.4f,%.4f,%.7f,%.7f,%.7f,%.7f,%.7f,%.7f,%.4f"%[Engine.get_process_frames(),Time.get_ticks_usec(),filming,r.kind,arm.progress,arm.reach,int(arm.returning),tip.x,tip.y,tip.z,hub.x,hub.y,hub.z,r.wrist_angle,error,r.elbow.x,r.elbow.y,r.elbow.z,eye.x,eye.y,eye.z,r.jaw_pressure])
