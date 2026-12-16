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
const LEGACY_XP := {"analysis":15,"proved":100,"unproved":35,"effort":5,"other":10,"first":25}
const LEGACY_COINS := {"proved":[25,35,45,55],"other":5,"other_max":15,"full":10,"effort":5}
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
	for key in ["schedules","closures","historical","accessories","active_parts","adjustments"]:
		if not p.get(key,{}) is Dictionary:return false
	if not p.get("letters",{}) is Dictionary:return false
	for id in p.get("letters",{}):
		var state:Variant=p.letters[id]
		if not state is Dictionary or not state.get("done",false) is bool:return false
		if id=="night":
			if not state.get("order") is Array or state.order.size()>4 or not state.get("swap") is String:return false
		elif not state.get("run") is String or not Store._whole(state.get("page")) or state.page>1 or not Store._whole(state.get("seen")) or state.seen>3 or not state.has("answer"):return false
	if p.has("photo_key") and (not p.photo_key is String or p.photo_key.length()!=32 or not p.photo_key.is_valid_hex_number(false)):return false
	for key in ["accessories","active_parts"]:
		for part in p.get(key,{}):
			if part not in PARTS or not p[key][part] is bool:return false
			if key == "active_parts" and p[key][part] and not p.get("accessories",{}).get(part,false):return false
	var stop: Variant = p.get("adjustments",{}).get("stop",0)
	if typeof(stop) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(float(stop)) or stop != int(stop) or absi(int(stop))>24:return false
	for version in p.get("schedules",{}).values():
		if version != TARIFF:return false
	for item in p.get("closures",{}).values():
		if not item is Dictionary or not item.get("run_id") is String:return false
	for item in p.get("historical",{}).values():
		if not item is Dictionary or not item.get("proved") is Array:return false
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
		if entry.has("effect"):
			if not entry.effect is Dictionary or entry.effect.get("version")!=1 or not entry.effect.get("body") is String or not entry.effect.get("pair",[]) is Array:return false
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
	if not p.has("closures") and not p.get("read_only",false):
		var history := CaseSession.archive()
		if CaseSession.archive_blocked:
			p.read_only = true
			last_error = CaseSession.last_error
		else:
			_migrate_evidence(p,history)
			if record.state == "valid" and not save_profile(p):p.read_only = true
	for k in ["schedules","closures","historical","accessories","active_parts","adjustments"]:
		if not p.has(k):p[k] = {}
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


static func use_aid(run_id: String, aid: String, effect:Dictionary={}) -> bool:
	var p := load_profile()
	var item: Dictionary = p.aids.get(run_id,{})
	if item.get("id","") != aid or aid not in AID_PRICES or p.claimed.has(run_id):
		return _bad("This service is not reserved on the open file.")
	if item.status == "used":
		return true
	# State change releases the hold and records the effect in the same commit.
	# Replay this receipt, without a new debit, if the case save was interrupted.
	item.status = "used"
	if not effect.is_empty():item.effect=effect.duplicate(true)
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


## Wallet event format stays at 1. The proof schedule is independently versioned.
const TARIFF := 2
const FULL_XP := [65,105,160,225]
const FULL_COINS := [20,30,45,65]
const VALID_STATES := [PROVED,"Správně, chybí opora","Chybný závěr","Bez odpovědi"]


static func _proof(rows: Variant, expected: Array) -> Dictionary:
	if not rows is Array or rows.size() != expected.size() or expected.size() < 2 or not expected.has("who"):
		return {}
	var by_key := {}
	for row in rows:
		if not row is Dictionary or not row.get("key") is String or not row.get("state") in VALID_STATES:
			return {}
		var key: String = row.key
		if key.is_empty() or by_key.has(key) or not key in expected or (row.get("blanket",false) and row.state == PROVED):
			return {}
		by_key[key] = row.state
	var proved := []
	var guess := false
	for key in expected:
		if not key is String or not by_key.has(key):
			return {}
		var state: String = by_key[key]
		by_key.erase(key)
		if state == PROVED:
			proved.append(key)
		elif state == VALID_STATES[1]:
			guess = true
	return {"proved":proved,"guess":guess}


