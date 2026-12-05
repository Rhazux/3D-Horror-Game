"""
Spuštění generátoru modelů BEZ Blenderu – pro rychlou kontrolu geometrie.

  python3 assets-raw/blender/tools/preview_models.py [výstupní_složka] [jméno ...]

Vykoná hospital_props.py s náhradními moduly (bpy, bmesh = atrapy, mathutils = shim),
díly modelů se počítají v numpy. Výsledek se uloží jako .obj (bez zkosení hran),
které umí načíst Godot (tests/model_sheet.tscn) i clip_audit (--models).
"""
import math
import os
import sys
import types
from unittest import mock

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import mathutils_shim  # noqa: E402

sys.modules["mathutils"] = mathutils_shim
sys.modules["bpy"] = mock.MagicMock()
sys.modules["bmesh"] = mock.MagicMock()
from mathutils_shim import Matrix, Vector  # noqa: E402

SRC = os.path.join(os.path.dirname(HERE), "hospital_props.py")
OUT = sys.argv[1] if len(sys.argv) > 1 and not sys.argv[1].isidentifier() else "/tmp/model_preview"
ONLY = [a for a in sys.argv[1:] if a.isidentifier()]
os.makedirs(OUT, exist_ok=True)

code = open(SRC, encoding="utf-8").read().replace("RESULT = main()", "")
g = {"__name__": "hospital_props", "__file__": SRC}
exec(compile(code, SRC, "exec"), g)
CYL_UP = g["CYL_UP"]
xform = g["xform"]


def _cube():
    v = np.array([[x, y, z] for x in (-.5, .5) for y in (-.5, .5) for z in (-.5, .5)])
    f = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
    return v, f


def _cone(seg, r1, r2, h):
    a = np.linspace(0, 2 * math.pi, seg, endpoint=False)
    bot = np.stack([np.cos(a) * r1, np.sin(a) * r1, np.full(seg, -h / 2)], 1)
    top = np.stack([np.cos(a) * r2, np.sin(a) * r2, np.full(seg, h / 2)], 1)
    v = np.concatenate([bot, top])
    f = [(i, (i + 1) % seg, seg + (i + 1) % seg, seg + i) for i in range(seg)]
    f.append(tuple(range(seg))[::-1])
    f.append(tuple(range(seg, 2 * seg)))
    return v, f


def _sphere(r, us, vs):
    v = [[0, 0, -r]]
    for j in range(1, vs):
        ph = math.pi * j / vs - math.pi / 2
        for i in range(us):
            th = 2 * math.pi * i / us
            v.append([r * math.cos(ph) * math.cos(th), r * math.cos(ph) * math.sin(th), r * math.sin(ph)])
    v.append([0, 0, r])
    f = []
    for i in range(us):
        f.append((0, 1 + (i + 1) % us, 1 + i))
    for j in range(vs - 2):
        for i in range(us):
            a = 1 + j * us + i
            b = 1 + j * us + (i + 1) % us
            f.append((a, b, b + us, a + us))
    last = len(v) - 1
    for i in range(us):
        a = 1 + (vs - 2) * us + i
        b = 1 + (vs - 2) * us + (i + 1) % us
        f.append((a, b, last))
    return np.array(v), f


