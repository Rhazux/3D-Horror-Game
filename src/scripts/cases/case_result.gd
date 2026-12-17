class_name CaseResult
extends Control
## Výsledek odevzdaného protokolu. Stejná obrazovka se otevírá po odchodu z nemocnice
## i z archivu. Obsahuje rozuzlení – je to spoiler.

signal action(act: String)   # novy / menu / zpet

const P := preload("res://scripts/cases/case_paper_ui.gd")
const Text := preload("res://scripts/cases/result_text.gd")
const STATE_COL := {"Správně doloženo": Color("#1e5a3c"), "Správně, chybí opora": Color("#8a5a12"), "Chybný závěr": Color("#a3241c"), "Bez odpovědi": Color("#5b5246")}
const STATUS_TXT := {"cited": ["✔", "nalezeno a přiloženo"], "found": ["◐", "nalezeno, nepřiloženo"], "missed": ["✗", "nenalezeno"]}

var _scroll: ScrollContainer
var _box: VBoxContainer
var _first_btn: Button
var _archive_case:Dictionary={}
var _archive_view:=false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP


## r = výsledek z CaseFile.grade(); meta = {title, code, attempt_no, pav_name}; from_archive mění tlačítka.
func show_result(r: Dictionary, meta: Dictionary, from_archive := false, note := "") -> void:
	for ch in get_children():
		remove_child(ch)
		ch.queue_free()
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.03, 0.03, 0.94)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 160)
	for side: String in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 40)
	add_child(margin)
	var pan := P.panel(P.PAPER, P.INK, 0)
	margin.add_child(pan)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pan.add_child(_scroll)
	var inner := MarginContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side: String in ["left", "right", "top", "bottom"]:
		inner.add_theme_constant_override("margin_" + side, 44)
	_scroll.add_child(inner)
	_box = VBoxContainer.new()
	_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_box.add_theme_constant_override("separation", 14)
	inner.add_child(_box)
	var c: Dictionary = meta.get("case", {})
	if c.is_empty() and String(meta.get("code", "")).begins_with("N"):
		var original := Text.Brief.Generator.from_code(meta.code)
		if original.get("title", "") == meta.get("title", "") and original.has("truth"):
			c = original
			var places: Dictionary = meta.get("locations",{})
			for record: Dictionary in c.get("evidence",[]):
				if places.has(record.id):
					for k in ["field_model","field_sector","field_location"]:
						if places[record.id].has(k):record[k]=places[record.id][k]
	if c.get("gen") == "N" and int(c.get("gen_version", 0)) in [1, 2, 3, 4, 5, 6, 7, 8, 9]:
		var brief := Text.Brief.view(c)
		meta = meta.duplicate()
		meta.title = brief.title
		meta.pav_name = brief.pav_name
		r = Text.view(r, c)
	if String(meta.get("code", c.get("code", ""))).begins_with("S"):
		if c.is_empty():
			var generated := CaseGenerator.from_code(meta.code)
			if generated.get("title") == meta.get("title"):
				c = generated
		meta = meta.duplicate()
		meta.title = Text.Brief.Terms.Legacy.text(meta.title)
		meta.pav_name = Text.Brief.Terms.Legacy.text(meta.get("pav_name", ""))
		r = Text.Brief.Terms.Legacy.result(r, c)
	_archive_case=c
	_archive_view=from_archive
	_header(r, meta)
	_summary(r)
	_award(r, meta, from_archive)
	if note != "":
		_box.add_child(P.lbl(note, 22, P.RED, "semi", true))
	_box.add_child(P.rule())
	var row := HFlowContainer.new()
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	var acts := [["zpet", tr("result.archive")]] if from_archive else [["novy", tr("result.new")], ["menu", tr("result.menu")]]
	if not from_archive:
		if not r.get("solved",false) and r.has("reward") and meta.get("can_revise",false):acts.push_front(["revise","Revise report"])
		acts.append(["workshop","Open workshop"])
		acts.append(["try","Try in office"])
	_first_btn = null
	for a: Array in acts:
		var b := P.button(a[1], 26, a[0] == "novy")
		var act: String = a[0]
		b.pressed.connect(func() -> void: action.emit(act))
		row.add_child(b)
		if _first_btn == null:
			_first_btn = b
	_box.add_child(row)
	var reveal:=P.button("Show full reconstruction",23)
	var details:=VBoxContainer.new()
	details.add_theme_constant_override("separation",14)
	details.hide()
	_box.add_child(reveal)
	_box.add_child(details)
	reveal.pressed.connect(_reveal.bind(r,reveal,details))
	show()
	_scroll.scroll_vertical = 0


