extends Node
## A visual index of source models, in atlas-0.18 order, rendered in isolation.
## This does not measure live scene fit or prove a model is used.
const TILE:=224
var view:=SubViewport.new()
var camera:=Camera3D.new()
var output:=""
var sheet:=Image.create(TILE*6,TILE*6,false,Image.FORMAT_RGBA8)
var label:=Label.new()

func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--dest="):output=arg.trim_prefix("--dest=")
	if DataDir.is_default() or output.is_empty() or DisplayServer.get_name()=="headless":
		get_tree().quit(2)
		return
	var source:=FileAccess.open(ProjectSettings.globalize_path("res://../docs/atlas-0.18/data/models.csv"),FileAccess.READ)
	if not source:
		get_tree().quit(2)
		return
	view.own_world_3d=true
	view.size=Vector2i(TILE,TILE)*2
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	view.msaa_3d=Viewport.MSAA_4X
	add_child(view)
	view.add_child(camera)
	camera.current=true
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.environment=Environment.new()
	camera.environment.background_mode=Environment.BG_COLOR
	camera.environment.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	camera.environment.tonemap_exposure=.54
	camera.environment.background_color=Color("#283739")
	camera.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color=Color("#f8f2ea")
	camera.environment.ambient_light_energy=0.56
	for key:Array in [[Vector3(-.2,.9,.51),1.65,"#fff4e0"],[Vector3(1.,.04,.94),0.90,"#c4e7ff"],[Vector3(.34,.9,-.35),1.26,"#c2fffb"],[Vector3(-.07,-.32,.93),.61,"#e8efff"]]:
		var light:=DirectionalLight3D.new()
		view.add_child(light)
		light.look_at(-key[0])
		light.light_energy=key[1]
		light.light_color=Color(key[2])
	view.add_child(label)
	label.position=Vector2(12,390)
	label.size=Vector2(426,53)
	label.add_theme_font_override("font",preload("res://assets/fonts/LiberationSansNarrow-Bold.ttf"))
	label.add_theme_font_size_override("font_size",29)
	label.add_theme_color_override("font_color",Color("#ffeed6"))
	label.add_theme_constant_override("outline_size",6)
	label.add_theme_color_override("font_outline_color",Color("#071215"))
	source.get_csv_line()
	var count:=0
	while not source.eof_reached():
		var row:=source.get_csv_line()
		if row.size()<4:continue
		var path:=row[1].replace("src/","res://")
		label.text="%03d   %s"%[int(row[0]),path.get_file().get_basename()]
		label.add_theme_font_size_override("font_size",27 if label.text.length()<28 else 22)
		var holder:=Node3D.new()
		view.add_child(holder)
		var resource=load(path)
		if resource is PackedScene:
			holder.add_child(resource.instantiate())
		elif resource is Mesh:
			var model:=MeshInstance3D.new()
			model.mesh=resource
			holder.add_child(model)
			var mat:=StandardMaterial3D.new()
			mat.albedo_color=Color("#dec2aa")
			model.material_override=mat
		else:push_warning("No visible mesh for "+path)
		var first:=true
		var box:=AABB()
		for item:MeshInstance3D in holder.find_children("*","MeshInstance3D",true,false):
			var part:=item.global_transform*item.get_aabb()
			box=part if first else box.merge(part)
			first=false
		var centre:=box.get_center()
		var diagonal:=maxf(.1,box.size.length())
		camera.position=centre+Vector3(.6,.54,1.)*diagonal
		camera.far=diagonal*4.
		camera.near=.001
		camera.look_at(centre)
		var screenbox:=camera.global_transform.affine_inverse()*box
		camera.size=maxf(.01,maxf(screenbox.size.x,screenbox.size.y)*1.18)
		camera.position-=camera.basis.y*.041*camera.size
		if count%36==0:sheet.fill(Color("#152021"))
		await RenderingServer.frame_post_draw
		var icon:=view.get_texture().get_image()
		icon.convert(Image.FORMAT_RGBA8)
		icon.resize(TILE,TILE,Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(icon,Rect2i(Vector2i.ZERO,icon.get_size()),Vector2i(count%6,(count/6)%6)*TILE)
		if count%36==35 or count==188:
			var crop:=sheet.get_region(Rect2i(0,0,sheet.get_width(),2*TILE)) if count==188 else sheet
			crop.save_jpg(output.path_join("models-%02d.jpg"%(count/36+1)),.93)
		holder.free()
		count+=1
	print("MODELS rendered ",count)
	get_tree().quit(0 if count==189 else 2)