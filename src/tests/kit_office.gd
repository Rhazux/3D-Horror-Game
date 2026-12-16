extends Node
## Snapshot the career card, all eight instruments and the K quick overlay.
const Office:=preload("res://scripts/cases/records_office.gd")
var dest:=""
func _ready() -> void:
	if DataDir.is_default():
		get_tree().quit(4)
		return
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dest="):dest=a.trim_prefix("--dest=")
	if "--kit-720" in OS.get_cmdline_user_args():
		GameState.fullscreen=false
		GameState.window_resolution=Vector2i(1280,720)
		GameState.apply_settings()
		for i in 4:await get_tree().process_frame
		dest=dest.path_join("720")
		DirAccess.make_dir_recursive_absolute(dest)
		await get_tree().process_frame
	print("Office test actual size ",get_window().size)
	var prefix:="kit-office-"+str(Time.get_ticks_usec())+"-"
	Career.path=DataDir.p(prefix+"trial.json")
	CaseSession.archive_path=DataDir.p(prefix+"cases.json")
	var old:=FileAccess.open(Career.path,FileAccess.WRITE)
	old.store_string(JSON.stringify({"xp":760,"claimed":{},"equipment":{},"completed_codes":{}}))
	old.close()
	for kind:String in Career.TOOLS:
		if not Career.buy_skin(kind,"night"):
			push_error(Career.last_error)
			get_tree().quit(4)
			return
	var room:=Office.new()
	add_child(room)
	await save("career019")
	room.open_station("service")
	await save("service")
	if room.badge.visible:push_error("Overlay visible on book")
	room.close_page()
	if room.world.fitted_models.size()!=14 or room.badge.level_text!="4" or room.badge.rank_text!=Career.progress(Career.load_profile()).rank or room.badge.progress_text!="110 / 350 XP" or room.badge.amount!=str(Career.credits(Career.load_profile())) or not room.badge.is_visible_in_tree():
		push_error("Missing kit or incorrect rank")
		get_tree().quit(1)
		return
	for entry:Array in room.world.fitted_models:
		if entry[0].get_meta("finish_id","")!="night":
			push_error("Missing skin on "+entry[1])
			get_tree().quit(1)
			return
	room.quick_kit()
	await save("quick019")
	room.quick_host.get_node("EquipmentSkins")._dismiss()
	await get_tree().process_frame
	room.open_station("board")
	if room.travel:room.travel.custom_step(1.)
	await save("cork019")
	room.quick_kit()
	room.quick_host.get_node("EquipmentSkins")._dismiss()
	await get_tree().process_frame
	if room.page!=room.board:
		get_tree().quit(2)
		return
	room.close_page()
	room.open_station("kit")
	room.quick_kit()
	await save("deskKit019")
	room.desk_page.get_node("EquipmentSkins")._dismiss()
	await get_tree().process_frame
	room.close_page()
	room.enable_desk()
	room.camera.fov=52
	room.camera.make_current()
	room.camera.global_position=Vector3(3.43,1.975,-.92)
	room.camera.look_at(Vector3(3.43,.95,-1.45))
	await save("counter019")
	room.camera.fov=39
	room.camera.global_position=Vector3(3.765,1.93,-2.29)
	room.camera.look_at(Vector3(3.765,1.93,-3.99))
	await save("cabinet019")
	room.camera.fov=52
	room.camera.global_position=Vector3(-3.23,1.255,-.42)
	room.camera.look_at(Vector3(-3.46,.86,-.5))
	await save("folio019")
	print("KIT OFFICE PASSED / service card + 14 skin instances / K from room, dispatch and case")
	get_tree().quit()
func save(tag:String) -> void:
	if DisplayServer.get_name()=="headless" or dest.is_empty():return
	for i in 12:await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(dest.path_join(tag+".jpg"),.95)
