"""Minimální náhrada modulu mathutils (Blender) pro běh hospital_props.py mimo Blender."""
import math

import numpy as np


class Vector:
    def __init__(self, v=(0, 0, 0)):
        self.v = np.array(list(v), dtype=float)

    x = property(lambda s: s.v[0])
    y = property(lambda s: s.v[1])
    z = property(lambda s: s.v[2])

    def __getitem__(self, i): return self.v[i]
    def __iter__(self): return iter(self.v.tolist())
    def __len__(self): return len(self.v)
    def __add__(self, o): return Vector(self.v + _a(o))
    def __sub__(self, o): return Vector(self.v - _a(o))
    def __neg__(self): return Vector(-self.v)
    def __mul__(self, k): return Vector(self.v * k)
    __rmul__ = __mul__
    def __truediv__(self, k): return Vector(self.v / k)
    @property
    def length(self): return float(np.linalg.norm(self.v))
    def normalized(self): return Vector(self.v / max(self.length, 1e-12))
    def dot(self, o): return float(self.v @ _a(o))
    def cross(self, o): return Vector(np.cross(self.v, _a(o)))

    def rotation_difference(self, o):
        a = self.normalized().v
        b = Vector(o).normalized().v
        c = np.cross(a, b)
        d = float(a @ b)
        if d < -0.999999:
            axis = np.cross(a, [1, 0, 0])
            if np.linalg.norm(axis) < 1e-6:
                axis = np.cross(a, [0, 1, 0])
            axis /= np.linalg.norm(axis)
            return Quaternion((0, *axis))
        q = np.array([1 + d, *c])
        return Quaternion(q / np.linalg.norm(q))


def _a(o):
    return o.v if isinstance(o, Vector) else np.array(list(o), dtype=float)


class Quaternion:
    def __init__(self, q):
        self.q = np.array(q, dtype=float)

    def to_matrix(self):
        w, x, y, z = self.q
        return Matrix(((1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)),
                       (2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)),
                       (2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y))))


class Matrix:
    def __init__(self, rows):
        self.m = np.array(rows, dtype=float)

    def __matmul__(self, o):
        if isinstance(o, Matrix):
            return Matrix(self.m @ o.m)
        v = _a(o)
        if self.m.shape[0] == 4 and len(v) == 3:
            r = self.m @ np.append(v, 1.0)
            return Vector(r[:3])
        return Vector(self.m @ v)

    def to_4x4(self):
        if self.m.shape[0] == 4:
            return Matrix(self.m)
        m = np.eye(4)
        m[:3, :3] = self.m
        return Matrix(m)

    def to_3x3(self): return Matrix(self.m[:3, :3])
    def inverted(self): return Matrix(np.linalg.inv(self.m))
    def copy(self): return Matrix(self.m.copy())

    @staticmethod
    def Identity(n): return Matrix(np.eye(n))

    @staticmethod
    def Translation(v):
        m = np.eye(4)
        m[:3, 3] = _a(v)
        return Matrix(m)

    @staticmethod
    def Diagonal(d):
        return Matrix(np.diag(list(d)))

    @staticmethod
    def Rotation(angle, size, axis):
        c, s = math.cos(angle), math.sin(angle)
        if axis == "X":
            r = [[1, 0, 0], [0, c, -s], [0, s, c]]
        elif axis == "Y":
            r = [[c, 0, s], [0, 1, 0], [-s, 0, c]]
        else:
            r = [[c, -s, 0], [s, c, 0], [0, 0, 1]]
        m = np.eye(size)
        m[:3, :3] = r
        return Matrix(m)


class Euler:
    def __init__(self, angles, order="XYZ"):
        self.a = list(angles)
        self.order = order

    def to_matrix(self):
        mats = {"X": Matrix.Rotation(self.a[0], 3, "X"), "Y": Matrix.Rotation(self.a[1], 3, "Y"), "Z": Matrix.Rotation(self.a[2], 3, "Z")}
        # Blender: pořadí 'ZXY' znamená aplikovat Z, pak X, pak Y -> R = Ry @ Rx @ Rz
        m = np.eye(3)
        for ax in self.order:
            m = mats[ax].m @ m
        return Matrix(m)
