"""Blender background --python build_equipment.py -- path/to/game/src/assets/models/field_equipment"""
import bpy, math, sys
from pathlib import Path
from mathutils import Vector
from math import sin,cos,pi
out=Path(sys.argv[-1]);out.mkdir(exist_ok=True,parents=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
def mat(name,rgb,metal,rough):
 m=bpy.data.materials.new(name);m.diffuse_color=(*rgb,1);m.use_nodes=True
 p=m.node_tree.nodes.get('Principled BSDF');p.inputs['Base Color'].default_value=(*rgb,1);p.inputs['Metallic'].default_value=metal;p.inputs['Roughness'].default_value=rough
 return m
alloy=mat('Graphite anodised aluminium',(.039,.046,.048),.81,.34);edge=mat('Exposed machined bevel',(.19,.20,.19),.87,.29);steel=mat('Brushed stainless steel',(.37,.40,.41),.92,.29);rub=mat('Moulded rubber',(.022,.026,.025),.02,.76);cream=mat('Ivory enamel',(.49,.46,.36),.24,.49);dark=mat('Dark glass',(.009,.027,.022),.41,.2);ink=mat('Screen printed ivory',(.76,.73,.60),0,.67);green=mat('Power indicator',(.17,.61,.26),.05,.26);brass=mat('Cut brass',(.51,.32,.115),.83,.34);paper=mat('Uncoated ivory paper',(.72,.67,.53),0,.87)
# Physical surfaces from the same material library as the hospital fittings.
tex=out.parents[1]/'textures'
def texture(material,path,pin):
 image=bpy.data.images.load(str(path),check_existing=True)
 if pin!='Base Color':image.colorspace_settings.name='Non-Color'
 image.pack()
 node=material.node_tree.nodes.new('ShaderNodeTexImage');node.image=image
 target=material.node_tree.nodes.get('Principled BSDF')
 if pin=='Normal':
  normal=material.node_tree.nodes.new('ShaderNodeNormalMap');normal.inputs['Strength'].default_value=.31
  material.node_tree.links.new(node.outputs['Color'],normal.inputs['Color'])
  material.node_tree.links.new(normal.outputs['Normal'],target.inputs['Normal'])
 else:material.node_tree.links.new(node.outputs['Color'],target.inputs[pin])
for suffix,port in [('albedo','Base Color'),('normal','Normal'),('rough','Roughness')]:
 texture(cream,tex/('metal_cream_'+suffix+'.png'),port)
for surface in [alloy,rub,steel]:texture(surface,tex/'metal_white_normal.png','Normal')
def place(n,xyz,material):
 o=bpy.context.object;o.name=n;o.location=(xyz[0],-xyz[2],xyz[1]);o.data.materials.append(material);parts.append(o);return o
def finish(o,b):
 if b:
  mod=o.modifiers.new('Machined corner radius','BEVEL');mod.width=b;mod.segments=1 if b<.00031 else (2 if b<.00061 else 3)
  n=o.modifiers.new('Weighted corner normals','WEIGHTED_NORMAL');n.keep_sharp=True
 return o
def box(n,x,y,z,w,h,d,m,b=.0006):
 bpy.ops.mesh.primitive_cube_add(size=1);o=place(n,(x,y,z),m);o.dimensions=(w,d,h);bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);return finish(o,min(b,w*.35,h*.35,d*.35))
def cyl(n,x,y,z,r,length,m,front=False,seg=40):
 bpy.ops.mesh.primitive_cylinder_add(vertices=seg,radius=r,depth=length);o=place(n,(x,y,z),m)
 if front:o.rotation_euler.x=pi/2
 for p in o.data.polygons:p.use_smooth=len(p.vertices)==4
 return finish(o,min(.00045,r*.07,length*.15))
def screw(x,y,z):
 cyl('Captive fastener',x,y,z,.0031,.0013,steel,True,20)
 box('Drive recess',x,y,z+.00072,.0038,.00065,.00018,rub,.00012)
def start(n):
 global parts,kind
 kind=n;parts=[]
