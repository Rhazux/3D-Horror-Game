"""
Explore Abandoned Hospital – generátor 3D modelů pro Blender.

Spuštění: Blender > Scripting > Open (tento soubor) > Run Script
  (nebo z příkazové řádky: blender -b -P assets-raw/blender/hospital_props.py)

Skript vymodeluje nábytek a vybavení nemocnice z jednoduchých tvarů
(kvádry, válce, prstence), přidá zkosení hran (Bevel) a každý model
vyexportuje jako .glb do src/assets/models/. Modely zůstanou ve scéně
seřazené v mřížce, aby šly prohlédnout a dál ručně upravovat.

Konvence: geometrie se zadává v souřadnicích Godotu (osa Y nahoru,
přední strana modelu míří do +Z, počátek je na podlaze uprostřed).
Při exportu do glTF se osy převedou automaticky.

Názvy materiálů odpovídají materiálům v Godotu (scripts/level/mats.gd),
kde se po importu nahradí PBR materiály s texturami.
"""
import math
import os

import bmesh
import bpy
from mathutils import Euler, Matrix, Vector

# ----------------------------------------------------------------- cesty
try:
    HERE = os.path.dirname(os.path.abspath(__file__))
except NameError:
    HERE = ""
if not HERE or not os.path.isdir(HERE) or HERE.endswith(".blend"):
    # při spuštění z textového editoru Blenderu
    txt = bpy.context.space_data.text if bpy.context.space_data and hasattr(bpy.context.space_data, "text") else None
    HERE = os.path.dirname(bpy.path.abspath(txt.filepath)) if txt and txt.filepath else HERE
ROOT = os.path.dirname(os.path.dirname(HERE)) if HERE else ""
if not os.path.isdir(os.path.join(ROOT, "src")):
    ROOT = os.path.join(os.path.expanduser("~"), "Documents", "3D-Horror-Game")
OUT =os.path.join(ROOT, "src", "assets", "models")
os.makedirs(OUT, exist_ok=True)

# ----------------------------------------------------------------- materiály (náhled v Blenderu)
MAT_COLORS = {
    "metal_white": ((0.78, 0.78, 0.76), 0.45, 0.2),
    "metal_cream": ((0.74, 0.71, 0.62), 0.5, 0.2),
    "metal_green": ((0.33, 0.43, 0.38), 0.5, 0.2),
    "wood": ((0.40, 0.26, 0.15), 0.6, 0.0),
    "sheet": ((0.70, 0.69, 0.64), 0.9, 0.0),
    "mattress": ((0.65, 0.68, 0.72), 0.9, 0.0),
    "chrome": ((0.62, 0.62, 0.60), 0.3, 0.9),
    "dark_metal": ((0.12, 0.12, 0.12), 0.55, 0.6),
    "rubber": ((0.04, 0.04, 0.04), 0.9, 0.0),
    "plastic_teal": ((0.18, 0.38, 0.40), 0.55, 0.0),
    "plastic_orange": ((0.62, 0.32, 0.14), 0.55, 0.0),
    "plastic_beige": ((0.70, 0.66, 0.56), 0.5, 0.0),
    "plastic_black": ((0.06, 0.06, 0.06), 0.5, 0.0),
    "leather_teal": ((0.12, 0.30, 0.30), 0.55, 0.0),
    "leather_black": ((0.05, 0.05, 0.05), 0.6, 0.0),
    "ceramic": ((0.86, 0.86, 0.83), 0.25, 0.0),
    "mirror": ((0.3, 0.32, 0.32), 0.08, 1.0),
    "glass": ((0.6, 0.7, 0.7), 0.1, 0.0),
    "paper": ((0.85, 0.83, 0.76), 0.9, 0.0),
    "cardboard": ((0.45, 0.33, 0.20), 0.9, 0.0),
    "terracotta": ((0.45, 0.22, 0.13), 0.8, 0.0),
    "soil": ((0.10, 0.07, 0.05), 1.0, 0.0),
    "dead_plant": ((0.25, 0.18, 0.09), 0.9, 0.0),
    "brass": ((0.75, 0.6, 0.3), 0.3, 1.0),
    "red_plastic": ((0.55, 0.06, 0.05), 0.5, 0.0),
    "yellow_plastic": ((0.80, 0.62, 0.08), 0.5, 0.0),
    "screen": ((0.02, 0.03, 0.03), 0.15, 0.0),
    "curtain": ((0.42, 0.55, 0.55), 0.9, 0.0),
    "diffuser": ((0.85, 0.87, 0.88), 0.4, 0.0),
    "lamp_red": ((0.6, 0.05, 0.04), 0.3, 0.0),
    "lamp_green": ((0.05, 0.5, 0.15), 0.3, 0.0),
    "fuse_ceramic": ((0.85, 0.82, 0.74), 0.4, 0.0),
}


def get_material(name):
    m = bpy.data.materials.get(name)
    if m:
        return m
    m = bpy.data.materials.new(name)
    col, rough, metal = MAT_COLORS.get(name, ((0.6, 0.6, 0.6), 0.6, 0.0))
    m.diffuse_color = (*col, 1.0)
    m.roughness = rough
    m.metallic = metal
    try:
        m.use_nodes = True
    except Exception:
        pass
    try:
        bsdf = m.node_tree.nodes.get("Principled BSDF")
        if bsdf:
            bsdf.inputs["Base Color"].default_value = (*col, 1.0)
            bsdf.inputs["Roughness"].default_value = rough
            bsdf.inputs["Metallic"].default_value = metal
    except Exception:
        pass
    return m


# ----------------------------------------------------------------- stavebnice
G2B = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))  # Godot (Y-up) -> Blender (Z-up)
CYL_UP = Matrix.Rotation(math.radians(-90), 4, "X")  # osa válce Z -> Y


def xform(pos=(0, 0, 0), rot=(0, 0, 0), scale=(1, 1, 1)):
    r = Euler([math.radians(a) for a in rot], "ZXY").to_matrix().to_4x4()
    s = Matrix.Diagonal((scale[0], scale[1], scale[2], 1.0))
    return Matrix.Translation(Vector(pos)) @ r @ s


