extends RefCounted
## Historic shift reconstruction. Inputs are in metres, civil seconds and relative
## level steps. These are game rules, not calibrated sound or biometric measurements.
const Clock := preload("res://scripts/cases/field_clocks.gd")
const Sheet := preload("res://scripts/cases/scene_manifest.gd")
const E := 75600
const SIGHT := ["No view","Figure, no ID","Recognisable face"]
const SOUND := ["No distinct sound","A sound only","Words clear"]
const POSTS := [
	["linen trolley","folding screen","extractor","Put the folded linen on the lower shelf."],
	["costume rail","blackout drape","projector","Put the spare coat behind the screen."],
	["return cage","canvas partition","sorter","Leave the returns on the lower rack."],
	["vestment stand","folding screen","organ blower","Hang the spare robe by the door."]]
const MOVES := ["Wheel past the opening","Stop to mend a snag","Check a return","Leave a bundle"]
const MODES := ["clear","frost","covered","shut","open","clear","open","covered","frost","open","clear","open","clear","open"]
const CHECKS := "Station test   /   At 2 m only a familiar face can be identified. This needs clear glass or an open gap, front light and a witness looking straight ahead. Backlight, frosted glass or a 4 m gap leaves an outline. A solid panel, a cover or a turned back blocks sight.\n\nWith the motor on, neither call carries. With it off, a raised call passes through glass as a murmur. A quiet request is a murmur in the open or through cloth and is lost behind glass. An open gap carries a raised call clearly. A solid panel blocks both. A covered opening passes a raised call clearly."
const SIGNS := ["open passage","clear pane","frosted pane","closed solid panel","covered opening"]
const THROUGH := ["open","clear","frost","shut","covered"]
const LOSS := {"open":1,"clear":17,"frost":17,"shut":31,"covered":5}

static func pick(c:Dictionary,key:String,n:int)->int:
	return Sheet.sequence(c,"watch/"+key)%n

# Independent routine on the same shift. The actor is staff, never a proxy for
# the culprit. The portable partition is documented for the date of the file.
static func prepare(c:Dictionary,plan)->Dictionary:
	var place:String=c.find_place
	var openings:Array=plan.portals[place].duplicate()
	openings.sort_custom(func(x,y):return x.next<y.next)
	var edge:Dictionary=openings[pick(c,"edge",openings.size())]
	var move:=pick(c,"run",4)
	var state:=pick(c,"conditions",MODES.size())
	var mode:String=MODES[state]
	var watch:String=["staff1","staff2","staff4","staff5"][pick(c,"watch",4)]
	var worker:String=["staff0","staff3","staff6","staff7"][pick(c,"duty",4)]
	var at:=mini(int(c.night.call),int(c.night.start)-8100)-780+pick(c,"minute",245)
	var obj:Array=POSTS[int(c.map)]
	var back:bool=state in [4,9]
	var dark:bool=state in [5,11]
	var machine:bool=state in [0,3,7,8,9,10]
	var far:bool=state in [6,10]
	var label:String=SIGNS[THROUGH.find(mode)]
	# Half-open leaf, glass and curtain are historic screening arrangements.
	var source:=46 if move==1 else 62
	var noise:=61 if machine else 30
	var event:={"familiar":pick(c,"earlier round",4)!=0,"at":at,"origin":place,"post":edge.next,"worker":worker,"watch":watch,
		"move":move,"state":state,"mode":mode,"partition":label,"away":back,"dim":dark,
		"distance":4 if far else 2,"floor":noise,"source":source,"object":obj[0],
		"motor":obj[2],"line":obj[3],"precision":1,"fabric":pick(c,"fabric",12)}
	return event

static func schedule(ledger,w:Dictionary)->void:
	var at:int=w.at
	ledger._job(w.watch,at-8,at+8,w.post,"Cover the next post")
	ledger._job(w.worker,at-8,at+8,w.origin,MOVES[w.move]+" · "+w.object)

# Local line from a period floor sketch. Closed panels obstruct the actual
# segment. Translucent glass may transmit a silhouette but never a face.
static func view(d:float,heading:float,light:int,mode:String,known:bool,face:bool)->Array:
	if mode in ["shut","covered","corner"]:return [0,"no clear line"]
	if heading<.42:return [0,"outside the field of view"]
	if light==0 or d>12.:return [0,"insufficient light or range"]
	if mode=="frost":return [1,"frosted glass"]
	if light<2:return [1,"only the outline was lit"]
	if heading<.82 or d>3.5:return [1,"outside recognition range"]
	if not face:return [1,"face turned away"]
	if not known:return [1,"identity unverified"]
	return [2,"lit face, known to the witness"]

