extends RefCounted
## Stav rozehraného samostatného případu: nalezené stopy, laboratoř, výslechy,
## souvislosti, poznámky, nápovědy a vyhodnocení závěru. Vyhodnocení pracuje
## výhradně s tím, co hráč skutečně našel – nezná pravdu, dokud ji nedoloží.

signal changed

const G := preload("res://scripts/cases/case_generator.gd")
const NG := preload("res://scripts/cases/nc_generator.gd")
const SAVE_PATH := "user://case_save.json"   # výchozí; skutečná cesta viz save_path()
static var save_path_override := ""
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
var inquiry: Dictionary = {}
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
var map_revision := ""
var instrument_power := false
var held_tool := ""
var field_camera_active := false
var packed_deck := false
var terminal_view := {}
var pin_drafts: Dictionary = {}
var player_pos := Vector3.ZERO
var player_yaw := 0.0
var play_time := 0.0
var last_room := ""
var marks := {}                  # pid -> "out" (vyloučen) / "sus" (podezřelý) – hráčovo vlastní označení
var draft := {"who": "", "place": "", "window": "", "dispute": "", "item": "", "support": []}   # rozpracovaný protokol (bez vyhodnocení)
var result := {}                 # vyhodnocení odevzdaného protokolu (až po odchodu z nemocnice)
var run_id := ""                 # jeden konkrétní pokus o spis (stejný kód = nový pokus)
var pins := {}                   # pid -> [{ev, reason}] – hráčem připnuté podklady (nové spisy)
var lab_results: Array = []      # [{trace, pid, result, marks, ref}] – laboratorní porovnání (nové spisy)
var processed := {}              # id stopy -> true (odběr/otisk zpracován v laboratoři)
var timeline_notes: Array = []   # vlastní hypotézy hráče na časové ose
var seen := {}                   # id -> místnost (stopa zahlédnutá, ale nevzatá)
var intro_seen := false          # úvodní spis převzat po vstupu do mapy
var trait_filter := {}           # v3: id stopy charakteristiky -> true (hráčova pracovní hypotéza)


const Survey = preload("res://scripts/cases/scene_manifest.gd")
var survey := {}
var field_photos: Array = []
var _records_by_id := {}
var _persons_by_id := {}

func _init(case_data: Dictionary = {},edition:=5) -> void:
	c = case_data
	# A JSON number is a float. Version lists require an exact type match.
	if int(c.get("gen_version",0)) in [6,7,8,9]:c.gen_version=int(c.gen_version)
	if not c.get("night",{}).has("watch"):edition=mini(edition,4)
	survey = Survey.build(c,edition if int(c.get("gen_version",0))==9 else mini(edition,3))
	for id: String in survey.get("extra",{}):
		_records_by_id[id] = survey.extra[id]
	for record: Dictionary in c.get("evidence", []):
		_records_by_id[record.id] = record
	for entry: Dictionary in c.get("persons", []):
		_persons_by_id[entry.id] = entry
	if is_new() and not "uvod" in found:
		found.append("uvod")


## Nový typ spisu (kódy N…): jiný řešič, otázky podle schématu, laboratoř s referencemi.
func is_new() -> bool:
	return String(c.get("type", "")) == "nove"


func gen():
	return NG.rules_for(c) if is_new() else G


# ------------------------------------------------------------ dotazy
func ev(id: String) -> Dictionary:
	return _records_by_id.get(id, {})


const EvidenceText := preload("res://scripts/cases/evidence_text.gd")

var _display_cache := {}
var _display_locale := ""

func display_ev(id: String) -> Dictionary:
	var locale := TranslationServer.get_locale()
	if locale != _display_locale:
		_display_cache.clear()
		_display_locale = locale
	if not _display_cache.has(id):
		var view: Dictionary = ev(id).duplicate() if ev(id).get("supplement",false) else EvidenceText.view(c, ev(id)).duplicate()
		if c.get("night",{}).has("watch") and c.night.has("history") and (id=="entry" or view.get("watch_packet",false)):
			var notes_on_round:=preload("res://scripts/cases/night_senses.gd").words(c,c.night.history)
			view.back+=notes_on_round.slip if id=="entry" else notes_on_round.trace
		if id=="soupis" and c.get("night",{}).has("history"):
			var slips:Dictionary=c.night.history.get("counterfoils",{})
			if not slips.is_empty():
				var rows:=PackedStringArray()
				for p in c.persons:
					if slips.has(p.id):rows.append(preload("res://scripts/cases/field_clocks.gd").on_paper(int(slips[p.id]),false)+"   "+p.name)
				view.back+="\n\nGate counterfoils   /   arrivals only\n"+"\n".join(rows)+"\nA signature records arrival. It does not show how long someone stayed."
		if id=="soupis" and survey.get("edition",1)>=2 and ev("unit16_print").get("source_edition",1)==2:
			view.back+="\nAttached staff print index · use Laboratory to compare the brass tag."
		if view.get("seal",false):
			view.title+="   /   "+str(c.room_names[view.room])
		if survey.get("marks",{}).has(id):
			view.title = "%s   /   %s" % [survey.marks[id],view.title]
			if view.kind in ["print","sample"] and not view.get("supplement",false):
				view.code = "%s  ·  %s" % [survey.marks[id],view.code]
		_display_cache[id] = view
	return _display_cache[id]

func display_evidence() -> Array:
	return found_evidence().map(func(e: Dictionary) -> Dictionary: return display_ev(e.id))

func person(pid: String) -> Dictionary:
	return _persons_by_id.get(pid, {})


func has(id: String) -> bool:
	return id in found


func room_name(role: String) -> String:
	return c["room_names"].get(role, role)


func display_origin(e: Dictionary) -> String:
	if e.get("supplement",false): return e.get("origin","Recovery log")
	var key := "origin." + String(e.origin)
	if tr(key) != key:
		return tr(key)
	for other: Dictionary in c.evidence:
		if other.origin == e.origin:
			return display_ev(other.id).title
	return origin_name(e)

func origin_name(e: Dictionary) -> String:
	if is_new() and not ORIGIN_NAMES.has(e["origin"]):
		# nové spisy: pramen pojmenuje původní podklad s tímtéž původem (kopie a opisy ho sdílejí)
		for x: Dictionary in c["evidence"]:
			if x["origin"] == e["origin"]:
				return String(x["title"])
	return ORIGIN_NAMES.get(e["origin"], e["origin"])


## Lidé, které hráč zná (jejich jméno se objevilo v nalezeném podkladu).
func known_persons() -> Array:
	if is_new():
		return c["persons"]   # seznam lidí ve službě je součástí úvodního spisu
	var out := []
	for p: Dictionary in c["persons"]:
		for id: String in found:
			var e := ev(id)
			if (e["front"] + e["back"]).contains(p["name"]):
				out.append(p)
				break
	return out


## Stopy, které nesou fakta pro závěr (bez zařízení).
func record_total() -> int:
	# Count the same material on both sides of the desk, including reference swatches.
	return survey.get("extra",{}).size() + _all_clues().filter(func(e: Dictionary) -> bool: return e.kind != "intro").size()


func found_evidence() -> Array:
	return found.map(func(id: String) -> Dictionary: return ev(id)).filter(func(e: Dictionary) -> bool: return not e["kind"] in ["terminal", "phone", "intro"])


