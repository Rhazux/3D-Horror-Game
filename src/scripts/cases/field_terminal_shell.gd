extends SubViewportContainer
## Camera-space grip rendered once per viewport size. The native Control above it
## shares the same design rectangle, independent of world resolution or geometry.
const FRAME := Vector2(1920,1140)
var surface := SubViewport.new()
var parts := Node3D.new()
var camera := Camera3D.new()
var materials := {}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	stretch = false
	surface.own_world_3d = true
	surface.transparent_bg = true
	surface.msaa_3d = Viewport.MSAA_2X
	surface.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(surface)
	surface.add_child(parts)
	parts.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = FRAME.y / 1000.0
	camera.position.z = 2.0
	camera.current = true
	var light := DirectionalLight3D.new()
	parts.add_child(light)
	light.rotation_degrees = Vector3(-30,-25,0)
	light.light_energy = 1.65
	var fill := DirectionalLight3D.new()
	parts.add_child(fill)
	fill.rotation_degrees = Vector3(15,55,0)
	fill.light_energy = 0.65
	housing(Vector3.ZERO,Vector3(1.79,1.055,.052),.036,"#38413e")
	box(Vector3(0,0,.028),Vector3(1.737,1.016,.016),"#101817")
	for side: int in [-1,1]:
		for end: int in [-1,1]:
			housing(Vector3(side*.865,end*.489,.015),Vector3(.098,.088,.084),.014,"#222928")
			segment(Vector3(side*.862,end*.483,.053),Vector3(side*.862,end*.483,.059),.009,"#62696a")
			box(Vector3(side*.862,end*.483,.068),Vector3(.011,.002,.001),"#253032")
		hand(side)
	var plate := Label3D.new()
	plate.text = "COUNTY RECORDS   /   FC–3"
	plate.font_size = 30
	plate.pixel_size = .00043
	plate.modulate = Color("#d0cfc4")
	plate.outline_size = 0
	parts.add_child(plate)
	plate.position = Vector3(.26,-.517,.035)
	for k in 6:
		box(Vector3(-.25+k*.026,-.516,.032),Vector3(.015,.006,.003),"#080e10")
	box(Vector3(.56,-.515,.034),Vector3(.023,.006,.004),"#92cb8b")
	set_resolution(Vector2i(FRAME))

func set_resolution(pixels: Vector2i) -> void:
	surface.size = pixels.max(Vector2i(1,1))
	size = Vector2(pixels)
	surface.render_target_update_mode = SubViewport.UPDATE_ONCE

func material(tint: String) -> StandardMaterial3D:
	if not materials.has(tint):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(tint)
		mat.roughness = .78
		materials[tint] = mat
	return materials[tint]

func mesh_part(mesh: PrimitiveMesh, at: Vector3, tint: String) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material(tint)
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parts.add_child(part)
	part.position = at
	return part

func box(at: Vector3, extent: Vector3, tint: String) -> void:
	var mesh := BoxMesh.new()
	mesh.size = extent
	mesh_part(mesh,at,tint)

func housing(at: Vector3, extent: Vector3, depth: float, tint: String) -> void:
	var shape := CSGPolygon3D.new()
	var x := extent.x*.5
	var y := extent.y*.5
	shape.polygon = PackedVector2Array([Vector2(-x+depth,-y),Vector2(x-depth,-y),Vector2(x,-y+depth),Vector2(x,y-depth),Vector2(x-depth,y),Vector2(-x+depth,y),Vector2(-x,y-depth),Vector2(-x,-y+depth)])
	shape.depth = extent.z
	shape.material = material(tint)
	parts.add_child(shape)
	shape.position = at+Vector3.BACK*extent.z*.5

func segment(a: Vector3, b: Vector3, radius: float, tint: String) -> void:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = a.distance_to(b) + 2.0*radius
	mesh.radial_segments = 16
	mesh.rings = 5
	var part := mesh_part(mesh,(a+b)*.5,tint)
	part.quaternion = Quaternion(Vector3.UP,(b-a).normalized())

func hand(side: int) -> void:
	var s := float(side)
	var skin := "#a67660"
	segment(Vector3(s*1.04,-.66,-.08),Vector3(s*.911,-.37,-.036),.084,"#343c3e")
	segment(Vector3(s*.936,-.424,-.032),Vector3(s*.914,-.368,-.024),.078,"#222c2e")
	segment(Vector3(s*.914,-.371,-.026),Vector3(s*.906,-.229,-.032),.061,skin)
	for finger in 4:
		var y := -.185-finger*.042
		var tip := .889+absf(finger-1.0)*.006
		segment(Vector3(s*.908,y,-.066),Vector3(s*.928,y-.004,.013),.020,skin)
		segment(Vector3(s*.928,y-.004,.013),Vector3(s*tip,y+.004,.043),.019,skin)
	for knuckle in 3:
		segment(Vector3(s*.918,-.195-knuckle*.042,.031),Vector3(s*.914,-.197-knuckle*.042,.036),.009,"#966a54")
	segment(Vector3(s*.917,-.344,.009),Vector3(s*.886,-.266,.057),.033,skin)
	segment(Vector3(s*.886,-.266,.057),Vector3(s*.873,-.202,.068),.027,skin)
	segment(Vector3(s*.874,-.214,.091),Vector3(s*.872,-.199,.091),.012,"#c0937f")
