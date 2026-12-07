extends RefCounted

const Data := preload("res://scripts/cases/nc_data.gd")

static func staff(p: Dictionary, field: String) -> String:
	for i in Data.JOBS.size():
		var row: Array = Data.JOBS[i]
		if p.get("role", "") in [row[0], row[1]]:
			return TranslationServer.translate("staff.%s.%d" % [field, i])
	return p.get("role" if field == "role" else "detail", "")

## Display terms for canonical case data. Never write these strings back into a case.
static func room(c: Dictionary, role: String) -> String:
	var key := "room.%s.%s" % [c.get("pavilion", ""), role]
	var result := String(TranslationServer.translate(key))
	return String(c.get("room_names", {}).get(role, role)) if result == key else result

static func pavilion(id: String, field := "name") -> String:
	return TranslationServer.translate("pavilion.%s.%s" % [id, field])

static func difficulty(index: int, field := "name") -> String:
	return TranslationServer.translate("difficulty.%d.%s" % [index, field])
