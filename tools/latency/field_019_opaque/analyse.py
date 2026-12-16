"""Check the Field 02 H matrix and the PCM comparison against the same R5 baseline."""
import csv
import gzip
import json
import statistics
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
SHARED = HERE.parent / "field_019_r6"
sys.path.insert(0, str(SHARED))
# This entry point has the same basename as the older command.
import runpy

shared = runpy.run_path(str(SHARED / "analyse.py"))
check = shared["check"]
DATA = shared["ATLAS"] / "opaque"
AREAS = shared["AREAS"]
TEMPLATE = {"R5": shared["TEMPLATE"]["R5"], "H": "04496d8b9526cf3c6183bb7613989072c15511db501eb6473b6efbbfcb2b69d4"}
PACK = {
    "R5": "b05fe9f2a22a9ae27cdc2b6a502fbd1829c7c0a0c96d8937770985f9293b004f",
    "H": "5be38567e7b84729592dc55d751fa0d998bb734bf6eb92bf1a9b3c2369d926e0",
}


def calculate():
    return shared["calculate"](DATA, templates=TEMPLATE, pack_hashes=PACK)


def audio():
    def records(version):
        with gzip.open(DATA / ("audio-" + version + ".csv.gz"), "rt", encoding="utf-8") as file:
            return list(csv.DictReader(file))

    left, right = records("R5"), records("H")
    check(len(left) == len(right) == 1368, "seek count")
    for a, b in zip(left, right):
        check(all(a[k] == b[k] for k in ("asset", "position", "sha256")), (a, b))
    assets = sorted(set(r["asset"] for r in left))
    check(len(assets) == 8, "asset count")
    return {
        asset: {
            version: statistics.median(int(r["seek_us"]) for r in rows if r["asset"] == asset)
            for version, rows in (("R5", left), ("H", right))
        } for asset in assets
    }


if __name__ == "__main__":
    result = calculate()
    check(result == json.loads((DATA / "metrics.json").read_text(encoding="utf-8")), "metrics")
    check(audio() == json.loads((DATA / "audio.json").read_text(encoding="utf-8")), "audio")
    for section, group in result["summary"].items():
        print(section, *(f"{v}: {r['fps']:.2f} / {r['low']:.2f}" for v, r in group.items()))
    print("24 runs verified. PCM matched for all 1368 comparisons.")
