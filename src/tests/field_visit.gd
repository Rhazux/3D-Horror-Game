extends Node
const G:=preload("res://scripts/cases/nc_gen_v6.gd")
func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	var c:=G.from_code("N216-AAAAA-A")
	c._new_dispatch=true
	CaseSession.pending_case=c
	get_tree().create_timer(50).timeout.connect(get_tree().quit.bind(4))
	call_deferred("test")

func test():
	var stage=load("res://scenes/case_game.tscn").instantiate()
	get_tree().root.add_child(stage)
	get_tree().current_scene=stage
	for i in 1500:
		await get_tree().process_frame
		if stage and stage.has_method("_on_intro_taken") and stage._ready_done:
			if not stage._intro.visible:continue
			print("VISIBLE ",stage.file.c.code," ",stage.file.field_lead()," / ",stage.level.evidence_nodes.size())
			print("BUILD ",stage.level.build_log)
			stage._intro.taken.emit()
			stage._intro.hide()
			await get_tree().process_frame
			stage._on_used("station_X")
			assert(not stage.item_transition and not stage.file.has("station_X"))
			for id in ["route_book","control","entry","issue","index_card","transfer","station_O","station_X"]:
				stage._on_used(id)
				await get_tree().create_timer(1.62,true).timeout
				print("TEST ",id," ",stage.file.has(id)," ",stage.file.field_pending())
				if not stage.file.has(id):get_tree().quit(5);return
				stage.file.mark_read(id)
				stage.file.note_reverse(id)
				stage._desk_closed()
				stage.desk.hide()
				await get_tree().create_timer(.3,true).timeout
			get_tree().current_scene=self
			get_tree().paused=false
			stage.queue_free()
			await get_tree().create_timer(2.5,true).timeout
			print("FIELD_VISIT_OK")
			get_tree().quit()
			return
	get_tree().quit(3)
