"""Report time tails from the unmodified raw frame CSVs, without Godot or third-party modules."""
import collections
import csv
import gzip
import json
import statistics
import sys
from pathlib import Path


def summarize(rows):
    x = sorted(float(r['wall_ms']) for r in rows)
    return dict(n=len(x), median=statistics.median(x), p99=x[-(len(x)//100+1)], worst=x[-1],
                over16=sum(t>16.67 for t in x), over33=sum(t>33.33 for t in x),
                over100=sum(t>100 for t in x))


def extract(data):
    runs = {}
    for file in sorted((data/'frames').glob('*-samples.csv.gz')):
        with gzip.open(file, 'rt', encoding='utf-8-sig') as source:
            raw = list(csv.DictReader(source))
        rows = raw[1:]  # first incomplete sample
        groups = collections.defaultdict(list)
        outliers = []
        first = {}
        for i, row in enumerate(rows):
            old = raw[i]
            name = row.get('action') or 'ordinary'
            groups[name].append(row)
            for k in ('room','tool','journal'):
                if k in row and old.get(k) != row[k]:
                    groups['transition_'+k].append(row)
            phase = row.get('storm')
            if phase:
                groups[phase].append(row)
            if int(row.get('pipeline_total') or 0) > int(old.get('pipeline_total') or 0):
                groups['pipeline_increment'].append(row)
            if float(row['wall_ms']) > 16.67:
                outliers.append(dict(row=row, previous=old, next=rows[i+1] if i+1<len(rows) else None))
            if name in first or name in ('walk','ordinary'):
                continue
            end=i+1
            while end<len(rows) and rows[end]['action']==name:
                end+=1
            first[name] = dict(tick=row.get('tick'), first_tagged=float(row['wall_ms']),
                               interval=summarize(rows[i:end]))
        runs[file.name.split('-samples')[0]] = dict(total=summarize(rows), first=first,
             groups={k:summarize(g) for k,g in groups.items()}, outliers=outliers)
    assert len(runs)==30
    return runs


if __name__ == '__main__':
    data=Path(sys.argv[1])
    runs=extract(data)
    (data/'tails.json').write_text(json.dumps(runs, indent=2, ensure_ascii=False)+'\n', encoding='utf8')
    for key in ('before','after'):
        print(key, {k:sum(r['total'][k] for name,r in runs.items() if name.startswith(key))
                    for k in ['n','over16','over33','over100']})
