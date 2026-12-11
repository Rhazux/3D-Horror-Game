"""Blender --background --factory-startup --python glove_bake.py -- <scratch>"""
import sys, json, bpy, bmesh
from pathlib import Path
folder=Path(sys.argv[-1])
for name in ('print','sample','lift_tape','tweezers'):
    vertices,indices=json.loads((folder/(name+'.json')).read_text())
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(vertices,[],[indices[i:i+3] for i in range(0,len(indices),3)])
    ob=bpy.data.objects.new('Nitrile',mesh)
    bpy.context.scene.collection.objects.link(ob)
    bpy.context.view_layer.objects.active=ob
    bm=bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.holes_fill(bm,edges=[e for e in bm.edges if e.is_boundary], sides=0)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bm.to_mesh(mesh)
    bm.free()
    mesh.remesh_voxel_size=.66
    mesh.use_remesh_preserve_volume=True
    bpy.ops.object.voxel_remesh()
    for typ,props in [('SMOOTH',dict(factor=.82,iterations=14)),('DECIMATE',dict(ratio=min(1,14500/len(mesh.polygons)))),('TRIANGULATE',{})]:
        mod=ob.modifiers.new(typ,typ)
        for key,value in props.items():setattr(mod,key,value)
        bpy.ops.object.modifier_apply(modifier=mod.name)
        mesh=ob.data
    print(name,len(mesh.vertices),len(mesh.polygons),flush=True)
    (folder/(name+'.baked')).write_text(json.dumps([[list(v.co) for v in mesh.vertices],[list(v.normal) for v in mesh.vertices],[i for face in mesh.polygons for i in reversed(face.vertices[:])]]))
