# Standalone observer. Frame callbacks are on the main thread.
var times := PackedStringArray(["usec,tick,frame,phase"])
class Last extends Node:
	var target
	func _physics_process(_dt):target.record("physicsEnd")
	func _process(_dt):target.record("processEnd")

func hooks():
	var late := Last.new()
	late.process_priority=999999
	late.process_physics_priority=999999
	late.target=self
	add_child(late)
	get_tree().physics_frame.connect(record.bind("physicsStart"))
	get_tree().process_frame.connect(record.bind("processStart"))
	RenderingServer.frame_pre_draw.connect(record.bind("pre"))
	RenderingServer.frame_post_draw.connect(record.bind("post"))
	get_tree().node_added.connect(observe.bind("+"))
	get_tree().node_removed.connect(observe.bind("-"))
func observe(n,op):
	if active and count>2340 and count<2650:record(op+n.get_class())
func record(tag):
	if not active or count<2340 or count>2650:return
	times.append("%d,%d,%d,%s"%[Time.get_ticks_usec(),count,Engine.get_frames_drawn(),tag])
func store_times():
	var f:=FileAccess.open(out.path_join("times.csv"),FileAccess.WRITE)
	f.store_string("\n".join(times))
	f.close()
