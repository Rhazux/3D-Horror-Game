class_name Career
extends RefCounted
## Lokální kariéra vyšetřovatele (bez účtu a sítě): zkušenosti, úroveň, výbava.
## Odměna se počítá při odevzdání, uloží se k archivnímu pokusu a do profilu se připíše
## nejvýš jednou podle stabilního ID hraní (run_id). Pád mezi zápisem archivu a profilu
## dorovná `reconcile()` při dalším startu.
##
## Pravidlo prvního dokončení: bonus +25 dostane jen první doložené obvinění daného kódu.
## Další odehrání stejného kódu je samostatný archivní pokus bez tohoto bonusu.

const PATH := "user://profile.json"
const LEVELS := [[0, "Elév oddělení"], [120, "Vyšetřovatel"], [320, "Starší vyšetřovatel"], [650, "Vedoucí spisů"]]
static var path := DataDir.p("profile.json")   # oddělený profil (--profil=, --data-dir=) nebo testy


static func load_profile() -> Dictionary:
	var d: Variant = null
	for src: String in [path, path + ".bak"]:   # poškozený profil → poslední dobrá záloha
		if d is Dictionary:
			break
		if FileAccess.file_exists(src):
			var fr := FileAccess.open(src, FileAccess.READ)
			if fr:
				d = JSON.parse_string(fr.get_as_text())
	var p: Dictionary = d if d is Dictionary else {}
	for k: String in ["xp", "claimed", "completed_codes", "equipment", "history"]:
		if not p.has(k):
			p[k] = 0 if k == "xp" else ([] if k == "history" else {})
	if not (p["equipment"] as Dictionary).has("prehravac"):
		p["equipment"]["prehravac"] = 1
	return p


## Zápis přes dočasný soubor: rozepsaný nebo nepovedený zápis nepřepíše dobrý profil.
static func save_profile(p: Dictionary) -> bool:
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(p))
	f.close()
	var chk := FileAccess.open(tmp, FileAccess.READ)
	if chk == null or not (JSON.parse_string(chk.get_as_text()) is Dictionary):
		return false
	chk.close()
	var g_path := ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(path):
		DirAccess.copy_absolute(g_path, g_path + ".bak")
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), g_path) == OK


static func level_of(xp: int) -> int:
	var lv := 0
	for i in LEVELS.size():
		if xp >= int(LEVELS[i][0]):
			lv = i
	return lv


static func level_name(xp: int) -> String:
	return LEVELS[level_of(xp)][1]


static func next_at(xp: int) -> int:
	var lv := level_of(xp)
	return int(LEVELS[lv + 1][0]) if lv + 1 < LEVELS.size() else -1


static func player_upgraded() -> bool:
	return int(load_profile()["equipment"].get("prehravac", 1)) >= 2


const DECK_PRICE := 50

static func credits(profile: Dictionary) -> int:
	return maxi(0, int(profile.xp) - int(profile.get("spent_credits",0)))

static func deck_packed(profile: Dictionary) -> bool:
	return int(profile.equipment.get("prehravac",1)) >= 2 and profile.get("pack_deck",true)

static func purchase_deck() -> bool:
	var profile := load_profile()
	if int(profile.equipment.get("prehravac",1)) >= 2:
		return true
	if credits(profile) < DECK_PRICE:
		return false
	profile.spent_credits = int(profile.get("spent_credits",0)) + DECK_PRICE
	profile.equipment.prehravac = 2
	profile.pack_deck = true
	return save_profile(profile)

## Odměna za odevzdaný protokol. Počítá se jednou při odevzdání a ukládá se k pokusu.
static func compute(result: Dictionary, file, code: String) -> Dictionary:
	var p := load_profile()
	var reasons := []
	var first_step := false
	for pid: String in file.pins:
		for x: Dictionary in file.pins[pid]:
			if String(x.get("reason", "")).strip_edges() != "":
				first_step = true
	if not file.lab_results.is_empty() or (file.analysed as Dictionary).size() > 0:
		first_step = true
	if first_step:
		reasons.append(["První smysluplný krok – vlastní zdůvodnění nebo laboratorní porovnání", 15])
	var who_state := ""
	var others_ok := 0
	for d: Dictionary in result.get("dims", []):
		if d["key"] == "who":
			who_state = d["state"]
		elif d["state"] == "Správně doloženo":
			others_ok += 1
	match who_state:
		"Správně doloženo":
			reasons.append(["Zdůvodněné vyřešení – doložené obvinění", 100])
		"Správně, chybí opora":
			reasons.append(["Správný tip, ale bez dostatečné opory", 35])
		"Chybný závěr":
			reasons.append(["Odevzdaný protokol (obvinění se nepotvrdilo)", 5])
	if others_ok > 0:
		reasons.append(["Doložené další odpovědi protokolu (%d)" % others_ok, 10 * others_ok])
	if who_state == "Správně doloženo" and not (p["completed_codes"] as Dictionary).has(code):
		reasons.append(["První doložené vyřešení spisu %s (jednorázový bonus)" % code, 25])
	var xp := 0
	for r: Array in reasons:
		xp += int(r[1])
	return {"xp": xp, "reasons": reasons, "code": code, "solved": who_state == "Správně doloženo"}


## Připíše odměnu právě jednou. Vrací {new, xp_before, xp_after, level_before, level_after, unlocked, saved}.
static func claim(run_id: String, reward: Dictionary) -> Dictionary:
	var p := load_profile()
	var before := int(p["xp"])
	if (p["claimed"] as Dictionary).has(run_id):
		return {"new": false, "xp_before": before, "xp_after": before, "level_before": level_of(before), "level_after": level_of(before), "unlocked": [], "saved": true}
	var after := before + int(reward.get("xp", 0))
	p["xp"] = after
	p["claimed"][run_id] = {"xp": int(reward.get("xp", 0)), "code": reward.get("code", ""), "at": Time.get_datetime_string_from_system(false, true)}
	if reward.get("solved", false):
		p["completed_codes"][reward.get("code", "")] = true
	var unlocked := []
	if level_of(after) >= 1 and int(p["equipment"].get("prehravac", 1)) < 2:
		p["equipment"]["prehravac"] = 2
		unlocked.append("Archivní přehrávač – úsek ve smyčce a druhý záznam vedle")
	(p["history"] as Array).push_front({"run_id": run_id, "xp": int(reward.get("xp", 0)), "code": reward.get("code", "")})
	while (p["history"] as Array).size() > 40:
		(p["history"] as Array).pop_back()
	var ok := save_profile(p)
	return {"new": true, "xp_before": before, "xp_after": after, "level_before": level_of(before), "level_after": level_of(after), "unlocked": unlocked, "saved": ok}


## Dorovná odměny archivních pokusů, které se do profilu nezapsaly (např. pád po zápisu archivu).
static func reconcile() -> int:
	var n := 0
	var p := load_profile()
	for x: Dictionary in CaseSession.archive():
		var rw: Dictionary = (x.get("result", {}) as Dictionary).get("reward", {})
		var rid := String(x.get("run_id", ""))
		if rw.is_empty() or rid == "" or (p["claimed"] as Dictionary).has(rid):
			continue
		claim(rid, rw)
		p = load_profile()
		n += 1
	return n
