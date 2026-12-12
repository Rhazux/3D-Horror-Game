"""Summarize live_route.gd CSV files, including unfiltered frame timing."""
import argparse
import csv
import gzip
import json
import math
import statistics
from pathlib import Path


def summarize(rows):
    if not rows:
        return None
    samples = sorted(float(row["wall_ms"]) for row in rows if float(row["wall_ms"]) > 0)
    if not samples:
        return None

    def slow_frames(fraction):
        count = math.ceil(len(samples) * fraction)
        return 1000 / statistics.mean(samples[-count:])

    def nearest_rank(fraction):
        return samples[math.ceil(len(samples) * fraction) - 1]

    return {
        "frames": len(samples),
        "mean_fps": 1000 / statistics.mean(samples),
        "low1_fps": slow_frames(.01),
        "low01_fps": slow_frames(.001),
        "p95_ms": nearest_rank(.95),
        "p99_ms": nearest_rank(.99),
        "max_ms": samples[-1],
        "percent_within_120_fps": 100 * sum(v <= 1000 / 120 for v in samples) / len(samples),
        "percent_within_144_fps": 100 * sum(v <= 1000 / 144 for v in samples) / len(samples),
    }


def summarize_file(path):
    opener = gzip.open if path.suffix == ".gz" else open
    with opener(path, "rt", encoding="utf-8-sig", newline="") as stream:
        rows = list(csv.DictReader(stream))
    gameplay = [row for row in rows if int(row["navigation_us"]) < 1000]
    return {
        "all_recorded": summarize(rows),
        "excluding_synthetic_path_planning": summarize(gameplay),
        "synthetic_navigation_frames": len(rows) - len(gameplay),
        "rapid_turn": summarize([row for row in gameplay if row["action"] == "rapid_turn"]),
        "flash": summarize([row for row in gameplay if row["storm"] == "storm"]),
        "after_flash": summarize([row for row in gameplay if row["storm"] == "post_storm"]),
        "door": summarize([row for row in gameplay if row["action"] == "door"]),
        "sprint": summarize([row for row in gameplay if row["action"] == "sprint"]),
        "journal": summarize([row for row in gameplay if row["journal"] == "1"]),
    }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("samples", type=Path, nargs="+")
    files = parser.parse_args().samples
    print(json.dumps({str(path): summarize_file(path) for path in files}, indent=2))
