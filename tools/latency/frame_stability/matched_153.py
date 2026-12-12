"""Compare only the beginning of each 0.15.2/0.15.3 input replay.

Run after copying samples.csv.gz and inputs to the two versioned atlases.
No game process, GPU or installed packages are needed for this report.
"""
import csv
import gzip
import json
import math
import statistics
from pathlib import Path

DOCS = Path(__file__).resolve().parents[3] / "docs"
BEFORE, AFTER = (DOCS / f"atlas-0.15.{n}" for n in (2, 3))


def samples(folder, code):
    with gzip.open(folder / "data/replay" / code / "samples.csv.gz", "rt", encoding="utf-8") as file:
        return list(csv.DictReader(file))


def stats(rows, first, last):
    part = [r for r in rows if first <= int(r["tick"]) <= last]
    times = sorted(float(r["wall_ms"]) for r in part)
    hands = [float(r["hand_gpu_ms"]) for r in part if float(r["hand_gpu_ms"]) > 0]
    return {
        "ticks": [first, last],
        "frames": len(times),
        "end_m": float(part[-1]["metres"]),
        "fps": round(1000 / statistics.mean(times), 2),
        "low1": round(1000 / statistics.mean(times[-math.ceil(len(times) / 100):]), 2),
        "median_hand_ms": round(statistics.median(hands), 3) if hands else None,
        "median_world_ms": round(statistics.median(float(r["root_gpu_ms"]) for r in part), 3),
        "worst_ms": max(times),
    }


def compare(code):
    a, b = [samples(folder, code) for folder in (BEFORE, AFTER)]
    tracks = [gzip.decompress((folder / "inputs" / f"{code}.json.gz").read_bytes()) for folder in (BEFORE, AFTER)]
    assert tracks[0] == tracks[1]
    track = json.loads(tracks[0])
    old, new = [{int(r["tick"]): r for r in rows} for rows in (a, b)]
    # Allow short transition jitter, then cut back to BEFORE the input
    # that started the divergent state. Never splice in later fragments.
    gap = 0
    limit = len(track)
    for t in sorted(old.keys() & new.keys()):
        gap = gap + 1 if old[t]["journal"] != new[t]["journal"] else 0
        if gap >= 12 or abs(float(old[t]["metres"]) - float(new[t]["metres"])) > .15:
            preceding = [
                i for i, row in enumerate(track[:t], start=1)
                if any(pressed and key == "interact" for key, pressed in row[4])
            ]
            if not preceding:
                raise ValueError(f"{code}: divergent before first interaction")
            limit = preceding[-1] - 1
            break
    return {"before": stats(a, 1, limit), "after": stats(b, 1, limit)}


def main():
    report = {p.name.split(".")[0]: compare(p.name.split(".")[0]) for p in sorted((AFTER / "inputs").glob("N*.json.gz"))}
    hospital = next(code for code in report if code.startswith("N1"))
    for folder, tag in [(BEFORE, "before"), (AFTER, "after")]:
        report[hospital]["corridor_" + tag] = stats(samples(folder, hospital), 2407, 2804)
    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    main()
