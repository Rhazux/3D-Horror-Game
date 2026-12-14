"""Bake short-range self-shading with Blender's BVH, leaving indices and UV intact.
blender -b --factory-startup --python-exit-code 1 --python contact18.py -- SOURCE_ASSETS OUTPUT_ASSETS
Input is the Ledger 01 export source (b7a0950). Output may be a fresh directory.
Only static single-mesh props. No lights or scene-specific shadows are painted in.
"""
from pathlib import Path
import math,json,sys,struct
from mathutils import Vector
from mathutils.bvhtree import BVHTree
source,dest=map(Path,sys.argv[sys.argv.index('--')+1:][:2])
assert source.resolve()!=dest.resolve()
def u32(x):return struct.pack('<I',x)
def pad(x,ch=b'\0'):return x+ch*((-len(x))%4)
def model(p):
 data=p.read_bytes()
 size=struct.unpack_from('<I',data,12)[0]
 j=json.loads(data[20:20+size])
 if len(j['meshes'])!=1 or j.get('skins'):return
 assert len(j['buffers'])==1 and data[24+size:28+size]==b'BIN\0'
 raw=data[28+size:]
 if any('COLOR_0'in prim['attributes'] for prim in j['meshes'][0]['primitives']):raise ValueError('input already baked')
 def array(i):
  a=j['accessors'][i];b=j['bufferViews'][a['bufferView']]
  fmt='<'+{'VEC3':'3','SCALAR':'1'}[a['type']]+{5126:'f',5125:'I',5123:'H',5121:'B'}[a['componentType']]
  s=b.get('byteStride',struct.calcsize(fmt))
  start=a.get('byteOffset',0)+b.get('byteOffset',0)
  return [struct.unpack_from(fmt,raw,start+n*s) for n in range(a['count'])]
 positions=[];faces=[];prim_data=[]
 for prim in j['meshes'][0]['primitives']:
  attr=prim['attributes']
  ids=[x[0]+len(positions)for x in array(prim['indices'])]
  assert len(ids)%3==0 and prim.get('mode',4)==4
  faces.extend(zip(ids[::3],ids[1::3],ids[2::3]))
  pos=list(map(Vector,array(attr['POSITION'])))
  normals=list(map(Vector,array(attr['NORMAL'])))
  positions.extend(pos)
  prim_data.append((attr,pos,normals,j['materials'][prim['material']]['name']))
 bvh=BVHTree.FromPolygons(positions,faces,all_triangles=True)
 extent=max(max(v[i] for v in positions)-min(v[i]for v in positions)for i in range(3))
 radius=min(.145,max(.017,.117*extent))
 # Low-discrepancy cosine-weighted directions in a local tangent frame.
 dirs=[]
 count=20
 for n in range(count):
  r=math.sqrt((n+.5)/count)
  dirs.append((r*math.cos(2.39996323*n),r*math.sin(2.39996323*n),math.sqrt(1.-r*r)))
 axisz=Vector((0,0,1));axisx=Vector((1,0,0))
 raw=pad(raw)
 shaded=total=0
 for attr,pos,normals,m in prim_data:
  colors=bytearray()
  soft=m.lower() in ('paper','manila stock','number plate','screen','warning web','lamp_glass','glass')
  strength=.12 if soft else .32 if m in ('Cord','Frayed flax','Bakelite','Satin steel','rubber','dark_metal','chrome') else .245
  for x,n in zip(pos,normals):
   t=n.cross(axisz if abs(n.z)<.88 else axisx).normalized()
   b=n.cross(t)
   probe=x+n*min(.0006,radius*.008)
   occlusion=0.
   for dx,dy,dz in dirs:
    distance=bvh.ray_cast(probe,t*dx+b*dy+n*dz,radius)[3]
    if distance!=None:occlusion+=(1.-distance/radius)**2
   value=round(255*(1.-strength*occlusion/count))
   colors.extend((value,value,value,255))
   total+=1;shaded+=value<254
  attr['COLOR_0']=len(j['accessors'])
  j['accessors'].append(dict(bufferView=len(j['bufferViews']),componentType=5121,normalized=True,type='VEC4',count=len(pos)))
  j['bufferViews'].append(dict(buffer=0,byteOffset=len(raw),byteLength=len(colors),target=34962))
  raw+=colors
 j['buffers'][0]['byteLength']=len(raw)
 header=pad(json.dumps(j,separators=(',',':'),ensure_ascii=False).encode(),b' ')
 out=dest/p.relative_to(source);out.parent.mkdir(parents=True,exist_ok=True)
 out.write_bytes(data[:8]+u32(28+len(header)+len(raw))+u32(len(header))+b'JSON'+header+u32(len(raw))+b'BIN\0'+raw)
 print('BAKED',p.name,total,shaded,round(radius,5),flush=True)
for path in sorted(source.rglob('*.glb')):
 if 'field_equipment' in path.parts or path.stem.startswith('w17_'):continue
 model(path)
