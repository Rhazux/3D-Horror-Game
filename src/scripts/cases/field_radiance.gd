extends RefCounted
## Sample scene radiance without a GPU readback, duplicate shadow atlas or
## access to the world depth buffer from the transparent equipment viewport.
var sources: Array[Light3D] = []
var flashes: Array[SpotLight3D] = []
var timer := 0.0
var local := Color.BLACK
var reflected := Color.BLACK
var pulse := 0.0
var query := PhysicsRayQueryParameters3D.new()

func bind(level: Node3D, actor: Player, storm: StormWindows) -> void:
	sources.clear()
	flashes = storm._bolts
	for node in level.find_children("*", "Light3D", true, false):
		if node is OmniLight3D or (node is SpotLight3D and not node in flashes):
			sources.append(node)
	query.collision_mask = 1
	query.exclude = [actor.get_rid()]
	timer = 0.0

func sample(camera: Camera3D, delta: float) -> void:
	timer -= delta
	if timer > 0.0: return
	timer = .083
	var eye := camera.global_position
	var space := camera.get_world_3d().direct_space_state
	var first: Light3D
	var second: Light3D
	var high := 0.0
	var low := 0.0
	for lamp in sources:
		if not is_instance_valid(lamp) or not lamp.is_visible_in_tree() or lamp.light_energy <= 0.0: continue
		var to_eye := eye - lamp.global_position
		var d2 := to_eye.length_squared()
		var reach: float = lamp.omni_range if lamp is OmniLight3D else lamp.spot_range
		if d2 >= reach * reach or d2 < .0001: continue
		var weight := lamp.light_energy * (1.0 - d2 / (reach * reach)) / (1.0 + .22 * d2)
		if lamp is SpotLight3D:
			var rim := cos(deg_to_rad(lamp.spot_angle))
			weight *= smoothstep(rim, 1.0, -lamp.global_basis.z.dot(to_eye.normalized()))
		if weight > high:
			second = first
			low = high
			first = lamp
			high = weight
		elif weight > low:
			second = lamp
			low = weight
	local = Color.BLACK
	for lamp in [first, second]:
		if not lamp: continue
		query.from = eye
		query.to = lamp.global_position
		if space.intersect_ray(query).is_empty():
			local += lamp.light_color * minf(.72, high if lamp == first else low)
	local.a = 1.0

func apply(rig: Node3D, camera: Camera3D, delta: float, bounce: float) -> float:
	var peak := 0.0
	for lamp in flashes:
		if not is_instance_valid(lamp) or not lamp.visible: continue
		var distance := camera.global_position.distance_to(lamp.global_position)
		peak = maxf(peak, minf(1.,lamp.light_energy / 8.) * (1. - smoothstep(2.,lamp.spot_range,distance)))
	pulse = lerpf(pulse, peak, 1. - exp(-delta * (55. if peak>pulse else 12.)))
	reflected = reflected.lerp(local, 1. - exp(-delta * 9.))
	var level := clampf(reflected.get_luminance(), 0., 1.)
	var tint := reflected / maxf(.01, maxf(reflected.r,maxf(reflected.g,reflected.b)))
	tint.a = 1.
	var sky := Color(.67,.80,1.)
	rig.key_light.light_color = Color(1.,.90,.80).lerp(tint,level*.62).lerp(sky,pulse*.8)
	rig.fill_light.light_color = Color(.76,.86,1.).lerp(tint,level*.76).lerp(Color(1.,.9,.78),bounce*.3).lerp(sky,pulse)
	return -.038 + .19 * level + .24 * pulse
