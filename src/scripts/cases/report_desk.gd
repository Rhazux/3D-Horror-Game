extends VBoxContainer
## The draft and its exhibits still live in CaseFile. This view never grades a choice.
signal navigate(step: int, question: String, focus_key: String)
signal inspect(id: String)
const Result := preload("res://scripts/cases/result_text.gd")
const Bold := preload("res://assets/fonts/LiberationSans-Bold.ttf")
const Sans := preload("res://assets/fonts/LiberationSans-Regular.ttf")
const Mono := preload("res://assets/fonts/LiberationMono-Regular.ttf")
const WHITE := Color("#f1fff6")
const MINT := Color("#93efbf")
const MUTED := Color("#b8d7ca")
const GOLD := Color("#ffda94")
const LIGHT := Color("#b9f4cd")
const BLACK := Color("#08271c")
const TITLES := {"who":"Accused", "item":"Object", "place":"Location", "window":"Time", "dispute":"Dispute", "sync":"Camera clocks"}
const TIPS := {
	"who":"Check the timeline and compare accounts in People. Choose the person your evidence supports.",
	"item":"Compare the descriptions in your records. Select the object you can account for.",
	"place":"Compare the locations in your records with the floor plan.",
	"window":"Use the times in your records to narrow the interval.",
	"sync":"Find the same event on both tapes. Compare the room camera time with the desk clock.",
	"dispute":"Compare the statements with the records of what changed hands."
}
var f
var step: int
var question: String
var opts: Dictionary
var prompts: Dictionary
var order: Array
var selected: Array
var focus_target: Button
var want: String
var plus: int
var scrolls: Array[ScrollContainer] = []

func line(parent: Control, value: String, points := 22, ink := WHITE, font: Font = Sans) -> Label:
	var l := Label.new()
	l.text = value
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", points + plus)
	l.add_theme_color_override("font_color", ink)
	parent.add_child(l)
	return l

func action(parent: Control, key: String, value: String, cb: Callable, active := false, points := 22) -> Button:
	var b := Button.new()
	b.text = value
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size.y = 48
	b.set_meta("report_action", key)
	b.add_theme_font_override("font", Bold)
	b.add_theme_font_size_override("font_size", points + plus)
	for state in ["normal","hover","pressed","focus"]:
		var box := StyleBoxFlat.new()
		box.set_corner_radius_all(5)
		box.set_content_margin_all(10)
		box.content_margin_left = 16
		box.border_color = Color("#427862")
		box.set_border_width_all(1)
		box.bg_color = LIGHT if active else Color("#112e26")
		if state == "focus":
			box.bg_color = Color.TRANSPARENT
			box.border_color = GOLD
			box.set_border_width_all(3)
		elif state != "normal":
			box.bg_color = Color("#e0ffe9") if active else Color("#22533f")
			box.border_color = MINT
		b.add_theme_stylebox_override(state, box)
	for prop in ["font_color","font_hover_color","font_focus_color","font_pressed_color"]:
		b.add_theme_color_override(prop, BLACK if active else WHITE)
	parent.add_child(b)
	b.pressed.connect(cb)
	if key == want: focus_target = b
	return b

func column(parent: Control, width: int) -> VBoxContainer:
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.follow_focus = true
	sc.custom_minimum_size.x = width
	if width == 0: sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(sc)
	scrolls.append(sc)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(col)
	return col