class Prop:
    def __init__(self, name):
        self.name = name
        self.bm = bmesh.new()
        self.mats = []
        self.stack = [Matrix.Identity(4)]

    # transformace skupiny dílů (např. kolečko, dvířka)
    def push(self, pos=(0, 0, 0), rot=(0, 0, 0)):
        self.stack.append(self.stack[-1] @ xform(pos, rot))

    def pop(self):
        self.stack.pop()

    def _mi(self, mat):
        if mat not in self.mats:
            self.mats.append(mat)
        return self.mats.index(mat)

    def _assign(self, verts, mat):
        idx = self._mi(mat)
        faces = {f for v in verts for f in v.link_faces}
        for f in faces:
            f.material_index = idx

    def box(self, size, pos, mat, rot=(0, 0, 0)):
        m = self.stack[-1] @ xform(pos, rot, size)
        res = bmesh.ops.create_cube(self.bm, size=1.0, matrix=m)
        self._assign(res["verts"], mat)

    def cyl(self, r, h, pos, mat, rot=(0, 0, 0), seg=16, r_top=None):
        m = self.stack[-1] @ xform(pos, rot) @ CYL_UP
        res = bmesh.ops.create_cone(self.bm, cap_ends=True, cap_tris=False, segments=seg,
                                    radius1=r, radius2=r if r_top is None else r_top, depth=h, matrix=m)
        self._assign(res["verts"], mat)

    def torus(self, R, r, pos, mat, rot=(0, 0, 0), seg=24, rseg=8):
        m = self.stack[-1] @ xform(pos, rot)
        verts = []
        for i in range(seg):
            u = 2 * math.pi * i / seg
            for j in range(rseg):
                v = 2 * math.pi * j / rseg
                p = Vector(((R + r * math.cos(v)) * math.cos(u), r * math.sin(v), (R + r * math.cos(v)) * math.sin(u)))
                verts.append(self.bm.verts.new(m @ p))
        for i in range(seg):
            for j in range(rseg):
                a = verts[i * rseg + j]
                b = verts[((i + 1) % seg) * rseg + j]
                c = verts[((i + 1) % seg) * rseg + (j + 1) % rseg]
                d = verts[i * rseg + (j + 1) % rseg]
                self.bm.faces.new((a, d, c, b))
        self._assign(verts, mat)

    def tube(self, a, b, r, mat, seg=10):
        """Trubka z bodu a do bodu b."""
        a, b = Vector(a), Vector(b)
        d = b - a
        length = d.length
        up = Vector((0, 1, 0))
        q = up.rotation_difference(d.normalized())
        m = self.stack[-1] @ Matrix.Translation((a + b) / 2) @ q.to_matrix().to_4x4() @ CYL_UP
        res = bmesh.ops.create_cone(self.bm, cap_ends=True, cap_tris=False, segments=seg,
                                    radius1=r, radius2=r, depth=length, matrix=m)
        self._assign(res["verts"], mat)

    def finish(self, bevel=0.006, grid_pos=(0, 0)):
        bm = self.bm
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0001)
        bm.transform(G2B)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        me = bpy.data.meshes.new(self.name)
        bm.to_mesh(me)
        bm.free()
        for mname in self.mats:
            me.materials.append(get_material(mname))
        try:
            me.shade_smooth()
            me.set_sharp_from_angle(angle=math.radians(35))
        except Exception:
            for p in me.polygons:
                p.use_smooth = False
        obj = bpy.data.objects.new(self.name, me)
        COLL.objects.link(obj)
        if bevel > 0:
            mod = obj.modifiers.new("Bevel", "BEVEL")
            mod.width = bevel
            mod.segments = 2
            mod.limit_method = "ANGLE"
            mod.angle_limit = math.radians(40)
            try:
                mod.harden_normals = True
            except Exception:
                pass
        export(obj)
        obj.location = (grid_pos[0], grid_pos[1], 0)
        return obj


def export(obj):
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    path = os.path.join(OUT, obj.name + ".glb")
    kwargs = dict(filepath=path, export_format="GLB", use_selection=True, export_apply=True)
    try:
        bpy.ops.export_scene.gltf(**kwargs, export_yup=True)
    except TypeError:
        bpy.ops.export_scene.gltf(**kwargs)
    print("  export:", path)


# ----------------------------------------------------------------- scéna
def reset_collection():
    name = "HospitalProps"
    coll = bpy.data.collections.get(name)
    if coll:
        for o in list(coll.objects):
            bpy.data.objects.remove(o, do_unlink=True)
    else:
        coll = bpy.data.collections.new(name)
        bpy.context.scene.collection.children.link(coll)
    return coll


COLL = reset_collection()


# ================================================================= MODELY
def caster(p, x, z, y=0.0, r=0.045):
    p.box((0.03, 0.06, 0.05), (x, y + r + 0.03, z), "chrome")
    p.cyl(r, 0.03, (x, y + r, z), "rubber", rot=(0, 0, 90), seg=12)


def bed(name="bed", sheet=True, lump=False):
    p = Prop(name)
    p.box((0.96, 0.08, 2.0), (0, 0.5, 0), "metal_white")
    for x in (-0.44, 0.44):
        p.box((0.04, 0.12, 2.0), (x, 0.5, 0), "metal_white")
    for x in (-0.42, 0.42):
        for z in (-0.92, 0.92):
            p.cyl(0.025, 0.42, (x, 0.29, z), "metal_white", seg=10)
            caster(p, x, z, 0.0)
    p.box((0.9, 0.16, 1.94), (0, 0.62, 0), "mattress")
    if sheet:
        p.box((0.95, 0.025, 1.45), (0, 0.712, 0.22), "sheet", rot=(0, 1.5, 0))
        p.box((0.02, 0.28, 1.4), (0.475, 0.58, 0.22), "sheet")
        p.box((0.02, 0.22, 1.2), (-0.475, 0.61, 0.25), "sheet", rot=(0, 0, 4))
        p.box((0.95, 0.3, 0.02), (0, 0.58, 0.955), "sheet")
        p.box((0.9, 0.06, 0.35), (0, 0.735, -0.4), "sheet", rot=(6, 0, 0))  # přehnutá deka
    if lump:
        p.box((0.42, 0.14, 0.9), (0.05, 0.79, 0.25), "sheet", rot=(0, 4, 0))
        p.box((0.32, 0.12, 0.28), (0.03, 0.79, -0.32), "sheet")
    p.box((0.62, 0.12, 0.38), (0.02, 0.76, -0.72), "sheet", rot=(10, 4, 0))
    # čelo hlavy
    for x in (-0.45, 0.45):
        p.cyl(0.03, 1.05, (x, 0.55, -1.0), "metal_white", seg=12)
    p.cyl(0.025, 0.92, (0, 1.07, -1.0), "metal_white", rot=(0, 0, 90), seg=12)
    p.box((0.86, 0.42, 0.03), (0, 0.82, -1.0), "metal_cream")
    # čelo nohou
    for x in (-0.45, 0.45):
        p.cyl(0.03, 0.9, (x, 0.47, 1.0), "metal_white", seg=12)
    p.cyl(0.025, 0.92, (0, 0.92, 1.0), "metal_white", rot=(0, 0, 90), seg=12)
    p.box((0.86, 0.26, 0.03), (0, 0.74, 1.0), "metal_cream")
    # postranice – jedna zvednutá, jedna sklopená
    for z in (-0.6, 0.2):
        p.cyl(0.015, 0.25, (0.5, 0.76, z), "chrome", seg=8)
    p.cyl(0.018, 1.0, (0.5, 0.89, -0.2), "chrome", rot=(90, 0, 0), seg=10)
    p.cyl(0.018, 1.0, (0.5, 0.78, -0.2), "chrome", rot=(90, 0, 0), seg=10)
    p.cyl(0.018, 1.0, (-0.5, 0.52, -0.2), "chrome", rot=(90, 0, 0), seg=10)
    return p


