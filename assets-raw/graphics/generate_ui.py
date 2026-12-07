"""Grafika rozhraní (zápisník, složka spisu, polaroidy, razítka, ikony důkazů).

Spuštění: python assets-raw/graphics/generate_ui.py   (Pillow, numpy)
Výstup:   src/assets/ui/
Vše je procedurální – žádné cizí obrázky.
"""
import math
import os
import random

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.normpath(os.path.join(ROOT, "..", "..", "src", "assets", "ui"))
FONTS = os.path.normpath(os.path.join(ROOT, "..", "..", "src", "assets", "fonts"))
os.makedirs(OUT, exist_ok=True)
os.makedirs(os.path.join(OUT, "portraits"), exist_ok=True)
rng = np.random.default_rng(2026)
random.seed(2026)


def noise(w, h, scale, octaves=4):
    acc = np.zeros((h, w))
    amp = 1.0
    for o in range(octaves):
        s = max(1, int(scale / (2 ** o)))
        small = rng.random((h // s + 2, w // s + 2))
        img = Image.fromarray((small * 255).astype(np.uint8)).resize((w + 2 * s, h + 2 * s), Image.BICUBIC)
        acc += np.asarray(img, dtype=float)[s:s + h, s:s + w] / 255.0 * amp
        amp *= 0.5
    acc -= acc.min()
    return acc / acc.max()


def save(img, name):
    img.save(os.path.join(OUT, name))
    print("  ", name)


def paper(w, h, base=(232, 223, 200), ruled=False, margin=False, stains=2, edge=0.35):
    n = noise(w, h, 180)
    fib = noise(w, h, 6, 2)
    arr = np.zeros((h, w, 3))
    for i in range(3):
        arr[..., i] = base[i] * (0.9 + 0.1 * n) - 10 * (fib - 0.5)
    # ztmavlé okraje
    yy, xx = np.mgrid[0:h, 0:w]
    d = np.minimum(np.minimum(xx, w - 1 - xx), np.minimum(yy, h - 1 - yy)).astype(float)
    dark = np.clip(1.0 - d / (min(w, h) * 0.12), 0, 1) ** 2 * edge
    arr *= (1 - dark)[..., None]
    arr[..., 2] *= (1 - dark * 0.25)
    img = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8))
    dr = ImageDraw.Draw(img, "RGBA")
    if ruled:
        for y in range(int(h * 0.11), h - 40, 44):
            dr.line([(24, y), (w - 24, y)], fill=(90, 120, 150, 55), width=2)
    if margin:
        dr.line([(int(w * 0.13), 0), (int(w * 0.13), h)], fill=(170, 60, 50, 70), width=2)
    for s in range(stains):
        cx, cy, r = random.randint(60, w - 60), random.randint(60, h - 60), random.randint(50, 120)
        for k in range(10):
            a = random.uniform(0, 6.28)
            rr = r * random.uniform(0.92, 1.05)
            dr.ellipse([cx - rr, cy - rr * 0.95, cx + rr, cy + rr * 0.95], outline=(120, 85, 45, 5), width=2)
        dr.ellipse([cx - r * 0.9, cy - r * 0.85, cx + r * 0.9, cy + r * 0.85], fill=(140, 100, 50, 6))
    return img


def leather(w, h):
    n = noise(w, h, 40, 5)
    g = noise(w, h, 3, 2)
    arr = np.zeros((h, w, 3))
    base = np.array([38, 30, 24])
    for i in range(3):
        arr[..., i] = base[i] * (0.75 + 0.5 * n) + 14 * (g - 0.5)
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8))


def manila(w, h):
    img = paper(w, h, base=(206, 176, 120), stains=3, edge=0.45)
    return img


