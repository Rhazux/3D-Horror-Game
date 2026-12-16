class_name Career
extends RefCounted
## Local career and wallet. The durable archive stores the intended payout.
## A claim, its receipt, the XP, Coins and any releases share one commit.

const Store := preload("res://scripts/cases/career_store.gd")
const PATH := "user://profile.json"
const LEVELS := [[0, "Elév oddělení"], [120, "Vyšetřovatel"], [320, "Starší vyšetřovatel"], [650, "Vedoucí spisů"]]
const VERSION := 2
const RULES := 1
const MAX_XP := 9007199254700000
const DECK_PRICE := 0 # Retained for old UI fixtures. The upgrade now requires Level 2 only.
const TOOLS := ["torch","sample","print","camera","tweezers","lift_tape","ap2","ls3"]
const SKIN_PRICES := {"default":0,"night":25,"rescue":55,"brass":95,"blackwood":150}
const AID_PRICES := {"reference":15,"priority":20,"cross":15,"consult":10}
const EXTRA_PRICES := {"tabs":80,"folder":40,"case":75,"plaque":95,"lamp":150,"cabinet":240}
const XP := {"analysis":15,"proved":100,"unproved":35,"effort":5,"other":10,"first":25}
const COINS := {"proved":[25,35,45,55],"other":5,"other_max":15,"full":10,"effort":5}
const PROVED := "Správně doloženo"
static var path := DataDir.p("profile.json")
static var last_error := ""


static func _bad(message: String) -> bool:
	last_error = message
	return false


static func _code(value: String) -> String:
	return value.strip_edges().to_upper().replace(" ", "")


static func _valid(p: Dictionary) -> bool:
	if p.has("schema") and p.schema != 1:
		return false
	if not Store._whole(p.get("xp")) or int(p.xp) > MAX_XP or not Store._whole(p.get("spent_credits",0)):
		return false
	if not p.get("extra_enabled",{}) is Dictionary or not p.get("history", []) is Array or not p.get("pack_deck",true) is bool:
		return false
	for k in ["claimed","completed_codes","equipment"]:
		if not p.get(k, {}) is Dictionary:
			return false
	if not Store._whole(p.get("equipment",{}).get("prehravac",1)):
		return false
	if not p.has("account_version"):
		return not p.has("ledger") and not p.has("coins") and not p.has("account_revision")
	if p.account_version != VERSION or not Store._whole(p.get("coins")) or not Store._whole(p.get("account_revision")):
		return false
	for k in ["ledger","best","owned_skins","equipped","extras","aids"]:
		if not p.get(k) is Dictionary:
			return false
	var check := 0
	for event: Variant in p.ledger.values():
		if not event is Dictionary or not Store._whole(event.get("in")) or not Store._whole(event.get("out")) or event.get("rules") != RULES:
			return false
		check += int(event["in"]) - int(event["out"])
	if check != int(p.coins) or not p.ledger.has("migration"):
		return false
	for pair: Variant in p.best.values():
		if not pair is Dictionary or not Store._whole(pair.get("xp")) or not Store._whole(pair.get("coins")):
			return false
	for tool: String in p.owned_skins:
		if not p.owned_skins[tool] is Dictionary:
			return false
	for tool: String in p.equipped:
		if not p.equipped[tool] is String:
			return false
	for entry: Variant in p.aids.values():
		if not entry is Dictionary or not entry.get("id","") in AID_PRICES or not entry.get("status","") in ["reserved","used"]:
			return false
		if not Store._whole(entry.get("cost")):
			return false
	return _reserved(p) <= check


static func _transaction(p: Dictionary, id: String, delta: int, reason: String) -> void:
	p.coins = int(p.coins) + delta
	p.ledger[id] = {"rules":RULES,"reason":reason,"in":maxi(0,delta),"out":maxi(0,-delta),
		"balance":p.coins,"date":Time.get_datetime_string_from_system(false,true)}


