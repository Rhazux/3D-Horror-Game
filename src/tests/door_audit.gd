extends Node
## Door, frame and wall-opening audit on the four addresses.
## Every visible mesh gets an exact (triangle) collider on layer 20, then:
##  * each closed door is scanned on a 1 cm grid across the doorway (+15 cm around):
##    a ray that crosses the wall without touching anything is a see-through gap;
##  * the swing is stepped in 1° and the leaf volume tested against everything else;
##  * every room wall is scanned on a 4 cm grid for holes that are not doorways or windows;
##  * every window opening is scanned for gaps around frame and glass.
## Writes a 1 cm heat map per door (red = see-through) and a text report.
## godot --path . res://tests/door_audit.tscn -- --out=/tmp/doors [--maps=0,1] [--no-walls]
const V4 := preload("res://scripts/cases/nc_gen_v4.gd")
const V3 := preload("res://scripts/cases/nc_gen_v3.gd")
const LAYER := 1 << 19
var out := "/tmp/doors"
var lines := PackedStringArray()
var space: PhysicsDirectSpaceState3D
var problems := 0

func _ready() -> void:
	var maps := [0, 1, 2, 3]
	var walls := true
	var base_seed:=5150
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--maps="): maps = Array(a.substr(7).split(",")).map(func(x): return int(x))
		if a.begins_with("--seed="):base_seed=int(a.substr(7))
		if a == "--no-walls": walls = false
	DirAccess.make_dir_recursive_absolute(out)
	GameState.calibrated = true
	await get_tree().process_frame
	for map in maps:
		var c: Dictionary = (V4 if "--v4" in OS.get_cmdline_user_args() else V3).generate_new(map, [0, 1, 2, 3][map], base_seed + map)
		CaseSession.pending_case = c
		var game: Node = load("res://scenes/case_game.tscn").instantiate()
		get_tree().root.add_child(game)
		while not game._ready_done: await get_tree().create_timer(0.3).timeout
		await get_tree().create_timer(1.0).timeout
		game.dread.set_process(false)
		lines.append("")
		lines.append("=== MAP %d %s %s" % [map, c.code, c.get("pavilion", "")])
		for mi in game.level.find_children("*","MeshInstance3D",true,false):
			if not mi.has_meta("sky_extent"):continue
			var bounds:AABB=mi.global_transform*mi.get_meta("bounds")
			var courtyard:=Rect2(bounds.position.x,bounds.position.z,bounds.size.x,bounds.size.z)
			for key in game.level.room_rects:
				if courtyard.intersects(game.level.room_rects[key]):
					problems+=1
					lines.append("Exterior backdrop inside "+key)
		var n := _colliders(game.level)
		for i in 3: await get_tree().physics_frame
		space = game.level.get_world_3d().direct_space_state
		lines.append("colliders from %d meshes" % n)
		var doors: Array = game.level.find_children("*", "HingedDoor", true, false)
		doors.sort_custom(func(a, b): return str(a.name) < str(b.name))
		var was := {}
		for d: HingedDoor in doors:
			was[d] = d._pivot.rotation.y
			d.set_leaf_angle(0.0)
		for d: HingedDoor in doors:
			await _door(map, d)
		for d: HingedDoor in doors:
			d.set_leaf_angle(was[d])
		for w: Dictionary in game.dread.storm.windows:
			_window(map, w)
		if walls:
			_walls(map, game.level)
		print("\n".join(lines.slice(lines.size() - 60)))
		_save()
		game.queue_free()
		await get_tree().create_timer(0.5).timeout
	lines.append("")
	lines.append("PROBLEMS %d" % problems)
	_save()
	print("PROBLEMS %d" % problems)
	GameState.quit_game(1 if problems else 0)

func _save() -> void:
	var f := FileAccess.open(out.path_join("report.txt"), FileAccess.WRITE)
	f.store_string("\n".join(lines))
	f.close()

