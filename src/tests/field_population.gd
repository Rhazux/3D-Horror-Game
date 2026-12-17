extends Node
## Population diagnostic only. Reads the private world state, never used for blind play.
const G:=preload("res://scripts/cases/nc_gen_v9.gd")
func _ready():
	if DataDir.is_default():
		get_tree().quit(4)
		return
	var output:=FileAccess.open(DataDir.p("population.ndjson"),FileAccess.WRITE)
	var disabled:=0
	var failures:=0
	for i in 10000:
		var accepted:=false
		for attempt in 32:
			var c:=G.build_case(i%4,(i/4)%4,(i*104729+24137)%33554432,attempt)
			if c.is_empty() or not G.validate(c).is_empty():
				disabled+=1
				continue
			output.store_line(JSON.stringify([c.code,c.map,c.diff,c.record_scene,c.night.test,c.record_options[0].id,
				c.truth.person,c.persons.find_custom(func(person):return person.id==c.truth.person),
				c.truth.place,c.night.start,c.night.end-c.night.start,c.sequence,c.final_method,c.structure,c.victim.name,c.trail,
				c.night.cast.has(c.truth.person),c.record_prompt,c.night.digest]))
			accepted=true
			break
		if not accepted:failures+=1
		if (i+1)%500==0:
			output.flush()
			print("SHIFT ",i+1," REDRAW ",disabled," FAILURES ",failures)
	output.close()
	get_tree().quit(int(failures>0))
