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
import random as _random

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



def orient_outward(bm):
    """Otočí ven každý ostrov plošek, který má normály dovnitř.
    Kostky a válce z bmesh mají správné pořadí vrcholů už od vzniku. Dřívější
    recalc_face_normals se u ostrovů slepených z dotýkajících se dílů (po remove_doubles)
    spletl a některé díly otočil naruby – zezadu odříznuté stěny pak byly vidět skrz.
    Tady rozhoduje znaménko objemu: záporný objem = ostrov je naruby."""
    bm.faces.index_update()
    bm.faces.ensure_lookup_table()
    seen = set()
    for f0 in bm.faces:
        if f0.index in seen:
            continue
        island, stack = [], [f0]
        seen.add(f0.index)
        while stack:
            f = stack.pop()
            island.append(f)
            for v in f.verts:
                for g in v.link_faces:
                    if g.index not in seen:
                        seen.add(g.index)
                        stack.append(g)
        vol = 0.0
        for f in island:
            vs = [v.co for v in f.verts]
            for i in range(1, len(vs) - 1):
                vol += vs[0].dot(vs[i].cross(vs[i + 1]))
        if vol < -1e-9:
            bmesh.ops.reverse_faces(bm, faces=island)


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
        self.torus_m(R, r, xform(pos, rot), mat, seg, rseg)

    def torus_m(self, R, r, matrix, mat, seg=24, rseg=8):
        """Prstenec s libovolnou transformací (osa prstence = lokální Y)."""
        m = self.stack[-1] @ matrix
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

    def sphere(self, r, pos, mat, scale=(1, 1, 1), rot=(0, 0, 0), seg=16, rings=10):
        m = self.stack[-1] @ xform(pos, rot, scale)
        res = bmesh.ops.create_uvsphere(self.bm, u_segments=seg, v_segments=rings, radius=r, matrix=m)
        self._assign(res["verts"], mat)

    def capsule(self, a, b, r, mat, r2=None, seg=12):
        """Kapsle (trubka se zakulacenými konci) – kosti a končetiny organických tvarů."""
        r2 = r if r2 is None else r2
        a, b = Vector(a), Vector(b)
        d = b - a
        q = Vector((0, 1, 0)).rotation_difference(d.normalized())
        m = self.stack[-1] @ Matrix.Translation((a + b) / 2) @ q.to_matrix().to_4x4() @ CYL_UP
        res = bmesh.ops.create_cone(self.bm, cap_ends=True, cap_tris=False, segments=seg,
                                    radius1=r, radius2=r2, depth=d.length, matrix=m)
        self._assign(res["verts"], mat)
        self.sphere(r, tuple(a), mat, seg=seg, rings=8)
        self.sphere(r2, tuple(b), mat, seg=seg, rings=8)

    def finish(self, bevel=0.006, grid_pos=(0, 0), remesh=0.0, smooth=0, subsurf=0, do_export=True, location=(0, 0, 0), sharp=True):
        bm = self.bm
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0001)
        # vrcholy jsou v souřadnicích Godotu relativně k "location" (také v Godotu)
        bm.transform(Matrix.Translation(-Vector(location)))
        bm.transform(G2B)
        orient_outward(bm)
        me = bpy.data.meshes.new(self.name)
        bm.to_mesh(me)
        bm.free()
        for mname in self.mats:
            me.materials.append(get_material(mname))
        try:
            me.shade_smooth()
            if sharp:
                me.set_sharp_from_angle(angle=math.radians(35))
        except Exception:
            for p in me.polygons:
                p.use_smooth = not sharp
        obj = bpy.data.objects.new(self.name, me)
        COLL.objects.link(obj)
        if remesh > 0:
            mod = obj.modifiers.new("Remesh", "REMESH")
            mod.mode = "VOXEL"
            mod.voxel_size = remesh
            try:
                mod.use_smooth_shade = True
            except Exception:
                pass
        if smooth > 0:
            mod = obj.modifiers.new("Smooth", "SMOOTH")
            mod.factor = 0.9
            mod.iterations = smooth
        if subsurf > 0:
            mod = obj.modifiers.new("Subsurf", "SUBSURF")
            mod.levels = subsurf
            mod.render_levels = subsurf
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
        gl = Vector(location)
        obj.location = G2B @ gl
        if do_export:
            export(obj)
            obj.location = (grid_pos[0], grid_pos[1], 0)
        return obj


def parent_to(child, parent):
    bpy.context.view_layer.update()
    child.parent = parent
    child.matrix_parent_inverse = parent.matrix_world.inverted()


def export_group(name, root, children, grid_pos=(0, 0), extra=()):
    """Exportuje víc objektů jako jeden model s hierarchií (root -> děti)."""
    for c in children:
        parent_to(c, root)
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    for o in [root] + list(children) + list(extra):
        o.select_set(True)
    bpy.context.view_layer.objects.active = root
    path = os.path.join(OUT, name + ".glb")
    kwargs = dict(filepath=path, export_format="GLB", use_selection=True, export_apply=True)
    try:
        bpy.ops.export_scene.gltf(**kwargs, export_yup=True)
    except TypeError:
        bpy.ops.export_scene.gltf(**kwargs)
    print("  export:", path)
    root.location = (grid_pos[0], grid_pos[1], root.location.z)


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
    p.cyl(r, 0.024, (x, y + r, z), "rubber", rot=(0, 0, 90), seg=12)


def bottle(p, x, y, z, r, h, mat, cap="plastic_black", kind=0):
    """Lahev postavená dnem na y. kind 0 = lahev se zúženým hrdlem, 1 = rozprašovač,
    2 = kanystr. Vrací výšku. Všechny díly sdílí stejnou osu (víčko nikdy neujede)."""
    if kind == 2:
        p.box((r * 2.0, h * 0.85, r * 1.3), (x, y + h * 0.425, z), mat)
        p.cyl(r * 0.28, h * 0.1, (x + r * 0.55, y + h * 0.9, z), cap, seg=10)
        p.box((r * 0.9, h * 0.06, r * 0.35), (x - r * 0.35, y + h * 0.88, z), mat)
        p.box((r * 1.2, h * 0.32, 0.002), (x, y + h * 0.45, z + r * 0.65 + 0.001), "paper")
        return h
    body = h * 0.68
    p.cyl(r, body, (x, y + body / 2, z), mat, seg=16)
    p.cyl(r, h * 0.12, (x, y + body + h * 0.06, z), mat, seg=16, r_top=r * 0.42)
    p.cyl(r * 0.4, h * 0.08, (x, y + body + h * 0.16, z), mat, seg=12)
    top = y + body + h * 0.2
    p.cyl(r + 0.0015, body * 0.5, (x, y + body * 0.42, z), "paper", seg=16)
    if kind == 1:
        p.cyl(r * 0.45, 0.02, (x, top + 0.01, z), cap, seg=12)
        p.box((r * 0.9, 0.035, r * 1.6), (x, top + 0.037, z + r * 0.3), cap)
        p.box((r * 0.5, 0.03, r * 0.35), (x, top + 0.01, z + r * 0.85), cap, rot=(25, 0, 0))
        return top + 0.055 - y
    p.cyl(r * 0.46, h * 0.07, (x, top + h * 0.035, z), cap, seg=12)
    return top + h * 0.07 - y


def carton(p, x, y, z, w, h, d, rot_y=0.0, label=True, mat="cardboard"):
    """Krabice s lepicí páskou a štítkem. Spodní střed v (x, y, z)."""
    p.push((x, y, z), (0, rot_y, 0))
    p.box((w, h, d), (0, h / 2, 0), mat)
    p.box((0.05, 0.002, d + 0.002), (0, h + 0.001, 0), "plastic_beige")
    p.box((0.05, h * 0.3, 0.002), (0, h * 0.85, d / 2 + 0.001), "plastic_beige")
    if label and w > 0.15:
        p.box((w * 0.35, h * 0.25, 0.002), (-w * 0.2, h * 0.45, d / 2 + 0.001), "paper")
    p.pop()


def fill_row(p, rnd, x0, x1, y, zc, depth, height, palette, mode="supplies"):
    """Zaplní polici předměty tak, aby nic nepřesáhlo hranice x0..x1 a hloubku police.
    mode: supplies (lahve, kanystry, krabice, role), binders (šanony), records (archivní krabice)."""
    x = x0 + rnd.uniform(0.0, 0.03)
    last_upright = None
    while True:
        r = rnd.random()
        if mode == "binders":
            if r < 0.78:
                w = rnd.choice([0.045, 0.06, 0.075])
                h = min(height - 0.03, rnd.choice([0.29, 0.31, 0.31]))
                if x + w > x1:
                    break
                c = rnd.choice(palette)
                d = min(depth - 0.03, 0.26)
                p.box((w, h, d), (x + w / 2, y + h / 2, zc), c)
                p.box((w * 0.62, 0.06, 0.002), (x + w / 2, y + h * 0.72, zc + d / 2 + 0.001), "paper")
                p.cyl(0.009, 0.003, (x + w / 2, y + h * 0.25, zc + d / 2 + 0.0015), "plastic_black", rot=(90, 0, 0), seg=10)
                last_upright = x + w
                x += w + 0.002
            elif r < 0.9:
                w, h, d = 0.3, min(0.22, height - 0.04), min(depth - 0.04, 0.28)
                if x + w > x1:
                    break
                carton(p, x + w / 2, y, zc, w, h, d)
                x += w + 0.01
            else:
                x += rnd.uniform(0.06, 0.12)
                if x > x1:
                    break
        elif mode == "records":
            if r < 0.7:
                w = rnd.uniform(0.25, 0.33)
                h = min(height - 0.05, 0.27)
                d = min(depth - 0.03, 0.36)
                if x + w > x1:
                    break
                p.push((x + w / 2, y, zc), (0, rnd.uniform(-2.5, 2.5), 0))
                p.box((w, h, d), (0, h / 2, 0), "cardboard")
                p.box((w + 0.006, 0.03, d + 0.006), (0, h - 0.015, 0), "cardboard")
                p.box((0.07, 0.025, 0.003), (0, h * 0.62, d / 2 + 0.002), "plastic_black")
                p.box((0.1, 0.06, 0.002), (0, h * 0.35, d / 2 + 0.002), "paper")
                p.pop()
                x += w + 0.015
            elif r < 0.88:
                n = rnd.randint(3, 6)
                w = n * 0.035
                h = min(height - 0.05, 0.3)
                if x + w > x1:
                    break
                for k in range(n):
                    p.box((0.03, h, min(depth - 0.05, 0.31)), (x + 0.017 + k * 0.035, y + h / 2, zc), rnd.choice(["paper", "plastic_beige", "fabric_brown", "plastic_teal"]))
                x += w + 0.01
            else:
                x += rnd.uniform(0.08, 0.16)
                if x > x1:
                    break
        else:  # supplies
            if r < 0.55:
                rad = rnd.choice([0.035, 0.04, 0.045])
                h = min(height - 0.04, rnd.uniform(0.17, 0.27))
                w = rad * 2
                if x + w > x1:
                    break
                kind = 1 if rnd.random() < 0.3 else 0
                z = zc + rnd.uniform(-depth / 2 + rad + 0.02, depth / 2 - rad - 0.02 - (0.03 if kind == 1 else 0))
                bottle(p, x + rad, y, z, rad, h, rnd.choice(palette), rnd.choice(["plastic_black", "ceramic", "red_plastic"]), kind)
                x += w + 0.012
            elif r < 0.7:
                w, h = 0.13, min(height - 0.04, 0.24)
                if x + w > x1:
                    break
                bottle(p, x + w / 2, y, zc, w / 2, h, rnd.choice(palette), "red_plastic", 2)
                x += w + 0.015
            elif r < 0.88:
                w = rnd.uniform(0.16, 0.24)
                h = min(height - 0.03, rnd.uniform(0.11, 0.18))
                d = min(depth - 0.04, rnd.uniform(0.2, 0.3))
                if x + w > x1:
                    break
                carton(p, x + w / 2, y, zc, w, h, d, rnd.uniform(-3, 3))
                x += w + 0.012
            elif r < 0.95:
                # role papírových utěrek
                w = 0.11
                if x + w > x1:
                    break
                for k in range(2):
                    p.cyl(0.05, 0.1, (x + 0.055, y + 0.05 + k * 0.1, zc), "paper", seg=14)
                    p.cyl(0.018, 0.102, (x + 0.055, y + 0.05 + k * 0.1, zc), "cardboard", seg=10)
                x += w + 0.01
            else:
                x += rnd.uniform(0.05, 0.12)
                if x > x1:
                    break
    return last_upright