class MockProp:
    def __init__(self, name):
        self.name = name
        self.parts = []  # (verts, faces, mat)
        self.mats = []
        self.stack = [Matrix.Identity(4)]

    def push(self, pos=(0, 0, 0), rot=(0, 0, 0)):
        self.stack.append(self.stack[-1] @ xform(pos, rot))

    def pop(self):
        self.stack.pop()

    def _add(self, v, f, m, mat):
        vv = np.c_[v, np.ones(len(v))] @ m.m.T
        self.parts.append((vv[:, :3], f, mat))

    def box(self, size, pos, mat, rot=(0, 0, 0)):
        v, f = _cube()
        self._add(v, f, self.stack[-1] @ xform(pos, rot, size), mat)

    def cyl(self, r, h, pos, mat, rot=(0, 0, 0), seg=16, r_top=None):
        v, f = _cone(seg, r, r if r_top is None else r_top, h)
        self._add(v, f, self.stack[-1] @ xform(pos, rot) @ CYL_UP, mat)

    def torus(self, R, r, pos, mat, rot=(0, 0, 0), seg=24, rseg=8):
        v = []
        for i in range(seg):
            u = 2 * math.pi * i / seg
            for j in range(rseg):
                w = 2 * math.pi * j / rseg
                v.append(((R + r * math.cos(w)) * math.cos(u), r * math.sin(w), (R + r * math.cos(w)) * math.sin(u)))
        f = []
        for i in range(seg):
            for j in range(rseg):
                f.append((i * rseg + j, i * rseg + (j + 1) % rseg, ((i + 1) % seg) * rseg + (j + 1) % rseg, ((i + 1) % seg) * rseg + j))
        self._add(np.array(v), f, self.stack[-1] @ xform(pos, rot), mat)

    def torus_m(self, R, r, m, mat, seg=16, rseg=6):
        self.push()
        self.stack[-1] = self.stack[-1] @ m
        self.torus(R, r, (0, 0, 0), mat, seg=seg, rseg=rseg)
        self.pop()

    def _seg(self, a, b, r1, r2, mat, seg):
        a, b = Vector(a), Vector(b)
        d = b - a
        q = Vector((0, 1, 0)).rotation_difference(d.normalized())
        m = self.stack[-1] @ Matrix.Translation((a + b) / 2) @ q.to_matrix().to_4x4() @ CYL_UP
        v, f = _cone(seg, r1, r2, d.length)
        self._add(v, f, m, mat)

    def tube(self, a, b, r, mat, seg=10):
        self._seg(a, b, r, r, mat, seg)

    def sphere(self, r, pos, mat, scale=(1, 1, 1), rot=(0, 0, 0), seg=16, rings=10):
        v, f = _sphere(r, seg, rings)
        self._add(v, f, self.stack[-1] @ xform(pos, rot, scale), mat)

    def capsule(self, a, b, r, mat, r2=None, seg=12):
        r2 = r if r2 is None else r2
        self._seg(a, b, r, r2, mat, seg)
        self.sphere(r, tuple(a), mat, seg=seg, rings=8)
        self.sphere(r2, tuple(b), mat, seg=seg, rings=8)

    # podpora pro .bm (ruční vrcholy) se v náhledu přeskočí
    @property
    def bm(self):
        raise RuntimeError("ruční síť – v náhledu nepodporováno")

    def finish(self, location=(0, 0, 0), **kw):
        write_obj(self.name, self.parts, -np.array(location, dtype=float))
        return None


def write_obj(name, parts, off):
    with open(os.path.join(OUT, name + ".obj"), "w") as f:
        f.write("# náhled modelu %s\n" % name)
        base = 1
        for k, (v, faces, mat) in enumerate(parts):
            f.write("o part%d\nusemtl %s\n" % (k, mat))
            for p in v + off:
                f.write("v %.5f %.5f %.5f\n" % tuple(p))
            for fc in faces:
                f.write("f " + " ".join(str(base + i) for i in fc) + "\n")
            base += len(v)


g["Prop"] = MockProp
done, failed = [], []
for b in g["BUILDERS"]:
    try:
        name = getattr(b, "__name__", "")
        p = b()
        if p is None:
            continue
        if ONLY and p.name not in ONLY:
            continue
        p.finish()
        done.append(p.name)
    except Exception as e:  # noqa: BLE001
        failed.append((getattr(b, "__name__", "?"), repr(e)[:80]))
print("náhled: %d modelů -> %s" % (len(done), OUT))
for f_ in failed:
    print("  přeskočeno:", f_)
