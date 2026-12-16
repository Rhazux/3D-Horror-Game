extends RefCounted
## Only the explicit confirmation in open() can post a service.
const NAMES:={"":"None","reference":"Prepared reference","priority":"Lab priority","cross":"Cross-reference","consult":"Desk consultation"}
const DESC:={"":"Free kit and all standard checks","reference":"Prepare the first line from two read records","priority":"Prepare a collected sample for comparison","cross":"Index a shared identifier in two read records","consult":"Ask about a link you have made"}

static func price(aid:String,available:int)->String:
	var fee:int=Career.AID_PRICES.get(aid,0)
	if fee==0:return "Free   ·   %d Coins available"%available
	if fee>available:return "%d Coins short"%(fee-available)
	return "Hold %d   ·   %d available after reservation"%[fee,available-fee]

static func marks(text:String)->Array:
	var pattern:=RegEx.new()
	pattern.compile("\\b[A-Z]{1,5}[-–]?[0-9]{2,6}\\b")
	var output:=[]
	for hit in pattern.search_all(text):
		var id:=hit.get_string().replace("–","-")
		if id not in output:output.append(id)
	return output

static func pair_for(rows:Array)->Dictionary:
	var first:={}
	for e in rows:
		for mark in marks(e.text):
			if first.has(mark) and first[mark].id!=e.id:
				var previous:Dictionary=first[mark]
				return {"pair":[previous.id,e.id],"body":"Shared reference   /   %s\n%s\n%s"%[mark,previous.title,e.title]}
			first[mark]=e
	return {}

static func offer(f,aid:String)->Dictionary:
	var rows:=[]
	var ready:={}
	for id in f.found:
		var record:Dictionary=f.ev(id)
		if record.is_empty() or record.kind in ["intro","terminal","phone"]:continue
		if aid=="priority" and record.kind in ["sample","print"] and not f.processed.get(id,false):
			if f.references(f.trace_kind(id)).is_empty():continue
			return {"trace":id,"body":"Prepared in Laboratory   /   "+str(f.display_ev(id).title)+". Choose a reference yourself."}
		if f.unread.has(id):continue
		var e:Dictionary=f.display_ev(id)
		var text:=str(e.get("front",""))
		if f.inquiry.get("backs",{}).has(id):text+="\n"+str(e.get("back",""))
		var row:={"id":id,"title":e.title,"text":text}
		rows.append(row)
		ready[id]=row
	if aid=="cross":return pair_for(rows)
	if aid=="consult":
		for link:Dictionary in f.links:
			if link.a==link.b or not ready.has(link.a) or not ready.has(link.b):continue
			return {"pair":[link.a,link.b],"body":"Your link   /   %s and %s\nYou marked this link “%s”. If the second account copied the first, which observation from a third source would still support it?"%[ready[link.a].title,ready[link.b].title,link.verdict]}
	if aid=="reference" and ready.has("entry") and ready.has("control"):
		var line:String=ready.control.text.get_slice("\n",0)
		var first:=line.get_slice(". ",0)
		if first.is_empty() or ready.entry.text.is_empty():return {}
		var time:=RegEx.new()
		time.compile("\\b[0-2][0-9][:\\.][0-5][0-9]\\b")
		var times:=time.search_all(line)
		if "Night duty runs" in line:
			first="Night register   /   00:01 belongs to the second calendar day, under the previous register date. Check the relief time."
		elif " was countersigned." in line:
			var unsigned:=line.get_slice(". ",1).get_slice(" ",0)
			if unsigned.is_empty():return {}
			first="Duplicate check   /   %s is the unsigned office copy. Set it aside. Compare the name on your entry with the countersigned carbon."%unsigned
		elif times.size()>=2 and "Power dip" in line:
			var readings:=[]
			for i in 2:
				var a:=times[i].get_string().replace(".",":").split(":")
				readings.append(60*int(a[0])+int(a[1]))
			var delta:=posmod(int(readings[0])-int(readings[1])+720,1440)-720
			first="First check   /   %s → %s   ·   %+d minutes. Check the second event yourself."%[times[1].get_string(),times[0].get_string(),delta]
		else:
			var match_line:=RegEx.new()
			match_line.compile("Leaves 1 to ([0-9]+)")
			var spoiled:=match_line.search(first)
			if spoiled:first="First accepted job   /   Leaf %d → Job 1. Apply the same rule to the entry."%(int(spoiled.get_string(1))+1)
			else:return {}
		return {"pair":["control","entry"],"body":"%s   /   %s\n%s\nEntry to check   /   %s"%[ready.control.title,ready.entry.title,first,ready.entry.text.get_slice("\n",1)]}
	return {}

