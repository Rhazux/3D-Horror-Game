"""Recompute the Windows High R5 comparison offline. Run with Python 3.12."""
import csv
import hashlib
from html.parser import HTMLParser
import json
from pathlib import Path
import runpy

HERE = Path(__file__).resolve().parent
ATLAS = HERE.parents[2] / "docs" / "atlas-0.18"
ROOT = ATLAS / "high-r5"
DATA = ROOT / "data"
report = runpy.run_path(str(HERE / "report.py"))


def read(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


class Page(HTMLParser):
    def __init__(self):
        super().__init__()
        self.ids = set()
        self.refs = []

    def handle_starttag(self, tag, attrs):
        values = dict(attrs)
        if "id" in values:
            assert values["id"] not in self.ids
            self.ids.add(values["id"])
        for attr in ("src", "href"):
            if attr in values:
                self.refs.append(values[attr])


def verify():
    if not __debug__:
        raise RuntimeError("Run without -O so assertions are active")
    packages = {v: read(ATLAS / "data" / f"windows-{v.lower()}.json") for v in ("R4", "R5")}
    new = packages["R5"]
    assert packages["R4"]["template"] != new["template"]
    assert len(new["files"]) == 26 and new["files"]["Odlozene-spisy.exe"] == new["template"]
    assert sha(HERE.parents[1] / "engine" / "field-frame-stability.patch") == new["files"]["Licence/field-frame-stability.patch"]
    rows = read(DATA / "runs.json")
    assert len(rows) == len({r["name"] for r in rows}) == 24
    by_run = {}
    for trial in rows:
        k = trial["name"]
        source = packages[trial["version"]]
        assert trial["session"] == "current" and trial["preset"] == 2
        assert trial["game_sha256"] == source["template"]
        assert trial["pack_sha256"] == source["files"]["Odlozene-spisy.pck"]
        assert trial["driver_sha256"] == sha(HERE.parent / "frame_stability" / "routes_154.gd")
        assert trial["ticks"] == (3121 if trial["area"] == "hospital" else 1381)
        assert "MSAA 2 fog true SSR true SDFGI true" in trial["settings"]
        assert sha(DATA / (k + ".csv.gz")) == trial["csv_sha256"]
        with (DATA / (k + "-gpu.csv")).open(encoding="utf-8") as file:
            assert len(list(csv.DictReader(file))) > 25
        by_run[k] = trial
    for area in ("hospital", "chapel", "post", "cinema"):
        items = [r for r in rows if r["area"] == area]
        assert len({(r["code"], r["route_sha256"], r["inputs"], r["evidence"]) for r in items}) == 1
        for v in ("R4", "R5"):
            assert sorted(r["rep"] for r in items if r["version"] == v) == [1, 2, 3]
    groups, blocks = report["collect"](DATA)
    stored = read(DATA / "metrics.json")
    assert stored["summary"] == report["summarize"](groups) and stored["runs"] == groups
    assert stored["corridor"] == {str(k): v for k, v in report["summarize"](blocks).items()}
    assert read(DATA / "openings.json") == runpy.run_path(str(HERE / "openings.py"))["calculate"](DATA)
    assert read(DATA / "turn.json") == runpy.run_path(str(HERE / "openings.py"))["turning"](DATA)
    # Totals across all three runs are separate from the medians on the main dashboard.
    analysis = runpy.run_path(str(HERE / "openings.py"))
    windows = read(DATA / "openings.json")
    for version, count, slow, opened, late in (("R4", 723, 166, 322, 35), ("R5", 708, 210, 338, 9)):
        scan = analysis["budget"](DATA)[version]
        spans = scan["spans"]
        assert sum(r["frames"] for r in spans) == scan["total"] == count
        assert sum(r["misses"] for r in spans) == slow
        assert all(len(val) == 1 for val in scan["pipelines"].values())
        events = [r for g in windows.values() for r in g[version]]
        assert sum(r["frames"] for r in events) == opened and sum(r["over"] for r in events) == late
        print(version, "turn samples and misses", [(r["frames"], r["misses"]) for r in spans])
    with (DATA / "maxima.csv").open(encoding="utf-8") as stream:
        maxima = list(csv.DictReader(stream))
    assert len(maxima) == 30
    for row in maxima:
        assert row["run"] in by_run
        r = by_run[row["run"]]
        values = report["load"](DATA / (row["run"] + ".csv.gz"))[1:]
        if row["section"] == "turn":
            values = [t for t in values if 2490 <= int(t["tick"]) <= 2601 and t["room"] == "Corridor A"]
        else:
            assert row["section"] == r["area"]
        worst = max(values, key=lambda x: float(x["wall_ms"]))
        assert all(worst[x] == row[x] for x in ("tick", "wall_ms", "action", "journal", "room"))
    extra = read(DATA / "entry.json")
    assert [r["cache"] for r in extra] == ["fresh", "warm"] * 2
    assert len({r["name"] for r in extra}) == 4
    for run in extra:
        path = DATA / (run["name"] + ".csv.gz")
        assert sha(path) == run["csv_sha256"]
        assert run["game_sha256"] == new["template"]
        assert run["pack_sha256"] == new["files"]["Odlozene-spisy.pck"]
        assert run["route_sha256"] == next(r["route_sha256"] for r in rows if r["area"] == "post")
        frames = report["load"](path)[1:]
        values = report["stats"](frames)
        assert all(values[k] == run[k] for k in ("avg", "low", "worst"))
        window = [r for r in frames if 90 <= int(r["tick"]) <= 105]
        peak = max(window, key=lambda x: float(x["wall_ms"]))
        assert int(peak["tick"]) == run["tick"] and float(peak["wall_ms"]) == run["wall_ms"]
        assert max(float(r["root_render_cpu_ms"]) for r in window) == run["render_cpu_peak"]
        assert max(float(r["root_gpu_ms"]) for r in window) == run["gpu_peak"]
        assert {r["pipeline_total"] for r in window} == {run["pipeline_start"]} == {run["pipeline_end"]}
    views = read(DATA / "views.json")
    for area in ("hospital", "chapel"):
        assert len({v["tick"] for v in views[area]}) == 24
        for v in views[area]:
            assert .985 < v["ssim"] <= 1 and v["transform"]
            for version in packages:
                name = f"{area}-{version}-{v['tick']}.jpg"
                assert sha(ROOT / "images" / name) == v[version]["jpg"]
                assert len(v[version]["png"]) == 64
    checks = read(DATA / "checks.json")
    assert len({e["code"] for e in checks["cases"]}) == 4
    for case in checks["cases"]:
        assert case["score"] == [2, 2] and case["archive_keys"] > 0 and case["exe"] == new["template"]
    assert len(checks["pictures"]) == len(checks["shutter"]) == 3
    for section in ("pictures", "shutter"):
        for record in checks[section]:
            assert record["exe"] == new["template"]
            if section == "pictures":
                assert sha(ROOT / "images" / record["image"]) == record["sha256"]
    html = (ROOT / "index.html").read_text(encoding="utf-8")
    page = Page()
    page.feed(html)
    for link in page.refs:
        if link.startswith("#"):
            assert link[1:] in page.ids, link
        elif not link.startswith("https://"):
            assert (ROOT / link.split("#")[0]).is_file(), link
    body = json.loads(html.split('<script id="payload" type="application/json">')[1].split('</script>')[0])
    assert body == dict(summary=stored["summary"], blocks=stored["corridor"], runs=stored["runs"], views=views)
    assert new["url"] in html
    print("PASS 24 walks, 4 entrance checks, 30 maxima, 36 opening windows, 48 pairs, 3 captures, 4 case and 3 shutter records")


if __name__ == "__main__":
    verify()