static func _schedule(expected: Array, proved: Array, difficulty: int, eligible: bool) -> Dictionary:
	if difficulty < 0 or difficulty > 3 or expected.size() < 2 or not expected.has("who"):
		return {}
	var keys := {}
	for k in expected:
		if not k is String or k.is_empty() or keys.has(k):
			return {}
		keys[k] = true
	for k in proved:
		if not k is String or not keys.erase(k):
			return {}
	var full := keys.is_empty()
	var who := proved.has("who")
	var n := proved.size()-int(who)
	var xp_lines := []
	var coin_lines := []
	if eligible and not proved.is_empty():
		xp_lines.append(["First supported finding",10])
		if who:
			xp_lines.append(["Supported accusation",60])
			coin_lines.append(["Supported accusation",15])
		if n:
			xp_lines.append(["Other supported answers · %d" % n,15*n])
			coin_lines.append(["Independent findings",5*n if who else 5])
		if full:
			xp_lines.append(["Complete file · including difficulty",FULL_XP[difficulty]])
			coin_lines.append(["Complete file · including difficulty",FULL_COINS[difficulty]])
	return {"full":full,"xp":_sum(xp_lines),"coins":_sum(coin_lines),"xp_lines":xp_lines,"coin_lines":coin_lines}


static func compute(result: Dictionary, file, code: String) -> Dictionary:
	var mode := str(file.c.get("field_mode","cold"))
	var eligible: bool = not mode in ["practice","training","tutorial"] and not file.c.get("training",false) and not file.c.has("error")
	var expected: Array = file.dims()
	if _code(code) != _code(str(file.c.get("code",""))):
		return {}
	# Rebuild from the player's actual draft, including the blanket-citation downgrade.
	var checked: Dictionary = file.grade()
	var proof := _proof(checked.get("dims"),expected)
	if proof.is_empty():
		return {}
	if result.get("dims") != checked.dims or result.get("solved") != checked.solved or result.get("ok") != checked.ok:
		result.merge(checked,true)
	var award := evaluate(load_profile(),checked,code,int(file.c.get("diff",file.c.get("level",0))),false,eligible,expected)
	if award.is_empty():
		return {}
	award.run_id = file.run_id
	return award


static func evaluate(p: Dictionary, result: Dictionary, raw: String, difficulty: int, _lab: bool, eligible: bool = true, expected: Array = ["who","item"]) -> Dictionary:
	var code := _code(raw)
	var proof := _proof(result.get("dims"),expected)
	if proof.is_empty() or code.is_empty():
		return {}
	var schedule := _schedule(expected,proof.proved,difficulty,eligible)
	if schedule.is_empty():
		return {}
	var before := int(p.xp)
	var prior: Dictionary = p.best.get(code,{"xp":0, "coins":0})
	var xp := maxi(0,schedule.xp-int(prior.xp))
	var coins := maxi(0,schedule.coins-int(prior.coins))
	var state := "submitted"
	if schedule.full: state = "complete"
	elif "who" in proof.proved: state = "accusation"
	elif not proof.proved.is_empty(): state = "finding"
	elif proof.guess: state = "guess"
	var rw := {"rules":TARIFF,"code":code,"eligible":eligible,"solved":eligible and schedule.full,
		"full":schedule.full,"assessment":state,"expected":expected.duplicate(),"proved":proof.proved,
		"difficulty":difficulty,"xp":xp,"coins":coins,"reasons":_top_up(schedule.xp_lines,int(prior.xp),xp),
		"coin_reasons":_top_up(schedule.coin_lines,int(prior.coins),coins),
		"xp_before":before,"xp_after":before+xp,"level_before":level_number(before),"level_after":level_number(before+xp),
		"coins_before":int(p.coins),"coins_after":int(p.coins)+coins,
		"target_xp":schedule.xp,"target_coins":schedule.coins}
	if _frozen(p,code,rw):
		rw.xp = 0
		rw.coins = 0
		rw.xp_after = before
		rw.level_after = rw.level_before
		rw.coins_after = rw.coins_before
		rw.reasons = []
		rw.coin_reasons = []
	return rw


static func _frozen(p: Dictionary, code: String, rw: Dictionary) -> bool:
	if p.get("closures",{}).has(code):return true
	if not p.get("historical",{}).has(code):return false
	var old: Dictionary = p.historical[code]
	if old.get("full",false):return true
	if not rw.get("full",false):
		for answer in rw.get("proved",[]):
			if not answer in old.get("proved",[]):return false
		return true
	return false


