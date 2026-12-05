"""Dva krátké ruchy vytvořené pro vyšetřovací linku."""
import math
import random
import struct
import wave
from pathlib import Path

OUT = Path(__file__).resolve().parents[2] / "src/assets/sounds"
RATE = 22050
rng = random.Random(104)


def write_clip(name, seconds, synth):
    with wave.open(str(OUT / (name + ".wav")), 'wb') as clip:
        clip.setparams((1, 2, RATE, 0, 'NONE', 'not compressed'))
        samples = (max(-1, min(1, synth(i / RATE))) for i in range(round(RATE * seconds)))
        clip.writeframes(b''.join(struct.pack('<h', round(s * 24500)) for s in samples))


def burst(t, start, decay):
    return math.exp(-(t - start) / decay) if t >= start else 0.0


def seal(t):
    rustle = rng.uniform(-1, 1) * (burst(t, 0.07, .08) + .5 * burst(t, .35, .092))
    clasp = burst(t, .65, .023) * math.sin(2 * math.pi * 1160 * t)
    return .39 * rustle + .45 * clasp


def tape(t):
    envelope = min(1, t * 6, (2.7 - t) * 6)
    capstan = math.sin(2 * math.pi * 59 * t + .9 * math.sin(t * 15))
    contact = .5 * burst(t, .13, .024) + .46 * burst(t, 2.47, .019)
    hum = .088 * capstan + .042 * math.sin(2 * math.pi * 178 * t)
    return envelope * (hum + rng.uniform(-1, 1) * (.07 + contact))


write_clip("sample_seal", .82, seal)
write_clip("tape_start", 2.7, tape)
