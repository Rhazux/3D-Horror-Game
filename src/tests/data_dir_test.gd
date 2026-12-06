extends Node
## Oddělený profil: s --profil=X nebo --data-dir=… zapisuje hra jen tam (ověření cesty a nedotčených dat).
## godot --headless --path src res://tests/data_dir_test.tscn -- --profil=test
func _ready() -> void:
	var default_files := {}
	var dflt := ProjectSettings.globalize_path("user://")
	for n in ["case_save.json", "case_archive.json", "profile.json", "case_history_nc.json", "settings.cfg"]:
		var p := dflt.path_join(n)
		default_files[n] = FileAccess.get_modified_time(p) if FileAccess.file_exists(p) else -1
	print("profil: ", DataDir.root, " → ", DataDir.absolute())
	var CF = load("res://scripts/cases/case_file.gd")
	var NG = load("res://scripts/cases/nc_generator.gd")
	var f = CF.new(NG.from_code("N121-AAAAB-A"))
	f.save()
	Career.save_profile(Career.load_profile())
	CaseSession.archive_put(f.to_dict(), "rozpracovaný")
	NG.push_history(f.c)
	var wrote := []
	for n in ["case_save.json", "case_archive.json", "profile.json", "case_history_nc.json"]:
		if FileAccess.file_exists(DataDir.p(n)):
			wrote.append(n)
	var touched := []
	if not DataDir.is_default():
		for n: String in default_files:
			var p := dflt.path_join(n)
			var now := FileAccess.get_modified_time(p) if FileAccess.file_exists(p) else -1
			if now != default_files[n]:
				touched.append(n)
	print("zapsáno do profilu: ", wrote)
	print("výchozí složka dotčena: ", touched)
	print("PROFIL: " + ("PASS" if wrote.size() == 4 and touched.is_empty() and not DataDir.is_default() else "FAIL"))
	get_tree().quit()
