extends Node

const FieldKit := preload("res://scripts/cases/field_kit.gd")
var failures := 0
var checks := 0

func verify(ok:bool,what:String) -> void:
	checks += 1
	if not ok:
		print("FAIL ", what)
		failures += 1

func settle() -> void:
	for frame in 6:
		await get_tree().process_frame

func _ready() -> void:
	if DataDir.is_default():
		get_tree().quit(4)
		return
	GameState.field_address = "hudba"
	GameState.calm_motion = true
	for scale in 3:
		GameState.text_large = scale > 0
		GameState.close_reading = scale == 2
		GameState.inventory.clear()
		GameState.inventory.append("karta")
		var hud := HUD.new()
		add_child(hud)
		var inset := MarginContainer.new()
		inset.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		inset.add_theme_constant_override("margin_bottom",16)
		hud.add_child(inset)
		var dock := VBoxContainer.new()
		dock.alignment = BoxContainer.ALIGNMENT_END
		inset.add_child(dock)
		var kit := FieldKit.new()
		dock.add_child(kit)
		hud.attach_field_kit(kit)
		kit.select("lift_tape",false)
		await settle()
		verify(hud._inv.get_child_count()==1,"restored card")
		GameState.add_item("opis")
		await settle()
		var screen := hud._inv.get_viewport_rect()
		for expanded in [false,true]:
			if expanded:kit.toggle()
			await settle()
			verify(hud._inv.get_child_count()==2,"both credentials")
			var prior := Rect2()
			for item in hud._inv.get_children():
				var rect:Rect2 = item.get_global_rect()
				verify(rect.position.x>screen.size.x*0.5 and rect.end.y<screen.size.y*0.5,"upper right")
				verify(absf(rect.end.x-screen.end.x+48.0)<1,"right margin")
				verify(not rect.intersects(kit.get_global_rect()) and not rect.intersects(prior),"tray and neighbour")
				verify(not rect.intersects(hud._obj_box.get_global_rect()),"objective")
				verify(item.get_child(0).get_child(0).texture != null,"icon")
				var label:Label = item.get_child(0).get_child(1)
				verify(rect.encloses(label.get_global_rect()) and not label.text.is_empty(),"label")
				prior = rect
			print("ACCESS ",scale," ",expanded," ",screen.size," ",hud._inv.get_global_rect()," ",kit.get_global_rect())
		hud.show_title("Greywick Picture House","N217-AAPYM-A")
		await settle()
		verify(not hud._inv.get_global_rect().intersects(hud._title.get_global_rect()),"arrival")
		GameState.remove_item("opis")
		await settle()
		verify(hud._inv.get_child_count()==1,"consumed key")
		GameState.remove_item("karta")
		await settle()
		verify(hud._inv.get_child_count()==0,"empty")
		hud.queue_free()
		await settle()
	print("ACCESS HUD ",checks," failures ",failures)
	get_tree().quit(int(failures>0))
