class_name Props
extends RefCounted
## Rozmisťování 3D modelů vytvořených v Blenderu (assets-raw/blender/hospital_props.py).
## Modely se načítají z res://assets/models/<název>.glb. Materiály z Blenderu se podle názvu
## nahradí PBR materiály z Mats (textury, normal mapy). Kolize se přidává podle tabulky INFO.
## Pokud model chybí, vloží se jednoduchý zástupný kvádr, aby hra fungovala i bez exportu.

const MODELS := "res://assets/models/"

## název -> [velikost kolize, střed kolize]
const INFO := {
	"bed": [Vector3(1.0, 0.95, 2.1), Vector3(0, 0.47, 0)],
	"bed_lump": [Vector3(1.0, 0.95, 2.1), Vector3(0, 0.47, 0)],
	"bed_bare": [Vector3(1.0, 0.95, 2.1), Vector3(0, 0.47, 0)],
	"nightstand": [Vector3(0.5, 0.75, 0.47), Vector3(0, 0.375, 0)],
	"chair": [Vector3(0.48, 0.9, 0.5), Vector3(0, 0.45, 0)],
	"chair_row": [Vector3(2.2, 0.9, 0.6), Vector3(0, 0.45, 0)],
	"office_chair": [Vector3(0.6, 1.1, 0.6), Vector3(0, 0.55, 0)],
	"desk": [Vector3(1.5, 0.76, 0.72), Vector3(0, 0.38, 0)],
	"reception_counter": [Vector3(3.7, 1.1, 0.7), Vector3(0, 0.55, 0.05)],
	"crt_monitor": [],
	"locker_bank": [Vector3(1.26, 1.95, 0.5), Vector3(0, 0.97, 0)],
	"med_cabinet": [Vector3(0.9, 1.9, 0.42), Vector3(0, 0.95, 0)],
	"shelf_binders": [Vector3(1.0, 1.82, 0.36), Vector3(0, 0.91, 0)],
	"gurney": [Vector3(0.66, 0.85, 1.95), Vector3(0, 0.42, 0)],
	"wheelchair": [Vector3(0.66, 1.0, 0.85), Vector3(0, 0.5, 0)],
	"iv_stand": [Vector3(0.3, 1.9, 0.3), Vector3(0, 0.95, 0)],
	"linen_cart": [Vector3(0.78, 1.05, 0.58), Vector3(0, 0.52, 0)],
	"exam_table": [Vector3(0.68, 0.8, 1.95), Vector3(0, 0.4, 0.1)],
	"exam_lamp": [Vector3(0.4, 1.6, 0.4), Vector3(0, 0.8, 0)],
	"instrument_trolley": [Vector3(0.62, 0.95, 0.42), Vector3(0, 0.47, 0)],
	"sideboard": [Vector3(1.22, 0.9, 0.52), Vector3(0, 0.45, 0)],
	"tin_box": [],
	"trash_bin": [Vector3(0.36, 0.46, 0.36), Vector3(0, 0.23, 0)],
	"plant_dead": [Vector3(0.42, 0.9, 0.42), Vector3(0, 0.45, 0)],
	"table_low": [Vector3(1.0, 0.45, 0.55), Vector3(0, 0.22, 0)],
	"wall_clock": [],
	"tv_wall": [],
	"sink_mirror": [Vector3(0.56, 1.0, 0.45), Vector3(0, 0.5, 0.22)],
	"radiator": [Vector3(1.1, 0.8, 0.14), Vector3(0, 0.4, 0.06)],
	"cardboard_box": [Vector3(0.5, 0.37, 0.37), Vector3(0, 0.185, 0)],
	"folding_screen": [Vector3(1.7, 1.8, 0.5), Vector3(0, 0.9, 0)],
	"scale_weight": [Vector3(0.36, 1.5, 0.46), Vector3(0, 0.75, 0)],
	"bio_bin": [Vector3(0.34, 0.46, 0.3), Vector3(0, 0.23, 0)],
	"elevator": [],
	"ward_door_leaf": [],
	"fire_extinguisher": [],
	"sanitizer": [],
	"wall_vent": [],
	"emergency_light": [],
	"cork_board": [],
	"light_switch": [],
	"wall_outlet": [],
	"smoke_detector": [],
	"sprinkler": [],
	"debris_pile": [],
	"broken_glass": [],
	"oil_drum": [Vector3(0.58, 0.9, 0.58), Vector3(0, 0.45, 0)],
	"oil_drum_blue": [Vector3(0.58, 0.9, 0.58), Vector3(0, 0.45, 0)],
	"electric_panel": [Vector3(0.9, 1.95, 0.38), Vector3(0, 0.98, 0.18)],
	"workbench": [Vector3(1.6, 0.92, 0.7), Vector3(0, 0.46, 0)],
	"door_leaf_wide": [],
	"exit_sign": [],
	"whiteboard": [],
	"call_panel": [],
	"generator": [Vector3(1.8, 1.25, 0.95), Vector3(0, 0.62, 0)],
	"or_table": [Vector3(0.62, 0.95, 2.4), Vector3(0, 0.47, -0.15)],
	"surgical_lamp": [],
	"anesthesia_machine": [Vector3(0.75, 1.5, 0.6), Vector3(0, 0.75, 0)],
	"mayo_stand": [Vector3(0.5, 1.1, 0.4), Vector3(0, 0.55, 0.1)],
	"morgue_fridge": [Vector3(2.75, 2.15, 0.85), Vector3(0, 1.07, -0.38)],
	"morgue_drawer": [],
	"autopsy_table": [Vector3(0.78, 0.95, 2.6), Vector3(0, 0.47, 0.25)],
	"filing_cabinet": [Vector3(0.5, 1.35, 0.62), Vector3(0, 0.67, 0)],
	"records_shelf": [Vector3(1.22, 2.1, 0.45), Vector3(0, 1.05, 0)],
	"janitor_shelf": [Vector3(1.0, 1.8, 0.4), Vector3(0, 0.9, 0)],
	"janitor_shelf_tools": [Vector3(1.0, 1.8, 0.4), Vector3(0, 0.9, 0)],
	"janitor_shelf_note": [Vector3(1.0, 1.8, 0.4), Vector3(0, 0.9, 0)],
	"mop_bucket": [Vector3(0.45, 0.6, 0.4), Vector3(0, 0.3, 0)],
	"sofa": [Vector3(1.95, 0.85, 0.82), Vector3(0, 0.42, 0)],
	"fridge": [Vector3(0.6, 1.7, 0.62), Vector3(0, 0.85, 0)],
	"kitchen_counter": [Vector3(1.84, 0.9, 0.62), Vector3(0, 0.45, 0)],
	"table_dining": [Vector3(1.2, 0.76, 0.8), Vector3(0, 0.38, 0)],
	"vending_machine": [Vector3(0.9, 1.85, 0.82), Vector3(0, 0.92, 0)],
	"rubble": [Vector3(2.4, 1.2, 1.4), Vector3(0, 0.6, 0)],
	"ceiling_tile_fallen": [],
	"crucifix": [],
	"photo_frame": [],
	"desk_lamp": [],
	"chain_lock": [],
	"keypad": [],
	"bolt_cutters": [],
	"or_door_leaf": [],
	"body_covered_upper": [],
	"body_covered_lower": [],
}

