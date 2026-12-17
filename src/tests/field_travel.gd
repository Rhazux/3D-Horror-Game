extends Node

const Travel:=preload("res://scripts/cases/night_travel.gd")
const Clock:=preload("res://scripts/cases/field_clocks.gd")
const Gen:=preload("res://scripts/cases/nc_gen_v9.gd")
var failures:=0
var checks:=0

func verify(condition:bool,what:String)->void:
	checks+=1
	if not condition:
		failures+=1
		if failures<=10:print("FAIL ",what)

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	if DataDir.is_default():
		get_tree().quit(4)
		return
	# A release test can be mounted over the office. Let the entry scene finish
	# creating its deferred children before suspending it for the CPU checks.
	for frame in 130:await get_tree().process_frame
	get_tree().paused=true
	verify(Clock.night_second(Clock.seconds("00:03"))==10980,"reset at midnight")
	verify(Clock.night_second(Clock.seconds("20:55"))==-300,"evening before origin")
	verify(Clock.night_second(Clock.seconds("23:59:54"))+7==Clock.night_second(Clock.seconds("00:00:01")),"7 s apart")
	verify(Clock.on_paper(10800,false)=="00:00  ·  next day","day on paper")
	verify(Clock.difference(60,120,true,true)=="+1 to +119 s   ·   minute precision","whole minutes")
	verify(Clock.difference(60,60,true,false)=="-59 to +0 s   ·   minute precision","mixed precision")
	var first:=Gen.from_code("N119-ACY2B-A")
	var hospital:=Travel.new(first)
	verify(hospital.route("V","O").via==["V","R","S","O"],"no wall shortcut")
	verify(hospital.route("A","X").via==["A","B","V","R","X"],"Corridor B")
	verify(hospital.route("V","X").seconds>0,"walk from reception")
	verify(hospital.route("V","???").is_empty(),"unknown station")
	var altered:Dictionary=first.duplicate(true)
	var trip:=int(hospital.route("V","X").seconds)
	altered.night.events=[{"pid":"a","place":"V","begin":100,"end":120,"source":"","activity":"check"},
		{"pid":"a","place":"X","begin":120+trip,"end":160+trip,"source":"","activity":"check"}]
	verify(hospital.schedule(altered).errors.is_empty(),"exact arrival")
	altered.night.events[1].begin-=1
	verify(not hospital.schedule(altered).errors.is_empty(),"one second short")
	var locked:=0
	var trips:=0
	var overnight:=0
	for map in 4:
		for diff in 4:
			for n in 6:
				var c:=Gen.generate_new(map,diff,77131+n*767+diff*673+map,{},[],n==0)
				verify(not c.has("error"),"new dispatch")
				if c.has("error"):continue
				var graph:=Travel.new(c)
				var schedule:=graph.schedule(c)
				verify(schedule.errors.is_empty(),c.code+" route conflict")
				verify(Gen.from_code(c.code).night.digest==c.night.digest,"code changed")
				if c.sequence==2:overnight+=1
				for leg in schedule.legs:
					trips+=1
					verify(leg.begin+leg.seconds==leg.end and leg.seconds>0,"leg arithmetic")
				for room in c.roles:
					var available:=graph.route("V",room,false,["opis","karta"])
					verify(not available.is_empty(),"missing room "+room)
					if graph.route("V",room).is_empty():locked+=1
	verify(locked>0 and overnight>0,"missing lock or overnight fixtures")
	print("NIGHT TRAVEL ",checks," checks, ",trips," transfers, ",locked," locked, ",overnight," overnight, failures ",failures)
	GameState.quit_game(int(failures!=0))
