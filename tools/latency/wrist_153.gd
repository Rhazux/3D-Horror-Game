extends Node
## Measure the real centreline of the cuff rings, independent of wrist_angle.
## Test the compiled Windows pack using the external autoload QA driver.
const ITEMS := ["torch","camera","handset","sample","print","lift_tape","tweezers","key","photo","folio","cassette","terminal"]
var errors:=0
var checks:=0

func _ready()->void:
	run.call_deferred()

func ring_center(vertices:PackedVector3Array,depth:float)->Vector3:
	var total:=Vector3.ZERO
	var count:=0
	for v in vertices:
		if absf(v.y-depth)<.00001 and count<64:
			total+=v
			count+=1
	if count!=64:errors+=1
	return total/maxi(count,1)

func run()->void:
	var cls=load("res://scripts/cases/field_hand_rig.gd")
	var rig=cls.new()
	add_child(rig)
	rig.build()
	var vertices:PackedVector3Array=rig.sleeve.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var sleeve_axis:=ring_center(vertices,-.187)-ring_center(vertices,-.106)
	# Wrist and forearm ring centres measured on the undeformed MakeHuman skin.
	var neutral:=Vector3(3.25,-65.,11.7).normalized()
	var per_item:=0
	for id in ITEMS:
		if id=="terminal":
			rig.queue_free()
			rig=cls.new()
			add_child(rig)
			rig.build()
		else:rig.equip(id)
		var worst:=0.
		var gap:=0.
		var prev:=Basis.IDENTITY
		per_item=0
		for motion in ["draw","walk","sprint","wall","use","withdraw"]:
			for frame in 61:
				var t:=float(frame)/60.
				var a:=sin(t*PI)
				var closed:=smoothstep(.0,.30,t) if motion=="draw" else 1.
				if motion=="withdraw":closed=1.-smoothstep(.06,.30,t)
				var work:=a*a if motion=="use" else 0.
				if id=="terminal":rig.grip_terminal(closed)
				else:
					rig.action_age=t if motion=="draw" else 1.0+t
					rig.wall=a if motion=="wall" else 0.
					rig.sprint=a if motion=="sprint" else 0.
					rig.jaw_pressure=work
					rig.thumb_switch=work
					rig.incidence=Vector3(.1,-.28,-1.).normalized()
					var sway:=Vector2(sin(t*TAU),sin(t*TAU*2.))*.035 if motion=="walk" else Vector2.ZERO
					rig.pose(closed,work,t,sway,.75)
				var palm:Basis=rig.hand.basis
				var arm:Basis=palm*rig.sleeve.basis
				var angle:=rad_to_deg((palm*neutral).angle_to(arm*sleeve_axis))
				worst=maxf(worst,angle)
				if frame>0:gap=maxf(gap,rad_to_deg(prev.get_rotation_quaternion().angle_to(palm.get_rotation_quaternion())))
				prev=palm
				if absf(rig.wrist.distance_to(rig.elbow)-.268)>.0001 or absf(rig.shoulder.distance_to(rig.elbow)-.318)>.0001:errors+=1
				if not is_finite(angle) or angle>12.02 or not palm.is_conformal():errors+=1
				checks+=1
				per_item+=1
		print("BEND ",id," samples ",per_item," max_deg ",worst," max_frame_deg ",gap)
	print("ARM TEST ",checks," errors ",errors)
	rig.queue_free()
	await get_tree().process_frame
	get_node("/root/GameState").quit_game(1 if errors else 0)
