extends RefCounted
## Published plans only. A route is a walking estimate through real openings,
## never an allegation about who used one. No dependence on renderer or player position.
const Lib := preload("res://scripts/cases/case_library.gd")
const WARDS := {"V":"lobby","R":"corrA","O":"exam","S":"nurse","L":"or","A":"records","T":"storage","X":"r104"}
const PITCH := 8.25
const PACE := 1.4
const HANDLING := 1.2

var centres := {}
var portals := {}
var paths := {}

func _init(c:Dictionary) -> void:
	if int(c.map)==0:
		var wards:=WARDS.duplicate()
		wards.B="corrB"
		var bounds:={}
		for room:String in wards:
			var r:Array=HospitalLevel.ROOMS[wards[room]]
			var rect:=Rect2(r[0],r[1],r[2]-r[0],r[3]-r[1])
			bounds[room]=rect.grow(.01)
			centres[room]=rect.get_center()
		for opening:Array in HospitalLevel.OPENINGS:
			if opening[4]!=0:continue
			var at:=Vector2(opening[1],opening[2])
			var adjacent:=[]
			for room:String in bounds:
				if bounds[room].has_point(at):adjacent.append(room)
			if adjacent.size()==2:
				_connect_rooms(adjacent[0],adjacent[1],at,"",opening[3]<2.5)
	else:
		var plan:=Lib.plan(c.layout)
		for room:String in c.roles:
			var grid:Array=plan.points[room]
			centres[room]=Vector2(grid[0]+.5,grid[1]+.5)*PITCH
		for edge:Array in plan.links:
			var a:String=edge[0]
			var b:String=edge[1]
			if not centres.has(a) or not centres.has(b):continue
			var delta:Vector2=(centres[b]-centres[a]).abs()
			if not is_equal_approx(delta.x+delta.y,PITCH):continue
			_connect_rooms(a,b,(centres[a]+centres[b])*.5,edge[2],true)

func _connect_rooms(a:String,b:String,at:Vector2,lock:String,leaf:bool)->void:
	for room in [a,b]:
		portals.get_or_add(room,[]).append({"next":b if room==a else a,"at":at,"key":lock,"leaf":leaf})

# The building was in use during the shift. Today's sealed doors only restrict
# the detective. Keep staff travel and field access as two independent queries.
func route(a:String,b:String,shift:=false,keys:Array=[])->Dictionary:
	if not centres.has(a) or not centres.has(b):return {}
	var cache:=[a,b,shift,keys.has("karta"),keys.has("opis")]
	if paths.has(cache):return paths[cache]
	var pending:=[{"via":[a],"at":centres[a],"metres":0.0,"doors":0,"elapsed":0.0,"locks":[]}]
	var best:={}
	while not pending.is_empty():
		var state:Dictionary=pending.pop_back()
		var here:String=state.via.back()
		if not best.is_empty() and state.elapsed>=best.elapsed:continue
		if here==b:
			state.metres+=state.at.distance_to(centres[b])
			state.elapsed=state.metres/PACE+state.doors*HANDLING
			if best.is_empty() or state.elapsed<best.elapsed:best=state
			continue
		for edge:Dictionary in portals.get(here,[]):
			if edge.next in state.via:continue
			if not shift and edge.key!="" and not keys.has(edge.key):continue
			var metres:float=state.metres+state.at.distance_to(edge.at)
			var doors:int=state.doors+int(edge.leaf)
			var locks:Array=state.locks.duplicate()
			if edge.key!="" and not locks.has(edge.key):locks.append(edge.key)
			pending.append({"via":state.via+[edge.next],"at":edge.at,"metres":metres,"doors":doors,
				"elapsed":metres/PACE+doors*HANDLING,"locks":locks})
	if not best.is_empty():
		best.seconds=ceili(best.elapsed)
		best.erase("at")
	paths[cache]=best
	return best

# Named work sheets are not the room where the player found them. Unmapped
# external duties are represented by a departure through the public entrance.
func _station(e:Dictionary,c:Dictionary)->String:
	if centres.has(e.place):return e.place
	if e.source=="alibi_svedek":
		for room:String in c.room_names:
			if e.place==c.room_names[room]+" work sheet":return room
	return ""

func _transfer(pid:String,prior:Dictionary,event:Dictionary,c:Dictionary)->Dictionary:
	var a:=_station(prior,c)
	var b:=_station(event,c)
	var travel:=route("V" if a=="" else a,"V" if b=="" else b,true)
	if travel.is_empty():return {}
	var duration:int=travel.seconds
	if a=="":duration+=60
	if b=="":duration+=60
	if pid=="nora" and a=="V" and b=="X":duration=maxi(duration,int(c.night.transfer))
	return {"via":travel.via,"seconds":duration,"doors":travel.doors,"external":a=="" or b=="",
		"begin":int(event.begin)-duration,"end":int(event.begin),"pid":pid,"permits":travel.locks}

func schedule(c:Dictionary)->Dictionary:
	var previous:={}
	var legs:=[]
	var errors:=[]
	var intervals:=[]
	for event:Dictionary in c.night.events:
		var pid:String=event.pid
		if not previous.has(pid):
			var arrival:=route("V",_station(event,c),true)
			var start:=int(event.begin)-int(arrival.get("seconds",0))-60
			previous[pid]={"place":"V","end":start,"source":""}
			intervals.append([pid,start-15,start,"V","Sign in"])
		var prior:Dictionary=previous[pid]
		var leg:=_transfer(pid,prior,event,c)
		if leg.is_empty() or leg.begin<prior.end:
			errors.append("Travel conflict for "+pid+" before "+event.activity)
		else:
			if prior.end<leg.begin:
				intervals.append([pid,prior.end,leg.begin,prior.place,"Between duties"])
			if leg.seconds>0:legs.append(leg)
		intervals.append([pid,event.begin,event.end,event.place,event.activity])
		previous[pid]=event
	for pid:String in previous:
		if pid=="victim":continue
		var final:Dictionary=previous[pid]
		var at:=_station(final,c)
		var walk:=route(at if at!="" else "V","V",true)
		if walk.is_empty():
			errors.append("No exit for "+pid)
			continue
		var depart:=int(final.end)+int(walk.seconds)+(60 if at=="" else 0)
		var leg:=_transfer(pid,final,{"place":"V","source":"","begin":depart},c)
		if not leg.is_empty() and leg.seconds>0:legs.append(leg)
		intervals.append([pid,depart,depart+15,"V","Sign out"])
	return {"legs":legs,"intervals":intervals,"errors":errors}
