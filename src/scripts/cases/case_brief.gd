extends RefCounted

const Terms := preload("res://scripts/cases/case_terms.gd")
const Data := preload("res://scripts/cases/nc_data.gd")
const Generator := preload("res://scripts/cases/nc_generator.gd")
const VICTIM_ROLES := ["korepetitor","vedoucí provozu","staniční sestra","skladník","archivářka","technik","telefonistka","správce budovy","laborantka","elektrikář","účetní","vrátný"]

static func message(key: String, values := {}) -> String:
	return String(TranslationServer.translate(key)).format(values)

static func clock_text(t: int) -> String:
	return Generator.tstr(t).replace(".", ":")

static func relationship(p: Dictionary) -> String:
	var female: bool = p.get("gender") == "f"
	for i in Data.RELATIONS.size():
		var raw := String(Data.RELATIONS[i]).format({"a": "a" if female else "", "nej_ni": "ni" if female else "něj", "ho_ji": "ji" if female else "ho"})
		if raw == p.get("relation", ""):
			return message("brief.relationship.%d" % i)
	return p.get("relation", "")

## Build a read-only view from recorded fields. Do not infer missing legacy choices.
static func view(c: Dictionary) -> Dictionary:
	if Terms.Legacy.supported(c):
		return Terms.Legacy.brief(c)
	if c.get("gen") != "N" or int(c.get("gen_version", 0)) not in [1, 2]:
		return c
	var result := c.duplicate()
	var victim: Dictionary = c.victim.duplicate()
	var place := Terms.room(c, c.find_place).to_lower()
	var time := clock_text(c.found_time)
	var parameters := {"victim": victim.name, "first": victim.first, "count": c.persons.size(), "room": place, "time": time, "desk": Terms.room(c, "R").to_lower()}
	var role_index := VICTIM_ROLES.find(victim.role)
	if role_index >= 0:
		victim.role = message("brief.role.%d" % role_index)
	parameters.role = victim.role
	parameters.reason = message("brief.reason." + String(c.reason_id), parameters) if c.has("reason_id") else message("legacy.reason")
	result.reason = parameters.reason
	for p: Dictionary in c.persons:
		if c.has("last_seen") and p.id == c.last_seen.person:
			parameters.witness = p.name
		if p.id == c.get("theory_person", c.get("alt", "")):
			parameters.person = p.name
			parameters.relation = relationship(p)
	if c.has("last_seen"):
		parameters.seen = clock_text(c.last_seen.t)
	# The original duty report is hearsay. Identify its actual wording in a saved file.
	var markers := {"na recepci": "desk", "před desátou": "left", "celý večer v ústředně": "exchange", "na obchůzce se svítilnou": "rounds"}
	for marker: String in markers:
		if String(c.report).contains(marker):
			parameters.claim = message("brief.claim." + str(markers[marker]))
			break
	if parameters.has("claim") and parameters.has("witness"):
		result.report = message("brief.report", parameters)
	elif parameters.has("claim") and int(c.gen_version) == 1:
		result.report = message("legacy.report", parameters)
	result.victim = victim
	result.title = message("brief.title", parameters)
	result.pav_name = Terms.pavilion(c.pavilion)
	var date_index := Data.DATES.find(c.date)
	if date_index >= 0:
		result.date = message("date.%d" % date_index)
	if c.has("original_id"):
		var original_key: String = c.original_id
		if original_key == "podezreni":
			original_key = "rumour" if String(c.original).begins_with("Už tehdy") else "suspicion"
		result.original = message("brief.original." + original_key, parameters)
	var lines := PackedStringArray([message("brief.known.discovery", parameters)])
	if c.known_facts.has("window"):
		parameters.window = String(c.known_facts.window).replace(" až ", "–").replace(".", ":")
		lines.append(message("brief.known.exact", parameters))
	else:
		lines.append(message("brief.known.unknown"))
	lines.append(message("brief.known.same" if c.known_facts.has("place") else "brief.known.unconfirmed", parameters))
	lines.append(message("brief.known.roster", parameters))
	result.known = " ".join(lines)
	result.open = message("brief.question", parameters)
	result.first_task = message("brief.start", parameters)
	for evidence:Dictionary in c.evidence:
		if evidence.has("field_location"):
			var loc:=str(evidence.field_location)
			result.first_task=message("brief.located_start."+str(c.pavilion)) if loc.begins_with("hall.record.") or loc=="hospital.trolley" else result.first_task
			break
	result.layout_name = message("plan." + String(c.layout))
	result.family_title = message("select.new")
	return result

static func key_name(action: String) -> String:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			return event.as_text_physical_keycode() if event.physical_keycode else event.as_text_keycode()
	return action