## Mapování materiálů z Blenderu na materiály hry.
static func material_for(mname: String) -> Material:
	match mname:
		"metal_white": return Mats.metal_white()
		"metal_cream": return Mats.metal_cream()
		"metal_green": return Mats.metal_green()
		"wood": return Mats.wood()
		"sheet": return Mats.sheet()
		"mattress": return Mats.mattress()
		"chrome": return Mats.chrome()
		"dark_metal": return Mats.dark_metal()
		"rubber": return Mats.rubber()
		"plastic_teal": return Mats.plastic(Color(0.18, 0.36, 0.38))
		"plastic_orange": return Mats.plastic(Color(0.55, 0.28, 0.12))
		"plastic_beige": return Mats.plastic(Color(0.62, 0.59, 0.5))
		"plastic_black": return Mats.plastic(Color(0.05, 0.05, 0.05))
		"leather_teal": return Mats.leather(Color(0.35, 0.6, 0.6))
		"leather_black": return Mats.leather(Color(0.15, 0.15, 0.15))
		"ceramic": return Mats.solid(Color(0.816, 0.811, 0.775), 0.26)
		"mirror": return Mats.solid(Color(0.25, 0.27, 0.27), 0.05, 1.0)
		"glass": return Mats.glass()
		"paper": return Mats.solid(Color(0.766, 0.731, 0.647), 0.94)
		"cardboard": return Mats.solid(Color(0.477, 0.356, 0.228), 0.97)
		"terracotta": return Mats.solid(Color(0.42, 0.2, 0.12), 0.85)
		"soil": return Mats.solid(Color(0.08, 0.06, 0.04), 1.0)
		"dead_plant": return Mats.solid(Color(0.22, 0.16, 0.08), 0.9)
		"brass": return Mats.solid(Color(0.755, 0.574, 0.328), 0.4, 0.88)
		"red_plastic": return Mats.plastic(Color(0.5, 0.05, 0.04))
		"yellow_plastic": return Mats.plastic(Color(0.75, 0.58, 0.06))
		"screen": return Mats.solid(Color(0.02, 0.03, 0.03), 0.12, 0.3)
		"curtain": return Mats.fabric_double(Color(0.62, 0.8, 0.78))
		"diffuser": return Mats.solid(Color(0.6, 0.62, 0.62), 0.5)
		"lamp_red": return Mats.emissive(Color(1.0, 0.08, 0.05), 0.4)
		"lamp_green": return Mats.emissive(Color(0.1, 1.0, 0.35), 2.5)
		"fuse_ceramic": return Mats.solid(Color(0.8, 0.77, 0.68), 0.4)
		"steel": return Mats.pbr("metal_white", 1.5, false, Color(0.75, 0.78, 0.8), 0.45)
		"lamp_glass": return Mats.solid(Color(0.7, 0.72, 0.7), 0.15)
		"body_bag": return Mats.solid(Color(0.02, 0.02, 0.025), 0.3)
		"fabric_green": return Mats.pbr("sheet", 1.5, false, Color(0.32, 0.42, 0.34))
		"fabric_brown": return Mats.pbr("sheet", 1.5, false, Color(0.45, 0.32, 0.22))
		"green_paint": return Mats.pbr("metal_green", 1.0, false, Color(0.7, 0.85, 0.7))
		"blue_plastic": return Mats.plastic(Color(0.1, 0.18, 0.45))
		"rubble": return Mats.pbr("concrete", 1.5, false, Color(0.85, 0.85, 0.82))
		"ghost_skin": return Ghost.skin_mat()
		"ghost_gown": return Ghost.gown_mat()
		"ghost_hair": return Mats.solid(Color(0.012, 0.011, 0.012), 0.7)
		"ghost_void": return Mats.solid(Color(0, 0, 0), 1.0)
		"ghost_eye": return Mats.emissive(Color(0.9, 0.92, 0.85), 1.2)
	return null


