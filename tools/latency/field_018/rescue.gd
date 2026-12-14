extends SceneTree
func _initialize():
	probe.call_deferred()

func probe():
	var dir=load("res://scripts/autoload/data_dir.gd")
	if not Array(OS.get_cmdline_user_args()).any(func(a):return a.begins_with("--data-dir=")):
		quit(3)
		return
	var model=load("res://scripts/cases/case_file.gd")
	model.save_path_override=dir.p("isolated_slot_018.json")
	var gen=load("res://scripts/cases/nc_generator.gd")
	var c:=Dictionary(gen.from_code("N115-AFR4U-A"))
	var a=model.new(c)
	a.run_id="slot-probe"
	if not a.save():quit(4);return
	var path:String=model.save_path()
	var notes:Dictionary={"test":"second"}
	a.notes=notes
	if not a.save():quit(5);return
	var b=model.from_dict(model.load_save())
	if not b.notes.has("test"):quit(6);return
	var f:=FileAccess.open(path+".tmp",FileAccess.WRITE)
	f.store_string("{")
	f.close()
	if model.load_save().notes!=notes:quit(7);return
	f=FileAccess.open(path,FileAccess.WRITE)
	f.store_string("{")
	f.close()
	if model.load_save().is_empty() or not model.load_save().notes.is_empty():quit(8);return
	if not a.save():quit(9);return
	# Simulate a write failure by reserving the staging path as a directory.
	var block:=ProjectSettings.globalize_path(path+".tmp")
	if DirAccess.make_dir_absolute(block)!=OK:quit(10);return
	var failed:bool=not a.save()
	DirAccess.remove_absolute(block)
	if not failed or model.load_save().notes!=notes:quit(11);return
	model.clear_save()
	if model.has_save():quit(12);return
	print("PASS two reads / interruption / damaged primary / write refused / clear")
	quit()
