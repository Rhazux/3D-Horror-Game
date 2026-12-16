count+=1
	if count in [1900,2494,2521,2537,3010]:
		for m in game.find_children("*","MeshInstance3D",true,false):
			if m.global_position.distance_to(Vector3(11.9,.15,-5.8)) < 2.4 and m.get_parent() is RigidBody3D:
				var p: Node = m
				var names := ""
				while p:
					if p.get_script(): names+=str(p.get_script().resource_path)+" "
					p=p.get_parent()
				print("PROBEM ",count," ",m.get_path()," ",m.global_position," ",m.gi_mode," ",m.cast_shadow," ",m.get_parent().freeze," ",m.get_aabb()," ",names)
