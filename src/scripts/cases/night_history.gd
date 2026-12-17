extends RefCounted
## N9 private reconstruction. Paper precision is separate from simulated seconds.
## No renderer, player, career or random stream participates in this calculation.
const E := 75600
const Senses := preload("res://scripts/cases/night_senses.gd")
const Plan := preload("res://scripts/cases/night_travel.gd")
const Clock := preload("res://scripts/cases/field_clocks.gd")
const Data := preload("res://scripts/cases/nc_data_v3.gd")
var graph
var c:Dictionary
var people:={}
var jobs:={}
var transfers:=[]
var observations:=[]
var issues:=[]
var records:={}
var owner:={}
var route_cache:={}
var start:int
var found:int
var strike:int
var place:String
var assailant:String

func _person(pid:String,label:String,role:String,reason:String,statement:="")->void:
	people[pid]={"name":label,"role":role,"purpose":reason,"claim":statement,"line":[],"permits":[]}
	jobs[pid]=[]

func _job(pid:String,a:int,z:int,room:String,task:String,source:="",paired:="")->void:
	jobs[pid].append({"a":a,"z":z,"room":room,"task":task,"source":source,"paired":paired})

func _exchange(item:String,a:int,room:String,giver:String,receiver:String,source:String)->void:
	transfers.append({"item":item,"at":a,"room":room,"from":giver,"to":receiver,"source":source})

func _observe(who:String,target:String,at:int,room:String,what:String,source:String,precision:int)->void:
	observations.append({"observer":who,"target":target,"at":at,"room":room,"what":what,
		"source":source,"precision":precision})

func _station(ev:Dictionary)->String:
	if graph.centres.has(ev.place):return ev.place
	if ev.source=="alibi_svedek":
		for k in c.room_names:
			if ev.place.ends_with(c.room_names[k]+" work sheet") or ev.place.ends_with(" · "+c.room_names[k]):
				return k
	return "off:"+ev.place

func _cast()->void:
	for p in c.persons:
		_person(p.id,p.name,p.role,p.detail,p.statement[0])
		people[p.id].relation=p.get("relation","")
		people[p.id].badge=p.code
	_person("victim",c.victim.name,c.victim.role,c.motive)
	for id in c.not_involved:
		var p:Dictionary=Data.PEOPLE.filter(func(x):return x.id==id)[0]
		_person(id,p.name,p.role,"Early shift")
		var out:int=start-2100-int((c.code+id).sha256_text().left(4).hex_to_int()%1800)
		_job(id,out-900,out-15,"V","Return day pass","absent")
	var positions:=["R","R","A","R","S","A","L","T"]
	for i in c.staff_names.size():
		var id:="staff"+str(i)
		var brief:String=["Counter duty","Rounds","Minutes","Desk duty","Check attendance","File exhibits","Stores","Close premises"][i]
		_person(id,c.staff_names[i],"Duty staff",brief)
		_job(id,mini(int(c.night.call),start-8100)-1200,mini(int(c.night.call),start-8100)-1140,positions[i],brief)
		_job(id,found+2100,found+2161,positions[i],"Complete log")
	# Anonymous staff are distinct from the people on the duty register.
	if c.record_scene=="round":
		_person("nora","Nora Vale","Nurse","Check bed four")
		_person("courier","Courier","Courier","Parcel round")
		_job("courier",79750,79769,"V","Delivery","route_book")
		if c.night.test:
			_person("relief","Relief nurse","Nurse","Cover reception")
			_person("sister","Ward sister","Nurse","Watch bed four")
			_job("sister",79792,79809,"X","Watch bed four","route_book")
			_observe("sister","nora",79800,"X","Face at the bed","route_book",1)
		_exchange("parcel",79765,"V","courier","relief" if c.night.test else "nora","route_book")

