extends Node
## Offline QA. Capture a full orbit of each resource, index identical to portfolio.gd.
var path: String
var box: SubViewport
var camera: Camera3D
func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	run.call_deferred()

func run():
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):path=a.substr(6)
	if path.is_empty():return
	for i in 12:await get_tree().process_frame
	get_tree().current_scene.queue_free()
	await get_tree().process_frame
	box=SubViewport.new()
	box.own_world_3d=true
	box.size=Vector2i(784,618)
	box.msaa_3d=Viewport.MSAA_4X
	box.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	add_child(box)
	var studio:=WorldEnvironment.new()
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("#282c2e")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("#e6effc")
	env.ambient_light_energy=.69
	studio.environment=env
	box.add_child(studio)
	camera=Camera3D.new()
	box.add_child(camera)
	camera.current=true
	for i in 2:
		var lamp:=DirectionalLight3D.new()
		box.add_child(lamp)
		lamp.rotation_degrees=Vector3(-52 if i==0 else -24,-32 if i==0 else 128,0)
		lamp.light_color=Color("#ffe6c3" if i==0 else "#bfdcff")
		lamp.light_energy=2.16 if i==0 else 1.88
		lamp.shadow_enabled=i==0
		lamp.directional_shadow_max_distance=16.
	Engine.max_fps=30
	var id:=0
	var props=load("res://scripts/level/props.gd")
	var shop=load("res://scripts/cases/workshop.gd")
	for file in FileAccess.get_file_as_string(path.path_join("models.txt")).split("\n",false):
		id+=1
		var stock=load(file)
		var stage:=Node3D.new()
		box.add_child(stage)
		if stock is PackedScene:
			var model:Node3D=stock.instantiate()
			stage.add_child(model)
			if file.contains("/models/") and not file.contains("/field_equipment/"):props.remap_materials(model)
			if file.contains("w17_"):
				for m:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):m.set_surface_override_material(0,shop.material())
		elif stock is Mesh:
			var item:=MeshInstance3D.new()
			item.mesh=stock
			stage.add_child(item)
			if stock.has_meta("joints"):
				var skin:=StandardMaterial3D.new()
				skin.albedo_texture=stock.get_meta("diffuse")
				item.material_override=skin
		else:
			print("UNKNOWN ",file)
			stage.queue_free()
			continue
		var span:=AABB()
		var first:=true
		var stats:=[]
		for mesh:MeshInstance3D in stage.find_children("*","MeshInstance3D",true,false):
			if mesh.mesh==null:continue
			var rect:=mesh.global_transform*mesh.get_aabb()
			span=rect if first else span.merge(rect)
			first=false
			for i in mesh.mesh.get_surface_count():
				var raw:=mesh.mesh.surface_get_material(i)
				var mat:=mesh.get_active_material(i) as StandardMaterial3D
				var flag:int=mesh.mesh.surface_get_format(i)
				stats.append([str(mesh.name),i,raw.resource_name if raw else "",mat.resource_name if mat else "",mat.albedo_color.to_html() if mat else "",mat.albedo_texture.resource_path if mat and mat.albedo_texture else "",mat.normal_texture.resource_path if mat and mat.normal_texture else "",int(flag&Mesh.ARRAY_FORMAT_TANGENT!=0),int(flag&Mesh.ARRAY_FORMAT_TEX_UV!=0)])
		print("ASSET ",JSON.stringify([id,file,span.size,stats]))
		if first:stage.queue_free();continue
		var width:=maxf(span.size.length(),.004)
		var focus:=span.get_center()
		for j in 48:
			var theta:=TAU*float(j)/48.
			var tilt:=.39 if span.size.y>=width*.23 else .96
			var vec:=Vector3(sin(theta)*cos(tilt),sin(tilt),cos(theta)*cos(tilt))
			camera.set_orthogonal(width*1.04,width*.015,width*5.0)
			camera.position=focus+vec*width*1.9
			camera.look_at(focus)
			if j==0:
				for k in 2:await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			if box.get_texture().get_image().save_jpg(path.path_join("%03d-%02d.jpg"%[id,j]),.96)!=OK:
				push_error("Image write")
				get_tree().quit(4)
				return
		stage.queue_free()
	print("INVENTORY ",id)
	get_tree().root.get_node("GameState").quit_game()
