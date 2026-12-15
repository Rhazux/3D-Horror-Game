"""Reference checks for the fixed 128^3 Godot SDFGI grid used by High R3.

These guard the math and dispatch layout. They do not execute the driver.
Use the paired Windows captures for an independent check of actual rendering.
"""
from itertools import product
from pathlib import Path
import math
import random


PATCH = Path(__file__).resolve().parents[2] / "engine/sdfgi-frame-balance.patch"


def check(ok, message):
    if not ok:
        raise ValueError(message)


def distances():
    # R2.1 tie order is X outermost and Z innermost. The original loop
    # maps i%3 to Z, not Y. Validate key and original rank for every offset.
    legacy = {i: i//9 + ((i//3) % 3)*10 + (i % 3)*100 for i in range(27)}
    triplets = {i+9*x: x + (i//3)*10 + (i % 3)*100
                for i in range(9) for x in range(3)}
    check(triplets == legacy, "tie order")
    for d in range(-127, 128):
        check(d*d + 2*d + 1 == (d+1)**2, "squared block refinement")
    check(3 * 128**2 < 2**24, "float exactness")


def tiles():
    # Every active lane writes a distinct byte. A wavefront reads only
    # lower steps. Empty tiles have at least one valid predecessor for
    # every in-bounds point, even when clipped by one or more axes.
    sizes = [1, 3, 6, 10, 15, 21, 28, 36, 42, 46, 48]
    jobs = set()
    for step, n in enumerate(sizes + sizes[::-1]):
        wave = [j for lane in range(64) for j in range(lane, n * 8, 64)]
        check(len(set(wave)) == n * 8, "coverage")
        jobs.update((step, j >> 3, j & 7) for j in wave)
    check(len(jobs) == 4096, "tile size")
    for bounds in product(((0, 8), (0, 16), (8, 16)), repeat=3):
        for p in product(*(range(*pair) for pair in bounds)):
            for axis, x in enumerate(p):
                if x < 7 or x > 8:
                    lo, hi = bounds[axis]
                    check(lo <= x + (1 if x < 7 else -1) < hi, "missing parent")


def probes():
    rng = random.Random(14450001)
    shared = clipped = 0
    for _ in range(1024):
        base = [rng.randrange(-1, 17) for _ in range(3)]
        world = [rng.randrange(-64, 65) for _ in range(3)]
        point = [v + rng.choice((0., 0.0625, rng.random(), 0.9375, 0.999)) for v in base]
        clamp = 7.5 / 8.0
        def coord(i, bit):
            centre = base[i] + bit
            return min(centre + clamp, max(point[i], centre - clamp))
        same = all(coord(i, 0) == coord(i, 1) for i in (0, 1))
        shared += int(same)
        clipped += int(not same)
        mask = sum(((base[i] + world[i]) & 1) << i for i in range(3))
        for j in range(8):
            bits = [(j >> i) & 1 for i in range(3)]
            channel = sum(((base[i] + world[i] + bits[i]) & 1) << i for i in range(3))
            check((j ^ mask) == channel, "occlusion parity")
            if same:
                for i in (0, 1):
                    check(coord(i, 0) == coord(i, bits[i]), "coincident coordinates")
    check(shared and clipped, "paths")
    return shared, clipped


def shadow():
    rng = random.Random(317)
    for _ in range(1024):
        v = [rng.uniform(-1, 1) for _ in range(3)]
        norm = math.hypot(*v)
        for x in v[:2]:
            a = (x/norm) / (1.0 + abs(v[2]/norm))
            b = x / (norm + abs(v[2]))
            check(math.isclose(a, b, abs_tol=1e-14), "paraboloid projection")


if __name__ == "__main__":
    text = PATCH.read_text(encoding="utf-8")
    check("base + (i / 3u) * tile_edge + (i % 3u) * tile_plane" in text, "tile indexing")
    check(text.count("probe_axis_count, SDFGI::SH_SIZE);") == 2, "both history passes")
    check("if (sf_solid == 0u)" in text and "if (!share_xy)" in text, "fallback paths")
    distances()
    tiles()
    shadow()
    print("PASS grid, projection, parity, matching and clipped samples", probes())
