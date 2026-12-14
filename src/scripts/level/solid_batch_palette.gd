extends RefCounted
## Encode exact solid PBR constants per face, allowing one surface per spatial batch.
## Textures, emission and dynamic materials use their existing paths.
const PALETTE_SHADER := preload("res://assets/shaders/flat_surface_palette.gdshader")
const CAPACITY := 64
var material := ShaderMaterial.new()
var indices: Dictionary = {}
var colors := PackedVector4Array()
var response := PackedVector2Array()
var meshes: Dictionary = {}

func _init() -> void:
	material.shader = PALETTE_SHADER
	colors.resize(CAPACITY)
	response.resize(CAPACITY)

func slot(source: Material) -> int:
	if indices.has(source):
		return indices[source]
	if indices.size() >= CAPACITY or not Mats.is_plain_solid(source):
		return -1
	var solid := source as StandardMaterial3D
	var tint := solid.albedo_color.srgb_to_linear()
	var index := indices.size()
	colors[index] = Vector4(tint.r, tint.g, tint.b, solid.metallic)
	response[index] = Vector2(solid.roughness, solid.metallic_specular)
	indices[source] = index
	return index

func apply() -> void:
	material.set_shader_parameter("surface_colors", colors)
	material.set_shader_parameter("surface_response", response)

func indexed_surface(source: Mesh, surface: int, index: int) -> ArrayMesh:
	var key := [source.get_instance_id(), surface, index]
	if meshes.has(key):
		return meshes[key]
	var arrays := source.surface_get_arrays(surface)
	var uv := PackedVector2Array()
	uv.resize(arrays[Mesh.ARRAY_VERTEX].size())
	# Keep contact shading in a spare coordinate. SurfaceTool may combine
	# plain meshes (no colours) and imported coloured surfaces in one batch.
	var colors_in: Variant=arrays[Mesh.ARRAY_COLOR]
	if colors_in is PackedColorArray and colors_in.size()==uv.size() and source is ArrayMesh:
		for n in uv.size():uv[n]=Vector2(index,clampf(1.0-colors_in[n].r,0.0,.32))
		arrays[Mesh.ARRAY_COLOR]=null
	else:uv.fill(Vector2(index, 0))
	arrays[Mesh.ARRAY_TEX_UV] = uv
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	meshes[key] = result
	return result
