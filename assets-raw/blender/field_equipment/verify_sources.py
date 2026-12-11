"""Reopen both editable authoring files and verify packed art and nonstatic poses."""
import bpy,sys,json
from pathlib import Path
here=Path(__file__).parent
report={}
for fname in ['Field equipment.blend','Hand and sampling instruments.blend']:
 bpy.ops.wm.open_mainfile(filepath=str(here/fname))
 meshes=[o for o in bpy.data.objects if o.type=='MESH']
 images=[i for i in bpy.data.images if i.type=='IMAGE' and i.source=='FILE']
 assert meshes and all(i.packed_file for i in images),(fname,[i.name for i in images if not i.packed_file])
 row=dict(mesh_objects=len(meshes),editable_modifiers=sum(len(o.modifiers) for o in meshes),packed_images=len(images),uv_meshes=sum(bool(o.data.uv_layers) for o in meshes))
 if fname.startswith('Hand'):
  arm=next(o for o in bpy.data.objects if o.type=='ARMATURE')
  sk=next(o for o in meshes if any(m.type=='ARMATURE' for m in o.modifiers))
  assert len(sk.vertex_groups)==16 and len(arm.pose.bones)==16
  assert sk.data.uv_layers and all(v.groups for v in sk.data.vertices)
  clips=[a for a in bpy.data.actions if 'draw, grasp' in a.name]
  assert len(clips)==12
  for a in clips:
   arm.animation_data.action=a
   bpy.context.scene.frame_set(1);first=[b.rotation_quaternion.copy() for b in arm.pose.bones]
   bpy.context.scene.frame_set(25);assert sum(x.rotation_difference(y.rotation_quaternion).angle>.001 for x,y in zip(first,arm.pose.bones))>=14,a.name
  row.update(armature_bones=16,grip_actions=len(clips),weighted_vertices=len(sk.data.vertices),weight_groups=16)
 report[fname]=row
print(json.dumps(report))
if '--' in sys.argv:Path(sys.argv[-1]).write_text(json.dumps(report,indent=2),'utf8')
