"""Print plates, wear and dry marks for the investigation unit. No external images."""
from pathlib import Path
import math
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
root=Path(__file__).resolve().parents[3]
dst=root/'src/assets/unit16'
dst.mkdir(exist_ok=True)
fonts=root/'src/assets/fonts'
def font(sz,face='Anton-Regular'):return ImageFont.truetype(str(fonts/(face+'.ttf')),sz)
r=np.random.default_rng(167)
def save(im,name):
 a=np.array(im,dtype='float32')
 h,w=a.shape[:2]
 a[:,:,:3]+=r.normal(0,4,(h,w,1))
 Image.fromarray(a.clip(0,255).astype('uint8')).save(dst/(name+'.png'),optimize=True)
im=Image.new('RGB',(2048,112),'#f8bc14')
d=ImageDraw.Draw(im)
for i in range(2):
 d.text((512+1024*i,51),'CRIME SCENE   —   DO NOT CROSS',font=font(78),fill='#19140e',anchor='mm')
for i in range(2600):
 x,y=r.integers([2048,112]);d.line((x,y,x+r.integers(1,9),y+1),fill=['#b98719','#ffdb52','#e8b624'][i%3])
save(im,'caution')
# One shared sheet. Padded borders keep distant mip levels from bleeding.
im=Image.new('RGB',(2048,2048),'#f1bc11')
d=ImageDraw.Draw(im)
for i in range(16):
 x,y=(i%4)*512,(i//4)*512
 d.text((x+256,y+189),str(i+1).zfill(2),font=font(282),anchor='mm',fill='#191716')
 for j in range(80):
  u=x+56+j*5
  d.line((u,y+442,u,y+442-(31 if j%10==0 else 21 if j%5==0 else 13)),fill='#211d14',width=2)
  if j%10==0:
   d.rectangle((u,y+384,u+25,y+405),fill='#171717')
   d.text((u,y+412),str(j//10),font=font(18),fill='#161614',anchor='mm')
 d.rectangle((x+56,y+384,x+456,y+405),outline='#171717',width=3)
 d.text((x+460,y+418),'cm',font=font(17),fill='#241e0f',anchor='mm')
 for j in range(420):
  u,v=r.integers(15,480,2);d.line((x+u,y+v,x+u+r.integers(2,12),y+2+v),fill='#d09d16')
save(im,'scales')
# Keep sharp single-ink print edges, with the surface grain supplied by lighting.
im.save(dst/'scales.png',optimize=True)
n=512
y,x=np.mgrid[-1:1:n*1j,-1:1:n*1j]
def noise(k):
 return np.asarray(Image.fromarray(r.normal(size=(k,k)).astype('float32')).resize((n,n),Image.Resampling.BICUBIC))
for k in range(16):
 u=x+.04*noise(8)+.012*noise(30);v=y+.05*noise(9)+.01*noise(36)
 val=np.zeros_like(u)
 def drop(a,b,rx,ry):
  np.maximum(val,1-((u-a)/rx)**2-((v-b)/ry)**2,out=val)
 if k%4==0:
  for i in range(14):drop(r.uniform(-.34,.31),r.uniform(-.31,.27),r.uniform(.12,.36),r.uniform(.11,.35))
 elif k%4==1:
  for i in range(34):
   b=r.normal(0,.14);drop(-.26+r.uniform(-.1,.42),b,r.uniform(.22,.6),r.uniform(.012,.036))
 elif k%4==2:
  for i in range(12):
   t=r.uniform(-.6,.6);rad=r.uniform(.027,.14);drop(t,.38*t+r.normal(0,.18),rad*1.14,rad)
 else:
  drop(-.2,.1,.23,.17)
  for i in range(34):
   t=r.uniform(-.48,.5);drop(t,math.sin(t*5)*.11+r.normal(0,.07),.13,.052)
 for i in range(94):
  a,b=r.normal(0,.36,2)
  if max(abs(a),abs(b))<.84:
   z=r.uniform(.005,.033);drop(a,b,z*1.15,z)
 grain=noise(512)
 tone=noise(12)*7+noise(43)*4+grain*5-17*(val<.45)
 coverage=np.clip(val*6+noise(110)*.07,0,1)*np.clip(val*40,0,1)*np.clip((.97-np.maximum(abs(x),abs(y)))*18,0,1)
 base=np.stack([76+tone,21+.38*tone,14+.27*tone,(223+grain*15)*coverage],axis=2)
 Image.fromarray(base.clip(0,255).astype('uint8')).save(dst/('trace%02d.webp'%k),quality=94)
# grain for oak rails, green enamel and ivory plastic
for nm,base in [('oak',[97,57,33]),('enamel',[68,83,78]),('stock',[215,202,166])]:
 z=noise(512)*4+noise(8)*4+noise(40)*2
 if nm=='oak':
  phase=(y+.01*noise(3)+.008*np.sin(7*x+y*4))*245
  z+=np.sin(phase)*5+np.sin(phase*.17)*7+np.sin(phase*1.4)*4
 else:z-=np.clip(noise(134)-2.38,0,2)*34
 Image.fromarray(np.clip(z[:,:,None]+np.array(base),0,255).astype('uint8')).save(dst/(nm+'.jpg'),quality=92)
print('unit textures ready')
