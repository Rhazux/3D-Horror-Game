"""Exhaustive axis and distance checks for the 128-voxel Godot SDFGI grid.

Run with Python 3.12. This supplements (and cannot replace) replaying the
Windows builds and comparing the resulting frames.
"""
from itertools import product
from math import sqrt
from struct import pack, unpack


def f32(n):
    return unpack("<f", pack("<f", n))[0]


def validate():
    cells = set()
    for lane in range(512):
        for i in range(lane, 1000, 512):
            x, y, z = i % 10, i // 10 % 10, i // 100
            assert (x, y, z) not in cells
            cells.add((x, y, z))
    assert cells == set(product(range(10), repeat=3))
    for x, y, z in product(range(8), repeat=3):
        for i, (a, b, c) in enumerate(product(range(3), repeat=3)):
            index = x + 10*y + 100*z + i//9 + (i//3 % 3)*10 + (i % 3)*100
            assert index == (x+a) + (y+b)*10 + (z+c)*100 and 0 <= index < 1000
    for byte, shift in product(range(256), (0, 8, 16, 24)):
        assert ((byte << shift) >> shift) & 255 == byte
    # All actual squared distances are a subset of this interval.
    # x, y and z are either integer or all half-integer simultaneously.
    for fraction in (0, .75):
        previous = -1
        for n in range(3*128**2 + 1):
            d2 = f32(n + fraction)
            assert int(d2) == n
            distance = f32(sqrt(d2))
            assert distance > previous
            previous = distance
            assert ((int(d2) << 5) | 26) < ((n+1) << 5) < 0xffffffff
    print("SDFGI PASS 1000 shared slots, 13824 neighbours, 98306 distance keys")


if __name__ == "__main__":
    validate()
