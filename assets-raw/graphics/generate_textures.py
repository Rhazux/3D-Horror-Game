"""
Generátor textur pro Explore Abandoned Hospital.

Všechny textury jsou procedurální (vlastní tvorba, bez cizích zdrojů).
Výstup: src/assets/textures/*.png

Spuštění (z kořene repozitáře):
    python3 assets-raw/graphics/generate_textures.py

Textury jsou "tileable" – šum je generován ve frekvenční oblasti (FFT),
takže se na hranách přirozeně navazuje.
"""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "src", "assets", "textures")
FONTS = os.path.join(ROOT, "src", "assets", "fonts")
os.makedirs(OUT, exist_ok=True)
RNG = np.random.default_rng(1404)


# ---------------------------------------------------------------- helpers
def fnoise(size, beta=2.0, seed=None, aniso=(1.0, 1.0), lo_cut=0):
    """Periodický šum 1/f^beta, normalizovaný do 0..1."""
    rng = np.random.default_rng(seed) if seed is not None else RNG
    w = rng.standard_normal((size, size))
    F = np.fft.fft2(w)
    ky = np.fft.fftfreq(size)[:, None] * size * aniso[1]
    kx = np.fft.fftfreq(size)[None, :] * size * aniso[0]
    k = np.sqrt(kx * kx + ky * ky)
    k[0, 0] = 1.0
    filt = 1.0 / np.power(k, beta / 2.0 + 0.5)
    if lo_cut:
        filt[k < lo_cut] = 0
    filt[0, 0] = 0
    n = np.real(np.fft.ifft2(F * filt))
    n -= n.min()
    n /= max(n.max(), 1e-9)
    return n


def blur(a, r):
    """Periodické rozmazání (box blur x3 ~ gauss)."""
    out = a.copy()
    for _ in range(3):
        acc = np.zeros_like(out)
        for d in range(-r, r + 1):
            acc += np.roll(out, d, axis=0)
        out = acc / (2 * r + 1)
        acc = np.zeros_like(out)
        for d in range(-r, r + 1):
            acc += np.roll(out, d, axis=1)
        out = acc / (2 * r + 1)
    return out


def smooth(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0, 1)
    return t * t * (3 - 2 * t)


def normal_from_height(h, strength=4.0):
    dx = (np.roll(h, -1, axis=1) - np.roll(h, 1, axis=1)) * strength
    dy = (np.roll(h, -1, axis=0) - np.roll(h, 1, axis=0)) * strength
    n = np.dstack([-dx, dy, np.ones_like(h)])  # OpenGL (Godot) konvence
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    return (n * 0.5 + 0.5)


def save_rgb(name, arr):
    arr = np.clip(arr, 0, 1)
    Image.fromarray((arr * 255).astype(np.uint8), "RGB").save(os.path.join(OUT, name))


def save_rgba(name, arr):
    arr = np.clip(arr, 0, 1)
    Image.fromarray((arr * 255).astype(np.uint8), "RGBA").save(os.path.join(OUT, name))


def save_gray(name, arr):
    arr = np.clip(arr, 0, 1)
    Image.fromarray((arr * 255).astype(np.uint8), "L").save(os.path.join(OUT, name))


def col(c):
    return np.array(c, dtype=np.float64)[None, None, :]


def mix(a, b, t):
    t = np.asarray(t, dtype=np.float64)
    if t.ndim == 2:
        t = t[:, :, None]
    return a * (1 - t) + b * t


def save_set(name, albedo, height, rough, nstrength=4.0):
    save_rgb(f"{name}_albedo.png", albedo)
    save_rgb(f"{name}_normal.png", normal_from_height(height, nstrength))
    save_gray(f"{name}_rough.png", rough)
    print("  ", name)


