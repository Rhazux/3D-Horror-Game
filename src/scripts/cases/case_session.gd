class_name CaseSession
extends RefCounted
## Předávka mezi menu a scénou případu + archiv spisů (rozpracované i uzavřené).

const ARCHIVE_PATH := "user://case_archive.json"
const CaseFileScript := preload("res://scripts/cases/case_file.gd")

static var pending_case: Dictionary = {}     # nový přijatý spis
static var pending_save: Dictionary = {}     # uložený stav k obnovení
static var gen_log: Array = []               # diagnostika generátoru pro vývojáře


static func archive() -> Array:
	if not FileAccess.file_exists(ARCHIVE_PATH):
		return []
	var f := FileAccess.open(ARCHIVE_PATH, FileAccess.READ)
	var d: Variant = JSON.parse_string(f.get_as_text())
	return d if d is Array else []


static func _write(a: Array) -> void:
	var f := FileAccess.open(ARCHIVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(a))


## Zapíše (nebo aktualizuje) spis v archivu. Rozpracovaný nese celý uložený stav.
static func archive_put(save: Dictionary, status: String) -> void:
	var c: Dictionary = save["case"]
	var a := archive()
	a = a.filter(func(x: Dictionary) -> bool: return x.get("code", "") != c.get("code", ""))
	var notes: Array = []
	for k: String in save.get("notes", {}):
		if String(save["notes"][k]).strip_edges() != "":
			notes.append(save["notes"][k])
	a.push_front({"code": c.get("code", ""), "title": c["title"], "level": int(c["level"]), "status": status,
		"date": Time.get_datetime_string_from_system(false, true), "found": (save.get("found", []) as Array).size(),
		"notes": notes, "save": save if status == "rozpracovaný" else {}})
	while a.size() > 30:
		a.pop_back()
	_write(a)


static func archive_take(code: String) -> Dictionary:
	var a := archive()
	for x: Dictionary in a:
		if x.get("code", "") == code:
			return x.get("save", {})
	return {}


## Před založením dalšího případu odloží rozehraný do archivu (nic se neztratí).
static func shelve_current() -> void:
	var s := CaseFileScript.load_save()
	if s.is_empty():
		return
	archive_put(s, "uzavřený" if s.get("solved", false) else "rozpracovaný")
	CaseFileScript.clear_save()
