extends SceneTree
func _initialize():
	for p in ["cases/case_game","cases/case_menu","cases/original_case_hospital","cases/records_office_world","ui/settings_panel","cases/workshop","cases/period_stations"]:
		if not load("res://scripts/"+p+".gd").can_instantiate():quit(1);return
	quit()
