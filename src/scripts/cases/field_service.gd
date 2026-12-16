extends RefCounted
## Optional services can read only the player's records. A receipt survives
## a crash between posting it and the next case snapshot (same run_id).
const NAMES:={"":"No service","reference":"Prepared reference","priority":"Lab priority","cross":"Cross-reference","consult":"Desk consultation"}
const DESC:={"":"Free kit and all standard checks","reference":"Read a prepared reference on arrival","priority":"Prepare your first sample automatically","cross":"Find a repeated mark in two read records","consult":"Ask one question about your working notes"}

static func settle(f)->void:
	var aid:String=f.inquiry.get("aid","")
	if aid=="" or f.inquiry.has("effect"):return
	var result:={}
	match aid:
		"reference":
			result={"body":"Reference card   /   Control strip\nOne mark identifies the first set, two marks the second. The seal number identifies a return, not a person. Read the %s on the strip."%f.c.edge_label}
		"priority":
			for id in f.found:
				if f.ev(id).kind in ["sample","print"] and not f.processed.has(id):
					result={"trace":id,"body":"Prepared in Laboratory: "+str(f.display_ev(id).title)+". Choose a reference yourself."}
					break
		"cross":
			var pair:=[]
			for id in f.found:
				if id in ["entry","control","issue","route_book"] and not f.unread.has(id):
					pair.append(id)
				if pair.size()==2:break
			if pair.size()==2:
				var token:=str(f.display_ev(pair[0]).front).get_slice(" ",0)
				if str(f.display_ev(pair[1]).front).begins_with(token+" "):
					result={"pair":pair,"body":"Repeated mark: "+token+"   /   "+f.display_ev(pair[0]).title+" and "+f.display_ev(pair[1]).title}
		"consult":
			if not f.notes.values().any(func(n):return not str(n).strip_edges().is_empty()) and str(f.terminal_view.get("hypothesis_draft","")).strip_edges().is_empty():return
			var advice:="What observation would rule your idea out? Which record could you use to check it?"
			if f.has("control") and not f.unread.has("control"):
				advice=f.c.field_questions.control+" Which part of your theory would change if you used the wrong list?"
			result={"body":advice}
	if result.is_empty():return
	if not Career.use_aid(f.run_id,aid):
		GameState.show_message(Career.last_error,5.)
		return
	f.inquiry.effect=result
	if result.has("trace"):f.processed[result.trace]=true
	GameState.show_message(NAMES[aid]+"   /   Ready in J · Case",4.)

static func open(desk,f)->void:
	var aid:String=f.inquiry.get("aid","")
	if aid=="":return
	if aid=="consult":settle(f)
	var popup:=AcceptDialog.new()
	popup.title=NAMES[aid]+"   /   Field service"
	popup.dialog_autowrap=true
	var effect:Dictionary=f.inquiry.get("effect",{})
	popup.dialog_text=effect.get("body",DESC[aid]+"\nReserved: %d Coins. Cancel at any time before use."%Career.AID_PRICES[aid])
	if effect.is_empty():
		if aid=="consult":popup.dialog_text+="\nWrite a working note, then ask here."
		popup.add_button("Cancel reservation",true,"cancel")
	if effect.has("pair"):popup.add_button("Read side by side",false,"pair")
	popup.custom_action.connect(func(action):
		if action=="cancel":
			if not Career.release_aid(f.run_id):
				popup.dialog_text=Career.last_error
				return
			f.inquiry.erase("aid")
			f.changed.emit()
		popup.hide()
		if action=="pair":desk.open_record_pair(effect.pair[0],effect.pair[1]))
	desk.add_child(popup)
	popup.close_requested.connect(popup.queue_free)
	popup.visibility_changed.connect(func():
		if not popup.visible:popup.queue_free())
	popup.popup_centered(Vector2i(530,250))
	if not effect.is_empty():f.changed.emit()
