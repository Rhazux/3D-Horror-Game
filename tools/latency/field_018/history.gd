extends SceneTree
# Run twice on each dedicated QA directory. Never use real save data.
func _initialize():
	run.call_deferred()

func run():
	var gen=load("res://scripts/cases/nc_gen_v5.gd")
	if DataDir.is_default():
		quit(8)
		return
	var args=OS.get_cmdline_user_args()
	var map_index=int(args[-2])
	var cursor=int(args[-1])
	var state=gen.load_history()
	if cursor not in [0,50] or state.seen.size()!=cursor:
		quit(7)
		return
	if cursor:
		print("RESTART ",state.recent[0].code)
	for i in range(cursor,cursor+50):
		var log:=[]
		var c=gen.generate_new(map_index,2,180050+(10000+map_index*100+i)*199,state,log)
		if c.is_empty():
			quit(4)
			return
		var e=gen.entry(c)
		print("ISSUE ",i," ",e.code," ",e.key," ",log)
		gen.push_history(c)
		state=gen.load_history()
		if state.recent[0].code!=c.code:
			quit(5)
			return
	print("PERSIST ",map_index," ",state.seen.size())
	if cursor:
		var seed_id:=317037
		var shadow={"recent":[],"seen":{}}
		for pick in gen.LIMIT:
			var c=gen.build_case(map_index,2,seed_id,pick)
			if not c.is_empty():
				shadow.seen[gen.entry(c).key]=true
		var diag:=[]
		var bounded=gen.generate_new(map_index,2,seed_id,shadow,diag)
		if bounded.is_empty() or not gen.validate(bounded).is_empty() or not shadow.seen.has(gen.entry(bounded).key) or not str(diag).contains("bounded choice"):
			quit(6)
			return
		print("BOUNDED PASS ",map_index," ",diag)
	quit()