def chain_link(p, pos, tangent, axis, mat="dark_metal", R=0.016, r=0.0045, stretch=1.45):
    """Oválné oko řetězu: rovina oka obsahuje tečnu a je kolmá na 'axis'."""
    t = Vector(tangent).normalized()
    a = Vector(axis)
    a = (a - t * a.dot(t)).normalized()
    b = t.cross(a)
    m = Matrix(((t.x * stretch, a.x, b.x, pos[0]), (t.y * stretch, a.y, b.y, pos[1]), (t.z * stretch, a.z, b.z, pos[2]), (0, 0, 0, 1)))
    p.torus_m(R, r, m, mat, seg=14, rseg=6)


def lever_handle(p, x, y, z_face, side, mat="chrome", reach=-1):
    """Klika s rozetou na ploše dveří (z_face = povrch, side = +1/-1 směr ven)."""
    p.cyl(0.028, 0.008, (x, y, z_face + side * 0.004), mat, rot=(90, 0, 0), seg=16)
    p.cyl(0.011, 0.05, (x, y, z_face + side * 0.03), mat, rot=(90, 0, 0), seg=10)
    p.tube((x, y, z_face + side * 0.055), (x + reach * 0.13, y - 0.005, z_face + side * 0.06), 0.011, mat, seg=10)
    p.sphere(0.012, (x + reach * 0.13, y - 0.005, z_face + side * 0.06), mat, seg=10, rings=6)
    p.box((0.032, 0.07, 0.006), (x, y - 0.1, z_face + side * 0.003), mat)
    p.box((0.008, 0.018, 0.002), (x, y - 0.1, z_face + side * 0.0065), "plastic_black")


def leaf_with_window(p, w, h, t, cx, cy, ww, wh, mat):
    """Deska dveří s otvorem pro sklo (4 díly kolem okna). Křídlo leží v x 0..w."""
    x0, x1 = cx - ww / 2, cx + ww / 2
    y0, y1 = cy - wh / 2, cy + wh / 2
    p.box((x0, h, t), (x0 / 2, h / 2, 0), mat)
    p.box((w - x1, h, t), ((x1 + w) / 2, h / 2, 0), mat)
    p.box((ww, y0, t), (cx, y0 / 2, 0), mat)
    p.box((ww, h - y1, t), (cx, (y1 + h) / 2, 0), mat)
    p.box((ww, wh, 0.008), (cx, cy, 0), "glass")


def bed(name="bed", sheet=True, lump=False):
    p = Prop(name)
    # rám s kolečky
    p.box((0.94, 0.06, 1.96), (0, 0.47, 0), "metal_white")
    for x in (-0.45, 0.45):
        p.box((0.04, 0.1, 1.96), (x, 0.47, 0), "metal_white")
    for x in (-0.42, 0.42):
        for z in (-0.9, 0.9):
            p.cyl(0.022, 0.36, (x, 0.26, z), "metal_white", seg=12)
            caster(p, x, z, 0.0)
    p.box((0.84, 0.03, 0.03), (0, 0.2, -0.9), "metal_white")
    p.box((0.84, 0.03, 0.03), (0, 0.2, 0.9), "metal_white")
    p.tube((0, 0.2, -0.9), (0, 0.2, 0.9), 0.015, "metal_white")
    # matrace (lehce zvednutá hlava)
    p.box((0.88, 0.15, 1.5), (0, 0.575, 0.2), "mattress")
    p.push((0, 0.5, -0.55), (-12, 0, 0))
    p.box((0.88, 0.15, 0.44), (0, 0.075, -0.22), "mattress")
    p.pop()
    top = 0.65
    if sheet:
        # prostěradlo + deka se záhybem, převis po stranách
        p.box((0.9, 0.012, 1.5), (0, top + 0.006, 0.2), "sheet")
        for sx in (-1, 1):
            p.box((0.012, 0.13, 1.42), (sx * 0.458, top - 0.057, 0.22), "sheet")
        p.box((0.92, 0.04, 0.9), (0, top + 0.03, 0.45), "sheet")
        p.box((0.92, 0.05, 0.2), (0, top + 0.035, -0.06), "sheet", rot=(-4, 0, 0))
        p.box((0.92, 0.17, 0.012), (0, top - 0.055, 0.955), "sheet")
        # polštář
        p.push((0, 0.5, -0.55), (-12, 0, 0))
        p.sphere(1.0, (0, 0.2, -0.24), "sheet", scale=(0.3, 0.06, 0.17), seg=20, rings=10)
        p.pop()
    if lump:
        # tvar těla pod přikrývkou
        p.sphere(1.0, (0.03, top + 0.07, 0.15), "sheet", scale=(0.22, 0.1, 0.42), seg=20, rings=10)
        p.sphere(1.0, (0.0, top + 0.06, 0.62), "sheet", scale=(0.2, 0.07, 0.32), seg=18, rings=8)
        p.sphere(1.0, (0.0, top + 0.05, -0.35), "sheet", scale=(0.12, 0.08, 0.11), seg=16, rings=8)
    # čela postele (trubky + výplň), postranice
    for z, hh in ((-1.0, 1.08), (1.0, 0.92)):
        for x in (-0.45, 0.45):
            p.cyl(0.025, hh - 0.3, (x, 0.3 + (hh - 0.3) / 2, z), "metal_white", seg=12)
            p.sphere(0.03, (x, hh, z), "metal_white", seg=12, rings=6)
        p.tube((-0.45, hh - 0.04, z), (0.45, hh - 0.04, z), 0.02, "metal_white", seg=12)
        p.box((0.84, hh - 0.55, 0.025), (0, 0.48 + (hh - 0.55) / 2, z), "metal_cream")
    # postranice: vpravo zvednutá, vlevo sklopená
    for z in (-0.55, 0.25):
        p.cyl(0.012, 0.26, (0.49, 0.62, z), "chrome", seg=8)
    for y in (0.74, 0.66):
        p.tube((0.49, y, -0.65), (0.49, y, 0.35), 0.014, "chrome")
    for y in (0.42, 0.36):
        p.tube((-0.49, y, -0.6), (-0.49, y, 0.3), 0.012, "chrome")
    return p


def nightstand():
    p = Prop("nightstand")
    p.box((0.46, 0.66, 0.43), (0, 0.39, -0.01), "metal_cream")
    p.box((0.42, 0.06, 0.4), (0, 0.03, -0.02), "dark_metal")
    p.box((0.5, 0.025, 0.47), (0, 0.735, 0), "metal_white")
    p.box((0.42, 0.16, 0.012), (0, 0.6, 0.206), "metal_white")
    p.box((0.13, 0.018, 0.022), (0, 0.6, 0.222), "chrome")
    p.box((0.42, 0.4, 0.012), (0, 0.3, 0.206), "metal_white")
    p.box((0.018, 0.12, 0.022), (0.17, 0.33, 0.222), "chrome")
    p.box((0.46, 0.008, 0.004), (0, 0.505, 0.212), "dark_metal")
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
    """Recepční pult ve tvaru L. Přední strana míří do +Z, boční rameno vlevo (-X) dozadu.
    Všechny díly na sebe navazují bez ploch ve stejné rovině (žádné prosvítání)."""
    p = Prop("reception_counter")
    H = 1.05
    # přední stěna pultu (dřevo) s tmavými spárami a zapuštěným soklem
    p.box((3.66, H - 0.08, 0.06), (0, 0.08 + (H - 0.08) / 2, 0.27), "wood")
    p.box((3.6, 0.08, 0.04), (0, 0.04, 0.255), "dark_metal")
    for x in (-1.2, -0.4, 0.4, 1.2):
        p.box((0.018, H - 0.2, 0.004), (x, 0.62, 0.302), "dark_metal")
    # horní římsa
    p.box((3.74, 0.04, 0.42), (0, H + 0.02, 0.16), "wood")
    p.box((3.74, 0.012, 0.012), (0, H - 0.006, 0.364), "dark_metal")
    # pravé čelo
    p.box((0.06, H, 0.66), (1.8, H / 2, -0.09), "wood")
    # pracovní deska za pultem s korpusem
    p.box((3.5, 0.66, 0.56), (0.02, 0.38, -0.1), "metal_cream")
    p.box((3.44, 0.05, 0.5), (0.02, 0.025, -0.12), "dark_metal")
    p.box((3.52, 0.03, 0.62), (0.02, 0.725, -0.1), "wood")
    # zásuvkový kontejner (čela míří k recepční, do -Z)
    for k, y in enumerate((0.58, 0.4, 0.2)):
        p.box((0.44, 0.16 if k < 2 else 0.22, 0.012), (1.35, y, -0.386), "metal_white")
        p.box((0.12, 0.018, 0.022), (1.35, y + 0.04, -0.4), "chrome")
    # levé rameno L (jde dozadu)
    p.box((0.06, H, 2.3), (-1.8, H / 2, -0.85), "wood")
    p.box((0.42, 0.04, 2.36), (-1.76, H + 0.02, -0.86), "wood")
    p.box((0.56, 0.66, 1.86), (-1.48, 0.38, -1.1), "metal_cream")
    p.box((0.6, 0.03, 1.92), (-1.48, 0.725, -1.1), "wood")
    p.box((0.62, H, 0.06), (-1.5, H / 2, -2.03), "wood")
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
    w, D, H = 0.42, 0.46, 1.84
    T = n * w
    y0 = 0.1
    fz = D / 2
    p.box((T, H, 0.012), (0, y0 + H / 2, -D / 2 + 0.006), "metal_green")
    for x in (-T / 2 + 0.008, T / 2 - 0.008):
        p.box((0.016, H, D), (x, y0 + H / 2, 0), "metal_green")
    p.box((T + 0.02, 0.022, D + 0.02), (0, y0 + H + 0.011, 0.005), "metal_green")
    p.box((T, 0.016, D), (0, y0 + 0.008, 0), "metal_green")
    p.box((T - 0.06, y0, D - 0.08), (0, y0 / 2, -0.02), "dark_metal")
    for i in range(1, n):
        p.box((0.012, H, D - 0.02), (-T / 2 + i * w, y0 + H / 2, -0.01), "metal_green")
        p.box((0.03, H, 0.012), (-T / 2 + i * w, y0 + H / 2, fz - 0.006), "metal_green")
    # rámeček čela
    p.box((T, 0.03, 0.012), (0, y0 + H - 0.015, fz - 0.006), "metal_green")
    p.box((T, 0.03, 0.012), (0, y0 + 0.031, fz - 0.006), "metal_green")
    for i in range(n):
        x = -T / 2 + w / 2 + i * w
        dw, dh = w - 0.036, H - 0.07
        dy = y0 + 0.035
        if i == 1:
            # vnitřek pootevřené skříňky
            p.box((w - 0.03, H - 0.05, 0.004), (x, y0 + H / 2, -D / 2 + 0.014), "dark_metal")
            p.box((w - 0.03, 0.012, D - 0.06), (x, y0 + H - 0.3, -0.01), "metal_green")
            p.tube((x - w / 2 + 0.02, y0 + H - 0.36, -0.02), (x + w / 2 - 0.02, y0 + H - 0.36, -0.02), 0.007, "chrome")
            # ramínko a plášť
            p.tube((x, y0 + H - 0.36, -0.02), (x, y0 + H - 0.42, -0.02), 0.003, "chrome", seg=6)
            p.tube((x - 0.15, y0 + H - 0.47, -0.02), (x, y0 + H - 0.42, -0.02), 0.005, "wood", seg=6)
            p.tube((x + 0.15, y0 + H - 0.47, -0.02), (x, y0 + H - 0.42, -0.02), 0.005, "wood", seg=6)
            p.box((0.32, 0.05, 0.09), (x, y0 + H - 0.485, -0.02), "sheet")
            p.box((0.3, 0.72, 0.07), (x, y0 + H - 0.86, -0.02), "sheet", rot=(0, 0, 1.5))
            p.box((0.07, 0.55, 0.06), (x - 0.15, y0 + H - 0.78, -0.02), "sheet", rot=(0, 0, 4))
            p.box((0.07, 0.55, 0.06), (x + 0.15, y0 + H - 0.78, -0.02), "sheet", rot=(0, 0, -4))
            p.box((0.08, 0.1, 0.004), (x - 0.06, y0 + H - 0.72, 0.017), "paper")
            # boty na dně
            for sx in (-0.07, 0.07):
                p.box((0.09, 0.07, 0.25), (x + sx, y0 + 0.05, 0.0), "leather_black")
            # dvířka na pantu u pravé hrany, pootevřená ven
            hinge = x + w / 2 - 0.018
            p.push((hinge, 0, fz + 0.01), (0, 34, 0))
            locker_door(p, -dw / 2, dy, dw, dh, hinge_left=False)
            p.pop()
        else:
            p.push((0, 0, fz + 0.01))
            locker_door(p, x, dy, dw, dh, hinge_left=True)
            p.pop()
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
        p.box((0.42, 1.71, 0.01), (x, 0.97, 0.205), "glass")
        p.box((0.43, 0.03, 0.025), (x, 1.845, 0.205), "metal_white")
        p.box((0.43, 0.03, 0.025), (x, 0.11, 0.205), "metal_white")
    p.box((0.02, 0.1, 0.03), (-0.03, 1.0, 0.225), "chrome")
    p.box((0.02, 0.1, 0.03), (0.03, 1.0, 0.225), "chrome")
    return p


