extends RefCounted
## Physical finishes for the issued tools. No writes to shared meshes, textures,
## case data or random streams. Each rig caches only its currently issued parts.
const IDS := ["torch","sample","print","camera","tweezers","lift_tape","ap2","ls3"]
const NAMES := ["Flashlight","Blood swab","Fingerprint brush","Field camera","Tweezers","Fibre lift tape","AP-2 recorder","LS-3 workstation"]
const SKINS := ["default","night","rescue","brass","blackwood"]
const SERIES := ["Default","Night Shift","County Rescue","Archive Brass","Blackwood"]
const COLORS := [
	["#40474a","#252b2a","#9f9580"],
	["#454f59","#20282f","#ffb043"],
	["#12686b","#182328","#ef722e"],
	["#89643a","#472b21","#e9b86c"],
	["#212129","#543528","#c1a17f"]]
const SURFACES := {
	"Graphite anodised aluminium":0, "Moulded rubber":1,
	"Exposed machined bevel":2, "Cut brass":2, "Ivory enamel":3
}
const FINISH := preload("res://scripts/cases/kit_finish.gdshader")

static func issued() -> Dictionary:
	var profile := Career.load_profile()
	var values := {}
	for item:String in IDS:
		values[item] = Career.active_skin(profile,item)
	return values

static func sleeve(model:MeshInstance3D, section:int) -> void:
	# Leave standard-issue tools exactly as issued. The removable trim
	# fits to their fixed section, never the film or the specimen.
	part(model,section)
	model.set_meta("finish_accessory",true)
	model.hide()

static func part(model:MeshInstance3D, section:int) -> void:
	model.set_meta("finish_zone",section)
	model.set_meta("factory_material",model.material_override)

static func _coat(tool:int, variant:int, zone:int, materials:Dictionary) -> ShaderMaterial:
	if materials.has(zone):return materials[zone]
	var surface:=ShaderMaterial.new()
	surface.shader=FINISH
	surface.resource_name=SERIES[variant]+" / "+NAMES[tool]
	for i in 3:
		surface.set_shader_parameter(["body","grip","trim"][i],Color(COLORS[variant][i]))
	surface.set_shader_parameter("item",tool)
	surface.set_shader_parameter("series",variant)
	surface.set_shader_parameter("piece",zone)
	materials[zone]=surface
	return surface

static func fit(root:Node3D,kind:String,id:String) -> void:
	var tool:=IDS.find(kind)
	if tool<0:return
	var variant:=SKINS.find(id)
	if variant<0 or FINISH==null:
		push_warning("This equipment finish is unavailable. Showing the factory finish.")
		id="default"
		variant=0
	if root.get_meta("finish_id","")==id:return
	var surfaces:Dictionary={}
	for model:MeshInstance3D in root.find_children("*","MeshInstance3D",true,false):
		if model.has_meta("finish_zone"):
			var zone:int=model.get_meta("finish_zone")
			if model.has_meta("finish_accessory"):model.visible=variant!=0
			model.material_override=model.get_meta("factory_material") if variant==0 else _coat(tool,variant,zone,surfaces)
		elif model.mesh!=null and kind in ["torch","camera","ap2","ls3"]:
			for slot in model.mesh.get_surface_count():
				var base:=model.mesh.surface_get_material(slot)
				if not base:continue
				var zone:int=SURFACES.get(base.resource_name,-1)
				if zone<0:continue
				model.set_surface_override_material(slot,null if variant==0 else _coat(tool,variant,zone,surfaces))
	if variant!=0 and surfaces.is_empty():
		push_warning("No finish zones on "+kind+". Keeping the original surfaces.")
		id="default"
	root.set_meta("finish_id",id)
