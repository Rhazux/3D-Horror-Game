"""Verify the High R3 field measurements, paired control and camera alignment.

Run with Python 3.12+ from any working directory. No GPU or game profile needed.
"""
import csv
import hashlib
import json
from pathlib import Path
from statistics import median

import report

ROOT = Path(__file__).resolve().parents[3]
ATLAS = ROOT / "docs/atlas-0.18"
DATA = ATLAS / "high-r3/data"
ROUTES = ROOT / "docs/atlas-0.17/data/frames"
DRIVER = ROOT / "tools/latency/frame_stability/routes_154.gd"
AREAS = ("hospital", "cinema", "post", "chapel")
SETS = ("R2", "R3")
SETTINGS = ("SETTINGS native (1920.0, 1080.0) ratio 1.0 FOV 75.0 vsync false "
            "cap 0 MSAA 2 fog true SSR true SDFGI true")


def read(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def check(ok, description):
    if not ok:
        raise ValueError(description)


def digest(path, text=False):
    raw = path.read_bytes()
    if text:
        raw = raw.replace(b"\r\n", b"\n")
    return hashlib.sha256(raw).hexdigest()


def audit(folder, areas, binaries):
    runs = read(folder / "runs.json")
    expected = {(area, build, rep) for area in areas for build in SETS for rep in range(1, 4)}
    actual = {(r["area"], r["version"], r["rep"]) for r in runs}
    check(len(runs) == len(expected) and actual == expected, "missing or repeated trial")
    check(len({r["name"] for r in runs}) == len(runs), "repeated filename")
    check(len({r["gpu"] for r in runs}) == 1, "GPU changed")
    for area in areas:
        check(len({(r["code"], r["ticks"], r["inputs"], r["evidence"])
                   for r in runs if r["area"] == area}) == 1, area + " different route")
    for r in runs:
        n = r["name"]
        source = folder / (n + ".csv.gz")
        check(digest(source) == r["csv_sha256"], n + " frame data")
        check(r["settings"] == SETTINGS, n + " display settings")
        check(r["game_sha256"] == binaries[r["version"]], n + " renderer")
        check(r["driver_sha256"] == digest(DRIVER, True), n + " driver")
        route = ROUTES / ("path%d.json" % AREAS.index(r["area"]))
        check(r["route_sha256"] == digest(route, True), n + " movement input")
        with (folder / (n + "-gpu.csv")).open(encoding="utf-8-sig") as file:
            telemetry = list(csv.DictReader(file))
        check(len(telemetry) > 25, n + " telemetry")
        rows = report.load(source)
        check(len(rows) == r["frames"], n + " frame count")
        for a, b in zip(rows, rows[1:]):
            elapsed = int(b["wall_usec"]) - int(a["wall_usec"])
            check(elapsed == round(1000 * float(b["wall_ms"])), n + " time delta")
            check(int(b["frame"]) == int(a["frame"]) + 1, n + " frame gap")
    series, blocks = report.collect(folder)
    metrics = {
        "summary": report.summarize(series),
        "corridor": {str(k): v for k, v in report.summarize(blocks).items()},
        "runs": series,
    }
    check(read(folder / "metrics.json") == metrics, "metrics mismatch " + str(folder))
    check(len(blocks) == 27, "corridor time bins")
    print(folder.name, len(runs), "trials,", sum(r["frames"] - 1 for r in runs), "intervals")


def images():
    def shots(key):
        text = (DATA / ("cameras" + key + ".txt")).read_text(encoding="utf8")
        return {line.split()[1]: line for line in text.splitlines() if line.startswith("SHOT ")}

    a, b = map(shots, SETS)
    with (DATA / "pairs.csv").open(encoding="utf8") as file:
        records = list(csv.DictReader(file))
    check(len(a) == len(records) == 24 and a == b, "camera or location changed")
    check(set(a) == {row["tick"] for row in records}, "different capture ticks")
    for key in SETS:
        for tick in a:
            path = DATA.parent / "images" / (key + "-" + tick + ".jpg")
            check(path.read_bytes().endswith(b"\xff\xd9"), "incomplete JPEG " + str(path))
    print("24 matched cameras. Reported median SSIM", median(float(r["ssim_y_8x8"]) for r in records))


if __name__ == "__main__":
    before = read(ATLAS / "data/windows-r2.json")
    after = read(ATLAS / "data/windows-r3.json")
    check(before["files"]["Odlozene-spisy.pck"] == after["files"]["Odlozene-spisy.pck"],
          "game content changed")
    builds = {"R2": before["template"], "R3": after["template"]}
    audit(DATA, AREAS, builds)
    images()
    cases = read(DATA / "cases.json")
    check({r["code"][1] for r in cases} == set("1234"), "missing map")
    check(all(r["exe"] == builds["R3"] and r["score"] == [2, 2] and r["archive_keys"] > 0
              for r in cases), "automated cases")

    windows = read(DATA / "chapel.json")
    check(len(windows) == 10, "three historical, four diagnostic and three current walks")
    for item in windows:
        n = item["test"]
        if n.startswith(("stable-", "build-")):
            frames = report.load(DATA / (n.replace("stable-", "ref-") + ".csv.gz"))[1:]
            near = [float(t["wall_ms"]) for t in frames if 755 <= int(t["tick"]) <= 762]
            check(max(near) == item["target_ms"], n + " local wall time")
            peak = max((t for t in frames if 720 <= int(t["tick"]) <= 803), key=lambda t: float(t["wall_ms"]))
            check((float(peak["wall_ms"]), int(peak["tick"])) == (item["peak_ms"], item["peak_tick"]), n)
        if n.startswith("chap-phase-"):
            with (DATA / f"chapel-phases-{n[-1]}.csv").open() as f:
                rows = [r for r in csv.DictReader(f) if 755 <= int(r["tick"]) <= 762]
            check(max(int(r["pre_draw_us"]) - int(r["process_start_us"]) for r in rows) == item["script_us"], n)
            check(max(int(r["post_draw_us"]) - int(r["pre_draw_us"]) for r in rows) == item["render_us"], n)
    check(windows[0]["peak_ms"] == 48.308 and windows[0]["peak_tick"] == 760, "historical hitch")
    check(digest(ROOT / "tools/engine/sdfgi-frame-balance.patch", True) ==
          after["files"]["Licence/sdfgi-frame-balance.patch"], "published patch")
    print("PASS High R3")
