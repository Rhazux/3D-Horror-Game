extends SceneTree
func _initialize():
	var gen=load("res://scripts/cases/nc_gen_v4.gd")
	var ng=load("res://scripts/cases/nc_generator.gd")
	var h:={"recent":[],"seen":{}}
	var start=Time.get_ticks_msec()
	var chapel: Dictionary = ng.from_code("N414-AFU76-A")
	var sheet: Dictionary = chapel.evidence.filter(func(e):return e.id=="soupis")[0]
	print("REGISTER ",sheet.front," / ",sheet.back," / ",chapel.known)
	if "outside duties" not in sheet.front or "Signed: " not in sheet.back or "Nobody came in" in sheet.back or "inside" in chapel.known:
		quit(3)
		return
	for i in 32:
		var log:=[]
		var c=gen.generate_new((i/4)%4,i%4,1160+i,h,log)
		if c.is_empty():print("EMPTY ",i," ",log.slice(-3));quit(1);return
		if "people inside" in c.open or "locked for the night" in c.known:
			quit(4)
			return
		var copy=ng.from_code(c.code)
		if copy!=c:print("DIFF ",c.code," ",copy.get("error"));quit(2);return
		print("CASE ",c.code," ",c.premise_id," ",c.structure," ",c.trail," ",c.find_place," ",log.size()," ",log.slice(-1))
		gen.remember(h,c)
	print("PASS ",Time.get_ticks_msec()-start)
	quit()
