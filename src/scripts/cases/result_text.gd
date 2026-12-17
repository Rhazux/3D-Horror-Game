extends RefCounted

const Evidence := preload("res://scripts/cases/evidence_text.gd")
const Brief := Evidence.Brief
const STATES := {"Správně doloženo": "ok", "Správně, chybí opora": "weak", "Chybný závěr": "wrong", "Bez odpovědi": "empty"}

static func answer(c: Dictionary, key: String, id: String) -> String:
	if id == "":
		return "—"
	if key=="record":
		for opt in c.record_options:
			if opt.id==id:return opt.text
	match key:
		"who":
			if id == Brief.Generator.UNKNOWN:
				return Brief.message("result.other")
			return Evidence.person_name(c, id)
		"place": return Brief.Terms.room(c, id)
		"item":
			if c.get("lang", "") == "en":
				for it: Dictionary in c.get("items_list", []):
					if it.id == id:
						return String(it.text).left(1).to_upper() + String(it.text).substr(1)
			return Brief.message("item." + id)
		"window": return id.replace(" až ", "–").replace(".", ":")
		"sync": return Evidence.sync_option(c, id)
	return id

## Only project the original result. Found/cited flags always come from the historical attempt.
static func view(result: Dictionary, c: Dictionary) -> Dictionary:
	if c.get("gen") != "N" or int(c.get("gen_version", 0)) not in [1, 2, 3, 4, 5, 6, 7, 8, 9] or not c.has("truth"):
		return result
	var out := result.duplicate(true)
	# Old N attempts counted the automatically filed brief. Do not rewrite the archive.
	if not result.get("evidence_counts", false) and c.evidence.any(func(e):return e.id == "uvod" and e.kind == "intro"):
		out.found = maxi(0, int(result.get("found",0)) - 1)
		out.total = maxi(0, int(result.get("total",0)) - 1)
		out.evidence_counts = true
	var evidence := {}
	var by_title := {}
	for e: Dictionary in c.evidence:
		evidence[e.id] = Evidence.view(c, e)
		by_title[e.title] = e.id
	var support := []
	for title: String in result.get("support", []):
		support.append(evidence[by_title[title]].title if by_title.has(title) else title)
	out.support = support
	for d: Dictionary in out.dims:
		var k: String = d.key
		if d.has("source_ids"):
			d.sources=[]
			for id:String in d.source_ids:
				if evidence.has(id): d.sources.append(evidence[id].title)
		if k=="record":continue
		d.name = Brief.message("report." + k)
		d.answer_text = answer(c, k, d.answer)
		d.truth_text = answer(c, k, c.truth.get("person" if k == "who" else k, ""))
		d.why = Brief.message("result.explain." + String(STATES[d.state]))
		if d.get("blanket",false):d.why="You attached the entire file to every answer. Select the records that support each conclusion."
		if k=="item" and c.has("property_result"):d.why+=" "+c.property_result
		elif k=="item" and evidence.has("returns") and evidence.has("predmet"):
			for fact: Dictionary in evidence.predmet.get("facts",[]):
				if fact.get("t")=="recovered_tag":
					d.why += " The property slip preserves %s. In %s, that number is listed against %s. The slip alone cannot identify the object."%[fact.tag,evidence.returns.title,d.truth_text]
		elif String(d.get("counter_t", "")).begins_with("sig:"):
			var code := String(d.counter_t).substr(4)
			d.why += " " + Brief.message("result.sig", {"trait": String(preload("res://scripts/cases/nc_data_v3.gd").TRAITS.get(code, {}).get("name", code)), "person": d.answer_text})
		elif d.get("counter_record", "") in evidence:
			var counter: Dictionary = evidence[d.counter_record]
			d.why += " " + Brief.message("result.contradiction", {"record": counter.title, "finding": counter.front})
		if d.has("possible_ids"):
			var options := PackedStringArray()
			for id: String in d.possible_ids:
				options.append(answer(c, k, id))
			d.proves = Brief.message("result.conflicting" if options.is_empty() else ("result.one" if options.size() == 1 else "result.possible"), {"options": ", ".join(options)})
		elif d.has("proves"):
			# Recover only options actually named in the stored statement.
			var old: String = d.proves
			var prefix := "Tvé přílohy samy dokazují: " if old.begins_with("Tvé přílohy samy dokazují: ") else "Tvé přílohy připouštějí: "
			if old.begins_with(prefix):
				var recorded_options := PackedStringArray()
				for raw: String in old.trim_prefix(prefix).trim_suffix(".").split(", "):
					var option := Brief.Terms.Legacy.text(raw)
					if k == "place":
						for room: String in c.get("room_names", {}):
							if c.room_names[room] == raw: option = Brief.Terms.room(c,room)
					if k == "item":
						for item: Dictionary in c.get("items_list", []):
							if item.text == raw: option = answer(c,k,item.id)
					recorded_options.append(option)
				d.proves = Brief.message("result.one" if prefix.begins_with("Tvé přílohy samy") else "result.possible", {"options": ", ".join(recorded_options)})
			else:
				d.proves = Brief.Terms.Legacy.text(old)
		# A subset can point to the wrong key holder. Never present it as proof.
		if STATES[d.state] == "wrong" and d.get("possible_ids", []).size() == 1:
			var only := answer(c,k,d.possible_ids[0])
			if only != d.truth_text:
				d.proves = "Seen in isolation, your attachments point to %s. Other records rule that out." % only
			else:
				d.proves = "Your attachments point to %s, which differs from your answer." % only
		if k == "who" and STATES[d.state] == "wrong" and evidence.has("vydejka_klic") and evidence.has("vraceni") and evidence.has("predani"):
			if evidence.vydejka_klic.title in support and evidence.vydejka_klic.get("facts",[]).any(func(fact):return fact.get("person","")==d.answer):
				d.why += " A signature records the issue. The return was filed separately. " + str(evidence.vraceni.front) + " " + str(evidence.predani.front)
		for record: Dictionary in d.get("decisive", []):
			var ev: Dictionary = evidence.get(record.get("id", ""), {})
			if not ev.is_empty():
				record.title = ev.title
				record.where = ev.get("spot_label", Brief.Terms.room(c, ev.room))
				record.excerpt = ev.front
		if k == "sync" and c.has("sync_info"):
			var si: Dictionary = c.sync_info
			d.why += " The same event appears at %s on the room camera and %s on the desk clock. %s." % [si.cam_common, si.rec_common, d.truth_text.trim_suffix(".")]
		if STATES[d.state] == "weak":
			var missing := PackedStringArray()
			var omitted := PackedStringArray()
			for record: Dictionary in d.get("decisive", []):
				if record.status == "missed": missing.append(record.title)
				elif record.status == "found": omitted.append(record.title)
			if not missing.is_empty(): d.why += " You did not find " + ", ".join(missing) + "."
			if not omitted.is_empty(): d.why += " You found these records but left them out of the report — " + ", ".join(omitted) + "."
			if missing.is_empty() and omitted.is_empty() and k == "who": d.why += " Check for two independent sources. A copy of the same record adds no independent support."
	var truth: Dictionary = c.truth
	if c.get("lang", "") == "en":
		out.story = c.story
		out.consequence = c.consequence
		out.report = c.report
		out.links = c.get("links", [])
		out.decisive_text = c.get("decisive", "")
		return out
	var params := {"person": Evidence.person_name(c, truth.person), "time": Brief.clock_text(c.attack), "victim": c.victim.name, "room": Brief.Terms.room(c, truth.place).to_lower(), "item": answer(c, "item", truth.item)}
	out.story = Brief.message("result.story_line", params)
	if c.find_place != truth.place:
		out.story += " " + Brief.message("result.moved", {"room": Brief.Terms.room(c, c.find_place).to_lower()})
	out.consequence = Brief.message("result.letter", params)
	out.report = Brief.view(c).report
	var links := []
	var ids: Array = c.get("decisive_ids", []).duplicate()
	if c.variant == "otisk":
		ids = ["vydejka_klic", "vraceni"] + ids
	elif c.variant == "cislo":
		ids = ["vydejka", "kody"]
	elif c.variant == "synchronizace" and c.has("sync_info"):
		var si: Dictionary = c.sync_info
		links.append(Brief.message("result.clock_pair", {"cam": String(si.cam_common).replace(".", ":"), "desk": String(si.rec_common).replace(".", ":"), "offset": Evidence.sync_option(c, "spravne")}))
		links.append(Brief.message("result.time_pair", {"cam": String(si.cam_attack).replace(".", ":"), "desk": String(si.rec_attack).replace(".", ":"), "person": Evidence.person_name(c, si.real_person)}))
	var seen := {}
	for id: String in ids:
		if evidence.has(id) and not seen.has(id):
			seen[id] = true
			links.append("%s — %s" % [evidence[id].title, evidence[id].front])
	out.links = links
	if c.variant in ["otisk", "krev", "synchronizace"]:
		out.decisive_text = Brief.message("result.reason." + String(c.variant))
	elif String(c.decisive).begins_with("Předmět byl evidován"):
		out.decisive_text = Brief.message("result.reason.vydej")
	if int(c.gen_version) == 1 and c.variant in ["synchronizace", "otisk"]:
		out.decisive_text = Brief.message("legacy.reason.sync" if c.variant == "synchronizace" else "legacy.reason.otisk")
	return out
