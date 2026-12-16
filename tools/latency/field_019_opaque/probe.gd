extends Node
## Insert into an isolated copy of field_019/routes/driver.gd after reaching the test angle.
## The temporary masks below are for cost attribution only. Never export or benchmark these states.
func profile_surface():
	get_tree().paused = true
	var pool := {}
	var groups := {}
	var lamps := []
	var atlas := FileAccess.open(out.path_join("surface.csv"),FileAccess.WRITE)
	atlas.store_line("pass,mode,sample,gpu_ms,cpu_ms,draws")
	var anchor: Vector3 = actor.cam.global_position
	print("ANGLE ",actor.cam.global_transform)
	for source in game.find_children("*","Light3D",true,false):
		if not source.is_visible_in_tree() or not source.shadow_enabled or source.shadow_opacity <= 0.0: continue
		lamps.append(source)
		print("SOURCE ",source.get_class()," ",source.global_position," ",source.light_size," ",source.shadow_opacity)
	for o in game.find_children("*","MeshInstance3D",true,false):
		if not o.mesh or not o.is_visible_in_tree() or o.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:continue
		for surf in o.mesh.get_surface_count():
			var sm := o.get_active_material(surf) as StandardMaterial3D
			if not sm or not sm.albedo_texture or sm in pool:continue
			pool[sm]=[sm.normal_enabled,sm.roughness_texture,sm.texture_filter]
			var key=sm.albedo_texture.resource_path.get_file()
			groups[key]=groups.get(key,0)+1
	print("POOL ", pool.size()," ",groups.size()," SHADOWS ",lamps.size())
	lamps.sort_custom(func(a,b):return a.global_position.distance_squared_to(anchor)<b.global_position.distance_squared_to(anchor))
	var modes=["base","sun","spots","omnis","flash","all_shadows","no_nm","rough","aniso","end"]
	for lamp in mini(5,lamps.size()):
		print("NEAR ",lamp," ",lamps[lamp].get_class()," ",lamps[lamp].global_position)
		modes.insert(modes.size()-1,"light"+str(lamp))
	for rep in 2:
		for mode in modes:
			var restore := {}
			for idx in lamps.size():
				var l = lamps[idx]
				if mode=="all_shadows" or mode=="light"+str(idx) or (mode=="flash" and l==actor.flashlight) or (mode=="sun" and l is DirectionalLight3D) or (mode=="spots" and l is SpotLight3D) or (mode=="omnis" and l is OmniLight3D):
					restore[l]=l.shadow_opacity
					l.shadow_opacity=0.
			if mode in ["no_nm","rough","aniso"]:
				for sm in pool:
					if mode=="no_nm":sm.normal_enabled=false
					if mode=="rough":sm.roughness_texture=null
					if mode=="aniso":sm.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			for i in 58:await get_tree().process_frame
			for i in 90:
				await get_tree().process_frame
				atlas.store_line("%d,%s,%d,%.4f,%.4f,%d"%[rep,mode,i,RenderingServer.viewport_get_measured_render_time_gpu(rid),RenderingServer.viewport_get_measured_render_time_cpu(rid),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
			for l in restore:l.shadow_opacity=restore[l]
			if mode in ["no_nm","rough","aniso"]:
				for sm in pool:
					sm.normal_enabled=pool[sm][0]
					sm.roughness_texture=pool[sm][1]
					sm.texture_filter=pool[sm][2]
		modes.reverse()
	atlas.close()
	print("END_ISOLATION")
	get_tree().quit()
