"""Instrument the standard walk without changing input, weather or profile.
Run separately from timing trials. Write the phase/event buffers only after motion.
"""
from pathlib import Path
import sys

HOOKS = r"""
var phase_rows := PackedStringArray(["frame,tick,process_start_us,route_us,pre_draw_us,post_draw_us"])
var changes_seen := PackedStringArray(["draw,tick,event,kind"])
var phase_process := 0
var phase_pre := 0
var phase_post := 0
var phase_route := 0
var phase_tick := 0
var phase_draw := 0
var last_dread := ""

func hook_measurement():
	get_tree().process_frame.connect(phase_start)
	RenderingServer.frame_pre_draw.connect(phase_before)
	RenderingServer.frame_post_draw.connect(phase_after)
	get_tree().node_added.connect(phase_node.bind("added"))
	get_tree().node_removed.connect(phase_node.bind("removed"))

func phase_start():
	if active:phase_process = Time.get_ticks_usec()

func phase_before():
	if active:phase_pre = Time.get_ticks_usec()

func phase_after():
	if active:phase_post = Time.get_ticks_usec()

func phase_node(n:Node,event:String):
	if active:
		changes_seen.append("%d,%d,%s,%s" % [Engine.get_frames_drawn(),count,event,n.get_class()])

func observe_motion():
	if phase_route > 0:
		phase_rows.append("%d,%d,%d,%d,%d,%d" % [phase_draw,phase_tick,prev_process,phase_route,phase_pre,phase_post])
	phase_route=Time.get_ticks_usec()
	prev_process=phase_process
	phase_draw=Engine.get_frames_drawn()
	phase_tick=count
	var dread = "%s/%s/%s" % [game.dread._last_kind,game.dread._busy,game.dread._next_event <= 0.0]
	if last_dread != dread:
		last_dread=dread
		changes_seen.append("%d,%d,dread,%s" % [phase_draw,count,dread])

var prev_process := 0
func flush_phases():
	for f in ["phases","changes"]:
		var fd=FileAccess.open(out.path_join(f+".csv"),FileAccess.WRITE)
		fd.store_string("\n".join(phase_rows if f=="phases" else changes_seen)+"\n")
		fd.close()
"""


def generate(route, dest):
    code = Path(route).read_text(encoding="utf-8-sig")
    for start, replacement in [
        ("\tactive=true", "\thook_measurement()\n\tactive=true"),
        ("\t# Observe layout only.", "\tobserve_motion()\n\t# Observe layout only."),
        ("\tprint(\"LAYOUT_END ", "\tflush_phases()\n\tprint(\"LAYOUT_END "),
    ]:
        assert code.count(start) == 1
        code = code.replace(start, replacement)
    Path(dest).write_text(code.rstrip() + "\n" + HOOKS, encoding="utf-8")


if __name__ == "__main__":
    generate(Path(__file__).resolve().parents[1] / "frame_stability/routes_154.gd", sys.argv[1])
