"""Summarize uncapped Windows input replays. No frame trimming or interpolation."""
import csv,math,re,statistics,json,gzip,sys
from pathlib import Path
from collections import Counter
qa,out=map(Path,sys.argv[1:3]);out.mkdir(parents=True,exist_ok=True)
def stats(rows):
 v=sorted(float(r["frame_ms"]) for r in rows)
 if not v:return {}
 n=len(v);k=max(1,math.ceil(.01*n))
 result={"frames":n,"fps":round(1000/statistics.mean(v),2),"low1_fps":round(1000/statistics.mean(v[-k:]),2),"p99_ms":v[math.ceil(.99*n)-1],"worst_ms":v[-1]}
 for key,alias in [("gpu_ms","gpu_ms"),("draws","draw_calls"),("triangles","triangles"),("vram","video_memory_bytes")]:
  if key in rows[0]:result[alias]=round(statistics.mean(float(r[key]) for r in rows),2)
 return result
def load_csv(p):return list(csv.DictReader(p.read_text(encoding="utf-8-sig").splitlines()))
def copyzip(src,dst):dst.write_bytes(gzip.compress(src.read_bytes(),compresslevel=9,mtime=0))
result=[]
for i in range(4):
 for tag in ["old","new"]:
  d=qa/("world44accept"+tag+str(i));s=(d/"run.log").read_text(encoding="utf-8-sig")
  assert "FINISH " in s and "ERROR:" not in s,(tag,i,s[-220:])
  src=d/"samples.csv";data=load_csv(src);m=re.search(r"FINISH (\S+) (\d+) ([\d.]+) m, panels (\d+)",s);assert m
  name=tag+"-"+str(i)
  copyzip(src,out/(name+"-frames.csv.gz"));copyzip(d/"input.json",out/("route-"+str(i)+".json.gz"))
  (out/(name+"-events.txt")).write_text("\n".join(l.rstrip() for l in s.splitlines() if l.startswith(("READY ","ENTER ","INPUT ","DESK ","START ","RATE ","FINISH ","STREAM END "))),encoding="utf8")
  # A 250 ms window after each room change, including the first frame with the new room.
  ents=[int(a) for a,b in re.findall(r"^ENTER (\d+) ([^\r\n]*)",s,re.M) if b.strip() and int(a)>0]
  opens=[int(a) for a in re.findall(r"^DESK (\d+) true",s,re.M)]
  r={"build":tag,"map":i,"case":m[1],"ticks":int(m[2]),"metres":float(m[3]),"journal_openings":int(m[4]),"full_route":stats(data),"turn":stats([x for x in data if x["phase"]=="rapid_turn"]),"room_entry":stats([x for x in data if any(t<=int(x["tick"])<=t+36 for t in ents)]),"journal_open":stats([x for x in data if any(t<=int(x["tick"])<=t+36 for t in opens)]),"phases":dict(Counter(x["phase"] for x in data))}
  d2=qa/("contact44-"+tag+str(i));msg=(d2/"run.log").read_text(encoding="utf-8-sig")
  assert " count 1 phase 3" in msg and "ERROR:" not in msg,(tag,i,msg[-500:])
  c=load_csv(d2/"pickup.csv");copyzip(d2/"pickup.csv",out/(name+"-pickup.csv.gz"))
  r["pickup_log"]=next(l for l in msg.splitlines() if l.startswith("PICKUP "))
  r["pickup_phases"]={t:stats([x for x in c if x["phase"]==t]) for t in ["draw","collect","journal","return"]}
  result.append(r)
(out/"performance.json").write_text(json.dumps(result,indent=2),encoding="utf8")
