class_name Geo
extends RefCounted
## Pomocné funkce pro skládání geometrie z primitiv (kvádry, válce, popisky, světla).

const SIGN_FONT := "res://assets/fonts/LiberationSansNarrow-Bold.ttf"
static var _meshes := {}


static func box_mesh(size: Vector3) -> BoxMesh:
	var k := "b|%.6f|%.6f|%.6f" % [size.x, size.y, size.z]
	if not _meshes.has(k):
		var m := BoxMesh.new()
		m.size = size
		_meshes[k] = m
	return _meshes[k]


static func cyl_mesh(r_top: float, r_bot: float, h: float, sides: int = 14) -> CylinderMesh:
	var k := "c|%.6f|%.6f|%.6f|%d" % [r_top, r_bot, h, sides]
	if not _meshes.has(k):
		var m := CylinderMesh.new()
		m.top_radius = r_top
		m.bottom_radius = r_bot
		m.height = h
		m.radial_segments = sides
		m.rings = 1
		_meshes[k] = m
	return _meshes[k]


static func torus_mesh(inner: float, outer: float) -> TorusMesh:
	var k := "t|%.6f|%.6f" % [inner, outer]
	if not _meshes.has(k):
		var m := TorusMesh.new()
		m.inner_radius = inner
		m.outer_radius = outer
		m.rings = 16
		m.ring_segments = 8
		_meshes[k] = m
	return _meshes[k]


static func node(parent: Node, pos: Vector3 = Vector3.ZERO, rot_y: float = 0.0, nname: String = "") -> Node3D:
	var n := Node3D.new()
	if nname != "":
		n.name = nname
	n.position = pos
	n.rotation_degrees.y = rot_y
	parent.add_child(n)
	return n


