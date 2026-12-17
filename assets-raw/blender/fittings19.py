"""Field 09, 6 additional transfer exhibits. Run from Blender with --background
--factory-startup --python fittings19.py. Source units are metres."""
import sys
import math
from pathlib import Path
from mathutils import Vector
sys.path.insert(0,str(Path(__file__).parent))
import traces19 as geo
from examination19 import photo
from traces19 import TAU, sin, cos, point, loft, thread

brass=(.37,.223,.071)
nickel=(.37,.389,.395)
ivory=(.61,.53,.382)
rubber=(.032,.024,.021)


def ring(x,y,z,a,b,r,c,loops=36):
    thread([(x+a*cos(TAU*j/loops),y+b*sin(TAU*j/loops),z+.00036*cos(TAU*j/loops))
            for j in range(loops+1)],r,c,8,False)


def tab(x,y,z,a,b,c,rot=0):
    loops=[]
    for h,m,v in [(0,.94,.46),(.0006,1,.75),(.0018,1,.9),(.0024,.78,1.3),(.0024,.01,.95)]:
        row=[]
        for i in range(16):
            p=TAU*i/16
            u=a*m*math.copysign(abs(cos(p))**.45,cos(p))
            w=b*m*math.copysign(abs(sin(p))**.45,sin(p))
            row.append(point((x+u*cos(rot)-w*sin(rot),y+u*sin(rot)+w*cos(rot),z+h),c,v))
        loops.append(row+row[:1])
    loft(loops)


def web(index,dyed,rng):
    # A bent woven band with turned edges, two rows of saddle stitching,
    # physical thickness, ragged tear and loose warp ends.
    length,width,bend,height,peak=[
        (.132,.031,.009,.006,.56),(.085,.044,-.007,.014,.19),(.15,.025,.013,.008,.6),
        (.110,.017,-.018,.006,.58),(.135,.038,.007,.004,.52),(.106,.048,.009,.005,.42)][index]
    rip=[rng.uniform(-.031,.055)+.055*cos(i*.23+index) for i in range(21)]
    def f(t,v,h=0):
        x=(t-.5+rip[round((v+1)*10)]*t**8)*length
        y=v*.5*width*(1-.13*t**4)+bend*sin(t*4.5)
        z=.00138+height*math.exp(-((t-peak)/.12)**2)+.00036*cos(t*13+2*v)+.00062*v**4
        return Vector((x,y,z+h))
    lines=[]
    for i in range(21):
        row=[]
        for j in range(57):
            col=dyed
            if (index==2 and i in (3,4,16,17)) or (index==5 and i in (1,2,18,19)):col=ivory
            if index==4 and i in (5,6):col=(.24,.08,.019)
            color=(.71+.20*((j+i)%2)+rng.uniform(-.078,.075))*(.47 if i in (0,20) else 1)
            row.append(point(f(j/56,i/10-1),col,color))
        lines.append(row)
    loft(lines)
    for edge in (lines[0],lines[-1],[r[0] for r in lines],[r[-1] for r in lines]):
        loft((edge,[point(Vector(geo.verts[i])-Vector((0,0,.00081)),dyed,.45) for i in edge]))
    for side in (-.81,.81):
        for j in range(23):
            thread([f((j+.25+.59*k/3)/24,side,.00049) for k in range(4)],.00034,ivory)
    for j in range(28):
        p=f(1,rng.uniform(-1,1))
        length_f=rng.uniform(.004,.020)
        spread=rng.uniform(-.011,.011)
        thread([(p.x+length_f*k/8,p.y+spread*k/8+.0009*sin(j+k),max(.00038,p.z*(1-k/11)+.0006*sin(k))) for k in range(9)],
               rng.uniform(.00021,.00041),ivory if j%7==0 else dyed)
    return f


def fragment(kind,rng):
    i=kind-6
    f=web(i,[(.048,.065,.078),(.285,.088,.026),(.03,.135,.091),(.196,.054,.03),(.4,.324,.19),(.17,.043,.058)][i],rng)
    if i==0:
        for j in range(27):
            x,y,z=f((j+1)/29,-.48,.0003)
            if j not in (7,8,17):
                tab(x,y,z,.00192,.0033,brass,-.1)
            else:
                thread([f((j+1)/29+.023*k/10,-.44-.4*k/10,.00088) for k in range(11)],.0005,ivory)
        x,y,z=f(.31,-.42,.0008)
        tab(x,y,z,.007,.006,brass)
        ring(x-.010,y+.004,z+.0034,.012,.003,.0013,brass)
    elif i==1:
        x,y,z=f(.005,0)
        ring(x-.004,y,.003,.016,.018,.0027,brass)
        for t in (.37,.48):
            x,y,z=f(t,0,.0005)
            ring(x,y,z+.0008,.0032,.0032,.0012,brass)
            tab(x,y,z,.0026,.0026,brass)
    elif i==2:
        x,y,z=f(.41,0)
        path=[(x+u,y+v,.0036) for u,v in [(-.013,-.012),(-.012,-.015),(.012,-.015),(.013,-.012),(.013,.012),(.012,.015),(-.012,.015),(-.013,.012),(-.013,-.012)]]
        thread(path,.0022,nickel,8,False)
        thread([(x,y-.015,.004),(x,y+.015,.004)],.0019,nickel,8,False)
        for j in range(6):
            thread([f(.63+.27*k/15,.27+.16*cos(j+k*.18),.00094+.000075*j) for k in range(16)],.0004,ivory)
    elif i==3:
        # A two-colour braid snaking across its torn keeper.
        def pos(t):return Vector((-.081+.146*t,.019*cos(7*t)+.002,.0028+.0037*math.exp(-((t-.3)/.1)**2)))
        for j in range(6):
            path=[]
            for k in range(103):
                t=k/102
                phase=TAU*(11*t+j/6)
                path.append(pos(t)+Vector((0,.00161*cos(phase),.00161*sin(phase))))
            thread(path,.00107,ivory if j%3 else rubber,5,False)
        thread([(-.097,.021,.003),(-.081,.021,.003)],.00285,nickel,12,False)
        for j in range(7):
            p=pos(1)
            thread([(p.x+.019*k/10,p.y+.002*(j-3)*k/10+.001*sin(k+j),p.z-.00016*k) for k in range(11)],.00052,ivory)
    elif i==4:
        for t in (.12,.34,.58):
            x,y,z=f(t,.18,.00095)
            tab(x,y,z-.00155,.0039,.0039,rubber)
            ring(x,y,z+.00057,.0053,.0053,.00179,brass)
        x,y,z=f(.34,.18,.003)
        thread([(x-.04*k/24,y+.029*k/24+.002*sin(k/5),max(.001,z+.004*sin(k/6))) for k in range(25)],.0011,(.055,.084,.093),6,False)
    else:
        x,y,z=f(.46,.22,.0016)
        ring(x-.021,y,.008,.0038,.0038,.00088,nickel)
        thread([(x-.021,y-.004,.008),(x+.022,y-.004,.008),(x+.024,y-.002,.008),(x+.023,y+.001,.008)],.00091,nickel,8,False)
        thread([(x-.021,y+.004,.008),(x+.023,y+.004,.008)],.00068,nickel,8,False)
        tab(x+.022,y+.001,.007,.004,.005,nickel)
        for j in range(3):
            thread([f(.13+.7*k/34,.04+.24*sin(j+k*.14),.0013+.00026*j) for k in range(35)],.00028,(.04,.021,.012))


if __name__=="__main__":
    geo.fragment=fragment
    for k in range(6,12):
        geo.export(k)
        photo(k)