func _listen(case_data:Dictionary,report:Dictionary,at_ms:int,side_b:=false)->void:
	var copy:Dictionary=case_data.duplicate(true)
	var record:Dictionary={}
	for e in copy.evidence:
		if e.id=="service_audio":record=e
	if record.is_empty():return
	var tape:=preload("res://scripts/cases/ap2_tape.gd")
	if side_b:
		record.recording=tape.new_tape("reverse","Lost property   /   Side B",str(record.recording.origin_id)+"-B")
	var replay=preload("res://scripts/cases/case_file.gd").new(copy)
	replay.collect(record.id,record.room,0.)
	var journal:=tape.state(replay,record.id)
	if not side_b:journal.merge(report.get("tape_notes",{}).duplicate(true),true)
	journal.ms=at_ms
	journal.selected=-1
	replay.result=report.duplicate()
	var player=preload("res://scripts/cases/case_player.gd").new()
	add_child(player)
	player.setup(replay,false)
	player.closed.connect(player.queue_free)
	player.open_player(record.id)

func _archive_audio(r:Dictionary,details:VBoxContainer)->void:
	if not _archive_case.has("record_scene") or not r.has("tape_notes"):return
	var tape:=preload("res://scripts/cases/ap2_tape.gd")
	var marks:Dictionary=r.tape_notes
	for line in tape.master(_archive_case.record_scene).cues:
		if not marks.get("cites",{}).has(line[5]):continue
		var b:=P.button("▶   "+tape.timecode(line[0])+"    "+tape.role_name(line[2]),21)
		b.pressed.connect(_listen.bind(_archive_case,r,line[0]))
		details.add_child(b)
		details.add_child(P.lbl(line[3],22,P.INK,"body",true))
		if marks.get("notes",{}).has(line[5]):details.add_child(P.lbl(marks.notes[line[5]],23,P.INK_BLUE,"italic",true))
	if _archive_view and r.get("solved",false) and _archive_case.record_scene=="intercom":
		var reverse:=P.button("Lost property   /   Glasses case   •   Play side B",22)
		reverse.pressed.connect(_listen.bind(_archive_case,r,0,true))
		details.add_child(reverse)

func _summary(r:Dictionary)->void:
	var used:=PackedStringArray()
	var finding:=""
	for dim:Dictionary in r.get("dims",[]):
		if dim.get("state","")!=Career.PROVED:continue
		for e:Dictionary in dim.get("decisive",[]):
			if e.get("status","")=="cited" and not used.has(e.title):used.append(e.title)
		if finding.is_empty():finding=dim.get("proves","")
	if not used.is_empty():
		_box.add_child(P.lbl("Your supporting records   ·   "+"  +  ".join(used.slice(0,2)),24,P.GREEN,"semi",true))
	if not finding.is_empty():_box.add_child(P.lbl(finding,22,P.INK_BLUE,"body",true))
	for dim:Dictionary in r.get("dims",[]):
		if dim.get("state","")==Career.PROVED:
			_box.add_child(P.lbl("%s   ·   %s"%[str(dim.get("name","")).to_upper(),dim.get("answer_text","")],22,P.GREEN,"semi",true))
			continue
		var why:="Check your answer against another independent source."
		match dim.get("state",""):
			"Správně, chybí opora":why="Your choice fits. The attached records still allow another explanation."
			"Bez odpovědi":why="You left this answer open."
			"Chybný závěr":why="This choice conflicts with the record. Check your sources again."
		if dim.get("blanket",false):why="Choose only the sources that support this answer."
		_box.add_child(P.lbl("%s   ·   %s\n%s"%[str(dim.get("name","")).to_upper(),dim.get("answer_text",""),why],22,P.INK,"semi",true))

