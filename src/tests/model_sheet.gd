extends Node3D
## Vývojářský nástroj: vyrenderuje přehledové listy modelů (každý model ze 2 stran).
## godot --path src res://tests/model_sheet.tscn -- --dir=/tmp/model_preview --out=/tmp/sheets [--only=a,b]
## Načítá .obj z náhledového generátoru (assets-raw/blender/tools/preview_models.py)
## nebo .glb ze src/assets/models (--dir=glb).

const TILE := Vector2i(480, 400)
const COLS := 4

var cam: Camera3D
var label: Label
var holder: Node3D


func _ready() -> void:
	var dir := "/tmp/model_preview"
	var out := "/tmp/sheets"
	var only := PackedStringArray()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dir="):
			dir = a.substr(6)
		elif a.begins_with("--out="):
			out = a.substr(6)
		elif a.begins_with("--only="):
			only = a.substr(7).split(",")
	DirAccess.make_dir_recursive_absolute(out)
	get_window().size = TILE
	_setup()
	var names := []
	if dir == "glb":
		for f in DirAccess.get_files_at("res://assets/models"):
			if f.ends_with(".glb"):
				names.append(f.get_basename())
	else:
		for f in DirAccess.get_files_at(dir):
			if f.ends_with(".obj"):
				names.append(f.get_basename())
	names.sort()
	if not only.is_empty():
		names = names.filter(func(n): return n in only)
	var per_sheet := 12
	var sheet_i := 0
	var i := 0
	while i < names.size():
		var chunk: Array = names.slice(i, i + per_sheet)
		var rows := int(ceil(chunk.size() * 2.0 / COLS))
		var img := Image.create(TILE.x * COLS, TILE.y * rows, false, Image.FORMAT_RGB8)
		var t := 0
		for n in chunk:
			for view in 2:
				var tile := await _render(dir, n, view)
				img.blit_rect(tile, Rect2i(Vector2i.ZERO, TILE), Vector2i((t % COLS) * TILE.x, (t / COLS) * TILE.y))
				t += 1
		img.save_png("%s/sheet_%02d.png" % [out, sheet_i])
		print("SHEET ", sheet_i, " ", chunk)
		sheet_i += 1
		i += per_sheet
	get_tree().quit()


func _setup() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.22, 0.23, 0.25)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.6, 0.62, 0.65)
	env.ambient_light_energy = 0.5
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ssao_enabled = true
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.light_energy = 1.6
	sun.shadow_enabled = true
	sun.rotation_degrees = Vector3(-50, 35, 0)
	add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.light_energy = 0.5
	fill.rotation_degrees = Vector3(-20, -140, 0)
	add_child(fill)
	var floor_m := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(40, 40)
	floor_m.mesh = pm
	floor_m.material_override = Mats.solid(Color(0.35, 0.35, 0.36), 0.9)
	add_child(floor_m)
	cam = Camera3D.new()
	cam.fov = 40
	add_child(cam)
	cam.current = true
	var cl := CanvasLayer.new()
	add_child(cl)
	label = Label.new()
	label.position = Vector2(8, 6)
	label.add_theme_font_size_override("font_size", 26)
	label.add_theme_color_override("font_color", Color(1, 1, 0.6))
	cl.add_child(label)


func _render(dir: String, n: String, view: int) -> Image:
	if holder:
		holder.queue_free()
		await get_tree().process_frame
	holder = Node3D.new()
	add_child(holder)
	if dir == "glb":
		Props.spawn(holder, n, Vector3.ZERO, 0.0, false)
	else:
		_load_obj(holder, dir + "/" + n + ".obj")
	var aabb := _aabb(holder)
	var c := aabb.get_center()
	var r: float = max(aabb.size.length() * 0.5, 0.05)
	var dist := r / sin(deg_to_rad(cam.fov * 0.5)) * 1.05
	var yaw := deg_to_rad(35.0 if view == 0 else 215.0)
	var dirv := Vector3(sin(yaw), 0.55, cos(yaw)).normalized()
	# lehce zespodu pro stropní věci
	if aabb.end.y <= 0.05:
		dirv.y = -0.5
		dirv = dirv.normalized()
	cam.position = c + dirv * dist
	cam.look_at(c)
	label.text = "%s  (%s)" % [n, "zepředu" if view == 0 else "zezadu"]
	for k in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	return get_viewport().get_texture().get_image()


func _aabb(n: Node) -> AABB:
	var out := AABB()
	var first := true
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var a: AABB = (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb()
		out = a if first else out.merge(a)
		first = false
	return out


func _load_obj(parent: Node3D, path: String) -> void:
	var verts := PackedVector3Array()
	var by_mat := {}
	var mat := ""
	var f := FileAccess.open(path, FileAccess.READ)
	while not f.eof_reached():
		var line := f.get_line()
		if line.begins_with("v "):
			var p := line.split(" ", false)
			verts.append(Vector3(float(p[1]), float(p[2]), float(p[3])))
		elif line.begins_with("usemtl "):
			mat = line.substr(7)
			if not by_mat.has(mat):
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				by_mat[mat] = st
		elif line.begins_with("f "):
			var p := line.split(" ", false)
			var st: SurfaceTool = by_mat[mat]
			var ids := []
			for k in range(1, p.size()):
				ids.append(int(p[k]) - 1)
			var a := verts[ids[0]]
			for k in range(1, ids.size() - 1):
				var b := verts[ids[k]]
				var cc := verts[ids[k + 1]]
				var nrm := (b - a).cross(cc - a).normalized()
				# Godot: trojúhelníky po směru hodinových ručiček = přední strana
				st.set_normal(nrm); st.add_vertex(a)
				st.set_normal(nrm); st.add_vertex(cc)
				st.set_normal(nrm); st.add_vertex(b)
	for m in by_mat:
		var st: SurfaceTool = by_mat[m]
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		var mm: Material = Props.material_for(m)
		if mm == null:
			mm = Mats.solid(Color(1, 0, 1))
		mi.material_override = mm
		parent.add_child(mi)
