extends Node
const G:=preload("res://scripts/cases/nc_gen_v6.gd")
func _ready():
	call_deferred("test")
	get_tree().create_timer(80).timeout.connect(get_tree().quit.bind(4))

func test():
	var failures:=0
	for i in 16:
		var c:=G.build_case(i/4,i%4,0,0)
		if c.is_empty():
			print(i," retry")
			c=G.generate_new(i/4,i%4,0)
		var errors:=G.validate(c)
		var decoded:Dictionary=JSON.parse_string(JSON.stringify(c))
		var json_errors:=G.validate(decoded)
		errors.append_array(json_errors)
		print(c.code," ",c.structure," ",c.trail," ",errors)
		if i==4:
			FileAccess.open(DataDir.p("cinema.json"),FileAccess.WRITE).store_string(JSON.stringify(c))
		if not errors.is_empty():failures+=1
	var fixture:=G.from_code("N216-AAAAA-A")
	var target=fixture.truth.item
	var facts:=[]
	for e in fixture.evidence:
		for fact in e.facts:
			if not fact.has("family"):continue
			var row:Dictionary=fact.duplicate(true)
			row._src=e.id
			facts.append(row)
	var proof:=preload("res://scripts/cases/property_argument.gd")
	var line:Dictionary=facts.filter(func(x):return x.t=="allocation")[0]
	for minute in [1320,1326,1327,1330]:
		line.effective=minute
		if (proof.resolve(facts).get("item")==target)!=(minute>1326):failures+=1
	for record in facts:
		var subset:=facts.duplicate()
		subset.erase(record)
		var optional:bool=record._src=="station_"+("X" if fixture.truth.place=="O" else "O")
		if proof.resolve(subset).is_empty()==optional:failures+=1
	var false_serial:Dictionary=facts.filter(func(x):return x.t=="transfer")[0]
	false_serial.bin="K000"
	if not proof.resolve(facts).is_empty():failures+=1
	for m in 4:
		for diff in 4:
			var c:=G.generate_new(m,diff,33554431)
			if c.is_empty() or G.from_code(c.code)!=c:failures+=1
	print("CHECKS ",failures," failures")
	get_tree().quit(failures)
