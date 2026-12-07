"""Kresby původních herních dokumentů a čelního panelu (Pillow)."""
import math
import random
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[2] / "src" / "assets"
OUT = ROOT / "investigation"
OUT.mkdir(exist_ok=True)
rng = random.Random(317)


def font(size, mono=False, bold=False):
    face = "LiberationMono-Regular" if mono else ("LiberationSans-Bold" if bold else "LiberationSans-Regular")
    return ImageFont.truetype(str(ROOT / "fonts" / (face + ".ttf")), size)


def form(name, title, label, rows, stamp, tint):
    w, h = 448, 620
    image = Image.new("RGB", (w, h))
    pixels = image.load()
    for y in range(h):
        for x in range(w):
            wear = 7 * math.exp(-min(x, w-x, y, h-y) / 18)
            fold = 4 * math.exp(-abs(y - 327) / 3)
            grain = rng.gauss(0, 2.2) - wear - fold
            pixels[x, y] = tuple(int(max(0, min(255, c + grain))) for c in tint)
    d = ImageDraw.Draw(image)
    ink, fine = (42, 58, 54), (112, 116, 102)
    d.rectangle((24, 29, 41, 46), fill=ink)
    d.rectangle((30, 32, 34, 43), fill=tint)
    d.rectangle((26, 36, 38, 39), fill=tint)
    d.text((53, 26), "ST. ANNE’S HOSPITAL", font=font(18, bold=True), fill=ink)
    d.text((25, 62), label, font=font(14, mono=True), fill=fine)
    d.line((24, 89, 424, 89), fill=ink, width=3)
    d.text((24, 106), title, font=font(33, bold=True), fill=ink)
    for i, (key, value) in enumerate(rows):
        y = 189 + i * 69
        d.text((26, y), key.upper(), font=font(12, mono=True), fill=fine)
        d.text((26, y + 15), value, font=font(22, mono=True), fill=ink)
        d.line((24, y + 44, 423, y + 44), fill=fine)
    seal = Image.new("RGBA", (212, 56))
    s = ImageDraw.Draw(seal)
    s.rectangle((2, 2, 209, 53), outline=(124, 53, 43, 190), width=3)
    s.text((106, 28), stamp, font=font(21, bold=True), anchor="mm", fill=(124, 53, 43, 205))
    seal = seal.rotate(8, resample=Image.Resampling.BICUBIC, expand=True)
    image.paste(seal, (196, 476), seal)
    d.text((24, 579), "13 / XI      WARDS A – B", font=font(14, mono=True), fill=fine)
    image.save(OUT / (name + ".png"), optimize=True)


form("transfer", "Patient transfer slip", "TRANSPORT SERVICE   /   061", [
    ("Patient", "Josef Novák"), ("From ward", "Internal medicine / bed 104"),
    ("Time of transfer", "03:10"), ("Confirmed by", "E. M.")], "RECEIVED", (221, 217, 192))
form("carbon", "Carbon copy", "HEAD OF DEPARTMENT   /   061", [
    ("Subject", "Patient transfer slip"), ("Bed", "104"), ("Time", "03:10"),
    ("Note on reverse", "deliver to reception")], "COPY", (191, 204, 194))
form("statement", "Witness statement", "RECORDS OFFICE   /   B 17", [
    ("Witness", "Josef Novák"), ("Occupation", "retired porter"),
    ("Attachment", "original duty rota"), ("Recipient", "investigation panel")], "B / 17", (221, 209, 178))
form("ledger", "Operations log", "SWITCHBOARD   /   AUTOMATIC LOG", [
    ("Period", "night shift, 12–13 Nov"), ("Source", "local switchboard"),
    ("Channels", "theatre / plant room"), ("Time logged", "03:17")], "ARCHIVE", (209, 219, 203))

screen = Image.new("RGB", (384, 232), (17, 38, 34))
d = ImageDraw.Draw(screen)
for y in range(0, 232, 4):
    d.line((0, y, 384, y), fill=(19, 46, 39))
mint = (159, 218, 174)
d.text((14, 12), "ST. ANNE’S   /   LAB", fill=mint, font=font(21, mono=True))
d.line((14, 47, 370, 47), fill=(72, 129, 101))
d.text((14, 61), "ARCHIVE", fill=mint, font=font(51, bold=True))
d.text((16, 127), "STAFF PROFILES", fill=mint, font=font(19, mono=True))
for i in range(44):
    x = 15 + i * 8
    d.line((x, 185, x, 185 - int(7 + 23 * abs(math.sin(i * .64) * math.cos(i * .33)))) , fill=(100, 173, 132), width=3)
d.text((15, 201), "REGISTER  /  STATION A-04", fill=mint, font=font(13, mono=True))
screen.save(OUT / "terminal.png", optimize=True)

# Otisk na laku. Nepravidelný okraj zůstává čitelný i bez systému Decal.
stain = Image.new("RGBA", (192, 112))
d = ImageDraw.Draw(stain)
for i in range(270):
    x, y = rng.gauss(90, 23), rng.gauss(50, 8)
    r = rng.uniform(0.7, 9)
    d.ellipse((x-r*1.85, y-r*.63, x+r*1.85, y+r*.63), fill=(85+rng.randrange(22), 39, 29, rng.randrange(150, 246)))
for i in range(9):
    x, y = rng.randrange(47, 132), rng.randrange(53, 65)
    d.line((x, y, x-2, y+rng.randrange(4, 20)), fill=(92, 43, 32, 198), width=2)
stain.filter(ImageFilter.GaussianBlur(.35)).save(OUT / "trace.png")
