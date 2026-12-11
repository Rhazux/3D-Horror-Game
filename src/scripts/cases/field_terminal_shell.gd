extends TextureRect
## One registered, non-interactive grip and bezel under live Controls.
## No separate moving camera, CSG faces or independently rounded viewport.
const FRAME := Vector2(1920,1080)
const GLASS := Vector2(1336,782)
const CENTRE := Vector2(960,534)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	texture = preload("res://assets/ui/workstation_ls3.png")
	self_modulate = Color(.90,.91,.92)

func fit_to(vp: Vector2, content: Control, terminal: bool) -> void:
	var ratio := minf(vp.x/FRAME.x,vp.y/FRAME.y)
	size = FRAME * ratio
	position = (vp-size)*.5
	var page := Vector2(1380,820) if terminal else Vector2(1750,1000)
	var centre := Vector2(860,480) if terminal else Vector2(875,500)
	var scale_factor := minf(GLASS.x/page.x,GLASS.y/page.y)*ratio
	content.scale = Vector2.ONE*scale_factor
	content.position = position + CENTRE*ratio - centre*scale_factor
