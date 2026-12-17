extends Node
## Full-disclosure fixture, not a walk. Export first and replay admissions separately.
const Gen=preload("res://scripts/cases/nc_gen_v9.gd")
const File=preload("res://scripts/cases/case_file.gd")
const Result=preload("res://scripts/cases/result_text.gd")
const Brief=preload("res://scripts/cases/case_brief.gd")
# Only published wording crosses the boundary. Lookup keys for submission stay in Godot.
const Deck=preload("res://scripts/cases/ap2_tape.gd")
var look:={}
var menu:={}
func paper_view(f,options:Dictionary)->Dictionary:
	look.clear()
	var bundle:=[]
	for paper in f.display_evidence():
		if paper.id in f.unread:continue
		if paper.id in f.c.work_order and not f.inquiry.get("backs",{}).has(paper.id):continue
		var quotes:=[]
		var marks:=[]
		if paper.kind=="tape":
			for cue in Deck.quoted(f,paper.id):quotes.append(cue[3])
		if paper.kind=="sample":
			for result in f.lab_results:
				if result.trace==paper.id and result.has("marks"):
					marks=result.marks
					break
			if marks.is_empty():continue
		var label:String=paper.title+"  /  "+f.room_name(paper.room)
		if look.has(label):push_error("Duplicate label "+label)
		look[label]=paper.id
		bundle.append([label,paper.front,paper.back,quotes,marks])
	bundle.shuffle()
	var form:={}
	for k in options:
		var words:Array=options[k].keys()
		words.shuffle()
		form[k]=words
	return {"brief":f.c.known,"pages":bundle,"questions":form}

func apply_lock(f,decision:Dictionary)->bool:
	for k in f.dims():
		if not decision.has(k) or not menu[k].has(decision[k].choice):return false
		f.draft[k]=menu[k][decision[k].choice]
		for label in decision[k].sources:
			if not look.has(label):return false
			f.cite(k,look[label])
	return true

func uncover(f)->void:
	menu={}
	for k in f.dims():
		var opts:={}
		match k:
			"who":
				for p in f.known_persons():opts[p.name]=p.id
			"item":
				for p in f.c.items_list:opts[Result.answer(f.c,k,p.id)]=p.id
			"record":
				for p in f.c.record_options:opts[p.text]=p.id
			"window":
				for w in f.c.windows:opts[w.replace(" až ","–").replace(".",":")]=w
			"place":
				for r in f.c.places:opts[Brief.Terms.room(f.c,r)]=r
		menu[k]=opts
	for paper in f.c.evidence:
		if paper.kind in ["intro","terminal","phone"]:continue
		f.collect(paper.id,paper.room,1.)
		f.mark_read(paper.id)
		f.note_reverse(paper.id)
		if paper.kind=="tape":
			var log:=Deck.state(f,paper.id)
			var asset:String=paper.recording.asset
			Deck.cover(log,0,Deck.master(asset).ms)
			var cues:Array=Deck.master(asset).cues
			for i in cues.size():Deck.cite(f,paper.id,i,true)
	for paper in f.display_evidence():
		if paper.kind=="sample":
			for pid in f.references("krev"):f.lab_compare_ref(paper.id,pid)

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	if DataDir.is_default():
		get_tree().quit(4)
		return
	for frame in 130:await get_tree().process_frame
	get_tree().paused=true
	var root:=OS.get_environment("PAPER_ROOT")
	if root.is_empty():get_tree().quit(3);return
	var n:=int(OS.get_environment("PAPER_COUNT"))
	var seed0:=int(OS.get_environment("PAPER_SEED"))
	var judge:bool="--judge" in OS.get_cmdline_user_args()
	var out:=FileAccess.open(root.path_join("results.ndjson" if judge else "papers.ndjson"),FileAccess.WRITE)
	var admissions:=[]
	var tests:=[]
	if judge:
		admissions=JSON.parse_string(FileAccess.get_file_as_string(root.path_join("locked.json")))
		assert(admissions.size()==n)
	var passed:=0
	for i in n:
		var c:=Gen.generate_new(i%4,(i/4)%4,seed0+i*13)
		if not c.has("code"):push_error("Unavailable");break
		var f:=File.new(c)
		uncover(f)
		var view:=paper_view(f,menu)
		if not judge:
			out.store_line(JSON.stringify(view))
			tests.append(c.code)
		else:
			if not apply_lock(f,admissions[i]):
				out.store_line(JSON.stringify([i,false,"Not filed"]))
				continue
			var result:=f.grade()
			passed+=int(result.solved)
			out.store_line(JSON.stringify([i,result.solved,result.ok,result.of,result.dims.map(func(row):return [row.key,row.state])]))
		if i%100==99:out.flush()
	if not judge:
		var codes:=FileAccess.open(root.path_join("codes.json"),FileAccess.WRITE)
		codes.store_string(JSON.stringify(tests))
		codes.close()
	out.close()
	print("PAPER_END ",n," ",passed," ",judge)
	get_tree().quit(0 if not judge or passed==n else 2)
