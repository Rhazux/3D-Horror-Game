extends SceneTree
const Files=preload("res://shelved/district_case.gd")
var Store
var fails:Array=[]
func expect(value:bool,label:String) -> void:
	if not value:fails.append(label);printerr(label)
func _initialize():run.call_deferred()
func run() -> void:
	Store=load("res://shelved/district_store.gd")
	var total:=0
	var variants:={}
	for site in 5:
		for level in 4:
			for seed_value in range(32):
				var code:=Files.code_for(site,level,seed_value)
				var c:=Files.make(code)
				expect(c==Files.make(code),"Reproduction "+code)
				var a:=Files.new_attempt(code,[])
				expect(Files.known(c,a).is_empty(),"Unknown roll")
				a.found=c.records.keys()
				a.source_readings={"first":"cue","second":"cue","identity":"cards" if c.variant==0 else "transfer"}
				var records:Dictionary=c.records
				var perpetrator:String
				if c.variant==0:perpetrator=records.cards.front.split("Portrait A: ")[1].split(",")[0]
				else:perpetrator=records.transfer.front.split("Issued again to ")[1].split(" at ")[0]
				var holder:String=records.cards.front.split("Signed comparison card: ")[1].split(" —")[0]
				expect(Files.establish(c,a,"contact",["trace","cards"],0,holder)=="","Early contact")
				expect(a.verified.contact.excluded.is_empty(),"Contact excludes")
				expect(Files.establish(c,a,"second",["second","cue","roster","copy"],99,"")!="" and not a.verified.has("second"),"False clock")
				expect(Files.establish(c,a,"identity",["copy","copy","roster"],0,perpetrator)!="","Two copies accepted")
				for k in ["first","second"]:
					var rec:Dictionary=records[k].observation
					var correction:int=rec.pulse-records.cue.signal.master
					expect(Files.establish(c,a,k,Files.needs(k,c.variant),correction,"")=="","Clock "+code)
				var list:=Files.known(c,a)
				expect(list.filter(func(p):return Files.reasons(a,p).is_empty()).size()==2,"Two candidates")
				a.active.first=false
				expect(list.filter(func(p):return Files.reasons(a,p).is_empty()).size()>2,"Disabled filter")
				a.active.first=true
				a.theory=holder;expect(Files.reasons(a,holder).is_empty(),"Theory changed proof")
				expect(Files.establish(c,a,"identity",Files.needs("identity",c.variant),0,perpetrator)=="","Identification "+code)
				expect(a.draft[0]=="" and Files.verdict(c,a).score==0,"Auto submitted")
				a.draft=[perpetrator,records.copy.scene,c.interval,records.letter.back.split("recorded was ")[1].trim_suffix(".")]
				expect(Files.verdict(c,a).rows[0].state=="Correct, insufficient support","Weak report")
				a.links=[Files.needs("identity",c.variant),["copy"],["cue","copy"],["letter"]]
				expect(Files.verdict(c,a).score==4,"Full report "+code)
				a.draft[0]=holder
				expect(Files.verdict(c,a).rows[0].state=="Incorrect","Incorrect report")
				var obs:Dictionary=records.first.observation
				obs.end=obs.begin
				expect(Files.establish(c,a,"first",Files.needs("first",c.variant),0,"")!="","Partial interval")
				variants[str(site)+"/"+str(c.variant)]=true
				total+=1
	var state:Dictionary=Store.read();state.credits=0;state.owned=[];state.packed=[];state.archive=[]
	expect(not Store.purchase(state,"Light frame"),"Zero credit purchase")
	var c:=Files.make("SF1-52-00000");var a:=Files.new_attempt(c.code,[])
	a.found=c.records.keys();Files.establish(c,a,"identity",Files.needs("identity",0),0,"Nora Bell")
	a.draft=["Nora Bell","Projection Booth","21:14–21:16",c.story.motive];a.links=[["original","copy","cards"],["copy"],["copy","cue"],["letter"]]
	var first:Dictionary=Store.finish(state,c,a);var again:Dictionary=Store.finish(state,c,a)
	expect(first==again and state.credits==80 and state.archive.size()==1,"Duplicate award")
	expect(Store.purchase(state,"Light frame") and not Store.purchase(state,"Light frame"),"Double purchase")
	var reloaded:Dictionary=Store.read();expect(reloaded.credits==15 and "Light frame" in reloaded.owned and reloaded.packed.is_empty(),"Purchase persistence")
	print("DISTRICT RULES ",total," codes / ",variants.size()," premises / failures ",fails.size())
	quit(0 if fails.is_empty() else 1)