static func _migrate_evidence(p: Dictionary, items: Array) -> void:
	# A legacy 'completed_codes' entry may mean the person alone. Never infer closure from it.
	p.closures = {}
	p.historical = {}
	for raw in p.completed_codes:
		if raw is String:
			p.historical[_code(raw)] = {"proved":["who"]}
	for item: Dictionary in items:
		var result: Dictionary = item.get("result",{})
		var rw: Dictionary = result.get("reward",{})
		var code := _code(item.code)
		if item.status != "uzavřený" or code.is_empty() or rw.get("rules",0) == TARIFF or not rw.get("eligible",true):
			continue
		if item.get("field_mode","") in ["practice","tutorial","training"] or not result.has("dims"):
			continue
		var expected := []
		if code.begins_with("N"):
			var original: Dictionary = preload("res://scripts/cases/nc_generator.gd").from_code(code)
			if not original.has("error") and original.get("code") == code:
				expected = original.get("questions",[])
		elif code.begins_with("S"):
			expected = ["who","place","window","dispute"]
		var proof := _proof(result.dims,expected)
		if proof.is_empty():continue
		var old: Dictionary = p.historical.get(code,{"proved":[]})
		for k in proof.proved:
			if not k in old.proved:old.proved.append(k)
		if proof.proved.size() == expected.size() and result.get("solved",false) and result.get("ok") == expected.size():
			old.full = true
			p.closures[code] = {"run_id":item.get("run_id",""),"historical":true}
		p.historical[code] = old


static func pin_schedule(run_id: String, raw: String) -> bool:
	var p := load_profile()
	var code := _code(raw)
	if code.is_empty() or run_id.is_empty() or p.get("read_only",false):return false
	if p.schedules.has(code):return p.schedules[code] == TARIFF
	p.schedules[code] = TARIFF
	return save_profile(p)


static func _post(p: Dictionary, run_id: String, reward: Dictionary) -> Dictionary:
	var before := int(p.xp)
	var balance := int(p.coins)
	var cr := {"new":false,"saved":false,"xp_before":before,"xp_after":before,"level_before":level_number(before),
		"level_after":level_number(before),"coins_before":balance,"coins_after":balance,"unlocked":[]}
	if p.get("read_only",false) or run_id.is_empty() or reward.get("run_id",run_id) != run_id or not reward_valid(reward):
		return cr
	if p.claimed.has(run_id):
		var stored: Variant = p.claimed[run_id]
		if stored is Dictionary:
			if _code(str(stored.get("code",reward.code))) != _code(reward.code):return cr
			cr.merge(stored,true)
			cr.new = false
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
	var modern: bool = reward.get("rules",0) == TARIFF
	if modern:
		xp = maxi(0,int(reward.target_xp)-int(prior.xp))
		coins = maxi(0,int(reward.target_coins)-int(prior.coins))
		if _frozen(p,code,reward):
			xp = 0
			coins = 0
	if before + xp > MAX_XP:
		_bad("Profile XP exceeds the supported range. The award remains in the archive.")
		return cr
	var after := before + xp
	p.xp = after
	var receipt := {"xp":xp, "code":code, "coins":coins, "at":Time.get_datetime_string_from_system(false,true),
		"xp_before":before,"xp_after":after,"level_before":level_number(before),"level_after":level_number(after),
		"coins_before":balance,"coins_after":balance+coins}
	for lv in range(level_number(before)+1,level_number(after)+1):
		if lv <= 30 or lv%5 == 0:cr.unlocked.append("Level %d · %s" % [lv,milestone(lv)])
	var first_closure: bool = modern and reward.solved and not p.closures.has(code)
	if first_closure:
		p.closures[code] = {"run_id":run_id,"at":receipt.at,"ordinal":p.closures.size()+1}
	var service: Dictionary = p.aids.get(run_id,{})
	receipt.service_cost = int(service.get("cost",0)) if service.get("status","") == "used" else 0
	receipt.first_closure = first_closure
	receipt.rules = reward.get("rules",0)
	receipt.top_up = (int(prior.xp)>0 or int(prior.coins)>0) and (xp>0 or coins>0)
	receipt.assessment = reward.get("assessment","historical")
	receipt.unlocked = cr.unlocked
	p.claimed[run_id] = receipt
	p.best[code] = {"xp":int(prior.xp)+xp, "coins":int(prior.coins)+coins}
	if reward.get("solved",false):
		p.completed_codes[code] = true
	if after >= 120 and int(p.equipment.get("prehravac",1)) < 2:
		p.equipment.prehravac = 2
		if before >= 120:cr.unlocked.append("AP-2 upgrade · compare two recordings and loop a section.")
	p.history.push_front({"run_id":run_id,"xp":xp,"coins":coins,"code":code})
	if p.history.size() > 40:
		p.history.resize(40)
	p.aids.erase(run_id)
	_transaction(p,"award:"+run_id,coins,"Case "+code)
	cr.merge(receipt,true)
	cr.new = true
	cr.xp_after = after
	cr.level_after = level_number(after)
	cr.coins_after = int(p.coins)
	return cr