## Fakta, která hráč opravdu zná (vzorky až po analýze).
func known_for_solver() -> Array:
	var out := []
	if is_new():
		for id: String in found:
			var e := ev(id)
			if e.is_empty() or e["kind"] in ["terminal", "phone"]:
				continue
			if int(c.get("gen_version",0)) in [6,7,8,9] and id in c.work_order and not inquiry.get("backs",{}).has(id):continue
			if e["kind"] in ["sample", "print", "trait"] and not processed.has(id):
				continue   # znaky se čtou až v laboratoři / po porovnání s příručkou
			if int(c.get("gen_version",0)) in [4,5,6,7,8,9] and id=="krev_utocnika" and not lab_results.any(func(row):return row.trace==id):
				continue
			if e.get("recording",{}).get("kind","")=="dialogue":
				var cuts:=preload("res://scripts/cases/ap2_tape.gd").quoted(self,id)
				if cuts.is_empty():continue
				e=e.duplicate(true)
				e.recording["excerpts"]=cuts.map(func(row):return {"from_ms":row[0],"to_ms":row[1],"text":row[3]})
			if not e.get("supplement",false): out.append(e)
		return out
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


## Reference, které hráč opravdu našel (karty, ohledání): {pid/victim: znaky}.
func references(kind: String) -> Dictionary:
	var out := {}
	if kind=="otisk" and has("unit16_print") and not ev("unit16_print").is_empty():
		if survey.get("edition",1)<2:
			out["victim"] = ev("unit16_print").marks.duplicate()
		elif has("soupis"):
			for staff:Dictionary in c.persons:
				out[staff.id]=staff["print"].duplicate()
	for id: String in found:
		var e := ev(id)
		for fa: Dictionary in e.get("facts", []):
			if fa["t"] == "profiles" and fa["kind"] == kind:
				out.merge(fa["map"])
	return out


func trace_kind(id: String) -> String:
	return "otisk" if ev(id)["kind"] == "print" else "krev"


## Laboratorní porovnání nové stopy s nalezenou referencí: shoda / rozpor / nedostatek údajů.
func lab_compare_ref(trace_id: String, who: String) -> Dictionary:
	var e := ev(trace_id)
	var kind := trace_kind(trace_id)
	var marks: Array = e.get("marks", [])
	processed[trace_id] = true
	var refs := references(kind)
	var label: String = c["victim"]["name"] if who == "victim" else person(who).get("name", who)
	var res := "nedostatek"
	var txt := ""
	if not refs.has(who) or marks.is_empty() or refs[who].size()<marks.size():
		txt = "%s × %s: nedostatek údajů – referenční kartu této osoby zatím nemáš." % [e.get("code", ""), label]
	else:
		var ref: Array = refs[who]
		if ref.slice(0, marks.size()) == marks:
			res = "shoda"
			txt = "%s × %s: čitelné znaky se shodují (%s). %s" % [e.get("code", ""), label, " · ".join(marks),
				"Shoda dokládá kontakt s předmětem, ne čas ani důvod." if kind == "otisk" else "Shoda určuje původ krve, ne čas ani vinu."]
		else:
			res = "rozpor"
			txt = "%s × %s: znaky se neshodují (stopa %s, karta %s)." % [e.get("code", ""), label, " · ".join(marks), " · ".join(ref)]
	if marks.size() < 3 and res == "shoda":
		txt += " Čitelné jsou jen %d ze 3 znaků – stejně může odpovídat i někdo další." % marks.size()
	var row := {"trace":trace_id, "pid":who, "result":res, "text":txt,
		"marks":marks.duplicate(), "card":refs.get(who,[]).duplicate()}
	for index in range(lab_results.size()-1,-1,-1):
		var prior:Dictionary=lab_results[index]
		if prior.get("trace")==trace_id and prior.get("pid")==who:
			if prior==row:return {"ok":res=="shoda","result":res,"text":txt}
			lab_results.remove_at(index)
	lab_results.append(row)
	lab_log.append(txt)
	changed.emit()
	return {"ok": res == "shoda", "result": res, "text": txt}


func display_comparison(row: Dictionary) -> String:
	var trace := ev(row.trace)
	var values := {"code": trace.get("code", ""), "who": c.victim.name if row.pid == "victim" else person(row.pid).get("name", row.pid)}
	var marks: Array = trace.get("marks", [])
	values.marks = " · ".join(EvidenceText.marks_text(marks))
	match row.result:
		"nedostatek":
			return tr("lab.result.insufficient").format(values)
		"rozpor":
			var refs := references(trace_kind(row.trace))
			if not refs.has(row.pid):
				return row.get("text", "")
			values.ref = " · ".join(EvidenceText.marks_text(refs[row.pid]))
			return tr("lab.result.mismatch").format(values)
		"shoda":
			var text := tr("lab.result.match_print" if trace.kind == "print" else "lab.result.match_blood").format(values)
			if marks.size() < 3:
				text += " " + tr("lab.result.partial").format({"count": marks.size()})
			return text
	return row.get("text", "")

func pin(pid: String, evid: String, reason: String) -> void:
	var lst: Array = pins.get(pid, [])
	for x: Dictionary in lst:
		if x["ev"] == evid:
			x["reason"] = reason
			changed.emit()
			return
	lst.append({"ev": evid, "reason": reason})
	pins[pid] = lst
	changed.emit()


func unpin(pid: String, evid: String) -> void:
	var lst: Array = pins.get(pid, [])
	pins[pid] = lst.filter(func(x: Dictionary) -> bool: return x["ev"] != evid)
	changed.emit()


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
	var line := "I have nothing to add. That record says nothing about me." if is_v3() else "K tomu nemám co dodat. Na tom papíře nic o mně není."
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
func witness_ready(id:String)->bool:
	return ev(id).get("watch_packet",false) and c.get("night",{}).has("watch") and has(id) and has("entry") and not unread.has("entry") and not unread.has(id) and inquiry.get("backs",{}).has("entry") and inquiry.get("backs",{}).has(id)

func save_observation(id:String,channel:String,choice:int)->bool:
	if not result.is_empty() or channel not in ["see","hear"] or choice not in range(3) or not witness_ready(id):return false
	inquiry.get_or_add("watch_note",{})[channel]=choice
	changed.emit()
	return true

func note_reverse(id:String)->void:
	if int(c.get("gen_version",0)) not in [6,7,8,9] or not has(id):return
	if id not in c.work_order and not ev(id).get("watch_packet",false) and not (id=="soupis" and c.get("night",{}).has("history")):return
	if not inquiry.has("backs"):inquiry.backs={}
	if not inquiry.backs.has(id):
		inquiry.backs[id]=true
		changed.emit()

func field_pending() -> String:
	if int(c.get("gen_version",0)) not in [6,7,8,9]:return ""
	for id in c.work_order:
		if not has(id) or unread.has(id) or not inquiry.get("backs",{}).has(id):return id
	return ""

func field_question() -> String:
	if c.has("record_scene"):return c.record_prompt
	if int(c.get("gen_version",0)) not in [6,7,8,9]:return str(_next_need().get("q",""))
	if field_pending()!="":return c.field_questions[field_pending()]
	if not has("station_O") and not has("station_X"):return "Which station carries the same seal as the container index?"
	if not has("station_O") or not has("station_X"):return "Does the impression match the container index? Check the other station if necessary."
	return c.property_prompt

