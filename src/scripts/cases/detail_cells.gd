extends Node3D
## Declarative cosmetic stamps. A cell cannot own a clue, collider, sound or light.
## Godot tests the enlarged cell against the camera frustum and opaque occluders.
## Once seen, keep its stamps resident so a quick reversal never rebuilds them.
const GRID:=4.0
var cells:Dictionary={}
var textures:Dictionary={}
var wakeups:Dictionary={}
var delay:=0.
var last_cell:=Vector2i(-99999,0)
var last_heading:=Vector2i.ZERO
var total:=0
var created:=0
var max_us:=0

func _ready()->void:
	set_process(false)

func plan(file:String,xf:Transform3D,dimensions:Vector3,tint:Color,fade:float)->void:
	var p:=xf.origin
	var key:=Vector2i(floori(p.x/GRID),floori(p.z/GRID))
	if not textures.has(file):textures[file]=Mats.tex(file)
	if not cells.has(key):cells[key]=[]
	cells[key].append([file,xf,dimensions,tint,fade])
	total+=1

func arm(eye:Vector3)->void:
	set_process(false)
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
		wakeups[key]=trigger
	set_process(not cells.is_empty())

func _process(dt:float)->void:
	delay-=dt
	if delay>0.:return
	delay=.11
	var camera:=get_viewport().get_camera_3d()
	if not camera:return
	var eye:=camera.global_position
	var k:=Vector2i(floori(eye.x/GRID),floori(eye.z/GRID))
	var forward:=Vector2(-camera.global_basis.z.x,-camera.global_basis.z.z)
	var heading:=Vector2i(roundi(forward.x),roundi(forward.y))
	if last_cell==k and last_heading==heading:return
	var ahead:=k+heading*2
	var nearest:=Vector2i.ZERO
	var best:=1000
	for x in range(-2,3):
		for z in range(-2,3):
			var key:=k+Vector2i(x,z)
			if not wakeups.has(key) or not cells.has(key):continue
			var cost:=key.distance_squared_to(k)*2+key.distance_squared_to(ahead)
			if cost<best:nearest=key;best=cost
	if best<1000:
		_enter(nearest,wakeups[nearest])
	else:
		last_cell=k;last_heading=heading

func _enter(key:Vector2i,trigger:VisibleOnScreenNotifier3D)->void:
	if not cells.has(key):return
	_build(key)
	wakeups.erase(key)
	trigger.queue_free()
	if cells.is_empty():set_process(false)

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