static func _legacy(p: Dictionary, archive: Array) -> void:
	for key in ["equipment","completed_codes","claimed"]:
		if not p.has(key):
			p[key] = {}
	if not p.has("history"):
		p.history = []
	p.xp = int(p.get("xp",0))
	p.equipment.prehravac = maxi(int(p.equipment.get("prehravac",1)),1)
	# Claims predating wallet v2 used the credit rule. Settle them before
	# computing a single opening balance, even after an interrupted migration.
	for item: Dictionary in archive:
		var rid := String(item.get("run_id",""))
		var rw: Dictionary = item.get("result",{}).get("reward",{})
		if rid.is_empty() or rw.is_empty() or rw.has("rules") or p.claimed.has(rid):
			continue
		var amount := int(rw.get("xp",0))
		var code := _code(String(rw.get("code",item.get("code",""))))
		p.xp += amount
		p.claimed[rid] = {"xp":amount, "code":code, "legacy":true}
		if rw.get("solved",false):
			p.completed_codes[code] = true
		p.history.push_front({"run_id":rid, "xp":amount, "code":code})
	if p.xp >= 120:
		p.equipment.prehravac = maxi(2,int(p.equipment.prehravac))
	p.merge({"account_version":VERSION, "account_revision":0, "ledger":{}, "best":{}, "owned_skins":{},
		"equipped":{}, "coins":0, "extras":{}, "aids":{}},true)
	for old: Variant in p.claimed.values():
		if old is Dictionary and old.has("code") and Store._whole(old.get("xp")):
			var code := _code(str(old.code))
			if not code.is_empty():
				var prev: Dictionary = p.best.get(code, {"xp":0, "coins":0})
				# Credits earned by this old result were already converted.
				prev.xp = int(prev.xp) + int(old.xp)
				prev.coins = prev.xp
				p.best[code] = prev
	_transaction(p, "migration", maxi(0,int(p.xp)-int(p.get("spent_credits",0))), "Opening balance from earlier credits")


static func load_profile() -> Dictionary:
	var record := Store.read(path,false,_valid)
	last_error = Store.last_error
	var p: Dictionary = record.get("data",{})
	if record.state not in ["new","valid"]:
		_legacy(p,[])
		p.read_only = true
		return p
	if not p.has("account_version"):
		var archive := CaseSession.archive()
		_legacy(p,archive)
		if CaseSession.archive_blocked:
			last_error = CaseSession.last_error
			p.read_only = true
		elif record.state == "valid" or not p.claimed.is_empty():
			if not save_profile(p):
				p.read_only = true
	elif record.revision != p.account_revision:
		p.read_only = true
		last_error = "Profile revision mismatch. Keep both copies for recovery."
	return p


static func save_profile(p: Dictionary) -> bool:
	if p.get("read_only",false):
		return _bad("The profile is read-only. Check the original file and its backup.")
	if not p.has("account_version"):
		if not _valid(p):
			return _bad("Cannot import this profile. Keep the original file for recovery.")
		var archive := CaseSession.archive()
		if CaseSession.archive_blocked:
			return _bad(CaseSession.last_error)
		_legacy(p,archive)
	var previous := int(p.account_revision)
	p.account_revision = previous + 1
	var ok := Store.commit(path,p,false,_valid,previous)
	last_error = Store.last_error
	if not ok:
		p.account_revision = previous
	return ok


## level_of remains the four original, zero-based rank translation keys.
static func level_of(xp: int) -> int:
	for i in range(LEVELS.size()-1,0,-1):
		if xp >= int(LEVELS[i][0]):
			return i
	return 0


static func level_name(xp: int) -> String:
	return LEVELS[level_of(xp)][1]


static func threshold(level: int) -> int:
	if level <= 4:
		return int(LEVELS[maxi(0,level-1)][0])
	var n := mini(10,level - 4)
	return 650 + 350 * n + 25 * n * (n-1) / 2 + 600 * maxi(0,level - 14)


static func level_number(xp: int) -> int:
	if xp < 650:
		return level_of(xp)+1
	var level := 4
	while level < 14 and xp >= threshold(level+1):
		level += 1
	return level + maxi(0,mini(MAX_XP,xp) - threshold(level)) / 600


static func next_at(xp: int) -> int:
	return threshold(level_number(xp)+1)


static func progress(p: Dictionary) -> Dictionary:
	var xp := clampi(int(p.get("xp",0)),0,MAX_XP)
	var level := level_number(xp)
	var start := threshold(level)
	var next := threshold(level+1)
	var rank := String(TranslationServer.translate("career.rank.%d" % level_of(xp)))
	if rank.begins_with("career.rank."):
		rank = ["Cadet","Investigator","Senior Investigator","Chief Investigator"][level_of(xp)]
	if level >= 20:
		rank = "County Superintendent"
	elif level >= 12:
		rank = "Division Superintendent"
	elif level >= 8:
		rank = "Case Supervisor"
	return {"level":level, "xp":xp, "rank":rank,"current":xp-start, "needed":next-start,
		"remaining":next-xp,"ratio":float(xp-start)/(next-start)}


