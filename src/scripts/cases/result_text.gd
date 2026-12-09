extends RefCounted

const Evidence := preload("res://scripts/cases/evidence_text.gd")
const Brief := Evidence.Brief
const STATES := {"Správně doloženo": "ok", "Správně, chybí opora": "weak", "Chybný závěr": "wrong", "Bez odpovědi": "empty"}

static func answer(c: Dictionary, key: String, id: String) -> String:
	if id == "":
		return "—"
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
	if c.get("gen") != "N" or int(c.get("gen_version", 0)) not in [1, 2, 3] or not c.has("truth"):
		return result
	var out := result.duplicate(true)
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
		d.name = Brief.message("report." + k)
		d.answer_text = answer(c, k, d.answer)
		d.truth_text = answer(c, k, c.truth.get("person" if k == "who" else k, ""))
		d.why = Brief.message("result.explain." + String(STATES[d.state]))
		if String(d.get("counter_t", "")).begins_with("sig:"):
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
		for record: Dictionary in d.get("decisive", []):
			var ev: Dictionary = evidence.get(record.get("id", ""), {})
			if not ev.is_empty():
				record.title = ev.title
				record.where = ev.get("spot_label", Brief.Terms.room(c, ev.room))
				record.excerpt = ev.front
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
