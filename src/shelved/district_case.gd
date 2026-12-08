extends RefCounted

const Fieldwork=preload("res://shelved/district_fieldwork.gd")
const NAMES = ["Ada Shaw","Ben Ford","May Cole","Leo Price","Ruth Dale","Tom Reed","Nora Bell","Ellis Ward","Vera Lowe","James West","Ethel Stone","Clive Nash","Dora Miles","Frank Scott","Anne Leigh","Eric Wells","Grace Todd","Jack Snow","Mary Blake","Owen Hart"]
const COUNTS = [6,8,12,20]
const CLOCKS = ["20:32–20:34","21:14–21:16","22:06–22:08"]
const QUESTIONS = ["Who carried out the assault?","Where did it take place?","What was the incident interval?","What was the dispute about?"]
const CURRENT_ADDRESSES = ["st_annes","blackthorn","north_quay","greywick"]
const MODES = {"cold":"Cold Case", "night":"Night Shift"}

static var reopened_cases: Dictionary={}
static var places: Array = []

static func addresses() -> Array:
	if places.is_empty():
		places = JSON.parse_string(FileAccess.get_file_as_string("res://shelved/addresses.json"))
	return places

static func code_for(site: int, level: int, seed_value: int, version:=1) -> String:
	return "SF%d-%d%d-%05d" % [version,site+1,level+1,seed_value]

static func decode(code: String) -> Array:
	var parts := code.strip_edges().to_upper().split("-")
	if parts.size()!=3 or parts[0] not in ["SF1","SF2","SF3"] or parts[1].length()!=2 or parts[2].length()!=5 or not parts[2].is_valid_int(): return []
	var site := int(parts[1][0])-1
	var level := int(parts[1][1])-1
	var seed_value := int(parts[2])
	if site<0 or site>=5 or level<0 or level>=4 or seed_value<0 or code_for(site,level,seed_value,int(parts[0].right(1)))!=code.strip_edges().to_upper(): return []
	if parts[0]=="SF3" and addresses()[site].id not in CURRENT_ADDRESSES:return []
	return [site,level,seed_value]

static func clock_label(minutes: int) -> String:
	return "%02d:%02d" % [minutes/60,minutes%60]

