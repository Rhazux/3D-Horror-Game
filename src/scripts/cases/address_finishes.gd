extends RefCounted
## Physical texture repeats in metres. Diffuse / OpenGL normal / roughness photos share UVs.
static var surfaces := {}
static func surface(id: String, metres: float, tint: Color = Color.WHITE, relief: float = .65) -> StandardMaterial3D:
	var key := "%s|%s|%s|%s" % [id,metres,tint.to_html(),relief]
	if surfaces.has(key):return surfaces[key]
	var base := "res://assets/address_materials/"+id+"_"
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(base+"color.jpg")
	m.normal_texture = load(base+"normal.jpg")
	m.normal_enabled = true
	m.normal_scale = relief
	m.roughness_texture = load(base+"roughness.jpg")
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GRAYSCALE
	m.albedo_color = tint
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	# Only a verified flat, axis-aligned batch can skip two projections.
	# Diagonals, carved trim and curved surfaces keep all three.
	m.set_meta("axis_projection", true)
	m.uv1_scale = Vector3.ONE/metres
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	surfaces[key] = m
	return m
