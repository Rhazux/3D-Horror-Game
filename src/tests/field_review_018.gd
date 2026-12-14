extends Control
## F6 only. Uses the real scenes, layouts, lighting, hands and equipment.
const GEN := preload("res://scripts/cases/nc_generator.gd")
const SITES := {
	"Records office": "",
	"St. Anne’s Hospital": "N115-AF3FC-A",
	"Greywick Picture House": "N215-AF7BQ-A",
	"North Quay": "N315-AFZVL-A",
	"Blackthorn Chapel": "N415-AFUFG-A"}
func _ready() -> void:
	if DataDir.is_default():
		push_error("Review requires its own data directory. Launch tests/field_review_018.tscn with -- --profil=review-018.")
		get_tree().quit(4)
		return
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	var bg:=ColorRect.new()
	bg.color=Color("#071b1a")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var frame:=CenterContainer.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(frame)
	var list:=VBoxContainer.new()
	list.add_theme_constant_override("separation",14)
	frame.add_child(list)
	var label:=Label.new()
	label.text="FIELD REVIEW     /     "+str(ProjectSettings.get_setting("application/config/build_id"))
	label.add_theme_font_override("font",preload("res://assets/fonts/Anton-Regular.ttf"))
	label.add_theme_font_size_override("font_size",46)
	label.add_theme_color_override("font_color",Color("#efd198"))
	list.add_child(label)
	var help:=Label.new()
	help.text="Isolated review profile   ·   F6 to restart   ·   J field computer   ·   M map"
	help.add_theme_font_size_override("font_size",20)
	list.add_child(help)
	for site:String in SITES:
		var b:=Button.new()
		b.text=site+"      "+str(SITES[site])
		b.add_theme_font_size_override("font_size",24)
		b.custom_minimum_size.y=64
		b.pressed.connect(visit.bind(SITES[site]))
		list.add_child(b)
		if SITES[site]=="":b.grab_focus()
	print("REVIEW ISOLATED ",SITES.size())
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--review-code=") and arg.trim_prefix("--review-code=") in SITES.values():
			visit.call_deferred(arg.trim_prefix("--review-code="))
func visit(code:String) -> void:
	GameState.calibrated=true
	if code=="":
		GameState.change_scene("res://scenes/records_office.tscn")
		return
	if not CaseSession.shelve_current():
		push_error("Unable to preserve review session")
		return
	CaseSession.pending_case=GEN.from_code(code)
	GameState.change_scene("res://scenes/case_game.tscn")
