"""Blender 5.3 · field details in metres. Reuse the unit material and UV library."""
from pathlib import Path
src=Path(__file__).resolve().parent
lib=(src/'unit.py').read_text(encoding="utf-8").splitlines()
exec('\n'.join(lib[:74]))
import random
rng=random.Random(162)
bpy.context.preferences.filepaths.save_version=0
navy=material("Broken indigo cotton","334e76",.97)
flax=material("Frayed flax","967444",.87)
linen=material("Cotton drill","b7a787",.93)
bronze=material("Battered brass","977349",.45,.64)
fog=material("Sage index","73827a",.64)
# Contact surface is local z = .025. Stem does not protrude through the hand.
box(bronze,(0,0,.012),(.136,.072,.024),.012)
box(gold,(0,0,.024),(.124,.064,.002))
for x in [-.052,.052]:
 cyl(ink,(x,0,.0254),.006,.001,n=16)
 cyl(steel,(x,0,.026),.003,.001,n=12)
for i in range(10):
 pipe(ink,[(.008+j*.00048,.009+.0007*i,.0252) for j in range(12)],.00021)
save('token')
for bundle in [0,1]:
 for j in range(16 if bundle else 6):
  shift=rng.uniform(-.015,.015)
  length=rng.uniform(.035,.076) if bundle else .095
  points=[]
  for i in range(37):
   t=i/36;x=(t-.5)*length*2
   p=t*49+j*pi/3
   y=.012*sin(6*t-3)+(.9*shift+.005*sin(4*t+j) if bundle else .002*cos(p)+shift*(2*t-1)**6)
   z=.0014+.001*sin(p) if bundle else .0035+.0018*sin(p)
   points.append((x,y,z))
  pipe(navy if bundle else flax,points,.00058 if bundle else .00145)
 save("thread" if bundle else "fray")
# A bent frame. Torn ends are held against the reveal outside the leaf.
exec('\n'.join(lib[86:108]).replace("-.055*sin(pi*t)","-(.032+.023*k)*sin(pi*t)").replace("q*sin(10*t)*.48","q*sin(9*t+k)*.82-.052*t*t").replace("side*(.644+.047*sin(4*t+k)+q)","side*(.65+.043*t*sin(4*t+k)+q*cos(3*t))").replace("'tape'","'web'"))
# Displaced items linked to daily routines.
for k in range(4):
 if k==0:
  pipe(rubber,[(.124*cos(i*.102),.074*sin(i*.102),.004+.0005*i/46) for i in range(49)],.004)
  cyl(steel,(.127,0,.009),.023,.018)
  cyl(ink,(.127,0,.019),.019,.003)
  for s in [-1,1]:
   pipe(steel,[(.024,-.073,.005),(.067,-.084+s*.035,.006),(.126,-.08+s*.041,.006)],.003)
   cyl(rubber,(.127,-.08+s*.041,.006),.006,.015,(0,pi/2,0))
 if k==1:
  for i in range(6):
   y=(i-2.5)*.032
   box(paper,(.052*sin(i*7),y,.001+i*.00048),(.103,.04,.0007),0,i*.16)
   box(burgundy,(.052*sin(i*7),y,.00143+i*.00048),(.102,.007,.00013),0,i*.16)
  pipe(rubber,[(-.13+.007*i,.06+.029*sin(.21*i),.014+.009*cos(.38*i)) for i in range(36)],.003)
 if k==2:
  for i in range(3):
   a=i*.34
   box(stock if i==1 else paper,(.02*i-.02,.024*i-.024,.001+i*.002),(.21,.105,.002),0,a)
  box(burgundy,(.086,.069,.0078),(.024,.031,.0014),0,a)
  for j in range(5):box(ink,(.02-.007*j,.01+.008*j,.0072),(.059,.001,.0004),0,a)
 if k==3:
  for i in range(3):
   x=.066*i-.066
   cyl(cream,(x,0,.017),.017,.11,(pi/2,0,0))
   pipe(ink,[(x,.054,.017),(x+.002,.065,.016)],.001)
   cyl(bronze,(x,-.034,.017),.018,.009,(pi/2,0,0))
  cyl(gold,(.109,.064,.006),.032,.012,n=32)
 save("remnant"+str(k))
