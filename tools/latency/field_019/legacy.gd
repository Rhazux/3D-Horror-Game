extends SceneTree
## Read-only compatibility probe. Requires a private generated input file from legacy.py.
func _initialize() -> void:
	run.call_deferred()


func _grade(cf, c: Dictionary) -> Dictionary:
	# Data compatibility only. This intentionally uses known answers in both versions.
	var f = cf.new(c)
	for e:Dictionary in c.evidence:
		if e.kind not in ["terminal","phone"]:
			f.collect(e.id,e.room,0.0)
	for e:Dictionary in c.evidence:
		if e.kind in ["sample","print"]:
			for pid in f.references(f.trace_kind(e.id)):
				f.lab_compare_ref(e.id,pid)
		if e.kind in ["sample","print","trait"]:
			f.processed[e.id] = true
	var known:Array = f.known_for_solver()
	for k:String in f.dims():
		var answer:String = "spravne" if k=="sync" else c.truth["person" if k=="who" else k]
		f.set_draft(k,answer)
		var refs:Array = ["zaznam_mista","zaznam_recepce","vypadky"] if k=="sync" else f.sufficient_exhibits(known,f._tix(k),answer)
		for id:String in refs:
			if f.ev(id).kind!="intro":
				f.cite(k,id)
	var result:Dictionary = f.grade()
	var valid:=0
	var transcript:=[]
	for d:Dictionary in result.dims:
		if d.state == f.ST_OK:
			valid+=1
		transcript.append([d.key, d.state, d.get("source_ids",[]), d.answer])
	return {"claims":result.dims.size(),"valid":valid,"grade":JSON.stringify(transcript,"",true,true).sha256_text()}


func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or not args[0].begins_with("--data-dir="):
		quit(6)
		return
	var root_path := args[0].trim_prefix("--data-dir=")
	var input := root_path.path_join("requests.json")
	if not FileAccess.file_exists(input):
		quit(7)
		return
	var requests:Dictionary = JSON.parse_string(FileAccess.get_file_as_string(input))
	var ng = load("res://scripts/cases/nc_generator.gd")
	var cf = load("res://scripts/cases/case_file.gd")
	var output := root_path.path_join("checks.jsonl")
	if not ng or not cf or FileAccess.file_exists(output):
		quit(8)
		return
	var stream := FileAccess.open(output,FileAccess.WRITE)
	var total := 0
	for code:String in requests:
		var c:Dictionary = ng.from_code(code)
		var ok:bool = not c.is_empty() and not c.has("error") and c.get("code")==code
		var row := {"code":code,"valid_case":ok,"sha256":JSON.stringify(c,"",true,true).sha256_text()}
		if code[3]=="1":
			row["v1"] = JSON.stringify(c,"",true).sha256_text()
		if ok and requests[code]:
			row.merge(_grade(cf,c))
		stream.store_line(JSON.stringify(row))
		total+=1
		if total%1000==0:
			stream.flush()
			print("replayed ",total)
	stream.close()
	print("LEGACY_PASS ",total)
	quit()
