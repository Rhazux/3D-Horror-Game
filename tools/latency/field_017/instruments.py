"""Build the timing-only variants of the two Windows inspection drivers.
Run from the repo with an output folder outside src. Reuse those drivers'
normal launch arguments, N113-AFUXB-A for tools, --size=1920x1080 for boards.
"""
from pathlib import Path
import sys

PASSTHROUGH = r'''
var history17: Array = []
var stage17 := "setup"
var tick17 := 0
var view17: RID

func begin17() -> void:
	view17=get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(view17,true)
	print("DISPLAY ",get_viewport().get_visible_rect().size," ",get_viewport().scaling_3d_scale," ",gs.preset_index())
	RenderingServer.frame_post_draw.connect(sample17)

func sample17() -> void:
	var stamp:=Time.get_ticks_usec()
	if tick17!=0:
		history17.append([stage17,Engine.get_frames_drawn(),stamp-tick17,
			RenderingServer.viewport_get_measured_render_time_gpu(view17),
			RenderingServer.viewport_get_measured_render_time_cpu(view17),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
	tick17=stamp

func end17() -> void:
	RenderingServer.frame_post_draw.disconnect(sample17)
	var f:=FileAccess.open(out.path_join("events.csv"),FileAccess.WRITE)
	f.store_line("event,frame,usec,gpu_ms,cpu_ms,draws")
	for row in history17:
		f.store_csv_line(PackedStringArray(row))
	f.close()
	print("RECORDED ",history17.size())
'''

def change(s, before, after):
    if s.count(before)!=1:
        raise ValueError(before)
    return s.replace(before, after)

def make(kind):
    raw=(Path(__file__).resolve().parent.parent/'field_0162'/(kind+'.gd')).read_text(encoding="utf-8-sig")
    s=raw[:raw.index("func shot(")]+"func shot(_tag: String) -> void:\n\tawait RenderingServer.frame_post_draw\n\n"+raw[raw.index("\nfunc ",raw.index("func shot("))+1:]
    def before(mark,code):
        nonlocal s
        start=s.rindex('\n',0,s.index(mark))+1
        indent=s[start:s.index(mark)]
        assert not indent.strip()
        s=change(s,mark,code+'\n'+indent+mark)
    if kind=='tools':
        before("var site=game.level",'begin17()')
        before('var focus:Vector3=', 'stage17="frame_evidence"')
        before('await key("1",.1)','stage17="light"')
        before('await key("4",.1)','stage17="select_camera"')
        before('await click(get_viewport()', 'stage17="photograph"')
        before('await key(slot,.09)','stage17="select_"+str(slot)')
        before('await key("E",.12)','stage17="sample_"+str(slot)')
        before('await key("J",.1)','stage17="journal"')
        before('print("KIT ",done)', 'end17()')
    else:
        s=s[:s.index('await measure(12000000,"office")')]+'await frames(120)\n\tbegin17()\n\tawait frames(12)\n\t'+s[s.index('var space=Time.get_ticks_usec()'):]
        before('var space=Time.get_ticks_usec()', 'stage17="open_board"')
        before('await click_control(room.board.map_buttons[2])','stage17="map"')
        before('await click_control(room.board.controls[0].back())','stage17="order"')
        before('await click_control(room.board.diff_buttons[1])','stage17="difficulty"')
        before('await shot("02-order")','stage17="close_board"')
        before('await action("journal")','stage17="journal"')
        s=s[:s.index('\tif "details" in args')]+'\tawait frames(25)\n\tend17()\n\tgs.quit_game()\n'
    return s.rstrip()+"\n"+PASSTHROUGH

if __name__=="__main__":
    folder=Path(sys.argv[1])
    folder.mkdir(exist_ok=True,parents=True)
    for name in ['tools','office']:
        (folder/(name+'.gd')).write_text(make(name),encoding='utf-8',newline='\n')