func _orders()->void:
	for ev in c.night.events:
		# Key observations are not issues. Rebuild the full sequence from the receipts.
		if ev.activity in ["key_hold","key_return","Attack","Last call"]:continue
		if ev.source=="" and ev.pid in c.active_ids and ev.end==c.night.call-300:
			# Flexible work before the fixed line check, scheduled around earlier receipts.
			people[ev.pid].base=ev.place
			people[ev.pid].arrival=ev.begin
			continue
		var room:=_station(ev)
		_job(ev.pid,ev.begin,ev.end,room,ev.activity,ev.source)
		if ev.source=="alibi_svedek":
			var at:int=ev.begin-60
			_job(ev.pid,at,at+3,"R","Pass the desk","svedek")
			_job("staff3",at,at+3,"R","Watch desk","svedek")
			_observe("staff3",ev.pid,at,"R","Passing only. Destination unseen.","svedek",60)
			_job("staff4",ev.begin,ev.end,room,"Check work sheet",ev.source)
	var at:int=E+int(c.last_seen.t)
	var witness:String=c.last_seen.person
	# Meet at their actual post if the observer is already occupied.
	var site:String=people[witness].get("base","R")
	var occupied:=false
	for job in jobs[witness]:
		if job.a<=at and at<job.z:
			site=job.room
			occupied=true
	if not occupied:_job(witness,at,at+4,site,"Meet before rounds","uvod")
	_job("victim",at,at+4,site,"Last confirmed sighting","uvod")
	_observe(witness,"victim",at,site,"Last confirmed sighting","uvod",60)
	if records.has("desk_log"):
		var n:=0
		for p in c.persons:
			if p.name not in records.desk_log.front:continue
			var pass_at:=start-2390+n*4
			_job(p.id,pass_at,pass_at+2,"R","Cross the desk","desk_log")
			n+=1
	var passes:={}
	for p in c.persons:passes[p.code]=p.id
	for doc in c.evidence:
		for fact in doc.facts:
			match fact.t:
				"key_hold","key_return","key_board":
					var stamp:int=E+int(fact.get("from",fact.get("at",0)))
					if fact.t=="key_board":
						if doc.id=="kontrola_tabule":
							_job("staff1",stamp,stamp+2,"R","Check hook",doc.id)
						continue
					var pid:String=fact.person
					if doc.id=="pozorovani":
						_person("cleaner","Agency cleaner","Cleaner","Clean corridor")
						_job("cleaner",stamp,stamp+2,place,"Watch door",doc.id)
						_job(pid,stamp,stamp+2,place,"Unlock",doc.id)
						_observe("cleaner",pid,stamp,place,"At the lock",doc.id,60)
						continue
					var back:bool=fact.t=="key_return"
					_job(pid,stamp,stamp+2,"R","Return key" if back else "Collect key",doc.id)
					_job("staff0",stamp,stamp+2,"R","Countersign key",doc.id)
					_exchange("key:"+place,stamp,"R",pid if back else "staff0","staff0" if back else pid,doc.id)
				"issues":
					for loan in fact.list:
						var pid:String=passes[loan.code]
						for when in [loan.from,loan.to]:
							if when<0:continue
							var back:bool=when==loan.to
							var stamp:int=E+int(when)
							_job(pid,stamp,stamp+2,"L","Return stock" if back else "Draw stock",doc.id)
							_job("staff6",stamp,stamp+2,"L","Countersign stock",doc.id)
							_exchange("stock:"+str(loan.no),stamp,"L",pid if back else "staff6","staff6" if back else pid,doc.id)