static func reward_valid(reward: Dictionary) -> bool:
	if not Store._whole(reward.get("xp")) or not reward.get("code","") is String or not reward.get("solved",false) is bool:
		return false
	if not reward.has("rules"):
		return true
	if (reward.rules != RULES and reward.rules != TARIFF) or not reward.get("eligible") is bool:
		return false
	for key in ["coins","target_xp","target_coins"]:
		if not Store._whole(reward.get(key)):
			return false
	if reward.rules == TARIFF:
		if not reward.get("expected") is Array or not reward.get("proved") is Array or not Store._whole(reward.get("difficulty")):
			return false
		var goal := _schedule(reward.expected,reward.proved,int(reward.difficulty),reward.eligible)
		if goal.is_empty() or reward.get("full") != goal.full or reward.solved != (goal.full and reward.eligible):
			return false
		if goal.xp != reward.target_xp or goal.coins != reward.target_coins or reward.xp > goal.xp or reward.coins > goal.coins:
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


## Catalogue IDs are persistent. A finish and a fitting are independent purchases.
const METHODS := [
	"Issued field kit", "Raking light & AP-2 dual deck", "Viewfinder trace", "Second time sheet",
	"Print stage", "Paired samples", "Orientation scale", "Route overlays", "Contact sheet",
	"Two reconstructions", "County seal", "Audio splice sheet", "Reading lamp", "Engraved clip",
	"Document light table", "Raised spine", "Wide ruled insert", "Illustrated index", "Records seal",
	"Reconstruction table", "Amber lamp", "Laurel clip", "Cloth spine", "Narrow ruled insert",
	"Method templates", "Illustrated endpaper", "Archive seal", "Green lamp", "County clip", "Bound chronicle"
]
const PARTS := {
	"stop":["Angle stop",2,30,"torch","Save your own angle. Use R for side light, [ and ] to adjust, T to set the stop and Y to return."],
	"cue":["Cue wheel",2,45,"ap2","Set three return points on a recording. Revisit a passage without changing the original timing."],
	"twin":["Twin frame",3,70,"camera","Keep two viewfinder traces in the same room. Line them up by hand."],
	"rail":["Clock rail",4,90,"ls3","Lock a working time offset and recall it after trying a different reading."],
	"stage":["Rotating stage",5,110,"print","Turn two working views together around a common reference point."],
	"rack":["Sample rack",6,125,"sample","Carry a third collected card on the paired sample sheet, with the same notes."],
	"fold":["Folding comparator",7,150,"tweezers","Hold both lift angles together. Keep the two collection locations visible."],
	"reel":["Route reel",8,180,"ls3","Step through two routes and their source references in your chosen order."],
	"easel":["Case easel",10,220,"ls3","Keep a second version open for side-by-side review at the office."],
	"splice":["Splice block",12,260,"ap2","Store several in and out points for a recording. Return to the original at any time."],
	"glass":["Glass carrier",15,320,"camera","Keep the alignment and notes for two document photographs."],
	"projection":["Projection cabinet",20,400,"ls3","Show a submitted sequence with its captions in the office, one frame at a time."]
}


static func milestone(n: int) -> String:
	if n < 1:return ""
	if n <= METHODS.size():return METHODS[n-1]
	return "Personal binding · %d" % (ceili(n / 5.0)*5)


static func has_part(p: Dictionary, id: String) -> bool:
	return id in PARTS and p.get("accessories",{}).get(id,false) == true and level_number(int(p.xp)) >= PARTS[id][1]


static func fitted(p: Dictionary, id: String) -> bool:
	return has_part(p,id) and p.get("active_parts",{}).get(id,false) == true


static func fit_part(id: String, on: bool, purchase: bool = false, revision: int = -1) -> bool:
	var p := load_profile()
	if id not in PARTS or level_number(int(p.xp)) < PARTS[id][1]:
		return _bad("The required level has not been reached.")
	if revision >= 0 and revision != int(p.account_revision):
		return _bad("The balance has changed. Check the price again.")
	if purchase:
		if not on or has_part(p,id):return _bad("Already issued. No payment taken.")
		if not _pay(p,"part:"+id,PARTS[id][2],"Workshop · "+PARTS[id][0]):return false
		p.accessories[id] = true
	elif not has_part(p,id):
		return _bad("Select a fitting to purchase first.")
	p.active_parts[id] = on
	return save_profile(p)


static func remember_angle(degrees: int) -> bool:
	var p := load_profile()
	if not fitted(p,"stop") or absi(degrees)>24:return false
	p.adjustments.stop = degrees
	return save_profile(p)
