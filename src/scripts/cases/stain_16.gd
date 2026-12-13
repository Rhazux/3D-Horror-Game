extends RefCounted
const Dir = "res://assets/unit16/"
static func stain(parent: Node3D, variant:int, site:int, sheet:bool) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = load(Dir+"trace%02d.webp"%variant)
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness=.91 if sheet else [.57,.84,.71,.89][site]
	mat.albedo_color=[Color.WHITE,Color("#e4cbb9"),Color("#eeddd1"),Color("#daba9c")][site]
	var plane := PlaneMesh.new()
	plane.size=Vector2(.23,.16) if sheet else Vector2(.42,.30)
	plane.material=mat
	var mark:=MeshInstance3D.new()
	mark.mesh=plane
	mark.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mark.position.y=.006
	parent.add_child(mark)
