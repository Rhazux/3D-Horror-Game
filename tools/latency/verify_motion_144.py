"""Evaluate export frame sequences along with tool_motion_144.gd telemetry."""
import csv
import json
import math
import statistics
import subprocess
import sys
from pathlib import Path

TIPS = {"lift_tape": (.113, .046), "print": (.098, .030),
        "sample": (.091, .033), "tweezers": (.074, .029)}
# Sample five patches at knuckles and thumb, in the moving grip's own frame.
POINTS = ((.45, .52), (.56, .54), (.54, .47), (.60, .62), (.39, .47))


def check(folder, ffmpeg):
    with (folder / "motion.csv").open(encoding="utf8") as f:
        rows = list(csv.DictReader(f))
    assert rows and len(rows) == len(list(folder.glob("frame*.jpg")))
    command = [ffmpeg, "-loglevel", "error", "-threads", "2", "-framerate", "60",
               "-i", str(folder / "frame%04d.jpg"), "-vf", "scale=400:225",
               "-pix_fmt", "gray", "-f", "rawvideo", "-"]
    patches = []
    with subprocess.Popen(command, stdout=subprocess.PIPE) as proc:
        for frame, row in enumerate(rows):
            pixels = proc.stdout.read(400 * 225)
            assert len(pixels) == 400 * 225 and int(row["frame"]) == frame
            assert int(row["visible"]) <= 1
            if row["journal"] == "1" or row["visible"] == "0":
                patches.append({})
                continue
            x, y, r, s = (float(row[k]) for k in ("x", "y", "rotation", "scale"))
            tip = complex(*TIPS[row["tool"]])
            axis = complex(math.cos(r), math.sin(r)) * 623 * s
            values = {}
            for uv in POINTS:
                p = (complex(x, y) + (complex(*uv) - tip) * axis) / 4
                u, v = round(p.real), round(p.imag)
                if not (3 <= u < 397 and 3 <= v < 222):
                    continue
                values[uv] = statistics.median(pixels[(v+j)*400+u+i]
                                              for j in range(-2, 3) for i in range(-2, 3))
            patches.append(values)
        assert not proc.stdout.read(1) and proc.wait() == 0
    jumps = []
    for i in range(1, len(rows) - 1):
        if rows[i-1]["tool"] != rows[i+1]["tool"]:
            continue
        a, b, c = patches[i-1:i+2]
        delta = [abs(b[k] - (a[k]+c[k])/2) for k in a.keys() & b.keys() & c.keys()
                 if abs(a[k]-c[k]) <= 12]
        if len(delta) >= 3:
            jumps.append((i, statistics.median(delta)))
    return dict(frames=len(rows), tested_triplets=len(jumps),
                largest_median_spike=max((v for _, v in jumps), default=None),
                spikes=[i for i, v in jumps if v > 20],
                double_hands=sum(int(r["visible"]) > 1 for r in rows),
                max_scale=max(float(r["scale"]) for r in rows))


if __name__ == "__main__":
    print(json.dumps({Path(p).name: check(Path(p), sys.argv[1]) for p in sys.argv[2:]},
                     indent=2))