func field_lead() -> String:
	if c.has("record_scene"):
		if not has("entry"):return c.first_task
		if not inquiry.get("backs",{}).has("entry"):return "Turn over "+ev("entry").title+" in Evidence."
		if not has("service_audio"):return "Find the service tape in "+c.room_names[ev("service_audio").room]+"."
		if field_pending()!="":
			if has(field_pending()):return "Turn over "+ev(field_pending()).title+" in Evidence."
			return c.leads[field_pending()]
		for station in ["O","X"]:
			if c.route_graph.has("station_"+station) and not has("station_"+station):return c.room_names[ev("station_"+station).room]+"   /   "+c.final_instruction
		if draft_filled()==dims().size():return "Check the sources under each answer. Submit at the exit."
		return "Cite lines and sounds on the tape. Attach supporting records under Final Report. Investigate the attack separately."
	var id:=field_pending()
	if id!="":
		if has(id):return "Read both sides of %s in Evidence."%display_ev(id).title
		return c.leads[id]
	if int(c.get("gen_version",0)) in [6,7,8,9] and (has("station_O") or has("station_X")):
		if draft_filled()==dims().size():return "Check the sources under each answer, then submit at the building exit."
		if not has("soupis"):return "Check the attendance list in %s. Who could have been present?"%c.room_names.R
		if not has("ohledani"):return "Read the examiner’s report at the discovery site."
	if int(c.get("gen_version",0)) in [6,7,8,9] and not (has("station_O") and has("station_X")):
		if c.get("gen_version")==7:return "%s or %s   /   %s"%[c.room_names.O,c.room_names.X,c.final_instruction]
		return "Check the seal under your flashlight in %s or %s. Use 1, F and E."%[c.room_names.O,c.room_names.X]
	return str(_next_need().get("q",""))

func hint(level: int) -> String:
	hints_used += 1
	if int(c.get("gen_version",0)) in [6,7,8,9] and (field_pending()!="" or not (has("station_O") or has("station_X"))):
		if level<=1:return field_question()
		var id:=field_pending()
		if level==2 or id=="":return field_lead()
		return "Look for %s at %s."%[display_ev(id).title,display_ev(id).get("spot_label",c.room_names[ev(id).room])]
	var need := _next_need()
	if need.has("portable"): return need.q
	var e: Dictionary = need.get("e", {})
	# varianta s vlastními stupni nápovědy (otázka → oblast → konkrétní dvojice),
	# jakmile má hráč základní podklady (soupis, ohledání, poslední záznam oběti)
	var staged: Array = c.get("hints", [])
	var basics := has("soupis") and has("ohledani") and has("diktafon") and not is_new()
	if staged.size() >= 3 and basics:
		return EvidenceText.Terms.Legacy.text(staged[clampi(level, 1, 3) - 1])
	match level:
		1:
			return need.get("q", tr("hint.same_time"))
		2:
			if e.is_empty():
				return tr("hint.link")
			if e.has("spot_label"):
				return tr("hint.find").format({"place": display_ev(e.id).spot_label, "kind": tr("hint.kind." + String(e.kind))})
			return tr("hint.find").format({"place": EvidenceText.Terms.room(c, e.room), "kind": tr("hint.kind." + String(e.kind))})
		_:
			if need.has("pair"):
				var p: Array = need["pair"]
				return tr("hint.compare").format({"first": display_ev(p[0]).title, "second": display_ev(p[1]).title})
			if e.is_empty():
				return tr("hint.ready")
			return tr("hint.specific").format({"room": EvidenceText.Terms.room(c, e.room), "record": display_ev(e.id).title})


## Nápověda nového spisu vychází jen z toho, co hráč už má (a co mu do rozhodnutí chybí).
func _next_need_new() -> Dictionary:
	if display_evidence().filter(func(record:Dictionary):return record.kind != "intro").is_empty():
		return {"q":preload("res://scripts/cases/case_brief.gd").view(c).first_task,"portable":true}
	if not unread.is_empty():
		return {"q":"Open Evidence and read the newly collected record on both sides.","portable":true}
	for e: Dictionary in found_evidence():
		if e["kind"] in ["sample", "print"] and not processed.has(e["id"]):
			return {"q": "Open Laboratory in your field computer and prepare the collected trace.", "portable": true}
	for e: Dictionary in found_evidence():
		if e["kind"] in ["sample", "print"] and not lab_results.any(func(r: Dictionary) -> bool: return r["trace"] == e["id"]):
			if references(trace_kind(e.id)).is_empty():
				return {"q":"Find the examiner’s report for the victim’s reference, or the attendance list for staff cards. Then return to Laboratory.","portable":true}
			return {"q": "In Laboratory, select a prepared trace and a reference card you have collected.", "portable": true}
	if int(c.get("gen_version",0)) in [4,5,6,7,8,9]:
		if has("predmet") and c.has("property_prompt"):
			return {"q":c.property_prompt,"portable":true}
		if has("predmet") and c.trail in ["receipt","relay"] and not has("returns"):
			return {"q":"The recovery ticket has a reference number. Look for its duplicate at %s." % c.room_names.A,"portable":true}
		if has("returns") and not has("predmet"):
			return {"q":"An inventory lists everything on the shelves. Look for the report describing what the examiner recovered.","portable":true}
		if not has("duty_copy"):
			for e: Dictionary in found_evidence():
				if e.facts.any(func(fact):return fact.t=="group_alibi"):
					return {"q":"Check which station was covered, then look for the duty copy at %s." % c.room_names.R,"portable":true}
	if draft_filled() < dims().size():
		return {"q":"Review your timeline and the people named in your records. When you have an account, choose your answers in Final Report and attach the records that establish them.","portable":true}
	return {"q":"Review the attachments in Final Report, then return to the building exit to submit.","portable":true}


func _kind_name(k: String) -> String:
	return {"print": "otisk na předmětu", "doc": "dokument", "photo": "fotografii", "tape": "záznam", "sample": "stopu pro laboratoř", "seat": "místo, odkud se díval svědek", "overlay": "vzkaz"}.get(k, "podklad")


func _next_need() -> Dictionary:
	if is_new():
		return _next_need_new()
	var order := ["soupis", "ohledani", "diktafon"]
	var qs := {"soupis": tr("s.ui.h1"), "ohledani": tr("s.ui.h2"), "diktafon": tr("s.ui.h3")}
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
			return {"q": tr("s.ui.h4"), "e": e}
	# vše nalezeno: najdi dvojici k porovnání
	var pairs := [["znak", "znaky"], ["veta", "rozdelovnik"], ["karta_vlastnik", "karta_predani"], ["hlaseni", "pas"], ["svedek", "vyhled"]]
	for p: Array in pairs:
		if has(p[0]) and has(p[1]):
			return {"q": tr("s.ui.h5"), "pair": p}
	for e: Dictionary in found_evidence():
		if e["kind"] == "sample" and not analysed.has(e["id"]):
			return {"q": "Open Laboratory in your field computer to examine the sealed sample.", "portable": true}
	return {"q": tr("s.ui.h7")}


# ------------------------------------------------------------ závěr
const DIMS := ["who", "place", "window", "dispute"]
const DIM_NAMES := {"who": "Who did it", "place": "Where it happened", "window": "When it happened", "dispute": "What the dispute was"}
const ST_OK := "Správně doloženo"
const ST_WEAK := "Správně, chybí opora"
const ST_WRONG := "Chybný závěr"
const ST_EMPTY := "Bez odpovědi"


