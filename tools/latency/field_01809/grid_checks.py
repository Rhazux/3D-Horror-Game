"""Independent CPU reference checks for Ledger 05 High R5. Run with Python 3."""
from itertools import product
from random import Random


GRID = 128
CORNERS = tuple((i & 1, (i >> 1) & 1, i >> 2) for i in range(8))
OFFSETS = tuple(product((-1, 0, 1), repeat=3))
EMPTY = (0, 0, 0, 0)


def distance(a, b):
    return sum((a[i] - b[i]) ** 2 for i in range(3))


def block(base):
    return [tuple(x + dx for x, dx in zip(base, corner)) for corner in CORNERS]


def select_seed(pos, mask):
    # Candidate B, MODE_INITIALIZE_JUMP_FLOOD_HALF. pos is half resolution.
    if not mask:
        return EMPTY
    x, y, z = pos
    parity = (x & 1) | ((y & 1) << 1) | ((z & 1) << 2)
    rank = parity % mask.bit_count()
    candidates = mask
    for _ in range(rank):
        candidates &= candidates - 1
    bit = (candidates & -candidates).bit_length() - 1  # GLSL findLSB
    offset = tuple((bit >> i) & 1 for i in range(3))
    return (*(2 * pos[i] + offset[i] for i in range(3)), mask)


def check_nth_bit():
    # R4 appends hits to a compact list, x fastest. Every possible rank
    # must occur at least once across eight parities, including rank 7.
    cases = ranks = 0
    for mask in range(256):
        hits = [i for i in range(8) if mask & (1 << i)]
        seen = set()
        for parity, corner in enumerate(CORNERS):
            pos = tuple(v + d for v, d in zip((14, 30, 62), corner))
            actual = select_seed(pos, mask)
            if hits:
                chosen = hits[parity % len(hits)]
                point = block(tuple(2 * v for v in pos))[chosen]
                expected = (*point, mask)
                seen.add(chosen)
            else:
                expected = EMPTY
            assert actual == expected, (mask, parity, actual, expected)
            cases += 1
        assert seen == set(hits)
        ranks += len(seen)
    assert (cases, ranks) == (2048, 1024)
    print(cases, "mask/parity combinations,", ranks, "distinct set-bit selections")


