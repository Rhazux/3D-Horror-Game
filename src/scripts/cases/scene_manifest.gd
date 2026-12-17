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
	var watch:Dictionary=c.get("night",{}).get("watch",{}) if edition>=5 else {}
	var extra := {}
	var serial := 10 + sequence(c,"property")%89
	for k: String in ["sample","print","B","C"]:
		if present.has(k):continue
		# Loose reference materials follow the work on this shift. Mandatory
		# physical exhibits and dated records above are never removed.
		if not watch.is_empty():
			if k=="B" and int(watch.move) not in [0,2]:continue
			if k=="print" and int(watch.move) not in [2,3]:continue
			if k=="sample" and int(watch.move) not in [0,3]:continue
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
	if edition>=4 and int(c.get("gen_version",0))==9:
		# A transfer may be entirely innocent. It can be collected, cited and read,
		# but has no solution ID, suspect match, clock or accusation weight.
		var variant:=int(watch.get("fabric",sequence(c,"textile")%6))
		var titles:=["Hairs in a torn lining","Button still on a cuff","Strands in a torn hem","Loose thread on a brass button","Hairs caught in gauze","Torn coat facing"]
		var observations:=[
			"Several long dark hairs caught in the turned edge of a pale lining. The loose ends lift away with the tape.",
			"A dark four-hole button remains sewn to a torn blue cuff. A few pale threads lie across the outside of the seam.",
			"Two colours of yarn run through this folded red hem. Most of the light strands pull clear of the torn edge.",
			"The fastening thread is still wound through a brass-coloured button. A fine strand lies across the frayed cloth.",
			"Dark hairs lie across the loose weave of a dressing. None is fixed into a stitch.",
			"A strip of coat facing with an intact button. Threads on the turned edge differ from the striped weave."]
		var notes:=[
			"The hairs came away from the lining. Appearance alone cannot identify a person or date the contact.",
			"The button is still attached. A missing button on another coat would not explain this find.",
			"The light threads have the same twist as the inner stitching. Some debris may come from the hem itself.",
			"The thread in the buttonholes is continuous. Distinguish it from the loose strand on top.",
			"Loose hairs can be transferred with a dressing. No root or identification result is recorded.",
			"Facing and outer cloth have different weaves. Do not treat every loose strand as a second garment."]
		titles.append_array(["Broken zip tape","Torn key loop","Strapped webbing","Braided lace in a keeper","Torn eyelet band","Pinned ribbon"])
		observations.append_array([
			"Brass teeth are missing from the dark zip tape. A few pale threads bridge the first gap.",
			"A metal ring remains through a folded, rust-coloured loop. The cut ends are uneven.",
			"Light fibres cross the dark green webbing near its metal slider. Twin stripes run the length of the band.",
			"A light and dark braided lace crosses a strip of red cloth. One end retains its narrow metal tip.",
			"Three brass eyelets remain in a strip of canvas. A short dark tie runs through the middle one.",
			"A small closed pin lies across a wine-red ribbon. Fine dark strands cross the weave."])
		notes.append_array([
			"More than one gap. Long wear could also loosen separate teeth. A failed zip does not date a struggle.",
			"The ring is unbroken. A torn keeper could release the entire ring without anyone opening it.",
			"The pale stripes are woven in. Separate loose ends from the fibres that belong to the band.",
			"The tip stayed on one end. The other end has split into strands. This does not identify a shoe or its owner.",
			"The tie ends at the eyelet. An empty eyelet does not show which load passed through the room.",
			"The pin is closed. Strands outside the fastening could have transferred earlier. The pin alone cannot date them."])
		var key:="unit16_C" if extra.has("unit16_C") else "unit19_transfer"
		extra[key]={"id":key,"kind":"trait","control_tool":"C","method":"sample","room":place,
			"facts":[],"supplement":true,"origin":"Scene inspection","source_edition":4,"carrier":"in_situ",
			"trace_model":variant,"title":titles[variant],"front":observations[variant],"back":notes[variant],
			"spot_label":str(c.room_names[place])}
		if not watch.is_empty():extra[key].watch_packet=true
		if not at.has(key):at.append(key)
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
