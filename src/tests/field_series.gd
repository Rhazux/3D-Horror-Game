extends Node
## Generator replay, witness roster and source independence. No user account.
const G:=preload("res://scripts/cases/nc_gen_v8.gd")
const History:=preload("res://scripts/cases/nc_gen_v6.gd")
const Tape:=preload("res://scripts/cases/ap2_tape.gd")
const File:=preload("res://scripts/cases/case_file.gd")
var errors:=0
var checked:=0
func _ready():
	if DataDir.is_default():get_tree().quit(4);return
	var rng:=RandomNumberGenerator.new()
	rng.seed=40190216
	var history:={"recent":[],"seen":{}}
	var output:=FileAccess.open(DataDir.p("history.ndjson"),FileAccess.WRITE)
	for address in 5:
		var last:={}
		var gap:=1000
		var discarded:=[]
		var count:=0
		for i in 100:
			var map:int=address if address<4 else i%4
			var c:=G.generate_new(map,i%4,rng.randi()%33554432,history,discarded)
			if c.has("error") or c.is_empty():errors+=1;continue
			History.remember(history,c)
			var key:String=c.get("record_scene","")
			var cast:=[]
			if key!="":
				count+=1
				for line in Tape.master(key).cues:
					if line[2] in ["","V"]:continue
					var pid:String=Tape.Faces.ROLES[line[2]]
					if not c.active_ids.has(pid):errors+=1
					if not pid in cast:cast.append(pid)
				if last.has(key):gap=mini(gap,i-int(last[key]))
				last[key]=i
				if checked<4+address*4:proof(c)
			output.store_line(JSON.stringify([address,i,c.map,c.code,key,c.structure,c.sequence,c.opening,c.final_method,cast]))
			if i%10==0:await get_tree().process_frame
		if gap<2:errors+=1
		print("SERIES ",address," dialogue ",count," masters ",last.size()," gap ",gap," rejected ",discarded.size()," errors ",errors)
	output.close()
	print("HISTORY END errors ",errors," grade checks ",checked)
	get_tree().quit(1 if errors else 0)

func proof(c:Dictionary):
	checked+=1
	var f=File.new(c)
	for e in c.evidence:
		if e.kind in ["terminal","phone"]:continue
		f.collect(e.id,e.room,1.)
		f.mark_read(e.id)
		f.note_reverse(e.id)
	for e in c.evidence:
		if e.kind in ["sample","print"]:
			for pid in f.references(f.trace_kind(e.id)):f.lab_compare_ref(e.id,pid)
	var logbook:=Tape.state(f,"service_audio")
	var i:=0
	for line in Tape.master(c.record_scene).cues:
		logbook.seen[line[5]]=true
		Tape.cite(f,"service_audio",i,true)
		i+=1
	var refs:=f.known_for_solver()
	for dim in f.dims():
		if dim=="record":
			var expected:String=G.evaluate(f,[]).truth_text
			f.set_draft(dim,"a" if expected==c.record_options[0].text else "b")
			for id in c.work_order+["station_O"]:f.cite(dim,id)
		else:
			f.set_draft(dim,c.truth["person" if dim=="who" else dim])
			for e in refs:
				if not e.facts.is_empty():f.cite(dim,e.id)
	var restored=File.from_dict(JSON.parse_string(JSON.stringify(f.to_dict())))
	var row:Dictionary=restored.grade()
	if not row.solved:
		errors+=1
		print("FAIL PROOF ",c.code," ",row.dims.map(func(k):return [k.key,k.state]))
	var log2:=Tape.state(restored,"service_audio")
	for clip in log2.cites.values():clip.media_out_ms+=1
	if restored.grade().dims.back().state==restored.ST_OK:errors+=1
