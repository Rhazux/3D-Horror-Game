extends Node
## Snapshot material assignments, instance counts and origin chains in a live export.
var out: String
var f: FileAccess
var serial := 0
var mark := ""
var seen: Dictionary = {}
func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):out=a.trim_prefix("--out=")
	if not out.is_empty() and Array(OS.get_cmdline_user_args()).any(func(x):return x.begins_with("--data-dir=")):
		run.call_deferred()

func source(node: Node) -> String:
	while node:
		if node.scene_file_path.ends_with(".glb"):return node.scene_file_path
		node=node.get_parent()
	return ""

func capture(root:Node, tag:String):
	mark=tag
	var counts:={}
	for a in root.find_children("*","GeometryInstance3D",true,false):
		var mesh:Mesh
		var amount:=1
		if a is MeshInstance3D:mesh=a.mesh
		elif a is MultiMeshInstance3D and a.multimesh:
			mesh=a.multimesh.mesh
			amount=a.multimesh.instance_count
		if not mesh:continue
		var origin:=source(a)
		var parent:String=str(a.get_parent().name)
		for j in mesh.get_surface_count():
			var m:Material=a.get_active_material(j) if a is MeshInstance3D else a.material_override
			if not m:m=mesh.surface_get_material(j)
			var albedo=""
			var normal=""
			var variant=""
			var name_=""
			if m:
				name_=m.resource_name
				if m is ShaderMaterial and m.shader:variant=m.shader.resource_path
				if m is BaseMaterial3D:
					if m.albedo_texture:albedo=m.albedo_texture.resource_path
					if m.normal_enabled and m.normal_texture:normal=m.normal_texture.resource_path
			var fmt=0
			if mesh is ArrayMesh:fmt=mesh.surface_get_format(j)
			var entry=JSON.stringify([tag,origin,mesh.resource_path.get_slice("::",0),parent if not parent.begins_with("@") else "",str(a.name) if not str(a.name).begins_with("@") else "",a.get_class(),mesh.get_class(),j,name_,variant,albedo,normal,fmt,a.is_visible_in_tree()])
			counts[entry]=counts.get(entry,0)+amount
	for k:String in counts:f.store_line(k.trim_suffix("]")+","+str(counts[k])+"]")
	f.flush()
	print("SNAPSHOT ",tag," ",counts.size())

func run():
	f=FileAccess.open(out.path_join("draw.jsonl"),FileAccess.WRITE)
	var gs=get_node("/root/GameState")
	gs.calibrated=true
	gs.set_preset(2)
	for i in 145:await get_tree().process_frame
	capture(get_tree().current_scene,"HQ")
	for code in OS.get_cmdline_user_args():
		if not code.begins_with("N"):continue
		var session=load("res://scripts/cases/case_session.gd")
		session.pending_case=load("res://scripts/cases/nc_generator.gd").from_code(code)
		get_tree().change_scene_to_file("res://scenes/case_game.tscn")
		var game
		for i in 2400:
			await get_tree().process_frame
			game=get_tree().current_scene
			if game and game.get("_ready_done") and game._intro.visible and not game._intro._locked:break
		game._intro._take()
		for i in 72:await get_tree().process_frame
		capture(game,code)
		gs.reading_case=false
		get_tree().paused=false
	f.close()
	print("SNAPSHOTS PASS")
	gs.quit_game()
