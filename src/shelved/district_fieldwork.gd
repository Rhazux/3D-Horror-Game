extends RefCounted

# SF2 augments the records that a player can examine. SF1 does not call this code.
const METHODS = ["Trace a switchboard call","Check the witness sight line","Reconstruct a consignment","Synchronise the pump charts","Register the film edges"]
const QUESTIONS = ["Which line was lit, and who held its service key during the call?","Which detail of the witness account is supported at the incident date?","Which bag was tracked, and who held it at the incident?","By how many minutes was the gauge clock fast at the paired pressure pulse?","Which two fixed marks coincide across the same three frames?"]
const READINGS = [
	["The recorded key holder","The person who wrote the shift sheet"],
	["Door movement only","Door movement and a face","Neither the door nor a face"],
	["The last signed carrier","The addressee","The counter clerk"],
	["The two peaks and long trough","The later single peak"],
	["Brass latch and split sill","Reel label and scratched tin","Ticket punch and brass latch"]
]
const PROMPTS = ["Line number as stamped on the panel","Date on the period source (DD/MM/YYYY)","Consignment number, including its depot prefix","Minutes ahead (enter a number)","First and last frame, e.g. 101-105"]

static func record(title:String,source:String,front:String,back:String,room:int,origin:String) -> Dictionary:
	return {"title":title,"source":source,"front":front,"back":back,"room":room,"origin":origin}

