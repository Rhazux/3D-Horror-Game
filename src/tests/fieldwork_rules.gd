extends SceneTree
const Files=preload("res://shelved/district_case.gd")
const Methods=preload("res://shelved/district_fieldwork.gd")
var failures:Array=[]

func check(ok:bool,message:String):
	if not ok:
		failures.append(message)
		push_error(message)

func _initialize():
	for site in 5:
		for level in 4:
			for seed_number in 32:
				exercise(Files.code_for(site,level,seed_number,2))
	print("FIELDWORK RULES 640 cases, failures ",failures.size())
	quit(0 if failures.is_empty() else 1)

func exercise(code:String):
	var c:=Files.make(code)
	check(c==Files.make(code),"Changed public file "+code)
	var run:=Files.new_attempt(code,[])
	var r:Dictionary=c.records
	run.found=r.keys()
	var sources:Array
	var value:String
	var choice:String=Methods.READINGS[c.site][0]
	var person:=""
	match int(c.site):
		0:
			sources=["context","period","transfer"];value=r.context.line
			for period in r.transfer.holdings:
				if period.from<=r.copy.window[0] and period.until>=r.copy.window[1]:person=period.wearer
		1:
			sources=["transfer","context","period"];value=r.period.date
			choice=Methods.READINGS[1][0 if r.period.screen else 1]
			run.witness_views={"latch_visible":true,"face_blocked":true}
			check(not Methods.verify(c,run,sources,value,choice,person).is_empty(),"Unread date "+code)
			run.inspected_sides={"period":{"back":true},"alternate":{"back":true}}
		2:
			sources=["context","period","transfer"];value=r.context.bag
			for period in r.transfer.periods:
				if period.from<=r.copy.window[0] and period.until>=r.copy.window[1]:person=period.name
		3:
			sources=["context","period"];value=str(r.period.minute-r.context.minute)
		4:
			sources=["context","copy","original"];value="%d-%d"%[r.context.range[0],r.context.range[1]]
	var incomplete:=sources.duplicate()
	incomplete.pop_back()
	incomplete.append(incomplete[0])
	check(not Methods.verify(c,run,incomplete,value,choice,person).is_empty(),"Duplicate source "+code)
	check(run.verified.is_empty(),"Failed suggestion changed roster "+code)
	check(Methods.verify(c,run,sources,value,choice,person).is_empty(),"Complete local chain "+code)
	if not run.verified.has("local"):return
	if c.site in [1,2]:check(run.verified.local.excluded.is_empty(),"Observation identified an actor "+code)
	if c.site==2:
		var old:Dictionary=r.transfer.duplicate(true)
		# Alter a real timing field rather than the authored verdict. The last carrier
		# now receives the parcel only after the incident. The former claim must fail.
		r.transfer.periods[-1].from=r.copy.window[1]+1
		check(not Methods.verify(c,run,sources,value,choice,person).is_empty(),"Late receipt "+code)
		r.transfer=old
	if c.site in [1,2]:
		var alternate:=sources.duplicate()
		alternate[-1]="alternate"
		run.found.erase(sources[-1])
		check(Methods.verify(c,run,alternate,value,choice,person).is_empty(),"Independent original "+code)
	run.draft[0]=c.portrait_a
	check(Files.verdict(c,run).rows[0].state=="Correct, insufficient support","Unsupported name "+code)