static func player_upgraded() -> bool:
	return int(load_profile().equipment.get("prehravac", 1)) >= 2


static func deck_packed(profile: Dictionary) -> bool:
	return int(profile.equipment.get("prehravac",1)) >= 2 and profile.get("pack_deck",true)


static func purchase_deck() -> bool:
	return player_upgraded()


static func _reserved(p: Dictionary) -> int:
	var held := 0
	for aid: Dictionary in p.get("aids",{}).values():
		if aid.status == "reserved":
			held += int(aid.cost)
	return held


static func credits(p: Dictionary) -> int:
	return maxi(0,int(p.get("coins",int(p.xp)-int(p.get("spent_credits",0))))-_reserved(p))


static func skin_owned(p: Dictionary, tool: String, skin: String) -> bool:
	if tool not in TOOLS or skin not in SKIN_PRICES:
		return false
	return skin == "default" or p.get("owned_skins",{}).get(tool,{}).get(skin,false)


static func active_skin(p: Dictionary, tool: String) -> String:
	var id := String(p.get("equipped",{}).get(tool,"default"))
	return id if skin_owned(p,tool,id) else "default"


static func _pay(p: Dictionary, id: String, cost: int, reason: String) -> bool:
	if p.get("read_only",false):
		return false
	if cost < 0 or credits(p) < cost:
		return _bad("Not enough available Coins. Check any reservations on open files.")
	if p.ledger.has(id):
		return _bad("This transaction was already recorded.")
	_transaction(p, id, -cost, reason)
	return true


static func buy_skin(tool: String, skin: String) -> bool:
	var p := load_profile()
	if tool not in TOOLS or skin not in SKIN_PRICES:
		return _bad("Unknown equipment or finish.")
	if skin_owned(p,tool,skin):
		return equip_skin(tool,skin)
	if not _pay(p, "skin:%s:%s" % [tool,skin], SKIN_PRICES[skin], "Equipment finish · %s · %s" % [tool,skin]):
		return false
	if not p.owned_skins.has(tool):
		p.owned_skins[tool] = {}
	p.owned_skins[tool][skin] = true
	p.equipped[tool] = skin
	return save_profile(p)


static func equip_skin(tool: String, skin: String) -> bool:
	var p := load_profile()
	if not skin_owned(p,tool,skin):
		return _bad("You do not own this finish.")
	if active_skin(p,tool) == skin:
		return not p.get("read_only",false)
	p.equipped[tool] = skin
	return save_profile(p)


static func apply_owned(skin: String) -> bool:
	var p := load_profile()
	if skin not in SKIN_PRICES:
		return _bad("Unknown finish.")
	var changed := false
	for tool: String in TOOLS:
		if skin_owned(p,tool,skin) and active_skin(p,tool) != skin:
			p.equipped[tool] = skin
			changed = true
	return save_profile(p) if changed else not p.get("read_only",false)


static func owns_extra(p: Dictionary, id: String) -> bool:
	return id in EXTRA_PRICES and p.get("extras",{}).get(id,false)


static func buy_extra(id: String) -> bool:
	var p := load_profile()
	if owns_extra(p,id):
		return true
	if id not in EXTRA_PRICES:
		return _bad("Unknown desk item.")
	if not _pay(p,"extra:"+id,EXTRA_PRICES[id],"Permanent office option · "+id):
		return false
	p.extras[id] = true
	return save_profile(p)


static func extra_active(p: Dictionary, id: String) -> bool:
	return owns_extra(p,id) and (id == "tabs" or p.get("extra_enabled",{}).get(id,true))


static func set_extra(id: String, enabled: bool) -> bool:
	var p := load_profile()
	if id == "tabs" or not owns_extra(p,id):
		return _bad("Choose an owned office finish.")
	if not p.has("extra_enabled"):
		p.extra_enabled = {}
	p.extra_enabled[id] = enabled
	return save_profile(p)


static func aid_state(p: Dictionary, run_id: String) -> Dictionary:
	return p.get("aids",{}).get(run_id,{}).duplicate()


static func reserve_aid(run_id: String, aid: String) -> bool:
	if run_id.is_empty() or aid not in AID_PRICES:
		return _bad("Choose an available service for this file.")
	var p := load_profile()
	if p.claimed.has(run_id):
		return _bad("The file is already closed.")
	if p.aids.has(run_id):
		return p.aids[run_id].id == aid or _bad("There is already a service on this file.")
	if credits(p) < int(AID_PRICES[aid]):
		return _bad("Not enough available Coins.")
	p.aids[run_id] = {"id":aid,"cost":AID_PRICES[aid],"status":"reserved"}
	return save_profile(p)