def nightstand():
    p = Prop("nightstand")
    p.box((0.48, 0.7, 0.45), (0, 0.37, 0), "metal_cream")
    p.box((0.5, 0.03, 0.47), (0, 0.735, 0), "metal_white")
    p.box((0.44, 0.17, 0.01), (0, 0.6, 0.226), "metal_white")
    p.box((0.12, 0.02, 0.03), (0, 0.6, 0.24), "chrome")
    p.box((0.44, 0.38, 0.01), (0, 0.28, 0.226), "metal_white")
    p.box((0.02, 0.1, 0.03), (0.17, 0.32, 0.24), "chrome")
    for x in (-0.2, 0.2):
        for z in (-0.18, 0.18):
            p.cyl(0.02, 0.03, (x, 0.015, z), "rubber", seg=8)
    return p


def chair(name="chair", mat="plastic_teal"):
    p = Prop(name)
    for x in (-0.2, 0.2):
        for z in (-0.19, 0.19):
            p.cyl(0.012, 0.45, (x, 0.225, z), "chrome", seg=8)
    p.cyl(0.01, 0.4, (0, 0.12, -0.19), "chrome", rot=(0, 0, 90), seg=8)
    p.cyl(0.01, 0.4, (0, 0.12, 0.19), "chrome", rot=(0, 0, 90), seg=8)
    p.box((0.46, 0.04, 0.44), (0, 0.465, 0), mat)
    p.cyl(0.012, 0.42, (-0.2, 0.67, -0.22), "chrome", rot=(-8, 0, 0), seg=8)
    p.cyl(0.012, 0.42, (0.2, 0.67, -0.22), "chrome", rot=(-8, 0, 0), seg=8)
    p.box((0.46, 0.3, 0.03), (0, 0.76, -0.24), mat, rot=(-8, 0, 0))
    return p


def chair_row(n=4, mat="plastic_orange", missing=(2,)):
    p = Prop("chair_row")
    w = n * 0.54
    p.box((w, 0.05, 0.08), (0, 0.38, -0.05), "dark_metal")
    for x in (-w / 2 + 0.1, w / 2 - 0.1):
        p.box((0.05, 0.38, 0.05), (x, 0.19, -0.05), "dark_metal")
        p.box((0.06, 0.03, 0.55), (x, 0.015, -0.05), "dark_metal")
    for i in range(n):
        x = -w / 2 + 0.27 + i * 0.54
        p.box((0.06, 0.06, 0.25), (x, 0.42, -0.02), "dark_metal")
        if i in missing:
            continue
        p.box((0.47, 0.04, 0.44), (x, 0.47, 0.02), mat, rot=(-3, 0, 0))
        p.box((0.47, 0.38, 0.035), (x, 0.74, -0.22), mat, rot=(-10, 0, 0))
        p.box((0.04, 0.3, 0.04), (x, 0.6, -0.2), "dark_metal", rot=(-10, 0, 0))
        if i < n - 1:
            p.box((0.05, 0.03, 0.36), (x + 0.27, 0.63, 0.0), "plastic_black")
            p.box((0.03, 0.18, 0.03), (x + 0.27, 0.54, 0.1), "dark_metal")
    return p


def office_chair():
    p = Prop("office_chair")
    for i in range(5):
        a = i * 72
        p.push((0, 0.08, 0), (0, a, 0))
        p.box((0.05, 0.03, 0.3), (0, 0, 0.15), "plastic_black")
        caster(p, 0, 0.29, -0.08, 0.03)
        p.pop()
    p.cyl(0.03, 0.36, (0, 0.27, 0), "chrome")
    p.cyl(0.04, 0.1, (0, 0.12, 0), "plastic_black")
    p.box((0.48, 0.08, 0.46), (0, 0.48, 0), "leather_black")
    p.box((0.05, 0.3, 0.04), (0, 0.6, -0.22), "plastic_black")
    p.box((0.44, 0.48, 0.07), (0, 0.9, -0.25), "leather_black", rot=(-6, 0, 0))
    for x in (-0.25, 0.25):
        p.box((0.04, 0.18, 0.04), (x, 0.6, 0.0), "plastic_black")
        p.box((0.06, 0.03, 0.26), (x, 0.69, 0.0), "plastic_black")
    return p


def desk():
    p = Prop("desk")
    w, h, d = 1.5, 0.75, 0.72
    p.box((w, 0.04, d), (0, h - 0.02, 0), "wood")
    p.box((0.03, h - 0.04, d - 0.04), (-w / 2 + 0.03, (h - 0.04) / 2, 0), "metal_cream")
    p.box((w - 0.06, 0.4, 0.02), (0, 0.45, -d / 2 + 0.03), "metal_cream")
    p.box((0.42, h - 0.06, d - 0.06), (w / 2 - 0.23, (h - 0.06) / 2, 0), "metal_cream")
    for i, y in enumerate((0.58, 0.38, 0.16)):
        p.box((0.38, 0.17 if i < 2 else 0.25, 0.01), (w / 2 - 0.23, y, d / 2 - 0.025), "metal_white")
        p.box((0.12, 0.02, 0.025), (w / 2 - 0.23, y + 0.04, d / 2 - 0.01), "chrome")
    return p


def reception_counter():
    """Recepční pult ve tvaru L. Přední část míří do +Z."""
    p = Prop("reception_counter")
    p.box((3.6, 1.05, 0.12), (0, 0.525, 0.24), "wood")
    p.box((3.7, 0.04, 0.42), (0, 1.07, 0.18), "wood")
    p.box((3.6, 0.72, 0.6), (0, 0.36, -0.1), "metal_cream")
    p.box((3.6, 0.03, 0.62), (0, 0.735, -0.1), "wood")
    p.box((3.6, 0.1, 0.02), (0, 0.05, 0.3), "dark_metal")
    p.box((0.12, 1.05, 2.0), (-1.74, 0.525, -1.1), "wood")
    p.box((0.42, 0.04, 2.1), (-1.78, 1.07, -1.1), "wood")
    p.box((0.6, 0.72, 2.0), (-1.4, 0.36, -1.1), "metal_cream")
    p.box((0.62, 0.03, 2.0), (-1.4, 0.735, -1.1), "wood")
    for x in (-1.2, -0.2, 0.8):
        p.box((0.03, 0.9, 0.01), (x, 0.5, 0.305), "dark_metal")
    return p


