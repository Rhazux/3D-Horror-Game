extends RefCounted

static func build(camera:Camera3D,body:CharacterBody3D) -> Node3D:
	var sleeve:=Mats.pbr("sheet",2.4,false,Color("#344944"),1,.24)
	var leather:=Mats.leather(Color("#49382c"))
	var ankle:=Mats.solid(Color("#303734"))
	for side in [-1,1]:
		var shoe:=Geo.node(body,Vector3(side*.12,.07,-.04),side*-5)
		Geo.box(shoe,Vector3(.145,.055,.29),Vector3(0,-.015,-.07),Mats.rubber())
		Geo.box(shoe,Vector3(.14,.08,.23),Vector3(0,.044,-.061),leather)
		Geo.cyl(shoe,.064,.30,Vector3(0,.19,.015),ankle,Vector3.ZERO,10,.072)
	var hand:=Geo.node(camera,Vector3(.21,-.205,-.31))
	Geo.cyl(hand,.063,.20,Vector3(.025,-.038,.052),sleeve,Vector3(67,-8,0),14,.050)
	Geo.cyl(hand,.050,.038,Vector3(0,-.011,-.042),Mats.rubber(),Vector3(76,0,0))
	Geo.box(hand,Vector3(.080,.050,.11),Vector3(0,.003,-.097),leather,Vector3(-8,-9,-8))
	for i in 4:
		Geo.cyl(hand,.013,.067,Vector3(-.036,.022,-.067-i*.021),leather,Vector3(0,0,53),9,.011)
	Geo.cyl(hand,.017,.065,Vector3(.028,.031,-.108),leather,Vector3(51,5,20),9)
	Geo.cyl(hand,.030,.205,Vector3(-.010,.041,-.126),Mats.dark_metal(),Vector3(90,0,0),16)
	Geo.cyl(hand,.046,.054,Vector3(-.010,.041,-.239),Mats.dark_metal(),Vector3(90,0,0),18,.035)
	for ring in 3:
		Geo.cyl(hand,.032,.006,Vector3(-.010,.041,-.166-ring*.014),Mats.rubber(),Vector3(90,0,0),18)
	Geo.cyl(hand,.044,.010,Vector3(-.010,.041,-.262),Mats.chrome(),Vector3(90,0,0),20)
	Geo.cyl(hand,.038,.004,Vector3(-.010,.041,-.269),Mats.solid(Color("#cec59e")),Vector3(90,0,0),20)
	Geo.box(hand,Vector3(.020,.010,.030),Vector3(-.010,.071,-.167),Mats.rubber())
	return hand
