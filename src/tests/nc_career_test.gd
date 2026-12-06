extends Node
## Kariéra: pád mezi zápisem archivu a profilu, dorovnání při startu, žádná dvojí odměna,
## poškozený profil (záloha), nepovedený zápis profilu, pravidlo prvního dokončení kódu.
## godot --headless --path src res://tests/nc_career_test.tscn

const NG := preload("res://scripts/cases/nc_generator.gd")
const CF := preload("res://scripts/cases/case_file.gd")

var fails := 0
var out: Array[String] = []


func _say(t: String) -> void:
	print(t)
	out.append(t)


func _expect(ok: bool, t: String) -> void:
	_say(("  ok:     " if ok else "  CHYBA:  ") + t)
	if not ok:
		fails += 1


func _solved_file(code: String, run_id: String):
	var f = CF.new(NG.from_code(code))
	f.run_id = run_id
	for e: Dictionary in f.c["evidence"]:
		f.collect(e["id"], e["room"], 0.0)
		if e["kind"] in ["sample", "print"]:
			f.processed[e["id"]] = true
	f.set_draft("who", f.c["truth"]["person"])
	for k: String in f.dims():
		if k != "who":
			f.set_draft(k, String(f.c["truth"][k]))
	for id: String in f.minimal_support():
		f.toggle_support(id)
	return f


func _submit(f, code: String, claim: bool) -> Dictionary:
	var r: Dictionary = f.submit()
	r["reward"] = Career.compute(r, f, code)
	var ok: bool = CaseSession.archive_put(f.to_dict(), "uzavřený", r)
	if ok and claim:
		r["career"] = Career.claim(f.run_id, r["reward"])
	return r


func _ready() -> void:
	CaseSession.archive_path = "user://test_career_archive.json"
	Career.path = "user://test_career_profile.json"
	for p: String in [CaseSession.archive_path, Career.path, Career.path + ".bak", Career.path + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	var code := "N121-AAAAF-A"
	# 1) pád po zápisu archivu, před zápisem profilu
	var r1 := _submit(_solved_file(code, "run-1"), code, false)
	var xp_r1 := int(r1["reward"]["xp"])
	_expect(int(Career.load_profile()["xp"]) == 0, "po „pádu“ profil ještě nic nemá (archiv ano)")
	var n := Career.reconcile()
	_expect(n == 1 and int(Career.load_profile()["xp"]) == xp_r1, "dorovnání při startu připsalo %d XP (důvody: %s)" % [xp_r1, str((r1["reward"]["reasons"] as Array).map(func(x: Array) -> String: return "%s +%d" % x))])
	_expect(Career.reconcile() == 0 and int(Career.load_profile()["xp"]) == xp_r1, "druhé dorovnání nic nepřidá")
	_expect(not Career.claim("run-1", r1["reward"])["new"], "znovuotevření výsledku (claim stejného run_id) nic nepřidá")
	# 2) stejný kód znovu = samostatný pokus bez bonusu prvního dokončení
	var r2 := _submit(_solved_file(code, "run-2"), code, true)
	var has_bonus: bool = (r2["reward"]["reasons"] as Array).any(func(x: Array) -> bool: return String(x[0]).contains("První doložené"))
	_expect(not has_bonus, "opakovaný kód nedostal bonus prvního dokončení (+%d XP)" % int(r2["reward"]["xp"]))
	var attempts := CaseSession.archive().filter(func(x: Dictionary) -> bool: return String(x.get("code", "")) == code).size()
	_expect(attempts == 2, "archiv vede dva samostatné pokusy (%d)" % attempts)
	# 3) poškozený profil → záloha
	var xp_now := int(Career.load_profile()["xp"])
	var fw := FileAccess.open(Career.path, FileAccess.WRITE)
	fw.store_string("{rozbit")
	fw.close()
	_expect(int(Career.load_profile()["xp"]) > 0, "poškozený profil se načetl ze zálohy (%d XP)" % int(Career.load_profile()["xp"]))
	Career.save_profile(Career.load_profile())
	Career.reconcile()
	_expect(int(Career.load_profile()["xp"]) == xp_now, "dorovnání po obnově ze zálohy vrátilo všech %d XP" % xp_now)
	# 4) nepovedený zápis profilu: odměna se neztratí, doplní ji příští start
	var good_path := Career.path
	Career.path = "user://neexistujici_slozka/profil.json"
	var r3 := _submit(_solved_file("N121-AAAAD-A", "run-3"), "N121-AAAAD-A", true)
	_expect(not r3["career"]["saved"], "zápis do nedostupného místa ohlášen jako neúspěšný")
	Career.path = good_path
	var before := int(Career.load_profile()["xp"])
	Career.reconcile()
	_expect(int(Career.load_profile()["xp"]) == before + int(r3["reward"]["xp"]), "po obnově zápisu se odměna doplnila (+%d)" % int(r3["reward"]["xp"]))
	# 5) vylepšení po prvním doloženém případu
	_expect(Career.player_upgraded(), "po prvním doloženém případu je vylepšený přehrávač k dispozici")
	_say("KARIÉRA: " + ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	var fa := FileAccess.open("user://nc_career_report.txt", FileAccess.WRITE)
	fa.store_string("\n".join(out))
	get_tree().quit(0 if fails == 0 else 1)
