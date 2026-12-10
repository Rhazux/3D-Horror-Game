extends Node
func _ready():
	run.call_deferred()
func run():
	var v=load("res://scripts/cases/nc_gen_v3.gd")
	var roles:Dictionary={}
	var out:=""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.substr(6)
	for code in ["N113-AAG6L-A", "N123-AAG6M-A", "N133-AAG6N-A", "N143-AAG6P-A", "N213-AAG6Q-A", "N223-AAG6R-A", "N233-AAG6S-A", "N243-AAG6T-A", "N313-AAG6U-A", "N323-AAG6V-A", "N333-AAG6W-A", "N343-AAG6X-A", "N413-AAG6Y-A", "N423-AAG6Z-A", "N433-AAG62-A", "N443-AAG63-A", "N223-AD5JS-A"]:
		var c:Dictionary=v.from_code(code)
		assert(c.has("persons"))
		for p in c.persons:
			var k=c.pavilion+"/"+p.role
			roles[k]=p.detail
			if p.statement==["I was %s. I didn’t see anything unusual." % p.detail]:p.statement=["<role>"]
			p.erase("detail")
		print("SNAP ",code," ",JSON.stringify(c,"",true).sha256_text())
	var f=FileAccess.open(out.path_join("roles.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(roles))
	f.close()
	print("PRESENCE ",roles.size())
	get_tree().quit()
