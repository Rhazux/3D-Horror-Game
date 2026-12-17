"""Neutral examination photographs of the same meshes as in the field.
Run with Blender after traces19.py. Width 240 mm, baseline 50 mm."""
import bpy
import math
from pathlib import Path
from mathutils import Vector

OUT = Path(__file__).resolve().parents[2] / "src/assets/unit16"


def paint(name, rgb):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    shader = mat.node_tree.nodes["Principled BSDF"]
    shader.inputs['Base Color'].default_value = (*rgb,1.)
    shader.inputs['Roughness'].default_value = .84
    return mat


def block(x,y,z,w,h,d,m):
    bpy.ops.mesh.primitive_cube_add(size=1,location=(x,y,z))
    obj = bpy.context.object
    obj.dimensions = (w,h,d)
    obj.data.materials.append(m)


def photo(k):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(OUT/("trace19_%d.glb"%k)))
    obj=next(i for i in bpy.context.scene.objects if i.type=='MESH')
    # Resolve warp and weft in the examination photograph.
    mat=obj.data.materials[0]
    nodes=mat.node_tree.nodes
    links=mat.node_tree.links
    bs=next(n for n in nodes if n.type=='BSDF_PRINCIPLED')
    coord=nodes.new("ShaderNodeTexCoord")
    tex=nodes.new("ShaderNodeTexNoise")
    tex.inputs['Scale'].default_value=1380
    tex.inputs['Detail'].default_value=2.
    links.new(coord.outputs['Object'],tex.inputs['Vector'])
    bump=nodes.new("ShaderNodeBump")
    bump.inputs['Strength'].default_value=.53
    bump.inputs['Distance'].default_value=.00076
    links.new(tex.outputs['Fac'],bump.inputs['Height'])
    links.new(bump.outputs['Normal'],bs.inputs['Normal'])
    bounds = [obj.matrix_world @ Vector(x) for x in obj.bound_box]
    obj.location += Vector((-(min(q.x for q in bounds)+max(q.x for q in bounds))*.5,.007-(min(q.y for q in bounds)+max(q.y for q in bounds))*.5,0))
    dark=paint("Flocked card",(.037,.045,.042))
    ivory=paint("Scale",(.83,.779,.62))
    black=paint("Ink",(.014,.019,.016))
    block(0,0,-.001,.25,.16,.002,dark)
    block(-.081,-.057,.00048,.056,.010,.00086,ivory)
    for i in range(10):
        block(-.1035+.005*i,-.0558 if i%2 else -.05375,.00095,.005,.002,.00007,black)
    for i in range(51):
        length=.003 if i%10==0 else .002 if i%5==0 else .0012
        block(-.106+.001*i,-.061+length*.5,.00095,.00016,length,.00007,black)
    bpy.ops.object.text_add(location=(-.049,-.059,.00022))
    label=bpy.context.object
    label.data.body="50 mm"
    label.data.size=.005
    label.data.materials.append(ivory)
    sc=bpy.context.scene
    bpy.ops.object.camera_add(location=(0,0,.39))
    sc.camera=bpy.context.object
    sc.camera.data.type='ORTHO'
    sc.camera.data.ortho_scale=.24
    sc.camera.data.clip_start=.001
    for pos,power,size,tint in [((-.16,.16,.15),.88,.135,(1.,.90,.77)),((.145,-.028,.13),.38,.14,(.81,.93,1.))]:
        bpy.ops.object.light_add(type='AREA',location=pos)
        lamp=bpy.context.object
        lamp.rotation_euler=(-Vector(pos)).to_track_quat('-Z','Y').to_euler()
        lamp.data.energy=power
        lamp.data.size=size
        lamp.data.color=tint
    sc.render.engine='CYCLES'
    sc.cycles.samples=18
    sc.cycles.max_bounces=2
    sc.cycles.use_denoising=True
    sc.render.resolution_x=864
    sc.render.resolution_y=504
    sc.render.resolution_percentage=100
    sc.render.threads_mode='FIXED'
    sc.render.threads=4
    sc.render.image_settings.file_format='PNG'
    sc.render.image_settings.color_mode='RGB'
    sc.render.filepath=str(OUT/("trace19_sheet%d.png"%k))
    bpy.ops.render.render(write_still=True)


if __name__=="__main__":
    for index in range(6):
        photo(index)
