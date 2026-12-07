"""Blender 5.3. District working surfaces built in metres with bevelled edges."""
from pathlib import Path
import math
import bpy

dest = Path(__file__).resolve().parents[2] / "src/shelved/art"
materials = {}
def mat(name, rgb, rough, metallic=0):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*rgb, 1)
    m.use_nodes = True
    b = m.node_tree.nodes.get("Principled BSDF")
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metallic
    materials[name] = m
mat("Oak", (.23,.12,.064), .49)
mat("Green enamel", (.11,.23,.20), .33, .28)
mat("Gunmetal", (.085,.10,.10), .30, .65)
mat("Brass", (.52,.36,.15), .29, .72)
mat("Ivory card", (.73,.67,.49), .87)
mat("Blue linen", (.10,.19,.24), .91)
mat("Strap leather", (.24,.095,.044), .55)

def box(name, pos, size, material):
    bpy.ops.mesh.primitive_cube_add(size=1, location=pos)
    o=bpy.context.object
    o.name=name
    o.dimensions=size
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    o.data.materials.append(materials[material])
    m=o.modifiers.new("Edge radius","BEVEL")
    m.width=min(.012,min(size)/5);m.segments=2
    o.modifiers.new("Broad faces","WEIGHTED_NORMAL")
    return o

def disc(name,pos,radius,length,material,angle=(0,0,0)):
    bpy.ops.mesh.primitive_cylinder_add(vertices=32,radius=radius,depth=length,location=pos,rotation=angle)
    o=bpy.context.object;o.name=name;o.data.materials.append(materials[material]);return o

def bench():
    box("Writing shelf",(0,0,.85),(1.24,.68,.075),"Oak")
    for x in [-.53,.53]:
        box("Cabinet side",(x,.035,.42),(.07,.53,.80),"Green enamel")
    box("Toe rail",(0,.22,.11),(1.02,.08,.08),"Gunmetal")
def surface(kind):
    bench()
    if kind=="exchange_tray":
        box("Panel backing",(0,.27,1.04),(1.15,.095,.37),"Green enamel")
        for i in range(8):
            disc("Extension socket",(-.45+.127*i,.211,1.10),.026,.018,"Brass",(math.pi/2,0,0))
            box("Extension legend",(-.45+.127*i,.207,.995),(.074,.006,.035),"Ivory card")
        box("Lead tray",(-.39,-.06,.91),(.24,.38,.04),"Blue linen")
    elif kind=="vestry_press":
        box("Parish drawers",(0,.08,.48),(1.03,.47,.70),"Oak")
        for i in range(3):
            box("Drawer lip",(0,-.17,.23+i*.225),(.95,.038,.186),"Oak")
            box("Recessed label frame",(0,-.197,.23+i*.225),(.17,.019,.058),"Brass")
        for i in range(5):
            box("Bound register",(-.47+i*.057,.13,1.045),(.049,.22,.30-i*.008),"Blue linen" if i%2 else "Strap leather")
        box("Photo envelope",(.38,.09,.897),(.22,.31,.012),"Ivory card")
    elif kind=="ramp_scale":
        box("Scale foot",(.32,.08,.93),(.43,.34,.075),"Gunmetal")
        box("Enamel column",(.32,.17,1.07),(.09,.09,.23),"Green enamel")
        disc("Dial case",(.32,.125,1.22),.106,.054,"Gunmetal",(math.pi/2,0,0))
        disc("Dial face",(.32,.088,1.22),.093,.012,"Ivory card",(math.pi/2,0,0))
        needle=box("Pointer",(.325,.078,1.245),(.009,.006,.077),"Gunmetal");needle.rotation_euler.y=.37
        box("Weighing plate",(.30,-.10,.99),(.42,.27,.028),"Brass")
        for i in range(3):box("Tied packet",(-.43,.10,.915+i*.037),(.21,.17,.036),"Ivory card")
    elif kind=="gauge_stand":
        box("Recorder housing",(.32,.16,1.04),(.43,.19,.31),"Green enamel")
        for x in [.24,.42]:
            disc("Brass gauge rim",(x,.053,1.05),.074,.020,"Brass",(math.pi/2,0,0))
            disc("Gauge dial",(x,.039,1.05),.065,.009,"Ivory card",(math.pi/2,0,0))
            box("Gauge needle",(x,.029,1.07),(.007,.005,.044),"Gunmetal")
        box("Chart clip",(-.34,.16,.90),(.32,.085,.025),"Brass")
    else:
        for x in [-.42,.42]:
            box("Rewinder post",(x,.17,1.03),(.05,.07,.29),"Gunmetal")
            disc("Spool",(x,.15,1.18),.111,.08,"Gunmetal",(math.pi/2,0,0))
            disc("Hub",(x,.09,1.18),.035,.035,"Brass",(math.pi/2,0,0))
        box("Splicing bed",(0,.06,.91),(.27,.16,.035),"Brass")

for kind in ["exchange_tray","vestry_press","ramp_scale","gauge_stand","splicing_bench"]:
    bpy.ops.object.select_all(action="SELECT");bpy.ops.object.delete(use_global=False)
    surface(kind)
    bpy.ops.object.select_all(action="SELECT")
    bpy.context.view_layer.objects.active=bpy.context.selected_objects[0]
    bpy.ops.object.convert(target="MESH")
    bpy.ops.object.join()
    bpy.ops.object.origin_set(type="ORIGIN_CURSOR")
    bpy.ops.export_scene.gltf(filepath=str(dest/(kind+".glb")),export_format="GLB",export_apply=True)