def portrait(i, female):
    """Polaroid podezřelého: dobová černobílá fotografie s měkkým světlem (bez čitelné tváře)."""
    S = 3
    w, h = 300 * S, 340 * S
    r = random.Random(i * 7 + (100 if female else 0))
    yy, xx = np.mgrid[0:h, 0:w]
    side = r.choice([-1, 1])
    wall = 120 + 55 * (0.5 + 0.5 * side * (xx - w / 2) / w) + 20 * noise(w // S, h // S, 60).repeat(S, 0).repeat(S, 1)[:h, :w]
    img = Image.fromarray(np.clip(wall, 0, 255).astype(np.uint8)).convert("RGB")
    mask_body = Image.new("L", (w, h), 0)
    mb = ImageDraw.Draw(mask_body)
    cx = w // 2 + r.randint(-10, 10) * S
    sw = (r.randint(118, 138) if not female else r.randint(100, 120)) * S
    mb.ellipse([cx - sw, 226 * S, cx + sw, 470 * S], fill=255)
    mb.rounded_rectangle([cx - 30 * S, 180 * S, cx + 30 * S, 240 * S], radius=12 * S, fill=255)
    hw, hh = r.randint(52, 60) * S, r.randint(66, 74) * S
    hy = r.randint(128, 140) * S
    mb.ellipse([cx - hw, hy - hh, cx + hw, hy + hh], fill=255)
    # tělo – sako s výstřihem košile
    body = np.full((h, w), 34.0)
    face_light = np.clip(0.55 + 0.45 * side * (xx - cx) / hw, 0.25, 1.0)
    head = ((xx - cx) / hw) ** 2 + ((yy - hy) / hh) ** 2 < 1
    body = np.where(head, 60 + 70 * face_light, body)
    neck = (np.abs(xx - cx) < 24 * S) & (yy > 200 * S) & (yy < 270 * S)
    body = np.where(neck, 48 + 40 * face_light, body)
    shirt = (yy > 262 * S) & (np.abs(xx - cx) < (yy - 262 * S) * 0.42) & (yy < 360 * S)
    body = np.where(shirt, 150 if not female else 120, body)
    if not female and r.random() < 0.6:
        tie = (yy > 268 * S) & (np.abs(xx - cx) < 9 * S + (yy - 268 * S) * 0.05) & (yy < 360 * S)
        body = np.where(tie, 30, body)
    # vlasy
    hair = Image.new("L", (w, h), 0)
    hd = ImageDraw.Draw(hair)
    style = r.randint(0, 3)
    if female:
        if style <= 1:
            hd.ellipse([cx - hw - 16 * S, hy - hh - 10 * S, cx + hw + 16 * S, hy + hh + 50 * S], fill=255)
            hd.ellipse([cx - hw + 10 * S, hy - hh + 34 * S, cx + hw - 10 * S, hy + hh - 4 * S], fill=0)
        elif style == 2:
            hd.ellipse([cx - hw - 4 * S, hy - hh - 6 * S, cx + hw + 4 * S, hy - 8 * S], fill=255)
            hd.ellipse([cx - 28 * S, hy - hh - 44 * S, cx + 28 * S, hy - hh + 10 * S], fill=255)
        else:
            hd.ellipse([cx - hw - 10 * S, hy - hh - 8 * S, cx + hw + 10 * S, hy + 10 * S], fill=255)
            hd.rectangle([cx - hw - 10 * S, hy - 10 * S, cx + hw + 10 * S, hy + 60 * S], fill=255)
            hd.ellipse([cx - hw + 8 * S, hy - hh + 34 * S, cx + hw - 8 * S, hy + hh - 4 * S], fill=0)
    else:
        if style == 3:
            hd.rectangle([cx - hw - 28 * S, hy - hh + 12 * S, cx + hw + 28 * S, hy - hh + 24 * S], fill=255)
            hd.rectangle([cx - hw + 4 * S, hy - hh - 30 * S, cx + hw - 4 * S, hy - hh + 14 * S], fill=255)
        else:
            hd.ellipse([cx - hw - 4 * S, hy - hh - 8 * S, cx + hw + 4 * S, hy - 14 * S + style * 8 * S], fill=255)
    hair_a = np.asarray(hair) > 0
    m = np.maximum(np.asarray(mask_body) > 0, hair_a)
    # tmavá silueta s jemným protisvětlem na hraně (klasická „neznámá osoba“)
    mimg = Image.fromarray((m * 255).astype(np.uint8))
    inner = np.asarray(mimg.filter(ImageFilter.GaussianBlur(7 * S)), dtype=float) / 255.0
    rim = np.clip((1.0 - inner) * 2.2, 0, 1) * m
    shift = np.roll(rim, side * 6 * S, axis=1)
    rim = np.clip(rim - shift * 0.8, 0, 1)
    body = 26 + 95 * rim
    base = np.asarray(img, dtype=float)[..., 0]
    out = np.where(m, body, base)
    im = Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(2.6 * S))
    im = im.resize((300, 340), Image.LANCZOS)
    arr = np.asarray(im, dtype=float) + rng.normal(0, 9, (340, 300))
    yy2, xx2 = np.mgrid[0:340, 0:300]
    v = ((xx2 - 150) / 220.0) ** 2 + ((yy2 - 170) / 240.0) ** 2
    arr *= np.clip(1.12 - v, 0.4, 1)
    sep = np.stack([arr * 1.06, arr * 1.0, arr * 0.86], axis=2)
    return Image.fromarray(np.clip(sep, 0, 255).astype(np.uint8))


