extends SceneTree
## Run against a fresh, explicit --data-dir, then repeat with --restart.

func _initialize() -> void:
	run.call_deferred()


func _check(ok: bool, message: String) -> bool:
	if not ok:
		printerr("Purchase test failed · ",message)
		quit(2)
	return ok


func run() -> void:
	if not Array(OS.get_cmdline_user_args()).any(func(arg: String): return arg.begins_with("--data-dir=")):
		printerr("An isolated --data-dir is required.")
		quit(3)
		return
	var career = load("res://scripts/cases/career.gd")
	var p: Dictionary = career.load_profile()
	if "--restart" in OS.get_cmdline_user_args():
		if not _check(career.credits(p) == 15 and int(p.xp) == 150 and not career.deck_packed(p),"state after restart"):
			return
		if not _check(career.active_skin(p,"torch") == "night" and p.issued_tool == "print","equipped finish after restart"):
			return
		if not _check(career.equip_skin("torch","default") and career.equip_skin("torch","night") and career.credits(career.load_profile()) == 15,"free switch"):
			return
		print("RESTART PASS · Night Shift, 15 Coins, 150 XP and packed tool restored")
		quit()
		return
	if not _check(p.account_revision == 0 and not career.purchase_deck() and not career.buy_skin("torch","night"),"fresh account required"):
		return
	var grade := {"dims":[{"key":"who","state":"Správně doloženo"},{"key":"item","state":"Správně doloženo"}]}
	var award: Dictionary = career.evaluate(p,grade,"N116-AAAAF-A",0,true)
	if not _check(award.xp == 150 and award.coins == 40 and career.claim("fixture",award).saved,"first award"):
		return
	if not _check(career.player_upgraded() and career.buy_skin("torch","night") and career.buy_skin("torch","night"),"upgrade and double click"):
		return
	if not _check(career.credits(career.load_profile()) == 15 and career.reserve_aid("next","reference") and career.credits(career.load_profile()) == 0,"hold"):
		return
	if not _check(career.release_aid("next") and career.credits(career.load_profile()) == 15,"release"):
		return
	p = career.load_profile()
	p.issued_tool = "print"
	p.pack_deck = false
	if not _check(career.save_profile(p),"packing"):
		return
	print("PURCHASE PASS · 40 Coins earned, 25 spent once, 15 held and released")
	quit()