func _colliders(root: Node) -> int:
	var n := 0
	var surfaces: Array[Node] = root.find_children("*", "MeshInstance3D", true, false)
	surfaces.append_array(root.find_children("*", "CSGShape3D", true, false))
	# Include all static repeated detail in the same ray tests as joined meshes.
	for group:MultiMeshInstance3D in root.find_children("*","MultiMeshInstance3D",true,false):
		if not group.is_visible_in_tree() or not group.multimesh or not group.multimesh.mesh:continue
		var shape:=group.multimesh.mesh.create_trimesh_shape()
		if not shape:continue
		shape.backface_collision=true
		var sb:=StaticBody3D.new()
		sb.collision_layer=LAYER
		sb.collision_mask=0
		for index in group.multimesh.instance_count:
			var cs:=CollisionShape3D.new()
			cs.shape=shape
			cs.transform=group.multimesh.get_instance_transform(index)
			sb.add_child(cs)
			n+=1
		group.add_child(sb)
		sb.set_meta("mesh",group)
	for mi: GeometryInstance3D in surfaces:
		if mi.material_override is ShaderMaterial and mi.material_override.shader == StormWindows.GLASS_SHADER: continue
		if not mi.is_visible_in_tree() or mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
			continue
		var geometry: Mesh
		if mi is CSGShape3D:
			if not mi.is_root_shape(): continue
			var baked: Array = mi.get_meshes()
			if baked.size() < 2: continue
			geometry = baked[1]
		else:
			geometry = mi.mesh
		if geometry == null: continue
		var shape := geometry.create_trimesh_shape()
		if shape == null: continue
		shape.backface_collision = true
		var sb := StaticBody3D.new()
		sb.collision_layer = LAYER
		sb.collision_mask = 0
		var cs := CollisionShape3D.new()
		cs.shape = shape
		sb.add_child(cs)
		mi.add_child(sb)
		sb.set_meta("mesh", mi)
		n += 1
	return n

