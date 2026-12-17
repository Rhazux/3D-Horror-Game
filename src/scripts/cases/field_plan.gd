extends Control
## Floor and access survey. The facilities register lists key stations and doorways.
const Wing = preload("res://scripts/cases/address_wing.gd")
const Terms = preload("res://scripts/cases/case_terms.gd")
var working_routes:Array=[]
var names := PackedStringArray()
var rooms: Array[Rect2] = []
var openings: Array[Vector2] = []
var street: Vector2
var position_on_plan: Vector2
var forward: Vector2
var extent: Rect2
var entrances: Array[Vector2] = []
var linked := {}
var key_stations := {}
var missing_key_at := {}
var route: Array = []
var current := -1
var destination := -1
var ink := Color("#403d32")
var paper := Color("#e1d4b6")
var scale_m := 1.0
var offset := Vector2.ZERO

func xz(v: Vector3) -> Vector2:
	return Vector2(v.x,v.z)

func add_area(title: String, area: Rect2) -> void:
	names.append(title)
	rooms.append(area)
	extent = area if rooms.size()==1 else extent.merge(area)

var recovery:=""
func survey(site, actor: Node3D) -> void:
	if int(site.case_data.get("gen_version",0)) in [3,4,5,6,7,8,9] and int(site.case_data.level)==1:
		recovery=Terms.room(site.case_data,site.case_data.find_place)
	custom_minimum_size = Vector2(590,398)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position_on_plan = xz(actor.global_position)
	forward = xz(-actor.global_basis.z).normalized()
	if site.get("public_hall"):
		var hall = site.public_hall
		var id: String = site.case_data.pavilion
		for key: String in site.room_rects:
			add_area(Terms.room(site.case_data,key),site.room_rects[key])
		_survey_doors(site)
		var corner := xz(hall.to_global(Vector3(-hall.width*.5,0,0)))
		var end := xz(hall.to_global(Vector3(hall.width*.5,0,hall.depth)))
		add_area(site.room_name_at(hall.to_global(Vector3(0,0,2))),Rect2(corner,end-corner).abs())
		openings.append(xz(hall.to_global(Vector3(hall.PASSAGE_X,0,0))))
		for row: Array in Wing.ROOMS[id]:
			var a: Array = row[1]
			var p := xz(hall.wing.to_global(Vector3(a[0],0,a[1])))
			var q := xz(hall.wing.to_global(Vector3(a[0]+a[2],0,a[1]+a[3])))
			add_area(row[0],Rect2(p,q-p).abs())
		for link: Array in Wing.LINKS[id]:
			openings.append(xz(hall.wing.to_global(Vector3(link[2],0,link[3]))))
		street = xz(hall.to_global(hall.door_point))
	elif site.has_method("build_original_hospital") and site.case_data.pavilion=="prijem":
		var extra := {"r103":"Room 103","staff":"Day room","janitor":"Maintenance","office":"Consultant","corrB":"Corridor B","tech":"Plant room","morgue":"Pathology"}
		for key: String in site.ROOMS:
			var r: Array = site.ROOMS[key]
			var role = site.WARDS.find_key(key)
			var title := Terms.room(site.case_data,role) if role!=null else String(extra.get(key,key))
			add_area(title,Rect2(r[0],r[1],r[2]-r[0],r[3]-r[1]))
		for op: Array in site.OPENINGS:
			if op[4]==0 and op[2]!=-26: openings.append(Vector2(op[1],op[2]))
		street = Vector2(6,14)
	else:
		for key: String in site.room_rects:
			add_area(Terms.room(site.case_data,key),site.room_rects[key])
		_survey_doors(site)
		street=xz(site.spawn.origin)

	# A doorway links only the rooms on opposite sides of its threshold.
	# Exclude exterior holes and corners which touch only one room.
	current=room_at(position_on_plan)
	for gap in openings:
		for axis:Vector2 in [Vector2.RIGHT,Vector2.DOWN]:
			var first:=room_at(gap-axis*.24)
			var second:=room_at(gap+axis*.24)
			if first<0 or second<0 or first==second:continue
			if not linked.has(first):linked[first]={}
			if not linked.has(second):linked[second]={}
			linked[first][second]=gap
			linked[second][first]=gap
			break

