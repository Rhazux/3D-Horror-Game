"""Offline inverse grip fit for field_hand.py's skin.json. Millimetres.
python fit_grips.py path/to/skin.json output_dir [instrument ...]
NumPy, SciPy. The game consumes only the baked local transforms."""

import json
import sys
from pathlib import Path
import numpy as np
from scipy.optimize import least_squares
from scipy.spatial.transform import Rotation as R

Path(sys.argv[2]).mkdir(exist_ok=True, parents=True)
d = json.loads(Path(sys.argv[1]).read_text())
j = np.asarray(list(d["joints"].values()))
p = j[:, 0]
v = np.array(d["verts"])
v = v[np.unique(np.round(v[:, :3] / 4.2), axis=0, return_index=True)[1]]
b = v[:, 12:16].astype(int)
skin = np.concatenate([v[:, :3], np.ones_like(v[:, :1])], 1)
weights = np.zeros((len(v), 16))
for k in range(4):
    weights[np.arange(len(v)), b[:, k]] += v[:, 16 + k]
bb = (weights[:, :, None] * skin[:, None, :]).reshape(len(v), -1)
groups = np.argmax(weights, axis=1)


def unit(x):
    return np.array(x) / np.linalg.norm(x)


def frame(y, z):
    x = unit(np.cross(y, z))
    return np.array([x, unit(y), np.cross(x, unit(y))])


def box(x, ctr, half, r=0):
    q = np.abs(x - ctr) - half + r
    return np.sqrt(np.square(q.clip(0)).sum(1)) + q.max(1).clip(max=0) - r


def tube(x, rad):
    return np.hypot(x[:, 0], x[:, 2]) - rad


def poses(t):
    # Spread about the dorsal axis before bending. Each PIP/DIP is a hinge.
    a = t[6:15].reshape(3, 3)
    f = t[15:31].reshape(4, 4)
    rotations = np.zeros((16, 3))
    rotations[1:4] = a
    rotations[4::3, 0] = f[:, 0]
    if len(t)>31:
        rotations[4::3, 1] = t[31:35]
    rotations[4:, 2] = f[:, 1:].ravel()
    local = R.from_euler("ZYX", rotations, degrees=True)
    m = local.as_matrix()
    head = p.copy()
    for i in [2, 3]:
        head[i::3] = (
            head[i - 1 :: 3]
            + (m[i - 1 :: 3] @ (p[i::3] - p[i - 1 :: 3])[:, :, None])[:, :, 0]
        )
        m[i::3] = m[i - 1 :: 3] @ m[i::3]
    mat = np.concatenate((m, (head - (m @ p[:, :, None])[:, :, 0])[:, :, None]), 2)
    return local, mat


items = [
    "torch",
    "camera",
    "handset",
    "terminal",
    "sample",
    "print",
    "key",
    "lift_tape",
    "tweezers",
    "photo",
    "folio",
    "cassette",
    "torch_low",
    "torch_forward",
]