static func listen(d:float,loss:int,volume:int,background:int,speech:bool)->Array:
	var margin:=volume-loss-background-roundi(6.0*log(maxf(1.,d))/log(2.0))
	if margin<3:return [0,"masked by distance, barrier or noise",margin]
	if not speech:return [1,"impact or mechanical noise",margin]
	if margin<12:return [1,"words masked",margin]
	return [2,"speech above the background",margin]

static func row_at(rows:Array,t:int)->Array:
	var lo:=0
	var hi:=rows.size()
	while lo<hi:
		var mid:=(lo+hi)/2
		if rows[mid][1]<=t:lo=mid+1
		else:hi=mid
	return rows[lo] if lo<rows.size() and rows[lo][0]<=t else []

static func edge(plan,a:String,z:String)->Dictionary:
	for x in plan.portals.get(a,[]):
		if x.next==z:return x
	return {}

static func location(plan,rows:Array,t:int)->Dictionary:
	var line:=row_at(rows,t)
	if line.is_empty() or not plan.centres.has(line[2]):return {}
	var room:String=line[2]
	var pos:Vector2=plan.centres[room]
	var heading:=Vector2.ZERO
	if line[3] in ["Walk","Transport"]:
		var to:=edge(plan,room,line[4])
		if to.is_empty():return {}
		var u:float=float(t-line[0])/float(line[1]-line[0])
		# Walking legs use their actual portal. Do not assign sight from the
		# destination before the observer has crossed the threshold.
		var i:=rows.find(line)
		if i>0 and rows[i-1][3]==line[3]:
			var src:=edge(plan,room,rows[i-1][2])
			if not src.is_empty():pos=src.at
		var goal:Vector2=to.at
		if i+1<rows.size() and rows[i+1][3]!=line[3] and plan.centres.has(line[4]):
			var dest:Vector2=plan.centres[line[4]]
			var length:=pos.distance_to(goal)
			var travel:=u*(length+goal.distance_to(dest))
			if travel>=length:
				room=line[4]
				pos=goal
				goal=dest
				u=(travel-length)/maxf(pos.distance_to(goal),.001)
			else:u=travel/maxf(.001,length)
		heading=pos.direction_to(goal)
		pos=pos.lerp(goal,u)
	return {"room":room,"at":pos,"heading":heading,"task":line[3]}

static func special(w:Dictionary)->Dictionary:
	var eye:=view(w.distance,-1. if w.away else 1.,1 if w.dim else 2,w.mode,w.familiar,true)
	var ear:=listen(w.distance,LOSS[w.mode],w.source,w.floor,true)
	return {"see":eye[0],"hear":ear[0],"visual":eye[1],"sound":ear[1],"margin":ear[2]}

static func _add(events:Array,at:int,pid:String,room:String,kind:String,loud:int,spoken:bool,source:String,partner:="",words:="")->void:
	events.append({"at":at,"actor":pid,"room":room,"kind":kind,"power":loud,"speech":spoken,
		"source":source,"partner":partner,"words":words})

static func events_for(ledger,w:Dictionary)->Array:
	var events:=[]
	_add(events,w.at,w.worker,w.origin,"round",w.source,true,"entry",w.watch,w.line)
	for ob in ledger.observations:
		_add(events,ob.at,ob.target,ob.room,"contact",45,false,ob.source,ob.observer)
	for loan in ledger.transfers:
		var actor:String=loan.from if not loan.from.begins_with("@") else loan.to
		var other:String=loan.to if actor==loan.from else loan.from
		_add(events,loan.at,actor,loan.room,"handling",49,false,loan.source,other)
	_add(events,ledger.strike,ledger.assailant,ledger.place,"impact",74,false,"")
	_add(events,ledger.start-112,"victim",ledger.place,"telephone",56,true,"")
	var audio:Dictionary=ledger.records.service_audio
	var tape:=preload("res://scripts/cases/ap2_tape.gd")
	var cues:Array=tape.master(audio.recording.asset).cues
	for cue in cues:
		if cue[2]=="":
			var sound:String=cue[3]
			if "start" not in sound.to_lower() and "stop" not in sound.to_lower() and "end" not in sound.to_lower():
				_add(events,int(ledger.c.night.call)+int(cue[0]/1000),"@"+audio.room,audio.room,"monitor",57,false,"service_audio","",sound)
			continue
		var pid:String=tape.Faces.ROLES[cue[2]]
		_add(events,int(ledger.c.night.call)+int(cue[0]/1000),pid,audio.room,"voice",59,true,"service_audio","",cue[3])
	events.sort_custom(func(a,b):return a.at<b.at)
	return events

