class_name StormWindows
extends Node
## Night storm seen through the real windows of a case building.
##
## Windows are found from their glass panes: a pane counts as a window when one side
## of it is inside the building and the other is outside. Outside each window it
## rains and water runs down the glass. Spotlights outside the nearest windows
## cast the shadows of frames and blinds. Thunder follows after the flash.

const GLASS_SHADER := preload("res://assets/shaders/rain_glass.gdshader")

var level: HospitalLevel
var windows: Array[Dictionary] = []      # {centre, outward, width, height, basis}
var _wet_glass := ShaderMaterial.new()
var _bolts: Array[SpotLight3D] = []
var _rng := RandomNumberGenerator.new()
var _next := 0.0
var _busy := false
var flashes := 0                          # for tests
var _base_bg: Color
static var parts := {"rain": true, "glass": true, "bolt": true}   # diagnostics


func setup(l: HospitalLevel, seed_value:=-1) -> void:
	level = l
	if seed_value<0:_rng.randomize()
	else:_rng.seed=seed_value^0x57494e44
	_wet_glass.shader = GLASS_SHADER
	_find_windows()
	for w: Dictionary in windows:
		if parts.rain: _rain_outside(w)
		if parts.glass: _glass_rain(w)
	for i in 3:
		var b := SpotLight3D.new()
		b.light_color = Color(0.74, 0.82, 1.0)
		b.shadow_enabled = true
		b.spot_range = 14.0
		b.spot_angle = 48.0
		b.spot_attenuation = 0.6
		b.light_volumetric_fog_energy = 2.5
		b.visible = false
		level.add_child(b)
		_bolts.append(b)
	_base_bg = level.env.background_color if level.env else Color.BLACK
	_next = _rng.randf_range(12.0, 40.0)


func _inside(p: Vector3) -> bool:
	var q := Vector2(p.x, p.z)
	if "room_rects" in level:
		for r: Variant in level.get("room_rects").values():
			if (r as Rect2).has_point(q):
				return true
	if level._room_at(p.x, p.z) >= 0:
		return true
	if "public_hall" in level and is_instance_valid(level.get("public_hall")) and level.get("public_hall").contains(p):
		return true
	return false


func _find_windows() -> void:
	var glass := Mats.glass()
	for node: Node in level.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var hit := mi.material_override == glass
		if not hit and mi.mesh:
			for s in mi.mesh.get_surface_count():
				if mi.get_active_material(s) == glass:
					hit = true
		if not hit:
			continue
		var in_leaf := false
		var up: Node = mi.get_parent()
		while up != null and up != level:
			if up is HingedDoor or up.has_meta("door_glazing"):
				in_leaf = true
				break
			up = up.get_parent()
		if in_leaf:
			continue                          # a vision panel in a door leaf is not a window
		var box: AABB = mi.global_transform * mi.get_aabb()
		if mi.has_meta("weather_pane"):
			var outside := -mi.global_basis.z.normalized()
			windows.append({"centre": box.get_center(), "outward": outside, "width": mi.get_aabb().size.x,
				"height": box.size.y, "bottom": box.position.y, "basis": mi.global_basis,
				"glazing": mi.mesh, "pane_transform": mi.global_transform})
			continue
		var s := box.size
		var thin := 0 if s.x < s.z else 2
		if minf(s.x, s.z) > 0.25 or maxf(s.x, s.z) < 0.4 or s.y < 0.4:
			continue
		var normal := Vector3.RIGHT if thin == 0 else Vector3.BACK
		var c := box.get_center()
		var a := _inside(c + normal * 0.7)
		var b := _inside(c - normal * 0.7)
		if a == b:
			continue                          # an interior door or a screen, not a window
		var outward := normal if b else -normal
		var wide := s.z if thin == 0 else s.x
		var dup := false
		for w: Dictionary in windows:
			if (w.centre as Vector3).distance_to(c) < 0.3:
				dup = true
		if not dup:
			windows.append({"centre": c, "outward": outward, "width": wide, "height": s.y, "bottom": box.position.y,
				"basis": Basis.looking_at(outward, Vector3.UP)})


func _rain_outside(w: Dictionary) -> void:
	var p := GPUParticles3D.new()
	p.amount = 220
	p.lifetime = 0.7
	p.visibility_aabb = AABB(Vector3(-2, -3, -2), Vector3(4, 6, 4))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(float(w.width) * 0.5 + 0.8, 0.2, 0.6)
	pm.direction = Vector3(0.12, -1, 0)
	pm.spread = 4.0
	pm.initial_velocity_min = 8.0
	pm.initial_velocity_max = 10.5
	pm.gravity = Vector3(0, -6, 0)
	p.process_material = pm
	var quad := QuadMesh.new()
	quad.size = Vector2(0.008, 0.38)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.62, 0.7, 0.8, 0.22)
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	mat.billboard_keep_scale = true
	quad.material = mat
	p.draw_pass_1 = quad
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# rain only where a window can be seen through: beyond 24 m it fades out and costs nothing
	p.visibility_range_end = 24.0
	p.visibility_range_end_margin = 3.0
	p.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	p.fixed_fps = 30
	p.interpolate = true
	level.add_child(p)
	var c: Vector3 = w.centre
	p.global_basis = w.basis
	p.global_position = c + (w.outward as Vector3) * 1.1 + Vector3.UP * (float(w.height) * 0.5 + 1.6)


