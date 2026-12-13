"""Create comparable Windows route metrics from the raw captures, Python 3.10+.

Call with the directory holding before0-0 through after2-4 and the output folder.
No folders are deleted. Only the aggregate JSON and the gzipped CSVs are updated.
"""
from pathlib import Path
import math
import csv
import json
import re
import sys
import gzip

def read(f):
 return Path(f).read_text(encoding="utf-8-sig")

from statistics import median,mean
import datetime
def summarise(rr):
 x=sorted(float(r['wall_ms']) for r in rr)
 res={'frames':len(rr),'fps':1000/mean(x),'low1':1000/mean(x[-math.ceil(len(x)*.01):]),'low01':1000/mean(x[-math.ceil(len(x)*.001):]),'p95':x[math.ceil(len(x)*.95)-1],'p99':x[math.ceil(len(x)*.99)-1],'max':x[-1],'under833':sum(t<=8.33 for t in x)*100/len(x),'under694':sum(t<=6.94 for t in x)*100/len(x),'over16':sum(y>16.67 for y in x),'over33':sum(y>33.33 for y in x)}
 for k in ['root_render_cpu_ms','root_gpu_ms','hand_gpu_ms','process_ms','physics_ms','draws','objects','triangles']:
  res[k]=median(float(r[k]) for r in rr)
 for k in ['vram_bytes','tex_bytes']:res[k[:-6]+'_MiB']=max(float(r[k]) for r in rr)/1048576
 return {k:round(v,3) for k,v in res.items()}
def load_series(p):
 s=read(p/'run.log')
 raw=list(csv.DictReader(read(p/'samples.csv').splitlines()))
 # The first measured delta starts mid-frame, before the first full frame boundary.
 rows=raw[1:]
 assert all(float(r["wall_ms"])>0 for r in rows)
 a,b=[float(re.search(k+'_UNIX ([.0-9]+)',s)[1]) for k in ['BEGIN','END']]
 sensors=[]
 for row in csv.DictReader(read(p/'nvidia.csv').splitlines()):
  try:
   if a<=datetime.datetime.strptime(row['timestamp'],'%Y/%m/%d %H:%M:%S.%f').timestamp()<=b:sensors.append(row)
  except ValueError:pass
 stats=summarise(rows)
 stats.update(partial_first_ms=float(raw[0]['wall_ms']),inclusive=summarise(raw),seconds=round(b-a,3))
 power=p.parent/(p.name+'-power.json')
 if power.exists():stats['power_state']=json.loads(read(power))
 stats.update(load_ms=int(re.search('READY ([0-9]+)',s)[1]),RAM_MiB=round(max(int(r['rss_bytes']) for r in csv.DictReader(read(p/'rss.csv').splitlines()))/1048576,1),meters=float(rows[-1].get('metres',0)),pipelines=int(rows[-1].get('pipeline_total',0))-int(rows[0].get('pipeline_total',0)))
 if not sensors:print('no sensor',p);return rows,stats
 stats['samples']=len(sensors)
 stats['peak_c']=max(float(r['temperature.gpu']) for r in sensors)
 stats['throttled']=sum(r['clocks_event_reasons.hw_thermal_slowdown'].strip()=='Active' for r in sensors)
 for k in ['temperature.gpu','clocks.current.graphics','power.draw','utilization.gpu','memory.used']:stats[k]=round(mean(float(r[k]) for r in sensors),2)
 return rows,stats
maps=['Nemocnice','Kino','Třídírna','Kaple','Služebna']
def run_stats18(where):
 results={}
 for folder in sorted([q for q in v.glob(where+'?-?') if (q/'samples.csv').exists()]):
  rr,s=load_series(folder)
  s['worst']=[{key:r[key] for key in ('tick','room','action','storm','wall_ms','root_gpu_ms','root_render_cpu_ms','triangles','draws') if key in r} for r in sorted(rr,key=lambda r:float(r['wall_ms']),reverse=True)[:5]]
  if "room" in rr[0]:
   s['rooms']={a:summarise([r for r in rr if r["room"]==a]) for a in set(r["room"] for r in rr) if sum(1 for r in rr if r["room"]==a)>=45}
   s['actions']={a:summarise([r for r in rr if r["action"]==a]) for a in set(r["action"] for r in rr)}
   s['interact']=summarise([r for r in rr if r["action"].startswith("input_") or r["action"]=="door"])
  if "storm" in rr[0]:
   s['storm']={key:summarise([r for r in rr if r["storm"]==key])for key in ("storm","post_storm") if any(r["storm"]==key for r in rr)}
  results[folder.name]=s
 return results
def med18(res,tag,m,sub=None):
 g=[s if not sub else s[sub[0]][sub[1]] for key,s in res.items() if key.startswith(tag) and key.endswith('-'+str(m))]
 if not g:return {}
 t={k:round(median([s[k] for s in g]),2) for k,y in g[0].items() if type(y) in (float,int) and all(k in s for s in g)}
 t['max']=max(s['max'] for s in g);t['runs']=len(g)
 return t

def export_routes(folder,out):
 global v
 v=Path(folder)
 out=Path(out)
 out.mkdir(parents=True,exist_ok=True)
 raw_path=out/"frames"
 raw_path.mkdir(exist_ok=True)
 result={}
 for tag in ["before","after"]:
  runs=run_stats18(tag)
  assert len(runs)==15,(tag,len(runs))
  for stem in runs:
   p=v/stem
   assert (p/"done").exists(),p
   for f in ["samples.csv","nvidia.csv","rss.csv"]:
    (raw_path/(stem+"-"+f+".gz")).write_bytes(gzip.compress((p/f).read_bytes(),mtime=0))
  taps=[]
  for i in range(3):
   log=read(v/(tag+"Tap"+str(i))/"run.log")
   assert "CLICK PASS" in log and "ERROR" not in log
   taps.append([dict(event=name,press=float(x),release=float(y)) for name,x,y in re.findall(r"^RESP (.+) press_ms ([0-9.]+) release_ms ([0-9.]+)",log,re.M)])
  result[tag]=dict(runs=runs,overview={name:med18(runs,tag,i) for i,name in enumerate(maps)},clicks=taps)
 (out/"metrics.json").write_text(json.dumps(result,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
 return result

if __name__=="__main__":
 if len(sys.argv)!=3:raise SystemExit("report.py CAPTURES OUTPUT")
 export_routes(*sys.argv[1:])
