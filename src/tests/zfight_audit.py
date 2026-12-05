"""
Hledání „blikajících“ ploch (z-fighting) v modelech.

python3 src/tests/zfight_audit.py /tmp/model_preview [jméno ...]

Model z náhledu (.obj, každý díl zvlášť) se rozloží na stěny. Dvě stěny RŮZNÝCH dílů,
které leží ve stejné rovině, míří stejným směrem a překrývají se, se v enginu
přetahují o pixel – podle úhlu kamery prosvítá jednou jedna, jednou druhá
(typicky bílý plech skrz dřevo). Takové dvojice skript vypíše.
"""
import glob
import os
import sys

import numpy as np

EPS_D = 0.0008      # vzdálenost rovin (m)
EPS_N = 0.9995      # shoda normál
MIN_AREA = 0.0004   # 2 × 2 cm


def load(fn):
    verts, parts = [], []
    cur = None
    for line in open(fn):
        if line.startswith("o "):
            cur = {"faces": [], "mat": ""}
            parts.append(cur)
        elif line.startswith("usemtl "):
            cur["mat"] = line[7:].strip()
        elif line.startswith("v "):
            verts.append([float(x) for x in line.split()[1:4]])
        elif line.startswith("f "):
            cur["faces"].append([int(x) - 1 for x in line.split()[1:]])
    V = np.array(verts)
    out = []
    for pi, p in enumerate(parts):
        for f in p["faces"]:
            P = V[f]
            n = np.cross(P[1] - P[0], P[2] - P[0])
            ln = np.linalg.norm(n)
            if ln < 1e-12:
                continue
            n /= ln
            out.append((pi, p["mat"], P, n, float(n @ P[0])))
    return out


def basis(n):
    a = np.array([1.0, 0, 0]) if abs(n[0]) < 0.9 else np.array([0, 1.0, 0])
    u = np.cross(n, a)
    u /= np.linalg.norm(u)
    return u, np.cross(n, u)


def inside(pts, poly):
    """Body uvnitř konvexního 2D polygonu (libovolná orientace)."""
    s = None
    ok = np.ones(len(pts), bool)
    for i in range(len(poly)):
        a, b = poly[i], poly[(i + 1) % len(poly)]
        c = (b[0] - a[0]) * (pts[:, 1] - a[1]) - (b[1] - a[1]) * (pts[:, 0] - a[0])
        if s is None:
            s = np.sign(np.sum(c)) or 1.0
        ok &= c * s > 1e-7
    return ok


def area(poly):
    x, y = poly[:, 0], poly[:, 1]
    return 0.5 * abs(np.dot(x, np.roll(y, 1)) - np.dot(y, np.roll(x, 1)))


def check(fn):
    faces = load(fn)
    res = []
    lo = np.array([f[2].min(0) for f in faces])
    hi = np.array([f[2].max(0) for f in faces])
    for i, (pa, ma, Pa, na, da) in enumerate(faces):
        ov = np.all((lo <= hi[i] + 1e-3) & (hi >= lo[i] - 1e-3), axis=1)
        ov[: i + 1] = False
        for j in np.nonzero(ov)[0]:
            pb, mb, Pb, nb, db = faces[j]
            # stejný materiál ve stejné rovině vypadá stejně – blikání není vidět
            if pb == pa or mb == ma or na @ nb < EPS_N or abs(da - db) > EPS_D:
                continue
            u, v = basis(na)
            A = np.c_[Pa @ u, Pa @ v]
            B = np.c_[Pb @ u, Pb @ v]
            # vzorky na menší stěně uvnitř větší
            S, L = (A, B) if area(A) < area(B) else (B, A)
            g = np.linspace(0.05, 0.95, 7)
            w = np.array([(a, b) for a in g for b in g])
            c = S.mean(0)
            pts = np.concatenate([c + (S[k] - c) * w[:, :1] * 1.0 for k in range(len(S))])
            frac = inside(pts, L).mean()
            ov_area = frac * area(S)
            if ov_area > MIN_AREA:
                res.append((ov_area, pa, pb, ma, mb, Pa.mean(0)))
    return res


