"""Převod náhledových .obj (preview_models.py) na .glb – jen pro lokální testy bez Blenderu.
python3 obj_to_glb.py <složka_obj> <cílová_složka> [jméno ...]"""
import json
import os
import struct
import sys

import numpy as np


def load_obj(fn):
    verts, by_mat, mat = [], {}, "default"
    for line in open(fn):
        if line.startswith("v "):
            verts.append([float(x) for x in line.split()[1:4]])
        elif line.startswith("usemtl "):
            mat = line[7:].strip()
        elif line.startswith("f "):
            ids = [int(x) - 1 for x in line.split()[1:]]
            for k in range(1, len(ids) - 1):
                by_mat.setdefault(mat, []).append((ids[0], ids[k], ids[k + 1]))
    return np.array(verts, dtype=np.float32), by_mat


def write_glb(path, verts, by_mat):
    bin_parts, views, accessors, prims, mats = [], [], [], [], []
    off = 0

    def add(arr, target):
        nonlocal off
        b = arr.tobytes()
        pad = (-len(b)) % 4
        bin_parts.append(b + b"\0" * pad)
        views.append({"buffer": 0, "byteOffset": off, "byteLength": len(b), "target": target})
        off += len(b) + pad
        return len(views) - 1

    for mi, (mname, tris) in enumerate(by_mat.items()):
        t = np.array(tris)
        p = verts[t.reshape(-1)]
        a, b, c = p[0::3], p[1::3], p[2::3]
        n = np.cross(b - a, c - a)
        n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
        nn = np.repeat(n, 3, axis=0).astype(np.float32)
        idx = np.arange(len(p), dtype=np.uint32)
        vp = add(p.astype(np.float32), 34962)
        accessors.append({"bufferView": vp, "componentType": 5126, "count": len(p), "type": "VEC3",
                          "min": p.min(0).tolist(), "max": p.max(0).tolist()})
        pa = len(accessors) - 1
        vn = add(nn, 34962)
        accessors.append({"bufferView": vn, "componentType": 5126, "count": len(nn), "type": "VEC3"})
        na = len(accessors) - 1
        vi = add(idx, 34963)
        accessors.append({"bufferView": vi, "componentType": 5125, "count": len(idx), "type": "SCALAR"})
        ia = len(accessors) - 1
        mats.append({"name": mname, "pbrMetallicRoughness": {"baseColorFactor": [0.7, 0.7, 0.7, 1]}})
        prims.append({"attributes": {"POSITION": pa, "NORMAL": na}, "indices": ia, "material": mi})
    name = os.path.basename(path)[:-4]
    gltf = {"asset": {"version": "2.0"}, "scene": 0, "scenes": [{"nodes": [0]}],
            "nodes": [{"name": name, "mesh": 0}], "meshes": [{"name": name, "primitives": prims}],
            "materials": mats, "accessors": accessors, "bufferViews": views,
            "buffers": [{"byteLength": off}]}
    js = json.dumps(gltf).encode()
    js += b" " * ((-len(js)) % 4)
    binb = b"".join(bin_parts)
    total = 12 + 8 + len(js) + 8 + len(binb)
    with open(path, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, total))
        f.write(struct.pack("<II", len(js), 0x4E4F534A) + js)
        f.write(struct.pack("<II", len(binb), 0x004E4942) + binb)


if __name__ == "__main__":
    src, dst = sys.argv[1], sys.argv[2]
    only = sys.argv[3:]
    os.makedirs(dst, exist_ok=True)
    for fn in sorted(os.listdir(src)):
        if fn.endswith(".obj") and (not only or fn[:-4] in only):
            v, m = load_obj(os.path.join(src, fn))
            write_glb(os.path.join(dst, fn[:-4] + ".glb"), v, m)
    print("glb hotovo")
