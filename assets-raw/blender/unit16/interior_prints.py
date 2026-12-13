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
# Typeset a fictional county street survey and a woven, faded floor runner
im=Image.new("RGB",(1536,940),"#ded2af")
d=ImageDraw.Draw(im)
from random import Random
rr=Random(625)
for row in range(-2,17):
 for col in range(-2,18):
  x=col*104+row*14;y=row*78-col*14
  if 580<x<745:continue
  for i in range(5):
   for j in range(3):
    a=x+i*17+j*4;b=y+j*20-i*2.35
    if rr.random()<.84:d.polygon([(a,b),(a+15,b-2),(a+18,b+14),(a+3,b+16)],rr.choice(["#a99f87","#bcae91","#beab89","#9c9983"]))
  d.line([(x-7,y-4),(x+94,y-18)],"#928970",2)
  d.line([(x-7,y-4),(x+7,y+72)],"#928970",2)
river=[(665+60*math.sin(y*.009),y) for y in range(-30,975,5)]
d.line(river,"#6e776a",112);d.line(river,"#8dada5",101)
for j in range(5):
 pts=[(-20,j*195+101),(454,j*195+49),(883,j*195+115),(1560,j*195+37)]
 d.line(pts,"#796f58",21);d.line(pts,"#e8c68a",13)
for x,y,n in [(177,326,'OLD QUARTER'),(1002,230,'EAST WARD'),(908,610,'NORTH QUAY'),(319,675,'BLACKTHORN')]:
 d.text((x,y),n,fill='#3b372d',font=font(30,'CrimsonText-SemiBold'),stroke_width=3,stroke_fill='#e2d4b0')
for i in range(4):d.rectangle((i*6+5,i*6+5,1530-i*6,934-i*6),outline='#605642',width=3 if i==0 else 1)
d.rectangle((48,51,541,190),'#e1d3b1','#54412d',4)
d.text((71,66),'COUNTY SURVEY',font=font(64,'CrimsonText-SemiBold'),fill='#483c2b')
d.text((71,135),'FIELD INDEX     /     DISTRICT  04     ·     1986',font=font(21,'LiberationSans-Bold'),fill='#6e4236')
for x in [388,770,1150]:d.line([(x,0),(x,940)],'#bcac8d',5)
im.save(dst/'district.jpg',quality=91)
im=Image.new('RGB',(960,1536),'#713327')
d=ImageDraw.Draw(im)
def dia(x,y,s,c):
 d.polygon([(x,y-s),(x+s,y),(x,y+s),(x-s,y)],c)
for i in range(0,800,22):
 d.rectangle((i,i,959-i,1535-i),outline='#b2844a' if i%44 else '#222932',width=5)
 if i>=132:break
for row in range(45):
 for col in range(27):
  x=38+col*34;y=20+row*34
  if min(x,y,960-x,1536-y)<128:
   dia(x,y,15,'#2c3439');dia(x,y,10,'#b68451');dia(x,y,5,'#664232')
  elif (row+col)%2==0:
   dia(x,y,19,'#9b5335');dia(x,y,13,'#392c25');dia(x,y,8,'#b78950')
for y in [376,768,1160]:
 for s,col in zip([230,218,191,172,140,130,101,64,42,18],['#bc904e','#262931','#8c633e','#7c3722','#d39355','#272b30','#705036','#9a532f','#c89a59','#453428']):dia(480,y,s,col)
 for k in range(16):
  a=k*math.pi/8
  dia(480+int(93*math.cos(a)),y+int(93*math.sin(a)),12,'#bb9563')
arr=np.asarray(im,dtype='float32')
arr*=r.uniform(.74,1.22,(*arr.shape[:2],1))
arr[::2]*=.84
Image.fromarray(arr.clip(0,255).astype('uint8')).save(dst/'runner.jpg',quality=88)
