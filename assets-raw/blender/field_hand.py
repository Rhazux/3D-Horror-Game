import bpy,sys,json,math,struct
from mathutils import Vector,Matrix,Quaternion
from pathlib import Path
folder=Path(sys.argv[sys.argv.index("--")+1])
def load(name):return json.loads((folder/name).read_text())
sk=load('default.mhskel')
w=load('default_weights.mhw')['weights']
lines=(folder/'base.obj').read_text().splitlines()
v=[Vector(tuple(float(x)*100 for x in l.split()[1:4])) for l in lines if l.startswith('v ')]
uv=[tuple(map(float,l.split()[1:3])) for l in lines if l.startswith('vt ')]
def j(b,which='head'):
 ids=sk['joints'][sk['bones'][b+'.R'][which]]
 return sum([v[i] for i in ids],Vector())/len(ids)
o=j('wrist'); y=(j('finger3-1')-o).normalized(); x=(j('finger2-1')-j('finger5-1')).normalized()
z=x.cross(y).normalized();x=y.cross(z).normalized()
m=Matrix([x,y,z])
def to(p):return m@(p-o)
bones=['wrist']+['finger%d-%d'%(a,b) for a in range(1,6) for b in range(1,4)]
js={b:[to(j(b)),to(j(b,'tail'))] for b in bones}

# Isolate the hand's continuous skin, keeping an overlap inside the coat cuff.
bpy.ops.wm.read_factory_settings(use_empty=True)
weights={}
for name in bones[1:]:
 for i,a in w[name+'.R']:weights.setdefault(i,[]).append((bones.index(name),a))
face=[];tex=[];remap={};group=''
for l in lines:
 if l.startswith('g '):group=l.split()[1]
 if group!='body' or not l.startswith('f '):continue
 pairs=[tuple(int(n)-1 for n in val.split('/')[:2]) for val in l.split()[1:]]
 if any(to(v[i]).y < -74 or (v[i]-o).length>215 or v[i].x > -330 for i,t in pairs):continue
 face.append([remap.setdefault(i,len(remap)) for i,t in pairs]);tex.extend(uv[t] for i,t in pairs)
mesh=bpy.data.meshes.new("Hand")
mesh.from_pydata([to(v[i]) for i in remap],[],face);mesh.update()
layer=mesh.uv_layers.new(name='MakeHuman')
for i,t in enumerate(tex):layer.data[i].uv=t
obj=bpy.data.objects.new("FieldHand",mesh);bpy.context.collection.objects.link(obj)
bpy.context.view_layer.objects.active=obj
for n in bones:obj.vertex_groups.new(name=n)
for src,idx in remap.items():
 ar=weights.get(src,[])
 for bone,wt in ar:obj.vertex_groups[bone].add([idx],wt,'REPLACE')
 obj.vertex_groups[0].add([idx],max(0,1-sum(k[1] for k in ar)),'REPLACE')
mod=obj.modifiers.new('Skin topology','SUBSURF');mod.levels=2;mod.render_levels=2
bpy.ops.object.modifier_apply(modifier=mod.name)
mesh=obj.data;mesh.calc_loop_triangles()
mesh.calc_tangents()
verts=[];ids=[];lookup={};tex=mesh.uv_layers.active.data
for tri in mesh.loop_triangles:
 for k in reversed(tri.loops):
  l=mesh.loops[k];pt=mesh.vertices[l.vertex_index];t=tex[k].uv;key=(pt.index,*t)
  if key not in lookup:
   lookup[key]=len(verts)
   groups=sorted(((g.weight,g.group) for g in pt.groups),reverse=True)[:4]
   groups+=[(0,0)]*(4-len(groups))
   total=sum(wt for wt,i in groups)
   verts.append([*pt.co,*pt.normal,*l.tangent,-l.bitangent_sign,t.x,1.-t.y,*[i for wt,i in groups],*[wt/total for wt,i in groups]])
  ids.append(lookup[key])
print("geometry",len(verts),len(ids)//3,[(round(min(r[i] for r in verts),4),round(max(r[i] for r in verts),4)) for i in [0,1,2,10,11]])
for i in [1,2,3,4,5]:
 p=js['finger%d-3'%i][1];tip=min(verts,key=lambda v:(Vector(v[:3])-p).length);print("tip",i,tip[:3],tip[10:12])
(folder/'skin.json').write_text(json.dumps(dict(bones=bones,joints={n:[list(p) for p in a] for n,a in js.items()},verts=verts,indices=ids),separators=(',',':')))
