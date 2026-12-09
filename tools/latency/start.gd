extends Node
func _ready():run.call_deferred()
func run():
	var root:=get_tree().root
	var gs=root.get_node("GameState")
	var args:=OS.get_cmdline_user_args()
	var r:=Vector2i(1920,1080) if "high" in args else Vector2i(1024,576)
	gs.fullscreen=false
	gs.auto_resolution=false
	gs.window_resolution=r
	gs.set_preset(2)
	gs.apply_settings()
	root.size=r
	root.scaling_3d_scale=1.0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps=0
	print("LATENCY CAPTURE START")
	root.add_child(load(args[0]).new())
