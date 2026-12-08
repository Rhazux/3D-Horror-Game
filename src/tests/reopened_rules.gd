extends "res://tests/fieldwork_rules.gd"

func _initialize():
	for site in [0,1,2,4]:
		for level in 4:
			for seed_number in 32:
				var code:=Files.code_for(site,level,seed_number,3)
				var c:=Files.make(code)
				check(c.episode.size()>=7 and c.records.has(c.episode[2]),"Missing instrument record "+code)
				exercise(code)
	check(Files.decode("SF3-41-00000").is_empty(),"Historical station offered as new address")
	print("SF3 rules 512 cases, failures ",failures.size())
	quit(0 if failures.is_empty() else 1)