def shelf_binders():
    p = Prop("shelf_binders")
    rnd = _random.Random(9)
    W, D, H = 1.0, 0.34, 1.82
    for x in (-W / 2 + 0.012, W / 2 - 0.012):
        p.box((0.024, H, D), (x, H / 2, 0), "metal_cream")
    p.box((W, 0.024, D), (0, H - 0.012, 0), "metal_cream")
    p.box((W - 0.048, 0.08, 0.02), (0, 0.04, D / 2 - 0.02), "metal_cream")
    p.box((W - 0.048, H - 0.03, 0.008), (0, H / 2, -D / 2 + 0.004), "metal_cream")
    shelves = (0.08, 0.5, 0.92, 1.34)
    for k, y in enumerate(shelves):
        p.box((W - 0.048, 0.02, D - 0.01), (0, y, 0.0), "metal_cream")
        p.box((W - 0.048, 0.035, 0.012), (0, y - 0.0075, D / 2 - 0.01), "metal_cream")
        top = shelves[k + 1] - 0.01 if k + 1 < len(shelves) else H - 0.024
        fill_row(p, rnd, -W / 2 + 0.03, W / 2 - 0.03, y + 0.01, 0.0, D - 0.02, top - y - 0.01,
                 ["plastic_teal", "red_plastic", "plastic_black", "plastic_beige", "yellow_plastic", "blue_plastic"], "binders")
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
            p.cyl(0.014, 0.9, (x, 0.55, z), "chrome", seg=10)
            caster(p, x, z, 0.0, 0.04)
            p.sphere(0.016, (x, 1.0, z), "chrome", seg=10, rings=6)
    for z in (-0.25, 0.25):
        p.tube((-0.35, 0.99, z), (0.35, 0.99, z), 0.012, "chrome")
        p.tube((-0.35, 0.14, z), (0.35, 0.14, z), 0.012, "chrome")
    for x in (-0.35, 0.35):
        p.tube((x, 0.99, -0.25), (x, 0.99, 0.25), 0.012, "chrome")
    # látkový pytel zavěšený na rámu, uvnitř prádlo
    p.box((0.66, 0.70, 0.46), (0, 0.55, 0), "curtain")
    for x in (-0.33, 0.33):
        p.box((0.02, 0.06, 0.48), (x, 0.97, 0), "curtain")
    for z in (-0.23, 0.23):
        p.box((0.68, 0.06, 0.02), (0, 0.97, z), "curtain")
    # složené prádlo uvnitř pytle – kusy vedle sebe, žádný se neprotíná, vršek pod lemem
    for (x, z, w, d, h, mat) in ((-0.165, -0.1, 0.28, 0.2, 0.07, "sheet"), (0.155, -0.1, 0.26, 0.19, 0.06, "sheet"),
                                 (-0.15, 0.11, 0.25, 0.17, 0.05, "mattress"), (0.15, 0.11, 0.27, 0.18, 0.065, "sheet")):
        p.box((w, h, d), (x, 0.901 + h * 0.5, z), mat)
    # prostěradlo přehozené přes přední trubku: vodorovně nad trubkou a svisle před ní
    p.box((0.3, 0.008, 0.07), (0.1, 1.0105, 0.245), "sheet")
    p.box((0.3, 0.3, 0.008), (0.1, 0.865, 0.2665), "sheet")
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
    p.box((1.18, 0.8, 0.48), (0, 0.48, -0.01), "metal_white")
    p.box((1.12, 0.08, 0.44), (0, 0.04, -0.02), "dark_metal")
    p.box((1.22, 0.03, 0.52), (0, 0.895, 0), "metal_cream")
    for x in (-0.293, 0.293):
        p.box((0.578, 0.62, 0.016), (x, 0.43, 0.238), "metal_white")
        p.box((0.5, 0.004, 0.004), (x, 0.73, 0.248), "metal_cream")
    p.box((1.16, 0.15, 0.016), (0, 0.82 - 0.04, 0.238), "metal_white")
    for x in (-0.03, 0.03):
        p.box((0.018, 0.12, 0.025), (x, 0.55, 0.258), "chrome")
    p.box((0.14, 0.018, 0.025), (0, 0.78, 0.258), "chrome")
    # na desce: složky a hrnek
    p.box((0.24, 0.03, 0.32), (-0.3, 0.925, 0.0), "plastic_teal", rot=(0, 8, 0))
    p.box((0.22, 0.004, 0.3), (-0.29, 0.942, 0.0), "paper", rot=(0, 3, 0))
    p.cyl(0.04, 0.09, (0.35, 0.955, 0.05), "ceramic", seg=14)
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
    p.cyl(0.155, 0.44, (0, 0.22, 0), "metal_cream", seg=24, r_top=0.175)
    p.torus(0.176, 0.012, (0, 0.44, 0), "metal_cream", seg=24, rseg=6)
    p.cyl(0.165, 0.004, (0, 0.36, 0), "plastic_black", seg=24)
    # igelitový pytel přehnutý přes okraj
    p.torus(0.181, 0.012, (0, 0.448, 0), "plastic_black", seg=24, rseg=6)
    # zmuchlané papíry nahoře
    for k, (x, z) in enumerate(((0.04, 0.02), (-0.05, -0.03), (0.0, 0.06))):
        p.sphere(1.0, (x, 0.39 + k * 0.012, z), "paper", scale=(0.045, 0.035, 0.04), rot=(k * 20, k * 40, 0), seg=8, rings=6)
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
        a = rnd.uniform(0, 2 * math.pi)
        rr = rnd.uniform(0.24, 0.42)
        p.box((0.06, 0.003, 0.1), (math.cos(a) * rr, 0.003 + i * 0.0007, math.sin(a) * rr), "dead_plant", rot=(0, rnd.uniform(0, 180), 0))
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
    p.box((0.22, 0.22, 0.015), (0, 0, 0.0075), "dark_metal")
    for x in (-0.08, 0.08):
        for y in (-0.08, 0.08):
            p.cyl(0.008, 0.006, (x, y, 0.016), "chrome", rot=(90, 0, 0), seg=8)
    p.box((0.05, 0.05, 0.32), (0, 0, 0.17), "dark_metal")
    p.push((0, -0.05, 0.45), (12, 0, 0))
    p.box((0.6, 0.46, 0.18), (0, 0, 0.05), "plastic_black")
    p.box((0.44, 0.34, 0.2), (0, 0, -0.12), "plastic_black", rot=(0, 0, 0))
    p.box((0.5, 0.38, 0.01), (-0.03, 0.01, 0.142), "screen")
    p.box((0.06, 0.3, 0.004), (0.26, 0.0, 0.141), "dark_metal")
    for k in range(3):
        p.cyl(0.008, 0.006, (0.26, 0.08 - k * 0.04, 0.144), "steel", rot=(90, 0, 0), seg=8)
    p.pop()
    return p


def sink_mirror():
    p = Prop("sink_mirror")
    p.box((0.55, 0.14, 0.42), (0, 0.84, 0.21), "ceramic")
    p.box((0.42, 0.003, 0.3), (0, 0.9115, 0.22), "metal_white")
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
    p.cyl(0.2, 0.42, (0, 0.21, 0), "yellow_plastic", rot=(0, 45, 0), seg=4, r_top=0.215)
    p.cyl(0.235, 0.05, (0, 0.445, 0), "red_plastic", rot=(0, 45, 0), seg=4, r_top=0.225)
    p.box((0.1, 0.012, 0.05), (0, 0.475, 0.06), "plastic_black")
    p.box((0.12, 0.02, 0.07), (0, 0.48, 0.06), "red_plastic", rot=(-25, 0, 0))
    p.box((0.18, 0.16, 0.002), (0, 0.24, 0.153), "paper")
    p.cyl(0.04, 0.003, (0, 0.27, 0.155), "plastic_black", rot=(90, 0, 0), seg=3)
    p.box((0.12, 0.02, 0.06), (0, 0.02, 0.17), "plastic_black")
    return p


def ceiling_light():
    """Stropní zářivkové svítidlo. Počátek = strop; svítidlo visí dolů."""
    p = Prop("ceiling_light")
    p.box((0.62, 0.06, 1.24), (0, -0.03, 0), "metal_white")
    p.box((0.6, 0.012, 1.22), (0, -0.064, 0), "metal_white")
    p.box((0.54, 0.01, 1.14), (0, -0.072, 0), "diffuser")
    for z in (-0.38, -0.19, 0.0, 0.19, 0.38):
        p.box((0.54, 0.018, 0.008), (0, -0.081, z), "metal_white")
    for x in (-0.135, 0.135):
        p.box((0.008, 0.018, 1.14), (x, -0.081, 0), "metal_white")
    return p


def ceiling_light_hanging():
    """Utržené svítidlo: drží na jednom konci, druhý konec visí. Počátek = strop."""
    p = Prop("ceiling_light_hanging")
    M = xform((0, -0.16, 0.55), (-36, 0, 4))
    p.push((0, -0.16, 0.55), (-36, 0, 4))
    p.box((0.62, 0.06, 1.24), (0, -0.03, -0.62), "metal_white")
    p.box((0.6, 0.012, 1.22), (0, -0.064, -0.62), "metal_white")
    p.box((0.54, 0.01, 1.14), (0, -0.072, -0.62), "diffuser")
    for z in (-0.24, -0.43, -0.62, -0.81, -1.0):
        p.box((0.54, 0.018, 0.008), (0, -0.081, z), "metal_white")
    p.box((0.62, 0.05, 0.004), (0, -0.03, -1.242), "dark_metal")
    p.pop()
    # dvě lanka drží konec u stropu
    for x in (-0.24, 0.24):
        a = (x, -0.002, 0.52)
        b = M @ Vector((x, 0.0, -0.04))
        p.tube(a, tuple(b), 0.0025, "chrome", seg=6)
        p.cyl(0.02, 0.01, (x, -0.005, 0.52), "metal_white", seg=10)
    # utržená lanka – visí ze stropu a z konce svítidla
    for x in (-0.24, 0.24):
        p.cyl(0.02, 0.01, (x, -0.005, -0.67), "metal_white", seg=10)
        p.tube((x, -0.008, -0.67), (x + 0.03, -0.32, -0.64), 0.0025, "chrome", seg=6)
        e = M @ Vector((x, 0.0, -1.2))
        p.tube(tuple(e), (e[0] + 0.02, e[1] - 0.16, e[2] + 0.03), 0.0025, "chrome", seg=6)
    # napájecí kabel ve volném oblouku
    c0 = Vector((0.12, -0.005, -0.05))
    c3 = M @ Vector((0.12, 0.0, -0.35))
    pts = [c0]
    for k in range(1, 8):
        t = k / 8
        q = c0 * (1 - t) + c3 * t
        q = q + Vector((0.0, -math.sin(t * math.pi) * 0.22, 0.0))
        pts.append(q)
    pts.append(c3)
    for a, b in zip(pts[:-1], pts[1:]):
        p.tube(tuple(a), tuple(b), 0.006, "plastic_black", seg=6)
    p.box((0.12, 0.04, 0.08), (0.12, -0.02, -0.05), "metal_white")
    return p


def door_leaf(name="door_leaf", w=1.095, h=2.19):
    """Křídlo nemocničních dveří (standardně 1.095 × 2.19 m, otvor 1.2 × 2.2 m; pant 6,5 cm od kraje otvoru).
    Počátek = pant u podlahy, křídlo v +X."""
    p = Prop(name)
    t = 0.05
    leaf_with_window(p, w, h, t, w / 2, 1.55, 0.24, 0.5, "metal_cream")
    # hrany (ABS lem)
    p.box((0.012, h - 0.01, t + 0.002), (w - 0.005, h / 2, 0), "plastic_beige")
    p.box((w - 0.016, 0.012, t + 0.002), (w / 2 - 0.004, h - 0.005, 0), "plastic_beige")
    for side in (-1, 1):
        zf = side * t / 2
        # okopový plech
        p.box((w - 0.06, 0.24, 0.003), (w / 2, 0.14, zf + side * 0.0015), "chrome")
        # průzor s rámečkem
        for dy in (-0.27, 0.27):
            p.box((0.3, 0.04, 0.01), (w / 2, 1.55 + dy, zf + side * 0.005), "metal_white")
        for dx in (-0.15, 0.15):
            p.box((0.04, 0.58, 0.01), (w / 2 + dx, 1.55, zf + side * 0.005), "metal_white")
        lever_handle(p, w - 0.09, 1.04, zf, side, reach=-1)
    # panty
    for y in (0.25, 1.05, 1.88):
        p.cyl(0.013, 0.13, (-0.008, y, 0), "chrome", seg=10)
        p.sphere(0.013, (-0.008, y + 0.068, 0), "chrome", seg=10, rings=6)
    if w > 1.2:
        # márnice: plechový pruh přes celé křídlo a výstražná cedulka
        for side in (-1, 1):
            p.box((w - 0.06, 0.5, 0.003), (w / 2, 0.55, side * (t / 2 + 0.0015)), "steel")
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
    p.box((1.2, 2.14, 0.02), (0, 1.075, 0.065), "chrome")
    p.box((0.006, 2.13, 0.025), (0, 1.075, 0.07), "dark_metal")
    p.box((1.6, 0.25, 0.08), (0, 2.5, 0.04), "metal_white")
    p.box((0.12, 0.25, 0.02), (0.95, 1.2, 0.01), "chrome")
    for y in (1.25, 1.15):
        p.cyl(0.02, 0.01, (0.95, y, 0.025), "plastic_black", rot=(90, 0, 0), seg=10)
    p.box((0.28, 0.2, 0.002), (0.0, 1.35, 0.077), "paper", rot=(0, 0, -6))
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


