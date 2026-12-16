extends RefCounted
## Interpret only the records supplied by the player. A partial set is
## insufficient. Duplicate conflicting statements cannot win by array order.
static func resolve(facts:Array)->Dictionary:
	var root:Dictionary={}
	for fact:Dictionary in facts:
		if fact.t=="file_anchor":
			if not root.is_empty():return {}
			root=fact
	if root.is_empty():return {}
	if root.family in ["press","counter","duplicate","overnight"]:
		return _sealed(root,facts)
	var rows:={}
	var sources:=[root._src]
	var originals:={}
	for row:Dictionary in facts:
		if row.get("family")!=root.family or row.get("ref")!=root.ref or row.t=="file_anchor":continue
		if row.t=="account":
			if not row.original:continue
			if originals.has(row.from) and originals[row.from]!=row.options:return {}
			originals[row.from]=row.options
		elif rows.has(row.t):return {}
		else:rows[row.t]=row
		if row._src not in sources:sources.append(row._src)
	var item:=""
	match root.family:
		"order":
			if not rows.has_all(["intervals","earlier","later"]):return {}
			if rows.earlier.event!=root.event or rows.later.event!=root.event:return {}
			for span:Dictionary in rows.intervals.rows:
				if span.start==rows.earlier.bound and span.finish==rows.later.bound:
					if item!="":return {}
					item=span.id
		"revision":
			if not rows.has_all(["initial","change","receipt"]):return {}
			if rows.change.prior!=rows.initial.edition or rows.change.edition!=rows.receipt.edition:return {}
			if rows.receipt.serial==root.serial:return {}
			item=rows.change.id if rows.receipt.serial<root.serial else rows.initial.id
		"sources":
			if originals.size()<2:return {}
			var pool:Array=originals.values()[0].duplicate()
			for pair:Array in originals.values():pool=pool.filter(func(id):return id in pair)
			if pool.size()==1:item=pool[0]
	if item=="":return {}
	return {"t":"item","item":item,"_src":root._src,"srcs":sources}

static func _sealed(root:Dictionary,facts:Array)->Dictionary:
	var rows:={}
	var marks:={}
	for row:Dictionary in facts:
		if row.get("family")!=root.family or row.get("ref")!=root.ref:continue
		if row.t=="edge_mark":
			if marks.has(row.seal):return {}
			marks[row.seal]=row
		elif rows.has(row.t):return {}
		else:rows[row.t]=row
	if not rows.has_all(["calibration","routing","allocation"]):return {}
	if not rows.has_all(["transfer","index_card"]):return {}
	if rows.routing.dispatch!=rows.transfer.dispatch or rows.transfer.bin!=rows.index_card.bin:return {}
	var edge:Dictionary=marks.get(rows.index_card.seal,{})
	if edge.is_empty() or not (edge.get("mark")==0 or edge.get("mark")==1):return {}
	var revised:bool=root.reading==rows.calibration.value if root.family=="duplicate" else root.reading-rows.calibration.value>=rows.allocation.effective
	if root.family=="overnight":
		var minutes:=int(root.reading)
		if minutes<int(rows.calibration.value):minutes+=1440
		revised=minutes>=int(rows.allocation.effective)
	var index:int=1-int(edge.mark) if revised else int(edge.mark)
	var sources:=[root._src,rows.calibration._src,rows.routing._src,rows.transfer._src,rows.index_card._src,rows.allocation._src,edge._src]
	return {"t":"item","item":rows.allocation.items[index],"_src":root._src,"srcs":sources}
