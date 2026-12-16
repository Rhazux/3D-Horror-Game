extends TextureRect
## Orthographic camera photographs the physical chassis and both skinned hands
## into one depth buffer. The controls above the glass still receive native input.
const FRAME:=Vector2(1920,1080)
const GLASS:=Vector2(1336,782)
const CENTRE:=Vector2(960,534)
const RIG:=preload("res://scripts/cases/field_hand_rig.gd")
const LS3:=preload("res://assets/models/field_equipment/ls3.glb")
const AP2:=preload("res://assets/models/field_equipment/ap2.glb")
const Finishes:=preload("res://scripts/cases/kit_finishes.gd")
var recorder:=false
var preview_finish:=""
var chassis:Node3D
var dual_deck:=false
var arms:Array=[]
var holder:=Control.new()
var age:=0.
var view:SubViewport
var mount:Node3D
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	holder.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(holder)
	set_process(false)
	if DisplayServer.get_name()=="headless":return
	visibility_changed.connect(_visible)
	_visible()

func _visible()->void:
	if not is_visible_in_tree():
		set_process(false)
		if is_instance_valid(view):view.render_target_update_mode=SubViewport.UPDATE_DISABLED
		return
	_assemble()
	age=1. if GameState.calm_motion else 0.
	set_process(true)
	_process(0.)

func _process(dt:float)->void:
	age+=dt
	for i in arms.size():arms[i][0].grip_terminal(smoothstep(0.,.32,age-i*.042))
	mount.rotation.x=-.042*(1.-smoothstep(0.,.34,age))
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	if age>.39:set_process(false)

func fit_to(vp:Vector2,content:Control,terminal:bool)->void:
	# Change the physical framing and the interactive content together. Keep the
	# complete glass, including its rounded border, inside the smaller axis.
	var viewing_frame:=Vector2(1416,840) if GameState.reading_level()==2 else FRAME
	if GameState.reading_level()!=2 and get_viewport().get_window().size.y<900:
		viewing_frame=Vector2(1616,922)
	var ratio:=minf(vp.x/viewing_frame.x,vp.y/viewing_frame.y)
	size=FRAME*ratio
	holder.scale=Vector2.ONE*ratio
	position=(vp-size)*.5
	var page:=Vector2(1380,820) if terminal else Vector2(1750,1000)
	var centre:=Vector2(860,480) if terminal else Vector2(875,500)
	if recorder:
		page=Vector2(1580,890) if dual_deck else Vector2(1240,722)
		centre=page*.5
		content.size=page
	var k:=minf(GLASS.x/page.x,GLASS.y/page.y)*ratio
	content.scale=Vector2.ONE*k
	content.position=position+CENTRE*ratio-centre*k


# Allocate the LS-3 once behind the loading screen. Do not animate, play a
# transition or keep updating the hidden viewport while the officer is walking.
func prepare_office() -> void:
	if DisplayServer.get_name()=="headless" or not arms.is_empty():return
	_assemble()
	_process(0.)
	set_process(false)

func _assemble() -> void:
	if arms.is_empty():
		view=SubViewport.new()
		mount=Node3D.new()
		var panel:=SubViewportContainer.new()
		panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
		holder.add_child(panel)
		view.size=Vector2i(FRAME)
		view.transparent_bg=true
		view.msaa_3d=Viewport.MSAA_2X
		view.own_world_3d=true
		view.positional_shadow_atlas_size=0
		# The render target has a fixed pixel size even before a window resize.
		panel.custom_minimum_size = Vector2(view.size)
		panel.size = Vector2(view.size)
		panel.add_child(view)
		view.add_child(mount)
		var shell:Node3D=(AP2 if recorder else LS3).instantiate()
		mount.add_child(shell)
		chassis=shell
		var id:="ap2" if recorder else "ls3"
		var finish:=preview_finish if not preview_finish.is_empty() else Career.active_skin(Career.load_profile(),id)
		Finishes.fit(shell,id,finish)
		var label:=Label3D.new()
		label.text="AP-2    ARCHIVE RECORDER" if recorder else "COUNTY RECORDS    /    FIELD WORKSTATION LS-3"
		label.font=preload("res://assets/fonts/LiberationSans-Bold.ttf")
		label.font_size=42
		label.pixel_size=.000106
		label.outline_size=0
		label.shaded=false
		label.modulate=Color(.13,.14,.12)
		label.position=Vector3(-.059,.094,.01955) if recorder else Vector3(-.055,-.095,.0195)
		mount.add_child(label)
		for s in [1.,-1.]:
			var r:=RIG.new()
			mount.add_child(r)
			r.build(s>0.)
			r.skeleton.get_child(0).material_override.set_shader_parameter("on_terminal",true)
			var seat:=Node3D.new()
			mount.add_child(seat)
			seat.position=Vector3(s*.179,-.006,.022)
			seat.scale.x=s
			r.hand.reparent(seat,false)
			if s>0.:
				r.camera.size=.229
				r.camera.position=Vector3(0,0,.52)
				r.key_light.light_energy=.94
				r.fill_light.light_energy=.69
			arms.append([r,view])