# ================================================================= MODELY v2 (rozšíření mapy)
MAT_COLORS.update({
    "ghost_skin": ((0.55, 0.56, 0.55), 0.6, 0.0),
    "ghost_gown": ((0.62, 0.66, 0.6), 0.9, 0.0),
    "ghost_hair": ((0.01, 0.01, 0.01), 0.5, 0.0),
    "ghost_void": ((0.0, 0.0, 0.0), 1.0, 0.0),
    "ghost_eye": ((0.9, 0.9, 0.85), 0.2, 0.0),
    "steel": ((0.6, 0.62, 0.62), 0.25, 1.0),
    "lamp_glass": ((0.9, 0.9, 0.85), 0.1, 0.0),
    "body_bag": ((0.02, 0.02, 0.02), 0.25, 0.0),
    "fabric_green": ((0.18, 0.25, 0.2), 0.95, 0.0),
    "fabric_brown": ((0.3, 0.2, 0.12), 0.95, 0.0),
    "green_paint": ((0.15, 0.3, 0.18), 0.5, 0.3),
    "blue_plastic": ((0.1, 0.2, 0.5), 0.5, 0.0),
    "rubble": ((0.4, 0.4, 0.38), 0.95, 0.0),
})


def ghost():
    """Postava ducha – pacient v nemocniční košili s dlouhými vlasy přes obličej.
    Části: tělo (kořen), košile, hlava (+ vlasy, oči), levá a pravá ruka (+ rukávy).
    Počátky hlavy a rukou jsou v kloubech, aby šly v Godotu animovat."""
    # --- tělo
    b = Prop("ghost_body")
    pel, spi, che, nec = (0, 0.98, 0), (0, 1.18, 0.02), (0, 1.36, 0.05), (0, 1.52, 0.08)
    b.capsule(pel, spi, 0.12, "ghost_skin", 0.105)
    b.capsule(spi, che, 0.105, "ghost_skin", 0.13)
    b.capsule(che, nec, 0.11, "ghost_skin", 0.045)
    for sx in (-1, 1):
        sh = (0.19 * sx, 1.44, 0.05)
        b.capsule(che, sh, 0.07, "ghost_skin", 0.05)
        hip = (0.09 * sx, 0.95, 0.0)
        knee = (0.105 * sx, 0.52, 0.05)
        ank = (0.1 * sx, 0.09, 0.0)
        toe = (0.11 * sx, 0.025, 0.14)
        b.capsule(pel, hip, 0.1, "ghost_skin", 0.08)
        b.capsule(hip, knee, 0.072, "ghost_skin", 0.045)
        b.capsule(knee, ank, 0.045, "ghost_skin", 0.03)
        b.capsule(ank, toe, 0.032, "ghost_skin", 0.022)
    body = b.finish(bevel=0, remesh=0.011, smooth=4, do_export=False, sharp=False)
    # --- košile (roztrhaný lem)
    g = Prop("ghost_gown")
    rng = _random.Random(7)
    rings = [(1.47, 0.205, 0.12, 0.05), (1.32, 0.19, 0.135, 0.05), (1.12, 0.17, 0.135, 0.03),
             (0.96, 0.19, 0.15, 0.01), (0.76, 0.22, 0.17, 0.01), (0.56, 0.24, 0.18, 0.02)]
    seg = 22
    rows = []
    for ri, (y, rx, rz, cz) in enumerate(rings):
        row = []
        for k in range(seg):
            a = 2 * math.pi * k / seg
            n = 1.0 + rng.uniform(-0.04, 0.06)
            yy = y
            if ri == len(rings) - 1:
                yy = y - rng.uniform(0.0, 0.14)
            row.append(g.bm.verts.new(Vector((math.sin(a) * rx * n, yy, cz + math.cos(a) * rz * n))))
        rows.append(row)
    for ri in range(len(rows) - 1):
        for k in range(seg):
            a, bb = rows[ri][k], rows[ri][(k + 1) % seg]
            c, d = rows[ri + 1][(k + 1) % seg], rows[ri + 1][k]
            g.bm.faces.new((a, bb, c, d))
    g._assign([v for r in rows for v in r], "ghost_gown")
    gown = g.finish(bevel=0, subsurf=1, do_export=False, sharp=False)
    # --- hlava
    head_loc = (0, 1.53, 0.08)
    h = Prop("ghost_head")
    h.sphere(0.102, (0, 1.665, 0.1), "ghost_skin", scale=(0.86, 1.22, 1.0))
    h.sphere(0.07, (0, 1.585, 0.13), "ghost_skin", scale=(0.78, 0.95, 0.9))
    h.capsule((0, 1.5, 0.08), (0, 1.62, 0.09), 0.045, "ghost_skin")
    head = h.finish(bevel=0, remesh=0.007, smooth=3, do_export=False, location=head_loc, sharp=False)
    e = Prop("ghost_eyes")
    for sx in (-1, 1):
        e.sphere(0.024, (0.036 * sx, 1.675, 0.168), "ghost_void", scale=(1.0, 0.8, 0.6))
        e.sphere(0.0055, (0.036 * sx, 1.673, 0.183), "ghost_eye")
    e.sphere(0.03, (0.0, 1.572, 0.178), "ghost_void", scale=(0.75, 1.6, 0.45))
    eyes = e.finish(bevel=0, do_export=False, location=head_loc, sharp=False)
    hr = Prop("ghost_hair")
    rng = _random.Random(13)
    cx, cy, cz = 0.0, 1.69, 0.1
    # vlasová "čepice", aby mezi prameny nebyla vidět lebka
    hr.sphere(0.104, (0.0, 1.705, 0.075), "ghost_hair", scale=(0.92, 1.12, 1.0), seg=18, rings=12)
    for i in range(230):
        th = rng.uniform(-math.pi, math.pi)
        ph = rng.uniform(0.1, 1.3)
        sx, sy, sz = 0.097, 0.128, 0.104
        p0 = Vector((cx + math.sin(ph) * math.sin(th) * sx, cy + math.cos(ph) * sy, cz - 0.02 + math.sin(ph) * math.cos(th) * sz))
        front = abs(th) < 0.85
        out = Vector((math.sin(th), 0, math.cos(th)))
        end_y = rng.uniform(1.05, 1.3) if not front else rng.uniform(1.18, 1.4)
        if front:
            p1 = Vector((p0.x * 1.05, p0.y - 0.03, cz + 0.118 + rng.uniform(0, 0.015)))
        else:
            p1 = p0 + out * 0.025 + Vector((0, -0.07, 0))
        pts = [p0, p1]
        n = 4
        for k in range(1, n + 1):
            f = k / n
            prev = pts[-1]
            pts.append(Vector((prev.x * (1.0 + 0.04 * f) + rng.uniform(-0.012, 0.012),
                               p1.y + (end_y - p1.y) * f,
                               prev.z + rng.uniform(-0.01, 0.014) + (0.006 if front else -0.004))))
        r = rng.uniform(0.0028, 0.0055)
        for aa, bb in zip(pts[:-1], pts[1:]):
            hr.tube(tuple(aa), tuple(bb), r, "ghost_hair", seg=4)
    hair = hr.finish(bevel=0, do_export=False, location=head_loc, sharp=False)
    # --- ruce
    arms = []
    sleeves = []
    for side, nm in ((-1, "l"), (1, "r")):
        sh = (0.19 * side, 1.44, 0.05)
        el = (0.25 * side, 1.08, 0.09)
        wr = (0.27 * side, 0.74, 0.13)
        pa = (0.275 * side, 0.66, 0.14)
        a = Prop("ghost_arm_" + nm)
        a.capsule(sh, el, 0.045, "ghost_skin", 0.034)
        a.capsule(el, wr, 0.033, "ghost_skin", 0.024)
        a.capsule(wr, pa, 0.028, "ghost_skin", 0.03)
        for fi, fx in enumerate((-0.02, -0.007, 0.007, 0.02)):
            base = Vector((pa[0] + fx * side * -1, pa[1] - 0.01, pa[2] + 0.005))
            mid = base + Vector((0.004 * side, -0.075 - fi % 2 * 0.01, 0.02))
            tip = mid + Vector((0.0, -0.065, 0.03))
            a.capsule(tuple(base), tuple(mid), 0.009, "ghost_skin", 0.007)
            a.capsule(tuple(mid), tuple(tip), 0.007, "ghost_skin", 0.004)
        thumb0 = Vector((pa[0] - 0.02 * side, pa[1] + 0.02, pa[2] + 0.02))
        a.capsule(tuple(thumb0), tuple(thumb0 + Vector((-0.01 * side, -0.06, 0.04))), 0.009, "ghost_skin", 0.006)
        arm = a.finish(bevel=0, remesh=0.0065, smooth=3, do_export=False, location=sh, sharp=False)
        sl = Prop("ghost_sleeve_" + nm)
        sl.cyl(0.065, 0.16, (0.0, 0.0, 0.0), "ghost_gown", rot=(0, 0, 0), seg=14, r_top=0.07)
        sleeve = sl.finish(bevel=0, do_export=False, location=(0, 0, 0), sharp=False)
        # rukáv přesunout do ramene a natočit podél paže
        d = Vector(el) - Vector(sh)
        sleeve.location = G2B @ (Vector(sh) + d.normalized() * 0.08)
        q = Vector((0, 1, 0)).rotation_difference(d.normalized())
        sleeve.rotation_mode = "QUATERNION"
        sleeve.rotation_quaternion = (G2B.to_3x3() @ q.to_matrix() @ G2B.to_3x3().inverted()).to_quaternion()
        arms.append(arm)
        sleeves.append(sleeve)
    parent_to(hair, head)
    parent_to(eyes, head)
    for arm, sleeve in zip(arms, sleeves):
        parent_to(sleeve, arm)
    export_group("ghost", body, [gown, head] + arms, grid_pos=(-6, 0), extra=[hair, eyes] + sleeves)
    return None


def body_covered():
    """Tělo přikryté prostěradlem na pitevním stole (dvě části – horní se může posadit).
    Počátek = kyčel na úrovni desky stolu (nic nejde pod y = 0), tělo leží podél osy Z, hlava v -Z."""
    up = Prop("body_covered_upper")
    up.sphere(1.0, (0, 0.1, -0.28), "sheet", scale=(0.2, 0.1, 0.3), seg=20, rings=10)
    up.sphere(1.0, (0, 0.115, -0.5), "sheet", scale=(0.21, 0.105, 0.17), seg=20, rings=10)
    up.sphere(1.0, (0, 0.065, -0.73), "sheet", scale=(0.06, 0.06, 0.07), seg=12, rings=8)
    up.sphere(1.0, (0, 0.1, -0.87), "sheet", scale=(0.1, 0.1, 0.12), seg=16, rings=10)
    for sx in (-1, 1):
        up.sphere(1.0, (0.26 * sx, 0.06, -0.36), "sheet", scale=(0.055, 0.055, 0.3), seg=12, rings=8)
        up.box((0.02, 0.1, 1.0), (0.33 * sx, 0.05, -0.47), "sheet")
    up.box((0.66, 0.035, 1.02), (0, 0.065, -0.48), "sheet")
    up.finish(bevel=0, remesh=0.016, smooth=8, grid_pos=(-9, 0), sharp=False)
    lo = Prop("body_covered_lower")
    for sx in (-1, 1):
        lo.sphere(1.0, (0.1 * sx, 0.075, 0.28), "sheet", scale=(0.095, 0.075, 0.3), seg=14, rings=8)
        lo.sphere(1.0, (0.1 * sx, 0.055, 0.74), "sheet", scale=(0.065, 0.055, 0.25), seg=14, rings=8)
        lo.sphere(1.0, (0.1 * sx, 0.11, 0.97), "sheet", scale=(0.045, 0.07, 0.05), seg=12, rings=8)
        lo.box((0.02, 0.09, 0.98), (0.25 * sx, 0.045, 0.5), "sheet")
    lo.box((0.5, 0.035, 0.98), (0, 0.05, 0.5), "sheet")
    lo.finish(bevel=0, remesh=0.016, smooth=8, grid_pos=(-9, 3), sharp=False)
    return None


