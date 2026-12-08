extends Node3D
## Temporary field supply and local reconstruction props. Save values live on the attempt.
const BRANCHES = {
	0: ["Service corridor lights", "Exchange relay", "context", "switchboard_double_relay", "The relay pulls twice behind the exchange glass."],
	1: ["Side yard lamps", "Sacristy inspection stand", "period", "door_open", "A loose door stay knocks. Side light picks out the old fixing holes."],
	2: ["Sorting aisle lights", "Ramp check station", "transfer", "metal_bang", "The ramp flap lifts against its stop. A counterfoil pocket is fixed underneath."],
	4: ["Auditorium aisle lights", "Projection inspection gate", "original", "sliding_door", "The gate takes up the slack. A splice passes the inspection slit."]
}
var host
var details: Array
var lever: Node3D
var dial: Label3D
var fixture: OmniLight3D
var route_room: int
var passage: Array[OmniLight3D] = []
var mechanism: Node3D
var drive: Tween
var pending_original := ""

func setup(game) -> void:
	host = game
	details = BRANCHES[int(game.c.site)].duplicate()
	details[2]=game.c.episode[2]
	var world = game.world
	route_room={0:4,1:4,2:1,4:1}[int(game.c.site)]
	if game.c.variant==1 and game.c.site==0:details[1]="Porter’s key tray"
	if game.c.variant==1 and game.c.site==2:details[1]="Cage rim gauge"
	var point: Vector3 = world.targets[details[2]].position
	for light: Node in world.get_children():
		if light is OmniLight3D and (light.position.distance_to(world.centres[0]) < 4.5 or light.position.distance_to(world.centres[route_room]) < 4.5):
			passage.append(light)
	var plate: Vector3 = world.centres[0] + Vector3(1.48,1.22,-world.span.y*.5+.29)
	Geo.box(self,Vector3(.88,.85,.13),plate,Mats.metal_green())
	Geo.box(self,Vector3(.07,.08,.23),plate+Vector3(0,-.12,.13),Mats.dark_metal())
	lever=Geo.node(self,plate+Vector3(0,-.12,.24))
	Geo.box(lever,Vector3(.07,.28,.085),Vector3.UP*.13,Mats.chrome())
	Geo.box(lever,Vector3(.15,.085,.10),Vector3.UP*.27,Mats.wood())
	dial=Geo.label(self,"",plate+Vector3(0,.27,.078),Vector3.ZERO,30,.00085)
	world.target("supply","Field supply selector",plate+Vector3(0,0,.17),Vector3(.85,.82,.39),0)
	var pos:=point+Vector3(.43,.23,-.24)
	fixture=Geo.omni(self,pos+Vector3.UP*.42,Color("#ffc884"),1.1,4.0)
	Geo.box(self,Vector3(.29,.018,.23),pos,Mats.dark_metal())
	mechanism=Geo.node(self,pos+Vector3(0,.031,0))
	match int(game.c.site):
		0:
			for i in 3:
				Geo.box(mechanism,Vector3(.023,.055,.12),Vector3((i-1)*.059,.02,0),Mats.chrome())
		1:
			Geo.box(mechanism,Vector3(.18,.22,.022),Vector3(.09,.10,0),Mats.wood())
			Geo.torus(mechanism,.022,.035,Vector3(.15,.11,.022),Mats.chrome(),Vector3(90,0,0))
		2:
			Geo.box(mechanism,Vector3(.22,.012,.16),Vector3(0,.04,.07),Mats.dark_metal())
			Geo.box(self,Vector3(.17,.007,.12),pos+Vector3(0,.011,.085),Mats.sheet())
		4:
			Geo.cyl(mechanism,.078,.018,Vector3.ZERO,Mats.chrome())
			Geo.box(mechanism,Vector3(.13,.009,.013),Vector3.UP*.014,Mats.dark_metal())
	world.target("reconstruct",str(game.c.episode[3]),pos+Vector3.UP*.10,Vector3(.24,.22,.20),world.target_rooms[details[2]])
	apply()

func powered() -> bool:
	return host.run.get("mode","cold") != "night" or host.run.get("circuit","route") == "work"

func apply() -> void:
	var work := powered()
	var night: bool = host.run.get("mode","cold") == "night"
	fixture.visible=work
	for light in passage:
		light.visible=not night or not work
		var diffuser:MeshInstance3D=light.get_meta("diffuser")
		diffuser.visible=light.visible
	lever.rotation.z=deg_to_rad(-38 if work else 38)
	dial.modulate=Color("#f9e3aa")
	dial.text=str(details[1] if work else details[0]).to_upper()
	host.world.targets.supply.set_meta("caption","Field supply · "+dial.text)
	mechanism.rotation.y=.35 if host.run.get("reconstructed",false) else 0.0

func switch_branch() -> void:
	if host.run.get("mode","cold") == "night":
		host.run.circuit="route" if powered() else "work"
		apply()
		GameState.play_3d("switchboard_double_relay",lever.global_position,-15)
		GameState.show_message("Live circuit: "+dial.text,3.0)
		host.save()
	else:
		GameState.show_message("Mains supply active. Passage and workstation are both powered.",3.0)

func inspect(original_id := "") -> void:
	pending_original=original_id
	if not powered():
		GameState.show_message("No current. Select "+str(details[1])+" at the entrance supply.",4.0)
		return
	host.ui.open("Workstation")

func advance() -> void:
	if not powered():return
	var step:int=host.run.get("work_step",0)
	if step<2:
		host.run.work_step=step+1
		operate()
		host.ui.draw_page()
		return
	host.free_look()
	if not pending_original.is_empty():
		var id:=pending_original
		pending_original=""
		host.interact(id)

func operate() -> void:
	if not powered():
		GameState.show_message("No current. Select "+str(details[1])+" at the entrance supply.",4.0)
		return
	if is_instance_valid(drive):drive.kill()
	host.run.reconstructed=int(host.run.get("work_step",0))>=2
	if not GameState.calm_motion:
		mechanism.rotation.y=0
		drive=create_tween()
		drive.tween_property(mechanism,"rotation:y",.82,.38)
		drive.tween_property(mechanism,"rotation:y",.35,.24)
	else:mechanism.rotation.y=.35
	if host.c.site==4 and host.c.variant==1 and host.run.reconstructed:
		GameState.play_3d("greywick_rehearsal",mechanism.global_position,-12)
	else:GameState.play_3d(details[3],mechanism.global_position,-12)
	if GameState.subtitles:GameState.show_message(host.c.episode[6] if host.run.reconstructed else str(details[4]),4.0)
	host.save()
