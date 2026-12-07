"""Generate the leather glove and enamel torch at local metre scale (Blender 5.3).
Positive Y points along the torch; glTF converts it to Godot's negative Z.
"""
from pathlib import Path
import math
import bpy
from mathutils import Vector

dst=Path(__file__).resolve().parents[2]/"src/shelved/art/issued_torch.glb"
bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)

def material(name,color,rough,metal=0):
    m=bpy.data.materials.new(name);m.diffuse_color=(*color,1);m.use_nodes=True
    node=m.node_tree.nodes.get("Principled BSDF")
    for slot,val in [("Base Color",(*color,1)),("Roughness",rough),("Metallic",metal)]:
        node.inputs[slot].default_value=val
    return m

glove=material("Worn walnut leather",(.14,.077,.044),.67)
seam=material("Waxed welt thread",(.32,.23,.14),.77)
coat=material("County drill sleeve",(.074,.130,.115),.91)
cuff=material("Cuff edge",(.072,.081,.074),.81)
case=material("Blackened aluminium",(.044,.052,.050),.34,.73)
edge=material("Rubbed head rim",(.28,.29,.26),.31,.72)
rubber=material("Rubber switch",(.043,.047,.044),.84)
glass=material("Lens",(.49,.53,.44),.17,.25)

def sweep(name,points,radii,mat,sides=12):
    pts=[Vector(p) for p in points];verts=[];faces=[]
    for i,origin in enumerate(pts):
        tangent=(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]).normalized()
        axis=tangent.cross(Vector((1,0,0)))
        if axis.length<.15:axis=tangent.cross(Vector((0,0,1)))
        axis.normalize();second=tangent.cross(axis).normalized()
        a,b=radii[i] if isinstance(radii[i],tuple) else (radii[i],radii[i])
        for j in range(sides):
            ang=math.tau*j/sides
            verts.append(origin+a*math.cos(ang)*axis+b*math.sin(ang)*second)
        if i:
            for j in range(sides):
                v=(i-1)*sides+j;u=(i-1)*sides+(j+1)%sides
                faces.append((v,u,u+sides,v+sides))
    faces.append(tuple(reversed(range(sides))));faces.append(tuple(range(len(verts)-sides,len(verts))))
    mesh=bpy.data.meshes.new(name);mesh.from_pydata(verts,[],faces);mesh.update()
    obj=bpy.data.objects.new(name,mesh);bpy.context.collection.objects.link(obj)
    mesh.materials.append(mat)
    for face in mesh.polygons:face.use_smooth=True
    return obj

def tube(name,ys,rs,mat):
    return sweep(name,[(-.010,y,.041) for y in ys],rs,mat,32)

sweep("Drill sleeve",[(.035,-.106,-.065),(.027,-.048,-.038),(.018,.004,-.014),(.015,.039,.001)],[(.055,.052),(.056,.050),(.048,.043),(.043,.041)],coat,18)
sweep("Ribbed cuff",[(.019,.008,-.011),(.016,.040,-.001),(.016,.047,.001)],[(.049,.045),(.044,.043),(.043,.040)],cuff,18)
sweep("Palm",[(.017,.030,-.002),(.016,.047,.000),(.017,.077,.004),(.014,.110,.008),(.008,.139,.009)],[(.027,.034),(.035,.040),(.037,.045),(.033,.043),(.020,.030)],glove,18)
for i in range(4):
    y=.074+.020*i
    path=[(.032,y,.010),(.018,y+.002,-.002),(-.010,y+.005,-.001),(-.036,y+.005,.012),(-.047,y+.002,.034),(-.043,y-.002,.054),(-.030,y-.003,.062)]
    r=.010 if i<2 else .009
    sweep("Curled glove digit",path,[r*1.1,r*1.16,r*1.14,r*1.11,r,r*.79,r*.28],glove)
    sweep("Finger side welt",[(x-.001,yy+.008,z) for x,yy,z in path[1:-1]],[.0009]*5,seam,6)
thumb=sweep("Thumb_Pad",[(.038,.052,.012),(.048,.076,.025),(.045,.100,.060),(.023,.132,.076),(.002,.153,.075),(-.009,.160,.073)],[.017,.017,.016,.013,.011,.006],glove,14)
tube("Bakelite tail",[.025,.036,.048,.173,.188],[.022,.028,.030,.030,.032],case)
for i in range(6):tube("Grip ring",[.048+i*.020,.051+i*.020],[.031,.031],rubber)
tube("Reflector bell",[.180,.194,.215,.245,.261],[.031,.032,.043,.045,.045],case)
tube("Impact rim",[.251,.256,.267,.270],[.044,.047,.047,.043],edge)
tube("Glass lens",[.267,.270,.273],[.039,.039,.030],glass)
sweep("Switch",[( -.010,.146,.069),(-.010,.163,.072),(-.010,.174,.071)],[(.004,.012),(.005,.013),(.003,.010)],rubber,14)
bpy.ops.object.select_all(action="SELECT");thumb.select_set(False)
bpy.context.view_layer.objects.active=next(o for o in bpy.context.selected_objects if o!=thumb)
bpy.ops.object.join();bpy.context.object.name="Issued_torch_and_grip"
bpy.ops.object.select_all(action="SELECT")
bpy.ops.export_scene.gltf(filepath=str(dst),export_format="GLB",export_apply=True)
