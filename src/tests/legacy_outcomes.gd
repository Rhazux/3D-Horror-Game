extends Node

const F := preload("res://scripts/cases/case_file.gd")
const G := preload("res://scripts/cases/case_generator.gd")
const Legacy := preload("res://scripts/cases/legacy_text.gd")
var problems: Array = []

func english(value: String, path: String) -> void:
	var lower := " " + value.to_lower()
	for word in ["příloh"," výpově"," záznam"," přípust"," odpově"," podklad"," neodpov"," doklád"," časov","tvář","otázk","místn"," připou","zůst"," ve spis"," vzorek","podpis"," původ","ověř"," tom papíře","hint.","s.result.","s.ui."," vyhledej"," který"," důkaz"," vrať"," výhled"]:
		if lower.contains(word): problems.append(path+": "+value); break

func _ready() -> void:
	var archive: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/v010_cases.json"))
	var states := {}
	var hints := 0
	var comparisons := 0
	for c: Dictionary in archive.values():
		var f = F.new(c)
		if f.is_v3(): problems.append("historical archive confused with an N case")
		for level in [1,2,3]:
			english(f.hint(level),"hint/start")
			hints += 1
		for e: Dictionary in c.evidence:
			if e.kind not in ["terminal","phone"]: f.collect(e.id,e.room,0)
		for level in [1,2,3]:
			english(f.hint(level),"hint/staged")
			hints += 1
		for e: Dictionary in c.evidence:
			if e.kind == "sample":
				for who in ["victim",c.persons[0].id]:
					var result: Dictionary = f.lab_compare(e.id,who)
					english(Legacy.text(result.text),"lab")
					comparisons += 1
		for mode in ["empty","weak","incorrect","cited"]:
			var truth: Array = G.truth_tuple(c)
			for i in 4:
				f.draft[f.dims()[i]] = "" if mode=="empty" else truth[i]
			if mode=="incorrect":
				for p: Dictionary in c.persons:
					if p.id != truth[0]: f.draft.who=p.id; break
				for room: String in c.room_names:
					if room != truth[1]: f.draft.place=room; break
				for disp: Dictionary in c.disputes:
					if disp.id != truth[3]: f.draft.dispute=disp.id; break
			f.draft.support = f.found.duplicate() if mode=="cited" else []
			var grade: Dictionary = f.grade()
			var view := Legacy.result(grade,c)
			for d: Dictionary in view.dims:
				states[d.state]=true
				english(d.why,"why");english(d.proves,"proves")
				for rec: Dictionary in d.decisive:
					english(rec.excerpt,"excerpt");english(rec.title,"title")
		var pid: String = c.persons[0].id
		if f.ask(pid,"non-evidence") != "K tomu nemám co dodat. Na tom papíře nic o mně není.": problems.append("canonical unrelated reply")
	var menu := CaseMenu.new()
	add_child(menu);menu.show_archive();menu._open_code("not-a-case")
	var invalid_visible := false
	for label: Label in menu.find_children("*","Label",true,false):
		if label.is_visible_in_tree() and label.text == tr("archive.invalid"): invalid_visible=true
	if not invalid_visible or states.size()!=4 or comparisons==0: problems.append("missing state")
	print("RARE CASES ",archive.size()," states ",states.size()," hints ",hints," comparisons ",comparisons," failures ",problems.size())
	for issue in problems.slice(0,20): print(issue)
	get_tree().quit(0 if problems.is_empty() else 1)
