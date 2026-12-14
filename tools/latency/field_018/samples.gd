extends SceneTree
func _initialize():
	run.call_deferred()

func run():
	var gen=load("res://scripts/cases/nc_gen_v5.gd")
	var ng=load("res://scripts/cases/nc_generator.gd")
	var file=load("res://scripts/cases/case_file.gd")
	var h:={"recent":[],"seen":{}}
	var start=Time.get_ticks_msec()
	var out:=FileAccess.open(OS.get_cmdline_user_args()[-1],FileAccess.WRITE)
	for i in 10400:
		var log:=[]
		var once=i>=10000
		if once and i%100==0:h={"recent":[],"seen":{}}
		var timer=Time.get_ticks_usec()
		var c=gen.generate_new((i-10000)/100 if once else (i/4)%4,2 if once else i%4,180050+i*199,h if once else {},log)
		var us=Time.get_ticks_usec()-timer
		if c.is_empty():print("EMPTY ",i," ",log.slice(-3));quit(1);return
		if i%100==0 or once:
			if ng.from_code(c.code)!=c:print("DIFF ",c.code);quit(2);return
			var f=file.new(c)
			var alt=file.from_dict(f.to_dict())
			if f.survey!=alt.survey:print("SAVE ",c.code);quit(3);return
		var r=gen.entry(c)
		r.us=us
		r.path=c.evidence.map(func(e):return e.room)
		r.trail=c.trail
		r.people=c.persons.size()
		r.rejected=log
		r.invalid=log.filter(func(x):return not x.begins_with("bounded")).size()
		r.evidence=c.evidence.size()
		r.split=c.truth.place!=c.find_place
		r.actual_time=c.truth.get("window","")
		r.once=once
		var handouts:=[]
		for e:Dictionary in c.evidence:
			handouts.append([e.front,e.back,e.facts])
		handouts.reverse()
		out.store_line(JSON.stringify([c.windows,c.places,c.items_list,c.persons.map(func(x):return x.id),handouts]))
		print("ROW ",JSON.stringify(r))
		if once:
			gen.remember(h,c)
			gen.push_history(c)
			if gen.load_history().recent[0].code!=c.code:print("HISTORY ",c.code);quit(4);return
	out.close()
	print("PASS ",Time.get_ticks_msec()-start)
	quit()
