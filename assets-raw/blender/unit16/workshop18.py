"""Odložené spisy · 0.18. Run with Blender in background. Metres, front faces -Y.
Use a single material, real bevels, metre-space UVs and shared base/ORM maps.
Cloth is a continuous superellipsoid cage whose crown sags under wear.
"""
from pathlib import Path
src=Path(__file__).resolve().parent
exec((src/'unit.py').read_text(encoding="utf-8").split("roots=[]")[0])
import numpy as np, random
rng=random.Random(741)
noise=np.random.default_rng(945)
bpy.context.preferences.filepaths.save_version=0
palette=['63332a','9c6845','383939','aa8859','365153','6b292b','665447','cfbd94',
         '919483','bcb490','254149','161c1a','726037','7e4025','988d75','d49c43']
walnut,ash,iron,brass,bottle,oxblood,hide,manila,sage,linen,navy,black,moss,clay,nickel,amber=range(16)
N=256
Y,X=np.mgrid[0:N,0:N]/N
def field(nx,ny):
 a=noise.normal(0,1,(ny+1,nx+1))
 u,v=X*nx,Y*ny
 x,y=u.astype(int),v.astype(int)
 t,s=u-x,v-y
 return a[y,x]*(1-t)*(1-s)+a[y+1,x]*(1-t)*s+a[y,x+1]*t*(1-s)+a[y+1,x+1]*t*s
base=np.ones((N*4,N*4,4),np.float32)
orm=base.copy()
bump=base.copy()
# Dye, wear, finish and relief have separate controls. Height is in texel
# units and each tile is differentiated in isolation to avoid seam highlights.

