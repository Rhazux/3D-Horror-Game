class_name CaseSession
extends RefCounted
## Předávka mezi menu a scénou případu + archiv spisů (rozpracované i uzavřené).

const ARCHIVE_PATH := "user://case_archive.json"
static var archive_path := DataDir.p("case_archive.json")      # testy mohou přesměrovat (simulace chyby zápisu)
const CaseFileScript := preload("res://scripts/cases/case_file.gd")

static var pending_case: Dictionary = {}     # nový přijatý spis
static var pending_save: Dictionary = {}     # uložený stav k obnovení
static var gen_log: Array = []               # diagnostika generátoru pro vývojáře


static func archive() -> Array:
	if not FileAccess.file_exists(archive_path):
		return []
	var f := FileAccess.open(archive_path, FileAccess.READ)
	var d: Variant = JSON.parse_string(f.get_as_text())
	return d if d is Array else []


static func _write(a: Array) -> bool:
	var f := FileAccess.open(archive_path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(a))
	f.close()
	return true


static func _same_run(x: Dictionary, run_id: String, code: String) -> bool:
	var xr := String(x.get("run_id", ""))
	if xr != "":
		return xr == run_id
	# starší záznam bez čísla pokusu: týž pokus jen tehdy, když se rozpracovaný obnovuje
	return run_id == "legacy-" + code and x.get("code", "") == code and x.get("status", "") == "rozpracovaný"


## Zapíše pokus do archivu. Každé hraní spisu je samostatný pokus (run_id) –
## znovu zahraný kód starší výsledky nepřepisuje. Vrací false, když se zápis nepovedl.
static func archive_put(save: Dictionary, status: String, result: Dictionary = {}) -> bool:
	var c: Dictionary = save["case"]
	var code := String(c.get("code", ""))
	var run_id := String(save.get("run_id", ""))
	var a := archive()
	var attempt_no := 0
	var prev_idx := -1
	for i in a.size():
		if _same_run(a[i], run_id, code):
			prev_idx = i
			attempt_no = int(a[i].get("attempt_no", 0))
	if attempt_no == 0:
		for x: Dictionary in a:
			if x.get("code", "") == code:
				attempt_no = maxi(attempt_no, int(x.get("attempt_no", 1)))
		attempt_no += 1
	if prev_idx >= 0:
		a.remove_at(prev_idx)
	var notes: Array = []
	for k: String in save.get("notes", {}):
		if String(save["notes"][k]).strip_edges() != "":
			notes.append(save["notes"][k])
	var records := (save.get("found", []) as Array).filter(func(id) -> bool: return id != "uvod")
	# Keep just the physical location chosen during scene construction. The
	# scenario code alone does not know which piece of furniture was free.
	var locations := {}
	if status != "rozpracovaný" and c.get("gen")=="N":
		for record: Dictionary in c.get("evidence",[]):
			var spot := {}
			for k in ["field_location","field_sector","field_model"]:
				if record.has(k): spot[k]=record[k]
			if not spot.is_empty():locations[record.id]=spot
	a.push_front({"locations":locations,"board":save.get("board",{}),"code": code, "field_mode": c.get("field_mode","cold"), "run_id": run_id, "attempt_no": attempt_no, "title": c["title"], "level": int(c["level"]), "status": status,
		"pav_name": c.get("pav_name", ""), "type": c.get("type", ""), "victim_name": c.get("victim", {}).get("name", ""),
		"date": Time.get_datetime_string_from_system(false, true), "found": int(result.get("found", records.size())), "evidence_counts": true,
		"notes": notes, "result": result, "save": save if status == "rozpracovaný" else {}})
	# uzavřené výsledky se nemažou; z rozpracovaných se drží nejvýš 30 nejnovějších
	var open_n := 0
	var keep := []
	for x: Dictionary in a:
		if x.get("status", "") == "rozpracovaný":
			open_n += 1
			if open_n > 30:
				continue
		keep.append(x)
	if not _write(keep):
		return false
	# ověření: záznam musí jít přečíst zpět
	for x: Dictionary in archive():
		if String(x.get("run_id", "")) == run_id and x.get("code", "") == code and x.get("status", "") == status:
			return true
	return false


## Před založením dalšího případu odloží rozehraný do archivu (nic se neztratí).
## Vrací false, když se archiv nepodařilo zapsat; rozehraný případ pak zůstává.
static func shelve_current() -> bool:
	var s := CaseFileScript.load_save()
	if s.is_empty():
		return not CaseFileScript.has_save()
	if not archive_put(s, "uzavřený" if s.get("solved", false) else "rozpracovaný"):
		return false
	CaseFileScript.clear_save()
	return true
