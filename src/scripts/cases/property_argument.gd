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