def generator():
    p = Prop("generator")
    p.box((1.7, 0.12, 0.85), (0, 0.06, 0), "dark_metal")
    for x in (-0.75, 0.75):
        p.box((0.08, 0.06, 0.85), (x, 0.15, 0), "dark_metal")
    # motor
    p.box((0.75, 0.55, 0.6), (-0.35, 0.45, 0), "green_paint")
    for k in range(7):
        p.box((0.02, 0.4, 0.62), (-0.66 + k * 0.05, 0.5, 0), "green_paint")
    p.box((0.4, 0.22, 0.5), (-0.35, 0.83, 0), "green_paint")
    p.cyl(0.08, 0.12, (-0.35, 0.98, 0.1), "dark_metal")
    # alternátor
    p.cyl(0.26, 0.6, (0.4, 0.45, 0), "green_paint", rot=(0, 0, 90), seg=24)
    for k in range(8):
        p.box((0.6, 0.02, 0.02), (0.4, 0.45 + math.sin(k / 8 * 6.28) * 0.265, math.cos(k / 8 * 6.28) * 0.265), "dark_metal", rot=(k / 8 * 360, 0, 0))
    # nádrž
    p.cyl(0.22, 1.2, (0.0, 0.95, -0.15), "red_plastic", rot=(0, 0, 90), seg=20)
    p.cyl(0.05, 0.06, (0.3, 1.18, -0.15), "dark_metal")
    for x in (-0.45, 0.45):
        p.box((0.06, 0.25, 0.06), (x, 0.8, -0.15), "dark_metal")
    # výfuk
    p.tube((-0.7, 0.55, -0.2), (-0.85, 0.55, -0.35), 0.04, "dark_metal")
    p.tube((-0.85, 0.55, -0.35), (-0.85, 1.6, -0.35), 0.045, "dark_metal")
    # ovládací panel
    p.box((0.5, 0.35, 0.08), (0.45, 0.95, 0.33), "dark_metal", rot=(-15, 0, 0))
    for i, x in enumerate((0.3, 0.45, 0.6)):
        p.cyl(0.04, 0.02, (x, 1.0, 0.38), "ceramic", rot=(75, 0, 0), seg=16)
    p.box((0.06, 0.04, 0.03), (0.35, 0.86, 0.38), "red_plastic")
    p.box((0.06, 0.04, 0.03), (0.55, 0.86, 0.38), "lamp_green")
    # startovací šňůra
    p.cyl(0.06, 0.05, (-0.35, 0.55, 0.32), "dark_metal", rot=(90, 0, 0), seg=16)
    p.box((0.14, 0.03, 0.03), (-0.35, 0.55, 0.38), "rubber")
    p.box((0.35, 0.15, 0.002), (-0.35, 0.72, 0.302), "yellow_plastic")
    return p


def or_table():
    p = Prop("or_table")
    p.box((0.5, 0.06, 0.8), (0, 0.03, 0), "steel")
    p.cyl(0.11, 0.65, (0, 0.38, 0), "steel", seg=20)
    p.box((0.42, 0.1, 0.5), (0, 0.72, 0), "steel")
    p.box((0.56, 0.04, 2.0), (0, 0.8, 0), "steel")
    p.box((0.52, 0.08, 1.96), (0, 0.86, 0), "leather_black")
    p.box((0.52, 0.08, 0.35), (0, 0.86, -1.18), "leather_black")
    for sx in (-1, 1):
        p.box((0.6, 0.05, 0.16), (0.55 * sx, 0.86, -0.4), "leather_black", rot=(0, 10 * sx, 0))
        p.box((0.04, 0.04, 0.04), (0.29 * sx, 0.82, -0.4), "steel")
        p.box((0.02, 0.03, 1.9), (0.29 * sx, 0.8, 0), "steel")
    p.box((0.4, 0.01, 1.2), (0.0, 0.905, 0.2), "fabric_green", rot=(0, 2, 0))
    return p


def surgical_lamp():
    """Operační světlo. Počátek = strop (model visí dolů)."""
    p = Prop("surgical_lamp")
    p.cyl(0.14, 0.04, (0, -0.02, 0), "metal_white", seg=24)
    p.cyl(0.035, 0.6, (0, -0.32, 0), "metal_white")
    p.tube((0, -0.6, 0), (0.55, -0.68, 0), 0.03, "metal_white")
    p.sphere(0.05, (0.55, -0.68, 0), "metal_white")
    p.tube((0.55, -0.68, 0), (0.55, -0.92, 0), 0.025, "metal_white")
    p.push((0.55, -1.0, 0), (12, 0, 8))
    p.cyl(0.36, 0.1, (0, 0.0, 0), "metal_white", seg=32, r_top=0.3)
    p.cyl(0.33, 0.02, (0, -0.055, 0), "lamp_glass", seg=32)
    for k in range(6):
        a = k / 6 * math.tau
        p.cyl(0.07, 0.025, (math.cos(a) * 0.19, -0.06, math.sin(a) * 0.19), "lamp_glass", seg=16)
    p.cyl(0.05, 0.12, (0, -0.1, 0), "steel", seg=12)
    p.pop()
    return p


def anesthesia_machine():
    p = Prop("anesthesia_machine")
    p.box((0.7, 0.9, 0.55), (0, 0.55, 0), "metal_white")
    for x in (-0.3, 0.3):
        for z in (-0.22, 0.22):
            caster(p, x, z, 0.0, 0.05)
    p.box((0.72, 0.03, 0.57), (0, 1.0, 0), "steel")
    p.box((0.5, 0.45, 0.25), (0, 1.25, -0.1), "metal_white")
    p.box((0.42, 0.32, 0.02), (0, 1.27, 0.03), "screen")
    p.cyl(0.07, 0.3, (0.25, 1.2, 0.18), "glass", seg=16)
    for i, c in enumerate(("blue_plastic", "plastic_teal")):
        p.cyl(0.07, 0.9, (-0.42 + i * 0.84 * 0, 0.6, -0.2 + i * 0.2), c, seg=16)
    for k in range(5):
        p.cyl(0.02, 0.03, (-0.2 + k * 0.1, 0.85, 0.28), "ceramic", rot=(90, 0, 0), seg=10)
    p.tube((0.3, 1.0, 0.25), (0.45, 0.8, 0.45), 0.02, "rubber")
    p.tube((0.45, 0.8, 0.45), (0.5, 0.95, 0.75), 0.02, "rubber")
    return p


def mayo_stand():
    p = Prop("mayo_stand")
    p.box((0.5, 0.03, 0.12), (0, 0.04, 0.2), "steel")
    p.cyl(0.02, 1.0, (0, 0.55, 0.2), "steel")
    p.box((0.5, 0.02, 0.36), (0, 1.05, 0.0), "steel")
    for k in range(5):
        p.box((0.15, 0.006, 0.012), (-0.15 + k * 0.07, 1.065, -0.02 + (k % 2) * 0.05), "chrome", rot=(0, 20 * k, 0))
    return p


def or_door_leaf():
    """Křídlo dveří operačního sálu (0.92 m), nerez s kulatým okénkem. Počátek = pant."""
    p = Prop("or_door_leaf")
    w, h, t = 0.885, 2.28, 0.05
    p.box((w, h, t), (w / 2, h / 2, 0), "steel")
    p.cyl(0.15, t + 0.012, (w / 2, 1.55, 0), "glass", rot=(90, 0, 0), seg=24)
    p.torus(0.155, 0.015, (w / 2, 1.55, 0), "dark_metal", rot=(90, 0, 0))
    p.box((w - 0.06, 0.35, t + 0.01), (w / 2, 0.2, 0), "chrome")
    for side in (-1, 1):
        p.box((0.25, 0.3, 0.01), (w - 0.2, 1.1, side * (t / 2 + 0.005)), "chrome")
    return p


def morgue_fridge():
    """Chladicí boxy márnice 3×3 (2.7 × 2.1 m). Přední strana +Z."""
    p = Prop("morgue_fridge")
    W, Hh, D = 2.7, 2.1, 0.8
    p.box((W, Hh, D), (0, Hh / 2, -D / 2), "steel")
    for r in range(3):
        for c in range(3):
            x = -0.9 + c * 0.9
            y = 0.38 + r * 0.68
            if r == 0 and c == 1:
                continue  # tento box je samostatný model (morgue_drawer)
            p.box((0.82, 0.6, 0.04), (x, y, 0.02), "steel")
            p.box((0.06, 0.18, 0.05), (x + 0.3, y, 0.06), "chrome")
            p.box((0.18, 0.08, 0.005), (x - 0.2, y + 0.2, 0.042), "paper")
    # prázdná šachta vysunutého boxu (tmavá, aby po vysunutí nebylo vidět bílé čelo skříně)
    p.box((0.8, 0.58, 0.78), (0, 0.38, -0.387), "dark_metal")
    p.box((W + 0.1, 0.1, D + 0.05), (0, Hh + 0.05, -D / 2), "steel")
    return p


def morgue_drawer():
    """Vysunovací box márnice s vakem. Počátek = přední čelo (box se vysouvá do +Z)."""
    p = Prop("morgue_drawer")
    p.box((0.82, 0.6, 0.04), (0, 0, 0.02), "steel")
    p.box((0.06, 0.18, 0.05), (0.3, 0, 0.06), "chrome")
    p.box((0.18, 0.08, 0.005), (-0.2, 0.2, 0.042), "paper")
    p.box((0.7, 0.03, 1.86), (0, -0.25, -0.97), "steel")
    p.capsule((0, -0.13, -1.6), (0, -0.13, -0.35), 0.13, "body_bag", 0.11)
    p.sphere(0.12, (0, -0.12, -1.72), "body_bag", scale=(1.0, 0.8, 1.0))
    p.box((0.01, 0.01, 1.4), (0, -0.01, -1.0), "chrome")
    return p


def autopsy_table():
    p = Prop("autopsy_table")
    p.box((0.4, 0.06, 0.9), (0, 0.03, 0), "steel")
    p.cyl(0.12, 0.8, (0, 0.45, 0), "steel", seg=20)
    p.box((0.76, 0.04, 2.1), (0, 0.87, 0), "steel")
    for sx in (-1, 1):
        p.box((0.03, 0.06, 2.1), (0.38 * sx, 0.91, 0), "steel")
    p.box((0.76, 0.06, 0.03), (0, 0.91, 1.05), "steel")
    p.box((0.76, 0.06, 0.03), (0, 0.91, -1.05), "steel")
    p.cyl(0.03, 0.01, (0, 0.895, 0.95), "dark_metal", seg=12)
    p.box((0.5, 0.25, 0.4), (0, 0.85, 1.3), "steel")
    p.box((0.42, 0.01, 0.32), (0, 0.975, 1.3), "dark_metal")
    p.cyl(0.015, 0.25, (0, 1.1, 1.48), "chrome")
    p.tube((0, 1.22, 1.48), (0, 1.22, 1.32), 0.012, "chrome")
    return p


def filing_cabinet():
    p = Prop("filing_cabinet")
    p.box((0.5, 1.35, 0.62), (0, 0.675, 0), "metal_cream")
    for i in range(4):
        y = 0.18 + i * 0.32
        oz = 0.22 if i == 2 else 0.0
        p.box((0.46, 0.29, 0.02), (0, y, 0.31 + oz), "metal_cream")
        p.box((0.14, 0.025, 0.03), (0, y + 0.05, 0.335 + oz), "chrome")
        p.box((0.08, 0.04, 0.004), (0, y + 0.1, 0.322 + oz), "paper")
        if oz:
            p.box((0.44, 0.25, oz), (0, y - 0.01, 0.31 + oz / 2), "metal_cream")
            for k in range(6):
                p.box((0.4, 0.2, 0.006), (0, y + 0.06, 0.24 + k * 0.035), "paper", rot=(_random.Random(k).uniform(-8, 8), 0, 0))
    return p


def records_shelf():
    p = Prop("records_shelf")
    rnd = _random.Random(21)
    W, D, H = 1.2, 0.44, 2.1
    for x in (-W / 2 + 0.02, W / 2 - 0.02):
        for z in (-D / 2 + 0.02, D / 2 - 0.02):
            p.box((0.035, H, 0.035), (x, H / 2, z), "metal_cream")
            for yy in range(14):
                p.box((0.008, 0.012, 0.002), (x, 0.15 + yy * 0.13, z + (0.0185 if z > 0 else -0.0185)), "plastic_black")
    shelves = (0.08, 0.56, 1.04, 1.52, 2.0)
    for k, y in enumerate(shelves):
        p.box((W - 0.07, 0.018, D - 0.01), (0, y, 0), "metal_cream")
        p.box((W - 0.07, 0.04, 0.012), (0, y - 0.011, D / 2 - 0.006), "metal_cream")
        if k + 1 < len(shelves):
            fill_row(p, rnd, -W / 2 + 0.05, W / 2 - 0.05, y + 0.009, 0.0, D - 0.03, shelves[k + 1] - y - 0.02, [], "records")
    p.tube((-W / 2 + 0.03, 0.1, -D / 2 + 0.02), (W / 2 - 0.03, 1.95, -D / 2 + 0.02), 0.005, "metal_cream", seg=6)
    return p


