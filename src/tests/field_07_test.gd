extends Node
const G:=preload("res://scripts/cases/nc_gen_v7.gd")
const NG:=preload("res://scripts/cases/nc_generator.gd")
func _ready()->void:
	if DataDir.is_default():
		get_tree().quit(4)
		return
	var count:=48
	var offset:=0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--size="):count=int(arg.substr(7))
		if arg.begins_with("--offset="):offset=int(arg.substr(9))
	var output:=FileAccess.open(DataDir.p("generated.ndjson"),FileAccess.WRITE)
	var errors:=0
	var seen:={}
	for j in count:
		var i:=j+offset
		var m:=i%4
		var difficulty:=(i/4)%4
		var code:Dictionary
		for attempt in 24:
			code=G.build_case(m,difficulty,14010+i,attempt)
			if not code.is_empty() and G.validate(code).is_empty():break
			code={}
		if code.is_empty():
			if errors<3:print("NO CASE ",i)
			errors+=1
			continue
		var second:=NG.from_code(code.code)
		if code!=second or not G.validate(JSON.parse_string(JSON.stringify(code))).is_empty():
			if errors<3:print("REPLAY FAILED ",code.code)
			errors+=1
			continue
		var variant:String=str(m)+"/"+code.final_method
		seen[variant]=int(seen.get(variant,0))+1
		output.store_line(JSON.stringify([code.code,code.final_method,code.sequence,code.trail,code.questions,code.attempt]))
		if (i+1)%500==0:print("REPLAY ",i+1)
	output.close()
	print("N7 CHECK ",count," errors ",errors," coverage ",seen)
	get_tree().quit(int(errors>0))