def stamp(text, color, w=520, h=170, angle=-8):
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    dr = ImageDraw.Draw(img)
    f = ImageFont.truetype(os.path.join(FONTS, "Anton-Regular.ttf"), int(h * 0.55))
    dr.rounded_rectangle([8, 8, w - 8, h - 8], radius=14, outline=color + (255,), width=9)
    tw = dr.textlength(text, font=f)
    if tw > w - 42:
        f = f.font_variant(size=int(f.size * (w - 42) / tw))
    dr.text((w / 2, h / 2), text, font=f, anchor="mm", fill=color + (255,))
    # nedotisk: děravá barva
    a = np.asarray(img).copy()
    holes = noise(w, h, 10, 3) > 0.62
    a[..., 3] = np.where(holes, (a[..., 3] * 0.25).astype(np.uint8), a[..., 3])
    img = Image.fromarray(a).rotate(angle, expand=True, resample=Image.BICUBIC)
    return img


def tape(w=220, h=64):
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    a = np.zeros((h, w, 4), dtype=np.uint8)
    n = noise(w, h, 20)
    a[..., 0] = 226
    a[..., 1] = 214
    a[..., 2] = 170
    a[..., 3] = (150 + 50 * n).astype(np.uint8)
    # zubaté konce
    for y in range(h):
        cut = random.randint(0, 8)
        a[y, :cut, 3] = 0
        a[y, w - random.randint(0, 8):, 3] = 0
    return Image.fromarray(a)


