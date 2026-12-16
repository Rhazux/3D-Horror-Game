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
	if not GameState.profile_ready:
		return
	scratch = DataDir.p("career-check-%d-%d" % [OS.get_process_id(),Time.get_ticks_usec()])
	if DirAccess.make_dir_absolute(ProjectSettings.globalize_path(scratch)) != OK:
		get_tree().quit(4)
		return
	if "--hold-writer" in OS.get_cmdline_user_args():
		_put(scratch.path_join("ready"),"ready")
		OS.delay_msec(4500)
		get_tree().quit()
		return
	_account("base")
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
	Career.path = scratch.path_join("missing/profile.json")
	var r3 := _submit(_solved_file("N121-AAAAD-A", "run-3"), "N121-AAAAD-A", true)
	_expect(not r3["career"]["saved"], "zápis do nedostupného místa ohlášen jako neúspěšný")
	Career.path = good_path
	var before := int(Career.load_profile()["xp"])
	Career.reconcile()
	_expect(int(Career.load_profile()["xp"]) == before + int(r3["reward"]["xp"]), "po obnově zápisu se odměna doplnila (+%d)" % int(r3["reward"]["xp"]))
	# 5) vylepšení po prvním doloženém případu
	_expect(Career.player_upgraded(), "po prvním doloženém případu je vylepšený přehrávač k dispozici")
	_legacy()
	_field03()
	_wallet()
	_recovery()
	_balance()
	_say("KARIÉRA: " + ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	var fa := FileAccess.open(scratch.path_join("report.txt"), FileAccess.WRITE)
	fa.store_string("\n".join(out))
	get_tree().quit(0 if fails == 0 else 1)

# Run every scenario under a newly-created directory. No test deletes a
# pre-existing file, even when re-run or interrupted.
var scratch := ""


func _account(tag: String) -> void:
	CaseSession.archive_path = scratch.path_join(tag+".archive.json")
	Career.path = scratch.path_join(tag+".profile.json")


func _put(path: String, data: Variant) -> void:
	var stream := FileAccess.open(path,FileAccess.WRITE)
	stream.store_string(data if data is String else JSON.stringify(data))
	stream.close()


func _legacy() -> void:
	_account("legacy")
	_put(Career.path,{"xp":320,"spent_credits":50,"equipment":{"prehravac":2},"pack_deck":false,"issued_tool":"camera"})
	var p := Career.load_profile()
	_expect(p.xp == 320 and p.coins == 270 and not Career.deck_packed(p) and p.issued_tool == "camera","R5 migration keeps the earlier purchase and packing")
	_expect(Career.load_profile().coins == 270 and FileAccess.file_exists(Career.path+".r5"),"migration credited exactly once and original is recoverable")
	_account("pending")
	_put(Career.path,{"xp":75})
	_put(CaseSession.archive_path,[{"status":"uzavřený","code":"legacy","run_id":"old","title":"A","result":{"reward":{"xp":45,"code":"legacy","solved":true}}}])
	p = Career.load_profile()
	_expect(p.coins == 120 and p.xp == 120 and p.claimed.has("old") and p.equipment.prehravac == 2 and Career.reconcile() == 0,"settle earlier award before conversion")
	_expect(Career.evaluate(p,_grade(), "legacy",0,true).coins == 0,"previously solved historical case not a fresh payout")


func _grade(who := "Správně doloženo", other := "Správně doloženo") -> Dictionary:
	return {"dims":[{"key":"who","state":who},{"key":"item","state":other}]}


func _wallet() -> void:
	_account("wallet")
	var p := Career.load_profile()
	var expected := [0,120,320,650,1000,1375,1775,2200]
	for level in range(1,expected.size()+1):
		var xp: int = expected[level-1]
		_expect(Career.threshold(level) == xp and Career.level_number(xp) == level and Career.level_number(xp-1) == maxi(1,level-1), "boundary · %d" % level)
	var bar := Career.progress({"xp":760})
	_expect(bar.current == 110 and bar.needed == 350 and bar.remaining == 240 and bar.level == 4,"760 XP")
	_expect(Career.progress({"xp":Career.MAX_XP}).remaining in range(1,601) and Career.threshold(20)-Career.threshold(19)==600,"large XP and capped curve")
	var code := "N116-AAAAA-A"
	var rw := Career.evaluate(p,_grade(),code,0,true)
	_expect(rw.xp == 150 and rw.coins == 40 and rw.level_after == 2,"Beginner receipt")
	_expect(Career.claim("test",rw).saved and not Career.claim("test",rw).new,"claim once")
	p = Career.load_profile()
	rw = Career.evaluate(p,_grade()," n116- AAAAA-a ",0,true)
	_expect(rw.xp == 0 and rw.coins == 0 and Career.claim("other-run",rw).saved,"normalized replay")
	_expect(Career.evaluate(p,_grade("Bez odpovědi","Bez odpovědi"),"empty",0,true).xp == 0,"empty report")
	_expect(Career.evaluate(p,_grade(),"practice",0,true,false).xp == 0,"practice")
	_expect(Career.evaluate(p,_grade("Chybný závěr","Bez odpovědi"),"wrong",0,false).xp == 0,"wrong with no work")
	var weak := Career.evaluate(p,_grade("Správně, chybí opora"),"upgrade",0,true)
	Career.claim("partial",weak)
	var improved := Career.evaluate(Career.load_profile(),_grade(),"upgrade",0,true)
	_expect(weak.xp+improved.xp == 150 and weak.coins+improved.coins == 40 and Career.claim("upgrade",improved).saved,"improved attempt earns only difference")
	_expect(Career.reserve_aid("hold","reference") and not Career.reserve_aid("hold","consult") and Career.credits(Career.load_profile()) == 65,"at most one service")
	_expect(not Career.buy_extra("tabs") and Career.release_aid("hold") and Career.buy_extra("tabs") and Career.buy_extra("tabs"),"reservation protected from purchase")
	_expect(Career.credits(Career.load_profile()) == 0 and Career.owns_extra(Career.load_profile(),"tabs"),"no duplicate permanent charge")
	_account("allfinishes")
	_put(Career.path,{"xp":4000})
	p = Career.load_profile()
	var hits := 0
	var left := 4000
	for tool: String in Career.TOOLS:
		for skin: String in Career.SKIN_PRICES:
			left -= int(Career.SKIN_PRICES[skin])
			if Career.buy_skin(tool,skin) and Career.buy_skin(tool,skin) and Career.equip_skin(tool,"default") and Career.equip_skin(tool,skin):
				var restored := Career.load_profile()
				if Career.active_skin(restored,tool)==skin and Career.credits(restored)==left:
					hits += 1
	_expect(hits == 40 and left == 1400,"32 finishes and 8 defaults, double-click and reload")
	_expect(not Career.save_profile(p),"stale save rejected")
	Career.apply_owned("brass")
	Career.equip_skin("torch","night")
	p = Career.load_profile()
	_expect(Career.active_skin(p,"torch")=="night" and Career.active_skin(p,"ls3")=="brass","independent active finishes")
	for aid: String in Career.AID_PRICES:
		var rid := "use-"+aid
		left -= int(Career.AID_PRICES[aid])
		_expect(Career.reserve_aid(rid,aid) and Career.use_aid(rid,aid) and Career.use_aid(rid,aid) and not Career.release_aid(rid) and Career.credits(Career.load_profile()) == left,"single debit · "+aid)
	_expect(Career.buy_extra("lamp") and Career.extra_active(Career.load_profile(),"lamp") and Career.set_extra("lamp",false) and not Career.extra_active(Career.load_profile(),"lamp"),"optional office finish")


func _recovery() -> void:
	_account("archive-recovery")
	var s: Dictionary = _solved_file("N121-AAAAF-A","open").to_dict()
	s["notes"] = {"x":"Číslo 25"}
	s["field_photos"] = [{"id":"test"}]
	_expect(CaseSession.archive_put(s,"rozpracovaný"), "archive commit")
	var arc := CaseSession.archive_path
	var backup := FileAccess.get_sha256(arc+".bak")
	_put(arc,"[")
	var data := CaseSession.archive()
	_expect(data.size()==1 and data[0].notes_by_id.x=="Číslo 25" and data[0].field_photos.size()==1,"recovered notes and photographs")
	_expect(CaseSession.archive_put(s,"rozpracovaný") and not CaseSession.archive_blocked, "clean commit after recovery")
	_put(arc,"[")
	_put(arc+".bak","{}")
	_expect(not CaseSession.archive_put(s,"rozpracovaný") and CaseSession.archive_blocked and FileAccess.get_file_as_string(arc)=="[","two damaged copies cannot become an empty archive")
	_account("profile-recovery")
	_put(Career.path,{"xp":420})
	Career.load_profile()
	_expect(Career.buy_skin("torch","night"),"paid finish committed")
	_put(Career.path,"{")
	backup = FileAccess.get_sha256(Career.path+".bak")
	_expect(Career.active_skin(Career.load_profile(),"torch")=="night" and FileAccess.get_sha256(Career.path+".bak")==backup,"bad primary never replaces a good backup")
	_put(Career.path+".bak","bad")
	_expect(not Career.buy_skin("torch","brass") and not Career.save_profile(Career.load_profile()) and FileAccess.get_file_as_string(Career.path) == "{","profile locked when recovery is impossible")
	_account("future")
	_put(Career.path,{"xp":1000,"account_version":99})
	_expect(Career.load_profile().get("read_only",false) and not Career.buy_skin("torch","night"),"unknown account version")
	_account("fault")
	_put(Career.path,{"xp":50})
	Career.load_profile()
	var old := FileAccess.get_sha256(Career.path)
	var barrier := ProjectSettings.globalize_path(Career.path+".tmp")
	DirAccess.make_dir_absolute(barrier)
	_expect(not Career.buy_skin("torch","night") and FileAccess.get_sha256(Career.path) == old and Career.credits(Career.load_profile()) == 50,"staging failure leaves funds intact")
	DirAccess.remove_absolute(barrier)
	_put(Career.path+".tmp","{")
	_expect(Career.buy_skin("torch","night") and Career.credits(Career.load_profile()) == 25,"retry after interrupted staging")
	_account("award-failure")
	_submit(_solved_file("N121-AAAAD-A","recover"), "N121-AAAAD-A", false)
	barrier = ProjectSettings.globalize_path(Career.path+".tmp")
	DirAccess.make_dir_absolute(barrier)
	_expect(Career.reconcile() == 0 and int(Career.load_profile().xp) == 0,"reconciliation never counts a failed write")
	DirAccess.remove_absolute(barrier)
	_expect(Career.reconcile() == 1 and Career.reconcile() == 0,"one receipt after retry")

## Compare the actual schedule over synthetic player choices. Durations in
## minutes need real people, here the horizontal axis is completed attempts.
func _balance() -> void:
	var report := ["scenario,attempts,xp,level,balance,average_available,first_finish_purchase"]
	for mode in ["beginner","careful","prepared","mistakes","returning","expert"]:
		_account("simulate-"+mode)
		if mode=="returning":
			_put(Career.path,{"xp":320,"spent_credits":50,"equipment":{"prehravac":2}})
		var p := Career.load_profile()
		var first := -1
		var sum := 0
		var valid := true
		for i in range(1,101):
			var grade := _grade()
			if mode == "mistakes":
				grade = _grade("Chybný závěr")
			if mode == "beginner" and i%3==0:
				grade = _grade("Správně, chybí opora")
			var fee := int(Career.AID_PRICES.reference)
			if mode == "prepared" and Career.credits(p) >= fee:
				Career._pay(p,"aid:test-%s" % i,fee,"Prepared reference")
			var raw := "trial-%d" % i
			var rw := Career.evaluate(p,grade,raw,(3 if mode=="expert" else 0),true)
			var receipt := Career._post(p,raw,rw)
			if first < 0 and Career.credits(p) >= Career.SKIN_PRICES.night:
				first = i
				Career._pay(p,"skin:torch:night",Career.SKIN_PRICES.night,"Night Shift")
			var free := Career.credits(p)
			valid = valid and receipt.new and free >= 0
			sum += free
			if i in [1,5,10,25,50,100]:
				report.append("%s,%d,%d,%d,%d,%.2f,%d" % [mode,i,p.xp,Career.level_number(p.xp),free,float(sum)/i,first])
		_expect(valid and Career.save_profile(p) and Career.load_profile().coins == p.coins,"100 simulated attempts · "+mode)
	_put(scratch.path_join("balance.csv"),"\n".join(report)+"\n")

func _field03() -> void:
	_account("field03")
	var p := Career.load_profile()
	var code := "N216-AAAAA-A"
	var part := Career.evaluate(p, _grade(Career.PROVED,"Chybný závěr"),code,0,false)
	_expect(not part.solved and part.xp == 70 and part.coins == 15,"1/2 is supported, not closed · %s/%s" % [part.xp,part.coins])
	var posted := Career.claim("part",part)
	_expect(posted.saved and posted.level_before == 1 and posted.level_after == 1,"receipt starts at Level 1")
	p = Career.load_profile()
	_expect(not p.completed_codes.has(code),"partial claim does not close file")
	var full := Career.evaluate(p,_grade(),code.to_lower(),0,false)
	_expect(full.solved and full.xp == 80 and full.coins == 25,"complete the same file · %s/%s" % [full.xp,full.coins])
	_expect(Career.claim("finish",full).saved and not Career.claim("finish",full).new,"exactly one payout")
	p = Career.load_profile()
	var again := Career.evaluate(p,_grade(),code,0,true)
	_expect(again.xp == 0 and again.coins == 0 and p.xp == 150 and p.coins == 40,"replay paid nothing")
	for tier in range(2,31):
		var at := Career.threshold(tier)
		for offset in [-1,0,1]:
			var progress := Career.progress({"xp":at+offset})
			_expect(progress.level == tier-int(offset < 0),"level %d offset %d" % [tier,offset])

	_expect(not Career.fit_part("glass",true,true),"level lock")
	_expect(not Career.fit_part("cue",true,true),"coin lock")
	_expect(Career.fit_part("stop",true,true,int(p.account_revision)),"purchase Angle stop")
	_expect(not Career.fit_part("stop",true,true,int(p.account_revision)),"refuse stale confirmation")
	_expect(Career.remember_angle(-12) and not Career.remember_angle(-25),"store valid angles only")
	_expect(Career.fit_part("stop",false) and Career.fit_part("stop",true),"refit free")
	p = Career.load_profile()
	_expect(p.coins==10 and p.adjustments.stop==-12 and Career.fitted(p,"stop"),"reload Angle stop · 10 coins")
	var damaged := _grade()
	damaged.dims.append(damaged.dims[0])
	_expect(Career.evaluate(p,damaged,code,0,false).is_empty(),"reject duplicate grade")
	var wrong := full.duplicate(true)
	wrong.proved.pop_back()
	_expect(not Career.reward_valid(wrong),"refuse mismatched proof")
	_account("parts")
	p = Career.load_profile()
	p.xp=8875
	Career._transaction(p,"qa",2500,"Isolated purchasing test")
	_expect(Career.save_profile(p) and Career.buy_skin("torch","brass"),"brass body")
	var left:=2405
	for id in Career.PARTS:
		left-=int(Career.PARTS[id][2])
		_expect(Career.fit_part(id,true,true) and not Career.fit_part(id,true,true),"one charge · "+id)
		_expect(Career.fit_part(id,false) and Career.fit_part(id,true) and Career.credits(Career.load_profile())==left,"refit · "+id)
	_expect(Career.active_skin(Career.load_profile(),"torch")=="brass","independent materials")
