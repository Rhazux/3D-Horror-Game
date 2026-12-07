extends RefCounted
signal changed
var timeline_notes:Array=[]
var documents:Dictionary={}
func _init(c:Dictionary,run:Dictionary) -> void:
	for id in ["first","second"]:
		if id not in run.found:continue
		var rec:Dictionary=c.records[id].duplicate(true)
		var obs:Dictionary=rec.observation
		rec.id=id
		rec.recording={"device":rec.title,"clock":"local clock","start":(int(obs.begin)-21*60)*60-5,"length":140,
			"events":[{"t":0,"text":"Unbroken leader approaches the cue."},{"t":5,"text":"Double white projection cue, then a long dark interval.","flicker":2,"set":{"Visible throughout":", ".join(obs.faces),"Position":obs.place}},{"t":125,"text":"End of the uninterrupted observation."},{"t":132,"text":"A single flash.","flicker":1}]}
		documents[id]=rec
func display_evidence() -> Array:
	return documents.values()
func display_ev(id:String) -> Dictionary:
	return documents.get(id,{})