def finish_asset():
 group=bpy.data.collections.new(kind);bpy.context.scene.collection.children.link(group)
 for o in parts:
  for col in list(o.users_collection):col.objects.unlink(o)
  group.objects.link(o)
 bpy.ops.object.select_all(action='DESELECT')
 for o in parts:o.select_set(True)
 bpy.context.view_layer.objects.active=parts[0]
 # Apply bevels on a disposable joined export, preserving editable parts and modifiers.
 duplicates=[]
 for o in parts:
  d=o.copy();d.data=o.data.copy();group.objects.link(d);duplicates.append(d)
 bpy.ops.object.select_all(action='DESELECT')
 for d in duplicates:d.select_set(True)
 bpy.context.view_layer.objects.active=duplicates[0]
 bpy.ops.object.convert(target='MESH');bpy.ops.object.join()
 baked=bpy.context.object;baked.name=kind+' assembly'
 bpy.ops.export_scene.gltf(filepath=str(out/(kind+'.glb')),export_format='GLB',use_selection=True,export_apply=True,export_yup=True,export_cameras=False,export_lights=False)
 bpy.data.objects.remove(baked,do_unlink=True)
 # Editing layout. The GLB origin remains the working pivot.
 for o in parts:o.location.x+=len(bpy.data.collections)*.47
def chassis(recorder=False):
 w,h=(.394,.223);z=.016
 box('Die cast rear case',0,0,-.004,w,h,.029,alloy,.009)
 box('Continuous elastomer gasket',0,0,.0116,w-.005,h-.005,.0035,rub,.0015)
 box('Optical window',0,0,.0145,w*.736,h*.77,.002,dark)
 for side in (-1,1):
  box('Enamel side bezel',side*.157,0,z,.029,h-.015,.006,cream,.003)
  box('Side bumper',side*.187,0,z,.017,h-.007,.014,alloy,.005)
  # Separate rolled edge and moulded gasket, clear of the glass.
  box('Grip inlay',side*.17,0,.019,.004,.208,.004,rub,.001)
  box('Reveal',side*.144,0,.01935,.0016,.171,.0014,edge,.00045)
  for end in (-1,1):
   box('Corner reinforcement',side*.180,end*.092,.021,.028,.030,.0067,alloy,.003)
   cyl('Isolating washer',side*.178,end*.092,.02458,.006,.00056,rub,True,16)
   cyl('Countersink',side*.178,end*.092,.02496,.0044,.00038,edge,True,20)
   screw(side*.178,end*.092,.02566)
   box('Corner end armour',side*.181,end*.106,.016,.026,.008,.013,rub,.003)
   box('Wear strip',side*.193,end*.097,.016,.005,.021,.01,edge,.001)
  box('Textured palm grip',side*.178,-.006,.022,.021,.132,.013,rub,.004)
  for j in range(26):
   for sign in (-1,1):
    rib=box('Moulded grip rib',side*.178+sign*.004,-.062+j*.00465,.02858,.0083,.0012,.00052,rub,.00015)
    rib.rotation_euler.y=sign*.23
 for side in (-1,1):
  box('Enamel cross rail',0,side*.094,z,.299,.022,.006,cream,.002)
  for x in [-.124,.124]:screw(x,side*.099,.0194)
  box('Inner gasket lip',0,side*.086,.0182,.291,.002,.002,rub)
 for i in range(13):box('Cooling slot',(i-6)*.0032,.102,.0194,.0016,.0045,.00055,rub)
 for x in (-.084,.084):
  box('Hinge bracket',x,.105,.017,.036,.009,.012,alloy,.002)
  for part in range(-2,3):
   cap=cyl('Hinge barrel',x+part*.0065,.105,.023,.0039,.0061,alloy if part%2 else edge,seg=16)
   cap.rotation_euler.y=pi/2
 for y in [-.106,.108]:
  box('Buffer seal',0,y,.014,.327,.005,.003,rub,.001)
 for i in range(-5,6):box('Speaker vent',i*.005,-.106,.016,.0031,.002,.00142,alloy,.0006)
 box('Lamp bezel',.118,-.095,.01927,.0076,.0048,.00044,rub,.0001)
 box('Status lamp',.118,-.095,.0196,.0041,.002,.0008,green)
 if recorder:
  for i in (-1,1):
   cyl('Spool bezel',i*.151,.049,.021,.011,.003,alloy,True)
   cyl('Spool hub',i*.151,.049,.024,.005,.003,steel,True)
  for i in range(5):box('Transport key',-.065+i*.014,-.094,.021,.010,.005,.003,alloy,.001)
