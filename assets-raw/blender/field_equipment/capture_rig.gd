extends SceneTree
# Export animation and the editable pieces in their local, unscaled palm coordinates.
func _initialize(): capture.call_deferred()
func capture():
	var dir=OS.get_cmdline_user_args()[0]
	var r=load("res://scripts/cases/field_hand_rig.gd").new()
	root.add_child(r)
	r.build()
	for n in ["diffuse","NRM","SPEC"]:
		r.MESH.get_meta(n).get_image().save_png(dir.path_join(n+".png"))
	var transforms:={}
	var clips={}
	for kind in ["sample","print","lift_tape","tweezers","torch","camera","key","handset","folio","cassette","photo","terminal"]:
		if kind=="terminal":r.setup_terminal()
		else:r.equip(kind)
		var frames=[]
		transforms[kind]=[]
		for frame in 61:
			var t=frame/30.
			var grip=smoothstep(.0,.32,t)*(1.-smoothstep(1.70,2.,t))
			var use=smoothstep(.48,.75,t)*(1.-smoothstep(1.26,1.56,t))
			if kind=="terminal":r.grip_terminal(grip)
			else:
				r.jaw_pressure=use
				r.action_age=t
				r.thumb_switch=use
				r.turning_key=true
				r.pose(grip,use,t,Vector2.ZERO,.76)
			var qs=[]
			for i in r.skeleton.get_bone_count():
				var q=r.skeleton.get_bone_pose_rotation(i)
				qs.append([q.w,q.x,q.y,q.z])
			frames.append(qs)
			transforms[kind].append([matrix(r.hand.transform),matrix(r.handle.transform)])
		clips[kind]=frames
		if kind in ["sample","print","lift_tape","tweezers"]:
			var scene=Node3D.new()
			root.add_child(scene)
			var copy=r.tool_root.duplicate()
			scene.add_child(copy)
			var doc=GLTFDocument.new()
			var state=GLTFState.new()
			assert(doc.append_from_scene(scene,state)==OK)
			assert(doc.write_to_filesystem(state,dir.path_join(kind+".glb"))==OK)
			scene.free()
	var cloth=Node3D.new()
	root.add_child(cloth)
	for m in r.hand.get_children():
		if m is MeshInstance3D:cloth.add_child(m.duplicate())
	var coat=GLTFDocument.new()
	var state=GLTFState.new()
	assert(coat.append_from_scene(cloth,state)==OK)
	assert(coat.write_to_filesystem(state,dir.path_join("cuff.glb"))==OK)
	var transforms_file=FileAccess.open(dir.path_join("placement.json"),FileAccess.WRITE)
	transforms_file.store_string(JSON.stringify(transforms))
	transforms_file.close()
	var file=FileAccess.open(dir.path_join("poses.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(clips))
	file.close()
	print("EXPORTED ",clips.keys())
	quit()

func matrix(t:Transform3D)->Array:
	var b=t.basis
	return [[b.x.x,b.y.x,b.z.x,t.origin.x],[b.x.y,b.y.y,b.z.y,t.origin.y],[b.x.z,b.y.z,b.z.z,t.origin.z],[0,0,0,1]]
