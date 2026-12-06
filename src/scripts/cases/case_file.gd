extends RefCounted
## Stav rozehraného samostatného případu: nalezené stopy, laboratoř, výslechy,
## souvislosti, poznámky, nápovědy a vyhodnocení závěru. Vyhodnocení pracuje
## výhradně s tím, co hráč skutečně našel – nezná pravdu, dokud ji nedoloží.

signal changed

const G := preload("res://scripts/cases/case_generator.gd")
const SAVE_PATH := "user://case_save.json"
const SCHEMA := 1
const ORIGIN_NAMES := {"vratnice": "vrátnice", "ohledani": "lékařka a ohledání", "obet": "záznam oběti", "hodiny": "kontrola hodin",
	"zaznam_cinu": "záznam činu", "prehled": "dobová fotografie", "svedek": "výpověď svědka", "vlastni_pohled": "vlastní ověření",
	"hlidka": "zápis hlídky", "rozhlas": "rozhlasový archiv", "sluzebna": "kniha služebny", "schuze": "prezenční list",
	"evidence_spolku": "evidence předmětů", "predani": "záznam o předání", "vzkaz": "vzkaz z místa činu", "expedice": "rozdělovník",
	"laborator": "laboratoř", "alibi_1": "nezávislý záznam 1", "alibi_2": "nezávislý záznam 2", "alibi_3": "nezávislý záznam 3",
	"zarizeni": "vybavení"}

var c: Dictionary
var found: Array = []            # id stop v pořadí nálezu
var found_info := {}             # id -> {room, t}
var unread := {}                 # id -> true (nové, dosud neotevřené ve spise)
var analysed := {}               # id vzorku -> id osoby / "victim"
var lab_log: Array = []          # texty laboratorních pokusů
var heard := {}                  # pid -> true (základní výpověď)
var asked := {}                  # "pid|evid" -> text odpovědi
var links: Array = []            # {a, b, verdict}
var notes := {}                  # id -> text hráčovy poznámky
var hints_used := 0
var attempts: Array = []         # {who, text}
var solved := false
var played_events := {}          # jednorázové události (strašidelné momenty)
var opened_doors := {}
var door_open := {}               # dn -> true: dveře otevřené v okamžiku uložení
var player_pos := Vector3.ZERO
var player_yaw := 0.0
var play_time := 0.0
var last_room := ""
var marks := {}                  # pid -> "out" (vyloučen) / "sus" (podezřelý) – hráčovo vlastní označení
var draft := {"who": "", "place": "", "window": "", "dispute": "", "support": []}   # rozpracovaný protokol (bez vyhodnocení)
var result := {}                 # vyhodnocení odevzdaného protokolu (až po odchodu z nemocnice)
var run_id := ""                 # jeden konkrétní pokus o spis (stejný kód = nový pokus)


func _init(case_data: Dictionary = {}) -> void:
	c = case_data


# ------------------------------------------------------------ dotazy
func ev(id: String) -> Dictionary:
	for e: Dictionary in c["evidence"]:
		if e["id"] == id:
			return e
	return {}


func person(pid: String) -> Dictionary:
	for p: Dictionary in c["persons"]:
		if p["id"] == pid:
			return p
	return {}


func has(id: String) -> bool:
	return id in found


func room_name(role: String) -> String:
	return c["room_names"].get(role, role)


func origin_name(e: Dictionary) -> String:
	return ORIGIN_NAMES.get(e["origin"], e["origin"])


## Lidé, které hráč zná (jejich jméno se objevilo v nalezeném podkladu).
func known_persons() -> Array:
	var out := []
	for p: Dictionary in c["persons"]:
		for id: String in found:
			var e := ev(id)
			if (e["front"] + e["back"]).contains(p["name"]):
				out.append(p)
				break
	return out


## Stopy, které nesou fakta pro závěr (bez zařízení).
func found_evidence() -> Array:
	return found.map(func(id: String) -> Dictionary: return ev(id)).filter(func(e: Dictionary) -> bool: return not e["kind"] in ["terminal", "phone"])