func _reveal(r:Dictionary,button:Button,details:VBoxContainer)->void:
	if details.get_child_count()==0:
		var parent:=_box
		_box=details
		if r.has("culprit"):_box.add_child(P.lbl(tr("result.culprit").format({"person":r.culprit}),28,P.INK,"semi"))
		for dim:Dictionary in r.get("dims",[]):_dim(dim)
		_reconstruction(r)
		if _archive_case.get("night",{}).has("watch"):
			var sense:=preload("res://scripts/cases/night_senses.gd")
			var scene:Dictionary=_archive_case.night
			var answer:Dictionary=r.get("watch_note",{})
			var eye:String=sense.SIGHT[int(answer.see)] if answer.get("see",-1) in [0,1,2,0.,1.,2.] else "Unmarked"
			var ear:String=sense.SOUND[int(answer.hear)] if answer.get("hear",-1) in [0,1,2,0.,1.,2.] else "Unmarked"
			_box.add_child(P.rule())
			_box.add_child(P.lbl("WITNESS CHECK   /   "+scene.history.people[scene.watch.watch].name,22,P.RED,"semi",true))
			_box.add_child(P.lbl("Your field note   ·   "+eye+"   /   "+ear,19,P.INK_BLUE,"body",true))
			_box.add_child(P.lbl(sense.finding(scene.watch),21,P.INK,"body",true))
			_box.add_child(P.lbl("On the round   ·   "+scene.history.people[scene.watch.worker].name+"   /   “"+scene.watch.line+"”",18,P.GREEN,"semi",true))
		_shift_reader()
		_archive_audio(r,details)
		_box=parent
	details.visible=not details.visible
	button.text="Hide full reconstruction" if details.visible else "Show full reconstruction"

func _header(r: Dictionary, meta: Dictionary) -> void:
	_box.add_child(P.lbl(tr("result.heading"), 18, P.RED, "type"))
	_box.add_child(P.lbl(String(meta.get("title", "")).to_upper(), 50, P.INK, "title", true))
	var sub := tr("result.case").format({"code": meta.get("code", "")})
	if int(meta.get("attempt_no", 0)) > 0:
		sub += tr("result.attempt").format({"number": int(meta.attempt_no)})
	if String(meta.get("pav_name", "")) != "":
		sub += " · " + String(meta["pav_name"])
	sub += tr("result.filed").format({"date": String(r.get("date", "")).left(16).replace("T", " ")})
	_box.add_child(P.lbl(sub, 20, P.INK_SOFT, "type"))
	var ok := int(r.get("ok", 0))
	var of := int(r.get("of", 4))
	if r.get("reward",{}).get("rules",0)==Career.TARIFF:
		var title:String={"complete":"Fully documented","accusation":"Accusation supported · file incomplete","finding":"Partial finding","guess":"Unsubstantiated choice","submitted":"Report filed"}.get(r.reward.get("assessment",""),"Report filed")
		_box.add_child(P.lbl(title,36,P.GREEN if r.solved else P.RED,"title",true))
	elif r.has("verdict") and not r.dims.is_empty():
		_box.add_child(P.lbl(tr("result.verdict." + String(Text.STATES[r.dims[0].state])).to_upper(), 40, P.GREEN if r["verdict"] == "Doložené obvinění" else P.RED, "title"))
	var verdict := tr("result.score").format({"count": ok, "total": of})
	_box.add_child(P.lbl(verdict, 30, P.GREEN if ok == of else P.INK, "semi"))
	_box.add_child(P.lbl(tr("result.progress").format({"found": int(r.get("found", 0)), "total": int(r.get("total", 0)), "cited": r.get("support", []).size(), "answered": int(r.get("answered", 0)), "questions": of}), 20, P.INK_SOFT, "type"))
	var sup: Array = r.get("support", [])
	_box.add_child(P.lbl(tr("result.attachments").format({"items": ", ".join(sup) if not sup.is_empty() else tr("result.none")}), 20, P.INK_SOFT, "body", true))
	_box.add_child(P.rule())