def fit(name):
    torch = name in ("torch", "torch_forward", "torch_low")
    k = "torch" if torch else name.removesuffix("_press")
    press = name.endswith("_press")
    power = k in items[:4]
    off = np.array([0.0, 0.0, 0.0])
    if power:
        basis = frame([1, 0.25, -0.06], [0, -1.0, 0.04])
        center = [0, 78, 33]
        thumb = [0, -32, 7, 0, -4, 4, 10, 0, 9]
        angles = [10, 48, 70, 44, -6, 51, 78, 48, -15, 54, 76, 45, -18, 53, 71, 41]
        if k == "torch":
            # A full palm wrap, a forward index and a low cradle.
            center, slope, reach = {
                "torch": ([2, 67, 33], .38, -.46),
                "torch_forward": ([6, 74, 34], .72, -.71),
                "torch_low": ([1, 68, 34], .2, -.36),
            }[name]
            basis = frame([1, slope, -.08], [0, -1, .06])
            thumb = [-7, -34, 0, 6, 1, -3, 11, 0, 4]
            angles = [5, 46, 77, 42, -5, 54, 80, 46, -12, 57, 78, 42, -17, 56, 71, 37]
            if name == "torch_forward":
                angles[:4] = [13, 30, 60, 34]
                off[1] = -5
            if name == "torch_low":
                thumb[1] = -22
                off[1] = 3
        if k == "camera":
            off = [12, 10, 1]
            center = [0, 76, 40]
            angles[:4] = [-10, 25, 48, 28]
        if k == "handset":
            center = [0, 79, 34]
        if k == "terminal":
            center = [0, 74, 32]
            basis = frame([1, 0.64, -0.03], [0, -1, 0])
    else:
        basis = frame([0.22, 0.82, 0.51], [0, -0.8, 0.55])
        center = [31, 99, 48]
        thumb = [-3, -18, 2, 4, -6, 5, 16, 0, 8]
        angles = [9, 27, 51, 32, -8, 40, 47, 24, -15, 45, 54, 30, -18, 47, 57, 32]
        if k == "print":
            off = [0, 9, 0]
            center = [32, 98, 51]
        if k == "tweezers":
            off = [0, 27, 0]
            basis = frame([0.22, 0.82, 0.51], [1, 0, 0])
        if k == "key":
            off = [0, -4, 0]
        if k == "lift_tape":
            off = [7, -6, 0]
        if k in ["photo", "folio", "cassette"]:
            off = {"photo": [11, 19, 0], "folio": [49, 0, 1], "cassette": [35, 14, 0]}[
                k
            ]
            basis = frame([0.6, 0.38, 0.72], [0, -0.88, 0.46])
            center = [34, 102, 50]
            angles[4:] = [-12, 41, 51, 27, -20, 48, 62, 38, -24, 54, 68, 43]
    start = np.array([*center, 0, 0, 0, *thumb, *angles], float)
    scale = np.array(
        [5, 4, 4, 11, 11, 11, 14, 18, 16, 13, 12, 13, 12, 8, 14] + [6, 13, 15, 12] * 4
    )
    lo = np.array(
        [-80.0] * 6 + [-28, -72, -25, -24, -25, -22, -12, -12, -8] + [-30, -4, 3, 1] * 4
    )
    hi = np.array(
        [140.0] * 6 + [32, 30, 40, 34, 25, 40, 45, 20, 45] + [26, 84, 100, 68] * 4
    )

    if torch:
        start=np.r_[start,[-4,2,7,10]]
        scale=np.r_[scale,[10]*4]
        lo=np.r_[lo,[-22]*4]
        hi=np.r_[hi,[25]*4]
    def evaluate(t, show=False):
        local, mat = poses(t)
        orient = R.from_rotvec(t[3:6], degrees=True).as_matrix() @ basis
        pos = off - orient @ t[:3]
        verts = (bb @ mat.transpose(0, 2, 1).reshape(-1, 3)) @ orient.T + pos
        ends = (mat @ np.c_[j[:, 1], np.ones(len(j))][:, :, None])[
            :, :, 0
        ] @ orient.T + pos
        pads = ends[3::3] * 0.73 + ends[2::3] * 0.27
        if k in ("torch", "terminal"):
            dist = tube(verts, 17.1 if k == "torch" else 14.4)
            if k == "torch":
                dist = np.minimum(dist, box(verts, [0, 36, 16], [6, 6, 2], 1))
        elif k == "handset":
            dist = np.minimum(
                box(verts, [0, 7, 0], [15, 62, 11.5], 7),
                box(np.abs(verts), [0, 74, 0], [24, 18, 26], 6),
            )
        elif k == "camera":
            dist = np.minimum(
                box(verts, [-37, 0, 1], [64, 37, 19], 4),
                box(verts, [5, 39, 0], [5, 2, 5], 1),
            )
        elif k in ["sample", "print"]:
            dist = (
                np.hypot(verts[:, 0], verts[:, 2])
                - (3.3 if k == "sample" else 7.6)
                + (np.maximum(-verts[:, 1] - 41, 0) ** 2) * 0.015
            )
        elif k == "tweezers":
            dist = box(verts, [0, 35, 0], [1.65 if press else 3.6, 48, 4], 0.5)
        else:
            x, y, w, h, depth = {
                "key": (0, -7, 11, 11, 2),
                "lift_tape": (0, 8, 16, 35, 0.4),
                "photo": (-38, 40, 66, 46, 0.7),
                "folio": (0, 57, 72, 97, 2.4),
                "cassette": (0, 21, 50, 32, 5.6),
            }[k]
            dist = box(verts, [x, y, 0], [w, h, depth])
        if k in ["folio", "photo", "cassette", "lift_tape"]:
            # A thin sheet has two distinct faces. The fingers must remain behind,
            # including when the distal joints begin on the wrong side of the sheet.
            xx, yy, zz = verts.T
            lower = np.maximum(abs(xx - x) - w, abs(yy - y) - h)
            dist = np.where(
                groups >= 4, np.maximum(lower, zz * -1 - depth - 0.35), dist
            )
            dist = np.where(
                (groups >= 1) & (groups <= 3),
                np.maximum(lower, zz - depth - 0.35),
                dist,
            )
        gap = np.full(16, 100.0)
        np.minimum.at(gap, groups, dist)
        res = [(t - start) / scale, dist.clip(max=0) * (2.0 if power else 4.0)]
        # A neutral wrist is not parallel to the nominal bone. Fit to the
        # centreline of the actual forearm loops from 0 to -65 mm.
        if k in ["sample","print","tweezers","lift_tape","key","torch"]:
            rear = orient @ unit([.05,-1.,.18])
            axial = reach if k == "torch" else -.73
            res.append(np.array([(rear[1]-axial)*(62. if torch else 27.)]))
        if power:
            if k == "torch":
                res += [
                    (t[15:] - start[15:]) / 7,
                    # Seat the barrel inside the palm, loading all three phalanges.
                    (t[[16,20,24,28]] + t[[17,21,25,29]] + t[[18,22,26,30]] - ([154,186,192,185] if name=="torch_forward" else [171,186,184,179]))*.26,
                    (t[[18,22,26,30]] - t[[17,21,25,29]]*.62)*.28,
                    (t[[15,19,23,27]] - start[[15,19,23,27]])*.28,
                    (np.diff(t[15:31].reshape(4,4)[:,1:],axis=0)).ravel()*.32,
                    gap[[4,7,10,13]] * .97,
                    (ends[[6,9,12,15],1]-[35,14,-6,-25])*1.15,
                    (ends[[6,9,12,15],0]-[-13,-7,-9,-14])*.45,
                    (ends[[6,9,12,15],2]-[21,22,22,19])*.49,
                    (np.diff(ends[[6,9,12,15],1])+18.)*.68,
                    (np.diff(ends[[5,8,11,14],1])+18.)*.52,
                    (np.diff(ends[[4,7,10,13],1])+18.)*.48,
                    (np.diff(ends[[6,9,12,15],2]))*.35,
                    (np.minimum(ends[[6,9,12,15],2]-17,0))*.55,
                    gap[[5,8,11,14]] * .78,
                    np.maximum(0, np.abs(verts[groups>=4,1])-54)*.28,
                    (t[:3]-start[:3])/2.3,
                    (t[3:6]) / 6,
                    (t[6:15] - start[6:15]) / 7,
                    (np.diff(ends[[6, 9, 12, 15]], axis=0) - [-1, -20, 0]).ravel()
                    * 0.26,
                ]
            res += [gap[[0, 3, 6, 9, 12, 15]] * 0.8, gap[[5, 8, 11, 14]] * 0.26]
            if k == "torch":
                res += [(pads[0] - [0, 35, 24]) * 0.72, (ends[3] - [0, 36, 22]) * 1.35]
            if k == "camera":
                res += [gap[[7,10,13]]*.62,
                    (pads[1] - [6, 48, 0]) * 0.65,
                    (ends[6] - [5, 45, 0]) * 0.66,
                    (pads[0] - [4, 14, 29]) * 0.25,
                ]
            if k in ["terminal", "handset"]:
                res += [(pads[0] - [-4, 27, 22]) * 0.31]
            if k == "terminal":
                res += [gap[[4,7,10,13]]*.65,np.maximum(verts[groups >= 4, 2] + 8, 0) * 0.46, (t[3:6]) / 6]
            if k == "torch":
                res += [
                    (ends[[6,9,12,15],2]-12.0)*.26,
                    (t[[16,20,24,28]]-start[[16,20,24,28]])*.24,
                    (pads[0] - [0, 36, 21]) * 0.5,
                ]
        else:
            r = {
                "print": 7.3,
                "sample": 3.3,
                "tweezers": 1.65 if press else 3.4,
                "lift_tape": 0.4,
                "key": 2,
                "photo": 0.7,
                "cassette": 5.5,
                "folio": 2.4,
            }[k]
            normal = np.array([1.0, 0, 0]) if k == "tweezers" else np.array([0.0, 0, 1])
            res += [
                (pads[0] - off - normal * (r + 8)) * 0.48,
                (pads[1] - off + normal * (r + 7)) * 0.48,
                gap[[3, 6]] * 1.6,
            ]
            if k in ["folio", "cassette", "photo"]:
                res += [gap[[9, 12]] * 1.15, (pads[2:, 2] + r + 7).clip(min=0) * 0.62]
            elif k == "lift_tape":
                res += [gap[[9]] * 0.45]
            elif k in ("sample", "print", "tweezers"):
                res += [(gap[[9]] - 1.0) * 0.36]
            res += [(t[19:] - start[19:]) / 9]
            res += [
                (np.linalg.norm(np.diff(ends[[9, 12, 15]], axis=0), axis=1) - 18) * 0.43
            ]
        for a in range(5):
            for b2 in range(a + 1, 5):
                q = (
                    ends[3 * a + 1 : 3 * a + 4, None, :]
                    - ends[None, 3 * b2 + 1 : 3 * b2 + 4, :]
                )
                res += [
                    (np.linalg.norm(q, axis=2) - (17 if a == 0 else 15))
                    .clip(max=0)
                    .ravel()
                    * 0.8
                ]
        if show:
            print(
                name,
                "gap",
                gap[[0, 3, 6, 9, 12, 15]].round(1),
                "end",
                ends[[3, 6]].round(1).tolist(),
                "wrist",
                pos.round(1),
                flush=True,
            )
            return [
                pos.tolist(),
                R.from_matrix(orient).as_quat().tolist(),
                local.as_quat().tolist(),
            ]
        return np.concatenate(res)

    if press:
        start = np.asarray(starts[k])
        scale = scale * 0.24
    torch = k == "torch"
    best = least_squares(evaluate, start, bounds=(lo, hi), max_nfev=74 if torch else 42, ftol=1.0e-5)
    starts[k] = best.x
    Path(sys.argv[2], name + ".json").write_text(json.dumps(evaluate(best.x, True)))


