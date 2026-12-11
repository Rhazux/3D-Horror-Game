# Blender --background --python this.py -- <capture folder> ...
from pathlib import Path
import sys,json,struct
from mathutils.bvhtree import BVHTree
for folder in map(Path,sys.argv[sys.argv.index('--')+1:]):
 if not (folder/'pairs.json').exists():continue
 cfg=json.loads((folder/'pairs.json').read_text('utf8'));trees={}
 with (folder/'visible.bin').open('rb') as f:
  while hdr:=f.read(8):
   i,n=struct.unpack('<II',hdr);pts=list(struct.iter_unpack('<fff',f.read(n*12)))
   trees[i]=BVHTree.FromPolygons(pts,[(j,j+1,j+2) for j in range(0,n,3)],all_triangles=True)
 result=[]
 for i,j in cfg['pairs']:
  hits=trees[i].overlap(trees[j])
  if hits:result.append([cfg['rows'][i],cfg['rows'][j],len(hits)])
 (folder/'intersections.json').write_text(json.dumps({'case':cfg['case'],'props':len(cfg['rows']),'candidates':len(cfg['pairs']),'intersections':result},indent=1),'utf8')
 print(cfg['case'],len(cfg['rows']),len(result))
