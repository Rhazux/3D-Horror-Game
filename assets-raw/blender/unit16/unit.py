"""Blender 5.3. In metres, front = -Y. Build from the project with --background."""
import bpy, math, mathutils
from math import sin,cos,pi
from pathlib import Path
src=Path(__file__).resolve().parent
out=src.parents[2]/'src/assets/unit16'
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
sc.unit_settings.system='METRIC'
def material(name,color,rough=.57,metal=0.,tex=''):
 m=bpy.data.materials.new(name);m.use_nodes=True;m.use_backface_culling=True
 b=m.node_tree.nodes.get('Principled BSDF')
 b.inputs['Base Color'].default_value=tuple((u/255)**2.2 for u in bytes.fromhex(color))+(1,)
 b.inputs['Roughness'].default_value=rough;b.inputs['Metallic'].default_value=metal
 if tex:
  t=m.node_tree.nodes.new('ShaderNodeTexImage');t.image=bpy.data.images.load(str(out/tex),check_existing=True)
  m.node_tree.links.new(t.outputs['Color'],b.inputs[0])
 return m
yellow=material('Folded polyethylene','efb611',.36)
scale=material('Number plate','ffffff',.43,0,'scales.png')
foil=material('Warning web','ffffff',.31,0,'caution.png');foil.use_backface_culling=False
oak=material('Oiled walnut','ffffff',.42,0,'oak.jpg')
green=material('British enamel','ffffff',.5,.23,'enamel.jpg')
stock=material('Manila stock','ffffff',.87,0,'stock.jpg')
gold=material('Aged brass','c89750',.34,.69)
steel=material('Satin steel','9da0a0',.32,.68)
ink=material('Bakelite','251e1a',.28)
cream=material('China','eee3ca',.25)
rubber=material('Cord','1a1716',.79)
burgundy=material('Magnet','9d2319',.32)
paper=material('Paper','f1e4c4',.89)
parts=[]
def add(o,m):
 o.data.materials.append(m);parts.append(o);return o
def mesh(name,verts,faces,m,uv=None):
 me=bpy.data.meshes.new(name);me.from_pydata(verts,[],faces);me.update()
 o=bpy.data.objects.new(name,me);sc.collection.objects.link(o)
 if uv:
  u=me.uv_layers.new()
  for i,l in enumerate(me.loops):u.data[i].uv=uv[l.vertex_index]
 return add(o,m)
def bevel(o,amt):
 if amt>0:
  mod=o.modifiers.new('Rolled edge','BEVEL');mod.width=amt;mod.segments=1 if amt<.0019 else (2 if amt<.005 else 3);mod.harden_normals=True
 return o
def box(m,p,s,b=.002,ang=0):
 bpy.ops.mesh.primitive_cube_add(size=1,location=p)
 o=bpy.context.object
 for v in o.data.vertices:
  for i in range(3):v.co[i]*=s[i]
 for l in o.data.loops:
  x,y,z=o.data.vertices[l.vertex_index].co;o.data.uv_layers.active.data[l.index].uv=(x+y,z+y)
 o.rotation_euler.z=ang
 return bevel(add(o,m),0 if min(s)<.006 else min(b,min(s)*.42))
def cyl(m,p,r,d,rot=(0,0,0),n=20,r2=None):
 bpy.ops.mesh.primitive_cone_add(vertices=n,radius1=r,radius2=r if r2 is None else r2,depth=d,location=p,rotation=rot)
 o=bpy.context.object
 for f in o.data.polygons:f.use_smooth=len(f.vertices)==4
 return bevel(add(o,m),0 if r<.012 else min(.0012,r*.18,d*.23))
def pipe(m,pts,r=.002):
 curve=bpy.data.curves.new('Bent tube','CURVE');curve.dimensions='3D';curve.bevel_depth=r;curve.bevel_resolution=1
 sp=curve.splines.new('POLY');sp.points.add(len(pts)-1)
 for v,p in zip(sp.points,pts):v.co=(*p,1)
 o=bpy.data.objects.new('Wire',curve);sc.collection.objects.link(o)
 return add(o,m)
