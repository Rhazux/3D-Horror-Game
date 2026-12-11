"""Blender --background --python build_rig.py -- <MakeHuman source directory> <capture_rig output>"""
import sys,json,bpy
from pathlib import Path
from mathutils import Quaternion,Matrix,Vector
here=Path(__file__).parent
staging=Path(sys.argv[-1])
# Reuse the production topology and weights before applying subdivision.
base=(here.parent/'field_hand.py').read_text('utf8')
exec(compile(base[:base.index('bpy.ops.object.modifier_apply')],str(here.parent/'field_hand.py'),'exec'))
bpy.context.preferences.filepaths.save_version=0
for point in mesh.vertices:point.co*=.001
for face in mesh.polygons:face.use_smooth=True
for t in layer.data:
 u,vv=t.uv[:];px=u*2048;py=(1-vv)*2048
 if py>1024:px-=716;py-=1620
 else:px+=424;py-=258
 t.uv=(px/528,1-py/428)
mat=bpy.data.materials.new('Aksel skin and nails');mat.use_nodes=True
p=mat.node_tree.nodes.get('Principled BSDF');p.inputs['Roughness'].default_value=.49
p.inputs['Subsurface Weight'].default_value=.065
for key in ['diffuse','NRM','SPEC']:
 im=bpy.data.images.load(str(staging/(key+'.png')));im.name='Hand '+key
 if key!='diffuse':im.colorspace_settings.name='Non-Color'
 im.pack();im.filepath='//'+key+'.png';node=mat.node_tree.nodes.new('ShaderNodeTexImage');node.image=im
 if key=='NRM':
  conv=mat.node_tree.nodes.new('ShaderNodeNormalMap');conv.inputs['Strength'].default_value=.72;mat.node_tree.links.new(node.outputs['Color'],conv.inputs['Color']);mat.node_tree.links.new(conv.outputs['Normal'],p.inputs['Normal'])
 else:mat.node_tree.links.new(node.outputs['Color'],p.inputs['Base Color' if key=='diffuse' else 'Specular IOR Level'])
obj.data.materials.append(mat)
arm=bpy.data.armatures.new('16-bone hand');rig=bpy.data.objects.new('Hand armature',arm);bpy.context.collection.objects.link(rig)
bpy.context.view_layer.objects.active=rig;rig.select_set(True);bpy.ops.object.mode_set(mode='EDIT')
for i,name in enumerate(bones):
 b=arm.edit_bones.new(name);b.head=js[name][0]*.001;b.tail=js[name][1]*.001
 if i:b.parent=arm.edit_bones[bones[0 if i%3==1 else i-1]]
bpy.ops.object.mode_set(mode='OBJECT');obj.parent=rig
deform=obj.modifiers.new('Weighted anatomical joints','ARMATURE');deform.object=rig;obj.modifiers.move(1,0)
clips=json.loads((staging/'poses.json').read_text())
placements=json.loads((staging/'placement.json').read_text())
for name,frames in clips.items():
 a=bpy.data.actions.new(name+' | draw, grasp, work, release');rig.animation_data_create();rig.animation_data.action=a;a.use_fake_user=True
 for frame,row in enumerate(frames):
  world=Matrix(placements[name][frame][0])
  rig.location=world.translation;rig.rotation_mode='QUATERNION'
  turn=world.to_quaternion()
  if frame:turn.make_compatible(rig.rotation_quaternion)
  rig.rotation_quaternion=turn
  rig.keyframe_insert(data_path='location',frame=frame+1);rig.keyframe_insert(data_path='rotation_quaternion',frame=frame+1)
  for i,q in enumerate(row):
   bone=rig.pose.bones[bones[i]];basis=bone.bone.matrix_local.to_quaternion();bone.rotation_mode='QUATERNION'
   rot=basis.inverted() @ Quaternion(q) @ basis
   if frame:rot.make_compatible(bone.rotation_quaternion)
   bone.rotation_quaternion=rot;bone.keyframe_insert(data_path='rotation_quaternion',frame=frame+1,group=bone.name)
rig.animation_data.action=next(a for a in bpy.data.actions if a.name.startswith('sample'))
# Godot Y-up to Blender Z-up is handled by glTF import. The armature's
# anatomical edit space was kept numerically identical to the runtime mesh.
unconvert=Matrix.Rotation(-math.pi/2,4,'X')
for name in ['cuff','sample','print','tweezers','lift_tape','torch','camera','key','handset','folio','cassette','photo']:
 path=staging/(name+'.glb')
 if not path.exists():path=here.parents[2]/'src/assets/models/field_equipment'/(name+'.glb')
 bpy.ops.import_scene.gltf(filepath=str(path))
 new=list(bpy.context.selected_objects)
 group=bpy.data.collections.new(name+' | geometry');bpy.context.scene.collection.children.link(group)
 mount=bpy.data.objects.new(name+' | palm mount',None);group.objects.link(mount);mount.parent=rig
 for o in new:
  for col in list(o.users_collection):col.objects.unlink(o)
  group.objects.link(o)
 for o in new:
  if not o.parent:o.parent=mount
 if name=='cuff':
  mount.matrix_basis=unconvert
  cloth=bpy.data.materials.new('Woven field coat');cloth.diffuse_color=(.025,.027,.023,1);cloth.use_nodes=True
  bs=cloth.node_tree.nodes.get('Principled BSDF');bs.inputs['Base Color'].default_value=(.025,.027,.023,1);bs.inputs['Roughness'].default_value=.84
  for o in new:
   if o.type=='MESH':o.data.materials.clear();o.data.materials.append(cloth)
 else:
  group.hide_viewport=name!='sample';group.hide_render=name!='sample'
  mount.rotation_mode='QUATERNION'
  for frame,(_,handle) in enumerate(placements[name]):
   m=Matrix(handle) @ unconvert
   mount.location=m.translation
   q=m.to_quaternion()
   if frame:q.make_compatible(mount.rotation_quaternion)
   mount.rotation_quaternion=q
   mount.keyframe_insert(data_path='location',frame=frame+1);mount.keyframe_insert(data_path='rotation_quaternion',frame=frame+1)
  if mount.animation_data:mount.animation_data.action.name=name+' | tool seating'
bpy.context.scene.render.fps=30;bpy.context.scene.frame_start=1;bpy.context.scene.frame_end=61;bpy.context.scene.frame_set(23);bpy.context.scene.unit_settings.system='METRIC'
bpy.context.scene['source']='MakeHuman CC0 + Aksel by Mindfront CC0. Gameplay dimensions in metres. Pose keys sampled at 30 Hz.'
bpy.ops.wm.save_as_mainfile(filepath=str(here/'Hand and sampling instruments.blend'),compress=True)