def crt_monitor():
    p = Prop("crt_monitor")
    p.box((0.42, 0.36, 0.38), (0, 0.24, 0.0), "plastic_beige")
    p.box((0.32, 0.27, 0.22), (0, 0.23, -0.26), "plastic_beige", rot=(0, 0, 0))
    p.box((0.34, 0.26, 0.012), (0, 0.25, 0.19), "screen")
    p.box((0.2, 0.06, 0.2), (0, 0.03, -0.02), "plastic_beige")
    p.box((0.45, 0.025, 0.16), (0, 0.012, 0.34), "plastic_beige", rot=(4, 0, 0))
    for r in range(4):
        p.box((0.4, 0.008, 0.025), (0, 0.03, 0.29 + r * 0.03), "plastic_black")
    return p


def locker_bank(n=3):
    p = Prop("locker_bank")
    w = 0.42
    total = n * w
    p.box((total, 1.85, 0.48), (0, 0.925 + 0.08, 0), "metal_green")
    p.box((total, 0.08, 0.44), (0, 0.04, -0.01), "dark_metal")
    for i in range(n):
        x = -total / 2 + w / 2 + i * w
        if i == 1:
            # pootevřená dvířka
            p.push((x - w / 2 + 0.01, 0.98, 0.245), (0, -35, 0))
            p.box((w - 0.02, 1.75, 0.02), (w / 2, 0, 0), "metal_green")
            p.box((0.03, 0.12, 0.03), (w - 0.06, 0.05, 0.02), "chrome")
            p.pop()
            p.box((w - 0.04, 1.7, 0.01), (x, 0.98, -0.2), "dark_metal")
            p.box((w - 0.05, 0.02, 0.4), (x, 1.6, 0), "metal_green")
        else:
            p.box((w - 0.02, 1.75, 0.012), (x, 0.98, 0.245), "metal_green")
            p.box((0.03, 0.12, 0.03), (x + w / 2 - 0.06, 1.0, 0.26), "chrome")
            for v in range(3):
                p.box((w - 0.16, 0.012, 0.01), (x, 1.62 + v * 0.04, 0.252), "dark_metal")
        if i < n - 1:
            p.box((0.008, 1.75, 0.01), (x + w / 2, 0.98, 0.25), "dark_metal")
    return p


def med_cabinet():
    p = Prop("med_cabinet")
    p.box((0.9, 1.9, 0.02), (0, 0.95, -0.19), "metal_white")
    for x in (-0.44, 0.44):
        p.box((0.02, 1.9, 0.4), (x, 0.95, 0), "metal_white")
    p.box((0.9, 0.02, 0.4), (0, 1.89, 0), "metal_white")
    p.box((0.9, 0.1, 0.4), (0, 0.05, 0), "metal_white")
    import random
    rnd = random.Random(4)
    for y in (0.5, 0.9, 1.3, 1.65):
        p.box((0.86, 0.015, 0.36), (0, y, 0), "metal_white")
        x = -0.38
        while x < 0.36:
            kind = rnd.random()
            if kind < 0.45:
                h = rnd.uniform(0.08, 0.16)
                p.cyl(0.03, h, (x, y + h / 2 + 0.01, rnd.uniform(-0.1, 0.1)), rnd.choice(["terracotta", "ceramic", "glass"]), seg=10)
                x += 0.08
            elif kind < 0.75:
                p.box((0.1, 0.07, 0.14), (x + 0.03, y + 0.045, 0), rnd.choice(["paper", "cardboard"]), rot=(0, rnd.uniform(-10, 10), 0))
                x += 0.13
            else:
                x += 0.1
    for x in (-0.22, 0.22):
        p.box((0.43, 1.75, 0.01), (x, 0.97, 0.205), "glass")
        p.box((0.43, 0.03, 0.025), (x, 1.845, 0.205), "metal_white")
        p.box((0.43, 0.03, 0.025), (x, 0.11, 0.205), "metal_white")
    p.box((0.02, 0.1, 0.03), (-0.03, 1.0, 0.225), "chrome")
    p.box((0.02, 0.1, 0.03), (0.03, 1.0, 0.225), "chrome")
    return p


def shelf_binders():
    p = Prop("shelf_binders")
    import random
    rnd = random.Random(9)
    for x in (-0.48, 0.48):
        p.box((0.03, 1.8, 0.35), (x, 0.9, 0), "metal_cream")
    for y in (0.05, 0.5, 0.95, 1.4, 1.79):
        p.box((0.96, 0.02, 0.35), (0, y, 0), "metal_cream")
        if y > 1.7:
            continue
        x = -0.44
        while x < 0.4:
            t = rnd.random()
            if t < 0.7:
                c = rnd.choice(["plastic_teal", "red_plastic", "plastic_black", "plastic_beige", "yellow_plastic"])
                tilt = rnd.choice([0, 0, 0, 12])
                p.box((0.05, 0.3, 0.26), (x + 0.025, y + 0.16, 0.02), c, rot=(0, 0, tilt))
                x += 0.055
            elif t < 0.85:
                p.box((0.3, 0.22, 0.3), (x + 0.16, y + 0.12, 0), "cardboard", rot=(0, rnd.uniform(-8, 8), 0))
                x += 0.34
            else:
                x += 0.12
    return p


def gurney():
    p = Prop("gurney")
    p.box((0.62, 0.04, 1.9), (0, 0.7, 0), "chrome")
    p.box((0.58, 0.07, 1.85), (0, 0.755, 0), "leather_teal")
    p.box((0.5, 0.012, 1.4), (0, 0.795, 0.15), "sheet")
    for x in (-0.27, 0.27):
        for z in (-0.85, 0.85):
            p.cyl(0.02, 0.6, (x, 0.38, z), "chrome", seg=8)
            caster(p, x, z, 0.0, 0.05)
        p.cyl(0.015, 1.4, (x + (0.05 if x > 0 else -0.05), 0.9, 0), "chrome", rot=(90, 0, 0), seg=8)
    p.box((0.56, 0.02, 1.6), (0, 0.22, 0), "chrome")
    return p


