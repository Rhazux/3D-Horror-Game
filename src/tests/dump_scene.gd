extends Node
## Vývojářský nástroj: vyexportuje veškerou viditelnou geometrii úrovně (ve světových
## souřadnicích) do /tmp/scene_dump.bin + .json pro kontrolu prolínání (tools/clip_audit.py).

var level: HospitalLevel
var _index := []
var _f: FileAccess
var _off := 0


func _ready() -> void:
	var base := "/tmp/scene_dump"
	var code := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--case="):
			code = a.substr(7)
	if code != "":
		var cl := CaseLevel.new()
		cl.setup_case(preload("res://scripts/cases/case_generator.gd").from_code(code))
		level = cl
		base = "/tmp/case_dump"
		OS.set_environment("NO_BATCH", "1")
	else:
		level = HospitalLevel.new()
	add_child(level)
	await level.build()
	if "--open" in OS.get_cmdline_user_args():
		base += "_open"
		for d in level.doors.values():
			(d as HingedDoor)._pivot.rotation.y = deg_to_rad((d as HingedDoor).open_angle)
	for i in 3:
		await get_tree().process_frame
	_f = FileAccess.open(base + ".bin", FileAccess.WRITE)
	_walk(level)
	_f.close()
	var j := FileAccess.open(base + ".json", FileAccess.WRITE)
	j.store_string(JSON.stringify(_index))
	j.close()
	print("DUMP meshes: ", _index.size())
	get_tree().quit()


func _owner_of(n: Node) -> String:
	var cur := n
	while cur != null and cur != level:
		if cur.has_meta("prop_root"):
			return "prop:%s@%s" % [cur.get_meta("prop_root"), _fmt((cur as Node3D).global_position)]
		if cur is HingedDoor:
			return "door:" + String(cur.name)
		if cur is CeilingLight:
			return "light@" + _fmt((cur as Node3D).global_position)
		cur = cur.get_parent()
	var tag := "wall"
	if n.get_parent() != level:
		tag = "grp" + str(n.get_parent().get_instance_id() % 100000)
	if n is MeshInstance3D:
		var a: AABB = (n as MeshInstance3D).global_transform * (n as MeshInstance3D).get_aabb()
		return "level:%s@%s~%s" % [tag, _fmt(a.get_center()), _fmt(a.size)]
	return "level:" + tag


func _fmt(v: Vector3) -> String:
	return "%.2f,%.2f,%.2f" % [v.x, v.y, v.z]


func _walk(n: Node) -> void:
	if n is Node3D and not (n as Node3D).is_visible_in_tree():
		return
	if n is MeshInstance3D:
		_dump_mesh(n as MeshInstance3D)
	elif n is Label3D:
		var l := n as Label3D
		var a := l.get_aabb()
		var t := l.global_transform
		var pts := PackedFloat32Array()
		for i in 8:
			var c := t * a.get_endpoint(i)
			pts.append_array([c.x, c.y, c.z])
		_index.append({"owner": "label:" + l.text.replace("\n", " ") + "@" + _fmt(l.global_position), "kind": "label", "off": _off, "nv": 8, "ni": 0})
		_f.store_buffer(pts.to_byte_array())
		_off += pts.size() * 4
	for c in n.get_children():
		_walk(c)


func _dump_mesh(mi: MeshInstance3D) -> void:
	var m := mi.mesh
	if m == null:
		return
	var t := mi.global_transform
	var verts := PackedFloat32Array()
	var idx := PackedInt32Array()
	var surfaces := []
	if m is PrimitiveMesh:
		surfaces.append((m as PrimitiveMesh).get_mesh_arrays())
	else:
		for s in m.get_surface_count():
			if m.surface_get_primitive_type(s) == Mesh.PRIMITIVE_TRIANGLES:
				surfaces.append(m.surface_get_arrays(s))
	for arr in surfaces:
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var base := verts.size() / 3
		for p in v:
			var w := t * p
			verts.append_array([w.x, w.y, w.z])
		var ii = arr[Mesh.ARRAY_INDEX]
		if ii == null or (ii as PackedInt32Array).is_empty():
			for k in v.size():
				idx.append(base + k)
		else:
			for k in ii:
				idx.append(base + k)
	if verts.is_empty():
		return
	var kind := "box" if m is BoxMesh else ("prim" if m is PrimitiveMesh else "mesh")
	_index.append({"owner": _owner_of(mi), "kind": kind, "name": String(mi.name), "off": _off, "nv": verts.size() / 3, "ni": idx.size()})
	_f.store_buffer(verts.to_byte_array())
	_off += verts.size() * 4
	_f.store_buffer(idx.to_byte_array())
	_off += idx.size() * 4
