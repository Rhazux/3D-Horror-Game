"""Compare untouched 1920x1080 PNG pairs. Run with Python + Pillow + NumPy."""
import csv
import hashlib
from pathlib import Path
import numpy as np
from PIL import Image


def luma(x):
    return x[:, :, 0] * .299 + x[:, :, 1] * .587 + x[:, :, 2] * .114


def blocks(x):
    return x.reshape(135, 8, 240, 8).transpose(0, 2, 1, 3).reshape(-1, 64)


def similarity(a, b):
    x, y = blocks(luma(a)), blocks(luma(b))
    m, n = x.mean(axis=1), y.mean(axis=1)
    g, h = x - m[:, None], y - n[:, None]
    cov = (g * h).mean(axis=1)
    f = (2 * m * n + 6.5025) / (m*m + n*n + 6.5025)
    v = (2 * cov + 58.5225) / ((g*g + h*h).mean(axis=1) + 58.5225)
    return float((f*v).mean())


def compare(left, right, dest):
    def shots(p):
        return {s.split()[1]: s for s in (p / "run.log").read_text(encoding="utf-8").splitlines() if s.startswith("SHOT ")}
    before, after = shots(left), shots(right)
    assert len(before) == 24 and set(before) == set(after)
    with dest.open("w", newline="", encoding="utf-8") as file:
        writer = csv.writer(file)
        writer.writerow(["tick", "same_transform", "ssim_y_8x8", "mae_rgb", "luma_before", "luma_after", "sha256_before", "sha256_after"])
        for tick in sorted(before, key=int):
            pair = [p / ("T%04d.png" % int(tick)) for p in (left, right)]
            a, b = [np.asarray(Image.open(p).convert("RGB"), np.float32) for p in pair]
            assert a.shape == b.shape == (1080, 1920, 3)
            writer.writerow([tick, before[tick] == after[tick], "%.7f" % similarity(a, b),
                             "%.5f" % np.abs(a-b).mean(), "%.4f" % luma(a).mean(), "%.4f" % luma(b).mean(),
                             *(hashlib.sha256(p.read_bytes()).hexdigest() for p in pair)])


if __name__ == "__main__":
    import sys
    compare(*map(Path, sys.argv[1:]))
