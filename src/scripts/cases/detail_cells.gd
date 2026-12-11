extends Node3D
## Declarative cosmetic stamps. A cell cannot own a clue, collider, sound or light.
## Godot tests the enlarged cell against the camera frustum and opaque occluders.
## Once seen, keep its stamps resident so a quick reversal never rebuilds them.
const GRID:=4.0
var cells:Dictionary={}
var textures:Dictionary={}
var total:=0
var created:=0
var max_us:=0

func plan(file:String,xf:Transform3D,dimensions:Vector3,tint:Color,fade:float)->void:
	var p:=xf.origin
	var key:=Vector2i(floori(p.x/GRID),floori(p.z/GRID))
	if not textures.has(file):textures[file]=Mats.tex(file)
	if not cells.has(key):cells[key]=[]
	cells[key].append([file,xf,dimensions,tint,fade])
	total+=1

func arm(eye:Vector3)->void:
	for key:Vector2i in cells.keys():
		var mid:=Vector3((key.x+.5)*GRID,1.6,(key.y+.5)*GRID)
		if mid.distance_squared_to(eye)<49.:
			_build(key)
			continue
		var trigger:=VisibleOnScreenNotifier3D.new()
		# The largest stamp crosses a cell edge. Reserve a further turn margin.
		trigger.aabb=AABB(mid-Vector3(3.65,2.35,3.65),Vector3(7.3,4.7,7.3))
		trigger.screen_entered.connect(_enter.bind(key,trigger),CONNECT_ONE_SHOT)
		add_child(trigger)

func _enter(key:Vector2i,trigger:VisibleOnScreenNotifier3D)->void:
	_build(key)
	trigger.queue_free()

func _build(key:Vector2i)->void:
	if not cells.has(key):return
	var start:=Time.get_ticks_usec()
	for row:Array in cells[key]:
		var d:=Geo.decal(self,row[0],row[1].origin,row[2],Vector3.ZERO,row[3])
		d.transform=row[1]
		d.upper_fade=row[4]
		d.lower_fade=row[4]
		created+=1
	cells.erase(key)
	max_us=maxi(max_us,Time.get_ticks_usec()-start)
