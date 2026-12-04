"""Vykreslí půdorys mapy do docs/images/mapa.png (podle rozměrů z hospital_level.gd)."""
import os
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
F = os.path.join(ROOT, "src", "assets", "fonts")
S = 26
X0, Z0, X1, Z1 = -4.0, -28.0, 35.0, 20.0
ROOMS = [
    ("RECEPCE + ČEKÁRNA", -3, 4, 14, 14), ("CHODBA A", 4.5, -26, 7.5, 4), ("POKOJ 104", -3, -7, 4.5, 4),
    ("POKOJ 103", -3, -17, 4.5, -7), ("DENNÍ MÍSTNOST", -3, -26, 4.5, -17), ("SESTERNA", 7.5, -5, 14, 4),
    ("VYŠETŘOVNA", 7.5, -12, 14, -5), ("ÚDRŽBA", 7.5, -17, 10.5, -12), ("KANCELÁŘ", 7.5, -26, 14, -17),
    ("CHODBA B", 14, 8.5, 34, 11.5), ("KARTOTÉKA", 14, 1.5, 20, 8.5), ("OPERAČNÍ SÁL", 20, -1, 28, 8.5),
    ("TECHNICKÁ", 28, 2, 34, 8.5), ("SKLAD", 14, 11.5, 21, 18), ("MÁRNICE", 21, 11.5, 34, 18),
]
ITEMS = [
    ("start", 6, 12.4, (120, 240, 140)), ("VÝCHOD", 6, 14, (90, 220, 120)), ("1 klíč", -2.6, -6.1, (240, 210, 90)),
    ("zvonek", -2.9, -4.85, (240, 80, 70)), ("2 rozvaděč", 13.9, -2.4, (120, 200, 240)), ("vzkaz", 10.75, 3.3, (220, 220, 220)),
    ("3 kód 0317", 11.9, -4.9, (240, 160, 80)), ("4 pojistka", 7.95, -8.05, (240, 210, 90)), ("5 kleště", 10.1, -15.4, (240, 210, 90)),
    ("6 řetěz", 14, 10, (230, 110, 90)), ("7 klíč (tech.)", 25.4, 13.2, (240, 210, 90)), ("8 generátor", 31, 4.4, (120, 200, 240)),
    ("telefon", 12, -25.4, (200, 140, 240)), ("deník", 0.7, -23.2, (220, 220, 220)), ("spis", 18.6, 7.7, (220, 220, 220)),
    ("suť", 33, 10, (150, 150, 150)), ("schodiště", 6, -26, (150, 150, 150)),
]


def P(x, z):
    return ((x - X0) * S, (z - Z0) * S + 40)


def main():
    W, H = int((X1 - X0) * S), int((Z1 - Z0) * S) + 40
    img = Image.new("RGB", (W, H), (18, 20, 20))
    d = ImageDraw.Draw(img)
    fb = ImageFont.truetype(os.path.join(F, "LiberationSansNarrow-Bold.ttf"), 17)
    fs = ImageFont.truetype(os.path.join(F, "LiberationSans-Regular.ttf"), 13)
    ft = ImageFont.truetype(os.path.join(F, "LiberationSansNarrow-Bold.ttf"), 22)
    for name, x0, z0, x1, z1 in ROOMS:
        c = (52, 60, 58) if name.startswith("CHODBA") else (62, 72, 68)
        d.rectangle([P(x0, z0), P(x1, z1)], fill=c, outline=(205, 205, 195), width=3)
        cx, cz = P((x0 + x1) / 2, (z0 + z1) / 2)
        lines = name.split(" ") if x1 - x0 < 4 else [name]
        for i, ln in enumerate(lines):
            tw = d.textlength(ln, font=fb)
            d.text((cx - tw / 2, cz - 10 + i * 18 - (len(lines) - 1) * 9), ln, font=fb, fill=(225, 225, 215))
    for label, x, z, c in ITEMS:
        px, pz = P(x, z)
        d.ellipse([px - 6, pz - 6, px + 6, pz + 6], fill=c)
        d.text((px + 9, pz - 7), label, font=fs, fill=c)
    d.text((14, 8), "Explore Abandoned Hospital – půdorys (1 dílek = 1 m, čísla = pořadí cílů)", font=ft, fill=(230, 230, 220))
    img.save(os.path.join(ROOT, "docs", "images", "mapa.png"))
    print("mapa.png", img.size)


if __name__ == "__main__":
    main()
