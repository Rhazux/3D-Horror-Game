extends SceneTree
func _initialize():
	run.call_deferred()

func run():
	var ng=load("res://scripts/cases/nc_generator.gd")
	var path=OS.get_cmdline_user_args()[-1]
	var old=load("res://scripts/cases/nc_gen_v3.gd")
	var codes:=FileAccess.get_file_as_string(path).split("\n",false)
	for m in 4:
		for d in 4:
			for n in range(1,11):
				codes.append(old.generate_new(m,d,5000+n*131+m*17+d*3).code)
	for code in codes:
		var c:Dictionary=ng.from_code(code)
		if c.is_empty() or c.has("error"):printerr("CODE ",code);quit(1);return
		print(code," ",JSON.stringify(c,"",true,true).sha256_text())
	print("PASS")
	quit()