# ---------------------------------------------------------------- walls
def wall_paint(name, paint, size=1024, peel_amount=0.74):
    stains = fnoise(size, 2.4)
    fine = fnoise(size, 1.2)
    streaks = fnoise(size, 2.0, aniso=(1.0, 9.0))
    peel_n = 0.7 * fnoise(size, 2.2) + 0.3 * fnoise(size, 1.4)
    peel = smooth(peel_amount, peel_amount + 0.015, peel_n)
    edge = np.clip(blur(peel, 2) * 2.2 - peel * 2.2, 0, 1)
    concrete = col((0.47, 0.46, 0.44)) * (0.75 + 0.4 * fine[:, :, None])
    base = col(paint) * (0.82 + 0.28 * stains[:, :, None])
    s = smooth(0.6, 0.9, streaks)
    base = mix(base, base * col((0.62, 0.58, 0.5)), s * 0.55)
    mold = smooth(0.80, 0.9, fnoise(size, 0.9)) * smooth(0.5, 0.8, stains)
    base = mix(base, col((0.16, 0.17, 0.13)), mold * 0.7)
    alb = mix(base, concrete, peel)
    alb = mix(alb, alb * 0.55, edge * 0.8)
    height = 1.0 - peel * 0.5 + fine * 0.06 + edge * 0.12
    rough = 0.62 + 0.15 * stains + peel * 0.3 + s * 0.08
    save_set(name, alb, height, rough, 3.0)


# ---------------------------------------------------------------- floor tiles
def floor_tiles(size=1024, tiles=4):
    rng = np.random.default_rng(7)
    t = size // tiles
    yy, xx = np.mgrid[0:size, 0:size]
    tx, ty = xx // t, yy // t
    lx, ly = xx % t, yy % t
    dist = np.minimum(np.minimum(lx, t - 1 - lx), np.minimum(ly, t - 1 - ly)).astype(np.float64)
    grout = (dist < 3).astype(np.float64)
    checker = ((tx + ty) % 2).astype(np.float64)
    c1 = col((0.66, 0.63, 0.55))
    c2 = col((0.36, 0.42, 0.39))
    alb = mix(c1, c2, checker)
    var = rng.uniform(0.86, 1.08, (tiles, tiles))[ty, tx]
    alb = alb * var[:, :, None]
    fine = fnoise(size, 1.0)
    alb *= (0.92 + 0.12 * fine[:, :, None])
    dirt = fnoise(size, 2.3)
    near = np.exp(-dist / 18.0)
    dirtiness = np.clip(near * 0.9 + smooth(0.55, 0.9, dirt) * 0.7, 0, 1)
    alb = mix(alb, col((0.20, 0.18, 0.14)), dirtiness * 0.55)
    # praskliny
    img = Image.new("L", (size, size), 0)
    d = ImageDraw.Draw(img)
    for _ in range(9):
        x, y = rng.uniform(0, size), rng.uniform(0, size)
        ang = rng.uniform(0, 6.28)
        pts = [(x, y)]
        for _ in range(rng.integers(6, 14)):
            ang += rng.normal(0, 0.5)
            x += np.cos(ang) * rng.uniform(8, 22)
            y += np.sin(ang) * rng.uniform(8, 22)
            pts.append((x % size, y % size) if False else (x, y))
        d.line(pts, fill=255, width=2)
    crack = np.asarray(img, dtype=np.float64) / 255.0
    alb = mix(alb, col((0.08, 0.07, 0.06)), crack * 0.85)
    # šmouhy od bot
    sc = smooth(0.7, 0.95, fnoise(size, 1.8, aniso=(3.0, 1.0)))
    alb = mix(alb, alb * 0.6, sc * 0.6)
    alb = mix(alb, col((0.12, 0.11, 0.1)), grout)
    height = 1.0 - grout * 0.6 - crack * 0.3 + fine * 0.03
    rough = 0.32 + dirtiness * 0.45 + grout * 0.4 + fine * 0.1
    save_set("floor_tiles", alb, height, rough, 5.0)