func _dim(d: Dictionary) -> void:
	var st: String = d["state"]
	var col: Color = STATE_COL.get(st, P.INK)
	var pan := P.panel(Color(P.PAPER_DARK, 0.55), col, 18, 2)
	_box.add_child(pan)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	pan.add_child(v)
	var head := HBoxContainer.new()
	head.add_child(P.lbl(String(d["name"]).to_upper(), 28, P.INK, "title", true))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(sp)
	head.add_child(P.lbl(tr("result.state." + String(Text.STATES.get(st, "empty"))).to_upper(), 24, col, "title"))
	v.add_child(head)
	var ans := tr("result.yours").format({"answer": d.answer_text})
	if st != "Správně doloženo" and st != "Správně, chybí opora":
		ans += "   ·   " + tr("result.correct").format({"answer": d.truth_text})
	v.add_child(P.lbl(ans, 24, P.INK, "semi", true))
	if d.has("sources"):
		var summary:String=", ".join(d.sources) if not d.sources.is_empty() else "None"
		v.add_child(P.lbl("Your sources for this answer  ·  "+summary,22,P.INK,"semi",true))
	if String(d.get("proves", "")) != "" and st != "Bez odpovědi":
		v.add_child(P.lbl(String(d["proves"]), 22, P.INK_SOFT, "semi", true))
	v.add_child(P.lbl(String(d["why"]), 22, P.INK_BLUE, "body", true))
	var dec: Array = d.get("decisive", [])
	if dec.is_empty():
		return
	var tog := P.button(tr("result.decisive").format({"count": dec.size(), "arrow": "▸"}), 18)
	v.add_child(tog)
	var list := VBoxContainer.new()
	list.visible = st != "Správně doloženo"   # u mezery ukaž rovnou, co chybělo a kde to leželo
	tog.text = tr("result.decisive").format({"count": dec.size(), "arrow": "▾" if list.visible else "▸"})
	list.add_theme_constant_override("separation", 6)
	v.add_child(list)
	for e: Dictionary in dec:
		var s: Array = STATUS_TXT.get(e["status"], ["·", ""])
		list.add_child(P.lbl("%s  „%s“ – %s · %s" % [s[0], e["title"], tr("result." + String(e.status)), e.get("where", String(e["room"]))], 21, P.INK, "semi", true))
		list.add_child(P.lbl(String(e["excerpt"]), 21, P.INK_SOFT, "semi", true))
	tog.pressed.connect(func() -> void:
		list.visible = not list.visible
		tog.text = tr("result.decisive").format({"count": dec.size(), "arrow": "▾" if list.visible else "▸"}))


