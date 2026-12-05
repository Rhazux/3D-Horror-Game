"""Blender – rekvizity vyšetřovací linky. Spuštění: blender -b -P tento_soubor."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from hospital_props import Prop, caster


def terminal():
    p = Prop("case_terminal")
    # Mobilní laboratorní stanice. Klávesy jsou ve třech souvislých blocích.
    for x in (-0.295, 0.295):
        for z in (-0.20, 0.20):
            caster(p, x, z, 0, 0.044)
            p.cyl(0.015, 0.80, (x, 0.46, z), "chrome", seg=10)
    p.box((0.69, 0.028, 0.49), (0, 0.86, 0), "metal_cream")
    p.box((0.65, 0.025, 0.44), (0, 0.24, 0), "metal_green")
    p.box((0.62, 0.12, 0.42), (0, 0.776, 0), "metal_green")
    p.box((0.15, 0.016, 0.027), (0, 0.785, 0.222), "chrome")
    # Dvojplášť terminálu, zadní průduchy, bakelitový ovladač a čtečka.
    p.box((0.405, 0.27, 0.28), (-0.085, 1.055, -0.05), "plastic_beige")
    p.box((0.35, 0.045, 0.22), (-0.085, 0.898, -0.06), "dark_metal")
    p.box((0.317, 0.202, 0.012), (-0.11, 1.062, 0.095), "plastic_black")
    p.box((0.289, 0.175, 0.008), (-0.11, 1.062, 0.105), "screen")
    for y in (1.035, 1.105):
        p.cyl(0.014, 0.012, (0.09, y, 0.096), "dark_metal", (90, 0, 0), seg=12)
    for i in range(7):
        p.box((0.01, 0.03, 0.002), (-0.21 + i * 0.024, 0.971, 0.092), "dark_metal")
    p.box((0.26, 0.013, 0.088), (-0.1, 0.884, 0.165), "plastic_black")
    for row in range(3):
        for col in range(10):
            p.box((0.017, 0.004, 0.014), (-0.2 + col * 0.022, 0.894, 0.144 + row * 0.022), "plastic_beige")
    p.box((0.115, 0.063, 0.19), (0.225, 0.907, 0.02), "plastic_teal")
    p.box((0.078, 0.005, 0.08), (0.225, 0.941, 0.035), "plastic_black")
    for x in (0.196, 0.229, 0.262):
        p.cyl(0.010, 0.06, (x, 0.905, -0.13), "ceramic", seg=10)
        p.cyl(0.012, 0.012, (x, 0.94, -0.13), "plastic_orange", seg=10)
    p.finish(bevel=0.0025)


def recorder():
    p = Prop("case_recorder")
    p.box((0.203, 0.047, 0.142), (0, 0.025, 0), "plastic_black")
    p.box((0.128, 0.006, 0.072), (-0.021, 0.051, -0.013), "plastic_beige")
    for x in (-0.054, 0.01):
        p.cyl(0.018, 0.004, (x, 0.056, -0.012), "plastic_black", seg=16)
        p.cyl(0.007, 0.002, (x, 0.059, -0.012), "ceramic", seg=6)
    for i in range(5):
        p.box((0.018, 0.008, 0.027), (-0.075 + i * 0.024, 0.052, 0.043), "red_plastic" if i == 0 else "chrome")
    for i in range(6):
        p.box((0.028, 0.001, 0.003), (0.072, 0.05, -0.044 + i * .009), "dark_metal")
    p.finish(bevel=0.0015)


def folio(name, backing):
    p = Prop(name)
    p.box((0.226, 0.008, 0.312), (0, .004, 0), backing)
    p.box((0.205, 0.003, 0.283), (0.001, .010, .002), "paper")
    p.box((.056, .006, .017), (0, .0145, -.14), "chrome")
    p.finish(bevel=.001)


if __name__ == "__main__":
    terminal()
    recorder()
    folio("case_board", "cardboard")
    folio("case_folio", "plastic_teal")
