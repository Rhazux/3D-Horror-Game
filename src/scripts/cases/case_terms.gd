extends RefCounted

const Legacy := preload("res://scripts/cases/legacy_text.gd")
const Data := preload("res://scripts/cases/nc_data.gd")

static func staff(p: Dictionary, field: String) -> String:
	for i in Data.JOBS.size():
		var row: Array = Data.JOBS[i]
		if p.get("role", "") in [row[0], row[1]]:
			return TranslationServer.translate("staff.%s.%d" % [field, i])
	return p.get("role" if field == "role" else "detail", "")

const SECTIONS := {"Ústředna":"staff.section.0","Vrátnice":"staff.section.1","Recepce":"staff.section.2","Údržba":"staff.section.3","Sklad":"staff.section.4","Archiv":"staff.section.5","Ošetřovatelé":"staff.section.6","Laboratoř":"staff.section.7","Úklid":"staff.section.8","Doprava":"staff.section.9","Vedení":"staff.section.10","Kuchyně":"staff.section.11","Hudba":"staff.section.12","Dobrovolníci":"staff.section.13","odpolední směna":"staff.section.14","noční směna":"staff.section.15","pohotovost":"staff.section.16"}

static func section(raw: String) -> String:
	var parts := PackedStringArray()
	for part: String in raw.split(" · "):
		parts.append(TranslationServer.translate(SECTIONS[part]) if SECTIONS.has(part) else part)
	return " · ".join(parts)

## Display terms for canonical case data. Never write these strings back into a case.
static func room(c: Dictionary, role: String) -> String:
	if Legacy.supported(c):
		return Legacy.text(c.room_names.get(role, role))
	var key := "room.%s.%s" % [c.get("pavilion", ""), role]
	var result := String(TranslationServer.translate(key))
	return String(c.get("room_names", {}).get(role, role)) if result == key else result

static func pavilion(id: String, field := "name") -> String:
	return TranslationServer.translate("pavilion.%s.%s" % [id, field])

static func difficulty(index: int, field := "name") -> String:
	return TranslationServer.translate("difficulty.%d.%s" % [index, field])
