"""Short windows in the recorded routes. The main FPS calculation retains every event."""
from pathlib import Path
import csv
import gzip
import json
from statistics import median

TRACKS = {'hospital': [1371, 1588, 3042], 'cinema': [1166], 'post': [939], 'chapel': [820]}
VERSIONS = ('R4', 'R5')


def window(rows, tick):
    section = [r for r in rows if tick - 1 <= int(r['tick']) <= tick + 5]
    assert section and any(r['action'] == 'input_interact' for r in section)
    slow = max(section, key=lambda x: float(x['wall_ms']))
    # Only the book has a visibility counter. The separate AP-2 is checked
    # directly in the visual replay. Do not equate its first draw with the book.
    shown = [r for r in section if r['journal'] == '1']
    assert bool(shown) == (tick != 3042)
    return dict(peak=float(slow['wall_ms']), at=int(slow['tick']),
                gpu=float(slow['root_gpu_ms']), over=sum(float(r['wall_ms']) > 1000/120 for r in section),
                frames=len(section), reveal_ms=(int(shown[0]['wall_usec'])-int(section[0]['wall_usec']))/1000 if shown else None)


def calculate(data):
    raw = {}
    meta = json.loads((data / 'runs.json').read_text(encoding="utf-8-sig"))
    assert len(meta) == 24
    for run in meta:
        with gzip.open(data / (run['name'] + '.csv.gz'), 'rt', encoding='utf-8') as stream:
            rows = list(csv.DictReader(stream))[1:]
        for tick in TRACKS[run['area']]:
            group = raw.setdefault(str(tick), dict(area=run['area'], tick=tick, R4=[], R5=[]))
            group[run['version']].append(dict(name=run['name'], **window(rows, tick)))
    for group in raw.values():
        for ver in VERSIONS:
            series = group[ver]
            assert len(series) == 3
            group[ver + '_median'] = median(s['peak'] for s in series)
            if series[0]['reveal_ms'] is not None:
                group[ver + '_visible'] = median(s['reveal_ms'] for s in series)
    return raw


SPOTS = [2522, 2543, 2555, 2569, 2600]


def turning(data):
    result = []
    meta = json.loads((data / 'runs.json').read_text(encoding="utf-8-sig"))
    for run in meta:
        if run["area"] != "hospital":
            continue
        with gzip.open(data / (run['name'] + '.csv.gz'), 'rt', encoding='utf-8') as stream:
            rows = list(csv.DictReader(stream))[1:]
        t0 = int(rows[0]["wall_usec"])
        with (data / (run["name"] + "-gpu.csv")).open(encoding="utf-8") as file:
            readings = list(csv.DictReader(file))
        turn = [r for r in rows if 2490 <= int(r["tick"]) <= 2601]
        a, b = [(int(r["wall_usec"]) - t0) / 1e6 for r in (turn[0], turn[-1])]
        clocks = [float(t["core_mhz"]) for t in readings if a <= float(t["seconds"]) <= b]
        for tick in SPOTS:
            group = [r for r in turn if abs(int(r["tick"]) - tick) <= 2]
            peak = max(group, key=lambda x: float(x["wall_ms"]))
            result.append(dict(run=run["name"], version=run["version"], centre=tick, clock=round(sum(clocks) / len(clocks), 1),
                               tick=int(peak["tick"]), peak=float(peak["wall_ms"]),
                               gpu_max=max(float(r["root_gpu_ms"]) for r in group),
                               max_draws=max(int(r["draws"]) for r in group)))
    return result


def budget(data):
    """Pool only like turns. Continuous intervals are in physics ticks, not render frames."""
    runs = json.loads((data / "runs.json").read_text(encoding="utf-8-sig"))
    result = {}
    for version in VERSIONS:
        frames = []
        pipelines = {}
        for run in runs:
            if run["area"] != "hospital" or run["version"] != version:
                continue
            with gzip.open(data / (run["name"] + ".csv.gz"), "rt", encoding="utf-8") as file:
                rows = list(csv.DictReader(file))[1:]
            turn = [f for f in rows if 2490 <= int(f["tick"]) <= 2601 and f["room"] == "Corridor A"]
            pipelines[run["name"]] = sorted({int(f["pipeline_total"]) for f in turn})
            frames.extend(turn)
        spans = []
        for start, end in [(2490, 2519), (2520, 2534), (2535, 2564), (2565, 2579), (2580, 2601)]:
            group = [f for f in frames if start <= int(f["tick"]) <= end]
            misses = sum(float(f["wall_ms"]) > 1000 / 120 for f in group)
            def average(k):
                return sum(float(f[k]) for f in group) / len(group)
            spans.append(dict(start=start, end=end, frames=len(group), misses=misses,
                              draws=average("draws"), objects=average("objects"),
                              triangles=average("triangles"), time=average("wall_ms"),
                              gpu=average("root_gpu_ms"), render_cpu=average("root_render_cpu_ms")))
        result[version] = dict(pipelines=pipelines, spans=spans, total=len(frames))
    return result


if __name__ == '__main__':
    import sys
    print(json.dumps(calculate(Path(sys.argv[1])), indent=2))
