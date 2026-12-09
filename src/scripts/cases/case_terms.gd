extends RefCounted

const Legacy := preload("res://scripts/cases/legacy_text.gd")
const Data := preload("res://scripts/cases/nc_data.gd")

static var _jobs := {}
static var _locale := ""
static var _messages := {}

static func _term(key: String) -> String:
	var current := TranslationServer.get_locale()
	if current != _locale:
		_locale = current
		_messages.clear()
	if not _messages.has(key):
		_messages[key] = TranslationServer.translate(key)
	return _messages[key]

static func staff(p: Dictionary, field: String) -> String:
	if _jobs.is_empty():
		for i in Data.JOBS.size():
			_jobs[Data.JOBS[i][0]] = i
			_jobs[Data.JOBS[i][1]] = i
	var role: String = p.get("role", "")
	if _jobs.has(role):
		return _term("staff.%s.%d" % [field, _jobs[role]])
	return p.get("role" if field == "role" else "detail", "")

const SECTIONS := {"Ústředna":"staff.section.0","Vrátnice":"staff.section.1","Recepce":"staff.section.2","Údržba":"staff.section.3","Sklad":"staff.section.4","Archiv":"staff.section.5","Ošetřovatelé":"staff.section.6","Laboratoř":"staff.section.7","Úklid":"staff.section.8","Doprava":"staff.section.9","Vedení":"staff.section.10","Kuchyně":"staff.section.11","Hudba":"staff.section.12","Dobrovolníci":"staff.section.13","odpolední směna":"staff.section.14","noční směna":"staff.section.15","pohotovost":"staff.section.16"}

static func section(raw: String) -> String:
	var parts := PackedStringArray()
	for part: String in raw.split(" · "):
		parts.append(_term(SECTIONS[part]) if SECTIONS.has(part) else part)
	return " · ".join(parts)

## Display terms for canonical case data. Never write these strings back into a case.
static func room(c: Dictionary, role: String) -> String:
	if Legacy.supported(c):
		return Legacy.text(c.room_names.get(role, role))
	if c.get("lang", "") == "en":
		return String(c.get("room_names", {}).get(role, role))
	var key := "room.%s.%s" % [c.get("pavilion", ""), role]
	var result := _term(key)
	return String(c.get("room_names", {}).get(role, role)) if result == key else result

static func pavilion(id: String, field := "name") -> String:
	return TranslationServer.translate("pavilion.%s.%s" % [id, field])

static func difficulty(index: int, field := "name") -> String:
	return TranslationServer.translate("difficulty.%d.%s" % [index, field])