## Koncept protokolu se jen ukládá – nic se při něm nevyhodnocuje ani neprozrazuje.
func set_draft(k: String, v: Variant) -> void:
	draft[k] = v
	changed.emit()


## A past draft has a single attachment list. Keep that contract until its
## first explicit assignment. Historical results are never re-graded on load.
func cited_for(key: String) -> Array:
	var by_answer: Dictionary = draft.get("sources", {})
	return by_answer.get(key, []) if not by_answer.is_empty() else draft.support

func cite(key: String, id: String, include := true) -> void:
	if not has(id) or key not in dims() or not result.is_empty(): return
	if draft.get("sources", {}).is_empty():
		draft.sources = {}
		for k:String in dims(): draft.sources[k] = draft.support.duplicate()
	var values:Array = draft.sources.get_or_add(key, [])
	if include:
		if id not in values: values.append(id)
		if id not in draft.support: draft.support.append(id)
	else:
		values.erase(id)
		if not draft.sources.values().any(func(row):return id in row):
			draft.support.erase(id)
	changed.emit()

func toggle_support(id: String) -> void:
	if not draft.get("sources", {}).is_empty():
		var include:bool = id not in draft.support
		for k:String in dims(): cite(k,id,include)
		return
	if id in draft.support: draft.support.erase(id)
	elif has(id): draft.support.append(id)
	changed.emit()

func comparison_rows(trace: String, refs: Dictionary) -> Dictionary:
	var done:={}
	for row:Dictionary in lab_results:
		if row.trace!=trace or not refs.has(row.pid): continue
		if row.has("card") and row.card != refs[row.pid]:continue
		if row.has("marks") and row.marks != ev(trace).get("marks",[]):continue
		if row.has("card") or row.result!="nedostatek":done[row.pid]=row
	return done

func undifferentiated() -> bool:
	# A complete filing cabinet is not a separate argument for each answer.
	# Old saves keep their joint list unchanged until the first manual edit.
	if draft.get("sources",{}).is_empty() or dims().size()<2:return false
	var records:=display_evidence()
	if records.size()<4:return false
	for k:String in dims():
		var group:=cited_for(k)
		if records.any(func(record):return record.id not in group):return false
	return true


func draft_filled() -> int:
	var n := 0
	for k: String in dims():
		if String(draft.get(k, "")) != "":
			n += 1
	return n


## Otázky, na které hráč v tomto spisu opravdu odpovídá (podle schématu spisu).
func dims() -> Array:
	return c.get("questions", NG.DIMS) if is_new() else DIMS


func dim_name(k: String) -> String:
	if k=="record":return c.record_prompt
	if is_new():
		return {"who": "Who did it", "item": "With what", "place": "Where it happened", "window": "When it happened", "sync": "The two camera clocks"}[k]
	return DIM_NAMES[k]


func answer_text(k: String, v: String) -> String:
	if k=="record":
		for opt in c.record_options:
			if opt.id==v:return opt.text
		return "—"
	if v == "":
		return "—"
	match k:
		"item":
			for it: Dictionary in c.get("items_list", []):
				if it["id"] == v:
					return it["text"]
		"who":
			return person(v).get("name", v)
		"place":
			return room_name(v)
		"sync":
			for o: Dictionary in c.get("sync_options", []):
				if o["id"] == v:
					return o["text"]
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


## Index otázky v n-tici řešiče.
func _tix(k: String) -> int:
	return (NG.DIMS if is_new() else DIMS).find(k)


static func _unique_dim(sols: Array, i: int, want: String) -> bool:
	if sols.is_empty():
		return false
	for s: Array in sols:
		if s[i] != want:
			return false
	return true


var _decisive_cache := {}


## Podklady, bez kterých by šla odpověď na otázku i zpochybnit (z celé sady stop).
## Reduce one particular set of exhibits until removing any further record
## would make this answer ambiguous. Several different sets can prove it.
func sufficient_exhibits(records: Array, dim: int, answer: String) -> Array:
	var keep:=records.duplicate()
	for e: Dictionary in records:
		if e.kind=="intro":continue
		var rest:=keep.filter(func(item):return item.id!=e.id)
		if _unique_dim(gen().solve(c,rest),dim,answer):keep=rest
	return keep.map(func(item):return item.id)

## The roster needs only membership. Extract the actual records lazily for the open dossier.
func possible_from_read_records() -> Dictionary:
	var possible := {}
	if not is_new() or not has("soupis") or unread.has("soupis"):
		possible[NG.UNKNOWN] = true
		return possible
	for option: Array in gen().solve(c, _read_records_without_traits()):
		possible[option[0]] = true
	return possible

func _read_records_without_traits() -> Array:
	return known_for_solver().filter(func(e): return not unread.has(e.id)).map(func(e): return _without_traits(e))

func read_record_reason(pid: String) -> Array:
	if not is_new() or not has("soupis") or unread.has("soupis"): return []
	var known := _read_records_without_traits()
	var eligible:=func(records: Array) -> bool:
		for option: Array in gen().solve(c,records):
			if option[0] in [pid,NG.UNKNOWN]:return true
		return false
	if eligible.call(known):return []
	var keep:=known.duplicate()
	for e: Dictionary in known:
		var rest:=keep.filter(func(item):return item.id!=e.id)
		if not eligible.call(rest):keep=rest
	return keep.map(func(item):return item.id)

func _without_traits(e: Dictionary) -> Dictionary:
	if not e.get("facts", []).any(func(fa): return String(fa["t"]).begins_with("sig_")):
		return e
	var copy := e.duplicate()
	copy["facts"] = (e["facts"] as Array).filter(func(fa): return not String(fa["t"]).begins_with("sig_"))
	return copy


# ------------------------------------------------------------ v3: stálé charakteristiky
func is_v3() -> bool:
	# Historical S cases also used local generation number 3.
	return is_new() and int(c.get("gen_version", 0)) in [3,4,5,6,7,8,9]

## Characteristic code of a found trace ("" for other records).
func trait_code(id: String) -> String:
	return String(ev(id).get("trait", ""))

func recognised(id: String) -> bool:
	return trait_code(id) != "" and processed.has(id)

## Compare a trace with the Field Guide reference: the characteristic is recognised.
func recognise(id: String) -> void:
	if trait_code(id) == "" or not has(id) or recognised(id):
		return
	processed[id] = true
	lab_log.append("%s recognised as %s" % [ev(id).get("title", id), trait_code(id)])
	changed.emit()

## Records the player has found that connect a trace to the attack.
func trait_links(id: String) -> Array:
	var out := []
	for rid: String in found:
		for fa: Dictionary in ev(rid).get("facts", []):
			if fa["t"] == "sig_link" and id in fa.get("traces", []):
				out.append(rid)
	return out

func set_in_filter(id: String, on: bool) -> void:
	if on and recognised(id):
		trait_filter[id] = true
	else:
		trait_filter.erase(id)
	changed.emit()

## Codes in the player's working hypothesis (only recognised traces).
func filter_codes() -> Array:
	var out := []
	for id: String in trait_filter:
		if recognised(id) and not trait_code(id) in out:
			out.append(trait_code(id))
	out.sort()
	return out

func person_signature(pid: String) -> Array:
	return NG.rules_for(c).signature(pid) if is_v3() else []