static func make(code: String) -> Dictionary:
	var args := decode(code)
	if args.is_empty(): return {}
	var site: int=args[0]
	var level: int=args[1]
	var seed_value: int=args[2]
	var address: Dictionary=addresses()[site]
	var variant:=seed_value%2
	var story: Dictionary=address.stories[variant]
	var names: Array=NAMES.slice(0,COUNTS[level])
	var cast:=names.duplicate()
	for j in (seed_value/2)%names.size(): cast.push_back(cast.pop_front())
	var split:=int((cast.size()-2)/2)
	var group_one:=cast.slice(0,split)
	var group_two:=cast.slice(split,cast.size()-2)
	var face: String=cast[-2]
	var holder: String=cast[-1]
	var rooms: Array=address.rooms
	var item: String=story.item
	var start: int=[1232,1274,1326][(1+seed_value/2)%3]
	var a:=clock_label(start)
	var b:=clock_label(start+2)
	var interval:=a+"–"+b
	var fast:=4 if variant==0 else 7
	var sa:=clock_label(start+fast)
	var sb:=clock_label(start+fast+2)
	var left: String=rooms[4] if site!=4 else rooms[0]
	var right: String=rooms[1]
	var seal:="K-%03d" % (215+seed_value%600)
	var records: Dictionary={}
	records.roster=record("Signed attendance roll","Original · duty clerk","All entrances were sealed after roll call. Those inside: "+", ".join(names)+". Each person signed in front of the clerk. Exactly one person carried out the assault.","Witnessed carbon retained with the original.",0,"roll")
	records.copy=record("Working print · frames 418–422","Copy · camera C / reel 17","One person strikes the victim in the "+rooms[2]+". The fixed latch and the wall clock remain in frame for the whole interval "+interval+". The operator's copy cuts away the glazed door.","Laboratory order 41. Pencil amendment: use reel 17, not reel 71. Original edge retained in stores.",2,"reel17")
	records.cue=record("Master cue register","Original · independently checked master clock","The double white flash and long dark interval occur once, at "+a+". A single flash later in the shift was a different event. The master clock was checked that day.","Incident window "+interval+". Compare the distinctive double cue with each device before using its local clock.",0,"master")
	records.first=record(left+" continuous record","Original · device F","The double cue appears at "+a+". From "+a+" to "+b+" the uninterrupted view holds "+", ".join(group_one)+" in the "+left+". Faces and signed duty portraits agree throughout.","Clock F. No splice across the interval. This station is physically separate from the "+rooms[2]+".",4,"cameraF")
	records.second=record(right+" continuous record","Original · device S","The double cue appears at "+sa+". The following two minutes, "+sa+"–"+sb+", show "+", ".join(group_two)+" in the "+right+" throughout. All faces are in view.","Clock S runs independently. A later single pulse resembles the first flash. Check both edges of the double cue.",1,"cameraS")
	records.trace=record("Lift from the "+item,"Collected · portable object","Lift T-17 from the handle of the "+item+" in the "+rooms[2]+". The ridge card carries the complete training profile loop / island / fork.","The object can be carried between rooms. The lift records contact only.",2,"lift")
	records.cards=record("Portraits and reference cards","Original · staff records","Signed comparison card: "+holder+" — loop / island / fork. All other complete sets differ. Portrait A: "+face+", round spectacles and a left-side part. Portrait B: "+holder+", close-cut hair and a small moustache.","Each portrait was signed at roll call. A sample match gives neither the time of contact nor the purpose.",3,"identity")
	if variant==0:
		records.original=record("Uncropped reel · frames 418–422","Original · camera C / reel 17","The latch and frame numbers coincide with the copy. Follow the sleeve to the glazing: the reflected face belongs to the single person making the striking movement. The face has round spectacles and a left-side part.","The edge and crop come from one exposure. Use the signed portraits for identification.",3,"reel17")
	else:
		records.original=record("Numbered incident sequence","Original · security camera","The uninterrupted image shows the person wearing duty token "+seal+" carrying out the assault in the "+rooms[2]+". The number is legible throughout the sequence.","A token can change hands. Pair this sequence with custody over the full incident, not merely the first issue.",3,"reel17")
	records.transfer=record("Issue and return counterfoils","Original · custody desk","The clerk issued "+seal+" to "+holder+" at "+clock_label(start-18)+". Returned at "+clock_label(start-8)+". Issued again to "+face+" at "+clock_label(start-5)+". A continuous desk record follows this wearer through "+b+".","The clerk signed as issuer. The last wearer kept the token until "+clock_label(start+7)+". The two carbon leaves describe one transfer register. A release for the service door is tied to the counterfoil.",1,"custody")
	records.letter=record("Sealed correspondence","Original · signed correspondence",story.letter,"Filed separately from the duty register. The dispute recorded was "+story.motive+".",3,"letter")
	var labelled_samples: Array=[cast[0],holder]
	records.blood=record("Sealed blood sample · B-09","Collected · contemporary evidence envelope","The preserved floor sample was sealed by the scene examiner. Its label records a partial A / D profile. The third marker is unreadable.","The name on the seal is the examiner. Two staff reference cards share the surviving markers. No time of deposition is established.",2,"sample09")
	records.blood.markers=["A","D","?"]
	records.cards.blood_cards={}
	for person in names:
		records.cards.blood_cards[person]=["A","D","K" if person==holder else "L"] if person in labelled_samples else ["B","D","K"]
	records.cards.back+=" Blood reference index, A / D: "+", ".join(labelled_samples)+". Other named entries start B / D."
	var descriptions: Array=[
		["The extension ledger","The amber exchange lamp marks a call on an extension. Its light does not identify the speaker.","Two successive key issues have the same brass number. The blank counterfoil belongs to the later visit."],
		["A seat behind the screen","The choir rail cuts across the view from the marked bench. Movement above the screen is visible. The face is hidden.","The deed box could be approached from both the yard and the sacristy. The seal number on its own cannot identify the visitor."],
		["The ramp counterfoil","Two green-wheeled trolleys used the ramp. The docket and the marked bag, rather than the wheel colour, distinguish the load.","The consignor signed on the front. The actual carrier countersigned the detachable slip at the registered cage."],
		["The governor chart","The needle made a double stroke when the master governor tested. The loose shop clock recorded the same pulse later.","The first shift surrendered its seal before the bypass opened. The signed handover separates the shifts."],
		["The laboratory docket","Frame 418 includes the fixed brass latch outside the crop. Register both prints at the latch before reading the reflected face.","The recorded voice stumbles on the same word as the rehearsal reel. The splice follows the stumble in both. The later broadcast was a replay."]]
	var local:Array=descriptions[site]
	records.context=record(local[0],"Original · site inspection",local[variant+1],"Keep the observation with the location at which it was made.",4,"site")
	# Public observations travel with the originals and agree with their transcriptions.
	records.roster.roll=names.duplicate()
	records.copy.window=[start,start+2]
	records.copy.scene=rooms[2]
	records.copy.frames=[418,422]
	records.cue.signal={"pattern":"double white / long dark","master":start}
	for pair in [["first",group_one,left,0],["second",group_two,right,fast]]:
		var rec: Dictionary=records[pair[0]]
		rec.observation={"faces":pair[1],"place":pair[2],"continuous":true,"signed":true,"begin":start+int(pair[3]),"end":start+int(pair[3])+2,"pulse":start+int(pair[3]),"pattern":"double white / long dark"}
	records.trace.ridges="loop/island/fork"
	records.cards.profiles={holder:"loop/island/fork"}
	records.cards.portraits={face:"round spectacles / left part",holder:"cropped hair / moustache"}
	records.original.frames=[418,422]
	records.original.actor_feature="round spectacles / left part" if variant==0 else seal
	records.original.pictured_role="single person performing assault"
	records.transfer.holdings=[{"token":seal,"wearer":holder,"from":start-18,"until":start-8},{"token":seal,"wearer":face,"from":start-5,"until":start+7}]
	var case_file:={"code":code,"version":1,"site":site,"level":level,"variant":variant,"story":story,"rooms":rooms,"names":names,"records":records,"groups":[group_one,group_two],"offset":fast,"interval":interval,"left":left,"right":right,"holding":holder,"portrait_a":face,"token":seal}

	if not code.to_upper().begins_with("SF1-"):
		Fieldwork.develop(case_file,seed_value)
		case_file.version=int(code.substr(2,1))
	if case_file.version==3:
		if reopened_cases.is_empty():
			reopened_cases=JSON.parse_string(FileAccess.get_file_as_string("res://shelved/reopened_cases.json"))
		var dossier: Array=reopened_cases[address.id][variant]
		case_file.episode=dossier
		if site==1:records[dossier[2]].room=2
		case_file.story.opening=case_file.story.opening.replace("21:14 and 21:16",interval.replace("–"," and "))
		# Movable boxed material is shelved at alternate reachable tables on newer visits.
		if seed_value%4>=2:
			var first_room:int=records.letter.room
			records.letter.room=records.trace.room
			records.trace.room=first_room
		if site==2 and variant==1:
			records.period.back+=" The V-shaped gap repeats once per turn of the repaired green rim on the cage copy. The fitter signed the carbon before the ramp transfer."
		if site==4 and variant==1:
			records.cue.back+=" Booth log: rehearsal reel 17 carried the clipped announcement before the doors opened. A voice alone cannot place a living speaker in the auditorium."
	return case_file

