extends Node
## External Windows check. Controlled geometry, production spatial emitter.
func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	run.call_deferred()

func run():
	for k in 5: await get_tree().process_frame
	var gs=get_node("/root/GameState")
	var room=Node3D.new()
	get_tree().root.add_child(room)
	var cam=Camera3D.new()
	room.add_child(cam)
	cam.global_position=Vector3(0,1.6,900)
	cam.make_current()
	var p=load("res://scripts/events/occluded_audio.gd").new()
	p.volume_db=-12.0
	room.add_child(p)
	p.global_position=cam.global_position+Vector3.FORWARD*6.0
	var checks=[]
	var wall=StaticBody3D.new()
	var door=AnimatableBody3D.new()
	door.sync_to_physics=false
	for block in [wall,door]:
		room.add_child(block)
		var col=CollisionShape3D.new()
		col.shape=BoxShape3D.new()
		col.shape.size=Vector3(3,3,.12)
		block.add_child(col)
		block.global_position=Vector3(8,1.6,897)
	for x in [8.0,1.52,0.0,8.0]:
		door.global_position.x=x
		if checks.size()==3:wall.global_position.x=0
		for k in 4:await get_tree().physics_frame
		p.prime_occlusion()
		print("COVERAGE ",p._occ," volume ",p.volume_db," cutoff ",p.attenuation_filter_cutoff_hz)
		checks.append(p._occ)
	var ok=checks[0]==0 and checks[1]>0 and checks[1]<checks[2] and checks[2]<checks[3] and absf(checks[3]-1)<.01
	print("OCCLUSION PASS" if ok else "OCCLUSION FAIL")
	room.queue_free()
	gs.quit_game(0 if ok else 1)