static func develop(c:Dictionary,seed_value:int) -> void:
	c.version=2
	c.story=c.story.duplicate(true)
	var r:Dictionary=c.records
	var actor:String=c.portrait_a
	var other:String=c.holding
	var clerk:String=c.groups[0][0]
	var start:int=r.copy.window[0]
	var t:String=c.interval.left(5)
	var variant:int=c.variant
	var rooms:Array=c.rooms
	match int(c.site):
		0:
			var ext:=str(24+seed_value%7)
			r.context=record("Night exchange panel","Inspection · switchboard engraver","The line plate above "+rooms[2]+" reads EXT "+ext+". The return spring has two parallel nicks. Its light shows a call from that room.","The key safe beside the assignment book is indexed by the same extension. The duty clerk signed the counterfoils.",1,"panel")
			r.context.line=ext
			r.period=record("Carbon of the night assignment","Original · duty telephone operator","Extension "+ext+", key "+c.token+", double nick. The next line is a transfer to the duty office on another extension.","The initials in the margin belong to the clerk. The key-return times are filed at the porters’ desk.",0,"assignment")
			r.period.line=ext;r.period.key=c.token
			r.copy.front="At "+t+" the double-notched line lit. An independent ward observer saw the person wearing the numbered key "+c.token+" strike the patient in the "+rooms[2]+". The incident interval "+c.interval+"."
			r.copy.actor_token=c.token
			r.transfer.front+=" The porter accompanied the second wearer until the alarm ended and saw the numbered key still on their wrist."
			c.story.opening+=" A recovered assignment carbon links an old call to a ward key. Start at the switchboard and trace that particular extension."
		1:
			var day:="08/10/1964" if variant==0 else "17/03/1967"
			var incident:="12/10/1964" if variant==0 else "22/03/1967"
			var marker:="a brass ring" if variant==0 else "a white enamel ring"
			c.story.title="The ring above the screen" if variant==0 else "The joiner's second visit"
			c.story.victim="Viola March" if variant==0 else "Harold Wren"
			c.story.opening="On "+incident+" the parish treasurer died during the evening inventory. A sealed estate box now supplies a print taken before the death. The inquest accepted a yard witness's identification. Read their original statement and test it from the place they describe."
			r.transfer=record("Signed inquest deposition","Original · volunteer seated in the yard","From the worn kneeler in the Side Yard I saw "+marker+" rise as a door opened. I heard a struggle directly behind that door. I thought I saw "+other+"'s face at the low hatch.","I was seated throughout. The survey print was put away in the loft. There was another door beside the hatch. — Parish volunteer, "+incident,2,"witness")
			r.transfer.feature=marker;r.transfer.incident_day=incident
			r.context=record("View from the worn kneeler","Inspection · investigator at seated eye height","Sight line from the marked bench in the Side Yard. Look up towards the high fitting, then down towards face height.","A present-day obstruction must be compared with the arrangement on the date of the deposition.",4,"site")
			r.period=record("Survey print · yard door","Original · parish photographic survey","A timber screen stands between the kneeler and the low hatch. Above it the "+rooms[2]+" door carries "+marker+". The second, unmarked door opens into the nave.","Surveyed "+day+". Filed by the parish surveyor. The mount is stamped BEFORE alteration. The later repair replaced the hinge only.",3,"survey")
			r.period.image="res://shelved/art/vestry_plate.jpg"
			r.period.date=day;r.period.feature=marker;r.period.screen=true;r.period.scene=rooms[2]
			r.alternate=record("Joiner's measured elevation","Original · independent joiner's account","Measured before the incident: screen in the marked bench sightline, obscuring the lower hatch. Above it: "+marker+" identifying the "+rooms[2]+" door.","Measured "+day+". No change to the screen or door fittings before "+incident+". Signed by the joiner.",0,"works")
			r.alternate.merge({"date":day,"feature":marker,"screen":true,"scene":rooms[2]})
			if variant==1:
				r.period.erase("image")
				r.period.title="Surveyor’s blue-line elevation"
				r.period.front="An elevation of the two yard openings shows an empty space below the raised ring. The screen is pencilled in as a proposed addition. The "+rooms[2]+" door carries "+marker+"."
				r.period.back="Surveyed "+day+". Screen fitted 30/03/1967 after the inquest visit. Both the upper fitting and the visitor's face were in view on the incident date."
				r.period.screen=false
				r.alternate.front="The "+rooms[2]+" door had "+marker+". The bench looked directly onto the low hatch before the replacement screen was built."
				r.alternate.back="Measured "+day+". Paid installation date 30/03/1967. The joiner kept the delivery ticket for the new screen."
				r.alternate.screen=false
			r.copy.front="During the incident interval "+c.interval+" the inquest recorder captured the struggle immediately behind the door whose raised ring the seated witness described. The recording gives no face or room name."
			r.original=record("Organist's sealed statement","Original · organist at upper service landing","I saw the single person strike the treasurer below me. I remained at the high landing throughout. Their numbered inventory band read "+c.token+". I could read the number under the inspection lamp.","The band's number was visible before, during and after the blow. The keeper sealed the matching fitting register on the same evening.",1,"organist")
			r.original.actor_token=c.token
			var fitting=record("Fitting register · numbered bands","Original · parish keeper","The keeper fitted band "+c.token+" to "+actor+" before inventory. The signed record shows the same unbroken seal after the alarm. "+other+" wore the adjacent number.","The separately signed fitting and removal entries bracket the whole incident. Reference portraits and sample cards are filed on the reverse.",3,"fittings")
			r.cards.front+=" "+fitting.front;r.cards.back+=" "+fitting.back;r.cards.band={c.token:actor}
		2:
			var bag:="NQ-"+str(418+seed_value%31)
			var decoy:="NQ-"+str(419+seed_value%31)
			c.story.title="The blue return label" if variant==0 else "The short-paid consignment"
			c.story.opening="The inquiry named the addressee of a sealed bag after the dispatch examiner died. A returned bag now carries a second half of a receipt. Follow its number from the public window through the cage to the quayside ramp."
			r.context=record("Blue return label","Original · public receipt window","Consignment "+bag+". To: "+other+". Entered by "+clerk+". Retained stub sent to the registered cage. The parcel alongside was "+decoy+".","Counter stamp NQ. The addressee could collect later. This slip records the intended destination.",0,"counter")
			r.context.bag=bag
			r.period=record("Cage movement book","Original · keeper of the registered cage","Bag "+bag+" was received at the Public Counter, sealed at the Registered Cage and released to ramp batch R4. Bag "+decoy+" went to batch R7.","The R4 ramp slip was placed under the weighing tray. The clerk entered the number; the receiving carrier signed the second column.",2,"cage")
			r.period.bag=bag;r.period.batch="R4"
			r.transfer=record("Ramp release · R4","Original · quayside weighing tray","Batch R4 / "+bag+". First signed for by "+other+", then returned. Signed out next by "+actor+" before "+t+". The ramp observer kept the carrier and seal in view through the alarm. "+decoy+" remained on the trolley.","The clerk "+clerk+" filled out this sheet. Cross-check against the two intact seals in the cage entry; a service release is tied to this slip.",4,"ramp")
			if variant==1:
				r.transfer.front="Batch R4 / "+bag+". Provisional carrier "+other+" was entered on the office copy. The bag stayed on the scale. Signed out next by "+actor+" before "+t+". The ramp observer kept this carrier and seal in view through the alarm."
				r.transfer.back="VOID on the provisional entry: no handover took place. Only the detached signed release transfers custody. The discrepancy prompted the reopening. Service release attached."
				r.period.back+=" The office carbon shows a provisional allocation; compare its status with the detached ramp leaf."
			r.transfer.bag=bag;r.transfer.batch="R4";r.transfer.periods=[{"name":other,"from":start-10,"until":start-5},{"name":actor,"from":start-3,"until":start+4}]
			if variant==1:r.transfer.periods.pop_front()
			r.alternate=record("Harbour tally · duplicate weigh-in","Original · harbour scale attendant","Independent weigh-in of "+bag+" for batch R4. The named carrier "+actor+" remained under observation with the sealed bag from just before the alarm until the constable arrived.","The attendant's continuous tally brackets "+c.interval+". This is the harbour original, written independently of the ramp clerk.",1,"harbour")
			r.alternate.merge({"bag":bag,"batch":"R4","periods":[{"name":actor,"from":start-3,"until":start+4}]})
			r.original=record("Examiner's incident strip","Original · cage inspection camera","The sealed bag numbered "+bag+" remains on one carrier's shoulder. At the cage threshold that carrier alone strikes the examiner. The sequence is continuous over "+c.interval+". Faces are outside the frame.","The matching upper seal is legible from the first movement until the last. The sealed bag and the earlier print on its handle establish different facts.",3,"incident")
			r.original.actor_bag=bag
		3:
			r.context=record("Governor barrel · master chart","Original · control-room chart keeper","A twin pressure peak followed by a long trough is stamped "+t+" on the tested master barrel. A single isolated peak follows later.","A dated route survey covers the service stairs between the gauge bay and the control room. Find the instrument chart at the gauge itself.",2,"master_chart")
			r.context.pattern="twin peak / trough";r.context.minute=start
			r.period=record("Gauge bay strip","Original · local float recorder","Two peaks and a long trough at "+str(r.second.front.split("at ")[1]).left(5)+". A separate single peak repeats later. Dial marked LOCAL. The strip marks the inspection alarm exactly at the paired pulse.","Route survey for the incident shift: the interlocked door on the shortest stair route took at least 75 seconds to release, with a 10-second recorder tolerance. The gate was removed after closure. At 30 seconds before the alarm the bay observer saw the gauge attendant still behind that gate.",4,"gauge")
			r.period.minute=start+c.offset;r.period.pattern="twin peak / trough";r.period.route_min=75;r.period.tolerance=10;r.period.elapsed=30
			r.period.attendant=clerk;r.period.front+=" Gauge attendant on duty: "+clerk+"."
			r.copy.front="One person strikes the victim in the "+rooms[2]+". The local gauge marks the beginning of the incident. The bell-strip marks the end two minutes later. The recorder minute hand jammed before the first frame."
			r.cue.back="The clock station signed off at the master time. The envelope carries a two-minute indexing bracket "+c.interval+". Check the instrument charts to establish that this bracket belongs to the assault."
		4:
			r.context=record("Projectionist's register gauge","Inspection · projection booth","The gate fold shows a brass latch above a split sill. Three consecutive sample frames are numbered 418, 420 and 422.","The same latch and sill register the copy with the full-width original. A scratch on the removable tin cannot register an exposure.",2,"film_gate")
			r.context.points=["brass latch","split sill"];r.context.range=[418,422]
			r.copy.front+=" The brass latch and split sill are visible on the working print."
			r.original.front+=" At the corresponding positions the brass latch and split sill remain steady through frames 418–422."
			r.original.points=["brass latch","split sill"];r.copy.points=["brass latch","split sill"]
	# Every receipt can be read in situ before the player chooses its role.
	c.story.item=r.trace.title.trim_prefix("Lift from the ")