def linoleum(size=1024):
    rng = np.random.default_rng(11)
    m1 = fnoise(size, 1.6)
    m2 = fnoise(size, 0.6)
    base = mix(col((0.33, 0.39, 0.36)), col((0.46, 0.50, 0.45)), smooth(0.3, 0.7, m1))
    flecks = smooth(0.78, 0.82, m2)
    base = mix(base, col((0.62, 0.62, 0.55)), flecks * 0.5)
    stains = smooth(0.6, 0.9, fnoise(size, 2.4))
    base = mix(base, col((0.17, 0.15, 0.11)), stains * 0.55)
    scuff = smooth(0.72, 0.95, fnoise(size, 1.6, aniso=(1.0, 4.0)))
    base = mix(base, base * 0.55, scuff * 0.6)
    seam = np.zeros((size, size))
    seam[size // 2 - 1: size // 2 + 1, :] = 1
    base = mix(base, col((0.1, 0.1, 0.09)), seam)
    height = 1.0 - seam * 0.5 + m2 * 0.03
    rough = 0.42 + stains * 0.35 + scuff * 0.2 + m1 * 0.08
    save_set("floor_lino", base, height, rough, 3.0)


def ceiling(size=1024, tiles=2):
    rng = np.random.default_rng(3)
    t = size // tiles
    yy, xx = np.mgrid[0:size, 0:size]
    lx, ly = xx % t, yy % t
    tx, ty = xx // t, yy // t
    dist = np.minimum(np.minimum(lx, t - 1 - lx), np.minimum(ly, t - 1 - ly)).astype(np.float64)
    bar = (dist < 7).astype(np.float64)
    base = col((0.70, 0.69, 0.64)) * rng.uniform(0.85, 1.05, (tiles, tiles))[ty, tx][:, :, None]
    dots = smooth(0.80, 0.84, fnoise(size, 0.2))
    fiss = smooth(0.7, 0.8, fnoise(size, 0.9, aniso=(1.0, 2.5)))
    base = mix(base, base * 0.55, np.clip(dots + fiss * 0.5, 0, 1))
    stain_n = fnoise(size, 2.6)
    stain = smooth(0.76, 0.80, stain_n)
    ring = np.clip(smooth(0.74, 0.755, stain_n) - smooth(0.765, 0.79, stain_n), 0, 1)
    base = mix(base, col((0.52, 0.43, 0.30)), stain * 0.55)
    base = mix(base, col((0.32, 0.22, 0.12)), ring * 0.8)
    base = mix(base, col((0.55, 0.55, 0.53)), bar)
    height = 1.0 - (1 - bar) * 0.25 - dots * 0.15 - fiss * 0.05
    rough = 0.85 + 0.1 * stain - bar * 0.35
    save_set("ceiling", base, height, rough, 4.0)


def painted_metal(name, paint, size=512, chip=0.74):
    n = fnoise(size, 2.0)
    fine = fnoise(size, 0.8)
    chipn = 0.6 * fnoise(size, 1.6) + 0.4 * fine
    chips = smooth(chip, chip + 0.02, chipn)
    rustn = fnoise(size, 1.4)
    rust = mix(col((0.30, 0.17, 0.09)), col((0.50, 0.28, 0.12)), rustn)
    rust = mix(rust, col((0.22, 0.21, 0.2)), smooth(0.5, 0.8, fine) * 0.6)
    paint_c = col(paint) * (0.85 + 0.22 * n[:, :, None])
    grime = smooth(0.55, 0.9, fnoise(size, 2.4))
    paint_c = mix(paint_c, paint_c * 0.5, grime * 0.6)
    alb = mix(paint_c, rust, chips)
    halo = np.clip(blur(chips, 2) * 2 - chips * 2, 0, 1)
    alb = mix(alb, col((0.35, 0.22, 0.12)), halo * 0.5)
    height = 1 - chips * 0.4 + fine * 0.05
    rough = 0.42 + grime * 0.3 + chips * 0.45
    save_set(name, alb, height, rough, 3.0)


def wood(size=512):
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float64)
    warp = fnoise(size, 2.2, aniso=(1.0, 6.0))
    grain = np.sin((xx / size) * 2 * np.pi * 18 + warp * 14)
    g = (grain * 0.5 + 0.5) ** 3
    fine = fnoise(size, 0.7, aniso=(1.0, 10.0))
    alb = mix(col((0.42, 0.28, 0.16)), col((0.26, 0.16, 0.09)), g * 0.7 + fine[:, :] * 0.3)
    wear = smooth(0.6, 0.9, fnoise(size, 2.2))
    alb = mix(alb, col((0.55, 0.45, 0.33)), wear * 0.4)
    height = g * 0.2 + fine * 0.1
    rough = 0.5 + wear * 0.3 + g * 0.1
    save_set("wood", alb, height, rough, 2.0)


def fabric(name, base, size=512, stripes=False):
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float64)
    weave = (np.sin(xx * 1.6) * np.sin(yy * 1.6)) * 0.5 + 0.5
    n = fnoise(size, 2.0)
    alb = col(base) * (0.85 + 0.2 * n[:, :, None]) * (0.95 + 0.06 * weave[:, :, None])
    if stripes:
        s = (np.sin(xx / size * 2 * np.pi * 16) > 0.55).astype(np.float64)
        alb = mix(alb, col((0.30, 0.38, 0.46)), s * 0.8)
    st = fnoise(size, 2.6)
    stain = smooth(0.76, 0.80, st)
    ring = np.clip(smooth(0.74, 0.755, st) - smooth(0.765, 0.79, st), 0, 1)
    alb = mix(alb, col((0.55, 0.46, 0.28)), stain * 0.45)
    alb = mix(alb, col((0.38, 0.30, 0.18)), ring * 0.6)
    folds = fnoise(size, 2.8)
    alb *= (0.8 + 0.3 * folds[:, :, None])
    height = folds * 0.7 + weave * 0.05
    rough = 0.9 + 0.05 * n
    save_set(name, alb, height, rough, 6.0)


