extends RefCounted

const Brief := preload("res://scripts/cases/case_brief.gd")
const Terms := Brief.Terms
const Data := Brief.Data
const MARKS := ["smyčka", "vír", "oblouk", "jizva u středu", "bez jizvy", "přerušená linie"]

static func marks_text(marks: Array) -> PackedStringArray:
	var words := PackedStringArray()
	for raw in marks:
		var s := str(raw)
		var i := MARKS.find(s)
		if i >= 0:
			words.append(Brief.message("lab.mark.%d" % i))
		elif s.ends_with(" linií") and s.get_slice(" ", 0).is_valid_int():
			words.append(Brief.message("lab.ridges", {"count": s.get_slice(" ", 0)}))
		else:
			words.append(s)
	return words

static func person_name(c: Dictionary, id: String) -> String:
	for p: Dictionary in c.persons:
		if p.id == id:
			return p.name
	return ""

static func named_in_text(c: Dictionary, source: String) -> Array:
	var entries := []
	for p: Dictionary in c.persons:
		var offset := source.find(p.name)
		if offset >= 0:
			entries.append([offset, p.name])
	entries.sort()
	return entries.map(func(pair: Array) -> String: return pair[1])

static func statement(c: Dictionary, p: Dictionary, original: String) -> String:
	if Terms.Legacy.supported(c):
		return Terms.Legacy.statement(p, original)
	if c.get("gen") != "N" or int(c.get("gen_version", 0)) not in [1, 2]:
		return original
	if original.begins_with("Pouzdro jsem držel"):
		return Brief.message("legacy.claim.held")
	if original.begins_with("K té místnosti jsem klíč nikdy"):
		return Brief.message("legacy.claim.key")
	if original.begins_with("K místnosti „") or original.begins_with("Klíč od „"):
		for role: String in c.room_names:
			if original.contains("„%s“" % c.room_names[role]):
				return Brief.message("claim.denied" if original.begins_with("K místnosti") else "claim.returned", {"room": Terms.room(c, role).to_lower()})
	var phrases := {"V té době jsem":"claim.desk","Hlídal":"claim.watch","Svítilnu ani":"claim.tools","Měl":"claim.number","Neporanil":"claim.unhurt","Mám obvaz":"claim.dressing","Nic zvláštního":"claim.ordinary"}
	for phrase: String in phrases:
		if original.begins_with(phrase):
			return Brief.message(phrases[phrase])
	if original.begins_with("V místnosti „"):
		for role: String in c.room_names:
			if original.contains("„%s“" % c.room_names[role]):
				return Brief.message("claim.daily", {"room": Terms.room(c, role).to_lower()})
	if original.contains("kde to stojí v záznamu"):
		for original_record: Dictionary in c.evidence:
			if original.ends_with(": " + String(original_record.title).to_lower() + "."):
				return Brief.message("claim.register", {"record": String(view(c, original_record).title).to_lower()})
	for template: Array in Data.ALIBI:
		if original.ends_with(": " + String(template[2]).to_lower() + ".") and original.contains("kde to stojí v záznamu"):
			return Brief.message("claim.register", {"record": Brief.message("alibi.%s.title" % template[0]).to_lower()})
	return original

static func sync_option(c: Dictionary, id: String) -> String:
	# Current English files carry their own location and desk names.
	if c.get("lang", "") == "en":
		for entry: Dictionary in c.get("sync_options", []):
			if entry.id == id and not String(entry.text).is_empty(): return entry.text
	if id == "nelze":
		return Brief.message("sync.unknown")
	if id not in ["spravne", "obracene", "jednotlive"] or not c.has("sync_info"):
		return id
	var offset := int(c.sync_info.decoy_off if id == "jednotlive" else c.sync_info.off)
	if id == "obracene":
		offset = -offset
	return Brief.message("sync.ahead" if offset > 0 else "sync.behind", {"room": Terms.room(c, c.truth.place).to_lower(), "minutes": absi(offset) / 60, "seconds": "%02d" % (absi(offset) % 60)})