def icon(kind, size=160):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    dr = ImageDraw.Draw(img)
    ink = (40, 34, 28, 255)
    s = size
    lw = max(4, s // 26)
    if kind == "doc":
        dr.polygon([(s*.25, s*.12), (s*.62, s*.12), (s*.78, s*.28), (s*.78, s*.88), (s*.25, s*.88)], outline=ink, width=lw)
        dr.line([(s*.62, s*.12), (s*.62, s*.28), (s*.78, s*.28)], fill=ink, width=lw)
        for y in (0.42, 0.54, 0.66, 0.76):
            dr.line([(s*.33, s*y), (s*.7, s*y)], fill=ink, width=lw // 2 + 1)
    elif kind == "photo":
        dr.rectangle([s*.14, s*.2, s*.86, s*.82], outline=ink, width=lw)
        dr.rectangle([s*.22, s*.28, s*.78, s*.64], outline=ink, width=lw // 2 + 1)
        dr.ellipse([s*.42, s*.34, s*.58, s*.5], fill=ink)
        dr.pieslice([s*.33, s*.48, s*.67, s*.8], 180, 360, fill=ink)
    elif kind == "tape":
        dr.rounded_rectangle([s*.1, s*.25, s*.9, s*.75], radius=s*.06, outline=ink, width=lw)
        for cx in (0.33, 0.67):
            dr.ellipse([s*(cx-.11), s*.39, s*(cx+.11), s*.61], outline=ink, width=lw)
        dr.line([(s*.3, s*.68), (s*.7, s*.68)], fill=ink, width=lw)
    elif kind == "sample":
        dr.rounded_rectangle([s*.4, s*.1, s*.6, s*.82], radius=s*.1, outline=ink, width=lw)
        dr.rectangle([s*.37, s*.08, s*.63, s*.2], fill=ink)
        dr.rounded_rectangle([s*.43, s*.5, s*.57, s*.79], radius=s*.06, fill=(140, 30, 25, 255))
    elif kind == "seat":
        dr.ellipse([s*.15, s*.3, s*.85, s*.7], outline=ink, width=lw)
        dr.ellipse([s*.38, s*.38, s*.62, s*.62], fill=ink)
        dr.line([(s*.1, s*.5), (s*.15, s*.5)], fill=ink, width=lw)
    elif kind == "overlay":
        dr.rectangle([s*.18, s*.14, s*.68, s*.74], outline=ink, width=lw)
        dr.rectangle([s*.32, s*.28, s*.82, s*.88], outline=ink, width=lw)
        dr.line([(s*.4, s*.5), (s*.74, s*.5)], fill=ink, width=lw // 2 + 1)
        dr.line([(s*.4, s*.62), (s*.74, s*.62)], fill=ink, width=lw // 2 + 1)
    elif kind == "person":
        dr.ellipse([s*.36, s*.14, s*.64, s*.44], outline=ink, width=lw)
        dr.arc([s*.18, s*.48, s*.82, s*1.1], 180, 360, fill=ink, width=lw)
    elif kind == "clock":
        dr.ellipse([s*.14, s*.14, s*.86, s*.86], outline=ink, width=lw)
        dr.line([(s*.5, s*.5), (s*.5, s*.26)], fill=ink, width=lw)
        dr.line([(s*.5, s*.5), (s*.68, s*.58)], fill=ink, width=lw)
    elif kind == "link":
        for cx in (0.38, 0.62):
            dr.rounded_rectangle([s*(cx-.2), s*.36, s*(cx+.2), s*.64], radius=s*.14, outline=ink, width=lw)
    elif kind == "case":
        dr.polygon([(s*.12, s*.25), (s*.4, s*.25), (s*.46, s*.33), (s*.88, s*.33), (s*.88, s*.82), (s*.12, s*.82)], outline=ink, width=lw)
    elif kind == "lab":
        dr.polygon([(s*.4, s*.12), (s*.6, s*.12), (s*.6, s*.42), (s*.82, s*.84), (s*.18, s*.84), (s*.4, s*.42)], outline=ink, width=lw)
        dr.line([(s*.28, s*.66), (s*.72, s*.66)], fill=ink, width=lw)
    elif kind == "phone":
        dr.rounded_rectangle([s*.22, s*.1, s*.78, s*.9], radius=s*.08, outline=ink, width=lw)
        dr.ellipse([s*.4, s*.6, s*.6, s*.8], outline=ink, width=lw)
        dr.rectangle([s*.32, s*.2, s*.68, s*.46], outline=ink, width=lw // 2 + 1)
    elif kind == "verdict":
        dr.line([(s*.2, s*.85), (s*.8, s*.85)], fill=ink, width=lw)
        dr.polygon([(s*.3, s*.28), (s*.55, s*.12), (s*.7, s*.35), (s*.45, s*.5)], outline=ink, width=lw)
        dr.line([(s*.5, s*.42), (s*.22, s*.78)], fill=ink, width=lw)
    return img


def main():
    print("Generuji grafiku rozhraní do", OUT)
    save(paper(1000, 1400, ruled=True, margin=True), "page_ruled.png")
    save(paper(1000, 1400, stains=1), "page_plain.png")
    save(paper(900, 1200, base=(240, 236, 224), stains=0, edge=0.15), "sheet_typed.png")
    save(paper(900, 1200, base=(214, 205, 182), stains=1, edge=0.25), "sheet_back.png")
    save(leather(1600, 1000), "leather.png")
    save(manila(1400, 1000), "folder_manila.png")
    save(paper(320, 380, base=(240, 236, 226), stains=0, edge=0.1), "polaroid.png")
    for i in range(8):
        save(portrait(i, False), "portraits/m_%d.png" % i)
        save(portrait(i, True), "portraits/f_%d.png" % i)
    save(stamp("RULED OUT", (170, 28, 24)), "stamp_vyloucen.png")
    save(stamp("CLOSED", (30, 90, 60)), "stamp_uzavreno.png")
    save(stamp("SUSPECT", (190, 110, 20), angle=6), "stamp_podezrely.png")
    save(stamp("NEW", (170, 28, 24), w=260, h=110, angle=-12), "stamp_nove.png")
    save(stamp("CONFIDENTIAL", (170, 28, 24), w=460, h=150, angle=-6), "stamp_duverne.png")
    save(tape(), "tape.png")
    for k in ["doc", "photo", "tape", "sample", "seat", "overlay", "person", "clock", "link", "case", "lab", "phone", "verdict"]:
        save(icon(k), "icon_%s.png" % k)


if __name__ == "__main__":
    main()