def wheelchair():
    p = Prop("wheelchair")
    for x in (-0.28, 0.28):
        p.torus(0.29, 0.018, (x, 0.31, -0.05), "rubber", rot=(0, 0, 90))
        p.torus(0.26, 0.008, (x * 0.95, 0.31, -0.05), "chrome", rot=(0, 0, 90))
        p.cyl(0.03, 0.06, (x, 0.31, -0.05), "chrome", rot=(0, 0, 90))
        for k in range(6):
            a = k * 30
            p.box((0.004, 0.52, 0.004), (x * 0.97, 0.31, -0.05), "chrome", rot=(a, 0, 0))
        p.tube((x * 0.8, 0.12, 0.28), (x * 0.8, 0.55, 0.22), 0.012, "chrome")
        p.tube((x * 0.8, 0.5, -0.24), (x * 0.8, 1.0, -0.28), 0.013, "chrome")
        p.tube((x * 0.8, 1.0, -0.28), (x * 0.8, 1.0, -0.38), 0.016, "rubber")
        p.tube((x * 0.8, 0.5, -0.24), (x * 0.8, 0.5, 0.25), 0.012, "chrome")
        p.tube((x * 0.8, 0.72, -0.22), (x * 0.8, 0.72, 0.12), 0.012, "chrome")
        p.box((0.05, 0.03, 0.28), (x * 0.8, 0.74, -0.05), "plastic_black")
        p.torus(0.055, 0.015, (x * 0.75, 0.07, 0.3), "rubber", rot=(0, 0, 90), seg=12, rseg=6)
        p.tube((x * 0.8, 0.13, 0.3), (x * 0.7, 0.05, 0.42), 0.01, "chrome")
        p.box((0.14, 0.01, 0.12), (x * 0.55, 0.05, 0.45), "plastic_black", rot=(10, 0, 0))
    p.box((0.44, 0.03, 0.42), (0, 0.51, 0.0), "leather_black")
    p.box((0.44, 0.4, 0.02), (0, 0.75, -0.25), "leather_black", rot=(-6, 0, 0))
    return p


def iv_stand():
    p = Prop("iv_stand")
    for i in range(5):
        p.push((0, 0.05, 0), (0, i * 72, 0))
        p.box((0.03, 0.03, 0.3), (0, 0, 0.15), "chrome")
        caster(p, 0, 0.29, -0.05, 0.025)
        p.pop()
    p.cyl(0.012, 1.9, (0, 1.0, 0), "chrome", seg=10)
    p.cyl(0.006, 0.3, (0, 1.95, 0), "chrome", rot=(0, 0, 90), seg=8)
    for x in (-0.15, 0.15):
        p.cyl(0.006, 0.06, (x, 1.92, 0), "chrome", seg=6)
    p.box((0.12, 0.2, 0.025), (0.15, 1.78, 0), "glass")
    p.tube((0.15, 1.68, 0), (0.05, 1.0, 0.04), 0.003, "glass", seg=6)
    return p


def linen_cart():
    p = Prop("linen_cart")
    for x in (-0.35, 0.35):
        for z in (-0.25, 0.25):
            p.cyl(0.015, 0.95, (x, 0.55, z), "chrome", seg=8)
            caster(p, x, z, 0.0, 0.04)
    p.box((0.72, 0.02, 0.52), (0, 0.12, 0), "chrome")
    p.box((0.72, 0.02, 0.02), (0, 1.0, -0.25), "chrome")
    p.box((0.72, 0.02, 0.02), (0, 1.0, 0.25), "chrome")
    p.box((0.66, 0.75, 0.46), (0, 0.58, 0), "curtain")
    p.box((0.5, 0.15, 0.35), (0.05, 1.0, 0.0), "sheet", rot=(5, 10, 3))
    return p


def exam_table():
    p = Prop("exam_table")
    p.box((0.6, 0.55, 1.7), (0, 0.28, 0.1), "metal_white")
    for z in (-0.3, 0.45):
        p.box((0.56, 0.01, 0.3), (0, 0.3, 0.955), "metal_cream")
    p.box((0.66, 0.1, 1.25), (0, 0.62, 0.32), "leather_teal")
    p.push((0, 0.62, -0.3), (25, 0, 0))
    p.box((0.66, 0.1, 0.62), (0, 0.0, -0.3), "leather_teal")
    p.pop()
    p.cyl(0.06, 0.62, (0, 0.95, -0.9), "paper", rot=(0, 0, 90))
    p.cyl(0.012, 0.7, (0, 0.95, -0.9), "chrome", rot=(0, 0, 90))
    p.box((0.52, 0.006, 1.25), (0, 0.673, 0.32), "paper")
    p.box((0.4, 0.2, 0.3), (0, 0.1, 1.15), "metal_white")
    return p


def exam_lamp():
    p = Prop("exam_lamp")
    p.cyl(0.24, 0.03, (0, 0.015, 0), "dark_metal", seg=20)
    p.cyl(0.015, 1.4, (0, 0.72, 0), "chrome")
    p.tube((0, 1.42, 0), (0, 1.55, 0.45), 0.013, "chrome")
    p.push((0, 1.5, 0.5), (40, 0, 0))
    p.cyl(0.08, 0.14, (0, 0, 0), "metal_white", seg=20, r_top=0.04)
    p.cyl(0.075, 0.01, (0, -0.07, 0), "glass", seg=20)
    p.pop()
    return p


def instrument_trolley():
    p = Prop("instrument_trolley")
    for x in (-0.28, 0.28):
        for z in (-0.18, 0.18):
            p.cyl(0.012, 0.85, (x, 0.5, z), "chrome", seg=8)
            caster(p, x, z, 0.0, 0.03)
    for y in (0.35, 0.9):
        p.box((0.6, 0.02, 0.4), (0, y, 0), "metal_white")
        for z in (-0.2, 0.2):
            p.box((0.6, 0.04, 0.01), (0, y + 0.02, z), "metal_white")
    p.torus(0.08, 0.02, (-0.12, 0.93, 0), "chrome", seg=16, rseg=6)
    for k in range(4):
        p.box((0.15, 0.005, 0.015), (0.12, 0.915, -0.08 + k * 0.04), "chrome", rot=(0, 10 * k, 0))
    return p


def sideboard():
    p = Prop("sideboard")
    p.box((1.2, 0.86, 0.5), (0, 0.45, 0), "metal_white")
    p.box((1.22, 0.03, 0.52), (0, 0.895, 0), "metal_cream")
    p.box((0.006, 0.7, 0.01), (0, 0.46, 0.252), "dark_metal")
    for x in (-0.06, 0.06):
        p.box((0.02, 0.1, 0.03), (x, 0.65, 0.26), "chrome")
    p.box((1.18, 0.08, 0.46), (0, 0.04, -0.01), "dark_metal")
    return p