start('ls3');chassis();finish_asset()
start('ap2');chassis(True);finish_asset()
start('torch')
# Keep the instrument pivot at the hand, with the switch under the thumb.
cyl('Sealed battery tube',0,0,0,.016,.104,alloy,seg=64)
for i in range(19):cyl('Grip rings',0,-.044+i*.0037,0,.0171,.00235,rub,seg=56)
cyl('Tail gasket',0,-.049,0,.01655,.002,rub)
cyl('Recessed tail cap',0,-.053,0,.0174,.006,alloy,seg=56)
cyl('Tail lip',0,-.0562,0,.0148,.001,edge)
cyl('Tail insert',0,-.057,0,.013,.0011,rub)
for side in [-1,1]:
 for j in range(3):cyl('Grip datum',0,side*(.049+j*.0015),0,.01701,.0007,edge,seg=40)
cyl('Switch collar',0,.036,0,.0167,.020,alloy,seg=64)
cyl('Switch rim',0,.036,.016,.0068,.0023,edge,True)
cyl('Side switch',0,.036,.0174,.0058,.0018,rub,True)
cyl('Optical sleeve',0,.070,0,.018,.048,alloy,seg=64)
cyl('Brass index band',0,.0525,0,.0183,.00135,brass,seg=56)
for i in range(5):cyl('Heat sink',0,.060+i*.004,0,.0195+i*.00042,.0024,alloy,seg=64)
cyl('Head gasket',0,.080,0,.0206,.0023,rub)
cyl('Optical head',0,.092,0,.0224,.022,alloy,seg=64)
for i in range(16):
 a=i*pi/8
 o=box('Flute',.0224*sin(a),.092,.0224*cos(a),.0024,.015,.00135,rub,.0004)
 o.rotation_euler.z=a
cyl('Machined lip',0,.103,0,.0226,.0021,edge,seg=64)
cyl('Reflector well',0,.1042,0,.020,.0016,steel,seg=56)
cyl('Lens',0,.1053,0,.017,.0007,dark,seg=64)
finish_asset()
start('camera')
box('Camera chassis',-.037,0,0,.126,.074,.034,alloy,.005)
box('Leatherette grip',.011,0,.002,.033,.072,.036,rub,.005)
box('Film door surround',-.046,-.002,.0174,.102,.060,.0019,edge,.001)
box('Hinged film door',-.046,-.002,.0190,.099,.057,.0023,rub,.001)
for i in [-1,1]:
 box('Steel top and base cap',-.037,i*.033,0,.124,.006,.034,edge,.0014)
box('Finder housing',-.046,.031,0,.046,.017,.031,alloy,.004)
box('Rubber eyecup',-.046,.028,.018,.033,.019,.0058,rub,.0025)
box('Eyepiece retaining ring',-.046,.028,.0213,.023,.013,.0011,edge)
box('Viewfinder glass',-.046,.028,.0220,.019,.009,.0012,dark)
box('Film memo holder',-.051,-.002,.0209,.034,.027,.0015,alloy,.0008)
box('Film speed memo',-.051,-.002,.0219,.028,.021,.0006,paper)
for i,w in enumerate([.019,.011,.016]):
 box('Printed film memo',-.052,-.0005-i*.004,.0223,w,.001,.00018,alloy,.00008)
for x in [-.084,-.009]:cyl('Milled film dial',x,.040,0,.0105,.0067,alloy)
box('Advance lever',-.009,.044,-.001,.031,.003,.006,steel,.001)
cyl('Lens mount',-.047,.001,-.017,.026,.008,steel,True)
cyl('Lens barrel',-.047,.001,-.032,.024,.030,alloy,True)
for i in range(6):cyl('Focus ring',-.047,.001,-.021-i*.0048,.025,.002,rub,True)
cyl('Lens front ring',-.047,.001,-.0475,.024,.002,edge,True);cyl('Lens coating',-.047,.001,-.049,.020,.0015,dark,True)
for x in [-.084,-.014]:
 cyl('Control base',x,.04,0,.009,.005,alloy,seg=20)
 cyl('Speed selector',x,.043,0,.008,.002,edge,seg=20)
 for n in range(12):
  a=n*pi/6
  box('Index',x+.0064*cos(a),.0442,.0064*sin(a),.00065,.00033,.00065,ink)
