"""Print original office paperwork into a small, shared UV atlas. No external photos."""
from pathlib import Path
from PIL import Image,ImageFont,ImageDraw
from random import Random
root=Path(__file__).resolve().parents[3]/'src/assets'
rng=Random(1701)
regions=[
 ("ST. ANNE'S   /   INTERNAL",["Admissions","Clinical rounds","Clean linen","Outpatients","Theatre stores","Index by year","Transfer cart","Visiting hours"],["Desk","Record","Linen","Stores","Floor"],"173435","d7cfb4","8c392b"),
 ("GREYWICK   /   HOUSE",["Staff calls","Ticket returns","Changeovers","Members' preview","Return prints","Catalogue","Motor service","House plan"],["Stalls","Dress circle","Gallery","Matinee","Late house"],"2b1d1b","edcb9c","a64331"),
 ("NORTH QUAY   /   DISTRICT",["Night workers","Incoming bags","Shift book","Inland north","Registered","Returns","Bench tools","Collection vans"],["Harbour","West End","Old Square","East Bank","Mill Lane"],"202e40","e6d6ad","af4c2b"),
 ("BLACKTHORN   /   PARISH",["Sunday offices","Choir robes","Psalm settings","Votive fund","Sacristan","Parish register","Organ stops","Order of service"],["Matins","Holy day","Responses","Anthem","Evensong"],"372722","ddd0aa","7e302c")]
def font(name,size):return ImageFont.truetype(str(root/'fonts'/name),size)
caps=font('Anton-Regular.ttf',39);serif=font('CrimsonText-SemiBold.ttf',38)
mini=font("LiberationMono-Regular.ttf",14);body=font("LiberationSansNarrow-Bold.ttf",19)
out=Image.new("RGB",(2048,2048))
for i,(ref,titles,rows,a,b,c) in enumerate(regions):
 for j,title in enumerate(titles):
  image=Image.new('RGB',(512,256),'#'+b)
  ink,paper,accent='#'+a,'#'+b,'#'+c
  draw=ImageDraw.Draw(image)
  def line(x,y,x2,y2,colour=ink,width=1):draw.line((x,y,x2,y2),fill=colour,width=width)
  draw.rectangle((8,8,503,247),outline=ink,width=2)
  draw.rectangle((14,14,497,49),fill=ink)
  draw.text((26,23),ref,font=mini,fill=paper)
  draw.text((414,23),'%02d / 9%d'%(j+1,1+j%4),font=mini,fill=paper)
  draw.text((28,51),title.upper(),font=serif if i==3 else caps,fill=ink)
  line(28,108,481,108,accent,3)
  for k in range(4):
   y=118+k*28
   draw.text((30,y),rows[(j+k)%5],font=body,fill=ink)
   if i==3:
    for l in range(5):line(184,y+l*4+3,471,y+l*4+3,ink)
    for m in range(11):
     x=193+25*m;z=y+5+rng.randint(0,6)*2
     draw.ellipse((x,z,x+7,z+5),fill=ink);line(x+7,z+2,x+7,z-8)
   elif i==1 and j in [1,3,7]:
    for k2 in range(18):
     x=173+k2*17+10*(k2//6)
     draw.rectangle((x,y+5,x+9,y+16),fill=accent if rng.random()<.42 else ink)
   else:
    for k2 in range(3):
     x=160+k2*103
     line(x,y,x,y+25)
     draw.text((x+14,y+3),'%02d   %03d'%(rng.randrange(10,95),rng.randrange(120,978)),font=mini,fill=ink)
    line(28,y+23,481,y+23)
  for _ in range(710):
   x=rng.randrange(512);y=rng.randrange(256)
   pix=image.getpixel((x,y));draw.point((x,y),tuple(int(ch*.78) for ch in pix))
  out.paste(image,(j%4*512,(2*i+j//4)*256))
out.save(root/'unit16/notice17.png',compress_level=8)
# Every route gets its own printed insert. One opaque surface for all 18.
routes=["Anchor Rd","Mill Lane","High St","The Quay","Church St","Hill Rise","West Bank","Manor Rd","Queens Rd","South End","Ferry St","Main Yard","East Bank","North Ave","Cliff Rd","Bridge St","Old Port","Return"]
slips=Image.new("RGB",(1024,512),"#dbceab")
d=ImageDraw.Draw(slips)
stencil=font('LiberationSansNarrow-Bold.ttf',34)
for i,title in enumerate(routes):
 x=i%4*256+128;y=i//4*96+48
 d.text((x,y),title.upper(),font=stencil,anchor='mm',fill='#221914')
slips.save(root/'unit16/slots17.png')
