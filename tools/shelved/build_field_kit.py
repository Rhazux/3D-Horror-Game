"""Build the issued case and print master plates used by Shelved Files. Blender 5.3."""
from pathlib import Path
import math
import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2] / "src/shelved/art"
ROOT.mkdir(parents=True, exist_ok=True)
bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)

def material(name, colour):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*colour, 1)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*colour, 1)
    bsdf.inputs["Roughness"].default_value = .64
    return mat

green = material("County enamel", (.11,.23,.19))
foam = material("Felt", (.065,.07,.07))
brass = material("Dull brass", (.55,.41,.19))
paper = material("Index ivory", (.75,.73,.60))
blue = material("Bottle glass", (.12,.28,.33))

def box(name, xyz, dim, mat, bevel=.009):
    bpy.ops.mesh.primitive_cube_add(size=1, location=xyz)
    ob=bpy.context.object
    ob.name=name
    ob.dimensions=dim
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    ob.data.materials.append(mat)
    if bevel:
        mod=ob.modifiers.new("Pressed edges","BEVEL")
        mod.width=bevel
        mod.segments=3
        ob.modifiers.new("Face normals","WEIGHTED_NORMAL")
    return ob

def oval(name, pos, scale, mat):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24,ring_count=14,location=pos)
    ob=bpy.context.object
    ob.name=name
    ob.scale=scale
    ob.data.materials.append(mat)
    bpy.ops.object.shade_smooth()
    return ob

box("Bottom shell",(0,0,.045),(.77,.49,.09),green)
box("Felt insert",(0,0,.088),(.73,.45,.04),foam)
box("Lid", (0,.23,.28), (.77,.045,.44),green)
box("Document pocket",(0,.20,.28),(.64,.025,.27),foam)
for x in [-.35,-.10,.15,.35]:
    box("Divider",(x,0,.13),(.017,.43,.075),green)
for x in [-.25,.25]:
    box("Clasp",(x,-.25,.07),(.045,.018,.05),brass)
for y in [-.12,-.025,.07]:
    box("Slide envelope",(.245,y,.13),(.14,.08,.014),paper)
for x in [-.27,-.20]:
    oval("Reagent bottle",(x,0,.17),(.028,.028,.064),blue)
    box("Cork",(x,0,.235),(.035,.035,.02),brass)
box("Field notebook",(.028,0,.13),(.18,.31,.05),paper)
bpy.ops.export_scene.gltf(filepath=str(ROOT/"field_case.glb"),export_format='GLB',export_apply=True)
scene=bpy.context.scene
scene.render.engine='BLENDER_WORKBENCH'
scene.display.shading.light='STUDIO'
scene.display.shading.color_type='MATERIAL'
scene.display.shading.show_shadows=True
scene.display.shading.show_cavity=True
scene.display.shading.background_type='WORLD'
scene.world.color=(.15,.16,.15)
scene.render.resolution_percentage=100
def camera(pos,target,scale):
    bpy.ops.object.camera_add(location=pos)
    cam=bpy.context.object
    cam.rotation_euler=(Vector(target)-cam.location).to_track_quat('-Z','Y').to_euler()
    cam.data.type='ORTHO'
    cam.data.ortho_scale=scale
    scene.camera=cam
    return cam
def render(name,w,h):
    scene.render.resolution_x=w
    scene.render.resolution_y=h
    scene.render.filepath=str(ROOT/(name+".png"))
    bpy.ops.render.render(write_still=True)