cyl('Shutter release',.005,.039,0,.005,.004,steel)
for y in [-.024,.018]:screw(-.090,y,.020)
finish_asset()
start('key')
# A continuous annulus keeps the bow hole open along the entire depth.
bpy.ops.mesh.primitive_torus_add(major_radius=.010,minor_radius=.0022,major_segments=40,minor_segments=12);o=place('Forged key bow',(0,-.009,0),brass);o.rotation_euler.x=pi/2
cyl('Neck collar',0,.006,0,.0036,.003,brass,seg=18)
box('Key shaft',0,.021,0,.005,.044,.003,brass)
for k,h in enumerate([.003,.005,.002,.006]):box('Cut ward',.002+h*.5,.030+k*.0034,0,h,.003,.0029,brass)
finish_asset()
start('cassette')
box('Cassette shell',0,.021,0,.100,.064,.011,rub,.002)
for side in [-1,1]:cyl('Guide aperture',side*.026,-.004,.0058,.0022,.00045,dark,True,18)
box('Inspection window',0,.018,.00595,.016,.005,.0006,dark)
box('Printed label',0,.030,.006,.082,.026,.00048,paper)
for side in [-1,1]:
 cyl('Reel bearing',side*.020,.027,.0065,.008,.002,cream,True)
 cyl('Drive aperture',side*.020,.027,.0077,.005,.0008,alloy,True)
 for j in range(6):
  a=j*pi/3;box('Drive spline',side*.020+.004*cos(a),.027+.004*sin(a),.0082,.0015,.0015,.001,cream)
for x in [-.044,.044]:
 for y in [-.005,.048]:screw(x,y,.006)
finish_asset()
start('folio')
box('Board back',0,.057,0,.144,.194,.0025,alloy,.001)
for i in range(5):box('Sheet',.00021*sin(i),.057+.00031*cos(i),.00155+i*.00028,.139,.188,.00021,paper,.00004)
box('Folded tab',-.043,.15,.0032,.026,.019,.00048,cream)
for x in (-.011,.011):box('Clip return',x,.148,.0076,.004,.011,.0008,edge)
box('Spring clip',0,.142,.005,.046,.014,.005,steel,.001)
for x in [-.017,.017]:screw(x,.144,.008)
for i in range(11):box('Printed ruling',0,.077-i*.007,.00297,.117,.00026,.00012,cream,.00004)
box('File stripe',-.060,.056,.0031,.00052,.143,.00015,cream,.00005)
finish_asset()
start('handset')
for j in range(4):cyl('Strain relief',0,-.099-j*.002,0,.006-.00045*j,.0019,rub,seg=16)
box('Receiver bridge',0,.007,0,.030,.125,.023,alloy,.007)
for side in [-1,1]:
 box('Bakelite cup',0,side*.074,.010,.048,.036,.035,rub,.007)
 for i in range(-2,3):
  for j in range(-1,2):cyl('Acoustic perforation',i*.0053,side*.074+j*.005,.0278,.0012,.00065,alloy,True,12)
finish_asset()
start('photo')
box('Fibre paper',-.038,.04,0,.132,.093,.0013,paper,.00023)
box('File corner',-.099,.082,.00081,.008,.006,.00029,cream)
box('Emulsion area',-.038,.0405,.00082,.123,.082,.00033,dark,.00012)
finish_asset()
bpy.context.scene.unit_settings.system='METRIC'
bpy.context.scene['export_recipe']='glTF binary, metres, +Y up, apply modifiers, editable objects retained in collections'
bpy.ops.wm.save_as_mainfile(filepath=str(Path(__file__).with_name('Field equipment 18.blend')),compress=True)

import runpy
print(runpy.run_path(str(Path(__file__).with_name("share_textures.py")))["share"](out))