func _award(r: Dictionary, meta: Dictionary, from_archive: bool) -> void:
	var p := Career.load_profile()
	var rw: Dictionary = r.get("reward",{})
	var box := P.panel(P.PAPER_DARK, P.INK_BLUE, 16, 2)
	_box.add_child(box)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation",7)
	box.add_child(rows)
	if not rw.is_empty() and rw.has("rules"):
		var rid := String(meta.get("run_id", rw.get("run_id","")))
		var posted: bool = p.claimed.has(rid) if from_archive else r.get("career",{}).get("saved",false)
		if posted:
			var credit: Dictionary = p.claimed.get(rid,rw)
			if credit.has("xp_after"):
				var badge:=preload("res://scripts/cases/service_badge.gd").new()
				var view:={"xp":int(credit.xp_after),"coins":int(credit.coins_after)}
				rows.add_child(badge)
				badge.refresh(view,740,GameState.text_large)
				if not from_archive and not rid.is_empty() and not get_tree().has_meta("receipt_"+rid.sha256_text()):
					get_tree().set_meta("receipt_"+rid.sha256_text(),true)
					if credit.level_after>credit.level_before:GameState.play_2d("latch_press",-12,.87)
					if not GameState.calm_motion and credit.xp>0:
						var transition:=badge.create_tween()
						transition.tween_method(func(value:float):
							view.xp=roundi(value)
							badge.refresh(view,740,GameState.text_large),float(credit.xp_before),float(credit.xp_after),.85)
			var line := "Filed award   +%d XP   ·   +%d Coins" % [int(credit.xp),int(credit.coins)]
			if not rw.get("eligible",false):
				line = "No award for this attempt"
			elif int(credit.xp) == 0 and int(credit.coins) == 0:
				line = "No new award · your previous result already covers this attempt"
			if credit.get("top_up",false):line="Improved report   ·   +%d XP   ·   +%d Coins"%[credit.xp,credit.coins]
			rows.add_child(P.lbl(line,26,P.GREEN,"semi",true))
			if credit.has("service_cost"):
				rows.add_child(P.lbl("Gross %d    ·    Service already paid %d    ·    Net %+d Coins"%[credit.coins,credit.service_cost,int(credit.coins)-int(credit.service_cost)],21,P.INK,"semi",true))
			for unlock in credit.get("unlocked",[]):
				rows.add_child(P.lbl(str(unlock),23,P.GREEN,"semi",true))
			if credit.get("level_before",0)==1 and credit.get("level_after",0)>=2:
				rows.add_child(P.lbl("Hold the flashlight and press R. Change the angle with [ or ] to read a raised mark.",22,P.INK_BLUE,"body",true))
			if credit.has("level_before") and credit.has("coins_after"):
				var then := "Level %d → %d    ·    XP %d → %d    ·    Coins %d → %d" % [int(credit.level_before),int(credit.level_after),int(credit.xp_before),int(credit.xp_after),int(credit.coins_before),int(credit.coins_after)]
				rows.add_child(P.lbl(then,21,P.INK_BLUE,"semi",true))
		else:
			rows.add_child(P.lbl("Award not confirmed. Check the archive and profile before trying again.",22,P.RED,"semi",true))
	elif from_archive:
		rows.add_child(P.lbl("Earlier file · historical Coin balance not recorded.",21,P.INK_SOFT,"semi",true))
	if p.get("read_only",false):
		rows.add_child(P.lbl(Career.last_error,22,P.RED,"semi",true))
		return
	var current := Career.progress(p)
	var caption := "Current service record    ·    Level %d    ·    %s    ·    %d Coins available" % [current.level,current.rank,Career.credits(p)]
	rows.add_child(P.lbl(caption,23,P.INK,"semi",true))
	var bar := ProgressBar.new()
	bar.custom_minimum_size.y = 12
	bar.show_percentage = false
	bar.value = current.ratio * 100.0
	for key in ["background","fill"]:
		var shape := StyleBoxFlat.new()
		shape.bg_color = P.GREEN if key == "fill" else Color("#b5ab92")
		bar.add_theme_stylebox_override(key,shape)
	rows.add_child(bar)
	var detail := "%d XP total   ·   %d/%d this level   ·   %d XP to Level %d" % [current.xp,current.current,current.needed,current.remaining,current.level+1]
	rows.add_child(P.lbl(detail+"   ·   "+Career.milestone(current.level+1),21,P.INK,"semi",true))


