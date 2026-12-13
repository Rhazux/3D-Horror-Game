extends Node
func _ready():
 process_mode=Node.PROCESS_MODE_ALWAYS
 run.call_deferred()

func run():
 for i in 200:await get_tree().physics_frame
 load("res://scripts/cases/case_session.gd").pending_save=load("res://scripts/cases/case_file.gd").load_save()
 get_tree().change_scene_to_file("res://scenes/case_game.tscn")
 for i in 400:await get_tree().physics_frame
 var a=get_tree().current_scene.player
 print("CLOSED TEST · NO EVIDENCE · RELATIVE HITBOXES ONLY")
 print("CONTROL ",a.controls_enabled," contact ",a.is_on_floor()," paused ",get_tree().paused)
 for h in a.find_children("*","CollisionShape3D",true,false): print("PLAYER ",h.shape.get_debug_mesh().get_aabb().size)
 for body in get_tree().current_scene.find_children("*","StaticBody3D",true,false):
  for h in body.find_children("*","CollisionShape3D",true,false):
   if h.disabled or not h.shape or h.global_position.distance_to(a.global_position)>1.65:continue
   print("OBSTACLE ",body.name," ",body.get_parent().name," ",(h.global_position-a.global_position).snapped(Vector3.ONE*0.01)," ",h.shape.get_debug_mesh().get_aabb().size," ",roundi(h.global_rotation_degrees.y))
 for axis in ["move_back","move_left","move_right","move_forward"]:
  var p=a.global_position
  Input.action_press(axis)
  for i in 15:await get_tree().physics_frame
  Input.action_release(axis)
  print("STROKE ",axis," ",p.distance_to(a.global_position)," contacts ",a.get_slide_collision_count())
  for i in a.get_slide_collision_count():
   var hit=a.get_slide_collision(i)
   print("TOUCH ",hit.get_collider().name," ",hit.get_collider().get_parent().name," ",hit.get_normal())
 get_node("/root/GameState").quit_game()
