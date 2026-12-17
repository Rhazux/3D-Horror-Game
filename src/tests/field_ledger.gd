extends Node

const Gen:=preload("res://scripts/cases/nc_gen_v9.gd")
const Ledger:=preload("res://scripts/cases/night_history.gd")
var errors:=0
var counts:={}
func verify(ok:bool,what:String)->void:
	if not ok:
		errors+=1
		if errors<10:print("FAIL ",what)

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	if DataDir.is_default():
		get_tree().quit(4)
		return
	for frame in 130:await get_tree().process_frame
	get_tree().paused=true
	var n:=0
	var rejects:=[]
	var shapes:={}
	for m in 4:
		for d in 4:
			for i in 6:
				var case_data:=Gen.generate_new(m,d,966151+i*1829+d*333+m,{},rejects)
				if not case_data.has("night"):
					verify(false,"No case")
					continue
				var book:Dictionary=case_data.night.get("history",{})
				verify(not book.is_empty(),"Missing shift")
				if book.is_empty():continue
				verify(book.seal==Ledger.digest(book),"Changed ledger")
				var file:=preload("res://scripts/cases/case_file.gd").new(case_data)
				var first:String=case_data.active_ids[0]
				verify(Ledger.public_rows(file,first).is_empty(),"Before visit")
				file.collect("soupis","R",1.)
				file.mark_read("soupis")
				verify(Ledger.public_rows(file,first).is_empty(),"Hidden reverse")
				file.note_reverse("soupis")
				var times:=Ledger.public_rows(file,first)
				verify(times.size()==1 and times[0][0]==book.people[first].line[0][1]-75600,"Arrival receipt")
				verify(file.person(first).name in file.display_ev("soupis").back,"Missing receipt")
				var again:=Gen.from_code(case_data.code)
				verify(again.night.history.seal==book.seal,"Different replay")
				var restore:Dictionary=JSON.parse_string(JSON.stringify(book))
				verify(restore.seal==Ledger.digest(restore),"Save/load")
				restore.people.victim.line[0][1]+=1
				verify(restore.seal!=Ledger.digest(restore),"Tamper")
				shapes[case_data.record_scene]=1
				for pid in book.people:
					var rows:Array=book.people[pid].line
					verify(rows[0][3]=="Sign in" and rows[-1][3]==("Scene secured" if pid=="victim" else "Sign out"),"Missing boundary")
					counts.people=counts.get("people",0)+1
					var t:int=rows[0][0]
					for row in rows:
						verify(t==row[0] and t<row[1],"Time discontinuity")
						t=row[1]
						counts[row[3] if row[3] in ["Walk","Transport","Rest break","Unlock"] else "other"]=counts.get(row[3] if row[3] in ["Walk","Transport","Rest break","Unlock"] else "other",0)+1
				counts.custody=counts.get("custody",0)+book.custody.size()
				counts.contacts=counts.get("contacts",0)+book.contacts.size()
				n+=1
	print("NIGHT AUDIT ",n," shifts ",shapes.size()," tapes ",counts," errors ",errors," declines ",rejects.size()," ",rejects.slice(0,3))
	get_tree().quit(0 if errors==0 and n==96 else 2)
