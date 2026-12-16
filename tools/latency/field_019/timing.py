"""Cross-check Field 02 vs High R5 on the same recorded inputs. No Godot or GPU required."""
import csv
import gzip
import hashlib
import json
import statistics
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "field_01809"))
import report as frames
from openings import TRACKS, window


def check(ok, label):
    if not ok:
        raise ValueError(label)


def calculate(data):
    runs = json.loads((data / 'runs.json').read_text(encoding='utf-8'))
    manifest = json.loads((HERE.parents[2] / 'CURRENT.json').read_text(encoding='utf-8'))
    series = {}
    detail = {}
    keys = set()
    for trial in runs:
        key = trial['name']
        area, build = trial['area'], trial['version']
        group = (area, build, trial['rep'])
        check(group not in keys and trial['matched'], group)
        keys.add(group)
        identity = manifest['windows' if build == 'R5' else 'private_candidate']
        check(trial['pack_sha256'] == identity['files']['Odlozene-spisy.pck'], key)
        check(trial['ac'] and trial['settings'] == runs[0]['settings'], key)
        raw = gzip.decompress((data / (key + '.csv.gz')).read_bytes())
        check(hashlib.sha256(raw).hexdigest() == trial['csv_sha256'], key)
        samples = list(csv.DictReader(raw.decode().splitlines()))
        check(len(samples) == trial['frames'] and trial['ticks'] == (3121 if area == 'hospital' else 1381), key)
        row = samples[1:]
        check(all(float(x['wall_ms']) > 0 for x in row), key)
        parts = {area: row}
        if area == 'hospital':
            corridor = [r for r in row if r['room'] == 'Corridor A']
            parts.update(corridor=corridor, turn=[r for r in corridor if 2490 <= int(r['tick']) <= 2601],
                         nurse=[r for r in row if r['room'] == 'Nurses’ station'])
        detail[key] = {}
        for label, selection in parts.items():
            stats = frames.stats(selection)
            slow = max(selection, key=lambda x: float(x['wall_ms']))
            stats.update(slow_tick=int(slow['tick']), draws=statistics.mean(int(r['draws']) for r in selection),
                         physics=statistics.mean(float(r['physics_ms']) for r in selection),
                         render=statistics.mean(float(r['root_render_cpu_ms']) for r in selection))
            series.setdefault(label, {}).setdefault(build, []).append(stats)
            detail[key][label] = stats
        detail[key]['interaction'] = {str(tick): window(row, tick) for tick in TRACKS[area]}
    for area in TRACKS:
        items = [r for r in runs if r['area'] == area]
        check(len({(r['driver_sha256'],r['route_sha256'],r['code'],r['inputs'],r['evidence']) for r in items}) == 1, area)
        check(max(r['metres'] for r in items) - min(r['metres'] for r in items) < .4, area)
        check(all((area,ver,i) in keys for ver in ['R5','Field02'] for i in [1,2,3]), area)
    check(len(runs) == 24, len(runs))
    return {'summary':frames.summarize(series),'runs':detail}


if __name__ == '__main__':
    data = HERE.parents[2] / 'docs/atlas-0.19/perf'
    metrics = calculate(data)
    if '--check' in sys.argv:
        check(metrics == json.loads((data / 'metrics.json').read_text(encoding='utf-8')), 'metrics')
        print('PASS 24 runs / 4 maps / 3 pairs')
    else:
        print(json.dumps(metrics, ensure_ascii=False, indent=2))
