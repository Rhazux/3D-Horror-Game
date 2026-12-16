"""Recompute the Windows Field 02 renderer trial, including the worst frames."""
import csv
import gzip
import hashlib
import json
import math
import statistics
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
ATLAS = ROOT / "docs" / "atlas-0.19"
DATA = ATLAS / "high-r6"
AREAS = ("hospital", "chapel", "post", "cinema")
VARIANTS = ("R5", "D")
RANGES = {
    "turn": ("hospital", 2490, 2601, "Corridor A"),
    "corridor": ("hospital", 2407, 2804, "Corridor A"),
    "station": ("hospital", 2805, 3120, "Nurses’ station"),
    "flash": ("chapel", 1315, 1334, "Public sanctuary"),
}
TEMPLATE = {
    "R5": "e2c48fe71eea0350ce56ac6816978121aa4f06516c791a4b08dc11e32e348530",
    "D": "af6c3e8912d3d58584856c58905f1e0dd0d12367596b3813ab83a84474135c5c",
}


def check(condition, message):
    if not condition:
        raise ValueError(message)


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def stats(rows):
    by_duration = sorted(rows, key=lambda x: float(x["wall_ms"]))
    values = [float(r["wall_ms"]) for r in by_duration]
    n = len(rows)
    check(n and values[0] > 0, "missing or invalid interval")
    return dict(
        fps=1000 / statistics.mean(values),
        low=1000 / statistics.mean(values[-math.ceil(n / 100):]),
        p99=values[math.ceil(.99 * n) - 1],
        worst=values[-1],
        within120=100 * sum(ms <= 1000 / 120 for ms in values) / n,
        within144=100 * sum(ms <= 1000 / 144 for ms in values) / n,
        gpu=statistics.mean(float(r["root_gpu_ms"]) for r in rows),
    )


def calculate(data=DATA, *, templates=TEMPLATE, pack_hashes=None):
    previous = json.loads((ATLAS / "perf/runs.json").read_text(encoding="utf-8"))
    reference = {row["area"]: row for row in previous if row["version"] == "Field02"}
    samples = json.loads((data / "runs.json").read_text(encoding="utf-8"))
    metrics = {}
    seen = set()
    for trial in samples:
        key = trial["name"]
        area, variant, number = trial["area"], trial["variant"], trial["rep"]
        ref = reference[area]
        check(key == f"{variant}-{number}-{area}" and key not in seen, key)
        seen.add(key)
        check(trial["exe"] == templates[variant] and trial["pck"] == (
            ref["pack_sha256"] if pack_hashes is None else pack_hashes[variant]), key)
        for field in ("settings", "inputs", "evidence", "ticks", "driver_sha256", "route_sha256"):
            check(trial[field] == ref[field], (key, field))
        check(abs(trial["metres"] - ref["metres"]) < 0.4, key)
        check(trial["camera_errors"] == [0, 0] and trial["ac"], key)
        path = data / (key + ".csv.gz")
        check(digest(path) == trial["sha256"], key)
        with gzip.open(path, "rt", encoding="utf-8") as file:
            frames = list(csv.DictReader(file))
        check(len(frames) == trial["frames"], key)
        for i, frame in enumerate(frames[1:], 1):
            delta = int(frame["wall_usec"]) - int(frames[i - 1]["wall_usec"])
            check(abs(1000 * float(frame["wall_ms"]) - delta) <= 1, (key, i))
            check(int(frame["frame"]) == i, (key, i))
        frames = frames[1:]  # First interval starts during setup.
        check(int(frames[-1]["tick"]) >= ref["ticks"] - 2, key)
        sections = {area: frames}
        for label, (source, start, end, room) in RANGES.items():
            if source == area:
                sections[label] = [r for r in frames if r["room"] == room and start <= int(r["tick"]) <= end]
        for label, section in sections.items():
            slow = max(section, key=lambda r: float(r["wall_ms"]))
            metrics.setdefault(label, {}).setdefault(variant, {})[str(number)] = {
                **stats(section), "n": len(section), "slow_tick": int(slow["tick"]),
            }
    check(seen == {f"{v}-{j}-{a}" for a in AREAS for v in templates for j in (1, 2, 3)}, "incomplete matrix")
    summary = {}
    for section, variants in metrics.items():
        summary[section] = {}
        for variant, group in variants.items():
            summary[section][variant] = {
                field: round(statistics.median(r[field] for r in group.values()), 4)
                for field in group["1"] if field not in ("slow_tick", "n")
            }
            summary[section][variant]["max_all"] = max(r["worst"] for r in group.values())
    return {"summary": summary, "individual": metrics}


if __name__ == "__main__":
    result = calculate()
    check(result == json.loads((DATA / "metrics.json").read_text(encoding="utf-8")), "metrics.json")
    for section, group in result["summary"].items():
        print(section, *(f"{v}: {r['fps']:.2f} / {r['low']:.2f}" for v, r in group.items()))
    print("24 runs verified. FPS and 1% low = median of three independent runs.")
