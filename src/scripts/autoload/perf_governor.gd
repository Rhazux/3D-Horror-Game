extends Node
## Hlídač plynulosti: když grafická karta nestíhá 60 snímků za sekundu, sníží vnitřní
## rozlišení 3D scény a dopočítá obraz upscalerem FSR 2 (časové vyhlazení), takže obraz
## zůstane ostrý a se stejnými efekty. Když je rezerva, rozlišení zase vrátí na 100 %.
## Rozhraní (deník, menu, texty) se kreslí vždy v plném rozlišení.

const TARGET_FPS := 60.0
const MIN_SCALE := 0.55
const CHECK_EVERY := 0.6   # s

var scale := 1.0
var active := true
## Set while a paper surface in the 3D world is being read (office board): full 3D resolution.
var reading := false
var _acc := 0.0
var _n := 0
var _t := 0.0
var _cooldown := 0.0
var _applied_scale := -1.0
var _applied_msaa := -1
var _measuring := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args := OS.get_cmdline_user_args()
	if "--benchmark" in args or "--walk" in args or "--fixed-res" in args:
		active = false


func enabled() -> bool:
	return active and GameState.render_scale_index==0 and GameState.auto_resolution and RenderingServer.get_current_rendering_method()=="forward_plus" and not DisplayServer.get_name() == "headless"


func _process(delta: float) -> void:
	var needs_timing := enabled() and not reading
	if needs_timing != _measuring:
		_measuring = needs_timing
		RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), _measuring)
		_acc = 0.0
		_n = 0
		_t = 0.0
	if not needs_timing:
		scale = 1.0 if reading or not active else GameState.RENDER_SCALE[GameState.render_scale_index]
		_apply()
		return
	var gpu := RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid())
	if gpu > 0.0:
		_acc += gpu
		_n += 1
	_t += delta
	_cooldown = maxf(_cooldown - delta, 0.0)
	if _t >= CHECK_EVERY and _n > 0:
		var avg := _acc / _n
		var budget := 1000.0 / TARGET_FPS
		if avg > budget * 0.9 and scale > MIN_SCALE and _cooldown <= 0.0:
			# o kolik je karta pomalá, o tolik (plošně) snížit – rychlá reakce na propad
			var k := clampf(sqrt(budget * 0.8 / avg), 0.8, 0.96)
			scale = maxf(MIN_SCALE, snappedf(scale * k, 0.01))
			_cooldown = 1.0
		elif avg < budget * 0.6 and scale < 1.0 and _cooldown <= 0.0:
			scale = minf(1.0, scale + 0.05)
			_cooldown = 2.0
		_t = 0.0
		_acc = 0.0
		_n = 0
	_apply()


## Nastavení viewportu – mění se jen při změně (realokace bufferů je drahá).
func _apply() -> void:
	var vp := get_viewport()
	var want_msaa := GameState.multisample
	if scale < 0.999 and RenderingServer.get_current_rendering_method()=="forward_plus":
		want_msaa = Viewport.MSAA_DISABLED   # FSR 2 vyhlazuje sám
	if absf(scale - _applied_scale) > 0.001:
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2 if scale < 0.999 and RenderingServer.get_current_rendering_method()=="forward_plus" else Viewport.SCALING_3D_MODE_BILINEAR
		vp.scaling_3d_scale = scale
		_applied_scale = scale
	if want_msaa != _applied_msaa or vp.msaa_3d != want_msaa:
		vp.msaa_3d = want_msaa as Viewport.MSAA
		_applied_msaa = want_msaa