## Fakta, která hráč opravdu zná (vzorky až po analýze).
func known_for_solver() -> Array:
	var out := []
	for e: Dictionary in found_evidence():
		if e["kind"] == "sample":
			if not analysed.has(e["id"]):
				continue
			var copy := e.duplicate(true)
			if analysed[e["id"]] == "victim":
				copy["facts"] = [{"t": "place", "place": e["room"]}]
			out.append(copy)
		elif e["kind"] == "seat" and not has(e["id"]):
			continue
		else:
			out.append(e)
	return out


# ------------------------------------------------------------ změny
func collect(id: String, room: String, t: float) -> bool:
	if has(id):
		return false
	found.append(id)
	found_info[id] = {"room": room, "t": t}
	var e := ev(id)
	if not e["kind"] in ["terminal", "phone"]:
		unread[id] = true
	changed.emit()
	return true


func mark_read(id: String) -> void:
	if unread.erase(id):
		changed.emit()


## Laboratorní profily: tři fiktivní znaky. Profily jsou různé a aspoň jeden
## člověk se od vzorku liší jen prostředním znakem (poučná „skoro shoda“).
var _profiles := {}


func profile(who: String) -> Array:
	if _profiles.is_empty():
		var letters := ["A", "B", "C", "D", "E"]
		var used := {}
		var whos := ["victim"]
		for p: Dictionary in c["persons"]:
			whos.append(p["id"])
		for w: String in whos:
			var k := 0
			while true:
				var h := G._h([int(c["seed"]), int(c["attempt"]), "profil", w, k])
				var pr := [letters[h % 5], str(10 + (h / 5) % 9), letters[(h / 45) % 5]]
				if not used.has(str(pr)):
					used[str(pr)] = true
					_profiles[w] = pr
					break
				k += 1
		# „skoro shoda“: první osoba, která vzorek nezanechala, se liší jen prostředním znakem
		for e: Dictionary in c["evidence"]:
			if e["kind"] != "sample":
				continue
			var owner: String = e.get("sample_of", "victim")
			for p: Dictionary in c["persons"]:
				if p["id"] != owner:
					var src: Array = _profiles[owner]
					var mid := str(10 + (int(src[1]) - 10 + 3) % 9)
					var near := [src[0], mid, src[2]]
					if not used.has(str(near)):
						_profiles[p["id"]] = near
						used[str(near)] = true
					break
	return _profiles.get(who, ["?", "?", "?"])


func sample_profile(id: String) -> Array:
	var e := ev(id)
	return profile(e.get("sample_of", "victim"))


func lab_compare(sample_id: String, who: String) -> Dictionary:
	var a := sample_profile(sample_id)
	var b := profile(who)
	var diff := []
	var names := ["levý znak", "prostřední znak", "pravý znak"]
	for i in 3:
		if a[i] != b[i]:
			diff.append(names[i])
	var match_ok: bool = diff.is_empty() and ev(sample_id).get("sample_of", "victim") == who
	var label: String = c["victim"]["name"] if who == "victim" else person(who)["name"]
	var text := ""
	if match_ok:
		analysed[sample_id] = who
		text = "Vzorek %s se shoduje s kartou: %s. Shoda určuje původ vzorku, ne to, kdy a proč se na místo dostal." % [ev(sample_id).get("code", "A"), label]
	else:
		text = "Vzorek %s a karta %s se neshodují: liší se %s. Zkus jinou kartu." % [ev(sample_id).get("code", "A"), label, ", ".join(diff)]
	lab_log.append(text)
	changed.emit()
	return {"ok": match_ok, "text": text, "sample": a, "card": b}


func set_mark(pid: String, m: String) -> void:
	if m == "":
		marks.erase(pid)
	else:
		marks[pid] = m
	changed.emit()


func hear(pid: String) -> void:
	if not heard.has(pid):
		heard[pid] = true
		changed.emit()