func _reconstruction(r: Dictionary) -> void:
	_box.add_child(P.lbl(tr("result.reconstruction"), 34, P.INK, "title"))
	if String(r.get("report", "")) != "":
		_box.add_child(P.lbl(tr("result.previous"), 22, P.INK_SOFT, "type"))
		_box.add_child(P.lbl(String(r["report"]), 22, P.INK, "body", true))
	if r.has("links"):
		_box.add_child(P.lbl(tr("result.chain"), 22, P.INK_SOFT, "type"))
		for ln: String in r["links"]:
			_box.add_child(P.lbl("• " + ln, 22, P.INK, "body", true))
	_box.add_child(P.lbl(tr("result.truth"), 22, P.INK_SOFT, "type"))
	_box.add_child(P.lbl(String(r.get("story", "")), 24, P.INK, "body", true))
	if String(r.get("decisive_text", "")) != "":
		_box.add_child(P.lbl(tr("result.changed"), 22, P.INK_SOFT, "type"))
		_box.add_child(P.lbl(String(r["decisive_text"]), 22, P.INK, "body", true))
	_box.add_child(P.lbl(String(r.get("consequence", "")), 24, P.INK_BLUE, "italic", true))


func _shift_reader()->void:
	var ledger:=preload("res://scripts/cases/night_history.gd")
	var file:=_archive_case
	var history:Dictionary=file.get("night",{}).get("history",{})
	if history.is_empty() or history.get("seal","")!=ledger.digest(history):return
	var open:=P.button("Reconstruct a person’s shift",22)
	_box.add_child(open)
	var panel:=VBoxContainer.new()
	panel.visible=false
	panel.add_theme_constant_override("separation",10)
	_box.add_child(panel)
	var reader:=VBoxContainer.new()
	reader.add_theme_constant_override("separation",7)
	var names:=HFlowContainer.new()
	names.add_theme_constant_override("h_separation",6)
	names.add_theme_constant_override("v_separation",6)
	panel.add_child(P.lbl("SHIFT RECONSTRUCTION",24,P.RED,"type"))
	panel.add_child(P.lbl("Times between records are reconstructed estimates. A source below a line supports the event, not every second or step. A spoken claim can be wrong.",20,P.INK_SOFT,"body",true))
	panel.add_child(names)
	panel.add_child(reader)
	var ids:Array=history.people.keys()
	ids.sort_custom(func(a,b):return history.people[a].name<history.people[b].name)
	ids.erase("victim")
	ids.push_front("victim")
	var buttons:=ButtonGroup.new()
	for pid:String in ids:
		var p:Dictionary=history.people[pid]
		var item:=P.button(p.name+("   /   victim" if pid=="victim" else ""),18)
		item.toggle_mode=true
		item.button_group=buttons
		item.set_meta("shift_person",pid)
		names.add_child(item)
		item.pressed.connect(func():
			for ch in reader.get_children():
				reader.remove_child(ch)
				ch.queue_free()
			reader.add_child(P.lbl(p.name+"   /   "+p.role,26,P.INK,"semi",true))
			if p.claim!="":reader.add_child(P.lbl("Statement   ·   “"+p.claim+"”",21,P.INK_BLUE,"italic",true))
			if history.has("senses"):
				var n:int=history.senses.by.get(pid,[]).size()
				reader.add_child(P.lbl("Dated events within reach   ·   "+str(n)+". Possible perceptions are not signed testimony.",18,P.INK_BLUE,"body",true))
			for row in ledger.afterword(file,pid):
				reader.add_child(P.rule())
				reader.add_child(P.lbl(row[1],18,P.RED,"type",true))
				reader.add_child(P.lbl(row[2],21,P.INK,"body",true))
				if row[3]!="":reader.add_child(P.lbl("Record   ·   "+row[3],18,P.GREEN,"semi",true))
			_scroll.ensure_control_visible.call_deferred(reader.get_child(0)))
	open.pressed.connect(func():
		panel.visible=not panel.visible
		open.text="Close shift reconstruction" if panel.visible else "Reconstruct a person’s shift"
		if panel.visible and reader.get_child_count()==0:
			names.get_child(0).button_pressed=true
			names.get_child(0).pressed.emit())


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("journal") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
