extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var path:="";var single:=false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):path=a.substr(6)
		if a=="--single":single=true
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	root.size=Vector2i(820,900)
	await process_frame
	var r=load("res://scripts/cases/field_hand_rig.gd").new()
	root.add_child(r)
	r.build()
	# Inspect actual weighted mesh positions in the tool frame (millimetres).
	r.camera.position=Vector3(.036,-.108,.56)
	r.camera.size=.342
	for kind in ["lift_tape","tweezers","sample","print"]:
		r.equip(kind)
		for i in ([0,1,2,3,4] if kind=="lift_tape" else [0,1]):
			r.pose(1.,0.,0.,Vector2.ZERO,.77)
			if i>0:
				r.hand.transform=Transform3D(Basis(Vector3.UP,[0.,-1.3,1.48,3.14,.55][i]),Vector3.ZERO)*r.hand.transform
			for j in 4:await process_frame
			if i==0:fit(r)
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg(path.path_join(kind+str(i)+".jpg"),.97)
		if single:break
	print("POSE OK")
	quit()
func fit(r):
	var ar=r.MESH.surface_get_arrays(0)
	var tr:=[]
	var points:=[[],[],[],[],[],[]]
	r.skeleton.force_update_all_bone_transforms()
	for i in 16:
		tr.append(r.handle.transform.affine_inverse()*r.skeleton.get_bone_global_pose(i)*r.skeleton.get_bone_global_rest(i).affine_inverse())
	for i in ar[0].size():
		var bone:int=ar[10][4*i]
		if bone==0:continue
		var p:=Vector3.ZERO
		for j in 4:p+=(tr[ar[10][4*i+j]]*ar[0][i])*ar[11][4*i+j]
		points[1+(bone-1)/3].append(p*1000.)
	var brief:=[]
	for f in range(1,6):
		var closest:=999.
		var meet:=Vector3.ZERO
		var inside:=0
		for p:Vector3 in points[f]:
			var d:float
			if r.kind=="lift_tape":d=Vector3(maxf(absf(p.x)-16,0),maxf(absf(p.y)-27,0),absf(p.z)).length()-.36
			elif r.kind=="tweezers":d=Vector3(maxf(absf(p.x)-maxf(1.,1.+(11.+p.y)*.058),0),maxf(-p.y-39.,0),maxf(absf(p.z)-4,0)).length()
			else:d=Vector2(p.x,p.z).length()-r.grip_radius if p.y>-43. else 999.
			if d<closest:closest=d;meet=p
			if d<0:inside+=1
		brief.append(str(snappedf(closest,.1)," ",meet.snapped(Vector3.ONE*.1)," n",inside))
	print("FIT ",r.kind," ",brief)
