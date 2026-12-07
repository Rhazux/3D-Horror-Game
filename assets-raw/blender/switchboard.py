"""Generate the switchboard at its installed dimensions. Run with Blender in background mode."""
from math import cos, sin, tau
from pathlib import Path
import bpy

DEST = Path(__file__).resolve().parents[2] / "src/assets/models/switchboard.glb"
bpy.ops.wm.read_factory_settings(use_empty=True)
materials = {}

def material(name, colour, roughness, metallic=0):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*colour, 1)
    mat.use_nodes = True
    shader = mat.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = (*colour, 1)
    shader.inputs["Roughness"].default_value = roughness
    shader.inputs["Metallic"].default_value = metallic
    materials[name] = mat

material("walnut", (.13,.062,.032), .48)
material("dark_metal", (.055,.062,.057), .45, .35)
material("brass", (.48,.32,.115), .36, .86)
material("rubber", (.014,.016,.014), .65)
material("switchboard_ivory", (.66,.61,.48), .49)
material("switchboard_enamel", (.10,.19,.15), .42, .20)
material("switchboard_amber", (.56,.23,.033), .27)

def box(name, centre, size, surface, radius=.005):
    x,h,z = centre
    width,height,depth = size
    bpy.ops.mesh.primitive_cube_add(size=1, location=(x,-z,h))
    obj = bpy.context.object
    obj.name = name
    obj.dimensions = (width,depth,height)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.data.materials.append(materials[surface])
    if radius:
        bevel = obj.modifiers.new("Edge radius", "BEVEL")
        bevel.width = radius
        bevel.segments = 2
        bpy.ops.object.modifier_apply(modifier=bevel.name)
        normal = obj.modifiers.new("Face normals", "WEIGHTED_NORMAL")
        bpy.ops.object.modifier_apply(modifier=normal.name)

# A recessed foot rail and inset sliding service doors keep the front accessible.
box("Plinth", (0,.055,-.015), (1.49,.11,.44), "rubber", .009)
box("Cabinet", (0,.425,-.012), (1.57,.70,.47), "walnut", .012)
for x in [-.38,.38]:
    box("Service panel", (x,.43,.229), (.70,.59,.023), "switchboard_enamel")
    box("Recessed pull", (x+.27,.49,.247), (.064,.021,.014), "brass", .004)
box("Operator shelf", (0,.793,.02), (1.60,.052,.56), "walnut", .015)
box("Rack", (0,1.385,-.17), (1.56,1.14,.16), "walnut", .012)
for index in range(5):
    h = 1.04 + .18*index
    box("Replaceable jack strip", (0,h,-.078), (1.43,.148,.027), "dark_metal")
    box("Circuit schedule", (0,h+.047,-.060), (1.27,.016,.005), "switchboard_ivory", .001)
box("Indicator fascia", (0,1.87,-.077), (1.43,.105,.032), "switchboard_enamel")
for i in range(10):
    x = -.60+i*.133
    box("Call lamp window", (x,1.87,-.052), (.053,.026,.015), "switchboard_amber", .004)
    box("Cord key", (x,.835,.174), (.027,.043,.039), "switchboard_ivory", .004)

# Lathed socket bodies have a rolled rim, a recessed bore and a dark backing.
verts,faces,slots = [],[],[]
for row in range(5):
    for col in range(10):
        cx,cz = -.60 + .133*col, 1.04 + .18*row
        base = len(verts)
        for radius,depth in [(.023,-.067),(.023,-.048),(.016,-.046),(.013,-.064)]:
            for i in range(12):
                a=tau*i/12
                verts.append((cx+radius*cos(a),-depth,cz+radius*sin(a)))
        for ring in range(3):
            for i in range(12):
                a=base+ring*12+i
                b=base+ring*12+(i+1)%12
                faces.append((a,b,b+12,a+12))
                slots.append(0 if ring<2 else 1)
        faces.append(tuple(base+36+i for i in range(12)))
        slots.append(1)
mesh = bpy.data.meshes.new("Socket array")
mesh.from_pydata(verts,[],faces)
mesh.materials.append(materials["brass"])
mesh.materials.append(materials["rubber"])
for poly,slot in zip(mesh.polygons,slots):
    poly.material_index=slot
obj=bpy.data.objects.new("Patch jacks",mesh)
bpy.context.collection.objects.link(obj)
bpy.ops.object.select_all(action="SELECT")
bpy.context.view_layer.objects.active=obj
bpy.ops.object.join()
obj.name="Operations switchboard"
bpy.ops.export_scene.gltf(filepath=str(DEST),export_format="GLB",use_selection=True)
