class_name Mats
extends RefCounted
## Knihovna materiálů. Textury jsou procedurálně vygenerované skriptem
## assets-raw/graphics/generate_textures.py. Materiály používají triplanární mapování,
## takže jednoduché tvary (kvádry, válce) nepotřebují UV mapy.

const TEX := "res://assets/textures/"
static var _cache := {}
static var _plain_solids := {}
static var _contact_variants: Dictionary = {}

## Contact values are linear vertex data on imported props. Keep authored
## overrides and procedural geometry outside this material cache.
static func with_contacts(base: Material) -> Material:
	if not base is StandardMaterial3D or base.vertex_color_use_as_albedo:
		return base
	if not _contact_variants.has(base):
		var finish:=base.duplicate() as StandardMaterial3D
		finish.vertex_color_use_as_albedo=true
		finish.vertex_color_is_srgb=false
		finish.resource_name=base.resource_name+" / contact"
		_contact_variants[base]=finish
		if _plain_solids.has(base):_plain_solids[finish]=true
	return _contact_variants[base]


static func is_plain_solid(material: Material) -> bool:
	return _plain_solids.has(material)


static func tex(file: String) -> Texture2D:
	return load(TEX + file)


static func pbr(tname: String, scale: float = 0.5, world: bool = true, tint: Color = Color.WHITE, rough: float = 1.0, normal_strength: float = 1.0) -> StandardMaterial3D:
	var key := "pbr|%s|%.3f|%s|%s|%.2f|%.2f" % [tname, scale, world, tint.to_html(), rough, normal_strength]
	if _cache.has(key):
		return _cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex(tname + "_albedo.png")
	m.albedo_color = tint
	m.normal_enabled = true
	m.normal_texture = tex(tname + "_normal.png")
	m.normal_scale = normal_strength
	m.roughness_texture = tex(tname + "_rough.png")
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GRAYSCALE
	m.roughness = rough
	m.uv1_triplanar = true
	m.uv1_world_triplanar = world
	m.uv1_triplanar_sharpness = 6.0
	m.set_meta("axis_projection", true)
	m.uv1_scale = Vector3(scale, scale, scale)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_cache[key] = m
	return m


static func solid(c: Color, rough: float = 0.7, metal: float = 0.0) -> StandardMaterial3D:
	var key := "solid|%s|%.2f|%.2f" % [c.to_html(), rough, metal]
	if _cache.has(key):
		return _cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	_plain_solids[m] = true
	_cache[key] = m
	return m


## Povrch cedulky: lehce matný, se špínou z textury plechu.
static func sign_face(c: Color) -> StandardMaterial3D:
	var k := "sign|" + c.to_html()
	if _cache.has(k):
		return _cache[k]
	var m := pbr("metal_white", 0.35, false, c * Color(1.25, 1.25, 1.25), 0.85, 0.3)
	_cache[k] = m
	return m


static func emissive(c: Color, energy: float = 2.0) -> StandardMaterial3D:
	var key := "emis|%s|%.2f" % [c.to_html(), energy]
	if _cache.has(key):
		return _cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = energy
	m.roughness = 0.4
	_cache[key] = m
	return m


## Materiál se svítivostí, kterou lze měnit (nesdílí se přes cache).
static func emissive_unique(c: Color, energy: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c.darkened(0.3)
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = energy
	m.roughness = 0.4
	return m


static func glass() -> StandardMaterial3D:
	if _cache.has("glass"):
		return _cache["glass"]
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = tex("glass_dirty.png")
	m.albedo_color = Color(0.75, 0.85, 0.85, 1.0)
	# Pitted exterior glazing scatters fluorescent reflections across the pane.
	m.roughness = 0.365
	m.metallic_specular = 0.31
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.uv1_triplanar = true
	m.uv1_scale = Vector3(0.6, 0.6, 0.6)
	_cache["glass"] = m
	return m


static func clear_glass() -> StandardMaterial3D:
	if _cache.has("clear_glass"):
		return _cache["clear_glass"]
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.6, 0.7, 0.7, 0.18)
	m.roughness = 0.05
	m.metallic_specular = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_cache["clear_glass"] = m
	return m


static func cutout(file: String, double_sided: bool = true) -> StandardMaterial3D:
	var key := "cut|" + file
	if _cache.has(key):
		return _cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex(file)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.4
	m.roughness = 0.85
	if double_sided:
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_cache[key] = m
	return m


static func fabric_double(tint: Color) -> StandardMaterial3D:
	var key := "fabric2|" + tint.to_html()
	if _cache.has(key):
		return _cache[key]
	var m: StandardMaterial3D = pbr("sheet", 1.2, false, tint).duplicate()
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_cache[key] = m
	return m


# --- pojmenované materiály používané v levelu
static func wall_green() -> StandardMaterial3D:
	return pbr("wall_green", 0.4)


static func wall_cream() -> StandardMaterial3D:
	return pbr("wall_cream", 0.4)


static func outside_wall() -> StandardMaterial3D:
	return pbr("concrete", 0.35, true, Color(0.75, 0.75, 0.78))


static func floor_tiles() -> StandardMaterial3D:
	return pbr("floor_tiles", 0.5, true, Color.WHITE, 1.0, 0.8)


static func floor_lino() -> StandardMaterial3D:
	return pbr("floor_lino", 0.33)


static func ceiling() -> StandardMaterial3D:
	return pbr("ceiling", 0.8333)


static func metal_cream() -> StandardMaterial3D:
	return pbr("metal_cream", 1.2, false)


static func metal_white() -> StandardMaterial3D:
	return pbr("metal_white", 1.5, false)


static func metal_green() -> StandardMaterial3D:
	return pbr("metal_green", 1.2, false)


static func wood() -> StandardMaterial3D:
	return pbr("wood", 1.0, false)


static func sheet() -> StandardMaterial3D:
	return pbr("sheet", 1.2, false)


static func mattress() -> StandardMaterial3D:
	return pbr("mattress", 1.0, false)


static func concrete() -> StandardMaterial3D:
	return pbr("concrete", 0.35)


static func chrome() -> StandardMaterial3D:
	return solid(Color(0.665, 0.671, 0.672), 0.294, 0.94)


static func dark_metal() -> StandardMaterial3D:
	return solid(Color(0.153, 0.149, 0.142), 0.486, 0.72)


static func rubber() -> StandardMaterial3D:
	return solid(Color(0.081, 0.077, 0.075), 0.825)


static func plastic(c: Color) -> StandardMaterial3D:
	return solid(c, 0.49 if c.g > .1 else 0.365)


static func skirting() -> StandardMaterial3D:
	return solid(Color(0.12, 0.13, 0.12), 0.6)


static func leather(c: Color) -> StandardMaterial3D:
	return pbr("sheet", 1.6, false, c, 0.55)
