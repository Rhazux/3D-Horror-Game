"""Summarise a private history run. No individual answers or raw cases in output."""
import argparse
from collections import Counter
import json
from itertools import combinations
from pathlib import Path
from history import check, snapshot

LAGS = (1, 3, 5, 10)
FIELDS = ("code", "key", "premise", "who", "victim", "room", "method", "dispatch", "proof", "time",
          "opening", "ending", "start_sector", "final_sector", "route", "tools", "shape", "pair", "dependencies", "order",
          "arc", "narrow_arc", "normalized", "scene", "atmosphere", "first_delay", "calm_events")
DISTRIBUTIONS = ("method", "dispatch", "proof", "opening", "ending", "premise", "time", "scene")
WEIGHTS = {"opening": 1, "premise": 2, "shape": 2, "method": 2, "dispatch": 3,
           "route": 3, "pair": 1, "ending": 1, "time": 1, "tools": 1}


def enrich(r):
    r["start_sector"], r["final_sector"] = r["route"][0], r["route"][-1]
    r["arc"] = (r["opening"], r["proof"], r["ending"])
    r["narrow_arc"] = (r["opening"], r["dispatch"], r["ending"])
    r["normalized"] = (r["premise"], r["shape"], r["arc"], r["tools"], r["time"], r["pair"], r["dependencies"], r["order"])
    return r


def analyse(rows):
    if [r["request"] for r in rows] != list(range(100)):
        raise ValueError("Invalid request order")
    repeats = {}
    in_window = {}
    for lag in LAGS:
        pairs = list(zip(rows, rows[lag:]))
        repeats[lag] = {k: sum(a[k] == b[k] for a, b in pairs) for k in FIELDS}
        in_window[lag] = {k: sum(any(r[k] == p[k] for p in rows[i-lag:i])
                                 for i, r in enumerate(rows) if i >= lag) for k in FIELDS}
    types = {k: dict(sorted(Counter(str(row[k]) for row in rows).items())) for k in DISTRIBUTIONS}
    distinct = {k: len({json.dumps(r[k]) for r in rows}) for k in FIELDS}
    rank = max((sum(w for k, w in WEIGHTS.items() if a[k] == b[k]), a["code"], b["code"])
               for a, b in combinations(rows, 2))
    bounded = sum(any(x.startswith("bounded choice:") for x in r["log"]) for r in rows)
    rejected = sum(x.startswith("validation:") for r in rows for x in r["log"])
    return {"repeats": repeats, "window": in_window, "types": types, "distinct": distinct,
            "bounded_choice": bounded, "validation_rejections": rejected, "closest": rank}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path)
    parser.add_argument("output", type=Path, help="New .json report")
    args = parser.parse_args()
    check(args.folder)
    sources = json.loads((args.folder / "sources.json").read_text())
    if sources != snapshot():
        print("Historic report only. Current source differs from the original measurement.")
    groups = {}
    for series in range(16):
        rows = (args.folder / "control/data" / f"{series:02d}/private_0.jsonl").read_text(encoding="utf-8")
        groups[f"{series // 4 + 1}.{series % 4 + 1}"] = analyse(
            [enrich(json.loads(line)) for line in rows.splitlines()])
    totals = {}
    for kind in ("repeats", "window"):
        totals[kind] = {lag: {k: sum(x[kind][lag][k] for x in groups.values()) for k in FIELDS}
                        for lag in LAGS}
    totals["types"] = {k: dict(sum((Counter(x["types"][k]) for x in groups.values()), Counter()))
                       for k in DISTRIBUTIONS}
    for key in ["bounded_choice", "validation_rejections"]:
        totals[key] = sum(x[key] for x in groups.values())
    report = {"src_sha256_lf": sources, "closest_weights": WEIGHTS, "totals": totals, "groups": groups}
    with args.output.open("x", encoding="utf-8") as handle:
        json.dump(report, handle, ensure_ascii=False, indent=2)
        handle.write("\n")
    for lag in LAGS:
        print(lag, totals["repeats"][lag])
    print(totals["types"], totals["bounded_choice"], totals["validation_rejections"])


if __name__ == "__main__":
    main()
