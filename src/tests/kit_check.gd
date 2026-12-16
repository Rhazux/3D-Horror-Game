extends Control
## Shop preview, persistent ownership and isolated profile. No purchases in a player profile.
const Shop := preload("res://scripts/cases/field_shop.gd")
var dest:=""
func _ready() -> void:
	if DataDir.is_default():
		get_tree().quit(4)
		return
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dest="):dest=a.trim_prefix("--dest=")
	var prefix:="kit-"+str(Time.get_ticks_usec())+"-"
	Career.path=DataDir.p(prefix+"trial.json")
	CaseSession.archive_path=DataDir.p(prefix+"cases.json")
	var old:=FileAccess.open(Career.path,FileAccess.WRITE)
	old.store_string(JSON.stringify({"xp":1350,"claimed":{},"equipment":{},"completed_codes":{}}))
	old.close()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await get_tree().process_frame
	Shop.open(self,Callable(),Callable())
	var page:=get_node("EquipmentSkins") as Shop
	if not check(page!=null and Career.credits(page.wallet)==1350,"migration"):return
	page._choose(1)
	page._order("pay")
	if not check(page.pending=="pay" and Career.credits(Career.load_profile())==1350,"confirmation"):return
	page._order("pay")
	if not check(Career.active_skin(Career.load_profile(),"torch")=="night" and Career.credits(page.wallet)==1325,"purchase"):return
	page._order("pay")
	page._order("pay")
	if not check(Career.credits(Career.load_profile())==1325,"duplicate"):return
	page._choose(0)
	page._order("equip")
	if not check(Career.active_skin(Career.load_profile(),"torch")=="default","restore"):return
	page._choose(1)
	page._order("all")
	page._order("all")
	if not check(Career.active_skin(Career.load_profile(),"torch")=="night" and Career.active_skin(Career.load_profile(),"camera")=="default","apply_owned"):return
	for i in Shop.Style.IDS.size():
		page._pick(i)
		for j in range(1,5):
			page._choose(j)
			if not check(page.preview.tool==Shop.Style.IDS[i] and page.preview.issued==Shop.Style.SKINS[j],"preview"):return
			await get_tree().process_frame
			if j==2:
				if i==0:page._switch()
				await save("tool%d"%i)
		page._compare()
		page._ambient()
		page._ambient()
	page._tab(true)
	for i in Shop.Bench.EXTRA.size():
		page._pick(i)
		page._order("extra")
		page._order("extra")
		var id:String=Shop.Bench.EXTRA[i]
		if not check(Career.extra_active(Career.load_profile(),id),"extra "+id):return
		if i>0:
			page._order("toggle")
			if not check(not Career.extra_active(Career.load_profile(),id),"toggle "+id):return
			page._order("toggle")
		await save("extra%d"%i)
	page._dismiss()
	await get_tree().process_frame
	if not check(not has_node("EquipmentSkins"),"close"):return
	print("KIT PREVIEW PASSED / 32 finishes / 6 extras / confirmation, duplicate, equip, apply owned, restore, toggle, close")
	get_tree().quit()
func check(ok:bool,what:String) -> bool:
	if not ok:
		push_error("Shop failure "+what+" "+Career.last_error)
		get_tree().quit(1)
	return ok
func save(tag:String) -> void:
	if DisplayServer.get_name()=="headless" or dest.is_empty():return
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(dest.path_join(tag+".jpg"),.95)
