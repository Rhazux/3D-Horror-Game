extends Node

const G:=preload("res://scripts/cases/nc_gen_v6.gd")
const NG:=preload("res://scripts/cases/nc_generator.gd")
const File:=preload("res://scripts/cases/case_file.gd")
func _ready():
	var args:=OS.get_cmdline_user_args()
	var gen=preload("res://scripts/cases/nc_gen_v7.gd") if "--n7" in args else G
	if DataDir.is_default():
		get_tree().quit(8)
		return
	var start:=int(args[-2])
	var stop:=int(args[-1])
	var out:=FileAccess.open(DataDir.p("public.jsonl"),FileAccess.WRITE)
	var rng:=RandomNumberGenerator.new()
	rng.seed=177134
	for i in range(start,stop):
		var log:=[]
		var timer:=Time.get_ticks_usec()
		var c:Dictionary=gen.generate_new((i/4)%4,i%4,190050+i*199,{},log)
		var us:=Time.get_ticks_usec()-timer
		if c.is_empty():print("EMPTY ",i," ",log);get_tree().quit(1);return
		if i%50==0:
			if NG.from_code(c.code)!=c:get_tree().quit(2);return
			var f=File.new(c)
			var alt=File.from_dict(f.to_dict())
			alt.c=alt.c.duplicate(true)
			alt.c.truth={}
			if alt.field_lead()!=f.field_lead() or alt.field_question()!=f.field_question() or f.survey!=alt.survey:get_tree().quit(3);return
		var r:=G.entry(c)
		r.claims=paperwork(c)
		if r.claims<=0:print("SUBMISSION ",c.code," ",r.claims);get_tree().quit(4);return
		r.us=us
		r.invalid=log.size()
		r.attempt=c.attempt
		r.failures=log
		r.edge_total=c.route_graph.size()
		r.areas=c.route_graph.values().map(func(x):return x.room)
		if r.areas.size()!=8 or not ["V","R","S","T","L","A","X","O"].all(func(x):return x in r.areas):
			print("AREA ",i);get_tree().quit(5);return
		r.split=c.truth.place!=c.find_place
		r.actual_time=c.truth.get("window","")
		var handouts:=[]
		for e:Dictionary in c.evidence:
			handouts.insert(rng.randi_range(0,handouts.size()),[e.front,e.back,e.facts.filter(func(x):return not x.has("family"))])
		var people:=[]
		for person in c.persons:people.insert(rng.randi_range(0,people.size()),person.id)
		out.store_line(JSON.stringify([c.windows,c.places,c.items_list,people,handouts]))
		print("ROW ",JSON.stringify(r))
	out.close()
	print("VALIDATED ",stop-start)
	get_tree().quit()

func paperwork(c:Dictionary)->int:
	var f=File.new(c)
	for record in c.evidence:
		var id:String=record.id
		if record.kind=="intro":continue
		f.collect(id,record.room,1.)
		f.mark_read(id)
		f.note_reverse(id)
	for e in c.evidence:
		if e.kind=="trait":f.recognise(e.id)
		if e.kind in ["sample","print"]:
			for pid in f.references(f.trace_kind(e.id)):f.lab_compare_ref(e.id,pid)
	var known:Array=f.known_for_solver()
	var blind:=c.duplicate()
	for k in ["truth","alt","attack","last_seen","story"]:blind.erase(k)
	var answers:Array=f.gen().solve(blind,known)
	if answers.size()!=1:return -1
	for k in f.dims():
		if k=="sync":
			var flashes:={}
			for e in known:
				for fact in e.facts:
					if fact.t in ["cam","sync"]:flashes[fact.t]=fact.flicker
			if not flashes.has_all(["cam","sync"]):return -2
			var off:int=flashes.cam-flashes.sync
			for option in c.sync_options:
				if option.text.contains("%d min %02d s"%[absi(off)/60,absi(off)%60]) and option.text.contains("ahead" if off>0 else "behind"):f.set_draft(k,option.id)
			for id in ["zaznam_mista","zaznam_recepce","vypadky"]:f.cite(k,id)
		else:
			var ix:int=f._tix(k)
			f.set_draft(k,answers[0][ix])
			for id in f.sufficient_exhibits(known,ix,answers[0][ix]):f.cite(k,id)
	var result:Dictionary=f.submit()
	if not result.solved or f.submit()!=result:return -3
	var stored=File.from_dict(JSON.parse_string(JSON.stringify(f.to_dict())))
	if not stored.solved or stored.result.ok!=result.ok or stored.field_pending()!="":return -4
	return int(result.ok)
