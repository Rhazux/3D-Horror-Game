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
var player_pos := Vector3.ZERO
var player_yaw := 0.0
var play_time := 0.0
var last_room := ""
var marks := {}                  # pid -> "out" (vyloučen) / "sus" (podezřelý) – hráčovo vlastní označení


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
## who/place/window/dispute: hráčova volba, support: ids přiložených podkladů.
func evaluate(who: String, place: String, window: String, dispute: String, support: Array) -> Dictionary:
	if who == "" or place == "" or window == "" or dispute == "":
		return {"ok": false, "text": "Závěr musí odpovědět na všechny čtyři otázky: kdo, kde, kdy a o jaký spor šlo."}
	var origins := {}
	for id: String in support:
		origins[ev(id)["origin"]] = true
	if support.size() < 2 or origins.size() < 2:
		return {"ok": false, "text": "Přilož aspoň dva podklady z různých pramenů. Dva opisy jednoho záznamu nejsou dvě potvrzení."}
	var person_link := false
	for id: String in support:
		for f: Dictionary in ev(id)["facts"]:
			if f["t"] in G.PERSON_FACTS:
				person_link = true
	if not person_link:
		return {"ok": false, "text": "Přiložené podklady popisují událost, ale nic z nich nespojuje konkrétního člověka s rozhodnou chvílí. Co ho propojuje s činem?"}
	var known := known_for_solver()
	var hyp := [who, place, window, dispute]
	var facts := []
	var have := {}
	for e: Dictionary in known:
		have[e["id"]] = true
	for e: Dictionary in known:
		for f: Dictionary in e["facts"]:
			if f.has("refuted_by") and have.has(f["refuted_by"]):
				continue
			var ff := f.duplicate()
			ff["_src"] = e["id"]
			facts.append(ff)
	var v := G.violation(hyp, facts)
	var result := {}
	if not v.is_empty():
		var src := ev(v["_src"])
		result = {"ok": false, "text": "Tvůj závěr odporuje podkladu „%s“ (%s). Přečti si ho znovu a zvaž, co přesně dokládá." % [src["title"], origin_name(src)]}
	else:
		var sols := G.solve(c, known)
		if sols.size() == 1 and sols[0] == hyp:
			solved = true
			result = {"ok": true, "text": "Závěr je podložený. Žádné jiné vysvětlení s nalezenými podklady nesedí."}
		else:
			var dims := {"osoba": false, "místo": false, "čas": false, "spor": false}
			for s: Array in sols:
				if s[0] != who: dims["osoba"] = true
				if s[1] != place: dims["místo"] = true
				if s[2] != window: dims["čas"] = true
				if s[3] != dispute: dims["spor"] = true
			var parts := []
			if dims["osoba"]:
				parts.append("proč by to nemohl být někdo jiný z okruhu přítomných")
			if dims["místo"]:
				parts.append("kde přesně k napadení došlo")
			if dims["čas"]:
				parts.append("ve kterém intervalu se to stalo")
			if dims["spor"]:
				parts.append("o jaký spor šlo")
			result = {"ok": false, "text": "Z těchto materiálů se tvůj závěr nedá vyloučit, ale ani doložit. Chybí doklad, %s." % " a ".join(parts)}
	attempts.append({"who": who, "text": result["text"]})
	changed.emit()
	return result


# ------------------------------------------------------------ uložení
func to_dict() -> Dictionary:
	return {"schema": SCHEMA, "case": c, "found": found, "found_info": found_info, "unread": unread, "analysed": analysed,
		"lab_log": lab_log, "heard": heard, "asked": asked, "links": links, "notes": notes, "hints_used": hints_used,
		"attempts": attempts, "solved": solved, "played_events": played_events, "opened_doors": opened_doors,
		"player": [player_pos.x, player_pos.y, player_pos.z, player_yaw], "play_time": play_time, "last_room": last_room, "marks": marks,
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
	var p: Array = d.get("player", [0, 0, 0, 0])
	f.player_pos = Vector3(p[0], p[1], p[2])
	f.player_yaw = float(p[3])
	f.play_time = float(d.get("play_time", 0.0))
	f.last_room = String(d.get("last_room", ""))
	f.marks = d.get("marks", {})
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
