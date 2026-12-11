"""Check the captured frames and actual Godot Skeleton3D poses. Requires ffmpeg."""
import csv
import json
import math
import statistics
import subprocess
import sys
from pathlib import Path


def check(folder, ffmpeg):
    with (folder / "joints.csv").open(encoding="utf8") as f:
        samples = list(csv.DictReader(f))
    with (folder / "motion.csv").open(encoding="utf8") as f:
        motion = list(csv.DictReader(f))
    assert len(samples) == len(motion) == len(list(folder.glob("frame*.jpg")))
    draw = [r for r in samples if r["section"] == "draw"]
    contact = [r for r in samples if r["section"] == "contact"]
    names = list(samples[0])[7:]
    assert len(names) == 15

    def movement(group):
        return {k: round(math.degrees(max(float(r[k]) for r in group) -
                                      min(float(r[k]) for r in group)), 4) for k in names}

    cmd = [ffmpeg, "-loglevel", "error", "-threads", "2", "-framerate", "60",
           "-i", str(folder / "frame%04d.jpg"), "-vf", "scale=800:450",
           "-pix_fmt", "gray", "-f", "rawvideo", "-"]
    intensity = {}
    with subprocess.Popen(cmd, stdout=subprocess.PIPE) as proc:
        for i, (r, m) in enumerate(zip(samples, motion)):
            assert i == int(r["frame"]) == int(m["frame"])
            assert int(m["visible"]) == 1 - int(m["journal"])
            frame = proc.stdout.read(800 * 450)
            assert len(frame) == 800 * 450
            x, y = (round(float(r[key]) / 2) for key in ("thumb_x", "thumb_y"))
            if m["visible"] == "1" and 6 < x < 793 and 6 < y < 443:
                intensity[i] = statistics.median(frame[(y+dy)*800+x+dx]
                                                for dy in range(-5, 6) for dx in range(-5, 6))
        assert not proc.stdout.read(1) and proc.wait() == 0
    spikes = {}
    for i, val in intensity.items():
        if i-1 not in intensity or i+1 not in intensity:
            continue
        if samples[i-1]["mesh"] != samples[i+1]["mesh"]:
            continue
        a, c = intensity[i-1], intensity[i+1]
        if abs(a-c) <= 12:
            spikes[i] = abs(val - (a+c)/2)
    return dict(frames=len(samples), draw_deg=movement(draw),
                contact_deg=movement(contact) if contact else {},
                max_pressure=max(float(r["jaw_pressure"]) for r in samples),
                tested_triplets=len(spikes), spikes=[i for i in spikes if spikes[i] > 20],
                peak=max(spikes.values()))


if __name__ == "__main__":
    print(json.dumps({Path(p).name: check(Path(p), sys.argv[1]) for p in sys.argv[2:]},
                     indent=2))
