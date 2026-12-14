extends SceneTree
## Counterfactuals from observable handouts, no case answer or event seed is loaded.
const Proof = preload("res://scripts/cases/property_argument.gd")
var checked:=0

func check(condition:bool,kind:String)->bool:
	if not condition:
		push_error("Unexpected resolution for "+kind+" at test "+str(checked))
		return false
	checked+=1
	return true

func trial(rows:Array)->bool:
	var originals:=[]
	var by_type:={}
	for row:Dictionary in rows:
		by_type[row.t]=row
		if row.t=="account" and row.original:originals.append(row)
	var root:Dictionary=by_type.file_anchor
	var family:String=root.family
	var baseline:=Proof.resolve(rows)
	if not check(not baseline.is_empty(),family):return false
	rows.reverse()
	if not check(Proof.resolve(rows).get("item")==baseline.item,family+" order"):return false
	for i in rows.size():
		var subset:=rows.duplicate()
		var removed:Dictionary=subset.pop_at(i)
		var circular:bool=removed.t=="account" and not removed.original
		if not check(Proof.resolve(subset).is_empty()!=circular,family+" missing "+removed.t):return false
		var earlier:String=removed.ref
		removed.ref="different file"
		if not check(Proof.resolve(rows).is_empty()!=circular,family+" swapped "+removed.t):return false
		removed.ref=earlier
	match family:
		"order":
			var bounds:Array=by_type.intervals.rows
			var selected:Dictionary=bounds.filter(func(b):return b.id==baseline.item)[0]
			var other:Dictionary=bounds.filter(func(b):return b.id!=baseline.item)[0]
			var duplicate:=selected.duplicate()
			duplicate.id=other.id
			bounds.append(duplicate)
			if not check(Proof.resolve(rows).is_empty(),"two intervals"):return false
			bounds.pop_back()
			by_type.earlier.bound=other.start
			by_type.later.bound=other.finish
			if not check(Proof.resolve(rows).get("item")==other.id,"new interval"):return false
		"revision":
			var receipt:Dictionary=by_type.receipt
			var second:=receipt.duplicate()
			second.serial=root.serial-1 if receipt.serial>root.serial else root.serial+1
			rows.append(second)
			if not check(Proof.resolve(rows).is_empty(),"conflicting amendments"):return false
			rows.pop_back()
			receipt.serial=root.serial
			if not check(Proof.resolve(rows).is_empty(),"unsigned order"):return false
			receipt.serial=second.serial
			var alternative:=Proof.resolve(rows)
			if not check(not alternative.is_empty() and alternative.item!=baseline.item,"amendment received later"):return false
		"sources":
			if not check(originals.size()==2,"independent accounts"):return false
			var alternate:=rows.duplicate()
			alternate.erase(originals[0])
			var replacement:Dictionary=originals[0].duplicate(true)
			replacement.from="new observer"
			replacement._src="another source"
			alternate.append(replacement)
			var result:=Proof.resolve(alternate)
			if not check(result.get("item")==baseline.item and "another source" in result.srcs,"alternate originals"):return false
			originals[1].options=originals[0].options.duplicate()
			if not check(Proof.resolve(rows).is_empty(),"two possible objects"):return false
			originals[1].from=originals[0].from
			if not check(Proof.resolve(rows).is_empty(),"circular origin"):return false
	return true

func _initialize():
	var args=OS.get_cmdline_user_args()
	var log:=FileAccess.open(args[-1],FileAccess.READ)
	var totals:={}
	while not log.eof_reached():
		var line:=log.get_line()
		if line.is_empty():continue
		var papers:Array=JSON.parse_string(line)[-1]
		var group:=[]
		for i in papers.size():
			for fact:Dictionary in papers[i][2]:
				if fact.has("family"):
					fact._src=str(i)
					group.append(fact)
		if group.is_empty():continue
		if not trial(group):
			quit(4)
			return
		var family=group[0].family
		totals[family]=totals.get(family,0)+1
	print("COUNTEREXAMPLES ",totals," checks ",checked)
	quit(0 if totals.size()==3 and checked>0 else 5)