static func record(title: String, source: String, front: String, back: String, room: int, origin: String) -> Dictionary:
	return {"title":title,"source":source,"front":front,"back":back,"room":room,"origin":origin}

static func new_attempt(code: String, packed: Array) -> Dictionary:
	return {"code":code,"run":str(Time.get_unix_time_from_system())+"-"+str(randi()),"found":[],"unread":[],"verified":{},"active":{},"notes":{},"pins":{},"theory":"","crossed":[],"history":[],"draft":["","","",""],"links":[[],[],[],[]],"packed":packed.duplicate(),"position":[],"times":{},"collected_at":{},"page":"Evidence & Suspects"}

static func includes_all(items: Array, required: Array) -> bool:
	for item in required:
		if item not in items: return false
	return true

static func needs(kind: String, variant: int) -> Array:
	match kind:
		"first","second": return [kind,"cue","copy","roster"]
		"contact": return ["trace","cards"]
		"identity": return ["copy","original","cards"] if variant==0 else ["copy","original","transfer"]
	return []

# A finding is created only from the displayed sources cited by the player.
# The list view below reads exclusively the established findings in the attempt.
static func establish(c: Dictionary, run: Dictionary, kind: String, chosen: Array, offset: int, named: String) -> String:
	if c.version>=2 and kind=="identity":
		if c.site in [0,1,2]:return Fieldwork.identify(c,run,chosen,named)
		if c.site==4 and not run.verified.has("local"):return "Register the two images at fixed points before identifying the person."
	var req:=needs(kind,c.variant)
	if req.is_empty() or not includes_all(run.found,chosen) or not includes_all(chosen,req): return "Source or context not established."
	var excluded: Array=[]
	var message: String
	if int(c.level)>=2 and kind in ["first","second","identity"]:
		var reading: Dictionary=run.get("source_readings",{})
		var ref: String="cue" if kind in ["first","second"] else ("cards" if c.variant==0 else "transfer")
		if reading.get(kind,"")!=ref:return "Independent reference not established. Identify the record that checks this reading."
	var sources: Dictionary={}
	for id in chosen: sources[id]=c.records[id]
	if kind in ["first","second"]:
		var obs: Dictionary=sources[kind].observation
		var master_cue: Dictionary=sources.cue.signal
		if sources[kind].origin==sources.cue.origin or obs.pattern!=master_cue.pattern or int(obs.pulse)-offset!=int(master_cue.master):
			run.history.append("Unverified clock hypothesis · "+str(sources[kind].title)+" · "+str(offset)+" minutes.")
			return "Time not established. Check the unique signal on both clocks."
		var win: Array=sources.copy.window
		if not obs.signed or not obs.continuous or obs.place==sources.copy.scene or int(obs.begin)-offset>int(win[0]) or int(obs.end)-offset<int(win[1]):
			return "An independent continuous alibi has not been established."
		for person in obs.faces:
			if person in sources.roster.roll:excluded.append(person)
		message=", ".join(excluded)+" remained in the "+str(obs.place)+" throughout "+clock_label(win[0])+"–"+clock_label(win[1])+"."
	elif kind=="contact":
		if sources.cards.profiles.get(named,"")!=sources.trace.ridges:return "The selected reference profile does not match the lift."
		message=named+" handled the "+str(c.story.item)+". Time of contact unknown."
	else:
		if sources.original.origin!=sources.copy.origin or sources.original.frames!=sources.copy.frames or sources.original.pictured_role!="single person performing assault":
			return "The role and frame sequence have not been established."
		var matches: Array=[]
		var feature: String=sources.original.actor_feature
		if c.variant==0:
			for person in sources.cards.portraits:
				if sources.cards.portraits[person]==feature:matches.append(person)
		else:
			var win: Array=sources.copy.window
			for period in sources.transfer.holdings:
				if period.token==feature and period.from<=win[0] and period.until>=win[1]:matches.append(period.wearer)
		if matches.size()!=1 or matches[0]!=named:return "The cited records do not establish that identification."
		message=named+" is the person shown carrying out the assault during "+str(c.interval)+"."
		for person in known(c,run):
			if person!=named:excluded.append(person)
	run.verified[kind]={"text":message,"excluded":excluded,"sources":req,"kind":kind}
	run.active[kind]=true
	return ""