func _ray(a: Vector3, b: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(a, b, LAYER)
	q.hit_from_inside = true
	q.hit_back_faces = true
	return space.intersect_ray(q)

func _is_leaf(hit: Dictionary, d: Node) -> bool:
	var c: Object = hit.get("collider")
	return c != null and d.is_ancestor_of(c as Node)

func _mesh_name(hit: Dictionary) -> String:
	var c: Object = hit.get("collider")
	if c == null: return "-"
	var mi: Node = (c as Node).get_meta("mesh", null)
	if mi == null: return str((c as Node).name)
	var p: Node = mi
	var names := []
	for i in 3:
		if p == null: break
		names.push_front(str(p.name))
		p = p.get_parent()
	return "/".join(names)

func _door(map: int, d: HingedDoor) -> void:
	var w := d.width
	var h := d.height
	var pivot: Node3D = d._pivot
	var tf := d.global_transform
	d.set_leaf_angle(0.0)
	for i in 2: await get_tree().physics_frame
	# A free-standing locker has no surrounding wall or lintel.
	# Scan its actual cabinet opening and check the full swing as for a door.
	var furniture:=d.model=="locker_sheet"
	var x0 := 0.0 if furniture else -0.15
	var x1 := w if furniture else w + 0.15
	var y1 := h if furniture else h + 0.25
	var cols := int((x1 - x0) / 0.01)
	var rows := int((y1 - 0.0) / 0.01)
	var img := Image.create(cols, rows, false, Image.FORMAT_RGB8)
	var gaps := {"hinge": 0, "latch": 0, "top": 0, "leaf": 0, "around": 0}
	var top_rows := {}
	for cx in cols:
		for ry in rows:
			var x := x0 + (cx + 0.5) * 0.01
			var y := (ry + 0.5) * 0.01
			var hit := _ray(tf * Vector3(x, y, -0.55), tf * Vector3(x, y, 0.55))
			var col := Color(0.15, 0.15, 0.17)
			if hit.is_empty():
				col = Color(1, 0.1, 0.1)
				if y < 0.025:
					col = Color(0.6, 0.3, 0.3)      # floor undercut is normal
				else:
					var region := "around"
					if x >= 0.0 and x <= w and y <= h: region = "leaf"
					elif y > h and x > -0.05 and x < w + 0.05: region = "top"
					elif x < 0.0 and y <= h + 0.05: region = "hinge"
					elif x > w and y <= h + 0.05: region = "latch"
					gaps[region] += 1
					if region == "top": top_rows[ry] = true
			elif _is_leaf(hit, d):
				col = Color(0.55, 0.5, 0.42)
			img.set_pixel(cx, rows - 1 - ry, col)
	var fname := "map%d_%s.png" % [map, d.name]
	img.save_png(out.path_join(fname))
	var total: int = gaps.values().reduce(func(s, v): return s + v, 0)
	# swing: leaf volume against everything that is not the door
	var block := ""
	var shape := BoxShape3D.new()
	# The cinema lining stretches the standard slab to its fitted width.
	var fitted_width := d.width - .004 if d.model == "door_leaf" else d.slab().x
	shape.size = Vector3(fitted_width - 0.02, d.slab().y - 0.04, 0.046)
	var target: float = d.open_angle
	var signs := [1.0] if not d.swing_away else [1.0, -1.0]
	for sgn: float in signs:
		var ang := 1.0
		d.set_leaf_angle(0.0)
		d._set_axis(target * sgn)
		while ang <= absf(target) + 0.1:
			d.set_leaf_angle(deg_to_rad(ang * signf(target) * sgn))
			var q := PhysicsShapeQueryParameters3D.new()
			q.shape = shape
			q.collision_mask = LAYER
			q.transform = (d._body as Node3D).global_transform * Transform3D(Basis.IDENTITY, Vector3(fitted_width * 0.5 + 0.01, d.slab().y * 0.5 + 0.02, 0))
			var exclude := []
			for sb in d.find_children("*", "StaticBody3D", true, false): exclude.append((sb as CollisionObject3D).get_rid())
			q.exclude = exclude
			var hits := space.intersect_shape(q, 8)
			if not hits.is_empty():
				block += " %s%.0f°:%s" % ["-" if sgn < 0 else "", ang, _mesh_name(hits[0])]
				break
			ang += 1.0
	d.set_leaf_angle(0.0)
	d._set_axis(0.0)
	var status := "OK"
	var gap_px: int = total
	if gap_px > 6: status = "GAP"
	if block != "": status = "BLOCK" if status=="OK" else status+" BLOCK"
	if status != "OK": problems += 1
	lines.append("door %-22s at %s w%.3f h%.3f  gaps cm² %s  top rows %d  swing%s  -> %s  [%s]" % [
		d.name, Vector3(snappedf(tf.origin.x, 0.01), 0, snappedf(tf.origin.z, 0.01)), w, h, gaps, top_rows.size(), block if block != "" else " clear", status, fname])

func _window(map: int, win: Dictionary) -> void:
	var c: Vector3 = win.centre
	var o: Vector3 = win.outward
	var bas: Basis = win.basis
	var right := bas.x.normalized()
	var hw: float = win.width * 0.5
	var hh: float = win.height * 0.5
	var miss := 0
	var missed:=AABB()
	var y := -hh - 0.12
	while y <= hh + 0.12:
		var x := -hw - 0.12
		while x <= hw + 0.12:
			var p := c + right * x + Vector3.UP * y
			if _ray(p - o * 0.6, p + o * 0.6).is_empty():
				missed = AABB(p,Vector3.ZERO) if miss==0 else missed.expand(p)
				miss += 1
			x += 0.01
		y += 0.01
	if miss > 6: lines.append("Missing ray bounds %s" % missed)
	var status := "OK" if miss <= 6 else "GAP"
	if status != "OK": problems += 1
	lines.append("window at %s %.2fx%.2f  see-through cm² %d -> %s" % [c.snapped(Vector3.ONE * 0.01), win.width, win.height, miss, status])

func _rects(level: Node) -> Array:
	var res := []
	var rr: Dictionary = level.get("room_rects") if level.get("room_rects") != null else {}
	for k in rr: res.append([str(k), rr[k], null])
	var hall: Node3D = level.get("public_hall")
	if hall != null and is_instance_valid(hall):
		var wing: Node3D = hall.wing
		for row: Array in wing.ROOMS[wing.address]:
			var a: Array = row[1]
			res.append([str(row[0]), Rect2(a[0], a[1], a[2], a[3]), wing])
		res.append(["hall", Rect2(-hall.width / 2, 0, hall.width, hall.depth), hall])
	return res

func _walls(map: int, level: Node) -> void:
	var holes := []
	for r: Array in _rects(level):
		var rect: Rect2 = r[1]
		var node: Node3D = r[2]
		var xf: Transform3D = node.global_transform if node != null else Transform3D.IDENTITY
		for e in 4:
			var a: Vector2
			var b: Vector2
			var nrm: Vector2
			match e:
				0: a = rect.position; b = Vector2(rect.end.x, rect.position.y); nrm = Vector2(0, -1)
				1: a = Vector2(rect.end.x, rect.position.y); b = rect.end; nrm = Vector2(1, 0)
				2: a = rect.end; b = Vector2(rect.position.x, rect.end.y); nrm = Vector2(0, 1)
				3: a = Vector2(rect.position.x, rect.end.y); b = rect.position; nrm = Vector2(-1, 0)
			var length := a.distance_to(b)
			var dir := (b - a) / length
			var t := 0.04
			var run := []
			while t < length - 0.04:
				var p := a + dir * t
				var col := []
				var yy := 0.06
				while yy < 3.2:
					var inside := xf * Vector3(p.x - nrm.x * 0.45, yy, p.y - nrm.y * 0.45)
					var outside := xf * Vector3(p.x + nrm.x * 0.45, yy, p.y + nrm.y * 0.45)
					if _ray(inside, outside).is_empty(): col.append(yy)
					yy += 0.04
				run.append([t, col])
				t += 0.04
			# group consecutive columns with misses
			var cur := []
			for item: Array in run + [[INF, []]]:
				if not (item[1] as Array).is_empty():
					cur.append(item)
				elif not cur.is_empty():
					var t0: float = cur[0][0]
					var t1: float = cur[-1][0]
					var ymin := 99.0
					var ymax := -1.0
					var cells := 0
					for it: Array in cur:
						cells += (it[1] as Array).size()
						ymin = minf(ymin, (it[1] as Array).min())
						ymax = maxf(ymax, (it[1] as Array).max())
					var mid := a + dir * ((t0 + t1) * 0.5)
					var world := xf * Vector3(mid.x, (ymin + ymax) * 0.5, mid.y)
					var wide := t1 - t0 + 0.04
					var tall := ymax - ymin + 0.04
					var kind := "HOLE"
					if wide > 0.7 and ymin < 0.1 and tall > 1.8: kind = "doorway"
					elif wide > 0.5 and ymin > 0.5 and tall > 0.6: kind = "window?"
					holes.append([kind, r[0], world, wide, tall, ymin, cells])
					cur = []
	var seen := {}
	for hl: Array in holes:
		var key := "%s" % (hl[2] as Vector3).snapped(Vector3.ONE * 0.3)
		if seen.has(key): continue
		seen[key] = true
		if hl[0] == "HOLE": problems += 1
		lines.append("wall %-8s %-18s at %s  %.2f x %.2f m from y %.2f (%d cells)" % [hl[0], hl[1], (hl[2] as Vector3).snapped(Vector3.ONE * 0.01), hl[3], hl[4], hl[5], hl[6]])
