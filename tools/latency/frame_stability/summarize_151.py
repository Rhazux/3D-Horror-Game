"""Summarise measured replay frames without dropping outliers. Python 3.11+."""
from pathlib import Path
import csv
import gzip
import json
import math
import re
import statistics
import sys


def describe(rows):
    if not rows:
        return None
    ms = sorted(float(r['wall_ms']) for r in rows)

    def peak(f):
        return round(1000/statistics.mean(ms[-math.ceil(len(rows)*f):]), 2)

    return dict(n=len(ms), seconds=round(sum(ms)/1000, 3), fps=peak(1),
                low1=peak(.01), low01=peak(.001), median=statistics.median(ms),
                p95=ms[math.ceil(.95*len(ms))-1], p99=ms[math.ceil(.99*len(ms))-1],
                worst=ms[-1], above_120_budget=sum(m > 1000/120 for m in ms),
                above_144_budget=sum(m > 1000/144 for m in ms),
                over_16_67=sum(m > 1000/60 for m in ms), over_33=sum(m > 1000/30 for m in ms))


def summarize(folder):
    with gzip.open(folder/'samples.csv.gz', 'rt', encoding='utf-8') as f:
        rows = list(csv.DictReader(f))
    assert [int(r['frame']) for r in rows] == list(range(len(rows)))
    log = (folder/'run.txt').read_text(encoding='utf-8')
    assert 'CAMERA_END 0 0' in log and 'END 7801 ' in log
    result = describe(rows)
    result['counts'] = json.loads(re.search(r'LAYOUT_END (.*)', log)[1])
    result['metres'] = float(rows[-1]['metres'])
    result['record_count_including_brief'] = int(re.search(r'collected (\d+)',log)[1])
    result['error_lines'] = log.count('ERROR:')
    result['worst_frames'] = sorted(rows,key=lambda r:float(r['wall_ms']),reverse=True)[:10]
    result['actions'] = {a:describe([r for r in rows if r['action']==a])
                         for a in sorted(set(r['action'] for r in rows))}
    result['storm'] = {s:describe([r for r in rows if r['storm']==s])
                       for s in ('storm','post_storm')}
    result['field'] = describe([r for r in rows if r['journal']=='0'])
    result['journal'] = describe([r for r in rows if r['journal']=='1'])
    track_path=folder.parent.parent.parent/'inputs'/(folder.name+'.json.gz')
    with gzip.open(track_path, 'rt', encoding='utf-8') as fp:
        track=json.load(fp)
    switches = [(i+1, action[5:]) for i, step in enumerate(track) for action, pressed in step[4]
                if pressed and action.startswith('tool_')][:6]
    assert len(set(k for tick, k in switches))==6
    result['first_switches']={k:describe([v for v in rows if t<=int(v['tick'])<t+30])
                              for t,k in switches}
    for key in ('hand_gpu_ms','terminal_gpu_ms','root_gpu_ms','root_render_cpu_ms'):
        vals = [float(r[key]) for r in rows if float(r[key])>0]
        if vals:
            result[key] = dict(n=len(vals),median=round(statistics.median(vals),3),max=max(vals))
    with (folder/'nvidia.csv').open(encoding='utf-8') as f:
        samples = list(csv.DictReader(f,skipinitialspace=True))
    for k in ('temperature.gpu','clocks.current.graphics','power.draw','power.limit','enforced.power.limit','utilization.gpu','memory.used'):
        values=[float(v[k]) for v in samples if re.fullmatch(r'[0-9.]+',v[k])]
        if values:
            result[k]=[min(values),round(statistics.mean(values),2),max(values)]
    for k in ('clocks_event_reasons.sw_power_cap','clocks_event_reasons.hw_thermal_slowdown'):
        result[k]=[sum(s[k]=='Active' for s in samples),len(samples)]
    return result


if __name__ == '__main__':
    root=Path(sys.argv[1])
    report={f.name:summarize(f) for f in sorted(root.glob('N*')) if f.is_dir()}
    (root/'summary.json').write_text(json.dumps(report,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