def tin_box():
    p = Prop("tin_box")
    p.box((0.26, 0.01, 0.16), (0, 0.005, 0), "dark_metal")
    p.box((0.26, 0.07, 0.008), (0, 0.035, 0.076), "dark_metal")
    p.box((0.26, 0.07, 0.008), (0, 0.035, -0.076), "dark_metal")
    p.box((0.008, 0.07, 0.16), (0.126, 0.035, 0), "dark_metal")
    p.box((0.008, 0.07, 0.16), (-0.126, 0.035, 0), "dark_metal")
    p.push((0, 0.07, -0.08), (-110, 0, 0))
    p.box((0.26, 0.008, 0.16), (0, 0, 0.08), "dark_metal")
    p.pop()
    p.box((0.1, 0.04, 0.002), (0, 0.04, 0.081), "paper")
    return p


def trash_bin():
    p = Prop("trash_bin")
    p.cyl(0.17, 0.45, (0, 0.225, 0), "metal_cream", seg=20, r_top=0.18)
    p.torus(0.18, 0.01, (0, 0.45, 0), "metal_cream", seg=20, rseg=6)
    p.cyl(0.16, 0.01, (0, 0.38, 0), "soil", seg=20)
    p.box((0.12, 0.08, 0.1), (0.03, 0.45, 0.02), "paper", rot=(20, 30, 10))
    return p


def plant_dead():
    p = Prop("plant_dead")
    p.cyl(0.15, 0.36, (0, 0.18, 0), "terracotta", seg=18, r_top=0.21)
    p.cyl(0.19, 0.02, (0, 0.34, 0), "soil", seg=18)
    import random
    rnd = random.Random(3)
    for i in range(9):
        a = rnd.uniform(0, 360)
        tilt = rnd.uniform(10, 50)
        h = rnd.uniform(0.4, 0.9)
        p.push((0, 0.35, 0), (0, a, 0))
        p.push((0, 0, 0), (tilt, 0, 0))
        p.cyl(0.008, h, (0, h / 2, 0), "dead_plant", seg=6)
        p.box((0.06, 0.004, 0.12), (0.03, h * 0.8, 0.03), "dead_plant", rot=(-60, 30, 0))
        p.pop()
        p.pop()
    for i in range(6):
        p.box((0.06, 0.003, 0.1), (rnd.uniform(-0.4, 0.4), 0.002, rnd.uniform(-0.4, 0.4)), "dead_plant", rot=(0, rnd.uniform(0, 180), 0))
    return p


def table_low():
    p = Prop("table_low")
    p.box((1.0, 0.04, 0.55), (0, 0.42, 0), "wood")
    for x in (-0.45, 0.45):
        for z in (-0.22, 0.22):
            p.cyl(0.015, 0.4, (x, 0.2, z), "chrome", seg=8)
    import random
    rnd = random.Random(5)
    for i in range(4):
        c = rnd.choice(["red_plastic", "plastic_teal", "paper", "yellow_plastic"])
        p.box((0.21, 0.008, 0.28), (rnd.uniform(-0.3, 0.3), 0.444 + i * 0.008, rnd.uniform(-0.1, 0.1)), c, rot=(0, rnd.uniform(-40, 40), 0))
    return p


def wall_clock():
    p = Prop("wall_clock")
    p.cyl(0.17, 0.04, (0, 0, 0.02), "plastic_black", rot=(90, 0, 0), seg=28)
    p.cyl(0.155, 0.005, (0, 0, 0.041), "ceramic", rot=(90, 0, 0), seg=28)
    for k in range(12):
        a = math.radians(k * 30)
        p.box((0.008, 0.025, 0.003), (math.sin(a) * 0.13, math.cos(a) * 0.13, 0.045), "plastic_black", rot=(0, 0, -k * 30))
    # zastavené hodiny – 3:17
    p.push((0, 0, 0.05), (0, 0, -98))
    p.box((0.008, 0.09, 0.003), (0, 0.04, 0), "plastic_black")
    p.pop()
    p.push((0, 0, 0.053), (0, 0, -102))
    p.box((0.006, 0.12, 0.003), (0, 0.055, 0), "plastic_black")
    p.pop()
    p.push((0, 0, 0.056), (0, 0, -200))
    p.box((0.003, 0.13, 0.002), (0, 0.05, 0), "red_plastic")
    p.pop()
    return p


def tv_wall():
    p = Prop("tv_wall")
    p.box((0.2, 0.2, 0.02), (0, 0, 0.01), "dark_metal")
    p.box((0.05, 0.05, 0.35), (0, 0, 0.18), "dark_metal")
    p.push((0, -0.05, 0.42), (12, 0, 0))
    p.box((0.62, 0.45, 0.3), (0, 0, 0), "plastic_black")
    p.box((0.52, 0.38, 0.01), (0, 0.0, 0.152), "screen")
    p.pop()
    return p


def sink_mirror():
    p = Prop("sink_mirror")
    p.box((0.55, 0.14, 0.42), (0, 0.84, 0.21), "ceramic")
    p.box((0.42, 0.02, 0.3), (0, 0.9, 0.22), "metal_white")
    p.cyl(0.07, 0.75, (0, 0.38, 0.17), "ceramic", seg=16, r_top=0.09)
    p.cyl(0.015, 0.16, (0, 0.98, 0.06), "chrome", seg=8)
    p.tube((0, 1.05, 0.06), (0, 1.05, 0.18), 0.012, "chrome")
    for x in (-0.1, 0.1):
        p.cyl(0.02, 0.03, (x, 0.93, 0.05), "chrome", seg=8)
    p.box((0.5, 0.7, 0.015), (0, 1.55, 0.01), "mirror")
    p.box((0.54, 0.74, 0.01), (0, 1.55, 0.003), "metal_white")
    p.box((0.4, 0.015, 0.1), (0, 1.17, 0.05), "glass")
    return p


def radiator():
    p = Prop("radiator")
    n = 16
    for i in range(n):
        x = -0.48 + i * 0.064
        p.box((0.035, 0.6, 0.1), (x, 0.42, 0.05), "metal_cream")
    p.cyl(0.02, 1.04, (0, 0.72, 0.05), "metal_cream", rot=(0, 0, 90))
    p.cyl(0.02, 1.04, (0, 0.13, 0.05), "metal_cream", rot=(0, 0, 90))
    p.cyl(0.015, 0.15, (0.55, 0.12, 0.05), "chrome", rot=(0, 0, 90))
    return p


def cardboard_box():
    p = Prop("cardboard_box")
    p.box((0.5, 0.36, 0.36), (0, 0.18, 0), "cardboard")
    p.box((0.5, 0.01, 0.04), (0, 0.365, 0), "plastic_beige")
    p.push((0, 0.36, 0.18), (35, 0, 0))
    p.box((0.5, 0.004, 0.17), (0, 0, 0.085), "cardboard")
    p.pop()
    return p