static func use_aid(run_id: String, aid: String) -> bool:
	var p := load_profile()
	var item: Dictionary = p.aids.get(run_id,{})
	if item.get("id","") != aid or aid not in AID_PRICES or p.claimed.has(run_id):
		return _bad("This service is not reserved on the open file.")
	if item.status == "used":
		return true
	# State change releases the hold and records the effect in the same commit.
	# Replay this receipt, without a new debit, if the case save was interrupted.
	item.status = "used"
	if not _pay(p,"aid:"+run_id,int(item.cost),"Case preparation · "+aid):
		return false
	return save_profile(p)


static func release_aid(run_id: String) -> bool:
	var p := load_profile()
	if not p.aids.has(run_id):
		return not p.get("read_only",false)
	if p.aids[run_id].status == "used":
		return _bad("The service has already been used.")
	p.aids.erase(run_id)
	return save_profile(p)

static func _sum(rows: Array) -> int:
	var total := 0
	for row: Array in rows:
		total += int(row[1])
	return total


static func _top_up(rows: Array, previous: int, amount: int) -> Array:
	if previous == 0:
		return rows
	return [["Improved result · difference above your previous award", amount]] if amount > 0 else []


static func compute(result: Dictionary, file, code: String) -> Dictionary:
	var p := load_profile()
	var lab: bool = not file.lab_results.is_empty() or not file.analysed.is_empty()
	var mode := str(file.c.get("field_mode","cold"))
	var eligible: bool = not mode in ["practice","training","tutorial"] and not file.c.get("training",false) and not file.c.has("error")
	var award := evaluate(p,result,code,int(file.c.get("diff",file.c.get("level",0))),lab,eligible)
	award.run_id = file.run_id
	return award


## Pure schedule. A justified answer is itself evidence of a useful step.
## Typing into a note, pinning a heading or recollecting a record is not.
static func evaluate(p: Dictionary, result: Dictionary, raw: String, difficulty: int, lab: bool, eligible: bool = true) -> Dictionary:
	var code := _code(raw)
	var xp_lines := []
	var coin_lines := []
	var seen := {}
	var who := ""
	var others := 0
	var answered := false
	for dim: Dictionary in result.get("dims",[]):
		var key := str(dim.get("key",""))
		var state := str(dim.get("state",""))
		if key.is_empty() or seen.has(key):
			eligible = false
			continue
		seen[key] = true
		if key == "who":
			who = state
		elif state == PROVED:
			others += 1
		if state in [PROVED, "Správně, chybí opora", "Chybný závěr"]:
			answered = true
	var worked := lab or others > 0 or who == PROVED
	eligible = eligible and answered and not code.is_empty() and difficulty >= 0 and difficulty < 4
	var prior: Dictionary = p.best.get(code,{"xp":0, "coins":0})
	var first: bool = not p.completed_codes.has(code)
	if eligible:
		if worked:
			xp_lines.append(["First analysis or supported conclusion",XP.analysis])
		match who:
			PROVED:
				xp_lines.append(["Supported accusation",XP.proved])
				coin_lines.append(["Supported accusation",COINS.proved[difficulty]])
			"Správně, chybí opora":
				if worked:
					xp_lines.append(["Correct person, insufficient support",XP.unproved])
					coin_lines.append(["Investigation work",COINS.effort])
			"Chybný závěr":
				if worked:
					xp_lines.append(["Investigation work",XP.effort])
				if others > 0:
					coin_lines.append(["Independent finding",COINS.effort])
		if others > 0:
			xp_lines.append(["Other supported answers · %d" % others,XP.other*others])
		if who == PROVED:
			if first:
				xp_lines.append(["First supported accusation for this file",XP.first])
			if others:
				coin_lines.append(["Other supported answers",mini(COINS.other_max,COINS.other*others)])
			if others+1 == seen.size():
				coin_lines.append(["All answers supported",COINS.full])
	# Keep the original one-time bonus in BOTH sides of a replay comparison.
	var target_xp := _sum(xp_lines) + (XP.first if who == PROVED and not first and eligible else 0)
	var target_coins := _sum(coin_lines)
	var xp := maxi(0,target_xp-int(prior.xp))
	var coins := maxi(0,target_coins-int(prior.coins))
	var before := int(p.xp)
	return {"rules":RULES, "code":code,"eligible":eligible,"solved":eligible and who == PROVED,
		"xp":xp,"coins":coins,"reasons":_top_up(xp_lines,int(prior.xp),xp),
		"coin_reasons":_top_up(coin_lines,int(prior.coins),coins),
		"xp_before":before,"xp_after":before+xp,"level_before":level_number(before),"level_after":level_number(before+xp),
		"coins_before":int(p.coins),"coins_after":int(p.coins)+coins,
		"target_xp":target_xp,"target_coins":target_coins}