func matches_filter(pid: String) -> bool:
	var sig := person_signature(pid)
	for code in filter_codes():
		if not code in sig:
			return false
	return true

## Why a person is shown where they are. Each reason keeps its own kind and source;
## a filter mismatch is never reported as proof.
func why(pid: String) -> Array:
	var out := []
	if pid in c.get("not_involved", []):
		out.append({"kind": "not_involved", "records": ["absent"] if has("absent") else ["uvod"]})
		return out
	var sig := person_signature(pid)
	for id: String in trait_filter:
		if recognised(id) and not trait_code(id) in sig:
			out.append({"kind": "filter", "code": trait_code(id), "records": [id] + trait_links(id), "connected": not trait_links(id).is_empty()})
	var rr := read_record_reason(pid)
	if not rr.is_empty():
		out.append({"kind": "records", "records": rr})
	if marks.get(pid, "") == "out":
		out.append({"kind": "manual", "records": []})
	return out


func decisive(i: int) -> Array:
	if _decisive_cache.has(i):
		return _decisive_cache[i]
	var all := _all_clues()
	var want: String = gen().truth_tuple(c)[i]
	var out := []
	for e: Dictionary in all:
		var rest := all.filter(func(x: Dictionary) -> bool: return x["id"] != e["id"])
		if not _unique_dim(gen().solve(c, rest), i, want):
			out.append(e["id"])
	_decisive_cache[i] = out
	return out


## Nejmenší soubor podkladů, který sám dokládá celé řešení (autorské řešení / kontrola testů).
## Vychází z celého spisu; hráčův stav nemění.
func minimal_support() -> Array:
	var GN = gen()
	var truth: Array = GN.truth_tuple(c)
	var keep: Array = _all_clues()
	var ok := func(set_: Array) -> bool:
		var sols: Array = GN.solve(c, set_)
		for k: String in dims():
			if k=="record":continue
			if not _unique_dim(sols, _tix(k), truth[_tix(k)]):
				return false
		return true
	if not ok.call(keep):
		return []
	for e: Dictionary in keep.duplicate():
		if e["kind"] == "intro":
			continue
		var rest := keep.filter(func(x: Dictionary) -> bool: return x["id"] != e["id"])
		if ok.call(rest):
			keep = rest
	return keep.filter(func(x: Dictionary) -> bool: return x["kind"] != "intro").map(func(x: Dictionary) -> String: return x["id"])


func _excerpt(e: Dictionary) -> String:
	var t: String = String(e["front"]).strip_edges()
	return t if t.length() <= 170 else t.substr(0, 167).strip_edges() + "…"


func _clue_status(id: String) -> String:
	if id in draft["support"] and has(id):
		return "cited"
	return "found" if has(id) else "missed"


## Krátká poznámka, jak naložil hráč s podkladem: přiložil / našel, ale nepřiložil / nenašel (a kde ležel).
func _clue_note(id: String) -> String:
	var e := ev(id)
	if e.is_empty():
		return ""
	match _clue_status(id):
		"cited":
			return "ten jsi k závěru přiložil%s" % _pg("", "a")
		"found":
			return "ten jsi našel%s, ale k závěru nepřiložil%s" % [_pg("", "a"), _pg("", "a")]
	return "ten jsi nenašel%s – ležel: %s" % [_pg("", "a"), e.get("spot_label", room_name(e["room"]))]


## Rod hráče neznáme – texty používají tvar „našel/a“ jen jako neutrální lomítko.
func _pg(m: String, f: String) -> String:
	return m + ("/" + f if f != "" else "")


func _lab_says(trace: String, pid: String) -> String:
	for r: Dictionary in lab_results:
		if r["trace"] == trace and r["pid"] == pid:
			return String(r["result"])
	return ""


func _gname(pid: String, m: String, fem: String) -> String:
	return fem if person(pid).get("gender", "m") == "f" else m


## Proč je chybná odpověď chybná – konkrétní podklad a jeho sdělení.
func _refute(k: String, ans: String, v: Dictionary) -> String:
	if v.is_empty():
		return "Podklady tuto odpověď nevylučují samy o sobě, ale s ostatními zjištěními nesedí."
	var e := ev(v["_src"])
	var src := "„%s“" % e["title"]
	var tail := " Tento podklad máš ve spisu." if has(e["id"]) else " Tento podklad ve spisu chybí – ležel v místnosti „%s“." % room_name(e["room"])
	if is_new() and not has(e["id"]):
		tail = " Tento podklad ve spisu chybí – šel najít: %s." % e.get("spot_label", room_name(e["room"]))
	var t := ""
	if is_new():
		match String(v["t"]):
			"alibi":
				return "%s dokládá, že %s byl%s od %s do %s jinde – po celé rozhodné době. To je alibi." % [src, answer_text("who", ans), _gname(ans, "", "a"),
					NG.tstr(int(v["from"])), NG.tstr(int(v["to"]))] + tail
			"group_alibi":
				return "%s dokládá alibi celé skupiny „%s“; že k ní %s patří, uvádí rozpis směn." % [src, v["group"], answer_text("who", ans)] + tail
			"sync_alibi":
				if c.has("sync_info"):
					var si: Dictionary = c["sync_info"]
					return "Útok je na kameře místa ve %s. Po srovnání hodin podle jediné společné události (dvojí zabzučení ústředny: kamera %s, recepce %s) to na recepci odpovídá %s – a tehdy seděl%s u pultu %s (%s). Nesrovnaný záznam by ukazoval opak." % [
						si["cam_attack"], si["cam_common"], si["rec_common"], si["rec_attack"], _gname(ans, "", "a"), answer_text("who", ans), src] + tail
				return "Po srovnání hodin kamery a recepce podle jedinečné dvojice výpadků světla seděl%s %s v okamžiku útoku u pultu recepce (%s, záznam kamery z místa činu, provozní kniha rozvodny)." % [
					_gname(ans, "", "a"), answer_text("who", ans), src] + tail
			"holder":
				var hn: Array = (v["persons"] as Array).map(func(x: String) -> String: return answer_text("who", x))
				return "%s spolu se seznamem služebních kódů ukazuje, že předmět činu měl%s v rozhodné době %s, ne %s." % [src, "" if hn.size() == 1 else "i", ", ".join(hn), answer_text("who", ans)] + tail
			"blood":
				return "Krev útočníka (%s) má čitelné znaky %s, které %s podle referenční karty nemá." % [src, " · ".join(v["marks"]), answer_text("who", ans)] + tail
			"item":
				return "%s určuje předmět činu jinak: %s." % [src, answer_text("item", v["item"])] + tail
			"circle":
				return "Úvodní spis a soupis vrátnice jmenují všechny uvnitř – jiný člověk dovnitř nemohl." + tail
			"key_holder":
				return _refute_key(ans, v)
			"sync_time":
				var si: Dictionary = c.get("sync_info", {})
				return "Po srovnání hodin podle jediné společné události (kamera %s, recepce %s) a podle hodin recepce seřízených rozhlasem proběhl útok ve %s – mimo interval %s." % [
					si.get("cam_common", "?"), si.get("rec_common", "?"), NG.tstr(int(v["at"]), true), ans] + tail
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


