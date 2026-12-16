extends Node
## Generate the inventory contact sheet from the in-game geometry on an
## isolated desktop. Run tests/kit_plates.tscn -- --data-dir=... --dest=...
const Finishes:=preload("res://scripts/cases/kit_finishes.gd")
const Rig:=preload("res://scripts/cases/field_hand_rig.gd")
const Terminal:=preload("res://scripts/cases/field_terminal_shell.gd")
const TILE:=224
var view:=SubViewport.new()
var camera:=Camera3D.new()
var output:=""
var sheet:=Image.create(TILE*6,TILE*5,false,Image.FORMAT_RGBA8)

func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--dest="):output=arg.trim_prefix("--dest=")
	if DataDir.is_default() or output.is_empty() or DisplayServer.get_name()=="headless":
		get_tree().quit(2)
		return
	view.own_world_3d=true
	view.size=Vector2i(TILE,TILE)*3
	view.transparent_bg=true
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	view.msaa_3d=Viewport.MSAA_4X
	add_child(view)
	view.add_child(camera)
	camera.current=true
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.environment=Environment.new()
	camera.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color=Color("#f8f2ea")
	camera.environment.ambient_light_energy=0.56
	for key:Array in [[Vector3(-.2,.9,.51),1.65,"#fff4e0"],[Vector3(1.,.04,.94),0.90,"#c4e7ff"],[Vector3(.34,.9,-.35),1.26,"#c2fffb"],[Vector3(-.07,-.32,.93),.61,"#e8efff"]]:
		var light:=DirectionalLight3D.new()
		view.add_child(light)
		light.look_at(-key[0])
		light.light_energy=key[1]
		light.light_color=Color(key[2])
	for i in 6:
		await photograph(i)
	print("Plates saved ",sheet.save_png(output.path_join("skin_plates.png")))
	get_tree().quit()

func photograph(i:int) -> void:
	var kind:String=Finishes.IDS[i]
	var root:=Geo.node(view)
	if Rig.SOLIDS.has(kind):
		root.add_child(Rig.SOLIDS[kind].instantiate())
	else:
		Rig.TOOLS.tool_body(root,kind)
	root.rotation_degrees=Vector3(12,-17,-39 if i==0 else -44)
	if i==3:root.rotation_degrees=Vector3(11,158,4)
	if i==4:root.rotation_degrees=Vector3(12,9,-45)
	var bounds:=AABB()
	var first:=true
	for mesh:MeshInstance3D in root.find_children("*","MeshInstance3D",true,false):
		var box:=mesh.global_transform*mesh.get_aabb()
		bounds=box if first else bounds.merge(box)
		first=false
	camera.position=bounds.get_center()+Vector3.BACK
	camera.size=maxf(bounds.size.x,bounds.size.y)*1.045
	for row in 5:
		var variant:String=Finishes.SKINS[row]
		Finishes.fit(root,kind,variant)
		if root.get_meta("finish_id","")!=variant:get_tree().quit(3)
		await RenderingServer.frame_post_draw
		var icon:=view.get_texture().get_image()
		icon.convert(Image.FORMAT_RGBA8)
		icon.fix_alpha_edges()
		icon.resize(TILE,TILE,Image.INTERPOLATE_LANCZOS)
		assert(icon.get_used_rect().size.length()>90)
		sheet.blit_rect(icon,Rect2i(Vector2i.ZERO,icon.get_size()),Vector2i(i,row)*TILE)
	print(kind," framed ",bounds)
	root.free()