func ask(pid: String, evid: String) -> String:
	var p := person(pid)
	var line := "K tomu nemám co dodat. Na tom papíře nic o mně není."
	for fu: Dictionary in p.get("followups", []):
		if fu["evidence"] == evid:
			line = fu["line"]
	asked["%s|%s" % [pid, evid]] = line
	changed.emit()
	return line


func link(a: String, b: String, verdict: String) -> void:
	for l: Dictionary in links:
		if (l["a"] == a and l["b"] == b) or (l["a"] == b and l["b"] == a):
			l["verdict"] = verdict
			changed.emit()
			return
	links.append({"a": a, "b": b, "verdict": verdict})
	changed.emit()


func unlink(i: int) -> void:
	if i >= 0 and i < links.size():
		links.remove_at(i)
		changed.emit()


# ------------------------------------------------------------ nápověda (3 stupně)
## Vrátí text nápovědy podle nejbližšího průchozího úkolu a dosud získaných stop.
func hint(level: int) -> String:
	hints_used += 1
	var need := _next_need()
	var e: Dictionary = need.get("e", {})
	# varianta s vlastními stupni nápovědy (otázka → oblast → konkrétní dvojice),
	# jakmile má hráč základní podklady (soupis, ohledání, poslední záznam oběti)
	var staged: Array = c.get("hints", [])
	var basics := has("soupis") and has("ohledani") and has("diktafon")
	if staged.size() >= 3 and basics:
		return String(staged[clampi(level, 1, 3) - 1])
	match level:
		1:
			return need.get("q", "Mluví všechny tvé podklady o stejné chvíli?")
		2:
			if e.is_empty():
				return "Projdi souvislosti: které dva podklady mluví o stejném intervalu nebo stejném znaku?"
			return "Podívej se do místnosti „%s“. Hledej %s." % [room_name(e["room"]), _kind_name(e["kind"])]
		_:
			if need.has("pair"):
				var p: Array = need["pair"]
				return "Porovnej „%s“ s „%s“." % [ev(p[0])["title"], ev(p[1])["title"]]
			if e.is_empty():
				return "Máš všechno potřebné. Na terminálu sestav závěr a přilož podklady ze dvou různých pramenů."
			return "V místnosti „%s“ leží „%s“. Teprve s ním spolu ostatní podklady dávají jediný smysl." % [room_name(e["room"]), e["title"]]


func _kind_name(k: String) -> String:
	return {"doc": "dokument", "photo": "fotografii", "tape": "záznam", "sample": "stopu pro laboratoř", "seat": "místo, odkud se díval svědek", "overlay": "vzkaz"}.get(k, "podklad")


func _next_need() -> Dictionary:
	var order := ["soupis", "ohledani", "diktafon"]
	var qs := {"soupis": "Kdo všechno mohl být ten večer uvnitř?", "ohledani": "Kde přesně k napadení došlo?", "diktafon": "O co oběti ten večer šlo?"}
	for id: String in order:
		if not has(id):
			return {"q": qs[id], "e": ev(id)}
	for e: Dictionary in c["evidence"]:
		if e["kind"] in ["terminal", "phone"] or has(e["id"]):
			continue
		var useful := false
		for f: Dictionary in e["facts"]:
			if f["t"] in ["window", "alibi", "trait_req", "traits", "card_used", "card_holder", "named"]:
				useful = true
		if e["kind"] == "seat" or (e["kind"] == "tape" and e["id"] == "pas"):
			useful = true
		if useful:
			return {"q": "Kdo z okruhu přítomných mohl být v rozhodné chvíli jinde – a kdo ne?", "e": e}
	# vše nalezeno: najdi dvojici k porovnání
	var pairs := [["znak", "znaky"], ["veta", "rozdelovnik"], ["karta_vlastnik", "karta_predani"], ["hlaseni", "pas"], ["svedek", "vyhled"]]
	for p: Array in pairs:
		if has(p[0]) and has(p[1]):
			return {"q": "Mluví oba záznamy o stejné věci?", "pair": p}
	for e: Dictionary in found_evidence():
		if e["kind"] == "sample" and not analysed.has(e["id"]):
			return {"q": "Komu patří stopa z místa činu?", "e": ev("terminal")}
	return {"q": "Kdo zbude, když vyloučíš každého, koho drží souvislý záznam?"}


