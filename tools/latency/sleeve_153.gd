extends Node
## Full frustum clip of the actual open rear cross-section of the coat.
func _ready() -> void:run.call_deferred()

func clipped(polygon:PackedVector3Array, normal:Vector3, bias:float)->PackedVector3Array:
	var result:=PackedVector3Array()
	if polygon.is_empty():return result
	var previous:=polygon[-1]
	var a:=normal.dot(previous)+bias
	for point in polygon:
		var b:=normal.dot(point)+bias
		if (a>=0.0)!=(b>=0.0):
			result.append(previous.lerp(point,a/(a-b)))
		if b>=0.0:result.append(point)
		previous=point
		a=b
	return result

func run()->void:
	var player=load("res://scripts/player/player.gd").new()
	add_child(player)
	player.controls_enabled=true
	player.set_physics_process(false)
	player.cam.current=true
	var grip=load("res://scripts/cases/field_grip_view.gd").new()
	player.cam.add_child(grip)
	grip.setup(player.cam,"torch",player)
	grip.set_process(false)
	var ring:=PackedVector3Array()
	for node in grip.rig.hand.get_children():
		if node is MeshInstance3D:
			for vertex:Vector3 in node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				if vertex.y< -.575:ring.append(vertex)
	var failures:=0
	if ring.size()<16:failures+=1
	var checks:=0
	for kind in ["torch","camera","sample","print","lift_tape","tweezers","key","handset","cassette","folio","photo"]:
		grip.change_tool(kind)
		for fov:float in [60.,75.,100.]:
			player.cam.fov=fov
			for i in 25:
				grip._process(1.0/60.0)
				var transformed:=PackedVector3Array()
				var joint:=Vector3(.01317,-.26344,.05642)
				var upper:Basis=grip.rig.coat.get_shader_parameter("upper")
				for vertex in ring:
					var v:Vector3=joint+upper*(vertex-joint)
					transformed.append(grip.rig.hand.transform*grip.rig.sleeve.transform*v)
				var y:=tan(deg_to_rad(fov*.5))
				for aspect:float in [4.0/3.0,16.0/9.0,21.0/9.0]:
					var x:=y*aspect
					var remain:=clipped(transformed,Vector3.FORWARD,-.012)
					for n in [Vector3(1,0,-x),Vector3(-1,0,-x),Vector3(0,1,-y),Vector3(0,-1,-y)]:
						remain=clipped(remain,n,0)
					checks+=1
					if not remain.is_empty():
						if failures<8:print("VISIBLE CUFF ",kind," ",fov," ",aspect," ",i)
						failures+=1
	print("SLEEVE ",checks," poses, ",ring.size()," actual vertices, ",failures," failures")
	player.queue_free()
	await get_tree().process_frame
	get_node("/root/GameState").quit_game(1 if failures else 0)
