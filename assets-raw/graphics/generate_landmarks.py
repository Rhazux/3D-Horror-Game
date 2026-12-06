"""Dobové fotografie pro výstavu v Příjmovém pavilonu (sépiové, procedurální, bez cizích předloh).
python assets-raw/graphics/generate_landmarks.py -> src/assets/ui/vystava_*.png"""
import os, random
from PIL import Image, ImageDraw, ImageFilter
OUT = os.path.join(os.path.dirname(__file__), "..", "..", "src", "assets", "ui")
W, H = 512, 384

def sepia(im):
    g = im.convert("L")
    return Image.merge("RGB", [g.point(lambda v: min(255, int(v * 1.07 + 18))), g.point(lambda v: int(v * 0.93 + 10)), g.point(lambda v: int(v * 0.72))])

def finish(im, rnd):
    im = im.filter(ImageFilter.GaussianBlur(1.1))
    px = im.load()
    for _ in range(9000):
        x, y = rnd.randrange(W), rnd.randrange(H)
        v = rnd.randint(-30, 30)
        r, g, b = px[x, y]
        px[x, y] = (max(0, min(255, r + v)),) * 3
    im = sepia(im)
    d = ImageDraw.Draw(im)
    for i in range(14):  # vinětace
        d.rectangle([i, i, W - 1 - i, H - 1 - i], outline=(30 + i * 6, 22 + i * 5, 14 + i * 4))
    return im

def building(rnd):
    im = Image.new("RGB", (W, H), (190, 190, 190)); d = ImageDraw.Draw(im)
    d.rectangle([0, 250, W, H], fill=(120, 120, 120))
    d.rectangle([60, 90, 452, 270], fill=(150, 150, 150))
    d.polygon([(40, 95), (256, 30), (472, 95)], fill=(95, 95, 95))
    for row in range(3):
        for col in range(8):
            d.rectangle([80 + col * 46, 110 + row * 52, 104 + col * 46, 145 + row * 52], fill=(55, 55, 55))
    d.rectangle([232, 200, 280, 270], fill=(40, 40, 40))
    return im

def group(rnd):
    im = Image.new("RGB", (W, H), (170, 170, 170)); d = ImageDraw.Draw(im)
    d.rectangle([0, 270, W, H], fill=(110, 110, 110))
    for i in range(7):
        x = 50 + i * 62; hgt = rnd.randint(150, 175)
        d.ellipse([x + 10, 270 - hgt - 30, x + 40, 270 - hgt], fill=(60, 60, 60))
        d.rectangle([x, 270 - hgt, x + 50, 300], fill=(225, 225, 225) if i % 2 else (80, 80, 80))
    return im

def ward(rnd):
    im = Image.new("RGB", (W, H), (180, 180, 180)); d = ImageDraw.Draw(im)
    d.polygon([(0, H), (W, H), (380, 230), (130, 230)], fill=(130, 130, 130))
    for i in range(4):
        y = 240 + i * 34; w = 60 + i * 30
        d.rectangle([120 - i * 30, y, 120 - i * 30 + w, y + 22], fill=(235, 235, 235))
        d.rectangle([392 + i * 30 - w, y, 392 + i * 30, y + 22], fill=(235, 235, 235))
    d.rectangle([200, 60, 312, 200], fill=(240, 240, 240))
    return im

def portrait(rnd):
    im = Image.new("RGB", (W, H), (150, 150, 150)); d = ImageDraw.Draw(im)
    d.ellipse([206, 70, 306, 190], fill=(70, 70, 70))
    d.rectangle([160, 180, 352, H], fill=(60, 60, 60))
    d.rectangle([230, 190, 282, 260], fill=(230, 230, 230))
    return im

def camera(rnd):
    im = Image.new("RGB", (W, H), (175, 175, 175)); d = ImageDraw.Draw(im)
    d.line([(256, 150), (180, 370)], fill=(50, 50, 50), width=7)
    d.line([(256, 150), (332, 370)], fill=(50, 50, 50), width=7)
    d.line([(256, 150), (256, 370)], fill=(50, 50, 50), width=7)
    d.rectangle([200, 90, 312, 160], fill=(35, 35, 35))
    d.rectangle([150, 100, 205, 150], fill=(60, 60, 60))
    return im

for i, f in enumerate([building, group, ward, portrait, camera, group]):
    rnd = random.Random(100 + i)
    finish(f(rnd), rnd).save(os.path.join(OUT, "vystava_%d.png" % (i + 1)))
print("ok")
