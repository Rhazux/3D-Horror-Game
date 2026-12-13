extends CaseLevel
## Investigate a CaseFile inside the original fixed HospitalLevel.
## These roles bind the generator's evidence to actual wards, including the
## passage through reception into corridor A at (6, 4).
const WARDS := {"V":"lobby","R":"corrA","O":"exam","S":"nurse","L":"or","A":"records","T":"storage","X":"r104"}

class PlateTranslation extends StaticBody3D:
	func get_prompt() -> String:return tr("Room 104")
	func interact(_actor: Node) -> void:GameState.show_message(tr("Room 104"),2.0)

var corridor_record := ""

func build_async(progress: Callable, _preview: bool = false) -> void:
	await build_original_hospital(progress)
	for door: HingedDoor in doors.values():
		if door == doors.get("stairs"):continue
		door.locked=false
		door.interact_override=Callable()
		door.prompt_override=""
	chain_node.hide()
	for door: HingedDoor in chained:door.restore_open()
	for pickup: Node in pickups.values():
		pickup.get_parent().remove_child(pickup)
		pickup.queue_free()
	for note: Node in find_children("*","Node3D",true,false):
		if note is NoteItem:
			note.get_parent().remove_child(note)
			note.queue_free()
	for body: CollisionObject3D in find_children("*","CollisionObject3D",true,false):
		var cursor:Node=body
		while cursor!=self:
			if cursor.has_method("interact") and cursor.has_method("get_prompt"):
				if not cursor is HingedDoor:
					body.set_collision_layer_value(2,false)
				break
			cursor=cursor.get_parent()
	var enamel:=find_child("RoomPlate_POKOJ 104",true,false) as Node3D
	if enamel:
		var reading:=PlateTranslation.new()
		reading.collision_layer=2
		reading.collision_mask=0
		enamel.add_child(reading)
		var hit:=CollisionShape3D.new()
		var shape:=BoxShape3D.new()
		shape.size=Vector3(.32,.115,.025)
		hit.shape=shape
		hit.position.z=.013
		reading.add_child(hit)
	exit_door.slam_shut()
	var exit_anchor:=Marker3D.new()
	exit_anchor.name="VchodZvenku"
	exit_anchor.position=Vector3(5.35,0,13.50)
	add_child(exit_anchor)
	for role: String in WARDS:
		var r:Array=ROOMS[WARDS[role]]
		room_rects[role]=Rect2(r[0],r[1],r[2]-r[0],r[3]-r[1])
		room_doors[role]=[]
		_blocked[role]=[]
		_access[role]=[]
		_stands[role]=[]
		_placed[role]=[]
		_surfaces[role]=[]
	for opening:Array in OPENINGS:
		if float(opening[4])!=0:continue
		var point:=Vector3(opening[1],0,opening[2])
		for role:String in room_rects:
			if room_rects[role].grow(.2).has_point(Vector2(point.x,point.z)):
				room_doors[role].append(point)
	# Original furniture contributes its collision footprint to the normal
	# placement solver; reserve the centre aisle for passage to the north.
	await get_tree().physics_frame
	# Visible drawer fronts, valve heads and open box flaps extend beyond the physics hull.
	for prop:Node3D in find_children("*","Node3D",true,false):
		if not prop.has_meta("prop_root") or not prop.is_visible_in_tree():continue
		var model:String=prop.get_meta("prop_root")
		if model not in ["radiator","cardboard_box","filing_cabinet"]:continue
		for mesh:MeshInstance3D in prop.find_children("*","MeshInstance3D",true,false):
			if not mesh.mesh:continue
			var b:AABB=mesh.global_transform*mesh.get_aabb()
			var rect:=Rect2(b.position.x,b.position.z,b.size.x,b.size.z).grow(.025)
			for role:String in room_rects:
				if room_rects[role].intersects(rect):_blocked[role].append(rect)
	for shape:CollisionShape3D in find_children("*","CollisionShape3D",true,false):
		if not shape.shape is BoxShape3D or not shape.get_parent() is PhysicsBody3D:continue
		if shape.get_parent().has_meta("sealed_pane"):continue
		var bounds:AABB=shape.global_transform*AABB(-shape.shape.size/2,shape.shape.size)
		if bounds.end.y<.15 or bounds.position.y>1.35:continue
		var footprint:=Rect2(bounds.position.x,bounds.position.z,bounds.size.x,bounds.size.z)
		for role:String in room_rects:
			if room_rects[role].intersects(footprint):_blocked[role].append(footprint)
	_access["R"].append(Rect2(5.58,-26,.86,30))
	_access["V"].append(Rect2(5.45,4,1.10,9.5))
	spawn_look=Vector3(6,1.3,1)
	if case_data.mechanism=="vyhled":_sight_setup(case_data.truth.place)
	var records: Array=case_data.evidence.filter(func(e):return e.room=="R" and e.kind in ["doc","photo","tape"])
	if records.size():
		corridor_record=records[int(case_data.get("layout_seed",0))%records.size()].id
	_case_evidence()
	preload("res://scripts/cases/period_stations.gd").new().service(self)
	for key:String in ["corrA_0","corrA_2","corrA_3","lobby_c","nurse_a","or_a","office_a","r104_a"]:
		if key in lights:
			var fixture:CeilingLight=lights[key]
			if not fixture.broken:fixture.power_on()
	progress.call(1.0,"Nemocnice sv. Anny")
	# the original hospital was the only address not merged: ~1400 draw calls.
	# Same merge as the other buildings, chunked per hospital room for culling.
	if not ("--no-batch" in OS.get_cmdline_user_args()):
		var roof := preload("res://scripts/level/hospital_roof_shadows.gd").new(ROOMS, H, moon)
		moon.shadow_caster_mask &= ~roof.UNDER_ROOF_LAYER
		batch_stats = StaticBatcher.merge(self, _batch_region, roof.covered)

func _batch_region(point: Vector3) -> String:
	var room := _room_at(point.x, point.z)
	return ("h%d" % room) if room >= 0 else "venku"


func _spot_surface(e:Dictionary) -> Dictionary:
	if e.id==corridor_record:
		e.field_location="hospital.trolley"
		# The corridor gurney is at 7.5 - WB - .34. Its central mattress
		# panel has a measured flat top at local y=.801.
		return {"pos":Vector3(7.5-WB-.34-.11,.8015,-7.61),"rot":0.0,"model":"gurney"}
	var surface:Dictionary={}
	if case_data.has("layout_seed") and e.has("spot_side"):
		# Respect the sampled side and requested support when there is a clear approach.
		# The walk aisle, doors and all existing ward furnishings stay reserved.
		for sfc:Dictionary in _surfaces[e.room]:
			if sfc.free and sfc.model==e.spot_model:
				surface=sfc
				break
		if surface.is_empty():
			var n:=_against_wall(e.room,e.spot_model,int(e.spot_side),float(e.spot_t),true)
			if n:
				for sfc:Dictionary in _surfaces[e.room]:
					if sfc.free and sfc.node==n:
						surface=sfc
						break
		if not surface.is_empty():
			surface.free=false
			surface.keep=true
	if surface.is_empty():surface=take_surface(e.room)
	var rect:Rect2=room_rects[e.room]
	var at:Vector3=surface.pos
	var edges:Array=[absf(at.z-rect.position.y),absf(at.z-rect.end.y),absf(at.x-rect.position.x),absf(at.x-rect.end.x)]
	e.field_side=edges.find(edges.min())
	e.field_model=surface.get("model","desk")
	return surface
