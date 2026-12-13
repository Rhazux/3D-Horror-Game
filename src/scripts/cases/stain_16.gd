extends RefCounted
const Film=preload("res://assets/unit16/residue.gdshader")

static func stain(parent: Node3D, variant:int, site:int, support:String, archived:bool) -> void:
	var mat:=ShaderMaterial.new()
	mat.shader=Film
	var tex=load("res://assets/unit16/trace%02d.webp"%(variant%16))
	mat.set_shader_parameter("pattern",tex)
	var partner:=((variant%16)+1+(variant/149)%15)%16
	mat.set_shader_parameter("transfer",load("res://assets/unit16/trace%02d.webp"%partner))
	mat.set_shader_parameter("family",int(variant/257)%5)
	mat.set_shader_parameter("key",float(variant%8081))
	mat.set_shader_parameter("soak",.93 if support in ["carpet","gurney","cloth"] else (.67 if support in ["wood","wall"] else [.24,.8,.44,.63][site]))
	mat.set_shader_parameter("age",.16+float((variant/37)%47)*.014)
	var plane:=PlaneMesh.new()
	var width:=.435+float((variant/17)%19)*.009
	plane.size=Vector2(width,width*(.56+.014*float((variant/319)%18)))
	if support=="wall":plane.size*=.69
	if archived:
		# The old recovery record refers to a piece of swabbing cloth itself.
		Geo.box(parent,Vector3(.171,.003,.121),Vector3.UP*.0015,Mats.sheet(),Vector3.ZERO,false)
		plane.size=Vector2(.168,.119)
	plane.material=mat
	var mark:=MeshInstance3D.new()
	mark.mesh=plane
	mark.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mark.position.y=.0038 if archived else .0016
	parent.add_child(mark)
