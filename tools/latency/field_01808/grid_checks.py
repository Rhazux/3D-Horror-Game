"""Independent numerical regression checks for Ledger 05, High R4 (stdlib only)."""
from itertools import product
from random import Random
from struct import pack, unpack


def check_rectangles(rng):
    # Local coordinates: the wall is in Z=0, light and box on opposite sides.
    accepted = 0
    for parallel in (True, False):
        margin = .09 if parallel else .045
        for _ in range(25000):
            lo = [rng.uniform(-5, 5), rng.uniform(-2, 4), rng.uniform(-11, -1.5)]
            hi = [n + rng.uniform(.002, 1.3) for n in lo]
            lx, ly, lz = rng.uniform(-4, 4), rng.uniform(-2, 5), rng.uniform(.2, 9)
            p, q = [-z / lz if parallel else lz / (lz - z) for z in (lo[2], hi[2])]
            bounds = []
            for axis, light in enumerate((lx, ly)):
                a, b = lo[axis], hi[axis]
                if parallel:
                    bounds.extend([a + min(light*p, light*q), b + max(light*p, light*q)])
                else:
                    bounds.extend([light + min((a-light)*p, (a-light)*q), light + max((b-light)*p, (b-light)*q)])
            corners = []
            for x, y, z in product(*zip(lo, hi)):
                dx, dy, dz = (lx, ly, lz) if parallel else (lx-x, ly-y, lz-z)
                corners.append((x-dx*z/dz, y-dy*z/dz))
            actual = [op(points) for points in zip(*corners) for op in (min, max)]
            assert all(abs(a-b) < 1e-10 for a, b in zip(bounds, actual))
            inside = lambda x, y: -2+margin < x < 2-margin and margin < y < 3-margin
            cover = inside(bounds[0], bounds[2]) and inside(bounds[1], bounds[3])
            assert cover == all(inside(*point) for point in corners)
            accepted += cover
    assert 0 < accepted < 50000
    print("50000 projections checked against all eight corners,", accepted, "inside")


def check_seeds(rng):
    for half in (False, True):
        for run in range(8000):
            p = [rng.randrange(64)*2 + .5 if half else rng.randrange(128) for _ in range(3)]
            best, rank = None, 8388608
            for i in range(27):
                if not run or rng.randrange(9) == 0:
                    continue
                q = [rng.randrange(128) for _ in range(3)]
                # Original squared distance comparison including equal-distance seeds.
                d2 = sum((x-y)**2 for x, y in zip(q, p))
                if best is None or d2 < best[0]:
                    best = d2, i
                value = (65536 + sum(x*x for x in q) - 2*sum(x*y for x, y in zip(q, p)))*32 + i
                assert 0 <= value < 8388608 and unpack("f", pack("f", value))[0] == value
                rank = min(rank, value)
            assert (None if rank == 8388608 else int(rank) & 31) == (best and best[1])
    print("16000 seed selections checked, including invalid seeds")


if __name__ == "__main__":
    rng = Random(1808)
    check_rectangles(rng)
    check_seeds(rng)
