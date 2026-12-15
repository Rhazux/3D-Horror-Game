"""Verify the R4 atlas offline, including comparisons and all 24 native timed walks."""
from pathlib import Path
import csv
import hashlib
import json
import runpy
import sys


HERE = Path(__file__).resolve().parent
ATLAS = HERE.parents[2] / "docs" / "atlas-0.18"
ROOT = ATLAS / "high-r4"
DATA = ROOT / "data"
report = runpy.run_path(str(HERE / "report.py"))


def read(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def records(path):
    with path.open(encoding="utf-8-sig", newline="") as stream:
        return list(csv.DictReader(stream))


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def check(value, error):
    if not value:
        raise ValueError(error)


def charts():
    views = read(DATA / "views.json")
    details = read(DATA / "diagnostics.json")
    html = (ROOT / "index.html").read_text(encoding="utf-8")
    check(set(views) == set(details) == {"hospital", "chapel"}, "areas")
    for area, pairs in views.items():
        check(len({p["tick"] for p in pairs}) == len(pairs) == 24, area)
        for p in pairs:
            check(p["transform"].startswith("[X: ") and .985 <= p["ssim"] <= 1, p)
            for version in ("R3", "R4"):
                path = ROOT / "images" / f"{area}-{version}-{p['tick']}.jpg"
                check(digest(path) == p[version]["jpg"], path)
                check(len(bytes.fromhex(p[version]["png"])) == 32, "PNG digest")
        for version in ("R3", "R4"):
            rows = records(DATA / f"{area}-{version}-layers.csv")
            by_frame = {int(row["frame"]): row for row in rows}
            check(len(by_frame) == len(rows) > 500, area)
            for item in details[area][version]:
                row = by_frame[item["frame"]]
                check(all(float(row[k]) == v for k, v in item.items()), item)
    hall, chapel = details["hospital"], details["chapel"]
    for k in ("visible", "vis_tris", "vis_calls"):
        check(hall["R3"][0][k] == hall["R4"][0][k], k)
    check([hall[v][0]["shadow"] for v in ("R3", "R4")] == [1758, 901], "turn")
    passes = (DATA / "light-passes.txt").read_text(encoding="utf-8").splitlines()
    for i, wanted in enumerate([(142, 0, 63), (646, 352, 195), (646, 0, 195)]):
        total = [0, 0, 0]
        for line in passes:
            if not line.startswith(f"LTB {3602+i} ") or "(-7.350194," in line:
                continue
            group = 0 if " SUN " in line else (1 if "(10.275, 2.55, 20.625)" in line else 2)
            total[group] += int(line.split()[-1])
        check(tuple(total) == wanted, total)
        if i < 2:
            check(sum(total) == chapel["R3"][i]["shadow"], total)
    for version, targets in (("R3", [910, 2024]), ("R4", [878, 1651])):
        check([f["objects"] for f in chapel[version]] == targets, "global counts")
    packed = html.split('<script id="payload" type="application/json">', 1)[1].split("</script>", 1)[0]
    page = json.loads(packed)
    check(page["summary"] == read(DATA / "metrics.json")["summary"], "page summary")
    check(page["views"] == views and page["layers"] == details, "page images and diagnostics")


def walks():
    builds = {v: read(ATLAS / f"data/windows-{v.lower()}.json") for v in ("R3", "R4")}
    meta = read(DATA / "runs.json")
    ids = set()
    for r in meta:
        name, area = r["name"], r["area"]
        v, rep = r["version"], r["rep"]
        check(name == ("build" if v == "R4" else "ref") + f"-{rep-1}-" +
              str(["hospital", "cinema", "post", "chapel"].index(area)), name)
        check(r["game_sha256"] == builds[v]["template"], name)
        check(r["pack_sha256"] == builds[v]["files"]["Odlozene-spisy.pck"], name)
        check(r["driver_sha256"] == meta[0]["driver_sha256"], name)
        check(r["settings"] == meta[0]["settings"] and r["gpu"] == meta[0]["gpu"], name)
        check("native (1920.0, 1080.0) ratio 1.0" in r["settings"] and
              "cap 0 MSAA 2 fog true SSR true SDFGI true" in r["settings"], name)
        check(r["session"] == "current" and r["preset"] == 2, name)
        path = DATA / (name + ".csv.gz")
        check(digest(path) == r["csv_sha256"], name)
        trace = records(DATA / (name + "-gpu.csv"))
        check(len(trace) > 25 and float(trace[-1]["seconds"]) > 20, name)
        rows = report["load"](path)
        check(len(rows) == r["frames"] and int(rows[-1]["tick"]) >= r["ticks"]-2, name)
        ids.add((area, v, rep))
    areas = {"hospital", "post", "cinema", "chapel"}
    check(len(meta) == 24 and ids == {(a, v, n) for a in areas for v in ("R3", "R4")
                                      for n in (1, 2, 3)}, "24 walks")
    for area in areas:
        check(len({(r["route_sha256"], r["code"], r["ticks"], r["inputs"], r["evidence"])
                   for r in meta if r["area"] == area}) == 1, area)
    runs, blocks = report["collect"](DATA)
    actual = dict(summary=report["summarize"](runs), corridor=report["summarize"](blocks), runs=runs)
    check(json.loads(json.dumps(actual)) == read(DATA / "metrics.json"), "frame statistics")
    cases, shutter = read(DATA / "cases.json"), read(DATA / "shutter.json")
    check(len(cases) == len({row["code"] for row in cases}) == 4, "four cases")
    check(all(r["score"] == [2, 2] and r["archive_keys"] > 0 for r in cases), "archive")
    check({r["mode"] for r in shutter if r["status"] == "pass"} == {"frame", "saves", "close"}, "photos")
    check(all(r["exe"] == builds["R4"]["template"] for r in cases + shutter), "game")
    print("PASS", len(meta), "walks,", sum(r["frames"] - 1 for r in meta),
          "intervals, 4 archived cases, 3 shutter tests")


if __name__ == "__main__":
    charts()
    print("PASS 48 paired images, 4 diagnostic traces and 3 light passes")
    if "--charts-only" not in sys.argv:
        walks()