func _incident()->void:
	var last:=strike+1
	var call_source:="hovor_obeti" if records.has("hovor_obeti") else "uvod"
	_job("victim",start-120,last,place,"Last telephone call",call_source)
	if records.has("predani"):
		# The victim calls from behind a locked door. The final key holder must
		# actually be there to open it. A witnessed unlock may share this minute.
		var unlock:=start-120
		var witness_at:int=E+int(records.pozorovani.facts[0].from) if records.has("pozorovani") else -1
		if witness_at!=unlock:_job(assailant,unlock,unlock+2,place,"Unlock")
		_observe("victim",assailant,unlock,place,"Admitted at the door","",1)
	_job(assailant,start,last,place,"Strike","", "victim")
	# A receiver can stay off-hook after speech ends. Its circuit is not a voice.
	var object_id:String="object:"+c.truth.item
	for fact in records.predmet.facts:
		if fact.t=="item_no":object_id="stock:"+str(fact.no)
	if object_id.begins_with("object:"):
		_exchange(object_id,start,place,"@"+place,assailant,"")
	_exchange(object_id,strike,place,assailant,"@"+place,"predmet")
	var arrival:=last
	if place!=c.find_place:
		_job(assailant,last,last+30,place,"Prepare to drag","", "victim")
		_job("victim",last,last+30,place,"After death","",assailant)
		arrival=last+30+_path(place,c.find_place,2.5).seconds
		_job(assailant,arrival,arrival+12,c.find_place,"Leave the body","", "victim")
	_job("victim",arrival,found+90,c.find_place,"Body at discovery site","ohledani")
	_job("staff7",found,found+90,c.find_place,"Find the body","ohledani")
	_job("staff5",found+180,found+300,place,"Secure exhibits","predmet")
	_exchange(object_id,found+185,place,"@"+place,"staff5","predmet")
	_observe("staff7","victim",found,c.find_place,"Discovery","ohledani",60)

# Follow the same portals as the walk estimator. Split the exact polyline into
# contiguous legs. Round the cumulative duration, never shorten a traversal.
func _path(a:String,z:String,load_factor:float)->Dictionary:
	var key:=[a,z,load_factor]
	if route_cache.has(key):return route_cache[key]
	var src:="V" if a.begins_with("off:") else a
	var dst:="V" if z.begins_with("off:") else z
	var legs:=[]
	var elapsed:=0.0
	if a!=src and a!=z:
		elapsed=_outside(a)
		legs.append([a,src,int(elapsed),""])
	var plan:Dictionary=graph.route(src,dst,true)
	if plan.is_empty():
		issues.append("Missing route "+src+" / "+dst)
		return {"seconds":0,"legs":[]}
	var pos:Vector2=graph.centres[src]
	for i in range(1,plan.via.size()):
		var here:String=plan.via[i-1]
		var next:String=plan.via[i]
		var edge:Dictionary=graph.portals[here].filter(func(x):return x.next==next)[0]
		var length:=pos.distance_to(edge.at)
		if i==plan.via.size()-1:length+=edge.at.distance_to(graph.centres[next])
		elapsed+=load_factor*(length/Plan.PACE+int(edge.leaf)*Plan.HANDLING)
		legs.append([here,next,ceili(elapsed),edge.key])
		pos=edge.at
	if z!=dst and a!=z:
		elapsed+=_outside(z)
		legs.append([dst,z,ceili(elapsed),""])
	var result:={"seconds":ceili(elapsed),"legs":legs}
	route_cache[key]=result
	return result

func _outside(label:String)->float:
	var text:=label.to_lower()
	if "hospital" in text or "ambulance" in text or "van run" in text:return 240.0
	if "floor" in text or "lift" in text or "tower" in text:return 105.0
	return 60.0

func _idle(pid:String,a:int,z:int,where:String)->void:
	var line:Array=people[pid].line
	if z<=a:return
	var title:String="Work at assigned post" if pid in c.active_ids else people[pid].purpose
	if where.begins_with("off:"):title="Wait at the duty post"
	elif where=="V":title="Wait at reception"
	elif where!=people[pid].get("base",where):title="Check the duty slip"
	if z-a>=900 and pid in c.active_ids and not people[pid].has("break_at"):
		var pause:int=a+int((z-a)/3)
		people[pid].break_at=pause
		line.append([a,pause,where,title])
		line.append([pause,pause+300,where,"Rest break"])
		a=pause+300
	line.append([a,z,where,title])

