extends Node
# GPU-enabled measurement of the actual office and field views. One fresh process per address.
var game
var site:=-1
var target:=""
var detail:Dictionary={"ui":[],"frames":[]}
var version:=3
var night:=false
var native:=false
var large:=false
var probe
func _ready():run.call_deferred()
func settle(n:int) -> void:
	for i in n:await get_tree().process_frame
func ui_sample(label:String, action:Callable,repeat:int) -> void:
	await settle(12)
	var begin:=Time.get_ticks_usec()
	action.call()
	var built:=Time.get_ticks_usec()
	await RenderingServer.frame_post_draw
	var drawn:=Time.get_ticks_usec()
	await get_tree().process_frame
	detail.ui.append({"action":label,"repeat":repeat,"build_ms":(built-begin)/1000.,"to_draw_ms":(drawn-begin)/1000.,"frame_ms":get_tree().root.get_process_delta_time()*1000.})
func run():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--site="):site=int(arg.substr(7))
		if arg.begins_with("--json="):target=arg.substr(7)
		if arg=="--night":night=true
		if arg=="--reference-sf1":version=1
		if arg=="--native":native=true
		if arg=="--large":large=true
	if target=="":get_tree().quit(2);return
	var gs=get_tree().root.get_node("GameState")
	gs.text_large=large
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	if native:get_tree().root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	var start:int=game.boot_time
	await RenderingServer.frame_post_draw
	detail.office_load_ms=(Time.get_ticks_usec()-start)/1000.
	if site>=0:
		start=Time.get_ticks_usec()
		var files=load("res://shelved/district_case.gd")
		game.mode="night" if night else "cold"
		game.depart(files.code_for(site,3,0,version))
		while game.ui.page!="Opening file":await get_tree().process_frame
		await RenderingServer.frame_post_draw
		detail.field_load_ms=(Time.get_ticks_usec()-start)/1000.
		game.free_look()
	probe=load("res://scripts/dev/benchmark.gd").BufferProbe.new()
	probe.effect_callback_type=CompositorEffect.EFFECT_CALLBACK_TYPE_POST_OPAQUE
	var comp:=Compositor.new();comp.compositor_effects=[probe];game.cam.compositor=comp
	await settle(24)
	var locations:Array=game.world.centres
	for pass_index in 2:
		for i in locations.size():
			# Record a slow pan from ordinary eye height, then a short walk within that space.
			game.player.position=locations[i]+Vector3(0,.01,1.8)
			game.player.rotation.y=0
			await settle(3)
			var last:=Time.get_ticks_usec()
			var duration:=0.0
			while duration<1.6:
				game.player.rotate_y(get_tree().root.get_process_delta_time()*.62)
				if duration>=.55 and duration<1.0:Input.action_press("move_forward")
				else:Input.action_release("move_forward")
				await get_tree().process_frame
				var now:=Time.get_ticks_usec();var dt:float=(now-last)/1000.;last=now;duration+=dt/1000.
				detail.frames.append([pass_index,game.world.room_names[i],dt])
			Input.action_release("move_forward")
	if site<0:
		for repeat in 3:
			for page in ["Planning Board","Equipment Counter","Case Archive","Field Manual"]:
				var act:Callable=game.focus_board if page=="Planning Board" else game.ui.open.bind(page)
				await ui_sample(page,act,repeat);game.free_look()
	else:
		if night:
			for i in 2:await ui_sample("Switch supply branch",game.supply.switch_branch,i)
		game.run.found=game.c.records.keys()
		for repeat in 3:
			for page in ["Evidence & Suspects","Collected","Field kit"]:
				await ui_sample(page,game.ui.open.bind(page),repeat);game.free_look()
		game.ui.open("Confirm submission")
		await ui_sample("Submit and archive",game.ui.submit,0)
		await ui_sample("Return to office",game.office,0)
		await ui_sample("Open updated archive",game.ui.open.bind("Case Archive"),0)
	detail.mode="Night Shift" if night else "Cold Case"
	detail.case_version=version
	detail.renderer=RenderingServer.get_current_rendering_method()
	detail.gpu=RenderingServer.get_video_adapter_name()
	detail.window=[get_tree().root.size.x,get_tree().root.size.y];detail.logical=[get_tree().root.get_visible_rect().size.x,get_tree().root.get_visible_rect().size.y]
	detail.texture=[get_tree().root.get_texture().get_width(),get_tree().root.get_texture().get_height()]
	detail.buffers=probe.dimensions
	detail.large=large;detail.native=native
	detail.quality={"high":gs.high_quality,"gi":gs.gi,"reflections":gs.reflections,"msaa_enum":gs.multisample,"render_scale":get_tree().root.scaling_3d_scale}
	detail.vram_mib=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)/1048576.
	var f:=FileAccess.open(target,FileAccess.WRITE);f.store_string(JSON.stringify(detail));f.close()
	print("BENCHMARK SAVED ",target)
	gs.quit_game()