## Co samotné přílohy dokazují k jedné otázce (zbývající možnosti).
func _proves_text(k: String, sols: Array, left: Dictionary) -> String:
	if sols.is_empty():
		return "Přílohy si navzájem odporují."
	var names: Array = left.keys().map(func(x: String) -> String: return "neznámý člověk zvenčí" if x == NG.UNKNOWN else answer_text(k, x))
	if names.size() == 1:
		return "Tvé přílohy samy dokazují: %s." % names[0]
	if names.size() > 6:
		return "Tvé přílohy nechávají otevřených %d možností – nikoho podstatně nevylučují." % names.size()
	return "Tvé přílohy připouštějí: %s." % ", ".join(names)


## Stopa obviněného bez spojení s činem: doložená je jen přítomnost (krev) nebo kontakt (otisk).
func _presence_note(ans: String, sup: Array) -> String:
	var t := ""
	for id: String in sup:
		var e := ev(id)
		if not e["kind"] in ["sample", "print"] or _lab_says(id, ans) != "shoda":
			continue
		if e["kind"] == "sample":
			var work: String = String(person(ans).get("workroom", ""))
			t += "Krev %s (%s) se shoduje s kartou – %s. Dokládá ale jen, že tam %s krvácel%s%s. " % [e.get("code", ""), e.get("spot_label", ""), answer_text("who", ans),
				answer_text("who", ans), _gname(ans, "", "a"), (" (v místnosti „%s“ navíc běžně pracuje)" % room_name(work)) if work != "" else ""]
			var oh := ev("ohledani")
			if not oh.is_empty() and oh["facts"].any(func(f: Dictionary) -> bool: return f["t"] == "attacker_bled") and not "ohledani" in sup:
				t += "S činem ji spojuje teprve ohledání (útočník se při zápase pořezal); %s. " % _clue_note("ohledani")
		else:
			t += "Otisk %s dokládá, že se %s předmětu dotýkal%s – ne kdy. " % [e.get("code", ""), answer_text("who", ans), _gname(ans, "", "a")]
	return t


## Obvinění, které klíčová stopa vyvrací: kdo měl klíč v rozhodné době. Text se skládá
## z hráčových skutečných nálezů (laboratoř, výdejka, vrácení) – nic si nevymýšlí.
func _refute_key(ans: String, v: Dictionary) -> String:
	var who := answer_text("who", ans)
	var holders: Array = (v["persons"] as Array).map(func(x: String) -> String: return answer_text("who", x))
	var parts := []
	var pz := ev("pouzdro")
	if not pz.is_empty() and pz.get("print_of", "") == ans:
		if _lab_says("pouzdro", ans) == "shoda":
			parts.append("Správně jsi určil%s, komu patří otisk na pouzdře – %s. Ten dokládá, že se %s pouzdra dotýkal%s – ne kdy, ani že klíč držel%s v rozhodné době." % [_pg("", "a"), who, who, _gname(ans, "", "a"), _gname(ans, "", "a")])
		elif has("pouzdro"):
			parts.append("Otisk na pouzdře patří %s (shodu ukáže porovnání s daktyloskopickou kartou). Dokládá kontakt s pouzdrem, ne čas." % who)
		else:
			parts.append("Na pouzdře klíče je otisk %s – pouzdro jsi nesebral%s (leželo: %s). Otisk by dokládal kontakt, ne čas." % [who, _pg("", "a"), pz.get("spot_label", "")])
	var vk := ev("vydejka_klic")
	var held_before := false
	for kh: Dictionary in _key_facts("key_hold"):
		if kh["person"] == ans and kh["_src"] == "vydejka_klic":
			held_before = true
	if held_before and not vk.is_empty():
		parts.append("Z výdejky vyplývá, že %s měl%s stejný klíč už dřív (%s)." % [who, _gname(ans, "", "a"), _clue_note("vydejka_klic")])
	for rid: String in ["vraceni", "kontrola_tabule"]:
		var re := ev(rid)
		if re.is_empty():
			continue
		parts.append("Pro držení v rozhodnou dobu je důležitý podklad „%s“ – klíč se vrátil na tabuli dřív, než čin začal; %s." % [re["title"], _clue_note(rid)])
	for sid: Variant in v.get("srcs", [v["_src"]]):
		var se := ev(String(sid))
		if not se.is_empty() and String(sid) != "vydejka_klic":
			parts.append("V rozhodné době klíč držel%s %s – „%s“; %s." % ["" if holders.size() > 1 else _gname(c["truth"]["person"], "", "a"), ", ".join(holders), se["title"], _clue_note(String(sid))])
			break
	if parts.is_empty():
		return "Do zamčené místnosti vešel jen ten, kdo měl v rozhodné době klíč: %s." % ", ".join(holders)
	return " ".join(parts)


func _key_facts(t: String) -> Array:
	var out := []
	for e: Dictionary in c["evidence"]:
		for f: Dictionary in e["facts"]:
			if f["t"] == t:
				var ff := f.duplicate()
				ff["_src"] = e["id"]
				out.append(ff)
	return out


## Otázka na srovnání hodin (pravidla v2, spisy se dvěma záznamy).
func _grade_sync(ans: String, sup: Array) -> Dictionary:
	var si: Dictionary = c.get("sync_info", {})
	var off: int = int(si.get("off", 0))
	var d_off := "%d min %02d s" % [absi(off) / 60, absi(off) % 60]
	var ahead := "napřed" if off > 0 else "pozadu"
	var need := ["zaznam_mista", "zaznam_recepce", "vypadky"]
	var dec := []
	for id: String in need:
		var e := ev(id)
		dec.append({"id": id, "title": e["title"], "room": room_name(e["room"]), "where": e.get("spot_label", ""), "excerpt": _excerpt(e), "status": ("cited" if id in sup else ("found" if has(id) else "missed"))})
	var common := "Společná událost – dvojí zabzučení ústředny s cvaknutím relé – je na kameře v %s a na recepci v %s, takže kamera jde o %s %s." % [si.get("cam_common", "?"), si.get("rec_common", "?"), d_off, ahead]
	if ans == "":
		return {"state": ST_EMPTY, "why": "Otázka zůstala bez odpovědi. " + common, "decisive": dec}
	if ans == "spravne":
		var miss := need.filter(func(id: String) -> bool: return not id in sup)
		if miss.is_empty():
			return {"state": ST_OK, "why": "Posun i jeho směr sedí a přiložené záznamy s provozní knihou ho dokládají. " + common, "decisive": dec}
		return {"state": ST_WEAK, "why": "Posun sedí, ale bez přiložených podkladů %s ho nikdo neověří (jen podle nich je jisté, že jde o tutéž chvíli). " % ", ".join(miss.map(func(id: String) -> String: return "„%s“ (%s)" % [ev(id)["title"], _clue_note(id)])), "decisive": dec}
	var why := ""
	match ans:
		"obracene":
			why = "Obrátil%s jsi znaménko. %s Čas z kamery proto převedeš na recepci tak, že %s %s. Útok je na kameře v %s, na recepci tedy v %s – ne v čase, který vyjde s opačným znaménkem. V tu chvíli seděl%s u pultu %s." % [
				_pg("", "a"), common, "odečteš" if off > 0 else "přičteš", d_off, si.get("cam_attack", "?"), si.get("rec_attack", "?"),
				_gname(si.get("real_person", ""), "", "a"), answer_text("who", si.get("real_person", ""))]
		"jednotlive":
			why = "Jednotlivé krátké výpadky byly podle provozní knihy během noci několikrát – kamera má svůj ve %s, recepce ve %s, ale jsou to dva různé výpadky (bez zabzučení ústředny). Posun z nich nevychází. %s" % [si.get("cam_single", "?"), si.get("rec_single", "?"), common]
		"nelze":
			why = "Srovnat to jde: provozní kniha rozvodny uvádí jediný dvojitý výpadek se zabzučením ústředny (%s). %s" % [_clue_note("vypadky"), common]
		_:
			why = common
	return {"state": ST_WRONG, "why": why, "decisive": dec}