func _glass_rain(w: Dictionary) -> void:
	var sheet := MeshInstance3D.new()
	if w.has("glazing"):
		sheet.mesh = w.glazing
	else:
		var q := QuadMesh.new()
		q.size = Vector2(float(w.width) - 0.06, float(w.height) - 0.06)
		sheet.mesh = q
	sheet.material_override = _wet_glass
	sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sheet.visibility_range_end = 18.0
	sheet.visibility_range_end_margin = 2.0
	level.add_child(sheet)
	# just outside the pane, facing into the room
	sheet.global_transform = w.get("pane_transform", Transform3D(w.basis, w.centre))
	sheet.global_position += (w.outward as Vector3) * (0.004 if w.has("glazing") else 0.03)


func _process(delta: float) -> void:
	if get_tree().paused or GameState.reading_case or windows.is_empty():
		return
	_next -= delta
	if _next <= 0.0 and not _busy:
		if get_parent() is DreadAtmosphere and (get_parent()._busy or get_parent()._silence>0.):return
		strike()
		# irregular: mostly long gaps, sometimes a second strike soon after
		_next = _rng.randf_range(6.0, 14.0) if _rng.randf() < 0.22 else 30.0 - 55.0 * log(maxf(0.0001, _rng.randf()))


## One strike: a few short pulses through the windows, then thunder after a delay.
func strike(strength := -1.0, at: Dictionary = {}) -> void:
	if _busy:
		return
	if windows.is_empty():return
	_busy = true
	var k := strength if strength > 0.0 else _rng.randf_range(0.45, 1.0)
	var calm := GameState.calm_motion
	# the strike is outside one side of the building: usually the side the player
	# can see, so the flash comes in through those windows and nowhere else
	var w: Dictionary = at if not at.is_empty() else (_window_near_camera() if _rng.randf() < 0.7 else windows[_rng.randi() % windows.size()])
	_thunder(k,w)
	if calm:
		_busy=false
		return
	flashes+=1
	# the windows on the struck side near that one light up together
	var lit: Array[Dictionary] = [w]
	for x: Dictionary in windows:
		if lit.size() >= _bolts.size(): break
		if x != w and (x.outward as Vector3).dot(w.outward as Vector3) > 0.9 and (x.centre as Vector3).distance_to(w.centre as Vector3) < 12.0:
			lit.append(x)
	var tilt := _rng.randf_range(0.15, 0.35)
	var swing := _rng.randf_range(-0.45, 0.45)
	for i in lit.size():
		var b := _bolts[i]
		var x: Dictionary = lit[i]
		var out: Vector3 = x.outward
		var inward := (-out).rotated(Vector3.UP, swing)
		b.global_position = (x.centre as Vector3) - inward * 2.2 + Vector3.UP * (2.2 * tilt)
		b.look_at(b.global_position + (inward + Vector3.DOWN * tilt).normalized(), Vector3.UP)
		b.visible = true
	var pulses := 1 if calm else _rng.randi_range(2, 4)
	for i in pulses:
		var e := (3.0 if calm else 9.0) * k * (1.0 if i == 0 else 0.7)
		for j in lit.size():
			_bolts[j].light_energy = e
		if level.env:
			level.env.background_color = _base_bg.lerp(Color(0.45, 0.5, 0.62), 0.6 * k)
		await get_tree().create_timer(_rng.randf_range(0.05, 0.11) if not calm else 0.18,false).timeout
		for j in lit.size():
			_bolts[j].light_energy = e * 0.12
		if level.env:
			level.env.background_color = _base_bg.lerp(Color(0.45, 0.5, 0.62), 0.12 * k)
		await get_tree().create_timer(_rng.randf_range(0.06, 0.2),false).timeout
	var tw := create_tween().set_parallel()
	for j in lit.size():
		var bolt := _bolts[j]
		tw.tween_property(bolt, "light_energy", 0.0, 0.35)
		tw.tween_callback(bolt.hide).set_delay(0.35)
	if level.env:
		tw.tween_property(level.env, "background_color", _base_bg, 0.5)
	await tw.finished
	_busy = false


var _previous_roll := -1

func _window_near_camera() -> Dictionary:
	var cam := get_viewport().get_camera_3d()
	var w: Dictionary = windows[0]
	if cam:
		var nearest := 1e9
		for x: Dictionary in windows:
			var d: float = (x.centre as Vector3).distance_to(cam.global_position)
			if d < nearest:
				nearest = d
				w = x
	return w


func _thunder(k: float, w: Dictionary) -> void:
	# Time of flight starts with the flash. Freeze the countdown while reading.
	var delay := lerpf(5.5, .8, k) + _rng.randf_range(-.4,.6)
	var at: Vector3 = w.centre + w.outward * 6.0 + Vector3.UP * 2.0
	await get_tree().create_timer(maxf(.5,delay),false).timeout
	if not is_inside_tree() or not is_instance_valid(level) or GameState.reading_case: return
	var n := _rng.randi_range(1,3)
	if n == _previous_roll: n = n%3+1
	_previous_roll = n
	var db := linear_to_db(clampf(k,.35,1.0))-3.0
	GameState.play_3d("field_storm%d" % n,at,db,_rng.randf_range(.955,1.025),20.0,110.0,"Ambient")
