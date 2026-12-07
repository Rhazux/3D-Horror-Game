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
	if c.get("gen_version", 0) != 2:
		return original
	if original.begins_with("K místnosti „") or original.begins_with("Klíč od „"):
		for role: String in c.room_names:
			if original.contains("„%s“" % c.room_names[role]):
				return Brief.message("claim.denied" if original.begins_with("K místnosti") else "claim.returned", {"room": Terms.room(c, role).to_lower()})
	for template: Array in Data.ALIBI:
		if original.ends_with(": " + String(template[2]).to_lower() + ".") and original.contains("kde to stojí v záznamu"):
			return Brief.message("claim.register", {"record": Brief.message("alibi.%s.title" % template[0]).to_lower()})
	return original

static func view(c: Dictionary, e: Dictionary) -> Dictionary:
	if e.is_empty() or int(c.get("gen_version", 0)) != 2:
		return e
	var out := e.duplicate()
	var id: String = e.id
	var values := {"room": Terms.room(c, e.room).to_lower(), "victim": c.victim.name}
	if e.has("spot_model") and e.has("spot_side"):
		values.spot = Brief.message("doc.spot", {"furniture": Brief.message("doc.furniture." + String(e.spot_model)), "side": Brief.message("doc.side.%d" % e.spot_side)})
		out.spot_label = Brief.message("doc.location", {"room": Terms.room(c, e.room), "spot": values.spot})
	var facts: Array = e.get("facts", [])
	var fact: Dictionary = facts[0] if not facts.is_empty() else {}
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
			if fact.get("t") == "alibi":
				for tpl: Array in Data.ALIBI:
					if String(e.origin).begins_with("alibi_" + String(tpl[0])):
						var stem := "alibi.%s." % tpl[0]
						out.title = Brief.message(stem + "title") + String(e.title).trim_prefix(tpl[2]).replace(". list", "")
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
	out.title = Brief.message("doc.%s.title" % id)
	if id != "ohledani":
		out.front = Brief.message("doc.%s.front" % id, values)
	out.back = Brief.message("doc.%s.back" % id, values)
	return out