def concrete(size=512):
    n = fnoise(size, 2.0)
    f = fnoise(size, 0.6)
    alb = col((0.36, 0.36, 0.35)) * (0.7 + 0.5 * n[:, :, None]) * (0.9 + 0.15 * f[:, :, None])
    height = n * 0.3 + f * 0.2
    save_set("concrete", alb, height, 0.9 + 0.1 * f, 3.0)


# ---------------------------------------------------------------- decals
def radial(size):
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float64)
    c = (size - 1) / 2
    return np.sqrt((xx - c) ** 2 + (yy - c) ** 2) / c


def decal_grime(size=512):
    r = radial(size)
    n = fnoise(size, 1.8)
    a = np.clip((1 - r) * 1.6 - 0.25 + (n - 0.5) * 0.9, 0, 1) ** 1.3
    rgb = np.dstack([0.10 + 0.08 * n, 0.09 + 0.06 * n, 0.06 + 0.04 * n])
    save_rgba("decal_grime.png", np.dstack([rgb, a * 0.9]))


def decal_leak(size=512):
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float64)
    streaks = fnoise(size, 2.0, aniso=(1.0, 12.0))
    xr = np.abs(xx - size / 2) / (size / 2)
    vert = np.clip(1 - yy / size, 0, 1) ** 0.7
    a = np.clip((1 - xr * 1.3) * vert * 1.4 * (0.4 + streaks), 0, 1)
    top = np.exp(-yy / 40.0) * (1 - xr) * 0.6
    a = np.clip(a + top, 0, 1) * 0.85
    rgb = np.dstack([0.28 + 0 * a, 0.20 + 0 * a, 0.10 + 0 * a]) * (0.6 + 0.5 * streaks[:, :, None])
    save_rgba("decal_leak.png", np.dstack([rgb, a]))


def decal_puddle(size=512):
    r = radial(size)
    n = fnoise(size, 2.2)
    a = smooth(0.0, 0.08, (1 - r) - 0.35 + (n - 0.5) * 0.7)
    rgb = np.dstack([0.06 + 0 * a, 0.07 + 0 * a, 0.07 + 0 * a])
    save_rgba("decal_puddle.png", np.dstack([rgb, a * 0.8]))


def decal_footprints(size=512):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    y = size - 40
    side = 0
    while y > 30:
        x = size / 2 + (40 if side else -40)
        d.ellipse([x - 22, y - 50, x + 22, y + 10], fill=(30, 24, 18, 150))
        d.ellipse([x - 18, y + 18, x + 18, y + 45], fill=(30, 24, 18, 140))
        y -= 120
        side ^= 1
    img = img.filter(ImageFilter.GaussianBlur(3))
    img.save(os.path.join(OUT, "decal_footprints.png"))