func build(file, page: int, q: String, options: Dictionary, labels: Dictionary, keys: Array, focus_key: String, offsets: Vector2i) -> void:
	f = file
	plus = 5 if GameState.text_large else 2
	step = page
	order = keys
	opts = options
	prompts = labels
	selected = f.draft.support
	want = focus_key
	question = q if q in order else order[0]
	if q not in order:
		for k in order:
			if String(f.draft.get(k,"")).is_empty():
				question = k
				break
	custom_minimum_size.y = 682
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 14)
	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation", 12)
	add_child(nav)
	var names := ["01    Answers   %d / %d" % [f.draft_filled(),order.size()], "02    Evidence   %d attached" % selected.size(), "03    Review & leave"]
	for i in names.size():
		var tab := action(nav, "page/"+str(i), names[i], go.bind(i, question, "page/"+str(i)), i == step, 23)
		tab.alignment = HORIZONTAL_ALIGNMENT_CENTER
		tab.custom_minimum_size.y = 56
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 24)
	add_child(body)
	var left := column(body, 435)
	var right := column(body, 0)
	if step == 0:
		answers(left, right)
	elif step == 1:
		exhibits(left, right)
	else:
		review(left, right)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 20)
	add_child(foot)
	var note := line(foot, ["Choose answers, attach records, then submit at the exit.", "Attach records that support your answers or rule others out.", "Only submitting at the exit closes the case."][step], 21, MUTED)
	note.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var next := (step + 1) % 3
	var forward := action(foot,"next",["Next   /   Attach evidence", "Next   /   Review report", "Edit answers"][step],go.bind(next,question,"page/"+str(next)),false)
	forward.size_flags_horizontal = Control.SIZE_SHRINK_END
	forward.custom_minimum_size.x = 355
	forward.alignment = HORIZONTAL_ALIGNMENT_CENTER
	restore.call_deferred(offsets)

func restore(offsets: Vector2i) -> void:
	if not is_inside_tree(): return
	for i in scrolls.size(): scrolls[i].scroll_vertical = offsets[i]
	if is_instance_valid(focus_target):
		focus_target.grab_focus()
		for sc in scrolls:
			if sc.is_ancestor_of(focus_target): sc.ensure_control_visible(focus_target)

func go(page: int, key: String, target: String) -> void:
	navigate.emit(page,key,target)

func value_for(k: String) -> String:
	var id := String(f.draft.get(k,""))
	if id == "": return "Choose an answer"
	for pair in opts[k]:
		if String(pair[0]) == id: return pair[1]
	return "Review selection"

func answers(left: VBoxContainer, right: VBoxContainer) -> void:
	line(left, "YOUR ANSWERS   /   AUTOSAVED", 19, MINT, Mono)
	for k: String in order:
		var row := action(left, "question/"+k, TITLES[k]+"   /   "+value_for(k), go.bind(0,k,"question/"+k), k == question)
		row.set_meta("question",k)
	if not f.c.get("known_facts",{}).is_empty():
		line(left, "ALREADY ESTABLISHED", 19, MINT, Mono)
		for k: String in f.c.known_facts:
			var value := Result.answer(f.c,k,str(f.c.known_facts[k]))
			line(left, TITLES.get(k,k)+"   ·   "+value, 22, WHITE, Bold)
	line(right, prompts[question], 31, WHITE, Bold)
	line(right, TIPS[question], 22, MUTED)
	var grid := GridContainer.new()
	grid.columns = 2 if question == "who" or question == "item" else 1
	grid.add_theme_constant_override("h_separation",10)
	grid.add_theme_constant_override("v_separation",8)
	right.add_child(grid)
	for pair: Array in opts[question]:
		var id := str(pair[0])
		var chosen := str(f.draft.get(question,"")) == id
		var choice := action(grid, "answer/"+id, pair[1], choose.bind(id), chosen)
		choice.set_meta("answer",id)
		choice.custom_minimum_size.y = 54
	if opts[question].is_empty(): line(right, "Read the statements to add names to this list.",22,GOLD)
	if str(f.draft.get(question,"")) != "":
		action(right, "clear", "Clear this answer", choose.bind(""),false,20)
	else:
		line(right, "No answer selected yet.",20,GOLD)
	if order.find(question)+1 < order.size():
		var k: String = order[order.find(question)+1]
		action(right,"advance","Next question   /   "+TITLES[k],go.bind(0,k,"question/"+k))