func _link(pid:String,prior:Dictionary,event:Dictionary)->void:
	var a:String=prior.room
	var z:String=event.room
	var dragging:bool=prior.task in ["Prepare to drag","After death"]
	var path:=_path(a,z,2.5 if dragging else 1.0)
	var first:int=event.a-path.seconds
	var timed:bool=pid=="nora" and a=="V" and z=="X" and int(c.night.transfer)>0
	if timed:first=event.a-maxi(int(c.night.transfer),path.seconds)
	if first<prior.z:
		issues.append("Overlap "+pid+" / "+prior.task+" / "+event.task)
		return
	_idle(pid,prior.z,first,a)
	var line:Array=people[pid].line
	if timed and event.a-first>path.seconds:
		line.append([first,event.a-path.seconds,a,"Safety interlocks"])
		first=event.a-path.seconds
	var cursor:=first
	for step in path.legs:
		if step[3]!="":
			people[pid].permits.append([cursor,first+step[2],step[3],"Duty escort" if pid=="victim" and dragging else "Shift pass"])
		line.append([cursor,first+step[2],step[0],"Transport" if dragging else "Walk",step[1],step[3]])
		cursor=first+step[2]

func _timeline(pid:String)->void:
	var tasks:Array=jobs[pid]
	if tasks.is_empty():
		issues.append("No entries for "+pid)
		return
	tasks.sort_custom(func(x,y):return x.a<y.a)
	var first:Dictionary=tasks[0]
	var arrival:int=first.a-_path("V",first.room,1.0).seconds-60
	if pid in c.active_ids:
		var base:String=people[pid].base
		var clock_in:int=mini(people[pid].arrival,arrival-600)
		tasks.push_front({"a":clock_in,"z":clock_in+180,"room":base,"task":"Report for duty","source":""})
		arrival=clock_in-_path("V",base,1.0).seconds-15
	var prior:={"z":arrival,"room":"V","task":"Sign in"}
	var line:Array=people[pid].line
	line.append([arrival-15,arrival,"V","Sign in"])
	for event in tasks:
		_link(pid,prior,event)
		line.append([event.a,event.z,event.room,event.task,"",event.source])
		prior=event
	if pid!="victim":
		var exit:int=prior.z+_path(prior.room,"V",1.0).seconds
		_link(pid,prior,{"room":"V","a":exit,"task":"Sign out"})
		line.append([exit,exit+15,"V","Sign out"])
	else:
		line.append([prior.z,prior.z+15,prior.room,"Scene secured"])

func _present(pid:String,at:int,room:String)->bool:
	if pid.begins_with("@"):return pid=="@"+room
	for row in people[pid].line:
		if row[0]<=at and at<row[1]:return row[2]==room and row[3] not in ["Walk","Transport"]
	return false