def janitor_shelf(name="janitor_shelf", clear=None):
    """Kovový regál údržby. clear = {index_police: (x0, x1)} – volné místo pro předmět ze hry."""
    clear = clear or {}
    p = Prop(name)
    rnd = _random.Random(31)
    W, D, H = 0.96, 0.4, 1.8
    # úhelníkové sloupky
    for x in (-W / 2 + 0.015, W / 2 - 0.015):
        for z in (-D / 2 + 0.015, D / 2 - 0.015):
            p.box((0.03, H, 0.003), (x, H / 2, z + (0.0135 if z < 0 else -0.0135)), "metal_cream")
            p.box((0.003, H, 0.03), (x + (0.0135 if x < 0 else -0.0135), H / 2, z), "metal_cream")
            p.box((0.04, 0.008, 0.04), (x, 0.004, z), "rubber")
    shelves = (0.12, 0.55, 0.98, 1.41, 1.78)
    for k, y in enumerate(shelves):
        p.box((W - 0.006, 0.012, D - 0.006), (0, y, 0), "metal_cream")
        for z in (-D / 2 + 0.006, D / 2 - 0.006):
            p.box((W - 0.006, 0.03, 0.006), (0, y - 0.01, z), "metal_cream")
        if k + 1 < len(shelves):
            pal = ["blue_plastic", "yellow_plastic", "red_plastic", "ceramic", "plastic_teal", "plastic_beige"]
            spans = [(-W / 2 + 0.04, W / 2 - 0.04)]
            if k in clear:
                c0, c1 = clear[k]
                spans = [(-W / 2 + 0.04, c0), (c1, W / 2 - 0.04)]
            for a, b in spans:
                if b - a > 0.08:
                    fill_row(p, rnd, a, b, y + 0.006, 0.0, D - 0.04, shelves[k + 1] - y - 0.02, pal, "supplies")
    # diagonální výztuha vzadu
    p.tube((-W / 2 + 0.02, 0.15, -D / 2 + 0.004), (W / 2 - 0.02, 1.75, -D / 2 + 0.004), 0.004, "metal_cream", seg=6)
    p.tube((W / 2 - 0.02, 0.15, -D / 2 + 0.004), (-W / 2 + 0.02, 1.75, -D / 2 + 0.004), 0.004, "metal_cream", seg=6)
    return p


def mop_bucket():
    p = Prop("mop_bucket")
    # zkosená vědra (čtyřboký komolý jehlan)
    p.cyl(0.25, 0.32, (0, 0.22, 0), "yellow_plastic", rot=(0, 45, 0), seg=4, r_top=0.29)
    p.cyl(0.272, 0.012, (0, 0.3, 0), "soil", rot=(0, 45, 0), seg=4)
    for a in range(4):
        ang = math.radians(a * 90)
        cx, cz = math.cos(ang) * 0.2, math.sin(ang) * 0.2
        p.box((0.03 if a % 2 == 0 else 0.42, 0.025, 0.42 if a % 2 == 0 else 0.03), (cx, 0.385, cz), "yellow_plastic")
    p.box((0.48, 0.03, 0.4), (0, 0.06, 0), "yellow_plastic")
    for x in (-0.19, 0.19):
        for z in (-0.15, 0.15):
            caster(p, x, z, 0.0, 0.025)
    # ždímač vzadu
    p.box((0.2, 0.16, 0.16), (-0.09, 0.47, -0.06), "plastic_black")
    p.box((0.18, 0.02, 0.18), (-0.09, 0.56, -0.06), "plastic_black")
    for z in (-0.13, 0.01):
        p.box((0.2, 0.06, 0.02), (-0.09, 0.42, z), "plastic_black")
    p.tube((-0.16, 0.56, -0.12), (-0.16, 0.98, -0.14), 0.012, "chrome")
    p.tube((-0.16, 0.98, -0.14), (-0.06, 1.0, -0.14), 0.012, "plastic_black")
    # mop vpředu – třásně ve vodě, násada opřená o okraj
    for k in range(14):
        a = k / 14 * 2 * math.pi
        bx, bz = 0.09 + math.cos(a) * 0.04, 0.07 + math.sin(a) * 0.04
        p.tube((0.09, 0.32, 0.07), (bx + math.cos(a) * 0.03, 0.25, bz + math.sin(a) * 0.03), 0.009, "sheet", seg=5)
    p.cyl(0.03, 0.05, (0.09, 0.33, 0.07), "plastic_black", seg=10)
    p.tube((0.09, 0.35, 0.07), (0.3, 1.36, 0.3), 0.013, "chrome")
    p.sphere(0.017, (0.3, 1.36, 0.3), "plastic_black", seg=10, rings=6)
    return p


def bolt_cutters():
    p = Prop("bolt_cutters")
    for sx in (-1, 1):
        p.tube((0.0, 0.02, 0.18), (0.035 * sx, 0.02, -0.35), 0.012, "red_plastic", seg=8)
        p.tube((0.0, 0.02, 0.18), (0.012 * sx, 0.02, 0.28), 0.014, "dark_metal", seg=8)
    p.box((0.05, 0.025, 0.08), (0.0, 0.02, 0.32), "dark_metal")
    p.cyl(0.018, 0.04, (0, 0.02, 0.18), "chrome", seg=10)
    return p


def sofa():
    p = Prop("sofa")
    p.box((1.9, 0.38, 0.8), (0, 0.24, 0), "fabric_green")
    for x in (-0.45, 0.45):
        p.box((0.88, 0.15, 0.66), (x, 0.5, 0.05), "fabric_green", rot=(0, 0, 2 if x < 0 else -3))
        p.box((0.88, 0.5, 0.18), (x, 0.72, -0.32), "fabric_green", rot=(-8, 0, 0))
    for x in (-0.9, 0.9):
        p.box((0.16, 0.62, 0.8), (x, 0.42, 0), "fabric_green")
    for x in (-0.85, 0.85):
        for z in (-0.33, 0.33):
            p.cyl(0.025, 0.06, (x, 0.03, z), "wood", seg=8)
    p.box((0.4, 0.12, 0.35), (0.6, 0.62, 0.0), "fabric_brown", rot=(10, 30, 5))
    return p


def fridge():
    p = Prop("fridge")
    p.box((0.6, 1.68, 0.58), (0, 0.86, -0.02), "ceramic")
    p.box((0.56, 0.06, 0.5), (0, 0.03, -0.02), "plastic_black")
    p.box((0.594, 0.52, 0.04), (0, 1.42, 0.29), "ceramic")
    p.box((0.594, 1.08, 0.04), (0, 0.6, 0.29), "ceramic")
    p.box((0.6, 0.012, 0.03), (0, 1.155, 0.28), "plastic_black")
    for y0, hh in ((1.3, 0.22), (0.7, 0.4)):
        p.box((0.025, hh, 0.02), (0.25, y0, 0.345), "chrome")
        for yy in (y0 - hh / 2 + 0.02, y0 + hh / 2 - 0.02):
            p.box((0.02, 0.02, 0.035), (0.25, yy, 0.325), "chrome")
    p.box((0.4, 0.05, 0.003), (0, 0.1, 0.311), "dark_metal")
    p.box((0.1, 0.13, 0.003), (-0.12, 1.43, 0.3115), "paper", rot=(0, 0, 6))
    p.box((0.08, 0.1, 0.003), (0.04, 1.33, 0.3115), "paper", rot=(0, 0, -8))
    p.cyl(0.012, 0.006, (-0.12, 1.49, 0.314), "red_plastic", rot=(90, 0, 0), seg=10)
    p.cyl(0.012, 0.006, (0.04, 1.375, 0.314), "yellow_plastic", rot=(90, 0, 0), seg=10)
    return p


def kitchen_counter():
    p = Prop("kitchen_counter")
    p.box((1.8, 0.86, 0.6), (0, 0.43, 0), "metal_white")
    p.box((1.84, 0.04, 0.64), (0, 0.88, 0), "wood")
    for x in (-0.6, 0.0, 0.6):
        p.box((0.004, 0.75, 0.01), (x - 0.3, 0.45, 0.302), "dark_metal")
        p.box((0.12, 0.02, 0.03), (x + 0.15, 0.78, 0.31), "chrome")
    p.box((0.5, 0.02, 0.4), (0.45, 0.895, 0), "steel")
    p.box((0.44, 0.16, 0.34), (0.45, 0.8, 0), "dark_metal")
    p.cyl(0.015, 0.22, (0.45, 1.0, -0.22), "chrome")
    p.tube((0.45, 1.1, -0.22), (0.45, 1.1, -0.08), 0.012, "chrome")
    # kávovar a hrnky
    p.box((0.22, 0.32, 0.25), (-0.55, 1.06, -0.1), "plastic_black")
    p.cyl(0.07, 0.12, (-0.55, 0.963, 0.03), "glass", seg=14)
    for k in range(3):
        p.cyl(0.04, 0.09, (-0.15 + k * 0.12, 0.945, 0.12), rot=(0, 0, 0), mat=["ceramic", "red_plastic", "blue_plastic"][k], seg=12)
    return p


def table_dining():
    p = Prop("table_dining")
    p.box((1.2, 0.04, 0.8), (0, 0.74, 0), "wood")
    for x in (-0.55, 0.55):
        for z in (-0.35, 0.35):
            p.cyl(0.02, 0.72, (x, 0.36, z), "chrome", seg=8)
    p.cyl(0.04, 0.09, (0.2, 0.805, 0.1), "ceramic", seg=12)
    p.box((0.21, 0.004, 0.29), (-0.25, 0.762, -0.05), "paper", rot=(0, 15, 0))
    return p


def vending_machine():
    p = Prop("vending_machine")
    # skříň jako plášť – výloha je dutá, zboží je vidět
    D = 0.78
    p.box((0.9, 1.84, 0.03), (0, 0.94, -D / 2 + 0.005), "red_plastic")
    p.box((0.03, 1.84, D), (-0.435, 0.94, -0.01), "red_plastic")
    p.box((0.22, 1.84, D), (0.34, 0.94, -0.01), "red_plastic")
    p.box((0.9, 0.04, D), (0, 1.84, -0.01), "red_plastic")
    p.box((0.9, 0.38, D), (0, 0.24, -0.01), "red_plastic")
    p.box((0.86, 0.05, 0.74), (0, 0.025, -0.01), "plastic_black")
    p.box((0.62, 1.4, 0.01), (-0.1, 1.11, -D / 2 + 0.025), "plastic_black")
    for r in range(5):
        y = 0.52 + r * 0.26
        p.box((0.58, 0.012, 0.34), (-0.1, y, 0.12), "steel")
        p.box((0.58, 0.03, 0.006), (-0.1, y + 0.005, 0.293), "paper")
        for c in range(5):
            x = -0.34 + c * 0.12
            if (r * 5 + c) % 7 == 3:
                continue
            col = ["blue_plastic", "yellow_plastic", "red_plastic", "plastic_teal", "ceramic"][(r + c) % 5]
            if r < 2:
                p.box((0.09, 0.15, 0.03), (x, y + 0.085, 0.22), col, rot=(-6, 0, 0))
            else:
                p.cyl(0.032, 0.12, (x, y + 0.066, 0.22), col, seg=12)
            p.torus(0.035, 0.003, (x, y + 0.04, 0.1), "chrome", rot=(90, 0, 0), seg=10, rseg=4)
    p.box((0.62, 1.32, 0.012), (-0.1, 1.06, 0.385), "glass")
    for dy in (-0.67, 0.67):
        p.box((0.66, 0.03, 0.02), (-0.1, 1.06 + dy, 0.388), "dark_metal")
    for dx in (-0.325, 0.325):
        p.box((0.03, 1.36, 0.02), (-0.1 + dx, 1.06, 0.388), "dark_metal")
    # ovládací panel
    p.box((0.18, 0.7, 0.02), (0.33, 1.2, 0.39), "plastic_black")
    p.box((0.12, 0.06, 0.006), (0.33, 1.47, 0.402), "screen")
    for r in range(4):
        for c in range(3):
            p.box((0.028, 0.022, 0.008), (0.295 + c * 0.035, 1.36 - r * 0.035, 0.404), "steel")
    p.box((0.012, 0.05, 0.008), (0.33, 1.15, 0.404), "steel")
    p.box((0.08, 0.06, 0.012), (0.33, 0.98, 0.404), "steel")
    # výdejní šachta
    p.box((0.6, 0.18, 0.02), (-0.1, 0.24, 0.39), "plastic_black")
    p.box((0.5, 0.1, 0.01), (-0.1, 0.25, 0.4), "dark_metal", rot=(-12, 0, 0))
    p.box((0.86, 0.12, 0.01), (0, 1.78, 0.385), "lamp_red")
    return p


