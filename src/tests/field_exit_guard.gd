extends Node

const CF:=preload("res://scripts/cases/case_file.gd")
const NG:=preload("res://scripts/cases/nc_generator.gd")
var bad:=0

func check(ok:bool,msg:String):
	print("PASS " if ok else "FAIL ",msg)
	bad+=int(not ok)

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	if DataDir.is_default():
		get_tree().quit(4)
		return
	var actual:=CF.save_path()
	var archival:=CaseSession.archive_path
	var restore:bool="--resume-save" in OS.get_cmdline_user_args()
	if restore:
		var old:=CF.load_save()
		check(old.get("notes",{}).get("entry")=="latest note","live after restart")
		check(CaseSession.archive()[0].save==old,"archive after restart")
		CaseSession.pending_save=old
	else:
		if CF.has_save() or not CaseSession.archive().is_empty():get_tree().quit(5);return
		CaseSession.pending_case=NG.from_code("N119-ACY2B-A" if "--shift" in OS.get_cmdline_user_args() else "N218-AAAAA-A")
	var scene=load("res://scenes/case_game.tscn").instantiate()
	scene.leave_scene=false
	get_tree().root.add_child.call_deferred(scene)
	for i in 3000:
		await get_tree().process_frame
		if scene._ready_done and (restore or (scene._intro.visible and not scene._intro._locked)):break
	if not scene._ready_done:get_tree().quit(3);return
	if restore:
		check(scene.file.notes.get("entry")=="latest note","loaded in level")
		print("RESTART ",bad)
		GameState.quit_game(int(bad>0))
		return
	scene._intro._take()
	await get_tree().create_timer(.6,true).timeout
	scene.file.notes["entry"]="old note"
	check(scene._autosave(),"previous checkpoint")
	var old:=CF.load_save()
	var tmppath:=ProjectSettings.globalize_path(actual)+".tmp"
	check(DirAccess.make_dir_absolute(tmppath)==OK,"reject staging file")
	scene.file.notes["entry"]="latest note"
	scene.request_exit()
	await get_tree().create_timer(.4,true).timeout
	scene._exit_dialog._choose("shelve")
	await get_tree().process_frame
	check(not scene.report.get("shelved",false) and CaseSession.archive().is_empty(),"archive untouched on failed save")
	check(CF.load_save()==old and scene.file.notes.entry=="latest note","last copy and live note kept")
	if not scene.has_method("_stay_after_failure"):
		print("OLD EXIT ",bad)
		GameState.quit_game(int(bad>0));return
	check(scene._save_alert.visible and scene._depart=="office","retry prompt")
	scene._stay_after_failure()
	check(scene.player.controls_enabled and not get_tree().paused,"stay resumes")
	scene._finished("novy")
	check(scene._depart=="novy" and not CaseMenu.open_new_on_menu,"block next case")
	scene._stay_after_failure()
	scene._notification(NOTIFICATION_WM_CLOSE_REQUEST)
	check(not get_tree().auto_accept_quit and not GameState._quitting and scene._depart=="quit","window close vetoed")
	scene._stay_after_failure()
	scene.pause.open()
	scene.pause._leave("")
	check(scene._depart=="quit" and scene._save_alert.visible and not GameState._quitting,"pause quit vetoed")
	scene._stay_after_failure()
	scene.pause.close()
	await scene._submit()
	check(scene._depart=="submit" and scene._save_alert.visible and scene.file.result.is_empty(),"blocked submission retains draft")
	scene._stay_after_failure()
	check(DirAccess.remove_absolute(tmppath)==OK,"restore writes")
	CaseSession.archive_path=DataDir.p("missing_folder/archive.json")
	await scene._submit()
	check(scene._depart=="submit" and scene.file.result.is_empty() and not scene.file.solved,"archive failure cannot close report")
	scene._stay_after_failure()
	scene._shelve()
	check(not scene.report.get("shelved",false) and scene._save_alert.visible,"blocked archive stays in case")
	check(CF.load_save().notes.entry=="latest note","fresh complete save before retry")
	CaseSession.archive_path=archival
	scene._retry_departure()
	check(scene.report.get("shelved",false) and not scene._save_alert.visible,"retry accepted")
	var rows:=CaseSession.archive()
	check(rows.size()==1 and rows[0].save==CF.load_save(),"single identical generation")
	print("EXIT RESULT ",bad)
	GameState.quit_game(int(bad>0))
