extends RefCounted
## Pure display data. Never consult the solution, a lab owner or a suspect's identity.
const TOPICS = [
	["Ward tag", "linen trolley", "cotton laundry ties", "blue ward blanket"],
	["Admission token", "projection bench", "film-can cord", "blue seat backing"],
	["Counter token", "parcel bench", "mailbag cord", "blue canvas sack"],
	["Cloakroom tag", "vestry table", "hymnal binding", "blue kneeler cover"]
]

static func sequence(c: Dictionary, channel: String) -> int:
	return (str(c.get("code","legacy")) + "/field-16/" + channel).sha256_text().left(7).hex_to_int()

static func build(c: Dictionary,edition:=3) -> Dictionary:
	if c.get("type") != "nove" or int(c.get("gen_version",0)) not in [3,4,5,6,7,8,9] or not c.has("find_place"):
		return {}
	var place: String = c.find_place
	var at: Array[String] = []
	var present := {}
	for e: Dictionary in c.evidence:
		if e.room != place or e.kind in ["intro","seat","phone","terminal"]: continue
		at.append(e.id)
		present[e.get("trait",e.kind)] = true
	at.sort()
	if at.has("ohledani"):
		at.erase("ohledani")
		at.push_front("ohledani")
	var pieces: Array = TOPICS[int(c.map)]
	var extra := {}
	var serial := 10 + sequence(c,"property")%89
	for k: String in ["sample","print","B","C"]:
		if present.has(k):continue
		var id := "unit16_" + k
		var record := {"id":id,"kind":k,"room":place,"origin":"Recovery log","facts":[],"supplement":true,
			"spot_label":"Recovery sheet in the "+String(c.room_names[place]).to_lower(),"carrier":"recovery",
			"back":"Reference material from the recovery team. It cannot date the incident or identify an attacker."}
		match k:
			"sample":
				record.title = "Stained recovery swatch"
				record.front = "Dried transfer on the examiner’s recovery sheet. Compare it with the medical report. The sheet travelled with the body."
				record.marks = c.victim_profile.duplicate()
			"print":
				record.title = "%s %d" % [pieces[0],serial]
				record.front = "A metal tag from the victim’s effects. The recovery slip includes the victim’s reference print. Compare the surface with that card before drawing conclusions."
				record.marks = ["V",str(serial),"T"]
				record.back = "Reference print provided with the property register. This item could have been handled long before the discovery."
			"B","C":
				record.kind = "trait"
				record.control_tool = k
				record.method = "sample"
				record.title = "Loose cord" if k=="B" else "Loose fibres"
				record.front = "Recovered by the %s. The inventory lists %s nearby. Inspect the reverse to check for ordinary transfer." % [pieces[1],pieces[2 if k=="B" else 3]]
				record.back = ("Brown twisted cord" if k=="B" else "Short navy strands") + " also came away from the " + str(pieces[2 if k=="B" else 3]) + ". Keep this comparison separate from anything dated in the scene photographs."
		if edition>=2:
			var map_index:=int(c.map)
			var spot:=str(c.room_names[place])
			record.spot_label=spot
			record.origin="Scene inspection"
			record.carrier="in_situ"
			record.source_edition=2
			match k:
				"sample":
					record.title=["Stain beside the ward equipment","Stain on the cinema floor","Stain on the sorting floor","Stain beside the chapel fittings"][map_index]
					record.front="Dried discolouration in %s. Compare the markers in Laboratory with the examiner’s report. Whose blood is accounted for?"%spot
					record.back="A matching profile can explain a trace here. It cannot establish where the incident began. Check the original scene record for signs of movement."
					record.facts=[{"t":"scene_source","ref":"ohledani"}]
				"print":
					# Public roster only. No access to culprit, eliminations or solution.
					var people:Array=c.persons
					var holder:Dictionary=people[sequence(c,"handling")%people.size()]
					record.title="%s %d"%[pieces[0],serial]
					record.marks=holder["print"].duplicate()
					record.front="A partial handling history survives on the brass rim. Find the attendance list for staff reference prints, then compare this impression in Laboratory."
					record.back="Anyone on duty could have handled a returned tag. A discrepancy rules out the source of this print only. Check the sign-out record before relying on it."
					record.facts=[{"t":"handling","ref":"soupis"}]
				"B","C":
					var source:=str(pieces[2 if k=="B" else 3])
					record.title=["Frayed laundry tie","Frayed film-can tie","Split mailbag tie","Loose binding cord"][map_index] if k=="B" else ["Blanket threads","Seat threads","Canvas threads","Kneeler threads"][map_index]
					record.front="A loose strand in %s. The inventory lists %s. Turn this over and compare the construction with the Field Guide before using it."%[spot,source]
					record.back=("Two soft plies without wax. A waxed cord has three twisted plies." if k=="B" else "Flat, fraying cotton in the colour of the local fabric. Colour alone cannot establish the source.")+" Check for a separate, dated trace."
					record.facts=[{"t":"ordinary_transfer","ref":source}]
		extra[id] = record
		at.append(id)
	var numbers := {}
	for i in at.size():
		numbers[at[i]] = "%02d" % (i+1)
		if extra.has(at[i]): extra[at[i]].code = "Exhibit "+numbers[at[i]]
	return {"edition":edition,"role":place,"marks":numbers,"extra":extra,"layout":sequence(c,"floor"),"web":sequence(c,"tape")%3}

static func start(c: Dictionary) -> String:
	if int(c.get("gen_version",0)) in [6,7,8,9]:return c.first_task
	var area:=String(c.room_names[c.find_place])
	var approach:="" if c.pavilion=="prijem" or c.find_place=="V" else "Go beyond the public hall. "
	return approach+"Look for yellow tape at %s. Read the examiner’s report, then the attendance list."%area

static func photo_path(name: String) -> String:
	if name != name.get_file() or not name.ends_with(".jpg") or not name.is_valid_filename(): return ""
	return DataDir.p("field_photos").path_join(name)
