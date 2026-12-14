extends Node3D
## Deterministic target selection without using any case data.
class Find extends StaticBody3D:
	var title := ""
	var hits := 0
	var reachable := true
	func get_prompt() -> String:return title
	func interact(_who:Node) -> void:hits+=1
	func in_tool_range() -> bool:return reachable

var actor:Player
var failures:=0
func check(ok:bool,reason:String) -> void:
	print("CHECK ",reason," ",ok)
	if not ok:failures+=1

func place(title:String,at:Vector3,extent:Vector3) -> Find:
	var prop:=Find.new()
	prop.title=title
	prop.collision_layer=2
	prop.position=at
	var shape:=CollisionShape3D.new()
	var box:=BoxShape3D.new()
	box.size=extent
	shape.shape=box
	prop.add_child(shape)
	add_child(prop)
	prop.add_to_group("field_records")
	actor.field_records.append(prop)
	return prop

func update(cycle:=false)->void:
	actor.ray.force_raycast_update()
	actor._update_focus(cycle)

func _ready() -> void:
	actor=Player.new()
	add_child(actor)
	actor.set_physics_process(false)
	var a:=place("Blue access card",Vector3(-.105,1.62,-1.6),Vector3(.17,.14,.08))
	var b:=place("Sign-in",Vector3(.105,1.62,-1.6),Vector3(.17,.14,.08))
	for i in 3:await get_tree().physics_frame
	update()
	var initial:=actor._focus
	check(initial!=null and actor._nearby.size()==2,"gap between papers")
	for i in 24:
		actor.rotation.y=.001 if i%2 else -.001
		update()
		check(initial==actor._focus,"steady %d"%i)
	check(GameState.bind_field_key("cycle_record",KEY_G),"remap")
	var key:=InputEventKey.new()
	key.physical_keycode=KEY_G
	key.pressed=true
	actor._unhandled_input(key)
	check(actor._focus!=initial and actor._focus_prompt.contains("[G]"),"select second item")
	var picked:=actor._focus
	key.echo=true
	actor._unhandled_input(key)
	check(actor._focus==picked,"ignore repeated key")
	actor.set_controls(false)
	actor.set_controls(true)
	update()
	check(actor._focus==picked,"return from journal")
	b.reachable=false
	update()
	check(actor._focus==a and actor._nearby.size()==1,"physical reach")
	b.reachable=true
	var wall:=StaticBody3D.new()
	var collision:=CollisionShape3D.new()
	var slab:=BoxShape3D.new()
	slab.size=Vector3(1,1,.08)
	collision.shape=slab
	wall.add_child(collision)
	wall.position=Vector3(0,1.62,-1.0)
	add_child(wall)
	await get_tree().physics_frame
	update(true)
	check(actor._focus==null and actor._nearby.is_empty(),"closed door")
	wall.position.x=2.
	await get_tree().physics_frame
	update()
	check(actor._focus!=null,"open door")
	a.queue_free()
	await get_tree().physics_frame
	await get_tree().physics_frame
	update()
	check(actor._focus==b,"removed card")
	b.position.z=-3.0
	await get_tree().physics_frame
	update()
	check(actor.out_of_reach and actor._focus==null,"far item")
	b.position.z=-1.60
	actor.rotation.y=1.5
	update()
	check(actor._focus==null,"fast turn")
	print("TARGET FAILURES ",failures)
	GameState.quit_game(1 if failures else 0)