func _survey_doors(site) -> void:
	for rec: Array in site._door_record:
		var gap := xz(rec[0])
		openings.append(gap)
		var link: Array = rec[2]
		var item: String = link[2]
		if item.is_empty(): continue
		var station: String = preload("res://scripts/cases/case_library.gd").PICKUP_ROOM[item]
		key_stations[item] = Terms.room(site.case_data,station)
		var pickup = site.pickup_nodes.get(item)
		if is_instance_valid(pickup) and not GameState.has_item(item) and GameState.field_hints:
			var centre:Vector2=site.room_rects[station].get_center()
			var offset:Vector2=xz(pickup.position)-centre
			var ns:="" if absf(offset.y)<.8 else ("north" if offset.y<0 else "south")
			var ew:="" if absf(offset.x)<.8 else ("west" if offset.x<0 else "east")
			key_stations[item]+=" · "+(ns+ew if ns+ew!="" else "centre")
		var door = site.doors.get("%s_%s" % [link[0],link[1]])
		if is_instance_valid(door) and door.locked and not GameState.has_item(item):
			missing_key_at[gap] = item

func _key_note(item: String) -> String:
	if GameState.has_item(item):return tr("%s   ·   Collected")%GameState.item_name(item)
	return tr("%s · %s. Look on the work surfaces for the %s tag.") % [GameState.item_name(item), key_stations[item], tr("blue") if item == "karta" else tr("yellow")]

func key_register() -> String:
	var entries := PackedStringArray()
	for item: String in key_stations:
		entries.append(_key_note(item))
	return "\n".join(entries)

func room_at(point:Vector2)->int:
	for i in rooms.size():
		if rooms[i].has_point(point):return i
	return -1

func directions(end:int)->String:
	route.clear()
	destination=end
	queue_redraw()
	if current<0:return "Move inside a room and reopen the plan."
	route = _find_route(end,false)
	if route.is_empty():
		route = _find_route(end,true)
	if route.is_empty():return tr("No direct public passage shown on this plan.")
	var sequence := PackedStringArray()
	var needed := PackedStringArray()
	for index: int in route: sequence.append(names[index])
	for i in range(1,route.size()):
		var gap: Vector2 = linked[route[i-1]][route[i]]
		var item: String = missing_key_at.get(gap,"")
		if not item.is_empty() and not needed.has(item):needed.append(item)
	var text := "Here  ·  "+names[current] if route.size()==1 else "  →  ".join(sequence)
	for item: String in needed:
		text += "\n" + tr("Locked passage") + " · " + _key_note(item)
	return text

func _find_route(end:int, allow_locked:bool) -> Array:
	var paths:={}
	paths[current]=[current]
	var pending: Array=[current]
	while not pending.is_empty():
		var at: int=pending.pop_front()
		if at==end:return paths[at]
		for neighbour:int in linked.get(at,{}):
			if paths.has(neighbour):continue
			if not allow_locked and missing_key_at.has(linked[at][neighbour]):continue
			paths[neighbour]=paths[at]+[neighbour]
			pending.append(neighbour)
	return []

func screen(p:Vector2)->Vector2:
	return offset + (p-extent.position)*scale_m

func _draw() -> void:
	if rooms.is_empty():return
	scale_m = minf((size.x-38)/extent.size.x,(size.y-32)/extent.size.y)
	offset = (size-extent.size*scale_m)*.5
	draw_rect(Rect2(Vector2.ZERO,size),Color("#4c462810"))
	for i in rooms.size():
		var area := Rect2(screen(rooms[i].position),rooms[i].size*scale_m)
		draw_rect(area,Color("#dfad54") if names[i]==recovery else paper)
		draw_rect(area,ink,false,2.2)
		draw_string(ThemeDB.fallback_font,area.get_center()+Vector2(-12,5),"%02d"%(i+1),HORIZONTAL_ALIGNMENT_CENTER,24,14,ink)
	for idx in working_routes.size():
		var previous:=-1
		var tint:=Color("#215c7b") if idx==0 else Color("#8c3a21")
		for entry:Dictionary in working_routes[idx]:
			var n:=names.find(entry.get("room",""))
			if n<0:continue
			var position_here:=screen(rooms[n].get_center())+Vector2(0,8 if idx==0 else -8)
			draw_circle(position_here,4.,tint)
			if previous>=0:
				draw_dashed_line(screen(rooms[previous].get_center())+Vector2(0,8 if idx==0 else -8),position_here,tint,2.,5.)
			previous=n
	for point in openings:
		draw_circle(screen(point),4.2,paper)
	draw_rect(Rect2(screen(street)-Vector2(5,5),Vector2(10,10)),Color("#962c1f"))
	for i in range(1,route.size()):
		var gap: Vector2 = linked[route[i-1]][route[i]]
		draw_circle(screen(gap),5.0,Color("#126153"),false,2.2,true)
	if destination>=0:draw_rect(Rect2(screen(rooms[destination].position),rooms[destination].size*scale_m).grow(-2),Color("#126153"),false,2.0)
	var here := screen(position_on_plan)
	var cross := forward.orthogonal()*6
	draw_colored_polygon(PackedVector2Array([here+forward*10,here-forward*6+cross,here-forward*6-cross]),Color("#145689"))
