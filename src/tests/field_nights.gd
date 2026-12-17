extends Node
const G=preload("res://scripts/cases/nc_gen_v9.gd")
const CF=preload("res://scripts/cases/case_file.gd")
var failures:=0
var checked:=0
func check(ok:bool,what:String):
	checked+=1
	if not ok:
		failures+=1
		if failures<=24:print("FAIL ",what)
# N339-ACY2B-A. Fragments occupy space for other props, not the walking grid.
func check_scatter():
	var level := CaseLevel.new()
	level._rng.seed = 13
	level.room_rects["T"] = Rect2(0, 0, 8.25, 8.25)
	level.room_doors["T"] = [Vector3(8.25, 0, 4.125)]
	level._blocked["T"] = []
	level._access["T"] = []
	level._stands["T"] = [[Rect2(1.0, 1.0, 0.8, 0.8)]]
	var p := level._floor_spot("T", 0.8, false)
	check(p.is_finite() and level._blocked["T"].is_empty(), "Flat scatter has no collider")
	check(not level._free("T", Rect2(p.x - 0.1, p.z - 0.1, 0.2, 0.2)), "No stacking")
	check(level._unreachable("T").is_empty(), "Route over scatter")
	check(level._floor_spot("T", 0.6, true).is_finite() and level._blocked["T"].size() == 1, "Box blocks walking")
	level.free()

func _ready():
	if DataDir.is_default():
		get_tree().quit(4)
		return
	check_scatter()
	var seen:={}
	var tests:={}
	var cases:=0
	var series:=FileAccess.open(DataDir.p("series.ndjson"),FileAccess.WRITE)
	for a in 4:
		for d in 4:
			var h:={"recent":[],"seen":{}}
			var revived:={}
			var limit:=100 if "--large" in OS.get_cmdline_user_args() else 6
			for i in limit:
				var seed_v:=(88833+175*i)%33554432
				var log:=[]
				var c:=G.generate_new(a,d,seed_v,h,log,i==0)
				check(not c.has("error"),"Generation "+str([a,d,i,log.slice(0,2)]))
				if c.has("error"):continue
				check(not h.seen.has(c.code),"Duplicate")
				if not revived.is_empty():
					var repeat:=G.generate_new(a,d,seed_v,revived)
					check(repeat.get("code")==c.code,"Restart diverged "+c.code)
					if not repeat.has("error"):G.Memory.remember(revived,repeat)
				check(h.recent.is_empty() or h.recent[0].record_scene!=c.record_scene,"Repeated recording")
				check(not h.recent.slice(0,5).any(func(old):return old.shape==c.night.shape),"Repeated structure")
				G.Memory.remember(h,c)
				if i+1==limit/2:revived=JSON.parse_string(JSON.stringify(h))
				var key:String=c.record_scene+str(c.night.test)
				series.store_line(JSON.stringify([a,d,i,c.code,c.record_scene,c.night.shape,c.structure,c.final_method,c.night.end-c.night.start,c.truth.place,c.trail,c.night.digest,
					h.recent[0].facets,c.night.watch.fabric,c.night.watch.move,c.night.watch.state,
					c.night.history.senses.tests,c.night.history.senses.round.see,c.night.history.senses.round.hear,
					c.night.watch.post,c.night.watch.familiar]))
				cases+=1
				if not seen.has(key) or i==0:
					check(G.NG.from_code(c.code).get("night",{}).get("digest")==c.night.digest,"Replay "+c.code)
					var f=CF.new(c)
					var restored=CF.from_dict(JSON.parse_string(JSON.stringify(f.to_dict())))
					var errs:=G.validate(restored.c)
					check(errs.is_empty(),"Restored "+c.code+" "+str(errs))
					if not seen.has(key):
						print("CUT ",key," ",c.code)
						trial(c)
						seen[key]=1
				tests[c.record_scene]=1
			print("MAP ",a," DIFF ",d," ",cases," CHECK ",checked," FAIL ",failures)
			series.flush()
	series.close()
	check(seen.size()==24,"Missing variants "+str(seen.size()))
	check(tests.size()==12,"Missing scenarios")
	for m in 4:
		for d in 4:
			for v in range(1,10):
				for attempt in 32:
					for seed_v in [0,33554431]:
						check(G.NG.decode_code(G.NG.encode_code(m,d,seed_v,attempt,v))=={"map":m,"diff":d,"version":v,"seed":seed_v,"attempt":attempt},"Codec")
	print("NIGHTS ",cases," SCENES ",tests.size()," CUTS ",seen.size()," CHECKS ",checked," FAILED ",failures)
	get_tree().quit(0 if failures==0 else 1)
func trial(c:Dictionary):
	var altered:=c.duplicate(true)
	for e in altered.evidence:
		if e.id=="route_book":e.back=""
	check("Missing independent observation" in G.validate(altered),"Missing testimony")
	altered=c.duplicate(true)
	altered.night.events.append(altered.night.events[0].duplicate())
	check(G.validate(altered).any(func(s):return "Conflicting duties" in s),"Overlapping duties")
	var f=CF.new(c)
	var ids:=["entry","control","route_book","station_O","service_audio"]
	for id in ids:
		f.collect(id,f.ev(id).room,1.)
		f.mark_read(id)
		f.note_reverse(id)
	check(f.field_pending()=="","Reverse records")
	var st:=G.Tape.state(f,"service_audio")
	check(not G.Tape.cite(f,"service_audio",3,true),"Unseen clip")
	var track:=G.Tape.master(c.record_scene)
	var observer:=preload("res://tests/shift_observer.gd")
	var call:String=" ".join(track.cues.map(func(row):return row[3]))
	var rules:String=f.ev("control").front+" "+f.ev("control").back
	var book:String=f.ev("route_book").front+" "+f.ev("route_book").back
	var finding:String=f.ev("station_O").front
	var picked:String=observer.decide(call,rules,book,finding)
	check(not picked.is_empty() and c.record_options.filter(func(o):return o.text.begins_with(picked)).size()==1,"Observer needs one reading "+c.record_scene)
	for i in 4:
		var copies:=[call,rules,book,finding]
		copies[i]=""
		check(observer.decide(copies[0],copies[1],copies[2],copies[3])=="","Observer withheld unsupported finding")
	var s:=G.Stories.file(c.sequence,c.night.test)
	check(not picked.is_empty() and str(s.options[int(c.night.test)]).begins_with(picked),"Locked finding "+c.record_scene)
	for group in s.quotes:
		var j:int=group[0]
		st.seen[track.cues[j][5]]=true
		check(G.Tape.cite(f,"service_audio",j,true),"Quote")
	f.set_draft("record","b" if c.night.test else "a")
	check(G.evaluate(f,ids).state==f.ST_OK,"Correct record "+c.code)
	for id in ids.slice(1):
		var partial:=ids.duplicate()
		partial.erase(id)
		check(G.evaluate(f,partial).state==f.ST_WEAK,"Missing "+id)
	f.set_draft("record","a" if c.night.test else "b")
	check(G.evaluate(f,ids).state==f.ST_WRONG,"Wrong answer")
