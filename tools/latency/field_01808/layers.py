"""Create the optional layer counter driver from the regular timing route."""
from pathlib import Path
import runpy
import sys


def generate(p):
 op7 = Path(__file__).resolve().parents[1] / "field_01807"
 fs = op7.parent / "frame_stability"
 read = lambda path: path.read_text(encoding="utf-8-sig")
 write = lambda path, data: path.write_text(data, encoding="utf-8", newline="\n")
 runpy.run_path(str(op7/'phases.py'))['generate'](fs/'routes_154.gd',p)
 s=read(p).replace("func observe_motion():","""var grouped := PackedStringArray(["frame,tick,visible,shadow,canvas,vis_calls,shadow_calls,canvas_calls,vis_tris,sh_tris,canvas_tris,phys_us"])
var phys_last := 0

func observe_motion():
	if (code.begins_with("N4") and count>=650 and count<=900) or (code.begins_with("N1") and count>=2360 and count<=2840):
		var r = [Engine.get_frames_drawn(),count]
		for k in [RenderingServer.VIEWPORT_RENDER_INFO_OBJECTS_IN_FRAME,RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME,RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME]:
			for t in [RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_CANVAS]:
				r.append(RenderingServer.viewport_get_render_info(rid,t,k))
		r.append(phys_last)
		grouped.append("%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d"%r)
	phys_last=0""").replace('count+=1\n','count+=1\n\tphys_last=Time.get_ticks_usec()\n').replace('func flush_phases():\n','func flush_phases():\n\tvar w8=FileAccess.open(out.path_join("layers.csv"),FileAccess.WRITE)\n\tw8.store_string("\\n".join(grouped)+"\\n")\n\tw8.close()\n')
 write(p,s)
 return p


if __name__ == "__main__":
 generate(Path(sys.argv[1]))