static func has_model(pname: String) -> bool:
	return ResourceLoader.exists(MODELS + pname + ".glb")


## Vloží model. overrides: {"název_materiálu": Material} pro materiály řízené skriptem (např. světla).
## Keep imported furniture available until this scene is released. Repeated
## chairs and cabinets reuse the exact PackedScene and still instantiate separate nodes.
static func _model_library(parent: Node) -> Dictionary:
	var owner_node := parent
	while owner_node.get_parent() != null and not owner_node.get_parent() is Window:
		owner_node = owner_node.get_parent()
	if not owner_node.has_meta("prop_models"):
		owner_node.set_meta("prop_models", {})
	return owner_node.get_meta("prop_models")


static func spawn(parent: Node, pname: String, pos: Vector3, rot_y: float = 0.0, collide: bool = true, overrides: Dictionary = {}, extra_rot: Vector3 = Vector3.ZERO) -> Node3D:
	var root := Node3D.new()
	root.name = pname.capitalize().replace(" ", "")
	root.set_meta("prop_root", pname)
	parent.add_child(root)
	root.position = pos
	root.rotation_degrees = Vector3(extra_rot.x, rot_y, extra_rot.z)
	var path := MODELS + pname + ".glb"
	var craft:=preload("res://scripts/cases/workshop.gd")
	if pname in craft.FITTINGS:path=craft.DIRECTORY+pname+".glb"
	var info: Array = INFO.get(pname, [])
	var library := _model_library(parent)
	if not library.has(pname):
		library[pname] = load(path) if ResourceLoader.exists(path) else null
	var scene: PackedScene = library[pname]
	if scene != null:
		var inst := scene.instantiate()
		root.add_child(inst)
		remap_materials(inst, overrides)
	elif info.size() == 2:
		Geo.box(root, info[0], info[1], Mats.metal_white())
	if collide and info.size() == 2:
		var size_key: Vector3 = info[0]
		if not library.has(size_key):
			var shape := BoxShape3D.new()
			shape.size = size_key
			library[size_key] = shape
		var sb := Geo.collider(root, size_key, info[1], Vector3.ZERO, 1, library[size_key])
		sb.set_meta("prop", pname)
	return root


static func remap_materials(n: Node, overrides: Dictionary = {}) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		var m := mi.mesh
		if m != null:
			for i in m.get_surface_count():
				var src := m.surface_get_material(i)
				var mname := src.resource_name if src != null else ""
				# Godot může k názvu přidat příponu (".001")
				mname = mname.get_slice(".", 0)
				var repl: Material = overrides.get(mname, null)
				if mname=="County Workshop":repl=preload("res://scripts/cases/workshop.gd").material()
				if repl == null:
					repl = material_for(mname)
				if repl != null:
					if m is ArrayMesh and (m.surface_get_format(i)&Mesh.ARRAY_FORMAT_COLOR)!=0 and not overrides.has(mname):
						repl=Mats.with_contacts(repl)
					mi.set_surface_override_material(i, repl)
	for c in n.get_children():
		remap_materials(c, overrides)


## Vrátí první MeshInstance3D v podstromu (pro skripty, které potřebují mesh).
static func find_mesh(n: Node) -> MeshInstance3D:
	if n is MeshInstance3D:
		return n
	for c in n.get_children():
		var r := find_mesh(c)
		if r != null:
			return r
	return null