func _check()->void:
	for pid:String in people:
		var prev:=[]
		for row in people[pid].line:
			if row[0]>=row[1] or (not prev.is_empty() and (prev[1]!=row[0] or prev[2]!=row[2])):
				issues.append("Broken interval "+pid)
				break
			prev=[row[0],row[1],row[4] if row[3] in ["Walk","Transport"] else row[2]]
	for ob in observations:
		for pid in [ob.target,ob.observer]:
			if not _present(pid,ob.at,ob.room):issues.append("Missed contact "+pid)
	transfers.sort_custom(func(a,b):return a.at<b.at if a.at!=b.at else a.item<b.item)
	for x in transfers:
		if owner.get(x.item,x.from)!=x.from or x.from==x.to:issues.append("Broken custody "+x.item)
		for pid in [x.from,x.to]:
			if not _present(pid,x.at,x.room):issues.append("Absent at transfer "+pid)
		owner[x.item]=x.to
		if x.item.begins_with("key:") and x.at<=start-120 and x.to==assailant:
			people[assailant].permits.append([x.at,strike+1,x.item,"Signed issue"])
	if records.has("predani"):
		var key_id:="key:"+place
		if owner.get(key_id)!=assailant:issues.append("No scene key")
		for row in people[assailant].line:
			if row[3]!="Unlock":continue
			if not people[assailant].permits.any(func(p):return p[2]==key_id and p[0]<=row[0] and row[0]<p[1]):
				issues.append("No signed issue at door")
	if records.has("kontrola_tabule"):
		var at:int=E+int(records.kontrola_tabule.facts[0].at)
		var holder:="staff0"
		for x in transfers:
			if x.item.begins_with("key:") and x.at<=at:holder=x.to
		if holder!="staff0":issues.append("Hook occupied at the wrong time")
	for who in c.night.cast:
		var mic:String=records.service_audio.room
		if not _present(who,c.night.call,mic) or not _present(who,c.night.call+27,mic):
			issues.append("Speaker absent")
	if place!=c.find_place:
		var path:Array=people.victim.line.filter(func(row):return row[3]=="Transport")
		var other:Array=people[assailant].line.filter(func(row):return row[3]=="Transport")
		if path.is_empty() or path!=other:issues.append("Unpaired movement")

static func digest(data:Dictionary)->String:
	var copy:=data.duplicate()
	copy.erase("seal")
	return JSON.stringify(JSON.parse_string(JSON.stringify(copy))).sha256_text()

func compile(file:Dictionary)->Dictionary:
	c=file
	graph=Plan.new(c)
	start=c.night.start
	found=E+int(c.found_time)
	strike=E+int(c.attack)
	place=c.truth.place
	assailant=c.truth.person
	for ev in c.evidence:records[ev.id]=ev
	_cast()
	_orders()
	_incident()
	if c.night.has("watch"):Senses.schedule(self,c.night.watch)
	for pid:String in people:_timeline(pid)
	_check()
	if not issues.is_empty():return {}
	observations.sort_custom(func(x,y):return x.at<y.at)
	var data:={"edition":1,"people":people,"contacts":observations,"custody":transfers,
		"speech_end":strike,"disconnect":start+30,"parent":c.night.digest}
	data.counterfoils={}
	for pid in c.active_ids:
		data.counterfoils[pid]=int(people[pid].line[0][1])-E
	if c.night.has("watch"):
		Senses.resolve(self,data)
		if not issues.is_empty():return {}
	data.seal=digest(data)
	return data

