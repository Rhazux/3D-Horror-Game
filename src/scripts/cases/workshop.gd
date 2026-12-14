extends RefCounted
## A common texture atlas and material allow unlike furnishings to merge *within*
## the same room. Repeated seat rows keep their imported mesh and generated LODs.
const DIRECTORY := "res://assets/unit16/w17_"
const FITTINGS := ["sofa","chair","office_chair","chair_row","filing_cabinet","locker_bank","plant_dead","desk","table_dining","table_low","workbench","sideboard"]
static var finish:StandardMaterial3D

static func material() -> StandardMaterial3D:
	if not finish:
		finish=StandardMaterial3D.new()
		finish.resource_name="County Workshop · finish 18"
		finish.normal_enabled=true
		finish.normal_texture=preload("res://assets/unit16/fittings_relief.jpg")
		finish.normal_scale=.82
		finish.albedo_texture=preload("res://assets/unit16/fittings.png")
		finish.roughness_texture=preload("res://assets/unit16/fittings_orm.jpg")
		finish.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		finish.metallic_texture=finish.roughness_texture
		finish.metallic_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_BLUE
		finish.metallic=1.
		finish.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return finish

static func attach(parent:Node3D,key:String,at:=Vector3.ZERO,yaw:=0.) -> Node3D:
	var scene:PackedScene=load(DIRECTORY+key+".glb")
	var item:=scene.instantiate() as Node3D
	item.set_meta("shop_fitting",true)
	item.position=at
	item.rotation.y=yaw
	for mesh:MeshInstance3D in item.find_children("*","MeshInstance3D",true,false):
		for index in mesh.mesh.get_surface_count():
			var base:=mesh.mesh.surface_get_material(index)
			if base and base.resource_name.begins_with("County Workshop"):
				mesh.set_surface_override_material(index,material())
	parent.add_child(item)
	return item

static func route_cards(n:Node3D)->void:
	var tray:=SurfaceTool.new()
	tray.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 18:
		var col:=i%6
		var row:=i/6
		for k:Vector2 in [Vector2(0,0),Vector2(1,0),Vector2(0,1),Vector2(0,1),Vector2(1,0),Vector2(1,1)]:
			tray.set_normal(Vector3.BACK)
			tray.set_uv((Vector2((i%4)*256,(i/4)*96+14)+k*Vector2(256,68))/Vector2(1024,512))
			tray.add_vertex(Vector3((col-2.5)*.204+(k.x-.5)*.139,.915+row*.284+(.5-k.y)*.038,.1146))
	var card:=StandardMaterial3D.new()
	card.albedo_texture=preload("res://assets/unit16/slots17.png")
	card.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	card.roughness=.86
	Geo.mesh(n,tray.commit(),card,Vector3.ZERO)
