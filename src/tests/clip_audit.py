"""
Kontrola prolínání modelů (vývojářský nástroj).

1) godot --headless --path src res://tests/dump_scene.tscn   -> /tmp/scene_dump.bin/.json
2) python3 src/tests/clip_audit.py [--open]

Každý model se rozdělí na souvislé díly (kvádry, válce...). Pro každou dvojici dílů
různých vlastníků (nábytek, zeď, dveře, cedulka...) se zjistí, jak hluboko body jednoho
dílu (vrcholy a body na hranách) pronikají do konvexního obalu druhého dílu.
Vypíše dvojice s průnikem větším než práh.
"""
import json
import sys
from collections import defaultdict

import numpy as np
from scipy.spatial import ConvexHull, QhullError

TH = float(next((a.split("=")[1] for a in sys.argv if a.startswith("--th=")), 0.015))
BASE = next((a.split("=")[1] for a in sys.argv if a.startswith("--dump=")), "/tmp/scene_dump")

MODELS = next((a.split("=")[1] for a in sys.argv if a.startswith("--models=")), "")
if MODELS:
    index, raw = [], b""
else:
    index = json.load(open(BASE + ".json"))
    raw = open(BASE + ".bin", "rb").read()


def owner_class(o):
    if o.startswith("prop:"):
        return "prop"
    if o.startswith("label:"):
        return "label"
    if o.startswith("door") or "door_leaf" in o:
        return "door"
    return "level"


class Comp:
    __slots__ = ("owner", "cls", "pts", "lo", "hi", "eq", "flat", "samples", "label")


comps = []


def components(verts, idx):
    """Rozdělí trojúhelníkovou síť na souvislé díly (podle sdílených pozic vrcholů)."""
    key = np.round(verts / 1e-4).astype(np.int64)
    _, inv = np.unique(key, axis=0, return_inverse=True)
    inv = inv.ravel()
    parent = np.arange(inv.max() + 1)

    def find(a):
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a

    tris = inv[idx.reshape(-1, 3)]
    for a, b, c in tris:
        ra, rb, rc = find(a), find(b), find(c)
        if ra != rb:
            parent[rb] = ra
        if ra != rc:
            parent[find(rc)] = ra
    roots = np.array([find(i) for i in range(len(parent))])
    groups = defaultdict(list)
    for t, (a, b, c) in enumerate(tris):
        groups[roots[a]].append(t)
    out = []
    flat_tris = idx.reshape(-1, 3)
    for r, tl in groups.items():
        ti = flat_tris[tl]
        vi = np.unique(ti)
        edges = np.concatenate([ti[:, [0, 1]], ti[:, [1, 2]], ti[:, [2, 0]]])
        out.append((verts[vi], verts[edges[:, 0]], verts[edges[:, 1]]))
    return out


def edge_samples(pts, ea, eb, step=0.02):
    s = [pts]
    d = np.linalg.norm(eb - ea, axis=1)
    for k in (0.25, 0.5, 0.75):
        s.append(ea + (eb - ea) * k)
    long = d > step * 4
    if long.any():
        n = 12
        for k in range(1, n):
            s.append(ea[long] + (eb[long] - ea[long]) * (k / n))
    return np.unique(np.round(np.concatenate(s), 5), axis=0)


for e in index:
    off = e["off"]
    nv = e["nv"]
    v = np.frombuffer(raw, dtype=np.float32, count=nv * 3, offset=off).reshape(-1, 3).astype(np.float64)
    if e["kind"] == "label":
        parts = [(v, v[[0, 1, 2, 3]], v[[4, 5, 6, 7]])]
    else:
        idx = np.frombuffer(raw, dtype=np.int32, count=e["ni"], offset=off + nv * 12)
        if e["kind"] in ("box", "prim"):
            ti = idx.reshape(-1, 3)
            edges = np.concatenate([ti[:, [0, 1]], ti[:, [1, 2]], ti[:, [2, 0]]])
            parts = [(v, v[edges[:, 0]], v[edges[:, 1]])]
        else:
            parts = components(v, idx)
    for pts, ea, eb in parts:
        c = Comp()
        c.owner = e["owner"]
        c.cls = owner_class(c.owner)
        c.label = e.get("name", "")
        c.pts = pts
        c.lo = pts.min(0)
        c.hi = pts.max(0)
        ext = c.hi - c.lo
        c.flat = ext.min() < 0.004 or len(pts) < 4
        c.eq = None
        if not c.flat:
            try:
                c.eq = ConvexHull(pts).equations
            except (QhullError, ValueError):
                c.flat = True
        c.samples = edge_samples(pts, ea, eb)
        comps.append(c)

if MODELS:
    import glob
    import os
    for fn in sorted(glob.glob(os.path.join(MODELS, "*.obj"))):
        name = os.path.basename(fn)[:-4]
        part_v, part_f = [], []
        allv = []
        cur = None
        for line in open(fn):
            if line.startswith("o "):
                cur = [len(allv), []]
                part_f.append(cur)
            elif line.startswith("v "):
                allv.append([float(x) for x in line.split()[1:4]])
            elif line.startswith("f "):
                cur[1].append([int(x) - 1 for x in line.split()[1:]])
        allv = np.array(allv)
        for start, faces in part_f:
            vi = sorted({i for f in faces for i in f})
            pts = allv[vi]
            ea = np.array([allv[f[k]] for f in faces for k in range(len(f))])
            eb = np.array([allv[f[(k + 1) % len(f)]] for f in faces for k in range(len(f))])
            c = Comp()
            c.owner = "prop:%s@0" % name
            c.cls = "prop"
            c.label = ""
            c.pts = pts
            c.lo, c.hi = pts.min(0), pts.max(0)
            c.flat = (c.hi - c.lo).min() < 0.004
            c.eq = None
            c.samples = edge_samples(pts, ea, eb)
            comps.append(c)
