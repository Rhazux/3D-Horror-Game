"""Additional QA drivers. They never enter the timed matrix."""
from pathlib import Path

HERE = Path(__file__).resolve().parent
MODES = ("pictures", "side", "surface", "times", "audio", "projection")
HOSPITAL = [2496, 2522, 2537, 2577, 2600, 2805]
CHAPEL = [500, 581, 1169, 1322, 1327, 1332]


def fragment(filename):
    return (HERE / filename).read_text(encoding="utf-8")


def assemble(mode, area, text):
    if mode == "audio":
        return fragment("verify_audio.gd"), ["--headless"], "AUDIO_DONE"
    if mode == "projection":
        return fragment("check_projection.gd"), [], "PROJECTION_END"
    if area != "hospital" and not (area == "chapel" and mode == "pictures"):
        raise ValueError("Use the hospital route or chapel pictures.")
    if mode == "times":
        text = text.replace("active=true", "hooks()\n\tactive=true")
        text = text.replace("active=false\n\t\tstop_walk()", "active=false\n\t\tstore_times()\n\t\tstop_walk()")
        text = text.replace("count+=1", 'record("firstPhysics")\n\tcount+=1', 1)
        text = text.replace("var now=Time.get_ticks_usec()", 'record("firstProcess")\n\tvar now=Time.get_ticks_usec()')
        return text + "\n" + fragment("times.gd"), [], "CAMERA_END 0 0"
    fixed = ["--fixed-fps", "60"]
    if mode == "surface":
        cut = "if count==2496:\n\t\tactive=false\n\t\tprofile_surface.call_deferred()\n\t\treturn\n\t"
        text = text.replace("if count==2400:", cut + "if count==2400:")
        return text + "\n" + fragment("probe.gd").split("extends Node", 1)[1], fixed, "END_ISOLATION"
    warm = "var warm=Time.get_ticks_msec()+6000\n\t\twhile Time.get_ticks_msec()<warm:await get_tree().process_frame"
    prime = "for i in 360:await get_tree().process_frame\n\t\tRenderingServer.frame_post_draw.connect(_still)"
    text = text.replace(warm, prime)
    if mode == "side":
        text = text.replace("count+=1", fragment("side.gd.inc").rstrip(), 1)
        ticks = [2395, 2494, 2521, 2537, 3010]
    else:
        ticks = HOSPITAL if area == "hospital" else CHAPEL
        if area == "hospital":
            text = text.replace("count+=1", fragment("observe.gd.inc").rstrip(), 1)
    text += fragment("capture.gd.inc").replace("TICKS", str(ticks))
    if mode == "side":
        text = text.replace('frame.save_png(stem + ".png")', 'pass')
        text = text.replace('actor.cam.global_transform," ",last_room', 'get_viewport().get_camera_3d().global_transform')
    return text, fixed, "SHOT " + str(ticks[-1])