static func _post(p: Dictionary, run_id: String, reward: Dictionary) -> Dictionary:
	var before := int(p.xp)
	var balance := int(p.coins)
	var cr := {"new":false,"saved":false,"xp_before":before,"xp_after":before,"level_before":level_of(before),
		"level_after":level_of(before),"coins_before":balance,"coins_after":balance,"unlocked":[]}
	if p.get("read_only",false) or run_id.is_empty() or reward.get("run_id",run_id) != run_id or not reward_valid(reward):
		return cr
	if p.claimed.has(run_id):
		cr.saved = true
		return cr
	var code := _code(str(reward.get("code","")))
	var legacy := not reward.has("rules")
	var prior: Dictionary = p.best.get(code,{"xp":0,"coins":0})
	var xp := int(reward.xp)
	var coins := 0
	if not legacy:
		xp = mini(xp,maxi(0,int(reward.target_xp)-int(prior.xp)))
		coins = mini(int(reward.coins),maxi(0,int(reward.target_coins)-int(prior.coins)))
	if before + xp > MAX_XP:
		_bad("Profile XP exceeds the supported range. The award remains in the archive.")
		return cr
	var after := before + xp
	p.xp = after
	var receipt := {"xp":xp, "code":code, "coins":coins, "at":Time.get_datetime_string_from_system(false,true),
		"xp_before":before,"xp_after":after,"level_before":level_number(before),"level_after":level_number(after),
		"coins_before":balance,"coins_after":balance+coins}
	p.claimed[run_id] = receipt
	p.best[code] = {"xp":int(prior.xp)+xp, "coins":int(prior.coins)+coins}
	if reward.get("solved",false):
		p.completed_codes[code] = true
	if after >= 120 and int(p.equipment.get("prehravac",1)) < 2:
		p.equipment.prehravac = 2
		cr.unlocked.append("AP-2 upgrade · compare two recordings and loop a section.")
	p.history.push_front({"run_id":run_id,"xp":xp,"coins":coins,"code":code})
	if p.history.size() > 40:
		p.history.resize(40)
	p.aids.erase(run_id)
	_transaction(p,"award:"+run_id,coins,"Case "+code)
	cr.new = true
	cr.xp_after = after
	cr.level_after = level_of(after)
	cr.coins_after = int(p.coins)
	return cr


static func reward_valid(reward: Dictionary) -> bool:
	if not Store._whole(reward.get("xp")) or not reward.get("code","") is String or not reward.get("solved",false) is bool:
		return false
	if not reward.has("rules"):
		return true
	if reward.rules != RULES or not reward.get("eligible") is bool:
		return false
	for key in ["coins","target_xp","target_coins"]:
		if not Store._whole(reward.get(key)):
			return false
	return reward.eligible or (int(reward.xp) == 0 and int(reward.coins) == 0)


static func claim(run_id: String, reward: Dictionary) -> Dictionary:
	var p := load_profile()
	var cr := _post(p,run_id,reward)
	if cr.new:
		cr.saved = save_profile(p)
		if not cr.saved:
			cr.new = false
			cr.unlocked = []
			cr.xp_after = cr.xp_before
			cr.level_after = cr.level_before
			cr.coins_after = cr.coins_before
	return cr


## Apply missed awards oldest first, and count only durable, new receipts.
static func reconcile() -> int:
	var items := CaseSession.archive()
	if CaseSession.archive_blocked:
		last_error = CaseSession.last_error
		return 0
	var p := load_profile()
	if p.get("read_only",false):
		return 0
	var count := 0
	items.reverse()
	for item: Dictionary in items:
		var rw: Dictionary = item.get("result",{}).get("reward",{})
		var rid := String(item.get("run_id",""))
		if rw.is_empty() or rid.is_empty() or p.claimed.has(rid):
			continue
		var receipt := _post(p,rid,rw)
		if receipt.new:
			count += 1
	if count > 0 and save_profile(p):
		return count
	return 0