def paper_sheet(name, seed, size=(256, 340)):
    rng = np.random.default_rng(seed)
    img = Image.new("RGBA", size, (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    w, h = size
    d.rectangle([6, 6, w - 6, h - 6], fill=(214, 208, 186, 255))
    for i in range(14):
        y = 30 + i * 20
        if y > h - 30:
            break
        x2 = rng.uniform(w * 0.4, w - 24)
        d.line([(22, y), (x2, y)], fill=(70, 70, 80, 200), width=3)
    arr = np.asarray(img).astype(np.float64) / 255
    n = fnoise(512, 2.0, seed=seed)[: size[1], : size[0]]
    arr[:, :, :3] *= (0.78 + 0.3 * n[:, :, None])
    save_rgba(name, arr)


def poster(name, title, lines, accent, seed):
    rng = np.random.default_rng(seed)
    W, H = 512, 724
    img = Image.new("RGB", (W, H), (222, 216, 196))
    d = ImageDraw.Draw(img)
    fb = ImageFont.truetype(os.path.join(FONTS, "LiberationSansNarrow-Bold.ttf"), 64)
    fr = ImageFont.truetype(os.path.join(FONTS, "LiberationSansNarrow-Bold.ttf"), 34)
    d.rectangle([0, 0, W, 150], fill=accent)
    tw = d.textlength(title, font=fb)
    d.text(((W - tw) / 2, 40), title, font=fb, fill=(240, 236, 224))
    # jednoduchý piktogram
    cx, cy = W / 2, 330
    d.ellipse([cx - 120, cy - 120, cx + 120, cy + 120], outline=accent, width=14)
    d.rounded_rectangle([cx - 55, cy - 70, cx + 55, cy + 80], radius=30, fill=accent)
    for i in range(4):
        d.rounded_rectangle([cx - 55 + i * 28, cy - 120, cx - 35 + i * 28, cy - 40], radius=10, fill=accent)
    y = 500
    for ln in lines:
        tw = d.textlength(ln, font=fr)
        d.text(((W - tw) / 2, y), ln, font=fr, fill=(50, 50, 50))
        y += 46
    arr = np.asarray(img).astype(np.float64) / 255
    n = fnoise(1024, 2.2, seed=seed)[:H, :W]
    yellow = col((0.95, 0.85, 0.62))
    arr = mix(arr, arr * yellow, 0.6)
    arr *= (0.72 + 0.35 * n[:, :, None])
    stain = smooth(0.7, 0.75, fnoise(1024, 2.6, seed=seed + 1)[:H, :W])
    arr = mix(arr, arr * col((0.6, 0.45, 0.25)), stain * 0.6)
    # roztržený roh
    a = np.ones((H, W))
    yy, xx = np.mgrid[0:H, 0:W]
    a[(xx + yy) < rng.uniform(60, 140)] = 0
    a[(W - xx + H - yy) < rng.uniform(40, 120)] = 0
    save_rgba(name, np.dstack([arr, a]))


def flash_cookie(size=256):
    r = radial(size)
    n = fnoise(size, 1.5, seed=99)
    core = np.exp(-(r / 0.35) ** 2)
    ring = np.exp(-((r - 0.62) / 0.08) ** 2) * 0.35
    outer = np.clip(1 - r, 0, 1) ** 0.9 * 0.55
    v = np.clip(core * 0.9 + ring * 0.6 + outer, 0, 1) * (0.9 + 0.15 * n)
    v *= np.clip((1.0 - r) / 0.25, 0, 1)
    save_gray("flashlight_cookie.png", v)


def glass_dirty(size=512):
    n = fnoise(size, 2.0)
    f = fnoise(size, 0.8)
    streak = fnoise(size, 2.0, aniso=(1.0, 8.0))
    a = 0.25 + 0.45 * smooth(0.4, 0.9, n) + 0.15 * smooth(0.6, 0.9, streak)
    rgb = np.dstack([0.42 + 0.1 * f, 0.47 + 0.1 * f, 0.47 + 0.1 * f])
    save_rgba("glass_dirty.png", np.dstack([rgb, np.clip(a, 0, 0.85)]))


def note_paper(W=640, H=820):
    n = fnoise(1024, 2.0, seed=5)[:H, :W]
    f = fnoise(1024, 0.6, seed=6)[:H, :W]
    base = col((0.86, 0.82, 0.70)) * (0.82 + 0.2 * n[:, :, None]) * (0.96 + 0.06 * f[:, :, None])
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float64)
    edge = np.minimum(np.minimum(xx, W - xx), np.minimum(yy, H - yy))
    base *= (0.75 + 0.25 * smooth(0, 60, edge))[:, :, None]
    fold = np.exp(-((yy - H * 0.48) / 3.0) ** 2) * 0.12
    base *= (1 - fold)[:, :, None]
    stain_n = fnoise(1024, 2.6, seed=8)[:H, :W]
    ring = np.clip(smooth(0.86, 0.865, stain_n) - smooth(0.87, 0.88, stain_n), 0, 1)
    base = mix(base, base * col((0.7, 0.55, 0.35)), ring * 0.5 + smooth(0.865, 0.88, stain_n) * 0.1)
    save_rgb("note_paper.png", base)


def icon_key(size=128):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    c = (210, 182, 98, 255)
    d.ellipse([10, 40, 58, 88], outline=c, width=10)
    d.rectangle([54, 59, 116, 69], fill=c)
    d.rectangle([92, 69, 100, 86], fill=c)
    d.rectangle([106, 69, 114, 80], fill=c)
    img.save(os.path.join(OUT, "icon_key.png"))


def icon_fuse(size=128):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([30, 44, 98, 84], radius=6, fill=(205, 200, 185, 255))
    d.rectangle([14, 52, 32, 76], fill=(170, 170, 175, 255))
    d.rectangle([96, 52, 114, 76], fill=(170, 170, 175, 255))
    d.rectangle([56, 44, 72, 84], fill=(190, 40, 40, 255))
    img.save(os.path.join(OUT, "icon_fuse.png"))


def icon_cutters(size=128):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    red = (175, 40, 35, 255)
    steel = (150, 150, 155, 255)
    d.line([(64, 52), (20, 118)], fill=red, width=9)
    d.line([(64, 52), (44, 122)], fill=red, width=9)
    d.polygon([(56, 10), (64, 52), (72, 10)], fill=steel)
    d.line([(60, 12), (64, 50)], fill=(60, 60, 60, 255), width=2)
    d.ellipse([57, 45, 71, 59], fill=(200, 200, 205, 255))
    img.save(os.path.join(OUT, "icon_cutters.png"))


def icon_tech_key(size=128):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    c = (180, 185, 190, 255)
    d.ellipse([10, 40, 58, 88], outline=c, width=10)
    d.rectangle([54, 59, 116, 69], fill=c)
    d.rectangle([92, 69, 100, 86], fill=c)
    d.rectangle([106, 69, 114, 80], fill=c)
    d.rectangle([4, 14, 40, 40], fill=(40, 80, 190, 255))
    img.save(os.path.join(OUT, "icon_tech_key.png"))


def label_plate(name, text, fg=(30, 30, 30), bg=(205, 205, 195), W=512, H=128):
    img = Image.new("RGB", (W, H), bg)
    d = ImageDraw.Draw(img)
    f = ImageFont.truetype(os.path.join(FONTS, "LiberationSansNarrow-Bold.ttf"), 78)
    tw = d.textlength(text, font=f)
    d.text(((W - tw) / 2, 18), text, font=f, fill=fg)
    arr = np.asarray(img).astype(np.float64) / 255
    n = fnoise(512, 2.0, seed=len(text))[:H, :W]
    arr *= (0.75 + 0.3 * n[:, :, None])
    save_rgb(name, arr)


def menu_background(W=1920, H=1080):
    """Jednoduché pozadí hlavního menu (jen pro případ, že 3D pozadí není k dispozici)."""
    n = fnoise(1024, 2.4, seed=42)
    n = np.asarray(Image.fromarray((n * 255).astype(np.uint8)).resize((W, H), Image.BICUBIC)) / 255.0
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float64)
    vig = 1 - np.clip(np.sqrt(((xx - W / 2) / W) ** 2 + ((yy - H / 2) / H) ** 2) * 1.6, 0, 1)
    v = (0.03 + 0.07 * n) * vig
    save_rgb("menu_bg.png", np.dstack([v * 0.8, v * 1.0, v * 0.95]))