rough=[.43,.53,.49,.39,.69,.83,.65,.85,.53,.82,.59,.65,.88,.71,.36,.43]
for i,rgb in enumerate(palette):
 tint=np.array(list(bytes.fromhex(rgb)))/255.
 speck=field(230,225)
 relief=field(7,8)
 patina=.038*relief+.033*field(31,35)+.021*speck
 rough_map=rough[i]+.031*relief
 height=.046*speck
 if i in (0,1):
  # Cut figure follows the long axis. Interrupted straight grain, rays, latewood.
  rings=Y*39+field(2,2)*.75+.13*field(7,8)
  narrow=(.5+.5*np.cos(rings*6.28))**9
  ray=field(8,174)
  pore=np.minimum(0,field(25,172)-.5)
  patina=.038*relief+.046*ray+.033*pore+.017*speck-.132*narrow+.023*field(3,60)
  rough_map+=.052*narrow+.02*ray-.031*pore
  height=.084*ray-.069*narrow+.057*pore
 elif i in (4,5,6,9,10):
  # Interleaved picks and weft, with pressure-darkened channels on leather.
  ripples=np.sin(339*X+.18*relief)*np.sin(343*Y+.25*relief)
  tooth=field(124,130)
  if i in (4,6):
   islands=np.exp(-np.abs(tooth+.15*relief)*6)
   height=.12*tooth-.28*islands
   patina+=.034*tooth-.089*islands
   rough_map+=.086*islands+.035*tooth
  else:
   nap=field(12,44)
   height=.21*ripples+.07*tooth
   patina+=.054*ripples+.035*tooth+.033*nap
   rough_map+=.041*nap
 elif i in (2,3,8,11,14,15):
  burnish=field(6,200)
  scarce=np.clip(field(55,57)+relief-1.6,0,1)
  patina=.022*burnish+.036*relief-.131*scarce+.021*speck
  rough_map+=.102*scarce+.035*burnish
  height=.064*burnish-.12*scarce+.024*speck
 elif i==7:
  patina=.014*relief+.018*field(25,166)+.017*speck
  height+=.04*field(25,166)
 elif i==12:
  vein=abs(np.sin(48*X+31*Y+.72*relief))**15
  patina+=.104*vein+.09*field(6,23)
  height+=.25*vein
 else:height+=.09*field(126,127)
 sl=np.s_[i//4*N:(i//4+1)*N,i%4*N:(i%4+1)*N]
 base[sl][:,:,:3]=np.clip(tint*(1+patina[:,:,None]),0,1)**2.2
 orm[sl][:,:,1]=np.clip(rough_map-.044*patina,.21,.97)
 orm[sl][:,:,2]=[0,0,.68,.78,0,0,0,0,.21,0,.13,0,0,0,.74,.19][i]
 dy,dx=np.gradient(height)
 norm=np.stack((-dx,-dy,np.ones_like(dx)),axis=-1)
 bump[sl][:,:,:3]=.5+.5*norm/np.linalg.norm(norm,axis=2,keepdims=True)
def image(name,buf,raw):
 im=bpy.data.images.new(name,width=4*N,height=4*N,alpha=False)
 if raw: im.colorspace_settings.name='Non-Color'
 im.pixels.foreach_set(buf.ravel())
 im.filepath_raw=str(out/(name+('.jpg' if raw else '.png')));im.file_format='JPEG' if raw else 'PNG'
 sc.render.image_settings.quality=97
 im.save()
 return im
image('fittings_relief',bump,True)
tex=image('fittings',base,False)
channels=image('fittings_orm',orm,True)
cloth=material('County Workshop','ffffff')
tree=cloth.node_tree;bs=tree.nodes.get('Principled BSDF')
col=tree.nodes.new('ShaderNodeTexImage');col.image=tex
tree.links.new(col.outputs['Color'],bs.inputs['Base Color'])
packed=tree.nodes.new('ShaderNodeTexImage');packed.image=channels
sep=tree.nodes.new('ShaderNodeSeparateColor')
tree.links.new(packed.outputs['Color'],sep.inputs['Color'])
tree.links.new(sep.outputs[1],bs.inputs['Roughness'])
tree.links.new(sep.outputs[2],bs.inputs['Metallic'])
def add(o,m):
 o['swatch']=int(m);o.data.materials.append(cloth);parts.append(o);return o
roots=[]
def save(name):
 bpy.ops.object.select_all(action="DESELECT")
 for o in parts:o.select_set(True)
 bpy.context.view_layer.objects.active=parts[0]
 bpy.ops.object.convert(target='MESH')
 for o in bpy.context.selected_objects:
  slot=o['swatch'];me=o.data;uv=me.uv_layers.active or me.uv_layers.new()
  # Dominant plane per polygon keeps end grain off the show face. Padding supports mips.
  pts=[o.matrix_world@v.co for v in me.vertices]
  lo=[min(p[j] for p in pts) for j in range(3)]
  hi=[max(p[j] for p in pts) for j in range(3)]
  pivot=[(l+h)*.5 for l,h in zip(lo,hi)]
  # Offset per component, with a sixteen pixel mip gutter.
  shift=math.sin(541*pivot[0]+83*pivot[1]+143*pivot[2])
  def local(p,j):
   span=hi[j]-lo[j]
   density=min(.535,.87/max(.001,span))
   return .5+(p[j]-pivot[j])*density+shift*(.87-density*span)*.46
  for face in me.polygons:
   normal=(o.matrix_world.to_3x3()@face.normal)
   axis=max(range(3),key=lambda j:abs(normal[j]))
   a,b=[j for j in range(3) if j!=axis]
   if slot in [walnut,ash] and hi[b]-lo[b]>hi[a]-lo[a]:a,b=b,a
   for k in face.loop_indices:
    p=pts[me.loops[k].vertex_index]
    uv.data[k].uv=((slot%4+local(p,a))*.25,(slot//4+local(p,b))*.25)
 bpy.ops.object.join()
 o=bpy.context.object;o.name=name;o.data.name=name
 bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
 o.data.materials.clear();o.data.materials.append(cloth)
 for f in o.data.polygons:f.material_index=0
 bpy.ops.export_scene.gltf(filepath=str(out/('w17_'+name+'.glb')),export_format='GLB',use_selection=True,export_yup=True,export_materials='EXPORT',export_image_format='AUTO',export_animations=False,export_cameras=False,export_lights=False)
 o.location=((len(roots)%5)*2.65,(len(roots)//5)*1.6,0)
 roots.append(o);parts.clear()
def spow(x,e):return math.copysign(abs(x)**e,x)
def pad(m,p,s,back=False,r=20,n=10):
 h,w,d=s[2]*.5,s[0]*.5,s[1]*.5
 verts=[];faces=[]
 for j in range(n+1):
  a=-pi/2+pi*j/n
  for i in range(r):
   b=2*pi*i/r;u=spow(cos(b),.36)*spow(cos(a),.34);v=spow(sin(b),.36)*spow(cos(a),.34);z=spow(sin(a),.45)
   x,y,t=w*u,d*v,h*z
   if back:y+=.11*t+.013*math.cos(u*3.1)*(1-z*z)
   else:t-=.014*(1-u*u)*(1-v*v)*max(z,0)
   if back:
    y+=max(-v,0)*(.006*sin(11*u+z)*math.exp(-3.1*abs(z+.55))+.009*math.exp(-27*(z-.25)**2)*cos(8*u))
   else:
    t+=max(0,z)*.0035*sin(u*20.8+v*1.1)*math.exp(-3*abs(v+.72))
   verts.append((p[0]+x,p[1]+y,p[2]+t))
   if j<n:
    k=j*r+i;l=j*r+(i+1)%r;faces.append((k,l,l+r,k+r))
 o=mesh("Pressed textile",verts,faces,m)
 for f in o.data.polygons:f.use_smooth=True
def welt(m,p,w,d,r=.002):
 pipe(m,[(p[0]+w*.5*spow(cos(i*pi/14),.32),p[1]+d*.5*spow(sin(i*pi/14),.32),p[2]) for i in range(29)],r)
def pull(x,y,z,w=.104):
 for s in [-1,1]:cyl(brass,(x+s*w*.5,y,z),.008,.026,(pi/2,0,0),10)
 cyl(brass,(x,y-.012,z),.007,w+.012,(0,pi/2,0),12)
def card(x,y,z):
 box(brass,(x,y,z),(.125,.006,.052))
 for sign in (-1,1):
  cyl(nickel,(x+.057*sign,y-.0038,z),.0029,.002,(pi/2,0,0),8)
 box(manila,(x,y-.0034,z),(.106,.001,.036))
 for j in range(2):box(iron,(x-.011+j*.004,y-.0041,z+.005-j*.01),(.052+.018*j,.0003,.002),0)
# Waiting room, witness chairs and the old house auditorium.
for x in [-.79,.79]:
 for y in [-.30,.30]:cyl(walnut,(x,y,.079),.044,.158,n=10,r2=.061)
box(walnut,(0,0,.174),(1.86,.753,.108),.019)
box(bottle,(0,0,.269),(1.84,.77,.169),.046)
for j in range(3):
 x=(j-1)*.531
 pad(bottle,(x,-.071,.404),(.53,.666,.161))
 welt(hide,(x,-.071,.425),.531,.666)
 pad(bottle,(x,.274,.583),(.542,.227,.54+(j%2)*.012),True)
 for a in [-1,1]:
  cyl(hide,(x+a*.111,.177,.649),.012,.013,(pi/2,0,0),10)
for x in [-.874,.874]:
 pad(bottle,(x,0,.438),(.202,.808,.444))
 welt(hide,(x,0,.474),.201,.808)
 pipe(walnut,[(x-.068,-.378,.217),(x-.079,-.38,.54),(x-.055,-.384,.618),(x,-.39,.637),(x+.065,-.384,.6),(x+.082,-.38,.49),(x+.065,-.378,.22)],.009)
save('sofa')
for model,n in [('chair',1),('chair_row',3),('house',1),('office_chair',1)]:
 row=model=='chair_row';house=model=='house';swivel=model=='office_chair'
 m=oxblood if house else (bottle if row else hide)
 if row:
  box(iron,(0,0,.317),(2.12,.055,.083),.01)
  for x in [-.775,.775]:
   box(iron,(x,0,.18),(.072,.065,.30),.009)
   box(iron,(x,0,.034),(.068,.58,.056),.009)
   for y in [-.253,.253]:cyl(black,(x,y,.01),.042,.02,n=12)
 if swivel:
  for i in range(5):
   a=i*2*pi/5;c,s=cos(a),sin(a)
   pipe(iron,[(0,0,.158),(.10*c,.10*s,.138),(.249*c,.249*s,.068)],.021)
   cyl(black,(.249*c,.249*s,.044),.044,.043,(pi/2,0,a),12)
  cyl(nickel,(0,0,.246),.041,.296,n=16)
  cyl(iron,(0,0,.32),.053,.14,n=16)
 for i in range(n):
  x=(i-1)*.725 if row else 0
  w=.578 if row else (.456 if house else .423)
  for sign in (-1,1):
   u=x+sign*(w*.5-.026)
   if not row and not swivel:
    if house:
     box(iron,(u,0,.018),(.064,.328,.035))
     box(iron,(u,.033,.24),(.041,.077,.438),.01)
    else:
     pipe(iron,[(u,-.212,.015),(u,-.187,.349),(u,-.17,.368),(u,.166,.369),(u,.184,.344),(u,.209,.015)],.015)
     for y in [-.212,.209]:cyl(black,(u,y,.014),.018,.028,n=10)
   pipe(iron,[(u,.067,.346),(u,.147,.366),(u,.18,.43),(u,.218,.818)],.014)
   if house or swivel:
    t=x+sign*(w*.5+.019)
    pipe(iron,[(u,.02,.28),(t,.05,.535),(t,-.164,.544)],.017)
    box(walnut,(t,0,.57),(.066,.405,.047),.018)
    cyl(brass,(t,.08,.421),.047,.032,(0,pi/2,0),12)
  pad(m,(x,-.028,.418),(w,.423,.127),False,20,10)
  welt(ash,(x,-.028,.432),w,.422)
  ht=.525 if house else .427
  pad(m,(x,.163,.686),(w,.109,ht),True,20,10)
  box(walnut,(x,.225,.674),(w*.81,.024,.293),.009)
  if house:
   for j in [-1,0,1]:cyl(hide,(x+.115*j,.122,.754),.011,.023,(pi/2,0,0),8)
   box(brass,(x,.245,.746),(.079,.014,.042))
   for side in (-1,1):
    cyl(iron,(x+side*.031,.253,.746),.003,.003,(pi/2,0,0),8)
    cyl(nickel,(x+side*(w*.5+.036),.08,.421),.015,.007,(0,pi/2,0),10)
 save(model)
# Fixed-height bearing surfaces (the paper layout and the collision hull have distinct contracts).
for name,w,d,h in [('desk',1.50,.72,.75),('sideboard',1.22,.52,.91),('table_dining',1.2,.8,.76),('table_low',1.,.55,.44),('workbench',1.60,.70,.905)]:
 solid=name=='sideboard';work=name=='workbench';desk=name=='desk'
 box(ash if work else walnut,(0,0,h-.024),(w,d,.048),.011)
 box(iron if work else ash,(0,0,h-.036),(w+.001,d+.001,.005),.001)
 for y in [-1,1]:
  box(iron if work else walnut,(0,y*(d/2-.078),h-.092),(w-.15,.035,.092),.004)
  for x in [-1,1]:
   u=x*(w/2-.091);v=y*(d/2-.081)
   if not solid:
    box(iron if work else walnut,(u,v,(h-.044)/2),(.064,.064,h-.05),.005)
    box(nickel,(u,v,.024),(.066,.066,.048),.004)
   else:cyl(black,(u,v,.046),.04,.092,n=10)
 if work:box(sage,(0,0,.265),(w-.24,d-.144,.028))
 if desk:
  box(walnut,(0,.244,.446),(1.28,.031,.40),.006)
  box(ash,(.408,.005,.426),(.447,.579,.569),.004)
  for i in range(3):
   z=.236+.182*i
   box(walnut,(.408,-.291,z),(.419,.038,.168),.006)
   pull(.408,-.32,z,.147)
   if i==2:cyl(brass,(.57,-.314,z),.015,.009,(pi/2,0,0),12)
 if solid:
  box(walnut,(0,.017,.472),(w-.047,d-.063,.78),.012)
  for j in range(3):
   x=(j-1)*.38
   box(ash,(x,-.231,.37),(.371,.047,.515),.01)
   box(walnut,(x,-.255,.37),(.307,.013,.441),.005)
   box(ash,(x,-.231,.741),(.371,.047,.181),.006)
   pull(x,-.266,.735)
   cyl(brass,(x-.113,-.275,.539),.015,.028,(pi/2,0,0),12)
 save(name)
# Roll-formed cabinet and perforated staff lockers.
for name in ['filing_cabinet','locker_bank']:
 bank=name=='locker_bank';w,d,h=(1.26,.50,1.95) if bank else (.5,.62,1.35)
 box(iron,(0,.025,h*.5),(w-.039,d-.1,h),.008)
 box(sage,(0,.02,h-.019),(w,d-.044,.038),.008)
 for sign in [-1,1]:box(sage,(sign*(w*.5-.012),.009,h*.5),(.024,d-.02,h-.01),.005)
 for j in range(3 if bank else 4):
  x,z=((j-1)*.401,1.00) if bank else (0,.213+j*.307)
  y=-d/2+.033
  box(navy if bank else sage,(x,y+.01,z),(.392 if bank else .44,.038,1.814 if bank else .293),.006)
  pull(x-.104 if bank else x,y-.002,z-.016,.077 if bank else .122)
  card(x,y-.012,z+(.464 if bank else .068))
  if bank:
   for sign in [-1,1]:
    for k in range(5):
     dz=z+sign*(.62+k*.037)
     box(black,(x,y-.011,dz),(.238,.005,.014))
     box(iron,(x,y-.015,dz+.007),(.24,.009,.009))
    box(nickel,(x+.18,y-.014,z+sign*.68),(.016,.01,.094))
  else:cyl(iron,(x+.144,y-.013,z+.066),.012,.01,(pi/2,0,0),10)
 save(name)
# Dried aspidistra. Double-sided folded blades with centre ribs and individual curled tips.
cyl(clay,(0,0,.12),.109,.24,n=24,r2=.149)
cyl(clay,(0,0,.23),.157,.054,n=24)
cyl(hide,(0,0,.258),.139,.004,n=24)
for i in range(17):
 a=i*2.4;h=rng.uniform(.25,.58);spread=rng.uniform(.079,.188)
 u,v=cos(a),sin(a);pts=[];faces=[]
 for j in range(10):
  t=j/9;r=.022+spread*(t**1.45);z=.257+h*(t-.55*t**5*(i%4)/3)
  w=.0006+(.027+.009*sin(i*1.3))*sin(pi*t)**.76*(.9+.15*t)
  u,v=cos(a+.32*t*t),sin(a+.32*t*t)
  for k in (-1,0,1):pts.append((u*r-v*w*k,v*r+u*w*k,z+.008*abs(k)*sin(pi*t)+.016*k*sin(i+6*t)*t*(1-t)))
  if j>0:
   for k in (0,1):
    m=(j-1)*3+k;f=(m,m+1,m+4,m+3);faces.append(f)
 if i%2==0:pipe(ash if i%4==0 else moss,pts[1::3][:-1],.00145)
 blade=mesh('Rolled leaf',pts,faces,moss if i%4 else ash)
 blade.modifiers.new('Leaf','SOLIDIFY').thickness=.0008
for j in range(18):
 ang=j*2.39
 rr=.043+j*.0049
 cyl(clay if j%3==0 else hide,(cos(ang)*rr,sin(ang)*rr,.260),.012,.006,(.21,0,ang),6,.007)
for z in [.015,.209]:cyl(clay,(0,0,z),.114 if z<.1 else .151,.009,n=24)
save("plant_dead")
# Side altar joinery. The bible and the register sit at a calibrated .501 m.
for sign in [-1,1]:
 x=sign*.747
 box(walnut,(x,0,.395),(.084,.414,.79),.024)
 box(ash,(x,.025,.79),(.095,.446,.052),.016)
 box(walnut,(x,0,.046),(.114,.466,.092),.016)
 for j in [-1,1]:
  cyl(ash,(x+.045*sign,.093*j,.641),.046,.012,(0,pi/2,0),12)
  cyl(walnut,(x+.052*sign,.093*j,.641),.032,.006,(0,pi/2,0),12)
box(walnut,(0,.015,.464),(1.485,.389,.074),.012)
box(walnut,(0,.146,.659),(1.494,.052,.343),.011)
box(ash,(0,.139,.828),(1.498,.081,.037),.012)
for i in [-1,0,1]:
 box(ash,(i*.458,.114,.664),(.434,.015,.236),.006)
 box(walnut,(i*.458,.107,.664),(.403,.017,.204),.005)
box(walnut,(0,.205,.41),(1.42,.093,.069),.009)
box(walnut,(0,-.213,.085),(1.397,.144,.069),.009)
pad(oxblood,(0,-.21,.135),(1.346,.156,.070),False,12,6)
save("pew")
# Tools found on each custodian's desk. No model indicates a correct suspect.
for site in range(4):
 if site==0:
  for i in range(3):
   pad(linen,(.003*i,0,.021+i*.034),(.274,.166,.046),False,12,6)
  box(navy,(.05,0,.108),(.054,.146,.006))
  box(manila,(.044,.0,.114),(.103,.058,.006),0,.14)
 if site==1:
  cyl(iron,(0,0,.014),.113,.028,n=32)
  cyl(black,(0,0,.03),.108,.008,n=32)
  for i in range(8):
   a=i*pi/4
   box(nickel,(.06*cos(a),.06*sin(a),.036),(.101,.025,.003),0,a)
  cyl(nickel,(0,0,.04),.026,.018,n=12)
  pipe(black,[(.098,-.034,.037),(.12,-.068,.022),(.116,-.11,.004),(.035,-.135,.002)],.0024)
 if site==2:
  box(manila,(0,0,.047),(.225,.179,.093),.009)
  for i in [-1,1]:
   box(hide,(.074*i,0,.094),(.004,.18,.002))
   for j in [-1,1]:box(hide,(.074*i,.09*j,.048),(.004,.002,.091))
  box(linen,(-.008,0,.094),(.102,.063,.001),0,.09)
  for k in range(3):box(navy,(-.02,.016*k-.018,.0947),(.054,.003,.0003),0,.09)
  box(oxblood,(.046,.048,.095),(.034,.031,.001))
 if site==3:
  box(walnut,(0,0,.016),(.163,.221,.032),.007)
  box(manila,(.002,0,.018),(.159,.212,.021))
  box(oxblood,(0,0,.034),(.165,.223,.009))
  box(brass,(0,0,.039),(.007,.112,.001))
  box(brass,(0,.021,.039),(.06,.007,.001))
  box(amber,(-.047,-.082,.031),(.013,.127,.002),0,-.11)
 save("prop"+str(site))
 # Filed counterfoil on the open envelope. A narrow edge band keeps the typed record visible.
 box([navy,oxblood,bottle,walnut][site],(0,0,.002),(.207,.271,.004))
 box(manila,(.006,0,.006),(.207,.261,.005))
 box(linen,(0,.055,.010),(.19,.132,.002))
 if site==0:
  box(navy,(-.084,-.072,.011),(.032,.101,.006))
  for j in range(5):box(manila,(-.084,-.105+.018*j,.0143),(.019,.004,.0005))
 if site==1:
  box(oxblood,(0,-.063,.01),(.182,.072,.002))
  for j in range(7):box(manila,(.042,-.09+j*.009,.0113),(.003,.006,.0005))
 if site==2:
  box(amber,(.0,-.075,.011),(.143,.072,.006))
  cyl(brass,(-.05,-.076,.016),.012,.006,n=12)
  cyl(iron,(-.05,-.076,.0195),.007,.001,n=12)
 if site==3:
  box(walnut,(0,-.074,.009),(.172,.092,.002))
  for j in range(4):box(manila,(-.051,-.099+.008*j,.011),(.061,.002,.001))
 cyl(iron,(.089,.094,.013),.008,.005,n=12)
 save('slip'+str(site))
# Four narrow work stations designed to share the existing placement solver.
for site in range(4):
 for x in [-.637,.637]:
  for y in [-.239,.239]:
   box(iron,(x,y,.403),(.048,.048,.806),.006)
   cyl(black,(x,y,.026),.043,.052,n=10)
  box(iron,(x,0,.683),(.056,.552,.075))
 box(walnut,(0,0,.805),(1.43,.636,.066),.012)
 box(walnut,(0,.227,1.304),(1.345,.039,.93),.007)
 for z in [.918,1.734]:box(ash,(0,.199,z),(1.35,.052,.064))
 if site==1:
  # projection changeover cabinet with paired spools, flywheel and control panel
  box(navy,(-.18,0,1.124),(.871,.361,.569),.017)
  for x in [-.398,.028]:
   cyl(black,(x,-.185,1.187),.186,.042,(pi/2,0,0),24)
   for i in range(6):
    a=i*pi/3
    k=box(nickel,(x+.095*cos(a),-.214,1.187+.095*sin(a)),(.175,.027,.039),.004)
    k.rotation_euler.y=-a
   cyl(brass,(x,-.236,1.187),.034,.038,(pi/2,0,0),12)
  for j in range(7):box(sage,(-.52+.103*j,-.193,.93),(.048,.026,.067))
  for j in range(4):
   cyl([sage,iron,hide][j%3],(.445,-.022,.864+j*.053),.174,.051,n=20)
 if site==2:
  # Sorting slots, recessed letters, curled canvas sacks, label strips
  for i in range(7):box(ash,((i-3)*.204,.077,1.30),(.017,.308,.88))
  for i in range(4):box(ash,(0,.078,.884+i*.284),(1.246,.31,.021))
  for j in range(3):
   for i in range(6):
    x=(i-2.5)*.204;z=.899+j*.284
    if rng.random()<.66:box(manila,(x,.042,z+.084),(.174,.237,.168),.006)
    box(iron,(x,-.093,z+.016),(.174,.033,.062))
    box(linen,(x,-.111,z+.017),(.142,.003,.039))
    box(black,(x-.014,-.113,z+.017),(.079,.001,.005))
  for j in [-1,1]:
   pad(hide,(j*.265,0,.196),(.457,.437,.39),False,10,6)
   pad(manila,(j*.265,.017,.537),(.448,.434,.297),False,10,6)
 if site==3:
  for k in range(5):
   x=(k-2)*.232
   box(manila,(x,.20,1.299),(.203,.012,.531),.001)
   for i in range(8):
    box(walnut,(x,.192,1.473-i*.052),(.146,.004,.004))
   cyl(brass,(x,.191,1.549),.008,.012,(pi/2,0,0),10)
  for x in [-.487,.487]:
   cyl(brass,(x,0,.857),.081,.038)
   cyl(brass,(x,0,.974),.019,.211)
   cyl(brass,(x,0,1.074),.05,.05)
   cyl(linen,(x,0,1.19),.032,.182)
   cyl(black,(x,0,1.286),.002,.016,n=8)
  for j in range(4):
   box(oxblood if j%2 else walnut,(.001*j,0,.873+j*.071),(.313,.218,.069),.006)
   box(manila,(.008*j,-.006,.873+j*.071),(.307,.216,.045))
 if site==0:
  for j in range(5):
   x=.235*(j-2)
   box(manila,(x,.176,1.39),(.212,.023,.383))
   for k in range(7):box(navy,(x-.038,.161,1.508-k*.038),(.094,.011,.008))
   box(iron,(x,.152,1.56),(.089,.035,.038))
  for j in range(6):
   x=(j%3-1)*.349
   pad(linen,(x,0,.885+(j//3)*.093),(.329,.294,.10),False,10,6)
   box(bottle,(x,0,.933+(j//3)*.093),(.058,.258,.003))
 save('station'+str(site))
# Service desk counter. Workspace stays clear at 892.5 mm.
box(walnut,(0,0,.859),(2.244,.718,.067),.013)
box(ash,(0,0,.824),(2.236,.713,.029),.006)
box(walnut,(0,.27,.473),(2.057,.05,.694))
for x in [-.77,.77]:
 box(walnut,(x,0,.422),(.561,.626,.805),.014)
 box(ash,(x,0,.057),(.579,.639,.106),.006)
 for j in range(3):
  z=.228+.227*j
  box(ash,(x,-.318,z),(.513,.027,.208),.005)
  box(walnut,(x,-.334,z),(.451,.014,.156),.005)
  pull(x,-.345,z-.022,.179);card(x,-.344,z+.042)
save('issue')
bpy.ops.file.pack_all()
bpy.ops.wm.save_as_mainfile(filepath=str(src/'Workshop18.blend'),compress=True)
# Runtime shares the same two maps across every imported model.
exec((src/'share_textures.py').read_text(encoding="utf-8").split("for path in out.glob")[0])
for model in roots:externalise(out/('w17_'+model.name+'.glb'))
print("Delivered",len(roots),"workshop meshes.")
