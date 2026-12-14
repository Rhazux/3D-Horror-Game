"""Produce timing drivers without changing any game files. Reuse 0.17's viewport counters."""
import runpy
import sys
from pathlib import Path

path = Path(__file__).resolve().parent
make = runpy.run_path(str(path.parent / 'field_017' / 'instruments.py'))['make']
dest = Path(sys.argv[1])
dest.mkdir(exist_ok=True, parents=True)
for kind in ['tools','office']:
    s = make(kind)
    if kind=='office':
        s = s.replace('create_timer(.50)', 'create_timer(.84)')
        s = s.replace('begin17()\n\tawait frames(12)', '''print("OFFICE_MEM ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)," shell ",is_instance_valid(room.desk_page.handbook_shell))
	begin17()
	await frames(12)''')
    s = s.replace('event,frame,usec,gpu_ms,cpu_ms,draws','event,frame,usec,gpu_ms,cpu_ms,draws,video_bytes,heap_bytes')
    s = s.replace('RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])', '''RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED),
			OS.get_static_memory_usage()])''')
    assert s.count('OS.get_static_memory_usage()') == 1
    (dest / (kind+'.gd')).write_text(s, encoding='utf8', newline='\n')