if __name__ == "__main__":
    print("Generuji textury do", OUT)
    wall_paint("wall_green", (0.56, 0.63, 0.57))
    wall_paint("wall_cream", (0.70, 0.67, 0.58), peel_amount=0.77)
    floor_tiles()
    linoleum()
    ceiling()
    painted_metal("metal_cream", (0.76, 0.74, 0.66))
    painted_metal("metal_green", (0.36, 0.45, 0.41), chip=0.72)
    painted_metal("metal_white", (0.80, 0.80, 0.78), chip=0.8)
    wood()
    fabric("sheet", (0.70, 0.69, 0.64))
    fabric("mattress", (0.74, 0.74, 0.72), stripes=True)
    concrete()
    decal_grime()
    decal_leak()
    decal_puddle()
    decal_footprints()
    paper_sheet("paper_a.png", 1)
    paper_sheet("paper_b.png", 2)
    poster("poster_hands.png", "HYGIENA RUKOU", ["Myjte si ruce", "před každým kontaktem", "s pacientem."], (40, 90, 120), 21)
    poster("poster_quiet.png", "KLID NA POKOJÍCH", ["Prosíme o ticho", "od 21:00 do 6:00.", "Děkujeme."], (120, 50, 45), 22)
    flash_cookie()
    glass_dirty()
    note_paper()
    icon_key()
    icon_fuse()
    icon_cutters()
    icon_tech_key()
    menu_background()
    print("Hotovo.")
