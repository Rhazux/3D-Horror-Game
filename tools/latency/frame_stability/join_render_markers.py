from pathlib import Path
import argparse
import csv
import gzip
import hashlib
import json
import math
import re
import statistics

exe = "Odlozene-spisy.exe"
pck = "Odlozene-spisy.pck"

def read(path):
    return Path(path).read_text(encoding="utf-8-sig")

def write(path, content):
    path.write_text(content, encoding="utf-8")

def sha(path):
    with open(path, "rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()

def trace_report(folder):
 import bisect,io
 from collections import Counter
 content=read(folder/'run.log');main={};passes={};culls={}
 for l in content.splitlines():
  m=re.fullmatch(r'SF_MAIN (\d+) (\d+) (\d+) (\d+) (\d+) (\d+) (\d+) (\d+)',l)
  if m:main[int(m[1])]=list(map(int,m.groups()[1:]));continue
  p=re.fullmatch(r'SF_PASS (\d+) (\d+) '+r'([\d.]+) '*7+r'([\d.]+)',l)
  if p:passes[int(p[1])]=[int(p[2]),*map(float,p.groups()[2:])];continue
  u=re.fullmatch(r'SF_CULL (\d+) (\d+)',l)
  if u:culls[int(u[1])]=int(u[2])
 ts=sorted(culls);trace=[];fr=list(csv.DictReader(read(folder/'samples.csv').splitlines()));previous=fr[0]
 for r in fr:
  g=int(r['draw_frame']);now=int(r['wall_usec']);wall=float(r['wall_ms']);prev=now-round(wall*1000)
  dp=int(r['pipeline_total'])-int(previous['pipeline_total']);dr=int(r['assets'])-int(previous['assets']);previous=r
  if not (g in main and g+1 in main and g in passes):continue
  a,b,p=main[g],main[g+1],passes[g]
  if not(prev<=p[0]<=now and a[0]<=prev and b[0]<=now<=b[0]+b[-1]+60):continue
  cul=sum(culls[t] for t in ts[bisect.bisect_left(ts,prev):bisect.bisect_right(ts,now)])
  row={'frame':g,'tick':r['tick'],'wall_ms':wall,'action':r['action'],'weather':r['storm'],'journal':r['journal']=='1','navigation_us':r['navigation_us'],'pipeline_delta':dp,'resource_delta':dr,'previous_iteration_us':a[0],'current_iteration_us':b[0],'gpu_capture_cpu_us':p[0],'gpu_capture_after_previous_callback_ms':round((p[0]-prev)/1000,3),'current_physics_all_ticks_ms':b[1]/1000,'previous_scene_main_ms':a[2]/1000,'current_scene_main_ms':b[2]/1000,'previous_render_sync_ms':a[3]/1000,'previous_render_draw_or_present_ms':a[4]/1000,'cull_cpu_interval_ms':cul/1000,'previous_audio_update_ms':a[5]/1000,**dict(zip(['captured_gpu_total_ms','gpu_record_submit_cpu_ms','opaque_ms','omni_shadow_ms','directional_spot_and_gi_parallel_ms','other_gi_ms','post_ms','canvas_ms'],p[1:]))}
  tags=[]
  for key,val in [('test navigation',int(r['navigation_us'])>=1000),('previous render submission or presentation',a[4]/1000>=.65*wall),('physics/main callbacks',b[1]/1000>=.30*wall),('scene processing nearby',max(a[2],b[2])/1000>=.3*wall),('GPU work nearby',p[1]>=.85*wall),('pipeline counter advanced',dp>0),('resource count changed',dr!=0),('journal',r['journal']=='1')]:
   if val:tags.append(key)
  row['observations']=','.join(tags) if tags else 'not attributed';trace.append(row)
 assert len(trace)>.70*len(fr),(len(trace),len(fr))
 statcols=['wall_ms','current_physics_all_ticks_ms','cull_cpu_interval_ms','previous_audio_update_ms','previous_scene_main_ms','current_scene_main_ms','previous_render_sync_ms','previous_render_draw_or_present_ms','captured_gpu_total_ms','opaque_ms','omni_shadow_ms','directional_spot_and_gi_parallel_ms','other_gi_ms','post_ms','canvas_ms']
 def desc(part):
  res={}
  for k in statcols:
   a=sorted(r[k] for r in part);res[k]={'median':round(statistics.median(a),3),'p99':a[math.ceil(.99*len(a))-1],'max':a[-1]}
  return res
 worst=sorted(trace,key=lambda row:-row['wall_ms']);data={'all_frames':len(fr),'exact_interval_matches':len(trace),'stats_all':desc(trace),'stats_worst_1pct':desc(worst[:math.ceil(len(worst)*.01)]),'slowest':worst[:30],'runtime':sha(folder/exe),'pck':sha(folder/pck),'slow_labels':dict(Counter(s for x in worst[:30] for s in x['observations'].split(',')))}
 buf=io.StringIO();ww=csv.DictWriter(buf,fieldnames=trace[0].keys());ww.writeheader();ww.writerows(trace)
 (gal/'data'/(folder.name+'.csv.gz')).write_bytes(gzip.compress(buf.getvalue().encode(),mtime=0));write(gal/'data'/(folder.name+'.json'),json.dumps(data,indent=2));return data

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Join instrumented Godot timestamps to rendered Windows frames.")
    parser.add_argument("run_folder", type=Path)
    parser.add_argument("output_folder", type=Path)
    args = parser.parse_args()
    gal = args.output_folder
    (gal / "data").mkdir(parents=True, exist_ok=True)
    stats = trace_report(args.run_folder)
    print(f"{stats['exact_interval_matches']} matched intervals of {stats['all_frames']} frames")