def initialize(base, colors):
    # Half-grid initialization chooses the same representative for both passes.
    mask = 0
    for bit, color in enumerate(colors):
        mask |= (color & 1) << bit
    return select_seed(tuple(n // 2 for n in base), mask)


def unpack_seed(seed, point, solid):
    # The direct solid test remains necessary even with a cached remote block.
    if solid:
        return (*point, 255)
    best = seed[:3]
    best_d2 = distance(point, best)
    for i, candidate in enumerate(block(tuple(x & ~1 for x in best))):
        if seed[3] & (1 << i):
            d2 = distance(point, candidate)
            if d2 < best_d2:
                best_d2 = d2
                best = candidate
    return (*best, 255) if seed[3] else EMPTY


def check_masks():
    queries = ties = 0
    # Cover all eight half-grid parities at both near and far grid edges.
    for base in product((0, GRID - 2), repeat=3):
        points = block(base)
        parity = (base[0] // 2 & 1) | (base[1] & 2) | ((base[2] & 2) << 1)
        for mask in range(256):
            # Include nonzero RGB values with a clear solid bit.
            colors = [((127 * (i + 1)) << 1) | ((mask >> i) & 1) for i in range(8)]
            solids = [p for p, color in zip(points, colors) if color & 1]
            seed = initialize(base, colors)
            chosen = solids[parity % len(solids)] if solids else None
            assert seed == ((*chosen, mask) if chosen else EMPTY)
            # Original shader checks the representative before scanning its
            # 2x2x2 block in x-fastest order. Equal distances keep the first.
            order = ([chosen] if chosen else []) + [s for s in solids if s != chosen]
            for p in points + [(64, 64, 64), (0, 0, 0), (127, 127, 127)]:
                if solids:
                    distances = [distance(p, candidate) for candidate in order]
                    nearest = min(distances)
                    expected = (*order[distances.index(nearest)], 255)
                    ties += distances.count(nearest) > 1
                else:
                    expected = EMPTY
                assert unpack_seed(seed, p, p in solids) == expected
                queries += 1
            assert unpack_seed(seed, (63, 64, 65), True) == (63, 64, 65, 255)
    assert ties > 0
    print("All 256 masks,", queries, "lookups,", ties, "nearest-distance ties")


def check_propagation():
    rng = Random(1809)
    # The regular half-resolution step favours its centre on a tie. The
    # optimized step ranks the 27 entries in x-major, z-fastest order.
    center = OFFSETS.index((0, 0, 0))
    regular_order = [center] + [i for i in range(27) if i != center]
    for trial in range(2048):
        point = tuple(2 * rng.randrange(GRID // 2) + .5 for _ in range(3))
        candidates = []
        for offset in OFFSETS:
            if trial == 0 or rng.randrange(5) == 0:
                candidates.append(EMPTY)
                continue
            base = tuple(2 * rng.randrange(GRID // 2) for _ in range(3))
            candidates.append(initialize(base, [rng.randrange(65536) for _ in range(8)]))
        if trial == 1:
            point = (1.5, .5, .5)
            candidates = [EMPTY] * 27
            candidates[center] = (2, 0, 0, 1)
            candidates[0] = (1, 0, 0, 2)
        for optimized, order in ((False, regular_order), (True, range(27))):
            valid = [candidates[i] for i in order if candidates[i][3]]
            expected = min(valid, key=lambda s: distance(point, s), default=EMPTY)
            if optimized:
                # Match the 10^3 shared tile used by an 8^3 workgroup.
                lane = tuple(rng.randrange(8) for _ in range(3))
                origin = lane[0] + lane[1] * 10 + lane[2] * 100
                tile = {}
                best = 8388608
                for i, (dx, dy, dz) in enumerate(OFFSETS):
                    seed = candidates[i]
                    if not seed[3]:
                        continue
                    tile[origin + dx + 1 + (dy + 1) * 10 + (dz + 1) * 100] = seed
                    score = 65536 + sum(v*v - 2*v*p for v, p in zip(seed[:3], point))
                    best = min(best, score * 32 + i)
                found = EMPTY
                if best < 8388608:
                    i = int(best) & 31
                    found = tile[origin + i // 9 + ((i // 3) % 3) * 10 + (i % 3) * 100]
            else:
                found = candidates[center]
                for seed in candidates:
                    if seed[3] and (not found[3] or distance(point, seed) < distance(point, found)):
                        found = seed
            assert found == expected
            if trial == 1:
                assert found[3] == (2 if optimized else 1)
    print("4096 half-grid winner checks including empty and tied neighbourhoods")


def check_probe_storage():
    # 17^3 probes flattened as (x+17*z,y), 6x6 octahedral texels per probe,
    # 16 spherical harmonic coefficients stored along the vertical axis.
    width, height = 17 * 17 * 6, 17 * 6
    lookups = loads = 0
    for gy in range(0, height, 8):
        for gx in range(0, width, 8):
            fx, fy = gx // 6, gy // 6
            shared = [None] * 64
            for lane in range(64):
                x = fx + ((lane >> 4) & 1)
                y = fy + (lane >> 5)
                if x < width // 6 and y < height // 6:
                    shared[lane] = (x, y * 16 + (lane & 15))
                    loads += 1
            # All lanes participate in the barrier before clipping output.
            for y in range(gy, min(gy + 8, height)):
                for x in range(gx, min(gx + 8, width)):
                    sx, sy = x // 6, y // 6
                    slot = (sx - fx + 2 * (sy - fy)) * 16
                    for i in range(16):
                        assert shared[slot + i] == (sx, sy * 16 + i)
                        lookups += 1
    assert (lookups, loads) == (2829888, 173200)
    # Lane/SH transposition gives a one-to-one mapping for all 48 scalars.
    assert {k * 64 + lane for lane in range(64) for k in range(48)} == set(range(3072))
    print(lookups, "probe reads matched to", loads, "staged loads including clipped edges")


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run without -O so assertions are active")
    check_nth_bit()
    check_masks()
    check_propagation()
    check_probe_storage()
