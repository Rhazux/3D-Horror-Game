extends RefCounted
const Files=preload("res://shelved/district_case.gd")
const PRICES={"Light frame":65,"Comparison folio":50}
static func read() -> Dictionary:
	var p:=Career.load_profile()
	var state: Dictionary=p.get("district",{})
	var defaults:={"credits":mini(65,int(p.xp)/2),"owned":[],"packed":[],"sets":{},"attempt":{},"shelved":[],"archive":[],"last":{},"manual":"Getting Started"}
	for k in defaults:
		if not state.has(k): state[k]=defaults[k]
	return state
static func write(state: Dictionary) -> bool:
	var p:=Career.load_profile()
	p.district=state
	return Career.save_profile(p)
static func purchase(state: Dictionary, item: String) -> bool:
	if not PRICES.has(item) or item in state.owned or int(state.credits)<int(PRICES[item]):return false
	var next:=state.duplicate(true)
	next.credits=int(next.credits)-int(PRICES[item])
	next.owned.append(item)
	if not write(next):return false
	state.merge(next,true)
	return true
static func finish(state: Dictionary, c: Dictionary, run: Dictionary) -> Dictionary:
	for prior in state.archive:
		if prior.run==run.run:return prior
	var out:=Files.verdict(c,run)
	var next:=state.duplicate(true)
	out.reward=int(out.score)*20
	if int(out.score)>0:next.player_level=2
	next.archive.push_front(out)
	next.credits=int(next.credits)+int(out.reward)
	next.attempt={}
	if not write(next):return {}
	state.merge(next,true)
	return out
