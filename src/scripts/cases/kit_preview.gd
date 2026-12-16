extends TextureRect
## A disposable 3D viewport. No player, no inventory key events and no writing.
## Use exactly the live hand skeleton, wrist solve, shell, and world-scale tools.
const Rig := preload("res://scripts/cases/field_hand_rig.gd")
const Terminal := preload("res://scripts/cases/field_terminal_shell.gd")
const Finishes := preload("res://scripts/cases/kit_finishes.gd")
const Bench := preload("res://scripts/cases/kit_desk.gd")
var holder:Node
var target:SubViewport
var rig:Rig
var lamp:SpotLight3D
var shell:Terminal
var tool:=""
var issued:=""
var ambient:=false
var lit:=false
var angle:=Vector2.ZERO
var zoom:=1.0
var dragging:=false
var focus:=Vector3.ZERO
var grip_time:=0.0

func _ready() -> void:
	stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	mouse_filter=Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape=Control.CURSOR_DRAG
	set_process(false)

func _gui_input(event:InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_LEFT:dragging=event.pressed
		if event.pressed and event.button_index==MOUSE_BUTTON_WHEEL_UP:closer(.12)
		if event.pressed and event.button_index==MOUSE_BUTTON_WHEEL_DOWN:closer(-.12)
		accept_event()
	if event is InputEventMouseMotion and dragging:
		if (event.button_mask & MOUSE_BUTTON_MASK_LEFT)==0:
			dragging=false
			return
		rotate_to(angle+event.relative*.006)
		accept_event()

func closer(step:float) -> void:
	zoom=clampf(zoom+step,.80,1.66)
	_light_and_frame()

func rotate_to(a:Vector2) -> void:
	angle=a.clamp(Vector2(-.61,-.32),Vector2(.61,.32))
	_light_and_frame()

func set_light(on:bool) -> void:
	ambient=on
	_light_and_frame()

func torch_switch() -> void:
	lit=not lit
	grip_time=0.
	set_process(true)
	_light_and_frame()

var shutter:=false
var stop:=false
var beam:=0
func inspect_item(id:String,finish:String) -> void:
	if tool!=id or not is_instance_valid(target) or id not in Finishes.IDS:
		if tool!=id:
			zoom=1.
			angle=Vector2.ZERO
			lit=false
		set_process(false)
		tool=id
		issued=finish
		texture=null
		if is_instance_valid(holder):
			# Retire the camera and its materials together, after the last submitted frame.
			if is_instance_valid(target):target.render_target_update_mode=SubViewport.UPDATE_DISABLED
			holder.queue_free()
		shell=null
		rig=null
		lamp=null
		if DisplayServer.get_name()=="headless":return
		if tool in ["ap2","ls3"]:
			shell=Terminal.new()
			shell.recorder=id=="ap2"
			shell.preview_finish=finish
			shell.name="PreviewChassis"
			shell.hide()
			holder=shell
			add_child(holder)
			shell.prepare_office()
			target=shell.view
			# Physical grips use the same end pose as the in-game device.
			shell.age=1.
			shell._process(0.)
			rig=shell.arms[0][0]
		else:
			target=SubViewport.new()
			target.own_world_3d=true
			target.transparent_bg=true
			target.size=Vector2i(1080,860)
			target.msaa_3d=Viewport.MSAA_4X
			holder=target
			add_child(holder)
			rig=Rig.new()
			target.add_child(rig)
			rig.build()
			rig.field_chain=true
			rig.skin_mat.set_shader_parameter("gloved",true)
			if id not in Finishes.IDS:
				rig.hand.hide()
				var stand:=Node3D.new()
				target.add_child(stand)
				Bench.sample(stand,id,finish!="default")
			if id=="torch":
				lamp=SpotLight3D.new()
				target.add_child(lamp)
				lamp.light_color=Color("#ffe6ba")
				lamp.spot_range=1.86
				lamp.spot_angle=16.
				lamp.light_energy=2.14
				lamp.light_specular=.28
				var wall:=StandardMaterial3D.new()
				wall.albedo_color=Color("#212d32")
				wall.roughness=.84
				Geo.box(target,Vector3(3.,3.,.02),Vector3(0,0,-1.13),wall,Vector3.ZERO,false)
		texture=target.get_texture()
	issued=finish
	if is_instance_valid(shell):
		Finishes.fit(shell.chassis,id,finish)
	elif tool in Finishes.IDS:
		rig.equip(id,finish)
		rig.thumb_switch=0.
		_carried()
	_light_and_frame()

func _carried() -> void:
	rig.torch_origin=Vector3(.174,-.137,-.404)
	rig.pose(1.,0.,0.,Vector2.ZERO,1.)
	if tool=="camera":
		rig.hand.position+=Vector3(.097,-.142,-.344)
	elif tool!="torch":
		rig.hand.position=Vector3(.187,-.176,-.352)-rig.hand.basis*Rig.PIVOT
	rig.solve_arm(0.)
	var grip:=rig.hand.transform*rig.handle.transform
	focus=grip.origin
	if tool=="camera":
		focus+=grip.basis*Vector3(-.037,0,0)
	elif tool=="torch":
		var lens:=grip*Rig.TORCH_LENS
		lamp.position=lens
		rig.fit_shutter(shutter,stop,beam)
		lamp.spot_angle=11. if shutter and beam!=0 else 21.
		if shutter:
			lamp.light_energy=3.0
			lamp.spot_range=2.3
		lamp.look_at(lens+grip.basis.y.rotated(Vector3.UP,deg_to_rad(beam)))
		focus+=grip.basis.y*.019
	else:
		focus+=grip.basis.y*.032

func _light_and_frame() -> void:
	if not is_instance_valid(target):return
	var cam:=rig.camera
	var orbit:=Basis(Vector3.UP,-angle.x)*Basis(Vector3.RIGHT,-angle.y)
	if is_instance_valid(shell):
		cam.size=.251/zoom
		cam.position=orbit*Vector3(0,0,.52)
		cam.look_at(Vector3.ZERO)
	elif tool not in Finishes.IDS:
		cam.size=.55/zoom
		cam.position=orbit*Vector3(.07,.18,.72)
		cam.look_at(Vector3.ZERO)
	else:
		# Orbit about the actual grip. Crop the same eye projection rather
		# than changing the instrument scale, tip coordinates or finger pose.
		cam.set_perspective(26./zoom,.012,2.1)
		cam.position=focus+orbit*(-focus)
		cam.look_at(focus)
	if is_instance_valid(lamp):lamp.visible=lit
	rig.key_light.light_energy=.49 if ambient else 1.65
	rig.fill_light.light_energy=.42 if ambient else 1.27
	rig.key_light.light_color=Color("#9ab7d7") if ambient else Color("#ffdeae")
	rig.fill_light.light_color=Color("#a1cce1") if ambient else Color("#dae6fe")
	target.render_target_update_mode=SubViewport.UPDATE_ONCE

func _process(dt:float) -> void:
	if not is_instance_valid(lamp):
		set_process(false)
		return
	grip_time+=dt
	var t:=clampf(grip_time/.25,0.,1.)
	rig.thumb_switch=sin(t*PI)
	_carried()
	_light_and_frame()
	if t>=1.:set_process(false)
