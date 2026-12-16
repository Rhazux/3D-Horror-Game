class_name CaseSession
extends RefCounted
## Předávka mezi menu a scénou případu + archiv spisů (rozpracované i uzavřené).

const ARCHIVE_PATH := "user://case_archive.json"
static var archive_path := DataDir.p("case_archive.json")      # testy mohou přesměrovat (simulace chyby zápisu)
const CaseFileScript := preload("res://scripts/cases/case_file.gd")

static var pending_case: Dictionary = {}     # nový přijatý spis
static var pending_save: Dictionary = {}     # uložený stav k obnovení
static var gen_log: Array = []               # diagnostika generátoru pro vývojáře


const Store := preload("res://scripts/cases/career_store.gd")
static var last_error := ""
static var archive_blocked := false
static var _revision := 0


static var return_station:=""

static func _valid(a: Array) -> bool:
	var seen := {}
	for item: Variant in a:
		if not item is Dictionary or not item.get("code") is String or not item.get("title") is String:
			return false
		if not item.get("status") in ["uzavřený","rozpracovaný"] or not item.get("notes",[]) is Array:
			return false
		if not Store._whole(item.get("level",0)) or not Store._whole(item.get("found",0)):
			return false
		if not item.get("result",{}) is Dictionary or not item.get("save",{}) is Dictionary:
			return false
		var reward: Variant = item.get("result",{}).get("reward",{})
		if not reward is Dictionary or (not reward.is_empty() and not Career.reward_valid(reward)):
			return false
		if reward.get("rules",0) == Career.TARIFF:
			if item.status != "uzavřený" or reward.get("run_id","") != item.get("run_id","") or reward.run_id.is_empty():return false
			if Career._code(item.code) != reward.code:return false
			var proof := Career._proof(item.result.get("dims"),reward.expected)
			if proof.is_empty() or proof.proved != reward.proved or item.result.get("solved") != reward.full:return false
		if not item.get("run_id","") is String:
			return false
		var id := String(item.get("run_id",""))
		if not id.is_empty():
			if seen.has(id):
				return false
			seen[id] = true
	return true


static func archive() -> Array:
	var record := Store.read(archive_path,true,_valid)
	archive_blocked = record.state not in ["new","valid"]
	last_error = Store.last_error
	_revision = int(record.get("revision",-1))
	return record.get("data",[])


static func _write(a: Array) -> bool:
	if archive_blocked:
		return false
	var ok := Store.commit(archive_path,a,true,_valid,_revision)
	last_error = Store.last_error
	if ok:
		_revision += 1
	return ok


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
	if archive_blocked:
		return false
	var attempt_no := 0
	var prev_idx := -1
	for i in a.size():
		if _same_run(a[i], run_id, code):
			if a[i].get("status") == "uzavřený":
				# A crash may leave a save active after the archive committed.
				# Its receipt, argument and original notes are immutable.
				if a[i].get("code") != code:
					last_error = "Conflicting file identifiers. The original record has been kept."
					return false
				if status == "uzavřený" and not result.is_empty():
					result.clear()
					result.merge(a[i].get("result",{}).duplicate(true))
				return true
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
	var aid := Career.aid_state(Career.load_profile(),run_id)
	# Keep the historical references and the original notes with their keys.
	a.push_front({"work":save.get("inquiry",{}).get("work",{}),"aid":aid,"notes_by_id":save.get("notes",{}), "draft":save.get("draft",{}),
		"field_photos":save.get("field_photos",[]), "timeline_notes":save.get("timeline_notes",[]),
		"pins":save.get("pins",{}),"links":save.get("links",[]),
		"locations":locations,"board":save.get("board",{}),"code": code, "field_mode": c.get("field_mode","cold"), "run_id": run_id, "attempt_no": attempt_no, "title": c["title"], "level": int(c["level"]), "status": status,
		"pav_name": c.get("pav_name", ""), "type": c.get("type", ""), "victim_name": c.get("victim", {}).get("name", ""),
		"date": Time.get_datetime_string_from_system(false, true), "found": int(result.get("found", records.size())), "evidence_counts": true,
		"notes": notes, "result": result, "save": save if status == "rozpracovaný" else {}})
	# Never evict an open file or orphan a reservation because another
	# investigation was started. Closed files hold no live save payload.
	return _write(a)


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
