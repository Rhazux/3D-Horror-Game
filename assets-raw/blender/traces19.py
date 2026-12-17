"""Original transfer traces. Run via Blender --background --factory-startup --python traces19.py.
Metres, +Z up. One vertex-coloured primitive per find, no linked assets or simulation at runtime.
"""
import math
import random
from pathlib import Path
import bpy
from mathutils import Vector

OUT = Path(__file__).resolve().parents[2] / "src/assets/unit16"
TAU = math.tau
sin, cos = math.sin, math.cos
verts, faces, colors = [], [], []


def point(pos, tint, value=1.0):
    verts.append(tuple(pos))
    colors.append(tuple(min(1., c * value) for c in tint) + (1.,))
    return len(verts)-1


def loft(rows):
    for a, b in zip(rows, rows[1:]):
        for i in range(len(a)-1):
            faces.append((a[i], a[i+1], b[i+1], b[i]))


def thread(path, radius, tint, sides=4, taper=True):
    path = [Vector(q) for q in path]
    loops = []
    for i, p in enumerate(path):
        axis = (path[min(len(path)-1, i+1)] - path[max(i-1, 0)]).normalized()
        u = axis.cross(Vector((0, 0, 1))).normalized()
        v = axis.cross(u)
        r = radius * ((.3 + .7 * max(0.,sin(math.pi*i/(len(path)-1)))**.45) if taper else 1)
        ring = [point(p + r*(cos(TAU*j/sides)*u + sin(TAU*j/sides)*v), tint, .78+.21*j/sides) for j in range(sides)]
        loops.append(ring + ring[:1])
    loft(loops)