def crucifix():
    p = Prop("crucifix")
    p.box((0.04, 0.3, 0.02), (0, 0, 0.01), "wood")
    p.box((0.17, 0.04, 0.02), (0, 0.06, 0.01), "wood")
    return p


def photo_frame():
    p = Prop("photo_frame")
    p.box((0.2, 0.26, 0.02), (0, 0, 0.01), "wood")
    p.box((0.16, 0.22, 0.004), (0, 0, 0.021), "paper")
    return p


def desk_lamp():
    p = Prop("desk_lamp")
    p.cyl(0.08, 0.02, (0, 0.01, 0), "green_paint", seg=18)
    p.tube((0, 0.02, 0), (0.05, 0.3, -0.05), 0.01, "brass")
    p.tube((0.05, 0.3, -0.05), (0.15, 0.38, 0.05), 0.01, "brass")
    p.push((0.17, 0.36, 0.07), (40, 0, 0))
    p.cyl(0.07, 0.1, (0, 0, 0), "green_paint", seg=18, r_top=0.03)
    p.pop()
    return p


def chain_lock():
    """Řetěz omotaný kolem dvou madel dvoukřídlých dveří (madla v x = ±0.12, osa madla v z = 0)
    s visacím zámkem. Počátek = mezi madly ve výšce řetězu."""
    p = Prop("chain_lock")
    a, b = 0.17, 0.042
    n = 26
    for k in range(n):
        t = 2 * math.pi * k / n
        sag = -0.035 * max(0.0, math.sin(t)) ** 2
        pos = (a * math.cos(t), sag, b * math.sin(t))
        tan = (-a * math.sin(t), 0.0, b * math.cos(t))
        axis = (0, 1, 0) if k % 2 == 0 else (b * math.cos(t), 0.0, a * math.sin(t))
        chain_link(p, pos, tan, axis)
    # druhá smyčka (řetěz omotaný dvakrát), mírně posunutá
    for k in range(n):
        t = 2 * math.pi * (k + 0.5) / n
        sag = -0.06 - 0.03 * max(0.0, math.sin(t)) ** 2
        pos = (a * 0.97 * math.cos(t), sag, b * 1.1 * math.sin(t))
        tan = (-a * math.sin(t), 0.0, b * math.cos(t))
        axis = (0, 1, 0) if k % 2 == 1 else (b * math.cos(t), 0.0, a * math.sin(t))
        chain_link(p, pos, tan, axis)
    # visací zámek – třmen prochází okem řetězu vpředu dole
    zf = b * 1.1 + 0.004
    p.torus(0.02, 0.005, (0.0, -0.1, zf), "chrome", rot=(90, 0, 0), seg=16, rseg=6)
    p.box((0.066, 0.06, 0.028), (0.0, -0.145, zf), "brass")
    p.box((0.07, 0.008, 0.032), (0.0, -0.118, zf), "brass")
    p.cyl(0.007, 0.004, (0.0, -0.15, zf + 0.0145), "plastic_black", rot=(90, 0, 0), seg=10)
    p.box((0.004, 0.012, 0.004), (0.0, -0.158, zf + 0.0145), "plastic_black")
    return p


def keypad():
    p = Prop("keypad")
    p.box((0.14, 0.22, 0.03), (0, 0, 0.015), "dark_metal")
    p.box((0.1, 0.035, 0.005), (0, 0.075, 0.032), "screen")
    for r in range(4):
        for c in range(3):
            p.box((0.026, 0.022, 0.008), (-0.034 + c * 0.034, 0.035 - r * 0.03, 0.034), "steel")
    p.cyl(0.006, 0.006, (0.05, 0.095, 0.032), "lamp_red", rot=(90, 0, 0), seg=8)
    return p


def rubble():
    p = Prop("rubble")
    rnd = _random.Random(55)
    for i in range(26):
        s = rnd.uniform(0.15, 0.45)
        p.box((s, s * rnd.uniform(0.4, 0.9), s * rnd.uniform(0.6, 1.2)),
              (rnd.uniform(-1.1, 1.1), rnd.uniform(0.05, 0.6) * (1.2 - abs(rnd.uniform(-1, 1))), rnd.uniform(-0.6, 0.6)),
              "rubble", rot=(rnd.uniform(-30, 30), rnd.uniform(0, 180), rnd.uniform(-30, 30)))
    for i in range(5):
        p.box((rnd.uniform(1.2, 2.2), 0.03, 0.15), (rnd.uniform(-0.6, 0.6), rnd.uniform(0.3, 1.6), rnd.uniform(0.1, 0.5)),
              "wood", rot=(rnd.uniform(-10, 10), rnd.uniform(-20, 20), rnd.uniform(-35, 35)))
    p.box((0.62, 0.04, 0.62), (0.4, 0.05, 0.6), "ceramic", rot=(8, 30, 4))
    return p


def ceiling_tile_fallen():
    p = Prop("ceiling_tile_fallen")
    p.box((0.6, 0.02, 0.6), (0, 0.04, 0), "ceramic", rot=(6, 20, 4))
    p.box((0.3, 0.02, 0.25), (0.45, 0.02, 0.2), "ceramic", rot=(0, -30, 6))
    return p




def locker_door(p, cx, y0, dw, dh, hinge_left=True, number=1):
    """Dvířka skříňky: střed spodní hrany (cx, y0), přední plocha v z = 0.008."""
    t = 0.016
    p.box((dw, dh, t), (cx, y0 + dh / 2, 0), "metal_green")
    # lisované žebro po obvodu
    p.box((dw - 0.05, 0.006, 0.003), (cx, y0 + dh - 0.03, t / 2 + 0.0015), "metal_green")
    p.box((dw - 0.05, 0.006, 0.003), (cx, y0 + 0.03, t / 2 + 0.0015), "metal_green")
    # větrací štěrbiny nahoře a dole
    for base in (y0 + dh - 0.2, y0 + 0.08):
        for v in range(4):
            yy = base + v * 0.03
            p.box((dw - 0.16, 0.012, 0.004), (cx, yy, t / 2 + 0.001), "plastic_black")
            p.box((dw - 0.16, 0.004, 0.008), (cx, yy + 0.008, t / 2 + 0.004), "metal_green", rot=(35, 0, 0))
    hx = cx + (dw / 2 - 0.05) * (1 if hinge_left else -1)
    p.box((0.03, 0.12, 0.012), (hx, y0 + dh * 0.52, t / 2 + 0.006), "chrome")
    p.box((0.022, 0.05, 0.02), (hx, y0 + dh * 0.52 + 0.02, t / 2 + 0.016), "chrome")
    p.cyl(0.009, 0.006, (hx, y0 + dh * 0.52 - 0.04, t / 2 + 0.013), "brass", rot=(90, 0, 0), seg=10)
    p.box((0.055, 0.03, 0.003), (cx, y0 + dh - 0.27, t / 2 + 0.0015), "brass")
    gx = cx - (dw / 2 - 0.003) * (1 if hinge_left else -1)
    for yy in (y0 + 0.2, y0 + dh - 0.2):
        p.cyl(0.006, 0.06, (gx, yy, 0), "chrome", seg=8)


def ward_door_leaf():
    """Křídlo dvoukřídlých dveří oddělení 1.035 × 2.38 m, velký průzor, madla na obou stranách."""
    p = Prop("ward_door_leaf")
    w, h, t = 1.035, 2.38, 0.05
    leaf_with_window(p, w - 0.014, h, t, w / 2 - 0.04, 1.6, 0.42, 0.62, "metal_cream")
    p.box((0.014, h - 0.02, t + 0.01), (w - 0.007, h / 2, 0), "rubber")
    for side in (-1, 1):
        zf = side * t / 2
        p.box((w - 0.06, 0.32, 0.003), (w / 2, 0.18, zf + side * 0.0015), "chrome")
        for dy in (-0.33, 0.33):
            p.box((0.5, 0.045, 0.012), (w / 2 - 0.04, 1.6 + dy, zf + side * 0.006), "metal_white")
        for dx in (-0.235, 0.235):
            p.box((0.045, 0.71, 0.012), (w / 2 - 0.04 + dx, 1.6, zf + side * 0.006), "metal_white")
        # svislé madlo u volné hrany
        hx = w - 0.12
        for yy in (0.92, 1.32):
            p.cyl(0.012, 0.05, (hx, yy, zf + side * 0.027), "chrome", rot=(90, 0, 0), seg=10)
            p.cyl(0.024, 0.006, (hx, yy, zf + side * 0.0045), "chrome", rot=(90, 0, 0), seg=12)
        p.cyl(0.013, 0.5, (hx, 1.12, zf + side * 0.055), "chrome", seg=12)
        p.sphere(0.013, (hx, 1.37, zf + side * 0.055), "chrome", seg=10, rings=6)
        p.sphere(0.013, (hx, 0.87, zf + side * 0.055), "chrome", seg=10, rings=6)
        # odřený nátěr u madla
        p.box((0.16, 0.5, 0.002), (hx - 0.02, 1.12, zf + side * 0.001), "metal_white")
    for y in (0.3, 1.2, 2.1):
        p.cyl(0.013, 0.14, (-0.008, y, 0), "chrome", seg=10)
    return p


def oil_drum(name="oil_drum", mat="green_paint", lid=True):
    p = Prop(name)
    p.cyl(0.29, 0.88, (0, 0.44, 0), mat, seg=24)
    for y in (0.02, 0.3, 0.58, 0.86):
        p.torus(0.29, 0.012, (0, y, 0), mat, seg=24, rseg=6)
    if lid:
        p.cyl(0.27, 0.006, (0, 0.883, 0), "dark_metal", seg=24)
        p.cyl(0.03, 0.012, (0.16, 0.89, 0.0), mat, seg=10)
        p.cyl(0.02, 0.012, (-0.17, 0.89, 0.05), mat, seg=10)
    p.box((0.22, 0.16, 0.002), (0, 0.5, 0.291), "paper", rot=(0, 0, 0))
    return p


def electric_panel():
    """Rozvodná skříň s měřáky a vypínači. Záda na zdi (z = 0), přední strana +Z."""
    p = Prop("electric_panel")
    W, H, D = 0.9, 1.9, 0.35
    p.box((W, H, D), (0, H / 2 + 0.08, D / 2), "metal_cream")
    p.box((W - 0.02, 0.08, D - 0.04), (0, 0.04, D / 2), "dark_metal")
    for x in (-W / 4, W / 4):
        p.box((W / 2 - 0.02, H - 0.04, 0.02), (x, H / 2 + 0.08, D + 0.01), "metal_cream")
        p.box((0.02, 0.12, 0.03), (x + (0.17 if x < 0 else -0.17), 1.05, D + 0.035), "chrome")
        # okénka s měřáky
        p.box((0.24, 0.2, 0.006), (x, 1.62, D + 0.022), "glass")
        for k in range(2):
            p.cyl(0.045, 0.01, (x - 0.06 + k * 0.12, 1.62, D + 0.022), "ceramic", rot=(90, 0, 0), seg=16)
            p.box((0.004, 0.035, 0.004), (x - 0.06 + k * 0.12, 1.63, D + 0.03), "plastic_black", rot=(0, 0, 30 - k * 50))
        p.box((0.3, 0.12, 0.002), (x, 0.55, D + 0.021), "yellow_plastic")
        p.box((0.06, 0.05, 0.002), (x, 0.55, D + 0.023), "plastic_black", rot=(0, 0, 45))
    # kabelové žlaby nahoru do stropu
    p.box((0.18, 0.9, 0.08), (-0.25, H + 0.08 + 0.45, 0.06), "metal_cream")
    p.box((0.12, 0.9, 0.06), (0.25, H + 0.08 + 0.45, 0.05), "dark_metal")
    return p