print("dílů:", len(comps))
LO = np.array([c.lo for c in comps])
HI = np.array([c.hi for c in comps])


def depth(samples, eq):
    # průnik bodu do konvexního obalu = -max(n·p + d); kladný = uvnitř
    dist = samples @ eq[:, :3].T + eq[:, 3]
    return float(-dist.max(axis=1).min())


def skip(a, b):
    if a.owner == b.owner:
        return True
    if a.cls == "level" and b.cls == "level":
        # stavební díly navzájem (zdi, rámy, madla) – jen cedulky proti ostatním
        ga = a.owner.split("@")[0]
        gb = b.owner.split("@")[0]
        if ga == gb:
            return True
        return not ("grp" in ga or "grp" in gb)
    return False


def pca(pts):
    c = pts.mean(0)
    _, _, vt = np.linalg.svd(pts - c, full_matrices=False)
    return c, vt


def pierce(a, b):
    """Prochází díl a skrz tenkou desku b (vyčuhuje na obou stranách)?"""
    c, ax = pca(b.pts)
    pb = (b.pts - c) @ ax.T
    lo, hi = pb.min(0), pb.max(0)
    ext = hi - lo
    if ext[2] > 0.08 or ext[1] < 0.06:
        return 0.0
    pa = (a.samples - c) @ ax.T
    inside = (pa[:, 0] > lo[0] + 0.01) & (pa[:, 0] < hi[0] - 0.01) & (pa[:, 1] > lo[1] + 0.01) & (pa[:, 1] < hi[1] - 0.01)
    if inside.sum() < 2:
        return 0.0
    z = pa[inside, 2]
    below = lo[2] - z.min()
    above = z.max() - hi[2]
    if below > 0.005 and above > 0.005:
        return min(below, above)
    return 0.0



results = defaultdict(float)
for i, a in enumerate(comps):
    ov = np.all((LO <= a.hi + 1e-3) & (HI >= a.lo - 1e-3), axis=1)
    ov[: i + 1] = False
    for j in np.nonzero(ov)[0]:
        b = comps[j]
        if skip(a, b):
            continue
        d = 0.0
        wa, wb = a.owner.startswith("level:wall"), b.owner.startswith("level:wall")
        ga, gb = "level:grp" in a.owner, "level:grp" in b.owner
        if (wa and gb) or (wb and ga):
            # okna/zárubně jsou zapuštěné ve zdi – chyba je jen, když prostrčí zeď skrz
            g, w = (b, a) if wa else (a, b)
            d = pierce(g, w)
            if d > TH:
                k = tuple(sorted((a.owner, b.owner)))
                results[k] = max(results[k], d)
            continue
        if b.eq is not None:
            d = max(d, depth(a.samples, b.eq))
        if a.eq is not None:
            d = max(d, depth(b.samples, a.eq))
        if d > TH:
            k = tuple(sorted((a.owner, b.owner)))
            results[k] = max(results[k], d)



# ---- průniky skrz tenké desky uvnitř jednoho modelu (např. krabice skrz bočnici regálu)
by_model = defaultdict(list)
seen_models = {}
for c in comps:
    if c.cls != "prop" or c.flat:
        continue
    mname = c.owner.split(":")[1].split("@")[0]
    inst = c.owner
    if seen_models.setdefault(mname, inst) != inst:
        continue
    by_model[mname].append(c)
intra = []
for mname, cl in by_model.items():
    lo = np.array([c.lo for c in cl]); hi = np.array([c.hi for c in cl])
    for i, a in enumerate(cl):
        ov = np.all((lo <= a.hi + 1e-3) & (hi >= a.lo - 1e-3), axis=1)
        ov[i] = False
        for j in np.nonzero(ov)[0]:
            d = pierce(a, cl[j])
            if d > 0.008:
                intra.append((mname, d, a.hi - a.lo, (a.lo + a.hi) / 2, cl[j].hi - cl[j].lo))
print("=== PRŮNIKY SKRZ DESKY UVNITŘ MODELŮ ===")
for mname, d, ea, ca, eb in sorted(intra, key=lambda r: r[0]):
    print("%-22s %4.1f cm  díl %s v %s  skrz desku %s" % (mname, d * 100, np.round(ea, 2), np.round(ca, 2), np.round(eb, 2)))
print("=== PRŮNIKY MEZI OBJEKTY ===")
# Záměrné průniky (s důvodem) – nevypisují se jako chyby.
IGNORE = [
    ("morgue_drawer", "morgue_fridge", "vysouvací box je zasunutý v chladicí skříni"),
    ("morgue_drawer", "level:wall", "zadní konec zasunutého boxu je schovaný za zdí, hráč ho nevidí"),
    ("rubble", "level:wall", "hromada suti leží částečně zabořená v podlaze"),
    ("fuse", "tin_box", "pojistka leží v plechové krabičce"),
    ("body_covered_lower", "body_covered_upper", "dvě poloviny jednoho těla pod prostěradlem"),
]


def ignored(a, b):
    for x, y, _ in IGNORE:
        if (x in a and y in b) or (x in b and y in a):
            return True
    return False


rows = sorted(((k, v) for k, v in results.items() if not ignored(*k)), key=lambda kv: -kv[1])
for (a, b), d in rows:
    print("%5.1f cm  %s  x  %s" % (d * 100, a, b))
print("CELKEM:", len(rows))
