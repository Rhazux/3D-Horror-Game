extends RefCounted

static func build(camera:Camera3D,body:CharacterBody3D) -> Node3D:
	var leather:=Mats.leather(Color("#49382c"))
	var ankle:=Mats.solid(Color("#303734"))
	for side in [-1,1]:
		var shoe:=Geo.node(body,Vector3(side*.12,.07,-.04),side*-5)
		Geo.box(shoe,Vector3(.145,.055,.29),Vector3(0,-.015,-.07),Mats.rubber())
		Geo.box(shoe,Vector3(.14,.08,.23),Vector3(0,.044,-.061),leather)
		Geo.cyl(shoe,.064,.30,Vector3(0,.19,.015),ankle,Vector3.ZERO,10,.072)
	var hand:=Geo.node(camera,Vector3(.21,-.205,-.31))
	var model:Node3D=load("res://shelved/art/issued_torch.glb").instantiate()
	hand.add_child(model)
	for mesh in model.find_children("*","MeshInstance3D",true,false):
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return hand