func choose(id: String) -> void:
	f.set_draft(question,id)
	go(0,question,"answer/"+id if id != "" else "question/"+question)

func exhibits(left: VBoxContainer, right: VBoxContainer) -> void:
	line(left,"YOUR ANSWERS",19,MINT,Mono)
	for k: String in order:
		action(left,"question/"+k,TITLES[k]+"   /   "+value_for(k),go.bind(0,k,"question/"+k),false,21)
	line(left, "Cite the original records. A relevant clue may narrow the field without ruling out the last alternative.",22,MUTED)
	if "sync" in order:
		line(left,"Clocks   /   Cite both recordings and an independent record that shows the shared event happened only once. Tape starts are unrelated.",20,GOLD)
	line(left,"Traces   /   Cite the sample and the matching type of reference card. A match alone cannot date contact.",20,MUTED)
	var pins: Array = f.pins.get(str(f.draft.get("who","")),[]) if f.is_new() else []
	if not pins.is_empty(): action(left,"pins",tr("report.pins"),attach_pins.bind(pins))
	line(right, tr("Which records support your account?"),28,WHITE,Bold)
	var records: Array = f.display_evidence()
	# Put the records cited while reading first. Within each set keep discovery order.
	var cited := records.filter(func(record: Dictionary) -> bool: return record.id in selected)
	var available := records.filter(func(record: Dictionary) -> bool: return record.id not in selected)
	records = cited + available
	if records.is_empty(): line(right, "Collect evidence in the building first. Your records will appear here.",23,GOLD)
	for e: Dictionary in records:
		if not cited.is_empty() and e == cited[0]: line(right, tr("Attached to your draft"), 19, MINT, Mono)
		if not available.is_empty() and e == available[0]: line(right, tr("Other collected records"), 19, MINT, Mono)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation",8)
		right.add_child(row)
		var included: bool = e.id in selected
		var button := action(row, "attach/"+e.id, ("Attached   /   " if included else "+   Attach   /   ")+str(e.title),toggle.bind(e.id),included,21)
		button.set_meta("exhibit",e.id)
		var read_button := action(row,"read/"+e.id,"Read",func() -> void: inspect.emit(e.id),false,20)
		read_button.size_flags_horizontal = Control.SIZE_SHRINK_END
		read_button.custom_minimum_size.x = 95

func toggle(id: String) -> void:
	f.toggle_support(id)
	go(1,question,"attach/"+id)

func attach_pins(pins: Array) -> void:
	for pin in pins:
		if pin.ev not in selected and f.has(pin.ev): f.toggle_support(pin.ev)
	go(1,question,"pins")