def workbench():
    """Pracovní stůl údržby s děrovanou deskou a nářadím. Záda u zdi (z = -0.35)."""
    p = Prop("workbench")
    W, D = 1.6, 0.7
    p.box((W, 0.05, D), (0, 0.88, 0), "wood")
    for x in (-W / 2 + 0.05, W / 2 - 0.05):
        for z in (-D / 2 + 0.05, D / 2 - 0.05):
            p.box((0.05, 0.86, 0.05), (x, 0.43, z), "dark_metal")
    p.box((W - 0.1, 0.03, D - 0.1), (0, 0.18, 0), "wood")
    # děrovaná deska s nářadím
    p.box((W, 0.9, 0.02), (0, 1.4, -D / 2 + 0.01), "metal_cream")
    for i in range(14):
        for j in range(8):
            p.cyl(0.004, 0.003, (-W / 2 + 0.08 + i * 0.11, 1.03 + j * 0.1, -D / 2 + 0.0215), "plastic_black", rot=(90, 0, 0), seg=6)
    # klíče, kladivo, šroubováky
    for k in range(5):
        x = -0.6 + k * 0.07
        p.box((0.018, 0.2 + k * 0.03, 0.008), (x, 1.5 - k * 0.015, -D / 2 + 0.03), "chrome")
    p.box((0.03, 0.3, 0.02), (-0.1, 1.45, -D / 2 + 0.035), "wood")
    p.box((0.12, 0.04, 0.035), (-0.1, 1.61, -D / 2 + 0.04), "dark_metal")
    for k in range(4):
        x = 0.15 + k * 0.06
        p.cyl(0.012, 0.1, (x, 1.52, -D / 2 + 0.03), ["red_plastic", "yellow_plastic", "blue_plastic", "plastic_black"][k], seg=8)
        p.cyl(0.003, 0.1, (x, 1.42, -D / 2 + 0.03), "chrome", seg=6)
    p.torus(0.1, 0.012, (0.6, 1.45, -D / 2 + 0.03), "plastic_orange", rot=(90, 0, 0), seg=20, rseg=6)
    # svěrák a krabice s nářadím na desce
    p.box((0.12, 0.08, 0.16), (0.65, 0.945, 0.22), "dark_metal")
    p.box((0.14, 0.1, 0.03), (0.65, 0.95, 0.31), "dark_metal")
    p.tube((0.55, 0.95, 0.33), (0.75, 0.95, 0.33), 0.008, "chrome")
    p.box((0.45, 0.2, 0.22), (-0.35, 1.005, 0.05), "red_plastic")
    p.box((0.47, 0.02, 0.24), (-0.35, 1.115, 0.05), "red_plastic")
    p.tube((-0.5, 1.15, 0.05), (-0.2, 1.15, 0.05), 0.01, "plastic_black")
    for y0, y1 in ((1.125, 1.15),):
        p.tube((-0.5, y0, 0.05), (-0.5, y1, 0.05), 0.008, "plastic_black")
        p.tube((-0.2, y0, 0.05), (-0.2, y1, 0.05), 0.008, "plastic_black")
    p.box((0.2, 0.004, 0.28), (0.15, 0.907, 0.1), "paper", rot=(0, 12, 0))
    return p


def fire_extinguisher():
    """Hasicí přístroj na držáku. Záda na zdi (z = 0), spodek přístroje ve výšce 0."""
    p = Prop("fire_extinguisher")
    p.box((0.06, 0.32, 0.012), (0, 0.42, 0.006), "dark_metal")
    p.box((0.13, 0.03, 0.09), (0, 0.33, 0.055), "dark_metal")
    p.cyl(0.075, 0.5, (0, 0.27, 0.095), "red_plastic", seg=24)
    p.sphere(0.075, (0, 0.52, 0.095), "red_plastic", scale=(1, 0.45, 1), seg=24, rings=8)
    p.cyl(0.02, 0.05, (0, 0.57, 0.095), "dark_metal", seg=12)
    p.box((0.13, 0.015, 0.03), (0.03, 0.605, 0.095), "dark_metal", rot=(0, 0, 8))
    p.box((0.11, 0.012, 0.028), (0.025, 0.585, 0.095), "dark_metal", rot=(0, 0, -6))
    p.cyl(0.012, 0.025, (0, 0.59, 0.13), "ceramic", rot=(90, 0, 0), seg=12)
    # hadice kolem přístroje
    pts = [(0.02, 0.585, 0.12), (0.08, 0.55, 0.15), (0.09, 0.4, 0.16), (0.08, 0.2, 0.15), (0.06, 0.08, 0.12)]
    for a, b in zip(pts[:-1], pts[1:]):
        p.tube(a, b, 0.009, "plastic_black", seg=8)
    p.cyl(0.012, 0.05, (0.06, 0.06, 0.12), "plastic_black", seg=8)
    p.box((0.09, 0.12, 0.002), (0, 0.28, 0.1705), "paper")
    p.box((0.07, 0.02, 0.002), (0, 0.38, 0.1705), "yellow_plastic")
    return p


def sanitizer():
    """Dávkovač dezinfekce na zeď. Záda v z = 0, střed ve výšce 0."""
    p = Prop("sanitizer")
    p.box((0.12, 0.26, 0.012), (0, 0, 0.006), "plastic_beige")
    p.box((0.11, 0.24, 0.09), (0, 0.0, 0.057), "ceramic")
    p.box((0.07, 0.05, 0.01), (0, -0.07, 0.106), "plastic_teal")
    p.box((0.05, 0.02, 0.05), (0, -0.125, 0.07), "plastic_black")
    p.box((0.06, 0.08, 0.002), (0, 0.06, 0.103), "glass")
    return p


def wall_vent():
    """Větrací mřížka (do stropu nebo na zeď). Počátek = povrch, mřížka míří do +Z."""
    p = Prop("wall_vent")
    for y in (-0.115, 0.115):
        p.box((0.42, 0.03, 0.012), (0, y, 0.006), "metal_white")
    for x in (-0.195, 0.195):
        p.box((0.03, 0.2, 0.012), (x, 0, 0.006), "metal_white")
    p.box((0.36, 0.2, 0.004), (0, 0, 0.003), "plastic_black")
    for k in range(8):
        p.box((0.36, 0.008, 0.03), (0, -0.0875 + k * 0.025, 0.01), "metal_white", rot=(35, 0, 0))
    for x in (-0.19, 0.19):
        for y in (-0.11, 0.11):
            p.cyl(0.005, 0.004, (x, y, 0.014), "chrome", rot=(90, 0, 0), seg=8)
    return p


def emergency_light():
    """Nouzové světlo nad dveřmi (dvě lampy). Záda na zdi (z = 0)."""
    p = Prop("emergency_light")
    p.box((0.32, 0.12, 0.06), (0, 0, 0.03), "plastic_beige")
    for x in (-0.11, 0.11):
        p.box((0.06, 0.05, 0.05), (x, -0.02, 0.085), "plastic_beige", rot=(-25, 0, 0))
        p.box((0.05, 0.04, 0.006), (x, -0.03, 0.111), "lamp_glass", rot=(-25, 0, 0))
    p.box((0.008, 0.008, 0.002), (0.0, 0.03, 0.0605), "lamp_red")
    return p


def cork_board():
    """Nástěnka s papíry a připínáčky. Záda na zdi (z = 0), střed ve výšce 0."""
    p = Prop("cork_board")
    p.box((1.0, 0.7, 0.02), (0, 0, 0.01), "wood")
    p.box((0.94, 0.64, 0.004), (0, 0, 0.022), "cardboard")
    rnd = _random.Random(55)
    spots = [(-0.33, 0.15), (-0.08, 0.17), (0.2, 0.14), (0.36, -0.12), (-0.3, -0.15), (0.0, -0.12)]
    for i, (x, y) in enumerate(spots):
        w, h = rnd.uniform(0.13, 0.2), rnd.uniform(0.16, 0.24)
        p.box((w, h, 0.002), (x, y, 0.0252 + i * 0.0004), "paper", rot=(0, 0, rnd.uniform(-8, 8)))
        p.cyl(0.006, 0.008, (x, y + h / 2 - 0.02, 0.03), rnd.choice(["red_plastic", "blue_plastic", "yellow_plastic"]), rot=(90, 0, 0), seg=8)
    return p


def light_switch():
    """Vypínač a zásuvka (dva modely v jednom: vypínač nahoře). Záda na zdi (z = 0)."""
    p = Prop("light_switch")
    p.box((0.08, 0.08, 0.01), (0, 0, 0.005), "plastic_beige")
    p.box((0.03, 0.045, 0.008), (0, 0.0, 0.012), "plastic_beige", rot=(6, 0, 0))
    return p


def wall_outlet():
    p = Prop("wall_outlet")
    p.box((0.08, 0.08, 0.012), (0, 0, 0.006), "plastic_beige")
    p.cyl(0.026, 0.004, (0, 0, 0.0135), "ceramic", rot=(90, 0, 0), seg=16)
    for x in (-0.009, 0.009):
        p.cyl(0.003, 0.003, (x, 0, 0.0155), "plastic_black", rot=(90, 0, 0), seg=6)
    return p


def smoke_detector():
    """Hlásič kouře na stropě (počátek = strop, visí dolů)."""
    p = Prop("smoke_detector")
    p.cyl(0.06, 0.03, (0, -0.015, 0), "ceramic", seg=20)
    p.cyl(0.045, 0.012, (0, -0.036, 0), "ceramic", seg=20)
    p.cyl(0.004, 0.003, (0.02, -0.0435, 0), "lamp_red", seg=6)
    return p


def sprinkler():
    p = Prop("sprinkler")
    p.cyl(0.03, 0.006, (0, -0.003, 0), "chrome", seg=12)
    p.cyl(0.008, 0.04, (0, -0.026, 0), "brass", seg=8)
    p.cyl(0.016, 0.003, (0, -0.048, 0), "brass", seg=10)
    return p


def debris_pile():
    """Hromádka sutě a úlomků podhledu (malá). Počátek = podlaha."""
    p = Prop("debris_pile")
    rnd = _random.Random(61)
    for k in range(14):
        a = rnd.uniform(0, 2 * math.pi)
        r = rnd.uniform(0.0, 0.35)
        s = rnd.uniform(0.03, 0.08)
        p.box((s, s * 0.6, s * 0.9), (math.cos(a) * r, s * 0.3, math.sin(a) * r), rnd.choice(["rubble", "ceramic", "rubble"]), rot=(rnd.uniform(-20, 20), rnd.uniform(0, 180), rnd.uniform(-20, 20)))
    for k in range(4):
        a = rnd.uniform(0, 2 * math.pi)
        p.box((0.2, 0.012, 0.16), (math.cos(a) * 0.25, 0.006 + k * 0.013, math.sin(a) * 0.25), "ceramic", rot=(0, rnd.uniform(0, 180), 0))
    return p


def broken_glass():
    """Střepy na podlaze. Počátek = podlaha."""
    p = Prop("broken_glass")
    rnd = _random.Random(62)
    for k in range(18):
        a = rnd.uniform(0, 2 * math.pi)
        r = rnd.uniform(0.0, 0.45)
        s = rnd.uniform(0.02, 0.09)
        p.box((s, 0.003, s * rnd.uniform(0.3, 0.9)), (math.cos(a) * r, 0.0018 + k * 0.0002, math.sin(a) * r), "glass", rot=(0, rnd.uniform(0, 180), 0))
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
    lambda: door_leaf("door_leaf_wide", 1.295, 2.28),
    ward_door_leaf,
    fuse_box_body,
    fuse_box_door,
    fuse_lever,
    fuse,
    key,
    call_panel,
    elevator,
    exit_sign,
    whiteboard,
    # v2
    ghost,
    body_covered,
    generator,
    or_table,
    surgical_lamp,
    anesthesia_machine,
    mayo_stand,
    or_door_leaf,
    morgue_fridge,
    morgue_drawer,
    autopsy_table,
    filing_cabinet,
    records_shelf,
    janitor_shelf,
    lambda: janitor_shelf("janitor_shelf_tools", {1: (-0.5, 0.5)}),
    lambda: janitor_shelf("janitor_shelf_note", {2: (-0.2, 0.2)}),
    mop_bucket,
    bolt_cutters,
    sofa,
    fridge,
    kitchen_counter,
    table_dining,
    vending_machine,
    crucifix,
    photo_frame,
    desk_lamp,
    chain_lock,
    keypad,
    rubble,
    ceiling_tile_fallen,
    # v3
    oil_drum,
    lambda: oil_drum("oil_drum_blue", "blue_plastic", True),
    electric_panel,
    workbench,
    # v4 – detaily stěn a stropů
    fire_extinguisher,
    sanitizer,
    wall_vent,
    emergency_light,
    cork_board,
    light_switch,
    wall_outlet,
    smoke_detector,
    sprinkler,
    debris_pile,
    broken_glass,
]


def main():
    print("Explore Abandoned Hospital – export modelů do", OUT)
    cols = 8
    ok, failed = 0, []
    for i, build in enumerate(BUILDERS):
        try:
            prop = build()
            if prop is None:  # model se exportoval sám (složené modely)
                ok += 1
                continue
            small = prop.name in ("fuse", "key", "fuse_lever", "bolt_cutters", "keypad", "chain_lock", "light_switch", "wall_outlet", "smoke_detector", "sprinkler", "sanitizer", "broken_glass", "debris_pile", "wall_vent", "emergency_light")
            prop.finish(bevel=0.0015 if small else 0.006, grid_pos=((i % cols) * 3.0, -(i // cols) * 3.0))
            ok += 1
        except Exception as e:  # pokračuj s dalšími modely
            import traceback
            traceback.print_exc()
            failed.append(getattr(build, "__name__", str(i)))
    print("Hotovo: %d modelů, chyby: %s" % (ok, failed or "žádné"))
    return ok, failed


if __name__ == "__main__":
    RESULT = main()
