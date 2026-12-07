extends RefCounted
## English views of issued S records. Match an entire authored sentence before
## translating its fields. Never pass a player's notes or pin reasons here.

static var _exact: Dictionary = {}
static var _patterns: Array = []
static var _clock := RegEx.new()

static func _load_catalogue() -> void:
	if not _exact.is_empty():
		return
	var rules: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://locale/legacy_patterns.json"))
	_exact = rules.exact
	_clock.compile("^(\\d{1,2})\\.(\\d{2})(?: až (\\d{1,2})\\.(\\d{2}))?$")
	for entry: Dictionary in rules.templates:
		var regex := RegEx.new()
		if regex.compile(entry.pattern) == OK:
			_patterns.append([entry.prefix, regex, entry.fields, entry.key])

static func text(original: String) -> String:
	if original.is_empty():
		return original
	_load_catalogue()
	if _exact.has(original):
		return TranslationServer.translate(_exact[original])
	var clock := _clock.search(original)
	if clock:
		var value := clock.get_string(1) + ":" + clock.get_string(2)
		if clock.get_string(3) != "":
			value += "–" + clock.get_string(3) + ":" + clock.get_string(4)
		return value
	for entry: Array in _patterns:
		if not original.begins_with(entry[0]):
			continue
		var hit: RegExMatch = entry[1].search(original)
		if not hit:
			continue
		var values := {}
		for i in entry[2].size():
			var field: String = entry[2][i]
			var raw := hit.get_string(i + 1)
			match field:
				"list":
					var entries := PackedStringArray()
					for line: String in raw.split("; "):
						var split := line.find(" – ")
						entries.append(line if split < 0 else line.left(split) + " – " + text(line.substr(split + 3)))
					values[field] = "; ".join(entries)
				"markers":
					var markers := PackedStringArray()
					for mark: String in raw.split(", "):
						markers.append(text(mark))
					values[field] = ", ".join(markers)
				"record", "dispute", "room", "place_name", "role", "quote", "window", "late", "late_start", "mark", "card", "edition", "place", "other", "vrole":
					values[field] = text(raw)
				_:
					values[field] = text(raw) if field.begins_with("room_") else raw
		return String(TranslationServer.translate(entry[3])).format(values)
	return original

static func _why(saved: String) -> String:
	var parts := PackedStringArray()
	var body := saved.strip_edges()
	var missing := body.find(" Chybělo: ")
	if missing >= 0:
		# Each missing record is shown with its saved status and location below.
		body = body.left(missing)
	for suffix in [" Tento podklad", " Vzorek z místa"]:
		var split := body.find(suffix)
		if split >= 0:
			parts.append(text(body.left(split)))
			body = body.substr(split + 1)
	parts.append(text(body))
	return " ".join(parts)

static func _proves(saved: String) -> String:
	for prefix: String in ["Tvé přílohy samy dokazují: ", "Tvé přílohy připouštějí: "]:
		if saved.begins_with(prefix):
			var options := PackedStringArray()
			for option: String in saved.trim_prefix(prefix).trim_suffix(".").split(", "):
				options.append(text(option))
			var key := "result.one" if prefix.begins_with("Tvé přílohy samy") else "result.possible"
			return String(TranslationServer.translate(key)).format({"options": ", ".join(options)})
	return text(saved)

static func result(original: Dictionary, c: Dictionary) -> Dictionary:
	var out := original.duplicate(true)
	var evidence_by_id := {}
	for e: Dictionary in c.get("evidence", []):
		evidence_by_id[e.id] = e
	for k in ["report", "story", "consequence", "decisive_text", "known"]:
		if out.has(k):
			out[k] = text(out[k])
	out.support = out.get("support", []).map(func(title: String) -> String: return text(title))
	for d: Dictionary in out.get("dims", []):
		d.name = TranslationServer.translate("report." + String(d.key))
		for k in ["truth_text", "answer_text"]:
			d[k] = text(d[k])
		d.why = _why(d.why)
		if d.has("proves"):
			d.proves = _proves(d.proves)
		for record: Dictionary in d.get("decisive", []):
			var e: Dictionary = evidence_by_id.get(record.get("id", ""), {})
			var excerpt: String = record.get("excerpt", "")
			if not excerpt.is_empty() and e.get("title") == record.title and String(e.get("front", "")).begins_with(excerpt.trim_suffix("…")):
				excerpt = e.front
			record.excerpt = text(excerpt)
			for k in ["title", "room", "where"]:
				if record.has(k):
					record[k] = text(record[k])
	return out

static func supported(c: Dictionary) -> bool:
	return String(c.get("code", "")).begins_with("S") and int(c.get("gen_version", 0)) in [3, 4]

static func brief(c: Dictionary) -> Dictionary:
	var view := c.duplicate()
	for k in ["title","question","family_title","layout_name","report","reason","known","open","first_task","consequence","story","decisive","relation","pav_name"]:
		if c.has(k):
			view[k] = text(c[k])
	view.victim = c.victim.duplicate()
	view.victim.role = text(c.victim.role)
	view.room_names = c.room_names.duplicate()
	for k: String in c.room_names:
		view.room_names[k] = text(c.room_names[k])
	return view

static func evidence(original: Dictionary) -> Dictionary:
	var view := original.duplicate()
	for k in ["title", "front", "back"]:
		if original.has(k):
			view[k] = text(original[k])
	if original.has("lines"):
		view.lines = original.lines.map(func(line: String) -> String: return text(line))
	return view

static func statement(person: Dictionary, original: String) -> String:
	var header := "%s, %s. " % [person.name, person.role]
	if original.begins_with(header):
		return "%s, %s. %s" % [person.name, text(person.role), text(original.trim_prefix(header))]
	return text(original)