## Vyhodnotí odevzdaný protokol. Každá ze čtyř otázek dostane jeden ze čtyř stavů.
func grade() -> Dictionary:
	var GN = gen()
	var truth: Array = GN.truth_tuple(c)
	var known:=known_for_solver()
	var all_facts:=_facts(_all_clues())
	var blanket:=undifferentiated()
	var dims_out := []
	var ok_n := 0
	for k: String in dims():
		var sup: Array = cited_for(k).filter(func(id: String) -> bool: return has(id))
		if k=="record":
			var row:=preload("res://scripts/cases/nc_gen_v9.gd").evaluate(self,sup) if c.get("gen_version")==9 else preload("res://scripts/cases/nc_gen_v8.gd").evaluate(self,sup)
			if row.state==ST_OK:ok_n+=1
			dims_out.append(row)
			continue
		var attached := known.filter(func(e: Dictionary) -> bool: return e["id"] in sup or e["kind"] == "intro")
		var sols: Array = GN.solve(c, attached)
		var person_origins := {}
		var sample_only := false
		for e: Dictionary in attached:
			for fa: Dictionary in e["facts"]:
				if fa["t"] in GN.PERSON_FACTS:
					person_origins[e["origin"]] = true
		for id: String in sup:
			var se := ev(id)
			if se["kind"] == "sample" and se.get("sample_of", "victim") == draft["who"]:
				sample_only = person_origins.is_empty()
		var i := _tix(k)
		var ans := String(draft.get(k, ""))
		if k == "sync":
			var gs := _grade_sync(ans, sup)
			if gs["state"] == ST_OK:
				ok_n += 1
			dims_out.append({"key": k, "name": dim_name(k), "answer": ans, "answer_text": answer_text(k, ans), "truth_text": answer_text(k, "spravne"),
				"source_ids":sup.duplicate(),"state": gs["state"], "why": gs["why"], "decisive": gs["decisive"]})
			continue
		var dec := []
		var exhibits:Array=sufficient_exhibits(attached,i,ans) if ans==truth[i] and _unique_dim(sols,i,ans) else sufficient_exhibits(_all_clues(),i,truth[i])
		for id: String in exhibits:
			var e := display_ev(id)
			if e["kind"] == "intro":
				continue   # úvodní spis je přiložený vždy
			dec.append({"id": id, "title": e["title"], "room": room_name(e["room"]), "where": e.get("spot_label", room_name(e["room"])),
				"excerpt": _excerpt(e), "status": ("cited" if id in sup else ("found" if has(id) else "missed"))})
		var st := ""
		var why := ""
		var counter_record := ""
		var counter_t := ""
		if ans == "":
			st = ST_EMPTY
			why = "Otázka zůstala bez odpovědi."
		elif ans != truth[i]:
			st = ST_WRONG
			var h := truth.duplicate()
			h[i] = ans
			var violation: Dictionary = GN.violation(h, all_facts)
			counter_record = violation.get("_src", "")
			counter_t = String(violation.get("t", ""))
			if counter_t == "sig":
				counter_t = "sig:" + String(violation.get("code", ""))
			why = _refute(k, ans, violation)
		else:
			var unique := _unique_dim(sols, i, truth[i])
			if k == "who" and person_origins.size() < 2 and not is_new():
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
						miss.append("„%s“ (nenalezeno, %s)" % [d["title"], d["where"]] if is_new() else "„%s“ (nenalezeno, místnost %s)" % [d["title"], d["room"]])
				if k == "who" and sample_only and not is_new():
					why = "Odpověď sedí, ale opíráš ji hlavně o krevní stopu. Shoda vzorku dokládá jeho původ, ne vinu. "
				elif k == "who" and person_origins.size() < 2 and not is_new():
					why = "Odpověď sedí, ale osobu musí potvrdit aspoň dva nezávislé prameny (ne dva opisy jednoho záznamu). "
				elif k == "who" and is_new():
					var rest := {}
					for sl: Array in sols:
						rest[sl[0]] = true
					var others: Array = rest.keys().filter(func(x: String) -> bool: return x != ans and x != NG.UNKNOWN).map(func(x: String) -> String: return answer_text("who", x))
					var nrest := others.size()
					if not rest.has(ans) and not others.is_empty():
						why = "Správné jméno, ale z přiložených podkladů vychází někdo jiný: %s. Tvé přílohy tedy obvinění nepodpírají. " % ", ".join(others)
					else:
						why = "Správný tip, ale přiložené podklady nevylučují %d %s%s. " % [nrest, "další jméno" if nrest == 1 else ("další jména" if nrest < 5 else "dalších jmen"),
							(" (%s)" % ", ".join(others)) if not others.is_empty() and others.size() <= 4 else ""]
					why += _presence_note(ans, sup)
				else:
					why = "Odpověď sedí, ale přiložené podklady ji samy neprokazují. "
				if not miss.is_empty():
					why += "Chybělo: " + "; ".join(miss) + "."
				elif k == "place" and has("vzorek") and not analysed.has("vzorek"):
					why += "Vzorek z místa činu zůstal neanalyzovaný."
		var left := {}
		for sl: Array in sols:
			left[sl[i]] = true
		dims_out.append({"key": k, "name": dim_name(k), "answer": ans, "answer_text": answer_text(k, ans), "truth_text": answer_text(k, truth[i]),
			"source_ids":sup.duplicate(),"state": st, "why": why, "decisive": dec,
			"possible_ids": left.keys(), "counter_record": counter_record, "counter_t": counter_t, "proves": _proves_text(k, sols, left)})
	if blanket:
		for row:Dictionary in dims_out:
			if row.state == ST_OK:
				row.state=ST_WEAK
				row.blanket=true
				row.why="The same complete file was cited for every answer. Identify which records support each conclusion."
				ok_n-=1
	var sup_list := []
	for id: String in draft["support"]:
		sup_list.append(ev(id).get("title", id))
	var out := {"dims": dims_out, "ok": ok_n, "solved": ok_n == dims().size(), "support": sup_list, "found": found_evidence().size(), "evidence_counts": true,
		"total": record_total(), "answered": draft_filled(), "date": Time.get_datetime_string_from_system(false, true),
		"story": c["story"], "consequence": c["consequence"], "decisive_text": c.get("decisive", ""), "known": c.get("known", ""), "report": c.get("report", "")}
	if is_new():
		if c.has("record_scene") and has("service_audio"):
			var tape:=preload("res://scripts/cases/ap2_tape.gd")
			var excerpts:Dictionary=tape.state(self,"service_audio")
			out.tape_notes=excerpts.duplicate(true)
		out["of"] = dims().size()
		out["links"] = c.get("links", [])
		var ws: String = dims_out[0]["state"] if not dims_out.is_empty() and dims_out[0]["key"] == "who" else ""
		out["verdict"] = {ST_OK: "Doložené obvinění", ST_WEAK: "Správný tip bez dostatečné opory", ST_WRONG: "Chybné obvinění", ST_EMPTY: "Bez obvinění"}.get(ws, "")
		out["culprit"] = person(c["truth"]["person"]).get("name", "")
		if c.get("night",{}).has("watch"):
			out.watch_note=inquiry.get("watch_note",{}).duplicate()
	return out


