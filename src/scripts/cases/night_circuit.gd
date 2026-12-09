extends StaticBody3D
signal switched(on_instrument: bool)
const CIRCUITS := {
	"prijem": ["Ward A guide lamps", "Ward work lights"],
	"hudba": ["Chapel aisle lamps", "Vestry work lights"],
	"zasobovani": ["Sorting floor lamps", "Dispatch work lights"],
	"provoz": ["Auditorium aisle lamps", "Projection work lights"]
}
var labels: Array
var instrument_power := false
var lamps: Array[OmniLight3D] = []
var work_lights: Array[OmniLight3D] = []
var status := Label3D.new()
var handle := Node3D.new()

func install(level: CaseLevel, saved: bool) -> void:
	labels = CIRCUITS[level.case_data.pavilion]
	level.add_child(self)
	transform = level.spawn
	position += transform.basis * Vector3(1.05,0,-1.15)
	collision_layer = 2
	collision_mask = 0
	var box := BoxShape3D.new()
	box.size = Vector3(.57,.84,.29)
	var touch := CollisionShape3D.new()
	touch.position.y = .97
	touch.shape = box
	add_child(touch)
	Geo.box(self,Vector3(.51,.43,.22),Vector3.UP*1.05,Mats.metal_green())
	Geo.box(self,Vector3(.11,.84,.13),Vector3.UP*.43,Mats.dark_metal())
	Geo.box(self,Vector3(.46,.045,.36),Vector3.UP*.023,Mats.dark_metal())
	add_child(handle)
	handle.position = Vector3(0,1.02,.15)
	Geo.box(handle,Vector3(.045,.15,.06),Vector3.UP*.065,Mats.dark_metal())
	Geo.box(handle,Vector3(.10,.055,.07),Vector3.UP*.14,Mats.wood())
	add_child(status)
	status.position = Vector3(0,1.33,.16)
	status.font_size = 30
	status.pixel_size = .00070
	status.outline_size = 6
	var route: Rect2 = level.room_rects.R
	var centre := route.get_center()
	var longest := Vector2(0,route.size.y) if route.size.y>route.size.x else Vector2(route.size.x,0)
	for fraction in [-.24, .24]:
		var point: Vector2 = centre + longest * fraction
		var place := Vector3(point.x,2.7,point.y)
		if level.public_hall:
			place = level.public_hall.to_global(Vector3(.85,3.05,7.8+fraction*18.0))
		Geo.box(level,Vector3(.42,.09,.19),place+Vector3.UP*.10,Mats.metal_green())
		lamps.append(Geo.omni(level,place,Color("#d7ca9b"),1.8,6,false))
	# Mount the work fittings over real work surfaces on this generated plan.
	for role: String in ["O","L"]:
		var surfaces: Array = level._surfaces.get(role,[])
		if surfaces.is_empty(): continue
		var point: Vector3 = surfaces[0].pos
		point.y = 2.67
		Geo.box(level,Vector3(.58,.065,.18),point+Vector3.UP*.055,Mats.metal_white())
		Geo.box(level,Vector3(.52,.025,.13),point,Mats.metal_white())
		work_lights.append(Geo.omni(level,point-Vector3.UP*.07,Color("#ffe6c1"),2.4,6,false))
	apply_power(saved)

func apply_power(value: bool) -> void:
	instrument_power = value
	for lamp in lamps:
		lamp.visible = not value
	for lamp in work_lights: lamp.visible = value
	handle.rotation.z = -.55 if value else .55
	status.text = "TEMPORARY SUPPLY\n" + str(labels[int(value)])

func get_prompt() -> String:
	return "Switch supply to " + str(labels[int(not instrument_power)])

func interact(_player: Node) -> void:
	apply_power(not instrument_power)
	GameState.play_3d("breaker_on",global_position,-12)
	GameState.show_message(str(labels[int(instrument_power)]) + " · power on",3.0)
	switched.emit(instrument_power)
