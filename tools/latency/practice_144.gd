extends Node
var out: String
func _ready():
	process_mode=PROCESS_MODE_ALWAYS
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.substr(6)
	run.call_deferred()
func snap(n):
	await get_tree().create_timer(.45).timeout
	if DisplayServer.get_name()!="headless":
		get_viewport().get_texture().get_image().save_jpg(out.path_join(n+".jpg"),.94)
func action(s):
	var e:=InputEventAction.new()
	e.action=s;e.pressed=true
	get_tree().root.push_input(e,true)
	e.pressed=false
	get_tree().root.push_input(e,true)
	await get_tree().process_frame
func key(k):
	var e:=InputEventKey.new()
	e.physical_keycode=k;e.pressed=true
	get_tree().root.push_input(e,true)
	e.pressed=false
	get_tree().root.push_input(e,true)
	await get_tree().process_frame
func click(box,caption):
	for btn in box.find_children("*","Button",true,false):
		if btn.text.contains(caption) and btn.is_visible_in_tree():
			btn.pressed.emit()
			await get_tree().process_frame
			return
	print("FAIL button ",caption)
func run():
	await get_tree().create_timer(2).timeout
	var office=get_tree().current_scene
	print("OFFICE ",office)
	office.open_station("practice")
	await snap("handbook")
	await click(office.desk_page,"Practise")
	var drill=office.page
	await snap("tray")
	await action("flashlight")
	await action("interact")
	await action("journal")
	await snap("document")
	await click(drill,"Turn over")
	await click(drill,"Put the sheet")
	await key(KEY_2)
	await snap("swab")
	await action("interact")
	await get_tree().create_timer(.90).timeout
	await key(KEY_3)
	await snap("brush")
	await action("interact")
	await get_tree().create_timer(1.15).timeout
	await action("journal")
	await click(drill,"Prepare Blood")
	await click(drill,"Compare   ·   Casey")
	await click(drill,"Prepare Fingerprint")
	await snap("compare")
	await click(drill,"Compare   ·   Rowan")
	await click(drill,"Practise tweezers")
	await snap("kit")
	for i in 5:
		await action("interact")
		await get_tree().create_timer(.80).timeout
	await action("interact")
	await snap("tape")
	await click(drill.training_deck,"Next change")
	await click(drill.training_deck,"Next change")
	await click(drill.training_deck,"Add Time")
	await key(KEY_X)
	await click(drill,"Parallel grooves")
	await click(drill,"Check Rowan")
	await click(drill,"Add 21:08")
	await click(drill,"Rowan")
	await click(drill,"Duty sheet")
	await click(drill,"Fingerprint")
	await snap("report")
	await click(drill,"Take report")
	await action("interact")
	await snap("receipt")
	if not drill.done or not drill.verified_kit or drill.step!=6:print("FAIL drill")
	print("DRILL ",drill.step," ",drill.done," ",drill.f.draft)
	await action("ui_cancel")
	await get_tree().process_frame
	print("CLOSED ",office.page==null," ",office.player.controls_enabled)
	get_node("/root/GameState").quit_game()