def emit(directory):
    from pathlib import Path

    w = Path(directory)

    def read(p):
        return p.read_text()

    def quat(q):
        return "Quaternion(" + ",".join(str(round(x, 7)) for x in q) + ").normalized()"

    data = "extends RefCounted\n## Offline skin/contact solve. See assets-raw/blender/fit_grips.py.\nstatic var poses := {\n"
    for k in "torch torch_forward torch_low camera handset terminal sample print tweezers tweezers_press lift_tape key photo folio cassette".split():
        a, q, r = json.loads(read(w / (k + ".json")))
        data += (
            '\t"'
            + k
            + '": [Transform3D(Basis('
            + quat(q)
            + "), Vector3("
            + ",".join(str(round(x / 1000, 7)) for x in a)
            + ")), [\n"
        )
        for i in range(1, 16, 3):
            data += "\t\t" + ", ".join(map(quat, r[i : i + 3])) + ",\n"
        data += "\t]],\n"
    (w / "field_contacts.gd").write_text(data + "}\n", encoding="utf-8", newline="\n")


starts = {}
for kind in sys.argv[3:] or items + ["tweezers_press"]:
    if kind == "tweezers_press" and "tweezers" not in starts:
        fit("tweezers")
    fit(kind)
if not sys.argv[3:]:
    emit(sys.argv[2])
