extends SceneTree
func _initialize():
	run.call_deferred()

func run():
	var state=root.get_node("GameState")
	var governor=root.get_node("PerfGovernor")
	for idx in 4:
		state.set_preset(idx)
		state.auto_resolution=false
		state.apply_settings()
		assert(state.preset_index()==idx)
		assert(is_equal_approx(root.mesh_lod_threshold,state.DETAIL[idx]))
		print("PRESET ",idx," detail=",root.mesh_lod_threshold," aa=",state.multisample," volume=",state.volume_mist)
	state.render_scale_index=2
	state.texture_index=0
	state.local_shadows=false
	state.volume_mist=false
	state.apply_settings()
	state.save_settings()
	state.set_preset(2)
	state.load_settings()
	state.apply_settings()
	for i in 5:await process_frame
	print("CUSTOM ",state.preset_index()," bias=",root.texture_mipmap_bias," scale=",root.scaling_3d_scale)
	assert(state.preset_index()==4 and state.render_scale_index==2 and not state.local_shadows and not state.volume_mist)
	assert(is_equal_approx(root.texture_mipmap_bias,.65))
	var panel=load("res://scripts/ui/settings_panel.gd").new()
	root.add_child(panel)
	for i in 5:await process_frame
	panel._choose_preset(2)
	panel._apply()
	for i in 5:await process_frame
	assert(state.preset_index()==2 and root.scaling_3d_scale==1.0 and root.texture_mipmap_bias==0.0)
	print("DISPLAY PASS")
	quit()
