extends Node
## Invoked only by tools/latency/field_019/history.py. All rows stay in private storage.
const N6 := preload("res://scripts/cases/nc_gen_v6.gd")

func _ready() -> void:
	var base := DataDir.root
	if not OS.has_feature("editor") or DataDir.is_default() or not FileAccess.file_exists(DataDir.p("history_fixture.ok")):
		get_tree().quit(4)
		return
	var args := OS.get_cmdline_user_args()
	var start := 50 if "--resume" in args else 0
	var stop := 50 if "--part" in args else 100
	var groups := 16
	if "--smoke" in args:
		groups = 1
		stop = 10
	for series in groups:
		DataDir.root = DataDir._ensure(base + "%02d/" % series)
		if not _simulate(series,start,stop):
			push_error("History verification failed in group %d" % series)
			DataDir.root = base
			get_tree().quit(3)
			return
		print("HISTORY_OK ", series, " ", start, " ", stop)
	DataDir.root = base
	get_tree().quit(0)


func _simulate(series:int,start:int,stop:int) -> bool:
	var map := series / 4
	var diff := series % 4
	var stream := FileAccess.open(DataDir.p("private_%d.jsonl" % start),FileAccess.WRITE)
	if not stream:
		return false
	var history := N6.load_history()
	if (start == 0) != history.recent.is_empty() or history.recent.size() != mini(N6.MEMORY,start):
		return false
	for i in range(start,stop):
		# Distinct requests, same input after a clean restart. The UI offers the starter on Beginner.
		var seed_v := (43829 + series * 1019 + i * 835297) % 33554432
		var log_records := []
		var c := N6.generate_new(map,diff,seed_v,history,log_records,diff==0 and i==0)
		if c.is_empty() or c.has("error") or c.gen_version != 6 or c.map!=map or c.diff!=diff:
			return false
		var row := N6.entry(c)
		var evidence := {}
		var shape := []
		var tools := []
		for e:Dictionary in c.evidence:
			evidence[e.id] = e
			if e.kind in ["sample","print","trait","tape","camera"] and not tools.has(e.kind):
				tools.append(e.kind)
			var kinds := []
			for fact: Dictionary in e.facts:
				kinds.append(fact.get("t",""))
			kinds.sort()
			shape.append([e.kind, kinds])
		shape.sort_custom(func(a,b):return JSON.stringify(a)<JSON.stringify(b))
		tools.sort()
		row["request"] = i
		row["dispatch"] = c.trail
		row["shape"] = JSON.stringify([c.structures,c.link_count,shape]).sha256_text()
		var nodes := {}
		for key: String in c.route_graph:
			nodes[key] = [c.route_graph[key].action, c.route_graph[key].needs]
		row["dependencies"] = JSON.stringify(nodes).sha256_text()
		row["order"] = c.work_order
		row["route"] = []
		for key: String in c.work_order:
			row.route.append(evidence[key].room)
		row.route.append(row.site)
		row["ending"] = row.edge
		if row.opening != evidence.entry.title:
			return false
		row["pair"] = [evidence.control.title,evidence.issue.title]
		row["tools"] = tools
		row["atmosphere"] = c.atmosphere_seed
		row["calm_events"] = _calm_events(c.atmosphere_seed)
		row["first_delay"] = 12 + int(c.atmosphere_seed)%31
		row["log"] = log_records
		row["content"] = JSON.stringify(c,"",true,true).sha256_text()
		if i in [0,49,50,99]:
			var replay := N6.from_code(c.code)
			if JSON.stringify(replay,"",true,true).sha256_text()!=row.content:
				return false
		N6.push_history(c)
		history = N6.load_history()
		if history.recent.size()!=mini(i+1,N6.MEMORY) or history.recent[0].code!=c.code or not history.seen.has(row.key):
			return false
		row["history"] = JSON.stringify(history,"",true,true).sha256_text()
		stream.store_line(JSON.stringify(row))
		if stream.get_error()!=OK:
			return false
	stream.close()
	return true

# Repeatable sampler of actual event selection with doors, movement and changing
# phases held out. This is not a recording of an entire run.
func _calm_events(audio_seed: int) -> Array:
	var director := preload("res://scripts/events/dread_atmosphere.gd").new()
	director._rng.seed = audio_seed
	director._enter_phase("calm")
	director._next_event = director._rng.randf_range(18.0,40.0)
	director._whisper_rest = director._rng.randf_range(90.0,160.0)
	director._near_rest = director._rng.randf_range(80.0,150.0)
	director._scare_rest = director._rng.randf_range(240.0,420.0)
	var sequence := []
	for i in 4:
		director._last_kind = director._pick_kind()
		sequence.append(director._last_kind)
	director.free()
	return sequence
