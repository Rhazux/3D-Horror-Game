extends RefCounted

const Tracks:=preload("res://scripts/cases/ap2_tracks.gd")
const Faces:=preload("res://scripts/cases/archive_faces.gd")
const EDIT:=1
static func master(k:String)->Dictionary:
	return Tracks.DATA.get(k,preload("res://scripts/cases/ap2_field05.gd").DATA.get(k,{}))

static func new_tape(k:String,device:String,ref:String)->Dictionary:
	var track:=master(k)
	return {"kind":"dialogue","recording_id":ref+"-A","origin_id":ref,"edit_version":EDIT,"edit_sha":track.sha[0],"asset":k,"device":device,
		"clock":"Clock B" if k=="intercom" else "Time unknown","wall_ms":80000000 if k=="intercom" else -1,
		"precision_ms":1000 if k=="intercom" else -1,"duration_ms":track.ms,"start":0,"length":ceili(track.ms*.001),"events":[]}

static func at(k:String,ms:int)->Array:
	var out:=[]
	for row in master(k).cues:
		if ms>=row[0] and ms<row[1]:out.append(row)
	return out

static func role_name(role:String)->String:
	return "Sound" if role=="" else str(Faces.card(Faces.ROLES.get(role,"")).name)

static func clock(ms:int)->String:
	if ms<0:return "Time unknown"
	var s:=posmod(ms/1000,86400)
	return "%02d:%02d:%02d"%[s/3600,(s/60)%60,s%60]

static func timecode(ms:int)->String:
	return "%02d:%02d"%[ms/60000,ms/1000%60]

static func state(f,id:String)->Dictionary:
	var rec:Dictionary=f.ev(id).recording
	var records:Dictionary=f.inquiry.get_or_add("ap2",{})
	var key:String=rec.recording_id+"/"+str(rec.edit_sha)
	return records.get_or_add(key,{"ms":0,"seen":{},"played":[],"cites":{},"marks":[],"order":[],"selected":-1,"a":-1,"b":-1})

static func cover(log:Dictionary,a:int,b:int)->void:
	if b<=a or a<0:return
	var merged:=[]
	for span in log.played:
		if span[1]<a or span[0]>b:merged.append(span)
		else:
			a=mini(a,int(span[0]))
			b=maxi(b,int(span[1]))
	merged.append([a,b])
	log.played=merged

static func available(log:Dictionary,row:Array)->bool:
	return log.seen.get(row[5],false) or log.played.any(func(s):return s[0]<=row[6] and s[1]>=row[7])

static func clip(f,id:String,row:Array)->Dictionary:
	var rec:Dictionary=f.ev(id).recording
	return {"case_id":f.c.code,"recording_id":rec.recording_id,"origin_id":rec.origin_id,"edit_version":EDIT,
		"edit_sha":rec.edit_sha,"cue_id":row[5],"media_in_ms":row[0],"media_out_ms":row[1]}

static func cite(f,id:String,index:int,on:bool)->bool:
	if not f.has(id) or not f.result.is_empty():return false
	var track:=master(f.ev(id).recording.asset)
	if index<0 or index>=track.cues.size():return false
	var row:Array=track.cues[index]
	var log:=state(f,id)
	if on:
		if not available(log,row):return false
		log.cites[row[5]]=clip(f,id,row)
	else:log.cites.erase(row[5])
	if "record" in f.dims():f.cite("record",id,not log.cites.is_empty())
	f.changed.emit()
	return true

static func quoted(f,id:String)->Array:
	var result:=[]
	if not f.has(id):return result
	var rec:Dictionary=f.ev(id).recording
	var track:=master(rec.asset)
	if track.is_empty() or rec.edit_sha!=track.sha[0] or rec.edit_version!=EDIT:return result
	var log:=state(f,id)
	for row:Array in track.cues:
		var stored:Dictionary=log.cites.get(row[5],{})
		if not available(log,row) or stored.is_empty():continue
		var expected:=clip(f,id,row)
		if expected.keys().all(func(k):return stored.has(k) and stored[k]==expected[k]):result.append(row)
	return result