# Only dated events can give knowledge. No live player state, frame time,
# culprit identifiers or answer checks influence the thresholds.
static func sample(ledger,w:Dictionary,ev:Dictionary,pid:String,loc:Dictionary,known:bool)->Dictionary:
	var graph=ledger.graph
	if ev.kind=="round" and pid==w.watch and loc.room==w.post and loc.task=="Cover the next post":return special(w)
	var barrier:="open"
	var room:String=loc.room
	var focus:Vector2=graph.centres[ev.room]
	var direct:=edge(graph,room,ev.room)
	var loss:=0
	var dist:=1.4
	var forward:=1.
	var light:=2
	var face:=true
	var intended:bool=pid==ev.partner and room==ev.room
	if ev.kind=="contact" and intended:
		var observer_post:Dictionary={"svedek":["Watch desk",2.4],"route_book":["Watch bed four",2.1],
			"pozorovani":["Watch door",2.7],"ohledani":["Find the body",.9],
			"":["Last telephone call",1.9],"uvod":[loc.task,1.8]}
		if not observer_post.has(ev.source) or observer_post[ev.source][0]!=loc.task:return {}
		dist=observer_post[ev.source][1]
		if ev.source=="route_book":
			# Nora must remain in the sightline across both sides of the reset.
			for second in range(79792,79809):
				if not ledger._present(ev.actor,second,room) or not ledger._present(pid,second,room):return {}
		known=true
	elif ev.kind=="handling" and intended:
		known=known or ev.source=="route_book"
		face=ev.source!="predmet"
	if not intended:
		var gaze:Vector2=loc.heading
		if gaze==Vector2.ZERO:
			gaze=Vector2.RIGHT.rotated(float(ledger.people[pid].bearing)*PI/4.)
		if room==ev.room:
			var offset:Vector2=loc.at-focus
			if offset.length()<.5:
				offset=Vector2.RIGHT.rotated(ledger.people[pid].position*PI/4.)*1.35
			dist=offset.length()
			forward=gaze.dot(-offset.normalized())
			face=ev.kind!="telephone" and ev.kind!="impact"
		elif not direct.is_empty():
			var opening:Vector2=direct.at
			var left:Vector2=loc.at-opening
			var right:=focus-opening
			dist=left.length()+right.length()
			forward=gaze.dot(-left.normalized())
			barrier="shut" if direct.leaf else "open"
			# Occupants in continuous transit open a door only at their crossing.
			if direct.leaf and loc.task in ["Walk","Transport"] and left.length()<=.65:barrier="open"
			if absi(int(ev.at)-int(w.at))<8 and [room,ev.room].has(w.origin) and [room,ev.room].has(w.post):
				barrier=w.mode
				light=1 if w.dim else 2
			loss=LOSS[barrier]
			if Geometry2D.get_closest_point_to_segment(opening,loc.at,focus).distance_to(opening)>.54:
				barrier="corner"
		else:
			# The loudest event is tested through each intervening doorway.
			# A turn cuts vision, even on a short acoustic path.
			var path:Dictionary=graph.route(room,ev.room,true)
			if path.is_empty():return {}
			dist=path.metres
			loss=path.doors*LOSS.shut+5*(path.via.size()-2)
			barrier="corner"
	var background:int=w.floor if room==w.post and absi(ev.at-w.at)<8 else 32
	# A recorder cue documents sound at the monitor, not a visible person.
	if ev.kind=="monitor":barrier="covered"
	if ev.kind=="round" and pid!=w.watch:
		light=1 if w.dim else 2
	if ev.kind=="impact" and not intended:face=false
	var eye:=view(dist,forward,light,barrier,known,face)
	var ear:=listen(dist,loss,ev.power,background,ev.speech)
	if eye[0]==0 and ear[0]==0 and not intended:return {}
	return {"see":eye[0],"hear":ear[0],"visual":eye[1],"sound":ear[1],"margin":ear[2]}

