"""Reproduce the Windows High R4 analysis with Python 3.12. Inputs are raw CSV.gz files."""
from pathlib import Path
import csv
import gzip
import json
import math
from statistics import mean, median
import sys


def load(path):
    with gzip.open(path, 'rt', encoding='utf-8', newline='') as stream:
        return list(csv.DictReader(stream))


def stats(frames):
    times = sorted([float(x['wall_ms']) for x in frames], reverse=True)
    gpu = sorted([float(x['root_gpu_ms']) for x in frames], reverse=True)
    n = len(times)
    assert n and times[-1] > 0
    return dict(frames=n, avg=1000/mean(times),
                low=1000/mean(times[:math.ceil(n/100)]),
                low01=1000/mean(times[:math.ceil(n/1000)]),
                p99=times[-math.ceil(.99*n)], worst=times[0],
                gpu=mean(gpu), gpu_tail=mean(gpu[:math.ceil(n/100)]),
                under120=sum(x <= 1000/120 for x in times)*100/n,
                under144=sum(x <= 1000/144 for x in times)*100/n)


def collect(directory):
    meta = json.loads((directory / 'runs.json').read_text(encoding='utf-8'))
    result = {}
    blocks = {}
    for trial in meta:
        frames = load(directory / (trial['name'] + '.csv.gz'))
        # First delta crosses from the setup pass into the route.
        assert len(frames) == trial['frames']
        frames = frames[1:]
        version = trial['version']
        area = trial['area']
        groups = {area: frames}
        if area == 'hospital':
            corridor = [r for r in frames if r['room'] == 'Corridor A']
            groups.update(corridor=corridor,
                          nurse=[r for r in frames if r['room'] == 'Nurses’ station'],
                          turn=[r for r in corridor if 2490 <= int(r['tick']) <= 2601],
                          door=[r for r in corridor if r['action'] == 'door'])
            for start in range(2407, 2805, 15):
                f = [r for r in corridor if start <= int(r['tick']) < start+15]
                if f:
                    blocks.setdefault(start, {}).setdefault(version, []).append(stats(f))
        for key, rows in groups.items():
            result.setdefault(key, {}).setdefault(version, []).append(stats(rows))
    return result, blocks


def summarize(series):
    return {name: {version: {k: round(median(x[k] for x in runs), 3) for k in runs[0]}
                   for version, runs in group.items()}
            for name, group in series.items()}


if __name__ == '__main__':
    data = Path(sys.argv[1])
    runs, windows = collect(data)
    assert all(len(group[v]) == 3 for group in runs.values() for v in ('R3', 'R4'))
    print(json.dumps({'summary': summarize(runs), 'corridor': summarize(windows),
                      'runs': runs}, ensure_ascii=False, indent=2))
