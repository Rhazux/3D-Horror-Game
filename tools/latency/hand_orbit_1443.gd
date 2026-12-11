extends Node
# External QA camera. Uses the same rig, skin, tool factory and animation code as the game.
var out:=""
func _ready():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.substr(6)
	run.call_deferred()
func run():
	var gs=get_node("/root/GameState")
	gs.calibrated=true
	gs.fullscreen=false
	gs.window_resolution=Vector2i(1280,900)
	gs.auto_resolution=false
	gs.vsync=false
	gs.frame_limit=0
	gs.apply_settings()
	for i in 8:await get_tree().process_frame
	var viewport:=SubViewport.new()
	viewport.size=Vector2i(1280,900)
	viewport.own_world_3d=true
	viewport.msaa_3d=Viewport.MSAA_4X
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	add_child(viewport)
	var r=load("res://scripts/cases/field_hand_rig.gd").new()
	viewport.add_child(r)
	r.build()
	r.camera.size=.281
	r.camera.position=Vector3(.043,-.108,.56)
	for child in r.get_children():
		if child is WorldEnvironment:
			child.environment.background_color=Color("#20292b")
	var frames:=0
	for kind in ["lift_tape","tweezers","sample","print"]:
		r.equip(kind)
		for k in 144:
			var spin:float=-.96+.96*smoothstep(11.,65.,k)+.55*smoothstep(88.,143.,k)
			var pressure:=smoothstep(62.,84.,k)*(1.-smoothstep(103.,123.,k))
			r.jaw_pressure=pressure
			r.pose(smoothstep(4.,44.,k),pressure,k/60.,Vector2.ZERO,.8)
			r.hand.transform=Transform3D(Basis(Vector3.UP,spin),Vector3.ZERO)*r.hand.transform
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var im:=viewport.get_texture().get_image()
			im.save_jpg(out.path_join("frame%04d.jpg"%frames),.96)
			if k==75:im.save_jpg(out.path_join(kind+".jpg"),.98)
			frames+=1
	print("ROTATION ",frames)
	gs.quit_game()