# ------------------------------------------------------------ závěr
const DIMS := ["who", "place", "window", "dispute"]
const DIM_NAMES := {"who": "Kdo to byl", "place": "Kde k činu došlo", "window": "Kdy se to stalo", "dispute": "O jaký spor šlo"}
const ST_OK := "Správně doloženo"
const ST_WEAK := "Správně, chybí opora"
const ST_WRONG := "Chybný závěr"
const ST_EMPTY := "Bez odpovědi"


## Koncept protokolu se jen ukládá – nic se při něm nevyhodnocuje ani neprozrazuje.
func set_draft(k: String, v: Variant) -> void:
	draft[k] = v
	changed.emit()


func toggle_support(id: String) -> void:
	var sup: Array = draft["support"]
	if id in sup:
		sup.erase(id)
	else:
		sup.append(id)
	changed.emit()


func draft_filled() -> int:
	var n := 0
	for k: String in DIMS:
		if String(draft.get(k, "")) != "":
			n += 1
	return n


func answer_text(k: String, v: String) -> String:
	if v == "":
		return "—"
	match k:
		"who":
			return person(v).get("name", v)
		"place":
			return room_name(v)
		"dispute":
			for d: Dictionary in c["disputes"]:
				if d["id"] == v:
					return d["text"]
	return v


static func _facts(evs: Array) -> Array:
	var have := {}
	for e: Dictionary in evs:
		have[e["id"]] = true
	var out := []
	for e: Dictionary in evs:
		for fa: Dictionary in e["facts"]:
			if fa.has("refuted_by") and have.has(fa["refuted_by"]):
				continue
			var ff := fa.duplicate()
			ff["_src"] = e["id"]
			out.append(ff)
	return out


func _all_clues() -> Array:
	return (c["evidence"] as Array).filter(func(e: Dictionary) -> bool: return not e["kind"] in ["terminal", "phone"])


static func _unique_dim(sols: Array, i: int, want: String) -> bool:
	if sols.is_empty():
		return false
	for s: Array in sols:
		if s[i] != want:
			return false
	return true


var _decisive_cache := {}


## Podklady, bez kterých by šla odpověď na otázku i zpochybnit (z celé sady stop).
func decisive(i: int) -> Array:
	if _decisive_cache.has(i):
		return _decisive_cache[i]
	var all := _all_clues()
	var want: String = G.truth_tuple(c)[i]
	var out := []
	for e: Dictionary in all:
		var rest := all.filter(func(x: Dictionary) -> bool: return x["id"] != e["id"])
		if not _unique_dim(G.solve(c, rest), i, want):
			out.append(e["id"])
	_decisive_cache[i] = out
	return out


func _excerpt(e: Dictionary) -> String:
	var t: String = String(e["front"]).strip_edges()
	return t if t.length() <= 170 else t.substr(0, 167).strip_edges() + "…"


func _clue_status(id: String) -> String:
	if id in draft["support"] and has(id):
		return "cited"
	return "found" if has(id) else "missed"


func _gname(pid: String, m: String, fem: String) -> String:
	return fem if person(pid).get("gender", "m") == "f" else m


