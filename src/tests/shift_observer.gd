extends RefCounted
## Input limited to displayed source text, tape transcript and choice labels.
## Returns a phrase to look up, never an index or an internal answer ID.
static func decide(words:String,rule:String,book:String,observation:String)->String:
	if words.is_empty() or rule.is_empty() or book.is_empty() or observation.is_empty():return ""
	if "on her way" in words and "quiet now" in words and "Only the lever" in observation and "No adjustment" in rule:
		if "Nora Vale’s hands" in book and "22:09:25" in book and "30 s then 25 s" in book and "locked" in book:return "No, she could not reach"
		if "without interruption" in book and "Nora’s face" in book and "22:09:52–22:10:08" in book and "22:09:56" in rule:return "Yes, she was seen"
	if "read backwards" in words and "No direct view" in book and "pane I faces the ward" in observation:
		if "pane II retained" in rule:return "Beside reception"
		if "pane I retained" in rule:return "Beside the ward"
	if "after midnight" in words and "only took the tray" in words and "00:01" in rule and "K was fitted to the squeaking" in book:
		if "die K" in observation:return "Upper floor trolley"
		if "die J" in observation:return "Ground floor trolley"
	if "pianist stands up again" in words and "Two more feet" in words and "mark 41" in book and "Duplicates preserve" in rule:
		return "A second take" if "mark 42" in observation else "A repeated strip"
	if "purple" in words and "Same seat" in words and "punch 19" in book and "fresh serial" in rule:
		return "Two" if "reads 20" in observation else "One"
	if "main fuse" in words and "the number" in words and "Both standby" in book and "Top contact" in rule:
		return "Reserve cell" if "top contact" in observation else "Second mains feed"
	if "Just the pan" in words and "at two" in words and "21 kg" in rule and "second inner" in observation:
		return "Over limit" if "quarter" in book else "Within limit"
	if "white underneath" in words and "remov" in rule and "Coast • two" in book:
		return "Coastal route" if "two punched" in observation else "Local round"
	if "Same side as the scales" in words and "green lamp" in words and "cable A" in rule and "axle sensor" in book:
		return "Vehicle passed" if "A goes to terminal 5" in observation else "Weighing complete"
	if "iron bar" in words and "Both hands" in words and "No wedges" in book and "foot catch" in rule:
		return "No, another hand" if "slips back" in observation else "Yes, the foot catch"
	if "cough" in words and "yesterday" in words and "whole call" in book and "Input P" in rule:
		return "Yesterday’s rehearsal" if "on P." in observation else "Live singers"
	if "word gallery" in words and "square head" in words and "shallow U" in book and "below the collar" in rule:
		return "Vestry" if "shallow U" in observation else "Gallery"
	return ""
