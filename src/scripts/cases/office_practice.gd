extends "res://scripts/cases/case_journal.gd"
## A local worksheet. No GameState case, career, archive or save path.
const SampleFile = preload("res://scripts/cases/case_file.gd")
var step := 0
var feedback := ""
var held := ""
var done := false
var training_deck: CasePlayer
var tool_prop: Node3D
var doing := false
var verified_kit := false
var lamp: SpotLight3D
var objects := {}
var desk_camera: Camera3D
var tray: Node3D
var instruction := Label.new()
const ITEMS := ["card","blood","key"]
const DIRECTIONS := [
	"{flashlight}   Switch on your torch and check the practice tray.",
	"E   Read the duty sheet on the left.",
	"J   Open the sheet in your field computer.",
	"{tool_sample}   Select the swab.   E   Collect the stain in the centre.",
	"{tool_print}   Select the brush.   E   Lift the print on the right.",
	"J   Open your field computer and compare both samples.",
	"E   Hand the report to the desk officer. In the field use the street exit.",
	"E   Take out tweezers for the cord on the left.",
	"E   Take out lifting tape for the navy fibres in the centre.",
	"E   Photograph the marks on the right.",
	"E   Open the practice tape. Log the double click on the timeline, then press X."
]
func start(camera_3d: Camera3D,board: Node3D) -> void:
	desk_camera=camera_3d
	tray=board
	lamp=SpotLight3D.new()
	lamp.light_energy=1.0
	lamp.spot_angle=32
	lamp.spot_range=2.4
	lamp.visible=false
	desk_camera.add_child(lamp)
	var records := [
		{"id":"card","kind":"doc","title":"Duty sheet","front":"21:08    Rowan signed the key out. At 21:14 the key was sealed in its return envelope.","back":"The duty nurse dressed Casey’s cut at 20:45. The stain was already on the tray before the key was issued.","facts":[{"t":"profiles","kind":"krev","map":{"casey":["A","Rh+","K"],"rowan":["B","Rh+","K"]}},{"t":"profiles","kind":"otisk","map":{"casey":["Arch","9","Scar"],"rowan":["Loop","9","Scar"]}}]},
		{"id":"blood","kind":"sample","code":"B1","marks":["A","Rh+","K"]},
		{"id":"key","kind":"print","code":"P1","marks":["Loop","9"]}]
	var second := [
		{"id":"cord","kind":"trait","trait":"B","method":"sample","title":"Waxed cord"},
		{"id":"fibres","kind":"trait","trait":"C","method":"sample","title":"Navy fibres"},
		{"id":"image","kind":"trait","trait":"A","method":"photo","title":"Parallel grooves"},
		{"id":"lesson","kind":"tape","title":"Practice tape","recording":{"device":"office camera","clock":"training clock","start":480,"length":16,"audio":true,"events":[
			{"t":3,"text":"A single click.","sound":"rele1","flicker":1},
			{"t":9,"text":"A double click. The desk lamp dims twice.","sound":"rele2","common":true,"flicker":2}]}}]
	for record in second: records.append(record)
	for record in records:
		record.room="office"
		if not record.has("title"):record.title=record.id.capitalize()
	f=SampleFile.new({"lang":"en","room_names":{"office":"Practice desk"},"persons":[{"id":"casey","name":"Casey"},{"id":"rowan","name":"Rowan"}],"victim":{"name":"Training"},"evidence":records})
	for i in records.size():
		var obj=preload("res://scripts/cases/case_evidence.gd").new()
		obj.configure(records[i])
		obj.position = Vector3(((i%3)-1)*.384,.015,0)
		obj.visible=i<3
		obj.scale=Vector3.ONE*.85
		tray.add_child(obj)
		obj.collision_layer=0
		objects[records[i].id]=obj
	training_deck=CasePlayer.new()
	training_deck.setup(f,false)
	get_parent().add_child(training_deck)
	training_deck.closed.connect(_after_tape)
	get_parent().add_child(instruction)
	instruction.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	instruction.offset_top=-115
	instruction.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	instruction.add_theme_font_size_override("font_size",21)
	instruction.add_theme_constant_override("outline_size",6)
	instruction.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_world()

func _exit_tree() -> void:
	for item in [instruction,lamp,tray,training_deck,tool_prop]:
		if is_instance_valid(item):item.queue_free()