# Evidence-facing view. No access to private routes or truth. A named roster on
# its own cannot establish attendance, nor can a tape clock be silently corrected.
static func public_rows(file,pid:String)->Array:
	var rows:=[]
	var groups:={}
	for id in file.found:
		if id in file.unread:continue
		for fact in file.ev(id).get("facts",[]):
			if fact.t=="roster":
				for group in fact.map:
					if pid in fact.map[group]:groups[group]=id
	for id in file.found:
		if id in file.unread:continue
		var e:Dictionary=file.ev(id)
		for fact in e.get("facts",[]):
			if fact.t=="alibi" and pid in fact.persons:
				rows.append([int(fact.from),id,_stamp(fact.from)+" – "+_stamp(fact.to)+"   "+e.title])
			if fact.t=="group_alibi" and groups.has(fact.group):
				var rota:String=groups[fact.group]
				rows.append([int(fact.from),id,_stamp(fact.from)+" – "+_stamp(fact.to)+"   "+e.title])
				rows.append([int(fact.from),rota,"↳ "+fact.group+"   /   "+file.ev(rota).title])
			if fact.t in ["key_hold","key_return"] and fact.person==pid:
				var when:int=fact.get("from",fact.get("at",0))
				var action:="Seen at the lock" if id=="pozorovani" else ("Returned" if fact.t=="key_return" else "Issued")
				rows.append([when,id,_stamp(when)+"   "+action+"   /   "+e.title])
			if fact.t=="issues" and file.has("kody") and not file.unread.has("kody"):
				for receipt in fact.list:
					if receipt.code!=file.person(pid).code:continue
					var end:="No return logged" if receipt.to<0 else "Returned "+_stamp(receipt.to)
					rows.append([int(receipt.from),id,_stamp(receipt.from)+"   No. "+str(receipt.no)+"   /   "+end])
					rows.append([int(receipt.from),"kody","↳ "+receipt.code+"   /   "+file.ev("kody").title])
		if id=="soupis" and file.inquiry.get("backs",{}).has(id):
			var stamps:Dictionary=file.c.get("night",{}).get("history",{}).get("counterfoils",{})
			if stamps.has(pid):
				var issued:int=stamps[pid]
				rows.append([issued,id,_stamp(issued)+"   Signed in   /   "+e.title])
		if id=="service_audio":
			var rec:Dictionary=e.recording
			var tape:=preload("res://scripts/cases/ap2_tape.gd")
			var log:Dictionary=tape.state(file,id)
			for cue in tape.master(rec.asset).cues:
				if cue[2]!="" and tape.role_name(cue[2])==file.person(pid).name and tape.available(log,cue):
					var at:int=int((rec.wall_ms+cue[0])/1000)-E
					rows.append([at,id,"B "+_stamp(at,true)+"   “"+cue[3]+"”"])
					break
	rows.sort_custom(func(a,b):return a[0]<b[0] if a[0]!=b[0] else not a[2].begins_with("↳") and b[2].begins_with("↳"))
	return rows

static func _stamp(relative:int,exact:=false)->String:
	return Clock.on_paper(relative,exact)

static func _where(file:Dictionary,room:String)->String:
	if room.begins_with("off:"):return "Other post   /   "+room.trim_prefix("off:")
	return file.room_names.get(room,"Corridor B" if room=="B" else room)

static func _label(book:Dictionary,pid:String,file:Dictionary)->String:
	if pid.begins_with("@"):return _where(file,pid.substr(1))
	return book.people[pid].name

# Published only under the existing spoiler reveal, never in the journal.
static func afterword(file:Dictionary,pid:String)->Array:
	var book:Dictionary=file.night.history
	var person:Dictionary=book.people[pid]
	var out:=[]
	var titles:={}
	for e in file.evidence:titles[e.id]=e.title
	for event in person.line:
		var action:String=event[3]
		var site:=_where(file,event[2])
		var proof:=""
		if action in ["Walk","Transport"]:
			site+=" → "+_where(file,event[4])
			if event[5]!="":site+="   ·   staff access"
		elif event.size()>5:proof=titles.get(event[5],"")
		out.append([event[0],_stamp(event[0]-E,true)+" – "+_stamp(event[1]-E,true),action+"   /   "+site,proof])
	for ob in book.contacts:
		if ob.observer!=pid and ob.target!=pid:continue
		out.append([ob.at,_stamp(ob.at-E,ob.precision==1),book.people[ob.observer].name+" saw "+book.people[ob.target].name+"   ·   "+ob.what,titles.get(ob.source,"")])
	for x in book.custody:
		if x.from!=pid and x.to!=pid:continue
		var item:String=x.item
		if item.begins_with("stock:"):item="Stock no. "+item.get_slice(":",1)
		if item.begins_with("key:"):item=_where(file,item.get_slice(":",1))+" key"
		if item.begins_with("object:"):
			for obj in file.items_list:
				if obj.id==item.get_slice(":",1):item=obj.text
		out.append([x.at,_stamp(x.at-E,true),item+"   ·   "+_label(book,x.from,file)+" → "+_label(book,x.to,file),titles.get(x.source,"")])
	out.append_array(Senses.detail(book,pid))
	out.sort_custom(func(a,b):return a[0]<b[0])
	return out
