extends TextureRect
## Original fixed LS-3 bezel, independent skinned hands and live UI.
const FRAME := Vector2(1920,1080)
const GLASS := Vector2(1336,782)
const CENTRE := Vector2(960,534)
const RIG:=preload("res://scripts/cases/field_hand_rig.gd")
var arms:Array=[]
var age:=0.
var holder:=Control.new()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	texture = preload("res://assets/ui/workstation_ls3.png")
	self_modulate = Color(.90,.91,.92)
	holder.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(holder)
	set_process(false)
	if DisplayServer.get_name()=="headless":return
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://assets/shaders/ls3_bezel.gdshader")
	material=mat
	visibility_changed.connect(_visible)
	_visible()

func _visible()->void:
	if not is_visible_in_tree():
		set_process(false)
		for pair in arms:pair[1].render_target_update_mode=SubViewport.UPDATE_DISABLED
		return
	if arms.is_empty():
		for side in [-1.,1.]:
			var panel:=SubViewportContainer.new()
			panel.position=Vector2(1780.-180. if side>0. else 140.+180.,325)
			panel.scale=Vector2(side,1.)
			panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
			holder.add_child(panel)
			var v:=SubViewport.new()
			v.size=Vector2i(390,755)
			v.transparent_bg=true
			v.own_world_3d=true
			v.msaa_3d=Viewport.MSAA_2X
			v.positional_shadow_atlas_size=0
			panel.add_child(v)
			var r:=RIG.new()
			v.add_child(r)
			r.build()
			r.setup_terminal()
			arms.append([r,v])
	age=1. if GameState.calm_motion else 0.
	set_process(true)
	_process(0.)

func _process(delta:float)->void:
	age+=delta
	for i in arms.size():
		var r=arms[i][0]
		var v=arms[i][1]
		r.grip_terminal(smoothstep(.0,.32,age-i*.042))
		v.render_target_update_mode=SubViewport.UPDATE_ONCE
	if age>.39:set_process(false)

func fit_to(vp: Vector2, content: Control, terminal: bool) -> void:
	var ratio := minf(vp.x/FRAME.x,vp.y/FRAME.y)
	size = FRAME * ratio
	holder.scale=Vector2.ONE*ratio
	position = (vp-size)*.5
	var page := Vector2(1380,820) if terminal else Vector2(1750,1000)
	var centre := Vector2(860,480) if terminal else Vector2(875,500)
	var scale_factor := minf(GLASS.x/page.x,GLASS.y/page.y)*ratio
	content.scale = Vector2.ONE*scale_factor
	content.position = position + CENTRE*ratio - centre*scale_factor