static func resolve(ledger,data:Dictionary)->void:
	var w:Dictionary=ledger.c.night.watch
	var events:=events_for(ledger,w)
	var by:={}
	for pid:String in ledger.people:
		var p:Dictionary=ledger.people[pid]
		p.bearing=pick(ledger.c,"gaze/"+pid,8)
		p.position=pick(ledger.c,"post/"+pid,8)
		by[pid]=[]
	var witnesses:={}
	var checked_post:=false
	var tests:=0
	var attempts:={}
	for i in events.size():
		var ev:Dictionary=events[i]
		var at:int=ev.at
		if not ledger._present(ev.actor,at,ev.room):
			ledger.issues.append("Missing stimulus source "+ev.kind)
			continue
		for pid:String in ledger.people:
			if pid==ev.actor or (pid=="victim" and at>ledger.strike):continue
			var person:Dictionary=ledger.people[pid]
			var loc:=location(ledger.graph,person.line,at)
			if loc.is_empty():continue
			tests+=1
			attempts[pid]=attempts.get(pid,0)+1
			var known:bool=pid.begins_with("staff") and ev.actor.begins_with("staff")
			if not w.familiar and ((pid==w.watch and ev.actor==w.worker) or (pid==w.worker and ev.actor==w.watch)):
				known=false
			var seen:=sample(ledger,w,ev,pid,loc,known)
			if seen.is_empty():continue
			if ev.kind=="round" and pid==w.watch:
				checked_post=loc.room==w.post and loc.task=="Cover the next post" and seen==special(w)
			if ev.kind=="contact" and pid==ev.partner and seen.see!=2:ledger.issues.append("Unconfirmed identification")
			if seen.see==2 and ev.kind=="contact" and pid==ev.partner:witnesses[i]=true
			by[pid].append([i,seen.see,seen.hear,seen.visual,seen.sound,seen.margin,loc.room])
	if not checked_post:ledger.issues.append("Missing observer at post")
	if witnesses.size()!=ledger.observations.size():ledger.issues.append("Unverified witness")
	data.edition=2
	data.senses={"attempts":attempts,"events":events,"by":by,"tests":tests,"round":special(w)}

static func words(c:Dictionary,book:Dictionary)->Dictionary:
	var w:Dictionary=c.night.watch
	var person:String=book.people[w.watch].name
	var who:String=book.people[w.worker].name
	var at:=Clock.on_paper(int(w.at)-E,true)
	var room:String=c.room_names.get(w.post,"Corridor B")
	var point:String=c.room_names[w.origin]
	var code:="Duty check • "+at+"   /   "+room
	var manner:="a quiet request" if w.source<50 else "a raised call"
	var task:="My back was to the opening." if w.away else "I was facing the opening."
	var lamp:="The worker faced the post in weak backlight." if w.dim else "The worker faced the post in full light."
	var motor:String=w.motor+(" running" if w.floor>40 else " off")
	var move:String=["A wheel caught on the cloth.","Someone stopped to pull a snag free.","A bundle was checked on return.","A bundle was left by the opening."][int(w.move)]
	var claim:String=["I signed for the round. That was my post, not proof of who came through.",
		"The supervisor wrote down the regular worker’s name. I signed for the load.",
		"The desk already had a name on the form when I checked the return.",
		"The name was filled in before the round. I signed below it."][w.move]
	var prior:="They had worked together." if w.familiar else "First shift together. They had never met."
	var slip:="\n\n"+code+"\n"+person+"  /  “"+task+" "+claim+"”\nRoster • "+who+". "+prior+" See the trace packet in "+point+"."
	var bearer:String=["lining","cuff","hem","button tab","dressing","coat facing","zip","keeper","strap","lace","eyelet tape","pinned ribbon"][int(w.fabric)]
	var trace:="\n\n"+at+"   /   "+point+"\n"+move+" Issue list • "+bearer+". "+str(int(w.distance))+" m to the post. "+lamp+" "+str(w.partition).capitalize()+", "+motor+". The issue log lists "+manner+" from the opening. Check the back of the duty note."
	return {"slip":slip,"trace":trace,"person":person,"name":who,"title":code}

static func finding(w:Dictionary)->String:
	var r:=special(w)
	return SIGHT[r.see]+" • "+r.visual+". "+SOUND[r.hear]+" • "+r.sound+". A voice alone does not establish identity."

static func detail(book:Dictionary,pid:String)->Array:
	var out:=[]
	if not book.has("senses"):return out
	for row in book.senses.by.get(pid,[]):
		var ev:Dictionary=book.senses.events[int(row[0])]
		var name:String=book.people.get(ev.actor,{}).get("name","")
		var description:String={"round":"a service round","contact":"a meeting","handling":"an object handled","impact":"an impact","telephone":"a telephone call","voice":"a line check","monitor":"the monitor"}[ev.kind]
		var view_text:String=SIGHT[int(row[1])]
		if row[1]==2:view_text+=" ("+name+")"
		var hearing:String=SOUND[int(row[2])]
		if row[2]==2:hearing+="   “"+ev.words+"”" if ev.words!="" else "  (no transcript)"
		if ev.kind=="monitor" and row[2]==1:hearing+="   "+ev.words
		var report:=view_text+"   /   "+hearing
		var why:=str(row[3])+"   ·   "+str(row[4])
		out.append([ev.at,Clock.on_paper(int(ev.at)-E,true),"Possible at "+description+"   ·   "+report,why])
	return out