## Proč je chybná odpověď chybná – konkrétní podklad a jeho sdělení.
func _refute(k: String, ans: String, v: Dictionary) -> String:
	if v.is_empty():
		return "Podklady tuto odpověď nevylučují samy o sobě, ale s ostatními zjištěními nesedí."
	var e := ev(v["_src"])
	var src := "„%s“" % e["title"]
	var tail := " Tento podklad máš ve spisu." if has(e["id"]) else " Tento podklad ve spisu chybí – ležel v místnosti „%s“." % room_name(e["room"])
	var t := ""
	match String(v["t"]):
		"circle":
			t = "%s vyjmenovává, kdo byl ten večer uvnitř – %s mezi nimi není." % [src, answer_text("who", ans)]
		"place":
			t = "%s klade napadení jinam: %s." % [src, room_name(v["place"])]
		"window":
			t = "%s určuje rozhodný interval jinak: %s." % [src, v["window"]]
		"dispute":
			t = "%s ukazuje jiný spor: %s." % [src, answer_text("dispute", v["dispute"])]
		"alibi":
			t = "%s dokládá, že %s byl%s po celý interval %s jinde. To je alibi." % [src, answer_text("who", ans), _gname(ans, "", "a"), v["window"]]
		"named":
			t = "%s jmenuje jiného člověka: %s." % [src, answer_text("who", v["person"])]
		"trait_req", "traits":
			t = "%s popisuje znak, který %s nemá." % [src, answer_text("who", ans)]
		"card_holder":
			t = "%s ukazuje, že kartu v rozhodné chvíli držel někdo jiný." % src
		_:
			t = "%s této odpovědi odporuje." % src
	return t + tail


## Vyhodnotí odevzdaný protokol. Každá ze čtyř otázek dostane jeden ze čtyř stavů.
func grade() -> Dictionary:
	var truth := G.truth_tuple(c)
	var sup: Array = (draft["support"] as Array).filter(func(id: String) -> bool: return has(id))
	var attached := known_for_solver().filter(func(e: Dictionary) -> bool: return e["id"] in sup)
	var sols := G.solve(c, attached)
	var all_facts := _facts(_all_clues())
	var person_origins := {}
	var sample_only := false
	for e: Dictionary in attached:
		for fa: Dictionary in e["facts"]:
			if fa["t"] in G.PERSON_FACTS:
				person_origins[e["origin"]] = true
	for id: String in sup:
		var se := ev(id)
		if se["kind"] == "sample" and se.get("sample_of", "victim") == draft["who"]:
			sample_only = person_origins.is_empty()
	var dims := []
	var ok_n := 0
	for i in 4:
		var k: String = DIMS[i]
		var ans := String(draft.get(k, ""))
		var dec := []
		for id: String in decisive(i):
			var e := ev(id)
			dec.append({"id": id, "title": e["title"], "room": room_name(e["room"]), "excerpt": _excerpt(e), "status": _clue_status(id)})
		var st := ""
		var why := ""
		if ans == "":
			st = ST_EMPTY
			why = "Otázka zůstala bez odpovědi."
		elif ans != truth[i]:
			st = ST_WRONG
			var h := truth.duplicate()
			h[i] = ans
			why = _refute(k, ans, G.violation(h, all_facts))
		else:
			var unique := _unique_dim(sols, i, truth[i])
			if k == "who" and person_origins.size() < 2:
				unique = false
			if unique:
				st = ST_OK
				ok_n += 1
				why = "Přiložené podklady tuto odpověď samy prokazují a jiné vysvětlení nepřipouštějí."
			else:
				st = ST_WEAK
				var miss := []
				for d: Dictionary in dec:
					if d["status"] == "found":
						miss.append("„%s“ (nalezeno, nepřiloženo)" % d["title"])
					elif d["status"] == "missed":
						miss.append("„%s“ (nenalezeno, místnost %s)" % [d["title"], d["room"]])
				if k == "who" and sample_only:
					why = "Odpověď sedí, ale opíráš ji hlavně o krevní stopu. Shoda vzorku dokládá jeho původ, ne vinu. "
				elif k == "who" and person_origins.size() < 2:
					why = "Odpověď sedí, ale osobu musí potvrdit aspoň dva nezávislé prameny (ne dva opisy jednoho záznamu). "
				else:
					why = "Odpověď sedí, ale přiložené podklady ji samy neprokazují. "
				if not miss.is_empty():
					why += "Chybělo: " + "; ".join(miss) + "."
				elif k == "place" and has("vzorek") and not analysed.has("vzorek"):
					why += "Vzorek z místa činu zůstal neanalyzovaný."
		dims.append({"key": k, "name": DIM_NAMES[k], "answer": ans, "answer_text": answer_text(k, ans), "truth_text": answer_text(k, truth[i]),
			"state": st, "why": why, "decisive": dec})
	var sup_list := []
	for id: String in draft["support"]:
		sup_list.append(ev(id).get("title", id))
	return {"dims": dims, "ok": ok_n, "solved": ok_n == 4, "support": sup_list, "found": found.size(),
		"total": _all_clues().size(), "answered": draft_filled(), "date": Time.get_datetime_string_from_system(false, true),
		"story": c["story"], "consequence": c["consequence"], "decisive_text": c.get("decisive", ""), "known": c.get("known", ""), "report": c.get("report", "")}


