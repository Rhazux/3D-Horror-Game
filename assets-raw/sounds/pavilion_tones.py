"""Render four seamless original room tones, mono PCM at 22.05 kHz. Run with Python 3."""
from array import array
from math import exp, pi, sin
from pathlib import Path
import sys
import wave

RATE = 22050
DURATION = 8
OUTPUT = Path(__file__).resolve().parents[2] / "src/assets/sounds"


def tone(name, t):
    turn = 2 * pi * t
    if name == "admissions_clock":
        beat = t % 1
        pitch = 1160 if int(t) % 2 else 1530
        return exp(-beat * 145) * (0.36 * sin(2*pi*pitch*beat) + 0.19 * sin(2*pi*2170*beat))
    if name == "exchange_fan":
        return (0.12 + 0.02*sin(turn*0.75)) * (sin(turn*50) + 0.6*sin(turn*100) + 0.22*sin(turn*350))
    if name == "stores_vent":
        return (0.07 + 0.025*sin(turn*0.375)) * (sin(turn*82) + 0.66*sin(turn*164) + 0.38*sin(turn*246))
    return (0.075 + 0.05*sin(turn*0.125)) * (sin(turn*146.875) + 0.4*sin(turn*220) + 0.18*sin(turn*293.75))


if __name__ == "__main__":
    for name in ("admissions_clock", "exchange_fan", "stores_vent", "chapel_air"):
        samples = array("h", (round(32767 * tone(name, n/RATE)) for n in range(RATE*DURATION)))
        if sys.byteorder != "little":
            samples.byteswap()
        with wave.open(str(OUTPUT / (name + ".wav")), "wb") as target:
            target.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
            target.writeframes(samples.tobytes())
