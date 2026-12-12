extends Node
## Generate catalogue thumbnails from the same models used by the first-person hand.
const MODELS := preload("res://scripts/cases/field_hand_rig.gd")
const TOOLS := preload("res://scripts/cases/pavilion_fittings.gd")

func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--icons="):
			render.call_deferred(arg.trim_prefix("--icons="))

func render(folder: String) -> void:
	var view := SubViewport.new()
	view.size = Vector2i(320, 320)
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	var studio := Node3D.new()
	view.add_child(studio)
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.9
	world.environment = env
	studio.add_child(world)
	for direction: Vector3 in [Vector3(-1,2,3), Vector3(2,1,-1)]:
		var light := DirectionalLight3D.new()
		studio.add_child(light)
		light.look_at_from_position(direction, Vector3.ZERO)
		light.light_energy = 1.4
	var cam := Camera3D.new()
	studio.add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.near = 0.001
	cam.far = 8.0
	for kind: String in ["torch","sample","print","camera","tweezers","lift_tape"]:
		var stand := Node3D.new()
		studio.add_child(stand)
		if MODELS.SOLIDS.has(kind):
			stand.add_child(MODELS.SOLIDS[kind].instantiate())
		else:
			TOOLS.tool_body(stand,kind)
		stand.rotation_degrees = Vector3(12,-10,-48)
		if kind=="torch":stand.rotation_degrees=Vector3(27,-8,-57)
		if kind=="camera":stand.rotation_degrees=Vector3(9,156,-8)
		var bounds := AABB()
		var first := true
		for mesh: MeshInstance3D in stand.find_children("*","MeshInstance3D",true,false):
			if not mesh.is_visible_in_tree() or mesh.mesh==null:continue
			var box := mesh.global_transform * mesh.get_aabb()
			bounds = box if first else bounds.merge(box)
			first = false
		assert(not first)
		var centre := bounds.get_center()
		cam.look_at_from_position(centre+Vector3(.32,.23,1.0),centre,Vector3.UP)
		cam.size = bounds.size.length()*1.04
		for i in 12:await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var img := view.get_texture().get_image()
		var used := img.get_used_rect()
		assert(used.has_area())
		img = img.get_region(used)
		var factor := 146.0 / maxf(img.get_width(),img.get_height())
		img.resize(maxi(1,roundi(img.get_width()*factor)),maxi(1,roundi(img.get_height()*factor)),Image.INTERPOLATE_LANCZOS)
		var icon := Image.create_empty(160,160,false,Image.FORMAT_RGBA8)
		img.convert(Image.FORMAT_RGBA8)
		icon.blit_rect(img,Rect2i(Vector2i.ZERO,img.get_size()),(icon.get_size()-img.get_size())/2)
		if icon.save_png(folder.path_join(kind+".png"))!=OK:
			get_tree().quit(1)
			return
		stand.free()
		print("ICON ",kind," ",used)
	get_tree().quit()
