# Spuštění: python3 src/tests/glb_normals_audit.py src/assets/models
"""Najde v .glb sítě s otevřenými okraji (jednostranné plochy) a díly s obrácenými normálami."""
import json, struct, sys, glob, os
import numpy as np
from collections import defaultdict

CT = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
NC = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}

def load(path):
    b = open(path, "rb").read()
    _, _, _ = struct.unpack_from("<4sII", b, 0)
    jl, = struct.unpack_from("<I", b, 12)
    js = json.loads(b[20:20 + jl])
    off = 20 + jl
    bl, = struct.unpack_from("<I", b, off)
    binc = b[off + 8: off + 8 + bl]
    def acc(i):
        a = js["accessors"][i]; bv = js["bufferViews"][a["bufferView"]]
        dt = CT[a["componentType"]]; n = NC[a["type"]]
        start = bv.get("byteOffset", 0) + a.get("byteOffset", 0)
        stride = bv.get("byteStride", 0)
        if stride and stride != np.dtype(dt).itemsize * n:
            raw = np.frombuffer(binc, np.uint8, count=stride * a["count"], offset=start).reshape(a["count"], stride)
            return raw[:, :np.dtype(dt).itemsize * n].copy().view(dt).reshape(a["count"], n)
        return np.frombuffer(binc, dt, count=a["count"] * n, offset=start).reshape(a["count"], n)
    return js, acc

def audit(path):
    js, acc = load(path)
    out = []
    for m in js.get("meshes", []):
        for p in m["primitives"]:
            pos = acc(p["attributes"]["POSITION"]).astype(np.float64)
            idx = acc(p["indices"]).reshape(-1, 3) if "indices" in p else np.arange(len(pos)).reshape(-1, 3)
            mat = js["materials"][p["material"]] if "material" in p else {}
            # svaření vrcholů podle polohy (rozdělené normály/UV)
            key = np.round(pos / 1e-4).astype(np.int64)
            _, inv = np.unique(key, axis=0, return_inverse=True)
            tri = inv.reshape(-1)[idx]
            edges = defaultdict(int)
            for a, b, c in tri:
                for u, v in ((a, b), (b, c), (c, a)):
                    edges[(min(u, v), max(u, v))] += 1
            open_e = [e for e, k in edges.items() if k == 1]
            # komponenty
            par = list(range(inv.max() + 1))
            def f(x):
                while par[x] != x:
                    par[x] = par[par[x]]; x = par[x]
                return x
            for a, b, c in tri:
                par[f(a)] = f(b); par[f(b)] = f(c)
            comp = defaultdict(list)
            for t in tri:
                comp[f(t[0])].append(t)
            P = np.zeros((inv.max() + 1, 3))
            P[inv.reshape(-1)] = pos
            inverted = 0
            open_comps = 0
            for c, ts in comp.items():
                ts = np.array(ts)
                v = np.einsum("ij,ij->i", P[ts[:, 0]], np.cross(P[ts[:, 1]], P[ts[:, 2]])).sum() / 6
                ce = defaultdict(int)
                for a, b, cc in ts:
                    for u, w in ((a, b), (b, cc), (cc, a)):
                        ce[(min(u, w), max(u, w))] += 1
                closed = all(k == 2 for k in ce.values())
                if closed and v < -1e-7:
                    inverted += 1
                if not closed:
                    open_comps += 1
            out.append((m.get("name", "?"), mat.get("name", "?"), mat.get("doubleSided", False), len(tri), len(open_e), open_comps, inverted, len(comp)))
    return out

if __name__ == "__main__":
    for path in sorted(glob.glob(sys.argv[1] + "/*.glb")):
        for r in audit(path):
            name, mat, ds, nt, oe, oc, inv, nc = r
            if (oe and not ds) or inv:
                print(f"{os.path.basename(path):32s} mat={mat:18s} 2str={ds!s:5s} tri={nt:6d} otevř.hran={oe:5d} otevř.dílů={oc:3d}/{nc:3d} obrácených={inv}")