static func recording(c: Dictionary, e: Dictionary) -> Dictionary:
	var rec: Dictionary = e.recording.duplicate(true)
	if rec.get("kind","")=="dialogue":return rec
	var location_camera: bool = e.id == "zaznam_mista"
	rec.device = Brief.message("deck.room_camera", {"room": Terms.room(c, c.truth.place).to_lower()}) if location_camera else Brief.message("deck.rec_camera")
	rec.clock = Brief.message("deck.camera_clock" if location_camera else "deck.rec_clock")
	for event: Dictionary in rec.events:
		var original: String = event.text
		if event.get("common", false):
			event.text = Brief.message("deck.event.common")
		elif int(c.gen_version) == 1 and int(event.get("flicker", 0)) > 0:
			event.text = Brief.message("legacy.deck.double" if int(event.flicker) == 2 else "legacy.deck.single")
		elif event.get("flicker", 0) == 1:
			event.text = Brief.message("deck.event.single")
		elif original.begins_with("Do záběru vchází"):
			event.text = Brief.message("deck.event.approach")
		elif original.begins_with("Postava se rozmáchne"):
			event.text = Brief.message("deck.event.strike")
		elif original.begins_with("Postava odchází"):
			event.text = Brief.message("deck.event.leave")
		elif original.contains(c.victim.name):
			event.text = Brief.message("deck.seated", {"person": c.victim.name})
		else:
			for p: Dictionary in c.persons:
				if original.contains(p.name):
					event.text = Brief.message("deck.arrival" if original.begins_with("K pultu") else "deck.leaving", {"person": p.name, "role": Terms.staff(p, "role").to_lower()})
					break
		if event.has("set"):
			var states := {}
			for label: String in event["set"]:
				var raw: String = event["set"][label]
				var values := {"nikdo": "deck.nobody", "oběť na zemi": "deck.victim", "oběť na zemi, postava bez obličeje": "deck.victim_person"}
				states[Brief.message("deck.frame" if label == "V záběru" else "deck.counter")] = Brief.message(values[raw]) if values.has(raw) else raw
			event["set"] = states
	return rec

