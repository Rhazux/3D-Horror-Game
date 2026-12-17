extends RefCounted
## Clock readings in the case file use seconds relative to 21:00.
# N9 is an evening shift. Its civil day changes at midnight, not at the
# 21:00 reference. Signed 20:xx times still belong to the same evening.
static func night_second(relative:int)->int:
	return relative+86400 if relative < -9*3600 else relative

static func on_paper(t:int, exact:bool)->String:
	var within:=posmod(21*3600+t,86400)
	var stamp:="%02d:%02d"%[within/3600,(within/60)%60]
	if exact:stamp+=":%02d"%(within%60)
	return stamp+("  ·  next day" if t>=10800 else "")

static func difference(a:int,b:int,minute_a:bool,minute_b:bool)->String:
	# A minute stamp represents sixty possible whole seconds [start,start+60).
	var low:=b-a-(59 if minute_a else 0)
	var high:=b-a+(59 if minute_b else 0)
	if low==high:return "%+d s"%low
	return "%+d to %+d s   ·   minute precision"%[low,high]

static func shifted(seconds:int,adjustment:int,day:String="")->String:
	var absolute:=seconds+21*3600+adjustment
	var days:=floori(absolute/86400.)
	var within:=posmod(absolute,86400)
	var clock:="%02d:%02d:%02d"%[within/3600,(within/60)%60,within%60]
	if not day.is_empty():
		var rx:=RegEx.new()
		rx.compile("^[0-9]{4}-[0-9]{2}-[0-9]{2}$")
		if rx.search(day) and int(day.get_slice("-",1)) in range(1,13) and int(day.get_slice("-",2)) in range(1,32):
			var stamp:=Time.get_unix_time_from_datetime_string(day+"T00:00:00")
			if Time.get_date_string_from_unix_time(stamp)==day:
				return Time.get_date_string_from_unix_time(stamp+days*86400)+"  "+clock
		return "Check date   /   "+clock
	return clock+("   ·   day unknown" if days==0 else "   ·   day %+d from an unknown date"%days)

static func seconds(text:String)->int:
	var t:=text.strip_edges().split(":")
	if not t.size() in [2,3]:return -999999
	for i in t.size():
		if not t[i].is_valid_int() or t[i].length()>2 or int(t[i])<0 or int(t[i])> (23 if i==0 else 59):return -999999
	return (int(t[0])-21)*3600+int(t[1])*60+(int(t[2]) if t.size()==3 else 0)

static func layers(desk,box:Control,choose:Array,change:SpinBox)->void:
	var f=desk.f
	var w:Dictionary=f.inquiry.get_or_add("work",{})
	var set_time:Dictionary=w.get_or_add("clocks",{})
	var row:=HFlowContainer.new()
	box.add_child(row)
	var day:=LineEdit.new()
	var at:=LineEdit.new()
	var clock:=LineEdit.new()
	for field in [day,at,clock]:
		field.theme=desk._paper_theme()
		field.custom_minimum_size=Vector2(144,36)
		field.max_length=28
		row.add_child(field)
	day.placeholder_text="YYYY-MM-DD"
	at.placeholder_text="HH:MM:SS"
	clock.placeholder_text="Clock label"
	var status:Label=desk._para("",17,desk.INK_BLUE)
	box.add_child(status)
	var methods:=HFlowContainer.new()
	box.add_child(methods)
	var show_list:=func():
		var captions:=PackedStringArray()
		for letter in ["A","B"]:
			if letter in set_time:
				var rec:Dictionary=set_time[letter]
				captions.append("%s   %s   ·   %s  (%+d s)"%[letter,rec.clock,shifted(int(rec.t),int(rec.delta),rec.day),rec.delta])
		status.text="\n".join(captions) if not captions.is_empty() else "Optional working sheets. Enter a time, label and two sources above."
	show_list.call()
	for id in ["A","B"]:
		var save:Button=desk._ink_button("Keep "+id,16)
		methods.add_child(save)
		save.pressed.connect(func():
			if choose[0].selected<1 or choose[1].selected<1 or choose[0].selected==choose[1].selected:
				status.text="Select two different records."
				return
			var t:=seconds(at.text)
			if t==-999999 or clock.text.strip_edges()=="" or shifted(t,0,day.text).begins_with("Check"):
				status.text="Enter a valid time and clock label. Date is optional."
				return
			var pair:=[]
			for entry in choose:pair.append(entry.get_item_metadata(entry.selected))
			set_time[id]={"pair":pair,"day":day.text,"t":t,"at":at.text,"clock":clock.text,"delta":change.value}
			show_list.call()
			desk.edited.emit())
		var recall:Button=desk._ink_button("Use "+id,16)
		methods.add_child(recall)
		recall.pressed.connect(func():
			if id not in set_time:return
			var rec:Dictionary=set_time[id]
			for i in 2:
				var pick:OptionButton=choose[i]
				for n in range(1,pick.item_count):
					if pick.get_item_metadata(n)==rec.pair[i]:
						pick.select(n)
						pick.item_selected.emit(n)
						break
			day.text=rec.day
			at.text=rec.at
			clock.text=rec.clock
			change.value=rec.delta
			show_list.call())
	var reset:Button=desk._ink_button("Original",16)
	methods.add_child(reset)
	reset.pressed.connect(func():change.value=0)
	if Career.fitted(desk._career,"rail"):
		var lock:Button=desk._ink_button("Set rail",16)
		methods.add_child(lock)
		lock.pressed.connect(func():set_time.rail=change.value;desk.edited.emit())
		var unlock:Button=desk._ink_button("Recall rail",16)
		methods.add_child(unlock)
		unlock.pressed.connect(func():change.value=set_time.get("rail",0))