if __name__ == "__main__" and "--dump" not in sys.argv:
    d = sys.argv[1]
    only = sys.argv[2:]
    total = 0
    for fn in sorted(glob.glob(os.path.join(d, "*.obj"))):
        name = os.path.basename(fn)[:-4]
        if only and name not in only:
            continue
        r = check(fn)
        seen = set()
        for a, pa, pb, ma, mb, c in sorted(r, key=lambda t: -t[0]):
            k = (pa, pb)
            if k in seen:
                continue
            seen.add(k)
            total += 1
            print("%-22s %6.0f cm²  díl %d (%s) × díl %d (%s) u %s" % (name, a * 1e4, pa, ma, pb, mb, np.round(c, 2)))
    print("CELKEM:", total)


def check_dump(base="/tmp/scene_dump"):
    """Stejná kontrola pro celou mapu (export z tests/dump_scene.tscn): plochy různých objektů."""
    import json
    index = json.load(open(base + ".json"))
    raw = open(base + ".bin", "rb").read()
    faces = []
    for e in index:
        if e["kind"] == "label":
            continue
        nv, off = e["nv"], e["off"]
        V = np.frombuffer(raw, dtype=np.float32, count=nv * 3, offset=off).reshape(-1, 3).astype(float)
        I = np.frombuffer(raw, dtype=np.int32, count=e["ni"], offset=off + nv * 12).reshape(-1, 3)
        for t in I:
            P = V[t]
            n = np.cross(P[1] - P[0], P[2] - P[0])
            ln = np.linalg.norm(n)
            if ln < 1e-10:
                continue
            n /= ln
            faces.append((e["owner"], P, n, float(n @ P[0])))
    print("trojúhelníků:", len(faces))
    # seskupení podle roviny (zaokrouhlená normála a vzdálenost) – porovnávají se jen kandidáti
    from collections import defaultdict
    buckets = defaultdict(list)
    for i, (o, P, n, d) in enumerate(faces):
        for dd in (np.floor(d / EPS_D), np.floor(d / EPS_D) - 1):
            key = (tuple(np.round(n, 2)), int(dd))
            buckets[key].append(i)
    hits = {}
    done = set()
    for key, ids in buckets.items():
        owners = {faces[i][0] for i in ids}
        if len(owners) < 2:
            continue
        for x in range(len(ids)):
            i = ids[x]
            oa, Pa, na, da = faces[i]
            for y in range(x + 1, len(ids)):
                j = ids[y]
                ob, Pb, nb, db = faces[j]
                if ob == oa or (i, j) in done:
                    continue
                done.add((i, j))
                if oa.startswith("level:wall") and ob.startswith("level:wall"):
                    continue
                if na @ nb < EPS_N or abs(da - db) > EPS_D:
                    continue
                if np.any(Pa.min(0) > Pb.max(0) + 1e-3) or np.any(Pb.min(0) > Pa.max(0) + 1e-3):
                    continue
                u, v = basis(na)
                A = np.c_[Pa @ u, Pa @ v]
                B = np.c_[Pb @ u, Pb @ v]
                S, L = (A, B) if area(A) < area(B) else (B, A)
                g = np.linspace(0.05, 0.95, 6)
                c = S.mean(0)
                pts = np.concatenate([c + (S[k] - c) * g[:, None] for k in range(len(S))])
                a = inside(pts, L).mean() * area(S)
                if a > MIN_AREA / 4:
                    k2 = tuple(sorted((oa, ob)))
                    hits[k2] = hits.get(k2, 0) + a
    for (a, b), ar in sorted(hits.items(), key=lambda kv: -kv[1]):
        print("%6.0f cm²  %s  ×  %s" % (ar * 1e4, a, b))
    print("CELKEM:", len(hits))


if __name__ == "__main__" and "--dump" in sys.argv:
    check_dump()
