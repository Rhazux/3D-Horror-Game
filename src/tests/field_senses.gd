extends Node

const G=preload("res://scripts/cases/nc_gen_v9.gd")
const CF=preload("res://scripts/cases/case_file.gd")
const S=preload("res://scripts/cases/night_senses.gd")
var failures:=0
var checks:=0

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failures+=1
		if failures<=8:print("FAIL ",what)

func _ready():
	if DataDir.is_default():
		get_tree().quit(4)
		return
	for mode in ["shut","covered","corner"]:
		check(S.view(2,1,2,mode,true,true)[0]==0,mode)
	check(S.view(2,1,2,"clear",false,true)[0]==1,"stranger")
	check(S.view(2,1,2,"frost",true,true)[0]==1,"opaque")
	check(S.view(2,-1,2,"open",true,true)[0]==0,"turned away")
	check(S.view(2,1,1,"open",true,true)[0]==1,"dim")
	check(S.view(4,1,2,"open",true,true)[0]==1,"range")
	check(S.view(2,1,2,"open",true,true)[0]==2,"recognise")
	check(S.listen(2,1,62,61,true)[0]==0,"motor")
	check(S.listen(2,17,62,30,true)[0]==1,"glass")
	check(S.listen(2,1,62,30,true)[0]==2,"clear")
	check(S.listen(2,0,74,30,false)[0]==1,"no invented words")
	check(S.listen(4,17,62,30,true)[0]==1 and S.listen(4,17,61,30,true)[0]==0,"noise threshold")
	check(S.row_at([[10,20],[20,25]],20)==[20,25],"crossing")
	var conditions:={}
	var cloth:={}
	var tested:=0
	var events:=0
	var cases:=0
	for i in 160:
		var c:=G.generate_new(i%4,(i/4)%4,1015300+i*13)
		check(c.has("code"),"generation")
		if not c.has("code"):continue
		cases+=1
		var book:Dictionary=c.night.history
		var sim:Dictionary=book.senses
		var w:Dictionary=c.night.watch
		var f:=CF.new(c)
		var key:=""
		for id in f.survey.extra:
			if f.ev(id).get("watch_packet",false):key=id
		check(key!="" and not f.save_observation(key,"see",2),"premature")
		if key=="":continue
		for id in ["entry",key]:
			f.collect(id,f.ev(id).room,1.)
			f.mark_read(id)
			check(not f.witness_ready(key),"reverse needed")
			f.note_reverse(id)
		check(f.witness_ready(key),"read both")
		var aid:=preload("res://scripts/cases/field_service.gd")
		check(aid.offer(f,"reference").is_empty(),"missing control")
		f.collect("control",f.ev("control").room,1.)
		f.mark_read("control")
		f.note_reverse("control")
		check(aid.offer(f,"reference").get("pair",[])==["control","entry"],"service pair")
		check("Duty check" in f.display_ev("entry").back and "Issue list" in f.display_ev(key).back,"visible")
		check(not f.save_observation(key,"see",3) and not f.save_observation(key,"who",0),"invalid")
		check(f.save_observation(key,"hear",1) and f.save_observation(key,"see",2),"annotate")
		var saved=CF.from_dict(JSON.parse_string(JSON.stringify(f.to_dict())))
		check(saved.inquiry.get("watch_note",{}).get("see")==2 and saved.witness_ready(key),"restore")
		check(G.validate(saved.c).is_empty(),"integrity")
		check(saved.display_ev(key).back==f.display_ev(key).back,"stable record")
		check(aid.offer(saved,"reference")==aid.offer(f,"reference"),"stable offer")
		check(saved.grade().get("watch_note",{}).get("hear")==1,"result")
		saved.result={"solved":false}
		check(not saved.save_observation(key,"hear",0),"sealed archive")
		conditions[w.state]=true
		cloth[w.fabric]=true
		tested+=int(sim.tests)
		events+=sim.events.size()
		check(sim.by.size()==book.people.size(),"person coverage")
		for pid in book.people:
			check(S.detail(book,pid).size()==sim.by[pid].size(),"afterword")
			for row in sim.by[pid]:
				var e:Dictionary=sim.events[row[0]]
				check(e.actor!=pid and (pid!="victim" or e.at<=book.speech_end),"impossible observation")
				check(row[2]!=2 or e.speech,"noise became words")
				if pid==w.watch and e.kind=="round":
					check(row[1]==sim.round.see and row[2]==sim.round.hear and row[6]==w.post,"wrong post")
		if i<8:
			saved.c.night.watch.distance=9
			check(not G.validate(saved.c).is_empty(),"tampered note")
			var old:=G.NG.from_code(c.code.trim_suffix("-P1"))
			check(old.has("night") and not old.night.has("watch"),"legacy")
	check(cloth.size()==12 and conditions.size()==S.MODES.size(),"variety")
	print("SENSES ",cases," EVENTS ",events," SAMPLES ",tested," CONDITIONS ",conditions.size()," CLOTH ",cloth.size()," CHECKS ",checks," FAILED ",failures)
	get_tree().quit(0 if failures==0 else 1)
