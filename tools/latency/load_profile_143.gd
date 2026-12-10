extends SceneTree
func _initialize():
	call_deferred("run")
var last:=0
var stage:=""
var samples:={}
func log_step(_value:float,label:String):
	var now:=Time.get_ticks_usec()
	if stage!="":samples[stage]=samples.get(stage,0)+roundi((now-last)*.001)
	stage=label
	last=now
func run():
	var gen=load("res://scripts/cases/nc_generator.gd")
	for code in ["N213-AD4CK-A","N313-AD885-A","N413-AED43-A","N213-AD4CK-A"]:
		var level=load("res://scripts/cases/case_level.gd").new()
		var c=gen.from_code(code)
		level.setup_case(c)
		root.add_child(level)
		last=Time.get_ticks_usec()
		stage=""
		samples={}
		var start=last
		await level.build_async(log_step)
		print("LOAD ",code," ",roundi((Time.get_ticks_usec()-start)*.001)," ",samples," ",level.batch_stats)
		var labels=level.find_children("*","Label3D",true,false)
		var meshes=level.find_children("*","MeshInstance3D",true,false)
		var remain:=0
		var mats:={}
		var triangles:=0
		var repeated:={}
		for mesh:MeshInstance3D in meshes:
			if not mesh.mesh:continue
			remain+=1
			for i in mesh.mesh.get_surface_count():
				var material=mesh.get_active_material(i)
				if material:mats[material]=true
				var surface:Array=mesh.mesh.surface_get_arrays(i)
				if surface[Mesh.ARRAY_INDEX]!=null:triangles+=surface[Mesh.ARRAY_INDEX].size()/3
				elif surface[Mesh.ARRAY_VERTEX]!=null:triangles+=surface[Mesh.ARRAY_VERTEX].size()/3
			repeated[mesh.mesh]=int(repeated.get(mesh.mesh,0))+1
		var mm_count:=0
		for node: MultiMeshInstance3D in level.find_children("*","MultiMeshInstance3D",true,false):
			var mm:=node.multimesh
			if not mm or not mm.mesh:continue
			mm_count+=mm.instance_count
			for sid in mm.mesh.get_surface_count():
				var data=mm.mesh.surface_get_arrays(sid)
				triangles+=mm.instance_count*(data[Mesh.ARRAY_INDEX].size()/3 if data[Mesh.ARRAY_INDEX]!=null else data[Mesh.ARRAY_VERTEX].size()/3)
		print("MM ",mm_count)
		print("SCENE ",code," labels ",labels.size()," liveMeshes ",remain," materials ",mats.size()," triangles ",triangles," groups_8 ",repeated.values().filter(func(n):return n>=8).size())
		level.queue_free()
		await process_frame
		await process_frame
	quit()
