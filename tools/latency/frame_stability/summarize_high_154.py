"""Reproduce the 0.15.4 High time and camera comparisons from compressed samples.

Usage: python tools/latency/frame_stability/summarize_high_154.py docs/atlas-0.15.4-high/samples OUTPUT
The first drawn frame of each run starts with an incomplete interval.
"""
import argparse
import csv
import gzip
import json
import math
from pathlib import Path
from statistics import mean, median


MAPS = {0: "Nemocnice", 3: "Kaple", 1: "Kino", 2: "Třídírna"}
SECTIONS = {
    0: [(0, 4, "Recepce"), (4, 8, "Blesk u pultu"), (34, 40, "Návrat k pultu"),
        (40, 48, "Chodba A a dveře"), (48, 52, "Sesterna")],
    3: [(5, 10, "Loď"), (18, 22, "Zářivka a okna")],
    1: [(9, 23, "Hlediště")],
    2: [(10, 23, "Hala")],
}


def read(root, name):
    with gzip.open(root / (name + ".gz"), "rt", encoding="utf-8-sig", newline="") as stream:
        return stream.read()


def table(folder, name, rows):
    with (folder / name).open("w", encoding="utf-8", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=list(rows[0]), lineterminator="\n")
        writer.writeheader()
        writer.writerows(rows)


def describe(rows):
    times = sorted(float(row["wall_ms"]) for row in rows)
    n = len(times)
    if n == 0 or times[0] <= 0:
        raise ValueError("Invalid frame times")
    info = dict(frames=n, fps=1000 / mean(times),
                low1=1000 / mean(times[-math.ceil(n * .01):]),
                low01=1000 / mean(times[-math.ceil(n * .001):]),
                p95=times[math.ceil(n * .95) - 1], p99=times[math.ceil(n * .99) - 1],
                max=times[-1], over16=sum(t > 16.67 for t in times),
                over33=sum(t > 33.33 for t in times),
                below120pct=100 * sum(t > 1000 / 120 for t in times) / n)
    for k in ("root_render_cpu_ms", "root_gpu_ms", "hand_gpu_ms", "process_ms",
              "physics_ms", "draws", "objects", "triangles"):
        info[k] = median(float(r[k]) for r in rows)
    for k in ("vram_bytes", "tex_bytes"):
        info[k[:-6] + "_MiB"] = max(float(r[k]) for r in rows) / 1048576
    return {k: round(v, 3) for k, v in info.items()}


def load_frames(root, key):
    rows = list(csv.DictReader(read(root, key + ".csv").splitlines()))[1:]
    if not rows or any(int(b["draw_frame"]) <= int(a["draw_frame"]) for a, b in zip(rows, rows[1:])):
        raise ValueError(f"{key}: missing samples or invalid order")
    return rows


def check(key, rows, ref):
    current = {row["tick"]: row for row in rows}
    common = current.keys() & ref.keys()
    distance = max(math.dist([float(current[t][k]) for k in "xyz"],
                             [float(ref[t][k]) for k in "xyz"]) for t in common)
    angle = max(abs(math.remainder(float(current[t][k]) - float(ref[t][k]), math.tau))
                for t in common for k in ("yaw", "pitch"))
    ui = sum(current[t]["journal"] != ref[t]["journal"] for t in common)
    if len(common) < .95 * len(ref) or distance > .1 or angle > .04 or ui > 3:
        raise ValueError(f"Check camera and input alignment in {key}: {len(common)}, {distance}, {angle}, {ui}")
    return dict(id=key, common=len(common), max_m=round(distance, 5), max_rad=round(angle, 6), ui_diffs=ui)


def main(root, out):
    out.mkdir(parents=True, exist_ok=True)
    metadata = json.loads(read(root, "metadata.json"))
    runs, routes, totals, sections, timeline = [], [], [], [], []
    for m, name in MAPS.items():
        ref = {r["tick"]: r for r in load_frames(root, f"paired0{m}A")}
        track = json.loads(read(root, f"walk{m}.json"))
        turns = set()
        for i in range(1, len(track)):
            if abs(math.remainder(track[i][0] - track[i-1][0], math.tau)) >= math.pi / 6:
                turns.update(range(i + 1, i + 16))
        for version in ("A", "high"):
            frames, per = [], []
            for run in range(3):
                key = f"paired{run}{m}{version}"
                rows = load_frames(root, key)
                meta = metadata[key]
                routes.append(dict(**check(key, rows, ref), events=meta["events"], collected=meta["collected"]))
                info = dict(id=key, map=name, version=version, **describe(rows), **meta,
                            meters=float(rows[-1]["metres"]),
                            pipelines=int(rows[-1]["pipeline_total"]) - int(rows[0]["pipeline_total"]))
                runs.append(info)
                per.append(info)
                frames.extend(rows)
            result = dict(map=name, version=version, runs=len(per), **describe(frames))
            for k in ("temperature.gpu", "clocks.current.graphics", "power.draw", "utilization.gpu", "meters", "load_ms"):
                result[k] = median(r[k] for r in per)
            for label, group in (
                ("turn", [r for r in frames if r["journal"] == "0" and int(r["tick"]) in turns]),
                ("move", [r for r in frames if r["journal"] == "0" and r["action"] in ("sprint", "walk", "rapid_turn")])
            ):
                part = describe(group)
                for k in ("frames", "fps", "low1", "p99", "triangles", "draws", "below120pct"):
                    result[label + "_" + k] = part[k]
            totals.append(result)
            for second in range(52 if m == 0 else 23):
                window = [r for r in frames if (int(r["tick"]) - 1) // 60 == second]
                t = describe(window)
                timeline.append(dict(map_id=m, version=version, second=second, frames=t["frames"],
                                     avg_ms=round(1000/t["fps"], 3), p99=t["p99"],
                                     root_gpu_ms=t["root_gpu_ms"], below120pct=t["below120pct"]))
            for a, b, title in SECTIONS[m]:
                segment = [r for r in frames if 60 * a < int(r["tick"]) <= 60 * b]
                sections.append(dict(map=name, version=version, section=title, start=a, end=b, **describe(segment)))
    for file, data in [("runs", runs), ("summary", totals), ("routes", routes), ("sections", sections), ("timeline", timeline)]:
        table(out, file + ".csv", data)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("samples", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    main(args.samples, args.output)