# Fitted document hangers. X right, -Y towards viewer.
for x in [-.2,.2]:
 pipe(steel,[(x,-.19,.17),(x,.074,.17)],.004)
for i in range(11):
 y=-.188+.024*i
 h=.186+rng.uniform(-.012,.013)
 box([stock,flax,fog,linen][i%4],(0,y,h*.5),(.38,.019,h),.002)
 box(paper,(0,y,h),(.358,.013,.011))
 box(steel,(0,y-.009,.171),(.422,.003,.006))
 x=(i%4-1.5)*.086
 box(stock,(x,y-.009,h+.014),(.079,.003,.041))
 box(paper,(x,y-.011,h+.022),(.067,.001,.016))
 box(ink,(x,y-.012,h+.022),(.037,.0005,.003))
save("hangers")
# Leather dispatch case hardware and the reusable shell.
for x in [-.445,.445]:
 for y in [-.249,.249]:
  box(steel,(x,y,.0),(.026,.024,.094),.006)
  for z in [-.031,.031]:cyl(ink,(x,y-.013,z),.004,.003,(pi/2,0,0))
for z in [.043,-.043]:
 for y in [-.254,.254]:box(steel,(0,y,z),(.91,.006,.008))
 for x in [-.454,.454]:box(steel,(x,0,z),(.006,.5,.008))
for s in [-1,1]:
 box(steel,(.095*s,-.268,0),(.04,.028,.06),.007)
 box(gold,(.311*s,-.271,0),(.04,.01,.054))
 for i in range(4):cyl(ink,(s*.31+.043*(i-1.5),-.278,.07 if i%2 else -.072),.006,.003,(pi/2,0,0))
pipe(rubber,[(-.098,-.277,0),(-.084,-.324,0),(.084,-.324,0),(.098,-.277,0)],.014)
save("latches")
for i in range(10):
 x=-.36+i*.038
 if i<4:
  cyl(steel,(x,-.024,.23),.015,.125)
  cyl(ink,(x,-.024,.23),.016,.087)
  cyl(gold,(x,-.024,.295),.006,.004)
 else:
  cyl(cream,(x,-.022,.236),.012,.14)
  cyl(burgundy,(x,-.022,.3),.014,.024)
box(green,(-.19,-.043,.201),(.414,.013,.054))
for i in range(3):
 x=.092+.117*i
 box(stock,(x,-.019,.216),(.105,.014,.196),.004)
 box(paper,(x,-.028,.208),(.095,.003,.106))
 box(burgundy,(x,-.031,.24),(.078,.002,.012))
 for j in range(4):box(ink,(x,-.031,.214-.011*j),(.054,.002,.002))
box(rubber,(.211,-.035,.166),(.371,.007,.023))
save("refills")
# Visitor table with lower shelf, periodicals and wire magazine rack
for z in [.142,.443]:box(oak,(0,0,z),(1.24,.52,.039),.012)
for x in [-.534,.534]:
 for y in [-.188,.188]:
  cyl(oak,(x,y,.212),.027,.424,r2=.041)
  cyl(bronze,(x,y,.02),.029,.04)
for i in range(6):
 x=(-.18 if i<4 else .18)
 z=(.174+.027*i) if i<4 else (.474+.024*(i-4))
 box(paper,(x,.011*i,z),(.234,.29,.022),.005,i*.05)
 box(fog if i%2 else burgundy,(x,.011*i,z+.012),(.244,.296,.002),0,i*.05)
box(stock,(-.21,-.022,.467),(.287,.204,.01),.003,-.2)
save('waiting')
# Hand-stitched welt, wrapped around the cushion radius.
teal=material("Dark olive hide","444836",.65)
exec('\n'.join(lib[269:281]))
for x in [-.534,0,.534]:
 for j in range(2):
  pts=[]
  for sx,sy,a in [(1,1,0),(-1,1,pi/2),(-1,-1,pi),(1,-1,pi*1.5)]:
   for q in range(7):
    u=a+pi*q/12
    dx=sx*.202+.05*cos(u)
    dy=sy*(.2 if j==0 else .138)+.05*sin(u)
    pts.append((x+dx,-.069+dy,.475) if not j else (x+dx,.064,.704+dy))
  pipe(bronze,pts+[pts[0]],.002)