func _world() -> void:
	hide()
	instruction.show()
	var direction: String = DIRECTIONS[step]
	for pair: Array in [["{flashlight}","flashlight"],["F   ","flashlight"],["J   ","journal"],["{tool_sample}","tool_sample"],["{tool_print}","tool_print"],["E   ","interact"]]:
		var spaces: String = "   " if str(pair[0]).ends_with("   ") else ""
		direction=direction.replace(pair[0],preload("res://scripts/cases/case_brief.gd").key_name(pair[1])+spaces)
	instruction.text=tr("Practice · The returned key   /   Esc to leave")+"\n"+direction+("    ✓ "+tr("Tool ready") if held!="" else "")

func _take_tool(obj:Node3D)->void:
	if is_instance_valid(tool_prop):
		tool_prop.hide()
		tool_prop.queue_free()
	tool_prop=preload("res://scripts/cases/field_grip_view.gd").new()
	desk_camera.add_child(tool_prop)
	tool_prop.setup(desk_camera,held)
	obj.set_meta("practice_grip",tool_prop)

func _release_tool(obj:Node3D)->void:
	if obj.has_meta("practice_grip"):obj.remove_meta("practice_grip")
	if is_instance_valid(tool_prop):
		tool_prop.hide()
		tool_prop.queue_free()

func _kit_start() -> void:
	for id in objects: objects[id].visible=id in ["cord","fibres","image"]
	step=7
	_world()

func _kit_use() -> void:
	if doing:return
	if step==10:
		instruction.hide()
		f.collect("lesson","office",0)
		training_deck.open_player("lesson")
		return
	var id: String = ["cord","fibres","image"][step-7]
	var obj=objects[id]
	if step<9 and held=="":
		held="tweezers" if step==7 else "lift_tape"
		_take_tool(obj)
		instruction.text="E   Close the tweezers on the cord." if step==7 else "E   Press the tape onto the fibres."
		return
	doing=true
	await obj.interact(null)
	if not is_inside_tree():return
	_release_tool(obj)
	obj.collected=true
	f.collect(id,"office",0)
	held=""
	step+=1
	doing=false
	if step==10:
		for key in objects:objects[key].visible=key=="lesson"
		objects.lesson.position.x=0
	_world()

func _after_tape() -> void:
	if not f.timeline_notes.any(func(note):return note.get("recording_id")=="lesson" and int(note.t)==489):
		_world()
		instruction.text="E   Try again. Use Next change until you hear two clicks. Add Time to Timeline, then X."
		return
	step=5
	show()
	_redraw()

func _input(event: InputEvent) -> void:
	if not is_instance_valid(lamp) or training_deck.visible or (event is InputEventKey and event.echo):return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		closed.emit()
		return
	if visible or doing:return
	if step>=7:
		get_viewport().set_input_as_handled()
		if event.is_action_pressed("interact"):_kit_use()
		return
	if event.is_action_pressed("flashlight"):
		lamp.visible=not lamp.visible
		if step==0:step=1
	elif event.is_action_pressed("journal") and step in [2,5]:
		get_viewport().set_input_as_handled()
		instruction.hide()
		show()
		_redraw()
		return
	elif (step==3 and event.is_action_pressed("tool_sample")) or (step==4 and event.is_action_pressed("tool_print")):
		held="sample" if step==3 else "print"
		_take_tool(objects["blood" if step==3 else "key"])
		GameState.play_2d("paper",-12)
	elif event.is_action_pressed("interact"):
		if step==6:
			done=true
			instruction.hide()
			show()
			_redraw()
			get_viewport().set_input_as_handled()
			return
		if step==1 or (step in [3,4] and held!=""):
			var id: String = {1:"card",3:"blood",4:"key"}[step]
			if step in [3,4]:
				doing=true
				await objects[id].interact(null)
				if not is_inside_tree():return
				_release_tool(objects[id])
				doing=false
			f.collect(id,"office",0)
			objects[id].collected=true
			if step==1:GameState.play_2d("paper",-10)
			held=""
			step+=1
	else:return
	get_viewport().set_input_as_handled()
	_world()

func _unhandled_input(event:InputEvent) -> void:
	if training_deck.visible:return
	if event.is_action_pressed("journal"):
		get_viewport().set_input_as_handled()
		if visible and not done:_world()

func _action(label:String,callable:Callable) -> void:
	var b:=_ink_button(label,22)
	b.pressed.connect(callable)
	_right.add_child(b)

