extends SceneTree
func _initialize():
	run.call_deferred()

func run():
	var gen=load("res://scripts/cases/nc_gen_v4.gd")
	var session=load("res://scripts/cases/case_session.gd")
	var survey=load("res://scripts/cases/scene_manifest.gd")
	var file=load("res://scripts/cases/case_file.gd")
	var seen:={}
	var count:=0
	var misses:=0
	var sets:=0
	for i in 16:
		for j in 3:
			var c:Dictionary=gen.generate_new(i/4,i%4,182945+j*271+i)
			var m:Dictionary=survey.build(c)
			assert(gen.validate(c).is_empty() and m.role==c.find_place and m.marks.size()<=16)
			assert(m.marks.size()==Array(m.marks.values()).size())
			var copy:Dictionary=c.duplicate(true)
			for k in ["truth","alt","attack","last_seen","story"]:copy.erase(k)
			assert(survey.build(copy)==m)
			var f=file.new(c)
			var alt=file.from_dict(f.to_dict())
			assert(f.survey==alt.survey and m==f.survey)
			var physical: Array=c.evidence.filter(func(e):return e.kind not in ["terminal","phone","intro"])
			assert(f.record_total()==physical.size()+m.extra.size())
			assert(not str(c.get("links",[])).contains("her had the key") and not str(c.get("links",[])).contains("him had the key"))
			var labels:={}
			for id in m.marks:
				var e:Dictionary=f.ev(id)
				assert(e.room==m.role and not labels.has(m.marks[id]) and f.display_ev(id).title.begins_with(m.marks[id]))
				labels[m.marks[id]]=true
				assert(f.collect(id,m.role,1.0) and not f.collect(id,m.role,2.0))
				if e.kind=="sample" and e.get("supplement"):assert(f.lab_compare_ref(id,"victim").ok)
				if e.kind=="print" and e.get("supplement"):
					if not f.has("soupis"):f.collect("soupis",f.ev("soupis").room,3.)
					var ok_count=0
					for entry in c.persons:
						if f.lab_compare_ref(id,entry.id).ok:ok_count+=1
					assert(ok_count>=1)
					var legacy=f.to_dict()
					legacy.erase("scene_edition")
					assert(file.from_dict(legacy).lab_compare_ref(id,"victim").ok)
			var signature=[c.map,m.role,m.web,m.layout%6283,m.marks.keys()]
			seen[str(signature)]=true
			count+=1
			print("CODE ",c.code," ",c.structure," ",c.trail," ",m.role)
	print("VALIDATED ",count," distinct layout keys ",seen.size())
	if "--quick" in OS.get_cmdline_user_args():quit();return
	for j in 3:
		for i in 16:
			var c=gen.generate_new(i/4,i%4,182945+j*271+i)
			session.pending_case=c
			change_scene_to_file("res://scenes/case_game.tscn")
			for tick in 4500:
				await process_frame
				if current_scene and current_scene.get("_ready_done"):break
			var game=current_scene
			for item in game.level.evidence_nodes.values():print("PLACE ",c.code," ",item.data.id," ",item.position," ",item.data.get("field_model",""))
			var scene=game.level.get_node("Discovery")
			var m=game.file.survey
			var fail=scene.get_meta("count")!=m.marks.size() or scene.get_meta("doors")<1
			var pos: Array=[]
			for child in scene.get_children():
				if not child.has_meta("record"): continue
				var id=child.get_meta("record")
				if not child.get_meta("printed",false) or not game.level.evidence_nodes.has(id):fail=true
				for p in pos:
					if p.distance_to(child.position)<.15:fail=true
				pos.append(child.position)
				var item=game.level.evidence_nodes.get(id)
				if item:
					print("CONTACT ",id," ",item.data.get("support","existing")," ",item.position," ",child.position)
					if not item.position.is_finite() or child.position.y<-.001:fail=true
			if fail:misses+=1
			print("SITE ",c.code," ",m.role," ",scene.get_meta("doors")," doors ",scene.get_meta("count"),"/",m.marks.size()," ",scene.get_meta_list()," ", "FAIL" if fail else "OK")
			sets+=1
			paused=false
			unload_current_scene()
			await process_frame
	print("SCENES ",sets," misses ",misses)
	await create_timer(3.0).timeout
	quit(misses)