static func view(c: Dictionary, e: Dictionary) -> Dictionary:
	if c.get("lang","")=="en" and (e.has("field_location") or e.has("field_sector")):
		# Describe the support used by the realised layout without changing the
		# generator's title, facts or ID. This also covers old trolley placements.
		var moved:=e.duplicate()
		var room:=Terms.room(c,e.room)
		var detail:=String(e.get("field_sector","centre"))
		var model:=String(e.get("field_model","floor"))
		var furniture:=String({"sideboard":"cabinet","table_low":"side table","desk":"desk","nightstand":"bedside cabinet","kitchen_counter":"worktop","instrument_trolley":"instrument trolley","table_dining":"table","workbench":"workbench","gurney":"trolley","reception_counter":"reception counter","floor":"floor"}.get(model,model.replace("_"," ")))
		var actual:=furniture+" · "+detail
		moved.spot_label=Brief.message(e.field_location) if e.has("field_location") else room+" · "+actual
		var previous:=String(e.get("spot_label","")).get_slice(" · ",1)
		if previous!="":
			var replacement:=String(moved.spot_label) if e.has("field_location") else actual
			moved.front=String(e.get("front","")).replace(previous,replacement)
			moved.title=String(e.title).replace(previous,replacement)
			if e.kind=="sample":
				moved.front="Dried bloodstain on the floor of the %s (%s). A sample can be taken."%[room,detail]
		return moved
	if Terms.Legacy.supported(c):
		return Terms.Legacy.evidence(e)
	if e.is_empty() or c.get("gen") != "N" or int(c.get("gen_version", 0)) not in [1, 2]:
		return e
	var out := e.duplicate()
	var id: String = e.id
	var values := {"room": Terms.room(c, e.room).to_lower(), "victim": c.victim.name}
	if e.has("spot_model") and e.has("spot_side"):
		values.spot = Brief.message("doc.spot", {"furniture": Brief.message("doc.furniture." + String(e.get("field_model",e.spot_model))), "side": Brief.message("doc.side.%d" % e.get("field_side",e.spot_side))})
		out.spot_label = Brief.message("doc.location", {"room": Terms.room(c, e.room), "spot": values.spot})
	if e.has("field_location"):
		values.spot=Brief.message(e.field_location)
		out.spot_label=values.spot
	var facts: Array = e.get("facts", [])
	var fact: Dictionary = facts[0] if not facts.is_empty() else {}
	if int(c.gen_version) == 1 and id in ["pouzdro", "vydejka_klic", "vraceni", "alibi_otisk"]:
		values.room = Terms.room(c, c.truth.place).to_lower()
		if id in ["vydejka_klic", "vraceni"]:
			var time_pattern := RegEx.new()
			time_pattern.compile("\\b\\d{2}\\.\\d{2}\\b")
			var timestamp := time_pattern.search(e.front)
			var names := named_in_text(c, e.front)
			if not timestamp or names.size() != 1:
				return out
			values.time = timestamp.get_string().replace(".", ":")
			values.person = names[0]
		elif id == "alibi_otisk":
			values.person = person_name(c, fact.persons[0])
			values.from = Brief.clock_text(fact.from)
			values.to = Brief.clock_text(fact.to)
		out.title = Brief.message("legacy.alibi_otisk.title" if id == "alibi_otisk" else "doc.%s.title" % id)
		out.front = Brief.message("legacy.%s.front" % id, values)
		out.back = Brief.message("legacy.%s.back" % id, values)
		return out
	match id:
		"uvod", "terminal", "linka":
			out.title = Brief.message("doc.%s.title" % id)
			if id != "uvod":
				out.front = Brief.message("doc.%s.front" % id)
			return out
		"vydejka_klic", "vraceni", "predani", "kontrola_tabule", "pozorovani":
			if not fact.has("key"):
				return out
			values.room = Terms.room(c, fact.key).to_lower()
			values.time = Brief.clock_text(fact.get("from", fact.get("at", 0)))
			values.person = person_name(c, fact.get("person", ""))
			if id in ["predani", "pozorovani"]:
				var names := named_in_text(c, e.front)
				names.erase(values.person)
				if names.size() != 1:
					return out
				values.issuer = names[0]
		"zaznam_mista", "zaznam_recepce":
			values.room = Terms.room(c, c.truth.place).to_lower()
			out.recording = recording(c, e)
		"vypadky", "serizeni":
			pass
		"krev_utocnika", "krev_obeti":
			if not String(e.spot).begins_with("f") or not String(e.spot).substr(1).is_valid_int():
				return out
			values.spot = Brief.message("doc.floor." + String(e.spot).substr(1))
			values.code = e.code
			out.spot_label = Brief.message("doc.location", {"room": Terms.room(c, e.room), "spot": values.spot})
		"alibi_krev":
			for template: Array in Data.ALIBI:
				if String(e.title).begins_with(String(template[2]) + " – "):
					var stem := "alibi.%s." % template[0]
					out.title = Brief.message("doc.alibi.separate", {"record": Brief.message(stem + "title")})
					out.front = Brief.message(stem + "front", {"from": Brief.clock_text(fact.from), "to": Brief.clock_text(fact.to), "names": ", ".join(fact.persons.map(func(pid: String) -> String: return person_name(c, pid)))})
					out.back = Brief.message("doc.alibi.source", {"source": Brief.message(stem + "source")})
					break
			return out
		"hovor_obeti":
			if fact.get("t") != "window":
				return out
			var start := Brief.Generator._tparse(String(fact.window).get_slice(" až ", 0))
			values.room = Terms.room(c, c.truth.place).to_lower()
			values.start = Brief.clock_text(start - 120)
			values.end = Brief.clock_text(start + 30)
			values.window = String(fact.window).replace(" až ", "–").replace(".", ":")
		"vydejka":
			var entries := PackedStringArray()
			values.item = Brief.message("item." + String(c.truth.item))
			for issue: Dictionary in fact.list:
				var recorded_return := Brief.message("doc.issue.returned", {"time": Brief.clock_text(issue.to)}) if int(issue.to) >= 0 else Brief.message("doc.issue.out")
				entries.append(Brief.message("doc.issue.row", {"number": issue.no, "time": Brief.clock_text(issue.from), "code": issue.code, "return": recorded_return}))
			values.entries = "; ".join(entries)
		"kody", "kody2":
			var codes := PackedStringArray()
			for p: Dictionary in c.persons:
				if fact.map.get(p.code) == p.id:
					codes.append("%s %s" % [p.code, p.name])
			values.entries = ", ".join(codes)
		"ctecka":
			var listed := PackedStringArray()
			var recorded: String = e.front.get_slice(": ", 1).trim_suffix(".")
			for token: String in recorded.split(" a "):
				if c.persons.any(func(p: Dictionary) -> bool: return p.code == token):
					listed.append(token)
			if listed.size() != 2:
				return out
			values.room = Terms.room(c, c.truth.place).to_lower()
			values.window = String(c.truth.window).replace(" až ", "–").replace(".", ":")
			values.entries = ", ".join(listed)
		"rozpis":
			var names := PackedStringArray()
			for p: Dictionary in c.persons:
				names.append("%s — %s" % [p.name, Terms.section(p.group)])
			values.entries = "; ".join(names)
		"pouzdro":
			if not values.has("spot"):
				return out
		"ohledani":
			values.marks = " · ".join(c.victim_profile)
			values.time = Brief.clock_text(c.found_time)
			out.front = Brief.message("doc.ohledani.front", values)
			if c.find_place != c.truth.place:
				out.front += " " + Brief.message("doc.ohledani.moved")
			for f: Dictionary in facts:
				if f.t == "attacker_bled":
					out.front += " " + Brief.message("doc.ohledani.blood")
				elif f.t == "needs_key":
					out.front += " " + Brief.message("doc.ohledani.key", {"room": Terms.room(c, f.key).to_lower()})
		"predmet":
			if not fact.has("item"):
				return out
			values.item = Brief.message("item." + String(fact.item))
			for f: Dictionary in facts:
				if f.t == "item_no":
					values.item = Brief.message("doc.item.number", {"item": values.item, "number": f.no})
		"neuplna", "soupis":
			var raw: String = e.front if id == "neuplna" else e.back
			var start := raw.find("do ") + 3 if id == "neuplna" else raw.find("Od ") + 3
			var time := raw.substr(start, 5)
			if not time.replace(".", "").is_valid_int() or not time.contains("."):
				return out
			values.time = time.replace(".", ":")
			var names: Array = named_in_text(c, e.front)
			values.names = ", ".join(names)
			values.count = names.size()
		_:
			if fact.get("t") == "group_alibi":
				var label := Brief.message("alibi.%s.title" % String(e.origin).trim_prefix("skupina_"))
				out.title = Brief.message("doc.group.title", {"record": label})
				out.front = Brief.message("doc.group.front", {"record": label, "from": Brief.clock_text(fact.from), "to": Brief.clock_text(fact.to), "group": Terms.section(fact.group)})
				out.back = Brief.message("doc.group.back")
			elif fact.get("t") == "alibi":
				for tpl: Array in Data.ALIBI:
					if String(e.origin).begins_with("alibi_" + String(tpl[0])):
						var stem := "alibi.%s." % tpl[0]
						out.title = Brief.message(stem + "title")
						var sheet := String(e.title).trim_prefix(tpl[2]).strip_edges().trim_prefix("(").get_slice(".", 0)
						if sheet.is_valid_int():
							out.title = Brief.message("doc.alibi.sheet", {"record": out.title, "number": sheet})
						var names: Array = fact.persons.map(func(pid: String) -> String: return person_name(c, pid))
						out.front = Brief.message(stem + "front", {"from": Brief.clock_text(fact.from), "to": Brief.clock_text(fact.to), "names": ", ".join(names)})
						out.back = Brief.message("doc.alibi.back", {"source": Brief.message(stem + "source")})
						break
			elif id.begins_with("karty_") and fact.get("t") == "profiles":
				var entries := PackedStringArray()
				for pid: String in fact.map:
					entries.append("%s: %s" % [person_name(c, pid), " · ".join(marks_text(fact.map[pid]))])
				out.title = Brief.message("doc.cards.print" if fact.kind == "otisk" else "doc.cards.blood", {"number": id.right(1)})
				out.front = Brief.message("doc.cards.front", {"entries": "; ".join(entries)})
				out.back = Brief.message("doc.cards.back")
			return out
	out.title = Brief.message("doc.%s.title" % id, values)
	if id != "ohledani":
		out.front = Brief.message("doc.%s.front" % id, values)
	out.back = Brief.message("doc.%s.back" % id, values)
	if int(c.gen_version) == 1 and id in ["zaznam_mista", "vypadky"]:
		out.front = Brief.message("legacy.%s.front" % id, values)
	return out