for x in [-.82,.82]:
 for y in [-.235,.235]:cyl(oak,(x,y,.095),.041,.19)
save('lounge')
# Recurved, two-sided leaves and midribs
olive=material("Olive","404d27",.47)
jade=material("Jade","3f603a",.53)
for m in [jade,olive]:m.use_backface_culling=False
cyl(bronze,(0,0,.18),.13,.36,n=32,r2=.22)
cyl(ink,(0,0,.363),.217,.012,n=32)
for j in range(38):
 a=j*2.399
 h=rng.uniform(.36,1.04)
 pts=[];faces=[];vein=[]
 for i in range(16):
  t=i/15
  d=.027+(.49-.30*h)*t**1.53
  z=.368+h*(t+.25*sin(4*t))
  w=.055*sin(pi*t)**.82
  q=a+.13*sin(t*4)
  for b in [-1,0,1]:
   p=(d*cos(q)-b*w*sin(q),d*sin(q)+b*w*cos(q),z+abs(b)*.012*sin(t*pi)+b*.006*sin(t*11))
   pts.append(p)
   if not b:vein.append(p)
  if i:
   for k in [0,1]:
    l=i*3+k;faces.append((l-3,l-2,l+1,l))
 mesh('blade',pts,faces,olive if j%2 else jade)
 pipe(olive,vein,.0017)
save('leaves')
# Writing implements, indexed correspondence, calendar.
for i in range(3):
 box(stock if i<2 else paper,(0,0,.004+.008*i),(.218,.302,.008),.001,-.07*i)
for j in range(13):
 box(ink,(-.015,.113-.018*j,.0246),(.124+.01*(j%3),.001,.0008))
for i in range(2):
 cyl(burgundy if i else ink,(.127+i*.016,0,.006),.005,.153,(pi/2,0,0))
 cyl(gold,(.127+i*.016,.06,.006),.006,.019,(pi/2,0,0))
save("pending")
box(oak,(0,0,.009),(.193,.09,.018))
box(paper,(0,0,.077),(.167,.024,.129))
box(burgundy,(0,-.013,.126),(.161,.002,.023))
for i in range(7):
 for j in range(5):box(ink if i<6 else burgundy,(.021*(i-3),-.013,.038+j*.015),(.008,.002,.006))
for i in [-1,1]:cyl(steel,(i*.05,0,.14),.003,.045,(pi/2,0,0))
save("calendar")
# Printing station
box(green,(0,0,.776),(1.35,.61,.06),.011)
for x in [-.6,.6]:
 for y in [-.23,.23]:box(green,(x,y,.38),(.034,.034,.76))
box(oak,(0,0,.816),(1.39,.638,.033),.009)
box(linen,(.237,0,.925),(.482,.456,.185),.014)
box(rubber,(.237,-.229,.964),(.422,.008,.032))
for i in range(3):box(paper,(.199,.045,1.019+i*.001),(.264,.344,.001),0,.05*i)
for x in [.388,.418,.448]:cyl(green,(x,-.181,1.021),.011,.006)
box(oak,(-.29,.087,.943),(.413,.261,.219),.015)
for j in range(10):
 x=-.451+j*.036
 box(paper,(x,.06,1.035),(.028,.22,.094))
 box([fog,stock,flax][j%3],(x,.06,1.08),(.032,.21,.01))
save("copydesk")
bpy.ops.file.pack_all()
bpy.ops.wm.save_as_mainfile(filepath=str(src/'NightDesk.blend'),compress=True)
exec((src/'share_textures.py').read_text(encoding="utf-8").split("for path in out.glob")[0])
for model in roots:externalise(out/(model.name+'.glb'))