static func method(c:Dictionary) -> String:
	return METHODS[int(c.site)]

static func verify(c:Dictionary,run:Dictionary,selected:Array,value:String,choice:String,person:String) -> String:
	var r:Dictionary=c.records
	var site:int=c.site
	var ids:Array=[]
	var explanation:String
	var excluded:Array=[]
	var v:=value.strip_edges().to_lower()
	var route:Dictionary
	var name_value:String=""
	match site:
		0:
			ids=["context","period","transfer"]
		1:
			ids=["transfer","context",("period" if "period" in selected else "alternate")]
		2:
			ids=["context","period",("transfer" if "transfer" in selected else "alternate")]
		3: ids=["context","period"]
		4: ids=["context","copy","original"]
	for id in ids:
		if id not in selected or id not in run.found:return "The selected originals leave a gap in this observation."
	if choice not in READINGS[site]:return "Choose the observation you can support."
	match site:
		0:
			var t:int=r.copy.window[0]
			for entry in r.transfer.holdings:
				if entry.token==r.period.key and entry.from<=t and entry.until>=r.copy.window[1]:
					if not name_value.is_empty() and name_value!=entry.wearer:return "Custody is ambiguous during the incident."
					name_value=entry.wearer
			if name_value.is_empty() or v!=r.context.line or r.period.line!=r.context.line or choice!=READINGS[site][0] or person!=name_value:return "The line, numbered key and custody interval do not agree."
			explanation="Line "+r.context.line+" was assigned key "+r.period.key+"; "+name_value+" retained it throughout "+c.interval+"."
		1:
			route=r[ids[2]]
			var views:Dictionary=run.get("witness_views",{})
			if not views.get("latch_visible",false) or not views.get("face_blocked",false):return "Check both sight lines from the witness's actual position."
			if not run.get("inspected_sides",{}).get(ids[2],{}).get("back",false):return "Examine the date of the period source."
			var supported:String=READINGS[site][0 if route.screen else 1]
			if v!=route.date or choice!=supported or route.feature!=r.transfer.feature:return "The dated layout and the two sight lines do not support that account."
			explanation="The screen was recorded on "+route.date+". From the kneeler the raised ring on the "+route.scene+" door was visible, but a face at the hatch was hidden. The identification in the deposition is uncorroborated."
			if not route.screen:explanation="The screen now blocks the view, but the dated elevation and installation ticket place it after the incident. The witness could see a visitor through the "+route.scene+" hatch at the time. Seeing that visitor did not establish who struck the treasurer."
		2:
			route=r[ids[2]]
			for entry in route.periods:
				if entry.from<=r.copy.window[0] and entry.until>=r.copy.window[1]:
					if not name_value.is_empty() and name_value!=entry.name:return "Two custody entries overlap. Check the original times."
					name_value=entry.name
			if name_value.is_empty() or v!=r.context.bag.to_lower() or r.context.bag!=r.period.bag or route.bag!=r.period.bag or route.batch!=r.period.batch or choice!=READINGS[site][0] or name_value!=person:return "The number, batch, receiving signature and custody interval must agree."
			explanation=name_value+" retained "+r.context.bag+" from the registered cage through the incident. The addressee and the clerk occupied different roles."
		3:
			if not v.is_valid_int() or int(v)!=int(r.period.minute)-int(r.context.minute) or r.context.pattern!=r.period.pattern or choice!=READINGS[site][0]:return "The selected pressure event and the two clocks do not coincide."
			if r.period.route_min-r.period.tolerance>r.period.elapsed:excluded.append(r.period.attendant)
			explanation="At the paired pulse the local gauge was "+v+" minutes fast. Even allowing "+str(r.period.tolerance)+" seconds, the minimum route took longer than the observed gap. "+r.period.attendant+" could not have reached the control room for the alarm."
		4:
			if v.replace("–","-")!="%d-%d"%[r.context.range[0],r.context.range[1]] or r.copy.frames!=r.original.frames or r.copy.points!=r.original.points or choice!=READINGS[site][0]:return "The frame range and fixed registration marks do not match."
			explanation="Frames 418–422 align at the brass latch and split sill. The margin belongs to the same exposure as the cropped action."
	run.verified.local={"text":explanation,"sources":ids,"excluded":excluded,"kind":"local","person":name_value}
	run.active.local=true
	return ""

