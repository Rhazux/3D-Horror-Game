extends Node3D
## A wrist, palm, thumb and three-joint fingers. Tools attach at the pinch point.
var grip:=Node3D.new()
var fingers:Array[Node3D]=[]
var thumb:Node3D

func build(left:bool) -> void:
	var side:float=-1.0 if left else 1.0
	var leather:=Mats.leather(Color("#49382c"))
	var cloth:=Mats.pbr("sheet",2.4,false,Color("#344944"))
	Geo.cyl(self,.033,.125,Vector3(side*.015,-.077,.025),cloth,Vector3(-18,0,side*12),14,.044)
	Geo.cyl(self,.032,.018,Vector3(side*.003,-.022,.010),Mats.rubber(),Vector3(-18,0,side*12),14)
	Geo.box(self,Vector3(.062,.065,.028),Vector3.ZERO,leather,Vector3(0,0,side*7))
	for i in 4:
		var joint:=Geo.node(self,Vector3((i-1.5)*.014,.025,-.002))
		var length:float=[.029,.034,.032,.025][i]
		Geo.cyl(joint,.007,length,Vector3(0,length*.43,0),leather,Vector3.ZERO,10,.008)
		var knuckle:=Geo.node(joint,Vector3(0,length*.88,0))
		knuckle.rotation.x=-.72
		Geo.cyl(knuckle,.0068,.021,Vector3(0,.009,0),leather,Vector3.ZERO,10,.007)
		Geo.cyl(knuckle,.005,.014,Vector3(0,.021,-.005),leather,Vector3(-40,0,0),10,.006)
		fingers.append(joint)
	thumb=Geo.node(self,Vector3(-side*.031,.002,.006))
	Geo.cyl(thumb,.009,.038,Vector3(-side*.006,.014,.002),leather,Vector3(-26,0,side*24),12,.011)
	add_child(grip)
	grip.position=Vector3(-side*.011,.040,-.009)
	for m in find_children("*","MeshInstance3D",true,false):m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	set_grip(.65)

func set_grip(amount:float) -> void:
	for i in fingers.size():
		fingers[i].rotation.x=-lerpf(.18,1.14,clampf(amount,0,1))+i*.025
	thumb.rotation.x=-lerpf(.04,.74,clampf(amount,0,1))