def folding_screen():
    p = Prop("folding_screen")
    angles = [(-0.6, 30), (0.0, -30), (0.6, 30)]
    x = -0.85
    for i, (dx, ang) in enumerate([(0, 25), (0, -25), (0, 25)]):
        p.push((x, 0, 0), (0, ang, 0))
        for px in (0.0, 0.6):
            p.cyl(0.012, 1.75, (px, 0.88, 0), "chrome", seg=8)
        p.cyl(0.012, 0.6, (0.3, 1.74, 0), "chrome", rot=(0, 0, 90), seg=8)
        p.cyl(0.012, 0.6, (0.3, 0.2, 0), "chrome", rot=(0, 0, 90), seg=8)
        p.box((0.56, 1.5, 0.01), (0.3, 0.97, 0), "curtain")
        p.pop()
        x += 0.6 * math.cos(math.radians(ang))
    return p


def scale_weight():
    p = Prop("scale_weight")
    p.box((0.36, 0.07, 0.46), (0, 0.035, 0.05), "metal_white")
    p.box((0.3, 0.01, 0.3), (0, 0.075, 0.08), "rubber")
    p.cyl(0.025, 1.35, (0, 0.72, -0.15), "metal_white")
    p.box((0.3, 0.1, 0.06), (0, 1.38, -0.12), "metal_white")
    p.box((0.26, 0.006, 0.02), (0, 1.42, -0.09), "chrome")
    p.cyl(0.008, 0.4, (0, 1.6, -0.15), "chrome")
    p.box((0.18, 0.012, 0.03), (0.07, 1.8, -0.15), "chrome")
    return p


def bio_bin():
    p = Prop("bio_bin")
    p.box((0.32, 0.42, 0.28), (0, 0.21, 0), "yellow_plastic")
    p.box((0.34, 0.04, 0.3), (0, 0.44, 0), "red_plastic")
    p.cyl(0.03, 0.005, (0, 0.462, 0.05), "plastic_black", seg=12)
    return p


def ceiling_light():
    """Stropní zářivkové svítidlo. Počátek = strop; svítidlo visí dolů."""
    p = Prop("ceiling_light")
    p.box((0.62, 0.07, 1.24), (0, -0.035, 0), "metal_white")
    p.box((0.56, 0.015, 1.16), (0, -0.075, 0), "diffuser")
    for z in (-0.4, 0.0, 0.4):
        p.box((0.56, 0.02, 0.012), (0, -0.08, z), "metal_white")
    return p


def ceiling_light_hanging():
    p = Prop("ceiling_light_hanging")
    p.push((0, -0.05, 0.6), (-38, 0, 6))
    p.box((0.62, 0.07, 1.24), (0, -0.035, -0.62), "metal_white")
    p.box((0.56, 0.015, 1.16), (0, -0.075, -0.62), "diffuser")
    p.pop()
    p.tube((0.25, 0, -0.6), (0.2, -0.75, -0.3), 0.004, "plastic_black", seg=6)
    p.tube((-0.25, 0, -0.6), (-0.18, -0.7, -0.25), 0.004, "plastic_black", seg=6)
    return p


def door_leaf():
    """Křídlo nemocničních dveří, šířka 1.1 m, výška 2.12 m. Počátek = pant u podlahy, křídlo v +X."""
    p = Prop("door_leaf")
    w, h, t = 1.08, 2.12, 0.05
    p.box((w, h, t), (w / 2, h / 2, 0), "metal_cream")
    p.box((w - 0.04, 0.25, t + 0.006), (w / 2, 0.14, 0), "chrome")
    # malé okénko
    p.box((0.26, 0.5, t + 0.01), (w / 2, 1.55, 0), "glass")
    for dy in (-0.26, 0.26):
        p.box((0.32, 0.03, t + 0.012), (w / 2, 1.55 + dy, 0), "metal_white")
    for dx in (-0.145, 0.145):
        p.box((0.03, 0.55, t + 0.012), (w / 2 + dx, 1.55, 0), "metal_white")
    # kliky z obou stran
    for side in (-1, 1):
        p.box((0.06, 0.16, 0.012), (w - 0.1, 1.02, side * (t / 2 + 0.006)), "chrome")
        p.cyl(0.012, 0.05, (w - 0.1, 1.05, side * (t / 2 + 0.03)), "chrome", rot=(90, 0, 0), seg=8)
        p.cyl(0.011, 0.14, (w - 0.15, 1.05, side * (t / 2 + 0.055)), "chrome", rot=(0, 0, 90), seg=8)
    for y in (0.25, 1.9):
        p.cyl(0.012, 0.12, (0.0, y, 0), "chrome", seg=8)
    return p


def fuse_box_body():
    """Rozvodná skříň na zeď. Počátek = zeď, střed skříně ve výšce 0."""
    p = Prop("fuse_box_body")
    w, h, d = 0.62, 0.82, 0.18
    p.box((w, h, 0.01), (0, 0, 0.005), "metal_green")
    for x in (-w / 2, w / 2):
        p.box((0.012, h, d), (x, 0, d / 2), "metal_green")
    for y in (-h / 2, h / 2):
        p.box((w, 0.012, d), (0, y, d / 2), "metal_green")
    p.box((w - 0.08, h - 0.1, 0.01), (0, 0, 0.05), "dark_metal")
    # tři patice pojistek
    for i, x in enumerate((-0.16, 0.0, 0.16)):
        p.box((0.09, 0.2, 0.05), (x, 0.17, 0.08), "fuse_ceramic")
        p.box((0.05, 0.03, 0.03), (x, 0.29, 0.1), "chrome")
        p.box((0.05, 0.03, 0.03), (x, 0.05, 0.1), "chrome")
    # štítek hlavního jističe
    p.box((0.2, 0.22, 0.04), (0.0, -0.2, 0.07), "plastic_black")
    p.box((0.15, 0.04, 0.005), (0.0, -0.05, 0.1), "paper")
    p.cyl(0.012, 0.03, (0.24, -0.33, 0.1), "lamp_red", rot=(90, 0, 0), seg=10)
    return p


def fuse_box_door():
    p = Prop("fuse_box_door")
    w, h = 0.62, 0.82
    p.box((w, h, 0.015), (w / 2, 0, 0), "metal_green")
    p.box((0.03, 0.12, 0.03), (w - 0.06, 0, 0.02), "chrome")
    p.box((0.22, 0.14, 0.003), (w / 2, 0.22, 0.009), "yellow_plastic")
    p.box((0.05, 0.06, 0.003), (w / 2, 0.22, 0.011), "plastic_black", rot=(0, 0, 45))
    for y in (-0.3, 0.3):
        p.cyl(0.01, 0.05, (0, y, 0.0), "chrome", seg=8)
    return p


