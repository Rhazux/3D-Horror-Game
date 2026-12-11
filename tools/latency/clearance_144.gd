extends Node
# White-box UI regression; intentionally separate from player-only attempts.
var log_dir: String
var code: String
var window
var recordFile
var desk
var fails:=0
var gui:bool
func _ready():
	process_mode=PROCESS_MODE_ALWAYS
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):log_dir=arg.substr(6)
		if arg.begins_with("--solve="):code=arg.substr(8)
	gui=DisplayServer.get_name()!="headless"
	run.call_deferred()
func expect(yes,what):
	if not yes:
		print("FAIL ",what)
		fails+=1
func wait_ticks(n):
	for i in n:await get_tree().process_frame
func snap(name):
	await wait_ticks(5)
	if gui:
		await get_tree().create_timer(.38).timeout
		get_viewport().get_texture().get_image().save_jpg(log_dir.path_join(name+".jpg"),.92)
func key(code_):
	for down in [true,false]:
		var ev:=InputEventKey.new()
		ev.device=0
		ev.keycode=code_
		ev.physical_keycode=code_
		ev.pressed=down
		get_tree().root.push_input(ev,true)
		await wait_ticks(2)
func press(id):
	for b in desk._crt_body.find_children("*","Button",true,false):
		if b.get_meta("report_action","")==id:
			b.grab_focus()
			for down in [true,false]:
				var event:=InputEventAction.new()
				event.action="ui_accept"
				event.pressed=down
				get_tree().root.push_input(event,true)
				await wait_ticks(2)
			await wait_ticks(3)
			return true
	expect(false,"missing action "+id)
	return false
func run():
	await wait_ticks(4)
	var state=get_node("/root/GameState")
	state.calibrated=true
	state.text_large="--large" in OS.get_cmdline_user_args()
	state.set_preset(2)
	state.auto_resolution=false
	state.fullscreen=false
	state.window_resolution=Vector2i(1600,900)
	state.apply_settings()
	var session=load("res://scripts/cases/case_session.gd")
	session.pending_case=load("res://scripts/cases/nc_generator.gd").from_code(code)
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	while true:
		await get_tree().process_frame
		window=get_tree().current_scene
		if window and window.get("_ready_done") and window._intro.visible and not window._intro._locked:break
	recordFile=window.file
	desk=window.desk
	window._intro._take()
	await wait_ticks(5)
	var level=window.level
	var world=level.get_world_3d().direct_space_state
	var problems={}
	var count=0
	var pairs={}
	for body in level.find_children("*","StaticBody3D",true,false):
		if not body.has_meta("prop"):continue
		for cs in body.get_children():
			if not cs is CollisionShape3D or not cs.shape is BoxShape3D or cs.disabled:continue
			count+=1
			var q=PhysicsShapeQueryParameters3D.new()
			var shape=BoxShape3D.new()
			shape.size=(cs.shape.size-Vector3(.014,.032,.014)).max(Vector3.ONE*.002)
			q.shape=shape
			q.transform=cs.global_transform
			q.collision_mask=1
			q.exclude=[body.get_rid()]
			for hit in world.intersect_shape(q,40):
				var other=hit.collider
				if other==window.player:continue
				var k=str(body.get_meta("prop")," ",body.global_position.snapped(Vector3.ONE*.01)," / ",other.get_meta("prop",other.get_parent().name)," ",other.global_position.snapped(Vector3.ONE*.01))
				pairs[k]=true
	for obj in level.find_children("*","Node3D",true,false):
		if not obj.has_meta("prop_root"):continue
		var root=obj.get_meta("prop_root")
		var low=INF
		for part in obj.find_children("*","MeshInstance3D",true,false):
			if not part.mesh or not part.is_visible_in_tree():continue
			var tr=part.global_transform
			for surf in part.mesh.get_surface_count():
				var vertices=part.mesh.surface_get_arrays(surf)[Mesh.ARRAY_VERTEX]
				for point in vertices:
					low=minf(low,(tr*point).y)
		if low!=INF and (absf(obj.rotation.x)+absf(obj.rotation.z)>.1 or low<-.008 or (absf(obj.rotation.x)+absf(obj.rotation.z)>.1 and low>.008)):
			print("GROUND ",root," ",obj.global_position," bottom ",snappedf(low,.0001))
	for id in level.doors:
		var door=level.doors[id]
		if not is_instance_valid(door) or not door.get("_pivot"):continue
		var base:Transform3D=door.global_transform
		base.origin=door._pivot.global_position
		var shape=BoxShape3D.new()
		shape.size=Vector3(door.width-.02,1.94,.13)
		var q=PhysicsShapeQueryParameters3D.new()
		q.shape=shape
		q.collision_mask=1
		for deg in range(-90,91,3):
			if not door.swing_away and deg*door.open_angle<0:continue
			var t=base.rotated_local(Vector3.UP,deg_to_rad(deg))
			q.transform=t.translated_local(Vector3(door.width*.5,1.03,0))
			for hit in world.intersect_shape(q,30):
				var other=hit.collider
				if other==door._body or other==window.player:continue
				if not other.has_meta("prop") and not other.get_parent().has_meta("prop"):
					if not other is StaticBody3D:continue
					var node=other.get_child(0) if other.get_child_count() else null
					if not node is CollisionShape3D or not node.shape is BoxShape3D:continue
					if node.shape.size.y>2.05 or node.shape.size.y<.15:continue
				var k=str(id," ",other.get_meta("prop",other.get_parent().name)," ",other.global_position.snapped(Vector3.ONE*.01))
				if not problems.has(k):problems[k]=[deg,deg]
				problems[k][1]=deg
	print("FIT ",code," bodies ",count," doors ",level.doors.size()," hits ",problems.size()," pairs ",pairs.size())
	for k in problems:print("SWING ",k," ",problems[k])
	for k in pairs:print("PAIR ",k)
	state.quit_game()
