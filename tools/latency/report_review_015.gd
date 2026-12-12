extends Node
## Technical regression: symbol recognition and dated corroboration stay distinct.
var failures:=0
func _ready() -> void:run.call_deferred()
func expect(ok:bool,what:String)->void:
	if not ok:
		failures+=1
		print("FAIL ",what)
func run() -> void:
	var state=get_node("/root/GameState")
	var c:Dictionary=load("res://scripts/cases/nc_generator.gd").from_code("N213-AAAE3-A")
	var file=load("res://scripts/cases/case_file.gd").new(c)
	var reviewed=load("res://scripts/cases/report_desk.gd").new()
	add_child(reviewed)
	var trace:Dictionary={}
	var source:Dictionary={}
	for record:Dictionary in c.evidence:
		for fact:Dictionary in record.get("facts",[]):
			if fact.get("t")=="sig_link":
				source=record
				trace=file.ev(fact.traces[0])
				break
		if not trace.is_empty():break
	expect(not trace.is_empty(),"case has a dated trace")
	file.collect(trace.id,trace.room,1.0)
	file.mark_read(trace.id)
	file.recognise(trace.id)
	file.toggle_support(trace.id)
	reviewed.f=file
	reviewed.selected=file.draft.support
	reviewed.order=["who","item"]
	var page:=VBoxContainer.new()
	add_child(page)
	reviewed._review_characteristics(page)
	var labels:=PackedStringArray()
	for child in page.get_children():labels.append(child.text)
	var first:=" ".join(labels)
	expect("No cited record dates" in first,"warn about undated mark")
	expect("active profiles match" in first,"count based on attached marks")
	expect(source.title not in first,"uncollected record stays undisclosed")
	file.collect(source.id,source.room,2.0)
	file.mark_read(source.id)
	file.toggle_support(source.id)
	var second:=VBoxContainer.new()
	add_child(second)
	reviewed._review_characteristics(second)
	labels.clear()
	for child in second.get_children():labels.append(child.text)
	var after:=" ".join(labels)
	expect(file.display_ev(source.id).title in after,"name the cited and read incident record")
	var groups:Dictionary=reviewed._review_sources()
	expect(file.display_ev(source.id).title in groups.get("who",[]),"group attached document under the accusation")
	file.toggle_support(source.id)
	expect(file.display_ev(source.id).title not in reviewed._review_sources().get("who",[]),"detaching source updates draft")
	print("REVIEW CHECKS ",failures," errors")
	state.quit_game(failures)