func _redraw() -> void:
	_dirty=false
	_book.show()
	_crt.hide()
	_clear(_left)
	_clear(_right)
	_left.add_child(_heading("The returned key",46))
	_left.add_child(_para("TRAINING ONLY   /   No save, reward or archive entry",18,RED))
	_left.add_child(_para("Who last signed out the key? Separate the older stain from the later handover.",24,INK))
	_left.add_child(_sheet(f.ev("card").back if _flip else f.ev("card").front,_flip))
	var flip:=_ink_button("Show front" if _flip else "Turn over",20)
	flip.pressed.connect(func(): _flip=not _flip;_turned.card=true;_redraw())
	_left.add_child(flip)
	for row:Dictionary in f.lab_results:
		_left.add_child(_para(f.display_comparison(row),18,INK_BLUE))
	if done:
		_right.add_child(_heading("Report received",38))
		_right.add_child(_para("Rowan signed at 21:08 and the print is consistent with contact. Casey’s blood predates the handover. Only the duty sheet establishes the time.",24,INK))
		_right.add_child(_para("In a live case, return to the street door marked on the Field Guide plan. Press E, check your citations, then confirm Submit & Leave. Open Archive in the office to review the result.",21,INK_BLUE))
		_action("Return to office",func(): closed.emit())
		return
	_right.add_child(_heading("Practice   /   Esc to leave",30))
	if step==2:
		_right.add_child(_para("Read both sides. The reverse changes the meaning of the blood sample.",23,INK))
		if _turned.has("card"):_action("Put the sheet down",func(): step=3;_world())
		return
	for id:String in ["blood","key"]:
		var rec:Dictionary=f.ev(id)
		var what:="Blood" if id=="blood" else "Fingerprint"
		if not f.processed.has(id):
			_action("Laboratory   /   Prepare "+what,func():f.processed[id]=true;_redraw())
			return
		_right.add_child(_para("%s   ·   %s" % [what," / ".join(rec.marks)],21,INK))
		if not f.lab_results.any(func(r):return r.trace==id and r.result=="shoda"):
			for pid:String in ["casey","rowan"]:
				var ref:Array=f.references(f.trace_kind(id))[pid]
				_action("Compare   ·   %s   [ %s ]"%[f.person(pid).name," / ".join(ref)],func():
					f.lab_compare_ref(id,pid)
					if f.lab_results.size()>5:f.lab_results.pop_front()
					_redraw())
			return
	if not f.has("cord"):
		_action("Practise tweezers, tape, camera and recorder (optional)",_kit_start)
	if f.has("cord") and not verified_kit:
		_right.add_child(_para("Field Guide   /   A · parallel grooves     B · waxed cord     C · navy fibres",21,INK_BLUE))
		_right.add_child(_para("Which marks did you photograph? The other two samples came from the tweezers and lifting tape.",22,INK))
		for choice: String in ["Waxed cord","Parallel grooves","Navy fibres"]:
			_action(choice,func():
				verified_kit=choice=="Parallel grooves"
				feedback="" if verified_kit else "That fragment was collected physically. Look for the tool marks."
				_redraw())
		_right.add_child(_para(feedback,18,RED))
		return
	if f.marks.is_empty():
		for pid: String in ["casey","rowan"]:
			_action("People   /   Check "+f.person(pid).name,func(): f.set_mark(pid,"check");_redraw())
	else:
		if not f.timeline_notes.any(func(note):return note.get("source_id")=="card"):
			_action("Timeline   /   Add 21:08 · Duty sheet (optional)",func():f.timeline_notes.append({"t":480,"source_id":"card"});_redraw())
		_right.add_child(_para("Final Report   /   Who signed out the key?",21,INK))
		for pid:String in ["casey","rowan"]:
			_action(("✓  " if f.draft.who==pid else "")+f.person(pid).name,func(): f.set_draft("who",pid);feedback="";_redraw())
		for id:String in ["card","key","blood"]:
			_action(("✓  " if id in f.draft.support else "Attach   ·   ")+str({"card":"Duty sheet","key":"Fingerprint","blood":"Blood"}[id]),func(): f.toggle_support(id);feedback="";_redraw())
		_action("Take report to the exit",func():
			if f.draft.who=="rowan" and "card" in f.draft.support and "key" in f.draft.support:
				step=6
				_world()
			else:
				feedback="Check the signature. Cite the sheet for the time and the print for contact."
				_redraw())
		_right.add_child(_para(feedback,18,RED))
