"""Rebuild the three existing ward beds. Godot +Y up, metres. Blender 5.3."""
from pathlib import Path
import runpy,bpy
from math import sin,cos,pi,exp
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
folder=Path(__file__).parent
ward=runpy.run_path(str(folder/'hospital_props.py'))
Prop=ward['Prop']

class Cot(Prop):
    def cover(self,x,z):
        rise=.0135*exp(-((z+.07)/.082)**2)
        tuck=.009*sin(x*26+sin(7*z))*exp(-((z+.14)/.23)**2)
        gather=(abs(x)/.46)**4*(.008*sin(z*31+x)+.006*cos(z*16+x*2))
        return .697+rise+tuck+gather+.003*sin(x*15+z*13)
    def quilt(self):
        # Continuous top, hanging selvage and recessed underside.
        rows=[]
        for j in range(25):
            z=-.165+j*.046
            row=[]
            for i in range(-10,11):
                x=i*.045
                h=self.cover(x,z)
                row.append(self.bm.verts.new((x,h,z)))
            for sign in (-1,1):
                for h,dx in [(.674,.461),(.641,.466),(.544+.013*sin(9*z),.469)]:
                    v=self.bm.verts.new((sign*(dx+.002*sin(17*z+sign)),h,z))
                    if sign<0:row.insert(0,v)
                    else:row.append(v)
            rows.append(row)
        rows=[ [self.bm.verts.new((v.co.x,min(.663,v.co.y-.003),v.co.z-.004)) for v in rows[0]] ]+rows+[
            [self.bm.verts.new((v.co.x,min(.665,v.co.y-.003),v.co.z+.005)) for v in rows[-1]]]
        for j in range(1,len(rows)):
            for i in range(1,len(rows[j])):
                face=self.bm.faces.new((rows[j-1][i-1],rows[j][i-1],rows[j][i],rows[j-1][i]))
                face.material_index=self._mi('sheet')
                face.smooth=True
        for z in [-.55,.25]:
            for h in [.66,.74]:
                self.cyl(.016,.022,(.49,h,z),'chrome',rot=(0,0,90),seg=12)
        for i in range(16):
            x=-.448+i*.056
            self.tube((x,self.cover(x,-.112)+.001,-.112),(x+.056,self.cover(x+.056,-.112)+.001,-.112),.0025,'mattress',seg=6)
    def box(self,size,pos,mat,rot=(0,0,0)):
        if mat=='sheet' and size[0]==.92:
            if size[2]==.9:self.quilt()
            return
        if mat=='sheet' and size[0]==.012:return
        super().box(size,pos,mat,rot)
        if mat=='mattress':
            w,h,d=size
            x,y,z=pos
            for sign in (-1,1):
                for trim in (-1,1):
                    self.tube((x+sign*(w*.5-.001),y+trim*(h*.5-.012),z-d*.5+.005),(x+sign*(w*.5-.001),y+trim*(h*.5-.012),z+d*.5-.005),.0032,'sheet',seg=8)
        elif mat=='metal_cream':
            for n in (-1,1):
                for b in (-1,1):self.cyl(.008,.028,(.39*n,pos[1]+b*(size[1]*.5-.036),pos[2]),'chrome',rot=(90,0,0),seg=10)
            if pos[2]>0:
                super().box((.178,.067,.008),(-.222,pos[1],pos[2]+.016),'dark_metal')
                super().box((.16,.052,.0015),(-.222,pos[1],pos[2]+.0206),'paper')
                self.tube((-.287,pos[1]+.011,pos[2]+.0216),(-.197,pos[1]+.011,pos[2]+.0216),.0014,'dark_metal',seg=6)
make=ward['bed']
make.__globals__['Prop']=Cot
for i,(name,linen,lump) in enumerate([('bed',True,False),('bed_bare',False,False),('bed_lump',True,True)]):
    cot=make(name,linen,lump)
    for x in [-.42,.42]:
        for z in [-.90,.90]:
            cot.cyl(.030,.042,(x,.121,z),"chrome",seg=12)
            cot.box((.023,.008,.047),(x,.078,z+.026),"dark_metal",rot=(14,0,0))
    cot.finish(bevel=.005,grid_pos=(i*2.15,0))
bpy.ops.wm.save_as_mainfile(filepath=str(folder/'Beds18.blend'),compress=True)