def fragment(kind, rng):
    # Biased tear and a folded, low selvage, with the fabric resting on the ground.
    cloth = [(.23,.144,.074),(.078,.132,.178),(.31,.123,.082),(.17,.198,.095),(.36,.329,.218),(.139,.176,.22)][kind]
    stitch = (.67,.562,.36) if kind != 4 else (.108,.174,.26)
    nx, ny = 35, 21
    a = [.068,.077,.054,.064,.046,.069][kind]
    b = [.038,.029,.035,.043,.053,.047][kind]
    tear = [rng.uniform(-.15,.095)+.07*sin(8*k/ny+kind) for k in range(ny+1)]
    def shape(u, v):
        distance = u - .46 - .24*v
        w = .00055 + .0013*(1+sin(11*u+v*5+kind)) + .0075*math.exp(-distance**2*122)
        w += .006*math.exp(-((u-.04)/.085)**2) + .002*(1+sin(v*9+2*kind))*u**5
        # Tear lives at the outer edge only. The yarn stays smooth near the fold.
        fray = tear[round(v*ny)] * u**7
        side = 2*v-1
        if kind == 0:
            return a*(-1+u*(1.9-.38*v)+fray+.27*v), side*b*(1-.51*u)+.009*sin(4*u), w
        if kind == 1:
            return a*(-1+1.91*u+fray), side*b*(1-.29*u)+.013*sin(3.2*u), w
        if kind == 2:
            return a*(-1+1.7*u+fray+.53*v), side*b*(.78+.22*sin(4*u))+.012*u, w
        if kind == 3:
            return a*(-1+u*(1.95-.68*abs(side)**1.5)+fray+.19*side**2), side*b*(1-.37*u), w
        if kind == 4:
            return a*(-1+1.92*u+fray-.13*side), side*b*(.84+.07*sin(8*u))+ .004*cos(6*u), w*.66
        return a*(-1+u*(1.35+.65*v)+fray+.22*side), side*b*(1-.42*u*u)-.015*u, w

    rows = []
    for y in range(ny+1):
        row = []
        for x in range(nx+1):
            u,v = x/nx,y/ny
            dye = .76+.13*((x+y)%2)+rng.uniform(-.06,.08)
            if x <= 2 or (kind in (0,5) and y in (4,5,9)):
                dye *= .52
            if kind==4 and (y==9 or x==5):
                dye *= .35
            row.append(point(shape(u,v), cloth, dye))
        rows.append(row)
    loft(rows)
    for edge in (rows[0],rows[-1],[r[0] for r in rows],[r[-1] for r in rows]):
        loft((edge, [point((verts[i][0],verts[i][1],.00025),cloth,.45) for i in edge]))
    # A second short row of running stitches or an overcast hem.
    if kind in (1, 4, 5):
        for k in range(20):
            thread([Vector(shape(.075+.78*(k+i*.23)/20, .09 if kind==1 else .92))+Vector((0,0,.00063)) for i in range(4)],.00042,stitch)
    for k in range(13):
        thread([Vector(shape(.079,(k+.2+.58*i/3)/13))+Vector((0,0,.00048)) for i in range(4)],.00052,stitch)
    for k in range(32):
        p = Vector(shape(1,k/32))
        n = rng.uniform(.007,.027)
        phi = rng.uniform(-.88,.8)
        thread([(p.x+n*i/6*cos(phi),p.y+n*i/6*sin(phi)+.0015*sin(k+i),max(.00076,p.z*(1-i/8)+.001*sin(i))) for i in range(7)], rng.uniform(.00022,.00052),cloth)
    if kind in (0,4):
        # A few long, winding hairs, separated from the flatter warp ends.
        for k in range(4):
            path = []
            for j in range(53):
                t = j/52
                u = [.2+.51*t,.36+.22*sin(3.6*t+.5),.18+.5*t,.66-.41*t][k]
                v = [.23+.45*t+.12*sin(5*t),.17+.62*t,.55+.23*cos(3.4*t),.61+.16*sin(4.5*t)][k]
                if kind==4:
                    u,v = .09+.9*v,.91-.91*u
                p = Vector(shape(u,v))
                path.append((p.x,p.y,p.z+.0011+.0004*k))
            thread(path,.000215,(.024,.012,.006),5)
    elif kind in (1,3,5):
        # Turned four-hole coat button. Holes, inner lip and loose fastener.
        x,y,z = shape(.42,.52)
        z += .0013
        r = .012 if kind!=5 else .016
        horn = (.37,.235,.102) if kind==3 else (.047,.035,.023)
        rings=[]
        for m,h,light in [(1,0,.45),(1,.003,1),(.91,.0043,1.3),(.77,.004,1.25),(.7,.0025,.68),(.02,.0025,1)]:
            row=[point((x+r*m*cos(TAU*j/28),y+r*m*sin(TAU*j/28),z+h),horn,light) for j in range(28)]
            rings.append(row+row[:1])
        loft(rings)
        for dx in [-.003,.003]:
            for dy in [-.003,.003]:
                mid=point((x+dx,y+dy,z+.0028),(.004,.003,.002))
                ring=[point((x+dx+.0016*cos(TAU*j/9),y+dy+.0016*sin(TAU*j/9),z+.0028),(.009,.007,.004)) for j in range(9)]
                for j in range(9):
                    faces.append((mid,ring[j-1],ring[j]))
            thread([(x+dx,y-.003+.006*j/10,z+.003+.001*sin(math.pi*j/10)) for j in range(11)],.00064,stitch)
        thread([(x+.003+.047*j/32,y-.003-.01*sin(6*j/32),z+.0035+.002*sin(j/6)) for j in range(33)],.0005,stitch)
    else:
        for j in range(9):
            thread([Vector(shape(.22+.58*i/23,.35+j*.024+.12*sin(i/8+j*.8)))+Vector((0,0,.001+.00015*j)) for i in range(24)],.0005,(.63,.48,.26))


def export(kind):
    verts.clear()
    colors.clear()
    faces.clear()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    name = "trace19_"+str(kind)
    fragment(kind, random.Random(19040+kind))
    geo = bpy.data.meshes.new(name)
    geo.from_pydata(verts, [], faces)
    geo.update()
    for poly in geo.polygons:
        poly.use_smooth=True
    assert not geo.validate()
    attr = geo.color_attributes.new(name="Weave",type="FLOAT_COLOR",domain="POINT")
    for d, color in zip(attr.data,colors):
        d.color = color
    mat = bpy.data.materials.new(name+"_cloth")
    mat.use_nodes = True
    bs = mat.node_tree.nodes.get("Principled BSDF")
    bs.inputs["Roughness"].default_value=.84
    node = mat.node_tree.nodes.new('ShaderNodeVertexColor')
    node.layer_name='Weave'
    mat.node_tree.links.new(node.outputs['Color'],bs.inputs['Base Color'])
    geo.materials.append(mat)
    obj = bpy.data.objects.new(name,geo)
    bpy.context.scene.collection.objects.link(obj)
    bpy.ops.export_scene.gltf(filepath=str(OUT/(name+".glb")),export_format='GLB',export_apply=True,export_yup=True,export_materials='EXPORT',export_cameras=False,export_lights=False)
    print("TRACE", name, len(verts), len(faces))


if __name__ == "__main__":
    for kind in range(6):
        export(kind)