def fuse_lever():
    p = Prop("fuse_lever")
    p.cyl(0.02, 0.12, (0, 0, 0), "chrome", rot=(0, 0, 90), seg=10)
    p.box((0.03, 0.03, 0.14), (0, 0, 0.07), "red_plastic")
    p.box((0.08, 0.035, 0.035), (0, 0, 0.14), "red_plastic")
    return p


def fuse():
    p = Prop("fuse")
    p.cyl(0.018, 0.08, (0, 0, 0), "fuse_ceramic", rot=(0, 0, 90), seg=14)
    for x in (-0.045, 0.045):
        p.cyl(0.02, 0.014, (x, 0, 0), "chrome", rot=(0, 0, 90), seg=14)
        p.box((0.006, 0.03, 0.012), (x * 1.25, 0, 0), "brass")
    p.box((0.012, 0.012, 0.004), (0, 0, 0.018), "red_plastic")
    return p


def key():
    p = Prop("key")
    p.torus(0.016, 0.004, (0, 0.004, 0), "brass", seg=16, rseg=6)
    p.box((0.055, 0.004, 0.008), (0.045, 0.004, 0), "brass")
    for x, l in ((0.06, 0.01), (0.07, 0.007)):
        p.box((0.004, 0.004, l), (x, 0.004, l / 2 + 0.003), "brass")
    p.torus(0.014, 0.002, (-0.028, 0.002, 0), "chrome", rot=(0, 0, 0), seg=14, rseg=5)
    p.box((0.045, 0.004, 0.025), (-0.06, 0.003, 0.0), "red_plastic", rot=(0, 15, 0))
    return p


def call_panel():
    """Panel sesterského zvonku na zeď (u postele)."""
    p = Prop("call_panel")
    p.box((0.16, 0.24, 0.04), (0, 0, 0.02), "plastic_beige")
    p.cyl(0.025, 0.02, (0, 0.05, 0.045), "red_plastic", rot=(90, 0, 0), seg=14)
    p.cyl(0.015, 0.012, (0, -0.06, 0.045), "lamp_red", rot=(90, 0, 0), seg=12)
    p.tube((0.05, -0.12, 0.03), (0.08, -0.55, 0.06), 0.006, "plastic_beige", seg=6)
    p.box((0.04, 0.1, 0.03), (0.08, -0.6, 0.06), "plastic_beige")
    return p


def elevator():
    p = Prop("elevator")
    p.box((1.5, 2.4, 0.06), (0, 1.2, 0.03), "metal_white")
    p.box((1.2, 2.15, 0.02), (0, 1.075, 0.065), "chrome")
    p.box((0.006, 2.15, 0.025), (0, 1.075, 0.07), "dark_metal")
    p.box((1.6, 0.25, 0.08), (0, 2.5, 0.04), "metal_white")
    p.box((0.12, 0.25, 0.02), (0.95, 1.2, 0.01), "chrome")
    for y in (1.25, 1.15):
        p.cyl(0.02, 0.01, (0.95, y, 0.025), "plastic_black", rot=(90, 0, 0), seg=10)
    p.box((0.28, 0.2, 0.002), (0.0, 1.35, 0.077), "paper", rot=(0, 0, -6))
    return p


def double_door_chained():
    p = Prop("double_door_chained")
    for side in (-1, 1):
        x = side * 0.53
        p.box((1.04, 2.3, 0.05), (x, 1.15, 0), "metal_cream")
        p.box((0.3, 0.45, 0.06), (x, 1.6, 0), "glass")
        p.box((0.6, 0.04, 0.05), (x, 1.0, 0.05), "chrome")
        p.box((0.98, 0.25, 0.056), (x, 0.14, 0), "chrome")
        p.cyl(0.015, 0.25, (side * 0.12, 1.05, 0.08), "chrome", seg=8)
    # řetěz mezi madly
    for k in range(9):
        y = 1.15 - abs(k - 4) * 0.025
        p.torus(0.025, 0.006, (-0.2 + k * 0.05, y, 0.1), "dark_metal", rot=(0, 0, 90 if k % 2 else 0), seg=12, rseg=5)
    p.box((0.07, 0.08, 0.03), (0.0, 1.0, 0.12), "brass")
    p.torus(0.022, 0.006, (0.0, 1.06, 0.12), "chrome", rot=(90, 0, 0), seg=12, rseg=5)
    return p


def exit_sign():
    p = Prop("exit_sign")
    p.box((0.62, 0.22, 0.06), (0, 0, 0.03), "plastic_beige")
    p.box((0.58, 0.18, 0.005), (0, 0, 0.062), "lamp_green")
    return p


def whiteboard():
    p = Prop("whiteboard")
    p.box((1.4, 0.92, 0.025), (0, 0, 0.0125), "chrome")
    p.box((1.34, 0.86, 0.01), (0, 0, 0.026), "ceramic")
    p.box((0.9, 0.03, 0.06), (0, -0.47, 0.04), "chrome")
    p.cyl(0.01, 0.12, (0.2, -0.45, 0.04), "red_plastic", rot=(0, 0, 90), seg=8)
    return p


# ----------------------------------------------------------------- spuštění
BUILDERS = [
    lambda: bed("bed", True, False),
    lambda: bed("bed_lump", True, True),
    lambda: bed("bed_bare", False, False),
    nightstand,
    lambda: chair("chair", "plastic_teal"),
    chair_row,
    office_chair,
    desk,
    reception_counter,
    crt_monitor,
    locker_bank,
    med_cabinet,
    shelf_binders,
    gurney,
    wheelchair,
    iv_stand,
    linen_cart,
    exam_table,
    exam_lamp,
    instrument_trolley,
    sideboard,
    tin_box,
    trash_bin,
    plant_dead,
    table_low,
    wall_clock,
    tv_wall,
    sink_mirror,
    radiator,
    cardboard_box,
    folding_screen,
    scale_weight,
    bio_bin,
    ceiling_light,
    ceiling_light_hanging,
    door_leaf,
    fuse_box_body,
    fuse_box_door,
    fuse_lever,
    fuse,
    key,
    call_panel,
    elevator,
    double_door_chained,
    exit_sign,
    whiteboard,
]


def main():
    print("Explore Abandoned Hospital – export modelů do", OUT)
    cols = 8
    ok, failed = 0, []
    for i, build in enumerate(BUILDERS):
        try:
            prop = build()
            small = prop.name in ("fuse", "key", "fuse_lever")
            prop.finish(bevel=0.0015 if small else 0.006, grid_pos=((i % cols) * 3.0, -(i // cols) * 3.0))
            ok += 1
        except Exception as e:  # pokračuj s dalšími modely
            import traceback
            traceback.print_exc()
            failed.append(getattr(build, "__name__", str(i)))
    print("Hotovo: %d modelů, chyby: %s" % (ok, failed or "žádné"))
    return ok, failed


RESULT = main()
