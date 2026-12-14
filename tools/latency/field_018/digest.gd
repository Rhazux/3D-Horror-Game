extends SceneTree
func _initialize():
	run.call_deferred()

func run():
	var ng=load("res://scripts/cases/nc_generator.gd")
	var path=OS.get_cmdline_user_args()[-1]
	for code in FileAccess.get_file_as_string(path).split("\n",false):
		var c:Dictionary=ng.from_code(code)
		if c.is_empty() or c.has("error"):printerr("CODE ",code);quit(1);return
		print(code," ",JSON.stringify(c,"",true,true).sha256_text())
	print("PASS")
	quit()
