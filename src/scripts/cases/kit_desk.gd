extends RefCounted
## Matching samples and in-office fittings. The lamp light and all colliders
## stay on the original fixtures. Only their surface overrides are replaced.
const EXTRA := ["tabs","folder","case","plaque","lamp","cabinet"]
const NAMES := ["Index tabs","Oxblood folio","Survey case","Service plaque","Banker’s lamp","Oxford cabinets"]
const DETAILS := [
	"Save and reopen named evidence views with their search and filters.",
	"Deep oxblood leather for the handbook on your desk.",
	"Waxed forest green covers for the counter case and lid.",
	"A brushed brass nameplate for your instrument cabinet.",
	"Bottle-green lacquer on the reading lamp. The same warm light.",
	"Midnight blue enamel on the archive drawers. Satin handles."
]
const Props := preload("res://scripts/cases/recovery_scene.gd")

static func decorate(root:Node3D,id:String,on:bool) -> void:
	if root is MeshInstance3D:
		if not root.has_meta("original_cover"):root.set_meta("original_cover",root.material_override)
		if not on:root.material_override=root.get_meta("original_cover")
		elif id=="plaque":root.material_override=Mats.solid(Color("#966531"),.43,.54)
		else:root.material_override=Mats.leather(Color("#813835") if id=="folder" else Color("#204d40"))
		return
	for mesh:MeshInstance3D in root.find_children("*","MeshInstance3D",true,false):
		for n in mesh.mesh.get_surface_count():
			var base:=mesh.mesh.surface_get_material(n) as StandardMaterial3D
			if not base:continue
			if base.resource_name!=("Bakelite" if id=="lamp" else "British enamel"):continue
			var coat:=base.duplicate() as StandardMaterial3D
			coat.albedo_color=Color("#20614e") if id=="lamp" else Color("#27445f")
			coat.roughness=.29 if id=="lamp" else .45
			mesh.set_surface_override_material(n,coat if on else null)

static func sample(parent:Node,id:String,on:bool) -> void:
	var item:Node3D
	if id in ["lamp","cabinet"]:
		item=Props.prop(parent,id,Vector3(-.09,-.22,-.084) if id=="lamp" else Vector3(0,-.224,0),-.27)
		if id=="cabinet":item.scale*=.34
	elif id=="plaque":
		item=Geo.box(parent,Vector3(.527,.107,.026),Vector3.ZERO,Mats.solid(Color("#153132")))
		Geo.label(item,"FIELD EQUIPMENT",Vector3(0,0,.014),Vector3.ZERO,65,.00082,Color("#fff6e2"),"res://assets/fonts/Anton-Regular.ttf")
		for side in [-1,1]:
			Geo.cyl(item,.007,.003,Vector3(.237*side,0,.014),Mats.chrome(),Vector3(90,0,0))
	elif id=="case":
		item=Geo.box(parent,Vector3(.485,.069,.29),Vector3.ZERO,Mats.leather(Color("#433b30")))
		item.rotation_degrees=Vector3(25,-12,0)
		for s in [-1,1]:Geo.box(item,Vector3(.042,.039,.013),Vector3(.156*s,0,.15),Mats.chrome())
		Geo.box(item,Vector3(.15,.024,.052),Vector3(0,0,.169),Mats.rubber())
	else:
		item=Geo.box(parent,Vector3(.256,.36,.039),Vector3.ZERO,Mats.leather(Color("#4b3428")))
		Geo.box(item,Vector3(.248,.344,.028),Vector3(.009,0,0),Mats.sheet())
		Geo.label(item,"FIELD METHODS",Vector3(0,.086,.021),Vector3.ZERO,42,.00043,Color("#fff6e2"))
		item.rotation_degrees=Vector3(-6,13,-8)
		if id=="tabs" and on:
			for i in 4:Geo.box(item,Vector3(.029,.05,.002),Vector3(.141,.11-i*.067,0),Mats.solid(Color(["#bb5537","#daa345","#387068","#5282a8"][i])))
	if id!="tabs":decorate(item,id,on)