## Odevzdání: vyhodnotí protokol a uzavře spis (výsledek se uloží do archivu).
func submit() -> Dictionary:
	result = grade()
	solved = result["solved"]
	attempts.append({"who": draft["who"], "text": "%d ze 4 odpovědí doloženo" % int(result["ok"])})
	changed.emit()
	return result


## Starší rozhraní (testy): vyhodnotí bez uzavření spisu.
func evaluate(who: String, place: String, window: String, dispute: String, support: Array) -> Dictionary:
	draft = {"who": who, "place": place, "window": window, "dispute": dispute, "support": support.duplicate()}
	var r := grade()
	if r["solved"]:
		solved = true
	return {"ok": r["solved"], "text": "%d ze 4 odpovědí doloženo" % int(r["ok"]), "result": r}


# ------------------------------------------------------------ uložení
func to_dict() -> Dictionary:
	return {"schema": SCHEMA, "case": c, "found": found, "found_info": found_info, "unread": unread, "analysed": analysed,
		"lab_log": lab_log, "heard": heard, "asked": asked, "links": links, "notes": notes, "hints_used": hints_used,
		"attempts": attempts, "solved": solved, "played_events": played_events, "opened_doors": opened_doors, "door_open": door_open,
		"player": [player_pos.x, player_pos.y, player_pos.z, player_yaw], "play_time": play_time, "last_room": last_room, "marks": marks,
		"draft": draft, "result": result, "run_id": run_id,
		"inventory": GameState.inventory, "saved_at": Time.get_datetime_string_from_system(false, true)}


static func from_dict(d: Dictionary):
	var f = load("res://scripts/cases/case_file.gd").new(d["case"])
	f.found = d.get("found", [])
	f.found_info = d.get("found_info", {})
	f.unread = d.get("unread", {})
	f.analysed = d.get("analysed", {})
	f.lab_log = d.get("lab_log", [])
	f.heard = d.get("heard", {})
	f.asked = d.get("asked", {})
	f.links = d.get("links", [])
	f.notes = d.get("notes", {})
	f.hints_used = int(d.get("hints_used", 0))
	f.attempts = d.get("attempts", [])
	f.solved = bool(d.get("solved", false))
	f.played_events = d.get("played_events", {})
	f.opened_doors = d.get("opened_doors", {})
	f.door_open = d.get("door_open", {})
	var p: Array = d.get("player", [0, 0, 0, 0])
	f.player_pos = Vector3(p[0], p[1], p[2])
	f.player_yaw = float(p[3])
	f.play_time = float(d.get("play_time", 0.0))
	f.last_room = String(d.get("last_room", ""))
	f.marks = d.get("marks", {})
	var dr: Dictionary = d.get("draft", {})
	for k: String in f.draft:
		if dr.has(k):
			f.draft[k] = dr[k]
	f.result = d.get("result", {})
	f.run_id = String(d.get("run_id", ""))
	return f


func save() -> void:
	var fa := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	fa.store_string(JSON.stringify(to_dict()))


static func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


static func load_save() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var fa := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var d: Variant = JSON.parse_string(fa.get_as_text())
	if not d is Dictionary or int(d.get("schema", 0)) != SCHEMA:
		return {}
	return d


static func clear_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