static func identify(c:Dictionary,run:Dictionary,selected:Array,named:String) -> String:
	var ids:Array
	var person:String
	if c.site==1:
		ids=["original","cards"]
		for id in ids:
			if id not in selected or id not in run.found:return "The observed band still needs its independently signed fitting record."
		person=c.records.cards.band.get(c.records.original.actor_token,"")
	else:
		var local:Dictionary=run.verified.get("local",{})
		if local.is_empty():return "Establish who held the numbered item during the relevant interval."
		ids=local.sources.duplicate()
		ids.append("copy" if c.site==0 else "original")
		for id in ids:
			if id not in selected or id not in run.found:return "Establish custody and the observed role with the selected originals."
		if c.site==0 and c.records.copy.actor_token!=c.records.period.key:return "The observed key does not match the assignment."
		if c.site==2 and c.records.original.actor_bag!=c.records.context.bag:return "The incident strip shows a different consignment."
		person=local.person
	if named!=person or person.is_empty():return "The selected records do not establish that identification."
	var excluded:Array=c.records.roster.roll.filter(func(n):return n!=person) if "roster" in run.found else []
	run.verified.identity={"kind":"identity","person":person,"sources":ids,"excluded":excluded,"text":person+" is independently linked to the single person carrying out the assault during "+c.interval+"."}
	run.active.identity=true
	return ""