static func reasons(run: Dictionary, person: String) -> Array:
	var out: Array=[]
	for kind in run.verified:
		var finding: Dictionary=run.verified[kind]
		if run.active.get(kind,false) and (person in finding.excluded or (finding.has("person") and kind=="identity" and finding.person!=person)): out.append(finding)
	return out

static func known(c: Dictionary, run: Dictionary) -> Array:
	var names: Array=c.records.roster.roll.duplicate() if "roster" in run.found else []
	names.sort()
	return names

static func verdict(c: Dictionary, run: Dictionary) -> Dictionary:
	var answers=[c.portrait_a,c.rooms[2],c.interval,c.story.motive]
	var required=[needs("identity",c.variant),["copy"],["copy","cue"],["letter"]]
	var observation_slot:=-1
	if c.version>=2:
		if c.site in [0,1,2]:
			var fallback:Array=[["context","period","transfer","copy"],["original","cards"],["context","period","transfer","original"]][c.site]
			required[0]=run.verified.get("identity",{}).get("sources",fallback)
		observation_slot=[0,1,0,2,0][c.site]
		if c.site==1:required[1]=["copy"]
		var local_fallback:Array=[["context","period","transfer"],["transfer","context","period"],["context","period","transfer"],["context","period"],["context","copy","original"]][c.site]
		if c.site==3:required[2]=["copy"]
		for id in run.verified.get("local",{}).get("sources",local_fallback):
			if id not in required[observation_slot]:required[observation_slot].append(id)
	var rows: Array=[]
	var score:=0
	for i in 4:
		var supplied: String=run.draft[i]
		var citations: Array=run.links[i]
		var missing: Array=required[i].filter(func(id):return id not in citations)
		var proof: bool=missing.is_empty() and includes_all(run.found,citations)
		if i==observation_slot:proof=proof and run.verified.has("local")
		if i==0: proof=proof and run.verified.has("identity")
		var state:="Unanswered" if supplied=="" else ("Incorrect" if supplied!=answers[i] else ("Supported" if proof else "Correct, insufficient support"))
		if state=="Supported": score+=1
		var assessment:String
		if supplied=="":assessment="No answer was submitted."
		elif not missing.is_empty():assessment="The submitted attachments leave a gap. Review the sources below."
		elif supplied!=answers[i]:assessment="The submitted answer conflicts with the cited public record."
		elif not proof:assessment="The answer is plausible, but its supporting comparison was not established."
		else:assessment="The cited records support this answer."
		if i==observation_slot and run.verified.has("local"):assessment+=" "+str(run.verified.local.text)
		var attached:Array=[]
		for id in citations:
			if c.records.has(id):attached.append({"title":c.records[id].title,"required":id in required[i]})
		rows.append({"assessment":assessment,"submitted":attached,"question":QUESTIONS[i],"answer":supplied,"correct":answers[i],"state":state,"citations":citations.duplicate(),"explanation":required[i].map(func(id):return {"title":c.records[id].title,"text":c.records[id].front+" "+c.records[id].back,"discovered":id in run.found,"attached":id in citations})})
	return {"run":run.run,"code":c.code,"mode":run.get("mode","cold"),"score":score,"rows":rows,"packed":run.packed.duplicate(),"history":run.history.duplicate(),"notes":run.notes.duplicate(),"citations":run.links.duplicate(),"date":Time.get_datetime_string_from_system()}