static func mesh(parent: Node, m: Mesh, mat: Material, pos: Vector3 = Vector3.ZERO, rot: Vector3 = Vector3.ZERO, shadows: bool = true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot
	if not shadows:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


static func box(parent: Node, size: Vector3, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO, shadows: bool = true) -> MeshInstance3D:
	return mesh(parent, box_mesh(size), mat, pos, rot, shadows)


static func cyl(parent: Node, r: float, h: float, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO, sides: int = 14, r_bot: float = -1.0) -> MeshInstance3D:
	return mesh(parent, cyl_mesh(r, r if r_bot < 0.0 else r_bot, h, sides), mat, pos, rot)


static func torus(parent: Node, inner: float, outer: float, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	return mesh(parent, torus_mesh(inner, outer), mat, pos, rot)


## Kvádr s kolizí (statické těleso).
static func solid_box(parent: Node, size: Vector3, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := box(parent, size, pos, mat, rot)
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	sb.add_child(cs)
	mi.add_child(sb)
	return mi


static func collider(parent: Node, size: Vector3, pos: Vector3, rot: Vector3 = Vector3.ZERO, layer: int = 1, shape: BoxShape3D = null) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.position = pos
	sb.rotation_degrees = rot
	sb.collision_layer = layer
	sb.collision_mask = 0
	var cs := CollisionShape3D.new()
	if shape == null:
		shape = BoxShape3D.new()
		shape.size = size
	cs.shape = shape
	sb.add_child(cs)
	parent.add_child(sb)
	return sb


static func label(parent: Node, text: String, pos: Vector3, rot: Vector3 = Vector3.ZERO, font_size: int = 64, pixel: float = 0.0022, color: Color = Color(0.08, 0.08, 0.08), font_path: String = SIGN_FONT) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font = load(font_path)
	l.font_size = font_size
	l.pixel_size = pixel
	l.modulate = color
	l.outline_size = 0
	l.shaded = true
	l.double_sided = false
	l.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	l.position = pos
	l.rotation_degrees = rot
	parent.add_child(l)
	return l


## Cedulka: rámeček + podkladová deska + šroubky + text. Text se vždy zmenší tak,
## aby se vešel do desky (nikdy nepřesahuje okraj). Text míří do +Z lokálně.
static func sign_plate(parent: Node, text: String, pos: Vector3, rot_y: float, width: float = 1.0, height: float = 0.22, bg: Color = Color(0.82, 0.82, 0.78), fg: Color = Color(0.1, 0.12, 0.12), font_size: int = 72) -> Node3D:
	var n := node(parent, pos, rot_y)
	var frame_c := bg.darkened(0.45)
	# zadní rámeček (o 1,2 cm větší) a deska
	box(n, Vector3(width + 0.024, height + 0.024, 0.012), Vector3(0, 0, -0.004), Mats.solid(frame_c, 0.45, 0.4))
	box(n, Vector3(width, height, 0.014), Vector3(0, 0, 0.002), Mats.sign_face(bg))
	# šroubky v rozích
	var sm := Mats.chrome()
	for sx in [-1.0, 1.0]:
		for sy in ([0.0] if height < 0.16 else [-1.0, 1.0]):
			var sp := Vector3(sx * (width * 0.5 - 0.022), sy * (height * 0.5 - 0.022), 0.0095)
			cyl(n, 0.006, 0.004, sp, sm, Vector3(90, 0, 0), 8)
	# text – přizpůsobit velikost
	var margin := 0.045 if height >= 0.16 else 0.03
	var px := fit_pixel(text, font_size, width - 2.0 * margin - 0.03, height - 2.0 * 0.025, 0.0022)
	label(n, text, Vector3(0, 0, 0.0105), Vector3.ZERO, font_size, px, fg)
	return n


## Velikost pixelu textu tak, aby se text vešel do max_w × max_h metrů.
static func fit_pixel(text: String, font_size: int, max_w: float, max_h: float, pixel: float, font_path: String = SIGN_FONT) -> float:
	var f: Font = load(font_path)
	var sz := f.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
	var px := pixel
	if sz.x * px > max_w:
		px = max_w / sz.x
	if sz.y * px > max_h:
		px = max_h / sz.y
	return px


static func decal(parent: Node, file: String, pos: Vector3, size: Vector3, rot: Vector3 = Vector3.ZERO, modulate: Color = Color.WHITE, fade:=.3) -> Decal:
	if parent.has_meta("detail_cells"):
		parent.get_meta("detail_cells").plan(file,Transform3D(Basis.from_euler(rot*PI/180.),pos),size,modulate,fade)
		return null
	var d := Decal.new()
	d.texture_albedo = Mats.tex(file)
	d.size = size
	d.position = pos
	d.rotation_degrees = rot
	d.modulate = modulate
	d.albedo_mix = 1.0
	d.upper_fade = fade
	d.lower_fade = fade
	d.cull_mask = 1
	d.distance_fade_enabled = true
	d.distance_fade_begin = 16.0
	d.distance_fade_length = 6.0
	parent.add_child(d)
	return d


## Decal na stěnu: normal = směr ze zdi do místnosti.
static func wall_decal(parent: Node, file: String, pos: Vector3, normal: Vector3, w: float, h: float, modulate: Color = Color.WHITE, thickness:=.3) -> Decal:
	# Decal promítá podél své lokální -Y. Natočíme ho tak, aby +Y mířilo ze zdi.
	var up := normal.normalized()
	var fwd := Vector3.UP
	var right := up.cross(fwd).normalized()
	fwd = right.cross(up).normalized()
	var basis:=Basis(right,up,fwd)
	if parent.has_meta("detail_cells"):
		parent.get_meta("detail_cells").plan(file,Transform3D(basis,pos),Vector3(w,thickness,h),modulate,.3)
		return null
	var d:=decal(parent,file,pos,Vector3(w,thickness,h),Vector3.ZERO,modulate)
	d.basis=basis
	return d


static func omni(parent: Node, pos: Vector3, color: Color, energy: float, rng: float, shadow: bool = false) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = color
	l.light_energy = energy
	l.omni_range = rng
	l.omni_attenuation = 1.2
	l.shadow_enabled = shadow
	l.light_volumetric_fog_energy = 0.6
	# interiors: a lamp further than this is behind walls anyway; fading it keeps
	# the light count per cluster low without a visible change
	l.distance_fade_enabled = true
	l.distance_fade_begin = 24.0
	l.distance_fade_length = 6.0
	l.distance_fade_shadow = 14.0
	parent.add_child(l)
	return l


## Volný list papíru ležící na zemi / stole.
static func paper(parent: Node, pos: Vector3, rot_y: float, file: String = "paper_a.png", s: float = 0.22) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = Vector2(s, s * 1.33)
	var mi := mesh(parent, q, Mats.cutout(file), pos, Vector3(-90, rot_y, 0), false)
	return mi