roots=[]
def save(name):
 bpy.ops.object.select_all(action='DESELECT')
 for o in parts:o.select_set(True)
 bpy.context.view_layer.objects.active=parts[0];bpy.ops.object.convert(target='MESH');bpy.ops.object.join()
 o=bpy.context.object;o.name=name;o.data.name=name
 bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
 bpy.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),export_format='GLB',use_selection=True,export_yup=True,export_materials='EXPORT',export_image_format='AUTO',export_animations=False,export_cameras=False,export_lights=False)
 o.location=((len(roots)%4)*3.2,(len(roots)//4)*1.8,0);roots.append(o);parts.clear()
# A single continuous bent shell, including foot bevels, scale UV and both ruled faces.
profile=[(-.046,.001),(-.003,.108),(-.001,.1095),(.001,.1095),(.003,.108),(.046,.001),(.044,0),(.001,.106),(-.001,.106),(-.044,0)]
verts=[(x,y,z) for x in [-.057,.057] for y,z in profile]
faces=[(i,(i+1)%10,(i+1)%10+10,i+10) for i in range(10)]+[tuple(range(10)),tuple(reversed(range(10,20)))]
o=mesh('Bent stock',verts,faces,yellow)
import bmesh
bm=bmesh.new();bm.from_mesh(o.data);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(o.data);bm.free()
bevel(o,.00045)
for s in [-1,1]:
 pts=[(-s*x,s*(.04645-.043*t),.001+.107*t) for t in [.015,.991] for x in [-.056,.056]]
 mesh('Scale print',pts,[(0,1,3,2)],scale,[(0,.75),(.25,.75),(0,1),(.25,1)])
save('tent')
for k in range(3):
 # upper strip and two torn ends hang outside the door swing
 for side in [0,-1,1]:
  verts=[];uv=[];faces=[]
  for j in range(41):
   t=j/40
   for a in range(5):
    q=(a-2)*.021
    if not side:
     x=1.36*(t-.5);z=-.055*sin(pi*t)+q+.006*sin(14*t+k)
     y=-.006-.021*sin(pi*t)+q*sin(18*t+k)*.28
    else:
     x=side*(.644+.047*sin(4*t+k)+q)
     z=-t*(.68+.21*side+.09*k)+((a*7)%4)*.009*(t**18)
     y=-.014-.026*sin(t*pi)+q*sin(10*t)*.48-.006*cos(t*18)
    verts.append((x,y,z));uv.append((t if not side else t*.66,a/4))
    if j and a:
     idx=len(verts)-1;face=(idx-6,idx-1,idx,idx-5)
     faces.append(face if side>=0 else face[::-1])
  mesh('Twisted film',verts,faces,foil,uv)
  if side:box(rubber,(side*.644,.004,0),(.104,.018,.104),.006)
 save('tape'+str(k))
# Board frames. Backing front coincides with the board origin.
for white in [False,True]:
 w,h=(1.87,1.22) if white else (2.92,1.54)
 trim=steel if white else oak
 box(green,(0,.032,0),(w,.053,h),.008)
 for s in [-1,1]:
  box(trim,(s*w/2,0,0),(.05,.085,h+.05),.006)
  box(trim,(0,0,s*h/2),(w,.085,.05),.006)
  box(ink if white else gold,(0,-.042,s*(h/2-.014)),(w-.04,.006,.007))
  for d in [-1,1]:cyl(steel if white else gold,(d*w/2,-.044,s*h/2),.009,.007,(pi/2,0,0))
 if white:
  box(steel,(0,-.078,-.599),(1.4,.09,.013))
  box(steel,(0,-.12,-.59),(1.4,.012,.026))
  for j,m in enumerate([burgundy,ink,green]):
   x=-.49+j*.17
   cyl(cream,(x,-.071,-.581),.011,.125,(0,pi/2,0))
   cyl(m,(x+.061,-.071,-.581),.012,.037,(0,pi/2,0))
   cyl(m,(.74,-.01,.44-j*.069),.023,.018,(pi/2,0,0))
  box(rubber,(.42,-.071,-.582),(.17,.067,.02));box(green,(.42,-.071,-.56),(.17,.067,.028),.009)
 save('dryboard' if white else 'caseboard')
cyl(steel,(0,-.013,0),.0014,.037,(pi/2,0,0),10)
for y,r,d in [(-.019,.011,.005),(-.029,.006,.017),(-.038,.009,.006)]:cyl(burgundy,(0,y,0),r,d,(pi/2,0,0),16)
save('pin')
for side in [-1,1]:
 for j in range(4):
  x=side*.63;z=.153+j*.175
  if j==0:box(oak,(x,0,.37),(.43,.69,.74),.009)
  box(oak,(x,-.357,z),(.405,.038,.159),.005)
  box(gold,(x,-.38,z+.026),(.112,.007,.041))
  box(stock,(x,-.385,z+.026),(.1,.004,.03))
  pipe(gold,[(x-.065,-.374,z-.021),(x-.058,-.41,z-.028),(x+.058,-.41,z-.028),(x+.065,-.374,z-.021)],.006)
box(oak,(0,.299,.47),(1.45,.05,.42),.006)
box(oak,(0,0,.766),(1.8,.82,.055),.012)
box(green,(0,-.021,.797),(1.1,.64,.008),.004)
save('bureau')
# Rotary telephone with finger stop, cord, cradle and bell caps.
box(ink,(0,0,.033),(.226,.196,.066),.024)
box(ink,(0,.037,.076),(.195,.112,.057),.021)
cyl(gold,(0,-.038,.069),.065,.007,n=48)
for j in range(10):
 a=j*.49+.45;cyl(ink,(.05*cos(a),-.038+.05*sin(a),.073),.009,.002)
cyl(cream,(0,-.038,.073),.032,.003)
for y in [-.034,-.042]:box(ink,(0,y,.075),(.042,.001,.001))
for side in [-1,1]:
 for z,r in [(.115,.038),(.134,.032),(.151,.024)]:cyl(ink,(side*.101,.049,z),r,.022)
 box(ink,(side*.068,.048,.118),(.024,.068,.035),.009)
box(ink,(0,.05,.151),(.204,.045,.033),.014)
pipe(rubber,[(-.105,.056,.127),(-.132,.073,.04)]+[(-.154+.008*cos(i*pi/4),.072-i*.001,.011+.008*sin(i*pi/4)) for i in range(126)]+[(-.122,-.082,.01),(-.109,-.06,.04)])
save('telephone')
cyl(cream,(0,0,.052),.042,.104,n=36,r2=.048);cyl(ink,(0,0,.104),.045,.001,n=36)
pipe(cream,[(.039+.038*sin(pi*i/20),0,.05+.034*cos(pi*i/20)) for i in range(21)],.006)
save('mug')
cyl(ink,(0,0,.012),.094,.024,n=40,r2=.079)
cyl(gold,(0,0,.143),.009,.24)
pipe(gold,[(0,0,.252),(.009,-.01,.327),(.055,-.052,.383),(.15,-.14,.43)],.009)
cyl(ink,(.15,-.14,.372),.119,.123,(0,0,0),40,.038)
cyl(gold,(.15,-.14,.313),.12,.007,n=40)
cyl(cream,(.15,-.14,.308),.115,.004,n=40)
save('lamp')
# Project boxes and suspension folders, one draw group per finish.
box(stock,(0,0,.132),(.397,.322,.264),.006)
box(stock,(0,-.158,.178),(.133,.018,.076))
box(steel,(0,-.17,.171),(.144,.006,.071))
box(paper,(0,-.174,.171),(.128,.003,.054))
box(ink,(0,-.163,.23),(.107,.009,.021),.004)
box(stock,(0,0,.265),(.41,.334,.04),.006)
save('box')
for i in range(7):
 z=.006+i*.014;a=.1*sin(i*3)
 box(stock if i%3 else green,(.009*cos(i),0,z),(.236,.326,.012),.002,a)
 box(paper,(0,0,z+.002),(.232,.328,.006),.001,a)
 box(stock,(-.072+i*.019,.17,z),(.064,.037,.004),.001,a)
pipe(steel,[(-.09,-.153,.103),(-.09,-.116,.103),(-.08,-.116,.103),(-.08,-.166,.103),(-.093,-.166,.103),(-.093,-.114,.103)],.001)
save('folders')
box(green,(0,0,.66),(.505,.596,1.32),.011)
for j in range(4):
 z=.18+j*.32
 box(green,(0,-.307,z),(.476,.033,.3),.006)
 box(steel,(0,-.326,z+.039),(.184,.009,.09))
 box(stock,(0,-.332,z+.039),(.16,.003,.071))
 pipe(steel,[(-.11,-.321,z-.032),(-.108,-.368,z-.046),(.108,-.368,z-.046),(.11,-.321,z-.032)],.009)
 cyl(gold,(.19,-.332,z+.107),.014,.016,(pi/2,0,0))
for i in [-1,1]:box(ink,(.21*i,0,.015),(.05,.51,.03))
save('cabinet')
# Four collections baskets carry location-specific objects next to the file.
for k in range(4):
 if k==0:
  box(steel,(0,0,.004),(.23,.135,.008),.004)
  for s in [-1,1]:
   box(steel,(0,s*.064,.014),(.226,.004,.024))
   box(steel,(s*.112,0,.014),(.004,.13,.024))
  for j in range(3):
   cyl(cream,(-.043,-.033+.032*j,.019),.011,.092,(0,pi/2,0))
   cyl(green,(.003,-.033+.032*j,.019),.012,.013,(0,pi/2,0))
  box(paper,(.052,0,.022),(.071,.083,.027))
 if k==1:
  cyl(ink,(0,0,.023),.087,.041,n=40)
  for z in [.003,.046]:
   cyl(steel,(0,0,z),.096,.005,n=40)
   for j in range(5):cyl(ink,(.055*cos(j*pi*.4),.055*sin(j*pi*.4),z+.003),.023,.001)
  cyl(gold,(0,0,.05),.016,.005)
 if k==2:
  box(stock,(0,0,.045),(.21,.158,.09),.005)
  for x in [-.062,.062]:box(rubber,(x,0,.045),(.002,.161,.093))
  box(paper,(0,-.007,.091),(.099,.1,.002))
  for i in range(6):box(ink,(-.007,.019-i*.01,.0925),(.069,.001,.001))
 if k==3:
  box(burgundy,(0,0,.024),(.121,.173,.048),.004)
  box(stock,(.004,0,.024),(.118,.17,.038))
  box(gold,(0,0,.049),(.004,.062,.002));box(gold,(0,.011,.049),(.032,.004,.002))
  for z in [.008,.037]:box(gold,(-.061,0,z),(.002,.172,.003))
 save('context'+str(k))
# West wall, reading area and overhead service fixtures
import random
rng=random.Random(3017)
teal=material('Leather petrol','39443f',.49)
whisky=material('Calfskin','834529',.46)
dark=material('Bookcloth','2b3a43',.8)
wine=material('Cloth oxblood','6b3027',.77)
greenleaf=material('Laurel','354626',.68)
pale=material('Young leaf','62763f',.6)
# Bureau library. Open shelves, record binders, drawers on brass shoes
for model in range(2):
 box(oak,(0,.16,1.25),(1.04,.037,2.50))
 for side in (-1,1):
  box(oak,(side*.502,0,1.23),(.047,.395,2.46),.004)
  box(oak,(side*.502,-.196,1.24),(.078,.039,2.46),.006)
 for h in [0.07,.75,1.162,1.581,2,2.439]:
  box(oak,(0,0,h),(1.045,.39,.042),.004)
  box(oak,(0,-.196,h),(1.057,.029,.046),.004)
 for j in range(3):
  box(oak,(0,0,2.45+j*.029),(1.084+j*.027,.445+j*.024,.031),.005)
 for j in range(3):
  for s in [-.239,.239]:
   z=.192+j*.216
   box(oak,(s,-.165,z),(.46,.058,.203),.006)
   box(gold,(s,-.2,z+.034),(.139,.012,.06),.004)
   box(paper,(s,-.207,z+.034),(.117,.002,.039))
   pipe(gold,[(s+x,-.21-.026*sin((x+.056)/.112*pi),z-.039) for x in [-.056,-.045,0,.045,.056]],.006)
 for row,level in enumerate([.772,1.184,1.603,2.022]):
  x=-.46
  if (row+model)%3==1:
   for j in range(5):
    box(stock if j%2==0 else dark,(-.313+sin(j)*.007,-.021,level+.021+j*.043),(.268,.31,.042),.003,cos(j)*.073)
   x=-.13
  while x<.395:
   t=rng.uniform(.048,.09)
   h=rng.uniform(.262,.36)
   y=rng.uniform(-.18,-.147)
   m=rng.choice([whisky,teal,wine,stock,dark,dark])
   box(m,(x+t/2,y+.136,level+h*.5),(t-.003,.272,h),.004)
   box(paper,(x+t/2,y-.002,level+h*.64),(t*.72,.004,.119),.001)
   for z in [.028,h-.03]:box(gold,(x+t/2,y-.002,level+z),(t-.008,.005,.006))
   cyl(ink,(x+t/2,y-.005,level+.069),.011,.006,(pi/2,0,0),10)
   x+=t
 save('stacks'+str(model))
# Club bench
for x in [-.86,.86]:
 for y in [-.23,.23]:
  cyl(oak,(x,y,.11),.033,.22,n=10,r2=.046)
  cyl(gold,(x,y,.025),.034,.037,n=10)
box(oak,(0,0,.251),(1.96,.68,.135),.037)
box(teal,(0,.252,.58),(1.924,.191,.765),.079)
for s in [-1,1]:
 box(teal,(s*.9,0,.479),(.18,.72,.428),.074)
 box(oak,(s*.9,0,.686),(.148,.702,.037),.017)
for i in [-1,0,1]:
 x=.534*i
 box(teal,(x,-.069,.399),(.53,.55,.175),.068)
 box(teal,(x,.135,.704),(.529,.171,.419),.071)
 for z in [.658,.777]:
  for dx in [-.132,0,.132]:cyl(ink,(x+dx,.047,z),.009,.013,(pi/2,0,0),10)
for j in range(41):cyl(gold,((j-20)*.046,-.344,.257),.005,.008,(pi/2,0,0),8)
save('settee')
# Large indoor aspidistra. Slightly arched, ridged blades
cyl(whisky,(0,0,.182),.146,.363,n=36,r2=.216)
cyl(whisky,(0,0,.327),.236,.079,n=36)
cyl(ink,(0,0,.37),.208,.009,n=36)
for j in range(37):
 a=j*2.399
 h=rng.uniform(.42,1.03)
 radius=.75-h*.59
 pts=[];faces=[]
 for k in range(11):
  t=k/10
  z=.375+h*(1-(1-t*1.38)**2)
  w=.004+.061*sin(t*pi)
  for l in [-1,0,1]:
   pts.append((radius*t*cos(a)-l*w*sin(a),radius*t*sin(a)+l*w*cos(a),z+.018*abs(l)*sin(t*pi)))
  for l in range(2):
   if k:
    i=k*3+l
    faces.extend([(i-3,i,i+1,i-2),(i-2,i+1,i,i-3)])
 mesh('Aspidistra',pts,faces,pale if j%4==0 else greenleaf)
save('fern')
# Suspended green enamel shades
cyl(ink,(0,0,-.022),.098,.041)
cyl(gold,(0,0,-.273),.009,.5)
cyl(ink,(0,0,-.502),.065,.138)
cyl(gold,(0,0,-.531),.081,.012)
cyl(green,(0,0,-.629),.301,.165,n=48,r2=.087)
cyl(gold,(0,0,-.712),.302,.013,n=48)
cyl(cream,(0,0,-.726),.285,.022,n=48)
save('shade')
# Oak and brass porch chair / floor lamp
cyl(ink,(0,0,.03),.182,.059,n=28,r2=.12)
cyl(gold,(0,0,.8),.017,1.53)
for z in [.095,.16,1.35,1.4]:cyl(gold,(0,0,z),.046,.048)
cyl(stock,(0,0,1.55),.265,.312,n=32,r2=.156)
for z,r in [(1.397,.267),(1.703,.16)]:cyl(gold,(0,0,z),r,.015,n=32)
save('readinglight')
# Wood hall panelling
box(oak,(0,.025,.66),(1,.05,1.32))
for j in (-.25,.25):
 box(oak,(j,-.014,.66),(.416,.035,1.045),.015)
 for x in [j-.211,j+.211]:box(oak,(x,-.033,.66),(.021,.022,1.065),.005)
 for z in [.131,1.189]:box(oak,(j,-.033,z),(.424,.022,.021),.005)
for z,d,h in [(.062,.092,.124),(1.29,.073,.102),(1.356,.126,.041)]:
 box(oak,(0,-.015,z),(1,d,h),.004)
save('lining')
# Narrow communications credenza and mail slots
box(oak,(0,0,.394),(1.52,.41,.788),.017)
box(oak,(0,0,.803),(1.57,.465,.038),.008)
for i in [-.5,0,.5]:
 for j in range(4):
  h=.132+j*.181
  box(green,(i,-.21,h),(.471,.022,.164),.004)
  box(gold,(i,-.232,h),(.163,.029,.052),.009)
  box(stock,(i,-.248,h),(.133,.004,.033))
save('index')
# Desk fan
cyl(ink,(0,0,.02),.107,.04,r2=.081)
cyl(gold,(0,0,.129),.018,.235)
cyl(green,(0,0,.265),.067,.132,(pi/2,0,0))
for i in range(5):
 a=i*pi*.4
 o=box(gold,(.063*cos(a),-.068,.265+.063*sin(a)),(.106,.011,.058),.005)
 o.rotation_euler.y=-a
for j in [1,2,3,4,5]:
 pipe(ink,[(.027*j*cos(k*pi/24),-.128+.001*j*j,.265+.027*j*sin(k*pi/24)) for k in range(49)],.0026)
for i in range(18):
 a=i*pi/9
 pipe(ink,[(r*cos(a),y,.265+r*sin(a)) for r,y in [(.009,-.134),(.131,-.109),(.14,-.069),(.128,-.037),(.03,-.022)]],.0025)
cyl(gold,(0,-.133,.265),.028,.018,(pi/2,0,0))
save('fan')
bpy.ops.file.pack_all()
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(src/'CountyUnit.blend'),compress=True)
print('UNIT COMPLETE',len(roots))
import runpy
runpy.run_path(str(src/'share_textures.py'))