static func restore(f,receipt:Dictionary)->bool:
	if receipt.get("status","")!="used" or not receipt.has("effect"):return false
	var effect:Dictionary=receipt.effect
	if effect.has("trace") and not f.has(effect.trace):return false
	for id in effect.get("pair",[]):
		if not f.has(id):return false
	f.inquiry.effect=effect.duplicate(true)
	if effect.has("trace"):f.processed[effect.trace]=true
	return true

static func settle(f,confirmed:Dictionary={})->bool:
	var aid:String=f.inquiry.get("aid","")
	if aid=="" or f.inquiry.has("effect"):return false
	var receipt:=Career.aid_state(Career.load_profile(),f.run_id)
	if receipt.get("id","")!=aid:return false
	if receipt.status=="used":return restore(f,receipt)
	if confirmed.is_empty() or offer(f,aid)!=confirmed:return false
	var effect:=confirmed.duplicate(true)
	effect.version=1
	if not Career.use_aid(f.run_id,aid,effect):return false
	return restore(f,{"status":"used","effect":effect})

static func open(desk,f)->void:
	var aid:String=f.inquiry.get("aid","")
	if aid=="":return
	var receipt:=Career.aid_state(Career.load_profile(),f.run_id)
	if not f.inquiry.has("effect") and restore(f,receipt):f.changed.emit()
	var effect:Dictionary=f.inquiry.get("effect",{})
	var prepared:=offer(f,aid) if effect.is_empty() else {}
	var popup:=AcceptDialog.new()
	popup.title=NAMES[aid]+"   /   Field service"
	popup.dialog_autowrap=true
	var cost:int=receipt.get("cost",Career.AID_PRICES[aid])
	popup.dialog_text=effect.get("body",DESC[aid]+"\nReserved   ·   %d Coins. No charge until you confirm."%cost)
	if effect.is_empty():
		if receipt.get("status","")=="used":
			popup.dialog_text="Already paid. Open the original sources to restore this preparation. No further charge."
		else:
			popup.add_button("Cancel reservation",true,"release")
			if prepared.is_empty():
				popup.dialog_text+="\nNo suitable records are ready. Keep looking or release the reservation."
			else:
				var ids:Array=prepared.get("pair",[prepared.get("trace","")])
				for id in ids:popup.dialog_text+="\n• "+f.display_ev(id).title
				popup.add_button("Use for %d Coins"%cost,false,"use")
	if effect.has("pair"):popup.add_button("Read side by side",false,"pair")
	popup.custom_action.connect(func(action):
		if action=="release":
			if not Career.release_aid(f.run_id):
				popup.dialog_text=Career.last_error
				return
			f.inquiry.erase("aid")
			f.changed.emit()
		elif action=="use":
			if not settle(f,prepared):
				popup.dialog_text="Preparation not confirmed. Reopen the service to check its status."
				return
			f.changed.emit()
			popup.hide()
			open.call_deferred(desk,f)
			return
		popup.hide()
		if action=="pair":desk.open_record_pair(effect.pair[0],effect.pair[1]))
	desk.add_child(popup)
	popup.close_requested.connect(popup.queue_free)
	popup.visibility_changed.connect(func():
		if not popup.visible:popup.queue_free())
	popup.popup_centered(Vector2i(640,328))