camera((1.1,-1.4,1.05),(0,0,.15),1.03)
render("issued_case",640,400)
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)
skin=material("Emulsion face",(.62,.60,.53))
dark=material("Coat and hair",(.09,.10,.10))
light=material("Emulsion highlight",(.81,.8,.71))
def sitter(x,y,specs):
    oval("Overcoat",(x,y,1.10),(.32,.19,.44),dark)
    oval("Face",(x,y,1.69),(.18,.15,.23),skin)
    oval("Parted hair" if specs else "Cropped hair",(x-.035 if specs else x,y+.008,1.86),(.185,.146,.094 if specs else .053),dark)
    oval("Nose",(x,y-.151,1.70),(.029,.031,.047),skin)
    oval("Lip line",(x,y-.144,1.625),(.049,.007,.006),dark)
    oval("Collar left",(x-.076,y-.135,1.43),(.082,.025,.060),light)
    oval("Collar right",(x+.076,y-.135,1.43),(.082,.025,.060),light)
    for dx in [-.177,.177]:
        oval("Ear",(x+dx,y,1.70),(.022,.035,.057),skin)
    for dx in [-.075,.075]:
        oval("Brow",(x+dx,y-.129,1.785),(.049,.009,.009),dark)
        oval("Eye",(x+dx,y-.134,1.74),(.019,.011,.014),dark)
        if specs:
            bpy.ops.mesh.primitive_torus_add(major_radius=.055,minor_radius=.007,location=(x+dx,y-.152,1.74),rotation=(math.pi/2,0,0))
            bpy.context.object.data.materials.append(dark)
    if specs:box("Bridge",(x,y-.151,1.745),(.05,.01,.009),dark,0)
    else:oval("Moustache",(x,y-.138,1.635),(.066,.015,.017),dark)
sitter(0,0,True)
sitter(3,0,False)
for i,x in enumerate([0,3]):
    camera((x,-3,1.71),(x,0,1.68),.66)
    render("portrait_"+str(i),360,400)
# The lab contact sheet reconstructs the reverse angle in the glazed panel.
# Its signed portrait and reflected face are made from the same head.
for ob in list(scene.objects):
    if ob.location.x>2: bpy.data.objects.remove(ob,do_unlink=True)
for ob in list(scene.objects):
    if ob.type=='MESH':ob.location.x+=1.02
box("Glass door backing",(1.04,.24,1.5),(.69,.055,1.2),blue)
for x in [.65,1.43]:box("Glazing bead",(x,.04,1.5),(.045,.07,1.24),brass)
box("Latch",(.70,-.06,1.45),(.16,.10,.035),light)
oval("Attacker's back",(-.08,-.03,1.38),(.39,.2,.39),dark)
oval("Back of head",(-.08,-.03,1.87),(.19,.16,.23),dark)
oval("Victim shoulder",(-.66,-.02,1.17),(.27,.19,.22),green)
oval("Victim head",(-.69,.01,1.43),(.16,.14,.19),skin)
arm=oval("Continuous sleeve",(-.42,-.19,1.54),(.29,.09,.10),dark)
reflected_arm=oval("Reflected sleeve",(.82,-.12,1.44),(.20,.062,.07),dark)
oval("Reflected hand",(.69,-.12,1.44),(.067,.041,.046),skin)
for x in [-1.4,-1.15,-.90,-.65,-.4,-.15,.1,.35,.60]:
    box("Booth wainscot",(x,.50,1.15),(.235,.055,1.16),green)
box("Inspection shelf",(-.54,.21,1.0),(1.60,.37,.075),brass)
for dx in [-.13,.13]:
    oval("Spool",(-1.06+dx,.07,1.79),(.15,.06,.15),brass)
box("Projector gate",(-1.06,.08,1.53),(.43,.17,.22),foam)
camera((0,-4,1.55),(0,0,1.53),3.05)
for i in range(3):
    arm.rotation_euler.y=(i-1)*.30
    reflected_arm.rotation_euler.y=(i-1)*.30
    render("reel_"+str(i),920,450)

# Optional tools are modelled separately so the packed case has a physical inventory.
for tool in ["light_frame","comparison_folio"]:
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    if tool=="light_frame":
        box("Light box chassis",(0,0,.026),(.32,.23,.052),green)
        box("Opal glass",(0,0,.054),(.27,.183,.015),paper)
        for x in [-.145,.145]:
            box("Registration rail",(x,0,.070),(.018,.19,.018),brass)
        box("Sliding crossbar",(0,-.058,.075),(.295,.014,.014),foam)
    else:
        for x in [-.123,.123]:
            box("Board",(x,0,.015),(.236,.265,.022),green)
            box("Sheet",(x,-.008,.032),(.198,.220,.010),paper)
            box("Spring clip",(x,.098,.052),(.092,.025,.014),brass)
        box("Hinge",(0,0,.024),(.014,.25,.015),brass)
    bpy.ops.export_scene.gltf(filepath=str(ROOT/(tool+".glb")),export_format="GLB",export_apply=True)
    camera((.50,-.56,.64),(0,0,.03),.60)
    render(tool,520,340)
