extends Node
const N:=preload("res://scripts/cases/nc_gen_v8.gd")
const F:=preload("res://scripts/cases/case_file.gd")
const Deck:=preload("res://scripts/cases/case_player.gd")
const Tape:=preload("res://scripts/cases/ap2_tape.gd")
var dest:=""
var failures:=0
func check(ok:bool,what:String)->void:
	if not ok:
		failures+=1
		print("FAIL ",what)
func _ready()->void:
	if DataDir.is_default():get_tree().quit(4);return
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dest="):dest=a.trim_prefix("--dest=")
	await get_tree().process_frame
	var c:=N.generate_new(1,0,0)
	print("CASE ",c.code," ",c.get("record_scene")," ",c.questions," ",c.room_names)
	if c.get("gen_version")!=8:get_tree().quit(4);return
	var f=F.new(c)
	var id:="service_audio"
	f.collect(id,"L",1.)
	var deck=Deck.new()
	add_child(deck)
	deck.setup(f,false)
	deck.open_player(id)
	var panel=deck.conversation
	for i in 10:await get_tree().process_frame
	for i in [15200,18000,23400]:
		panel.seek(i,true)
		print("CHECK ",i," ",panel.clock.text," ",panel.live_before)
		if panel.player.stream:
			check(panel.live_before.size()=={15200:2,18000:1,23400:0}[i],"speaker overlap")
		if i==18000 and DisplayServer.get_name()!="headless":
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg(dest+"/ap2.jpg",.97)
	panel.seek(0,false)
	check(not Tape.cite(f,id,7,true),"no seek credit")
	panel.transcript(true)
	for i in [4,5,7,9,10,15,20]:
		panel.choose(i)
		panel.quote()
	panel.save_note("What changed?")
	for i in 4:await get_tree().process_frame
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(dest+"/transcript.jpg",.96)
	deck.close_player()
	check(Tape.quoted(f,id).size()==7,"quotes")
	var stored=F.from_dict(JSON.parse_string(JSON.stringify(f.to_dict())))
	check(Tape.quoted(stored,id).size()==7,"saved excerpts")
	f.set_draft("record","a")
	check(f.grade().dims.back().state==f.ST_WEAK,"tape alone")
	for k in c.work_order+["station_O","station_X"]:
		f.collect(k,"O",2.)
		f.inquiry.get_or_add("backs",{})[k]=true
		f.mark_read(k)
		f.cite("record",k)
	var result:Dictionary=f.grade()
	check(result.dims.back().state==f.ST_OK,"complete citations")
	check(not preload("res://scripts/cases/result_text.gd").view(result,c).is_empty(),"verdict text")
	var viewer:=preload("res://scripts/cases/case_result.gd").new()
	add_child(viewer)
	viewer.show_result(result,{"case":c,"title":c.title,"code":c.code},true)
	var holder:=VBoxContainer.new()
	viewer.add_child(holder)
	viewer._archive_audio(result,holder)
	check(holder.get_child_count()>=14,"archived quotes")
	viewer._listen(c,result,15000)
	check(viewer.get_child(-1).conversation.ms==15000,"archive position")
	viewer.get_child(-1).close_player()
	viewer.queue_free()
	for k in [3,6,9]:
		var alternate:=N.generate_new(1,0,k)
		var fresh=F.new(alternate)
		check(N.evaluate(fresh,[]).truth_text==alternate.record_options[1].text,"switch "+str(k))
	var replayed:=0
	var rejects:=0
	for map in 4:
		for diff in 4:
			for seedval in 3:
				var entry:=N.generate_new(map,diff,seedval)
				var service=preload("res://scripts/cases/field_service.gd")
				var study=F.new(entry)
				for key in ["entry","control"]:
					study.collect(key,study.ev(key).room,1.)
					check(service.offer(study,"reference").is_empty(),"unread "+entry.code)
					study.mark_read(key)
				var prepared:Dictionary=service.offer(study,"reference")
				check(prepared.get("pair",[])==["control","entry"] and prepared.get("body","").begins_with("File match"),"preparation "+entry.code)
				study.note_reverse("control")
				check(service.offer(study,"reference")==prepared,"stable fronts "+entry.code)
				replayed+=1
				rejects+=entry.attempt
				check(N.validate(JSON.parse_string(JSON.stringify(entry))).is_empty(),"json layout "+entry.code)
				check(entry.get("gen_version")==8 and N.from_code(entry.code).get("code")==entry.code,"layout "+str([map,diff,seedval]))
	print("DIALOGUE COMPLETE ",replayed," layouts, rejected ",rejects," failures ",failures)
	get_tree().quit(1 if failures else 0)