## Odevzdání: vyhodnotí protokol a uzavře spis (výsledek se uloží do archivu).
func submit() -> Dictionary:
	if not result.is_empty():return result
	result = grade()
	solved = result["solved"]
	attempts.append({"who": draft["who"], "text": "%d ze %d odpovědí doloženo" % [int(result["ok"]), dims().size()]})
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
	return {"inquiry":inquiry, "scene_edition":survey.get("edition",2),"schema": SCHEMA, "field_photos":field_photos, "case": c, "found": found, "found_info": found_info, "unread": unread, "analysed": analysed,
		"lab_log": lab_log, "heard": heard, "asked": asked, "links": links, "notes": notes, "hints_used": hints_used,
		"attempts": attempts, "solved": solved, "played_events": played_events, "opened_doors": opened_doors, "door_open": door_open,
		"map_revision": map_revision, "held_tool":held_tool, "field_camera_active":field_camera_active, "packed_deck":packed_deck, "terminal_view":terminal_view, "pin_drafts":pin_drafts, "instrument_power": instrument_power, "player": [player_pos.x, player_pos.y, player_pos.z, player_yaw], "play_time": play_time, "last_room": last_room, "marks": marks,
		"draft": draft, "result": result, "run_id": run_id, "pins": pins, "lab_results": lab_results, "processed": processed,
		"timeline_notes": timeline_notes, "seen": seen, "intro_seen": intro_seen, "trait_filter": trait_filter,
		"generator_version": int(c.get("gen_version", 0)), "catalog_version": int(c.get("catalog_version", 0)),
		"inventory": GameState.inventory, "saved_at": Time.get_datetime_string_from_system(false, true)}


static func from_dict(d: Dictionary):
	var f = load("res://scripts/cases/case_file.gd").new(d["case"],int(d.get("scene_edition",1)))
	f.found = d.get("found", [])
	f.found_info = d.get("found_info", {})
	f.inquiry = d.get("inquiry", {})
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
	f.map_revision = str(d.get("map_revision",""))
	f.held_tool = str(d.get("held_tool",""))
	f.field_camera_active = bool(d.get("field_camera_active",false))
	f.terminal_view = d.get("terminal_view",{})
	f.pin_drafts = d.get("pin_drafts",{})
	f.packed_deck = bool(d.packed_deck) if d.has("packed_deck") else Career.player_upgraded()
	f.instrument_power = d.get("instrument_power",false)
	f.player_pos = Vector3(p[0], p[1], p[2])
	f.player_yaw = float(p[3])
	f.play_time = float(d.get("play_time", 0.0))
	f.last_room = String(d.get("last_room", ""))
	f.marks = d.get("marks", {})
	var dr: Dictionary = d.get("draft", {})
	for k: String in f.draft:
		if dr.has(k):
			f.draft[k] = dr[k]
	if dr.get("sources",{}) is Dictionary and not dr.get("sources",{}).is_empty():
		f.draft.sources={}
		for key:String in f.dims():
			var ids:Array=[]
			for id in dr.sources.get(key,[]):
				if id is String and id in f.draft.support and f.has(id) and id not in ids:ids.append(id)
			f.draft.sources[key]=ids
	if dr.has("sync"):f.draft.sync=dr.sync
	if dr.has("record"):f.draft.record=dr.record
	f.result = d.get("result", {})
	f.run_id = String(d.get("run_id", ""))
	var photo:=preload("res://scripts/cases/field_photo.gd")
	var owner_key:=photo.account() if not d.get("field_photos",[]).is_empty() else ""
	for shot in d.get("field_photos",[]):
		if shot is Dictionary and photo.belongs(shot,f,owner_key):f.field_photos.append(shot)
	f.pins = d.get("pins", {})
	f.lab_results = d.get("lab_results", [])
	f.processed = d.get("processed", {})
	f.timeline_notes = d.get("timeline_notes", [])
	f.seen = d.get("seen", {})
	f.intro_seen = bool(d.get("intro_seen", false))
	f.trait_filter = d.get("trait_filter", {})
	return f


static func save_path() -> String:
	return save_path_override if save_path_override != "" else DataDir.p("case_save.json")


## Keep the last complete generation beside the live case. No partially
## written file is ever a candidate. The backup belongs to this run only.
static func _slot(path:String) -> Dictionary:
	if not FileAccess.file_exists(path):return {}
	var stream:=FileAccess.open(path,FileAccess.READ)
	if not stream:return {}
	var parser:=JSON.new()
	if parser.parse(stream.get_as_text())!=OK:return {}
	var d:Variant=parser.data
	if not d is Dictionary or int(d.get("schema",0))!=SCHEMA:return {}
	if not d.get("case") is Dictionary or not d.get("found") is Array:return {}
	if not d.case.get("evidence") is Array or str(d.case.get("code","")).is_empty():return {}
	return d

func save() -> bool:
	return write_snapshot(ProjectSettings.globalize_path(save_path()), to_dict())


# Shared by synchronous checkpoints and the field writer. No scene nodes,
# autoloads or references to a live case are accessed from the worker.
static func write_snapshot(path: String, snapshot: Dictionary) -> bool:
	var tmp:=path+".tmp"
	var stream:=FileAccess.open(tmp,FileAccess.WRITE)
	if not stream:return false
	var payload:=JSON.stringify(snapshot)
	stream.store_string(payload)
	stream.flush()
	var ok:=stream.get_error()==OK and stream.get_position()==payload.to_utf8_buffer().size()
	stream.close()
	if not ok or FileAccess.get_file_as_string(tmp)!=payload or _slot(tmp).is_empty():return false
	var previous:=_slot(path)
	if not previous.is_empty():
		var same:bool=previous.case.code==snapshot.case.code and str(previous.get("run_id",""))==snapshot.run_id
		if same:
			if DirAccess.copy_absolute(path,path+".prev.tmp")!=OK:return false
			if FileAccess.get_sha256(path)!=FileAccess.get_sha256(path+".prev.tmp"):return false
			if DirAccess.rename_absolute(path+".prev.tmp",path+".prev")!=OK:return false
		elif FileAccess.file_exists(path+".prev"):
			if DirAccess.remove_absolute(path+".prev")!=OK:return false
	elif FileAccess.file_exists(path) and _slot(path+".prev").is_empty():
		# Preserve a damaged single-generation legacy slot for manual repair.
		return false
	return DirAccess.rename_absolute(tmp,path)==OK and FileAccess.get_file_as_string(path)==payload

static func has_save() -> bool:
	return FileAccess.file_exists(save_path()) or FileAccess.file_exists(save_path()+".prev")

static func load_save() -> Dictionary:
	var live:=_slot(save_path())
	if not live.is_empty():return live
	return _slot(save_path()+".prev")

static func clear_save() -> void:
	for suffix in [".prev",".tmp",".prev.tmp",""]:
		var path:String=save_path()+suffix
		if FileAccess.file_exists(path):DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