func review(left: VBoxContainer, right: VBoxContainer) -> void:
	line(left, "BEFORE YOU LEAVE", 19, MINT, Mono)
	var missing: Array[String] = []
	for k in order:
		if str(f.draft.get(k,"")) == "": missing.append(TITLES[k])
	if not missing.is_empty(): line(left,"Missing answers   /   "+", ".join(missing),24,GOLD,Bold)
	if selected.is_empty(): line(left,"No evidence attached.",24,GOLD,Bold)
	if missing.is_empty() and not selected.is_empty():
		line(left,"Draft filled in",29,WHITE,Bold)
		line(left,"Review the sources under each answer. An answer can be correct even when its evidence is incomplete.",22,MUTED)
	if "sync" in order:
		line(left,"For the clocks, include both recordings and a record showing why the event was unique.",21,GOLD)
	for id in selected:
		var record: Dictionary = f.display_ev(id)
		if record.get("kind","") not in ["sample","print"] or not f.is_new(): continue
		var compared: bool = f.lab_results.any(func(row: Dictionary) -> bool: return row.trace == id)
		if compared:
			var note := "Print comparison on file. A match can show contact. Check when it happened." if record.kind == "print" else "Blood comparison on file. Check when the blood was left."
			line(left, "%s   /   %s" % [record.title,note],20,MUTED)
		else:
			line(left, "%s   /   %s" % [record.title,"Prepared, no comparison yet." if f.processed.has(id) else "Unprepared. Open Laboratory to examine it."],20,GOLD)
	if not f.unread.is_empty():
		line(left,"%d collected records still unopened." % f.unread.size(),21,GOLD)
	line(right,tr("Press %s to close. Walk to the street exit and choose Submit Report.") % Result.Brief.key_name("journal"),23,GOLD,Bold)
	line(left,"Field Guide shows the exit. You can read the result again in the office archive.",21,MUTED)
	line(right,"Your statement",30,WHITE,Bold)
	var sources:=_review_sources()
	for k: String in order:
		action(right,"question/"+k,TITLES[k]+"   /   "+value_for(k),go.bind(0,k,"question/"+k))
		if k=="who" and f.is_v3():
			_review_characteristics(right)
		var titles:Array=sources.get(k,[])
		if not titles.is_empty():
			line(right,"Cited records to check: "+", ".join(titles),19,MUTED)
		elif k!="who" or not f.is_v3():
			line(right,"Check which attachment establishes this answer.",19,GOLD)
	line(right,"ATTACHED RECORDS   /   "+str(selected.size()),19,MINT,Mono)
	for e: Dictionary in f.display_evidence():
		if e.id in selected: line(right,"•   "+str(e.title),22,WHITE)
	action(right,"edit","Edit evidence",go.bind(1,question,"page/1"))

# These headings describe the subjects of records the player has actually
# opened and cited. No claim is graded and no undiscovered record is named.
func _review_sources() -> Dictionary:
	var groups:={
		"who":["alibi","group_alibi","absent","key_hold","key_return","sig_link","attacker_bled"],
		"item":["item","item_no","issues"], "window":["window","cam","clock_ref"],
		"place":["place","needs_key"], "sync":["cam","sync","clock_ref","flicker_unique"],
		"dispute":["key_hold","key_return","issues","item_no"]}
	var sources:={}
	for id:String in selected:
		if not f.has(id) or id in f.unread:continue
		var record:Dictionary=f.display_ev(id)
		for fact:Dictionary in record.get("facts",[]):
			for k:String in order:
				if fact.get("t","") in groups.get(k,[]):
					if not sources.has(k):sources[k]=[]
					if record.title not in sources[k]:sources[k].append(record.title)
	return sources

func _review_characteristics(parent:Control) -> void:
	var codes:Array[String]=[]
	for id:String in selected:
		if not f.recognised(id):continue
		var code:String=f.trait_code(id)
		if code not in codes:codes.append(code)
		var links:Array=f.trait_links(id).filter(func(link):return link in selected and link not in f.unread)
		var title:String=f.display_ev(id).title
		if links.is_empty():
			line(parent,title+" · Compared. No cited record dates this mark to the incident.",18,GOLD)
		else:
			var titles:=PackedStringArray()
			for link:String in links:titles.append(f.display_ev(link).title)
			line(parent,title+" · Incident record: "+", ".join(titles),18,MUTED)
	if "vydejka_klic" in selected and "vydejka_klic" not in f.unread and "vraceni" not in selected:
		line(parent,"A blank return column leaves a gap. Check for separate returns and later handovers before relying on the signature.",19,GOLD)
	if codes.is_empty():
		line(parent,"No Field Guide traits attached. Lab comparisons are separate. Check who was present at the time.",19,MUTED)
		return
	var count:=0
	var people:Array=f.c.get("active_ids",[])
	for pid:String in people:
		var signature:Array=f.person_signature(pid)
		if codes.all(func(code):return code in signature):count+=1
	line(parent,"%d of %d active profiles match the characteristics you cited."%[count,people.size()],20,GOLD if count>1 else WHITE)
	if count>1:line(parent,"Which independent record distinguishes the accused from the other matching profiles?",18,MUTED)
