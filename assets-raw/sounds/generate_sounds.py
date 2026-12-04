"""
Generátor zvukových efektů a hudby pro Explore Abandoned Hospital.

Všechny zvuky jsou syntetizované (vlastní tvorba, bez cizích nahrávek).
Krátké efekty -> src/assets/sounds/*.wav
Smyčky (vítr, hučení, drone) -> src/assets/sounds/*.ogg
Hudba -> src/assets/music/*.ogg

Spuštění (z kořene repozitáře):
    python3 assets-raw/sounds/generate_sounds.py
Vyžaduje: numpy, scipy, ffmpeg (pro převod do OGG Vorbis).
"""
import os
import subprocess
import wave
import numpy as np
from scipy import signal

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SND = os.path.join(ROOT, "src", "assets", "sounds")
MUS = os.path.join(ROOT, "src", "assets", "music")
RAW = os.path.join(ROOT, "assets-raw", "sounds", "wav")
os.makedirs(SND, exist_ok=True)
os.makedirs(MUS, exist_ok=True)
os.makedirs(RAW, exist_ok=True)
SR = 44100
rng = np.random.default_rng(2026)


# ---------------------------------------------------------------- helpers
def t_axis(dur):
    return np.arange(int(dur * SR)) / SR


def noise(dur):
    return rng.standard_normal(int(dur * SR))


def bp(x, lo, hi, order=2):
    sos = signal.butter(order, [lo, hi], btype="band", fs=SR, output="sos")
    return signal.sosfilt(sos, x)


def lp(x, f, order=2):
    sos = signal.butter(order, f, btype="low", fs=SR, output="sos")
    return signal.sosfilt(sos, x)


def hp(x, f, order=2):
    sos = signal.butter(order, f, btype="high", fs=SR, output="sos")
    return signal.sosfilt(sos, x)


def env_exp(dur, tau, attack=0.002):
    t = t_axis(dur)
    e = np.exp(-t / tau)
    a = np.clip(t / max(attack, 1e-5), 0, 1)
    return e * a


def resonator(x, f, q):
    w = 2 * np.pi * f / SR
    r = np.exp(-w / (2 * q))
    b = [1 - r]
    a = [1, -2 * r * np.cos(w), r * r]
    return signal.lfilter(b, a, x)


def reverb(x, seconds=2.0, wet=0.3, damp=3000, pre=0.01):
    n = int(seconds * SR)
    t = np.arange(n) / SR
    ir = rng.standard_normal(n) * np.exp(-t * 6.9 / seconds)
    ir = lp(ir, damp)
    ir[: int(pre * SR)] = 0
    ir /= np.sqrt(np.sum(ir ** 2))
    y = signal.fftconvolve(np.concatenate([x, np.zeros(n)]), ir)[: len(x) + n]
    dry = np.concatenate([x, np.zeros(n)])
    return dry * (1 - wet) + y * wet * 3.0


def pad(x, dur):
    n = int(dur * SR)
    if len(x) >= n:
        return x[:n]
    return np.concatenate([x, np.zeros(n - len(x))])


def norm(x, peak=0.9):
    m = np.max(np.abs(x))
    return x if m < 1e-9 else x / m * peak


def fade(x, fin=0.005, fout=0.02):
    x = x.copy()
    a, b = int(fin * SR), int(fout * SR)
    if a > 0:
        x[:a] *= np.linspace(0, 1, a)
    if b > 0:
        x[-b:] *= np.linspace(1, 0, b)
    return x


def write_wav(path, x):
    x = np.clip(x, -1, 1)
    data = (x * 32767).astype(np.int16)
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())


def save(name, x, peak=0.9):
    x = norm(fade(x), peak)
    write_wav(os.path.join(SND, name + ".wav"), x)
    print("  ", name)


def save_ogg(name, x, folder=SND, peak=0.8, stereo=None):
    x = norm(x, peak)
    raw = os.path.join(RAW, name + ".wav")
    if stereo is not None:
        st = norm(stereo, peak)
        data = (np.clip(st, -1, 1) * 32767).astype(np.int16)
        with wave.open(raw, "wb") as w:
            w.setnchannels(2)
            w.setsampwidth(2)
            w.setframerate(SR)
            w.writeframes(data.tobytes())
    else:
        write_wav(raw, x)
    out = os.path.join(folder, name + ".ogg")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", raw, "-c:a", "libvorbis", "-q:a", "5", out], check=True)
    print("  ", name, "(ogg)")


def loopify(x, xfade=1.0):
    """Udělá ze signálu bezešvou smyčku crossfadem konce do začátku."""
    n = int(xfade * SR)
    head, body, tail = x[:n], x[n:-n], x[-n:]
    w = np.linspace(0, 1, n)
    joined = tail * (1 - w) + head * w
    return np.concatenate([body, joined])


# ---------------------------------------------------------------- effects
def footstep(i):
    d = 0.35
    n = noise(d)
    body = bp(n, 150, 2200) * env_exp(d, 0.018 + 0.006 * i)
    grit = hp(noise(d), 3500) * env_exp(d, 0.008) * 0.35
    t = t_axis(d)
    f0 = 85 + 12 * i
    thump = np.sin(2 * np.pi * f0 * t * (1 - 0.3 * t)) * env_exp(d, 0.035) * 0.9
    # druhý "dopad" špičky boty
    off = int((0.035 + 0.01 * i) * SR)
    toe = np.zeros_like(n)
    toe[off:] = (bp(noise(d), 300, 3000) * env_exp(d, 0.012))[: len(n) - off] * 0.5
    x = body + grit + thump + toe
    return reverb(x, 0.6, 0.12, 2500)[: int(0.5 * SR)]


def creak(dur=1.5, base=22, spread=18, res=(780, 1650, 2550), seed_shift=0):
    t = t_axis(dur)
    rate = base + spread * (0.5 + 0.5 * np.sin(2 * np.pi * (0.7 + seed_shift * 0.13) * t + seed_shift)) + rng.normal(0, 2, len(t)).cumsum() * 0.0005
    phase = np.cumsum(rate / SR)
    pulses = np.zeros_like(t)
    idx = np.nonzero(np.diff(np.floor(phase)) > 0)[0]
    pulses[idx] = rng.uniform(0.5, 1.0, len(idx))
    y = sum(resonator(pulses, f, 18) * (1.0 / (k + 1)) for k, f in enumerate(res))
    amp = np.sin(np.pi * np.clip(t / dur, 0, 1)) ** 0.6
    return y * amp


def door_open():
    latch = bp(noise(0.08), 1500, 6000) * env_exp(0.08, 0.006)
    c = creak(1.3)
    return reverb(np.concatenate([latch, c * 0.9]), 1.0, 0.18)


def door_close():
    c = creak(0.5, 30, 10, seed_shift=1) * 0.5
    t = t_axis(0.5)
    thud = np.sin(2 * np.pi * 70 * t) * env_exp(0.5, 0.06) + bp(noise(0.5), 100, 900) * env_exp(0.5, 0.03)
    latch = bp(noise(0.5), 2000, 7000) * env_exp(0.5, 0.005) * 0.7
    return reverb(np.concatenate([c, thud + latch]), 1.2, 0.2)


def door_slam():
    d = 0.8
    t = t_axis(d)
    boom = np.sin(2 * np.pi * 52 * t * (1 - 0.25 * t)) * env_exp(d, 0.12)
    crack = bp(noise(d), 200, 4000) * env_exp(d, 0.04) * 1.2
    rattle = bp(noise(d), 1500, 5000) * env_exp(d, 0.18) * (0.5 + 0.5 * np.sin(2 * np.pi * 34 * t)) * 0.25
    return reverb(boom + crack + rattle, 2.6, 0.35, 2000)


def door_locked():
    out = []
    for k in range(4):
        d = 0.12
        click = bp(noise(d), 1200, 5000) * env_exp(d, 0.01)
        ring = sum(np.sin(2 * np.pi * f * t_axis(d)) for f in (1830, 2950)) * env_exp(d, 0.03) * 0.25
        out.append(click + ring)
        out.append(np.zeros(int(rng.uniform(0.05, 0.11) * SR)))
    return reverb(np.concatenate(out), 0.8, 0.15)


def unlock():
    out = []
    for k, gap in enumerate([0.0, 0.18, 0.12]):
        out.append(np.zeros(int(gap * SR)))
        d = 0.1
        out.append(bp(noise(d), 800, 6000) * env_exp(d, 0.008 + 0.004 * k))
    x = np.concatenate(out)
    t = t_axis(0.4)
    clunk = np.sin(2 * np.pi * 140 * t) * env_exp(0.4, 0.04) * 0.6 + bp(noise(0.4), 300, 2500) * env_exp(0.4, 0.02)
    return reverb(np.concatenate([x, clunk]), 0.8, 0.15)


def sliding_door():
    d = 2.2
    t = t_axis(d)
    env = np.clip(t / 0.25, 0, 1) * np.clip((d - t) / 0.4, 0, 1)
    f = 95 + 40 * np.clip(t / 0.6, 0, 1)
    saw = signal.sawtooth(2 * np.pi * np.cumsum(f) / SR)
    motor = lp(saw, 900) * 0.4 + bp(noise(d), 60, 400) * 0.5
    rumble = bp(noise(d), 40, 160) * 0.8
    stop = np.zeros_like(t)
    k = int((d - 0.35) * SR)
    tail = bp(noise(0.4), 100, 1500) * env_exp(0.4, 0.05)
    stop[k:] = tail[: len(t) - k] * 1.5
    return reverb((motor + rumble) * env + stop, 1.5, 0.2)


def bell_dingdong():
    d = 2.6
    t = t_axis(d)
    wob = 1 + 0.006 * np.sin(2 * np.pi * 5.5 * t)
    def tone(f, start, tau):
        x = np.zeros_like(t)
        s = int(start * SR)
        tt = t[: len(t) - s]
        y = (np.sin(2 * np.pi * f * tt * wob[: len(tt)]) + 0.4 * np.sin(2 * np.pi * f * 2.76 * tt) +
             0.2 * np.sin(2 * np.pi * f * 5.4 * tt)) * np.exp(-tt / tau)
        x[s:] = y
        return x
    x = tone(784, 0.0, 0.5) + tone(622, 0.55, 0.8)
    x = x + 0.02 * np.sign(x) * np.abs(x) ** 0.5  # lehké zkreslení starého reproduktoru
    x = bp(x, 300, 5000)
    return reverb(x, 2.5, 0.35, 3500)


def nurse_buzzer():
    d = 1.2
    t = t_axis(d)
    gate = (np.sin(2 * np.pi * 3.2 * t) > 0).astype(float)
    tone = signal.square(2 * np.pi * 880 * t) * 0.4 + np.sin(2 * np.pi * 1760 * t) * 0.3
    return reverb(bp(tone * gate, 400, 4000) * np.clip((d - t) / 0.05, 0, 1), 1.8, 0.3)


def metal_bang():
    d = 3.0
    t = t_axis(d)
    parts = [(176, 1.2), (431, 0.9), (867, 0.55), (1393, 0.4), (2101, 0.25), (3011, 0.15)]
    x = sum(np.sin(2 * np.pi * f * t + rng.uniform(0, 6)) * np.exp(-t / tau) * (0.9 ** k)
            for k, (f, tau) in enumerate(parts))
    hit = bp(noise(d), 150, 6000) * env_exp(d, 0.03) * 2.5
    return reverb(x * 0.6 + hit, 3.0, 0.4, 2500)


def drip(i):
    d = 0.25
    t = t_axis(d)
    f = (900 + 120 * i) * (1 + 0.9 * np.clip(t / 0.03, 0, 1))
    x = np.sin(2 * np.pi * np.cumsum(f) / SR) * env_exp(d, 0.025)
    splash = hp(noise(d), 3000) * env_exp(d, 0.004) * 0.3
    return reverb(x + splash, 1.6, 0.4, 4000)


def click_flash():
    out = []
    for g in (0.0, 0.05):
        out.append(np.zeros(int(g * SR)))
        d = 0.04
        out.append(bp(noise(d), 1500, 8000) * env_exp(d, 0.004) + np.sin(2 * np.pi * 2400 * t_axis(d)) * env_exp(d, 0.006) * 0.3)
    return np.concatenate(out)


def key_jingle():
    out = np.zeros(int(0.9 * SR))
    for k in range(6):
        s = int(rng.uniform(0, 0.35) * SR)
        d = 0.5
        t = t_axis(d)
        f = rng.uniform(2800, 5200)
        y = (np.sin(2 * np.pi * f * t) + 0.5 * np.sin(2 * np.pi * f * 1.73 * t)) * np.exp(-t / 0.08)
        y += hp(noise(d), 4000) * env_exp(d, 0.004)
        out[s:s + len(y)] += y[: len(out) - s] * rng.uniform(0.4, 1.0)
    return reverb(out, 0.8, 0.15)


def rustle(dur=0.6, lo=1500, hi=9000):
    t = t_axis(dur)
    crack = (rng.random(len(t)) < 0.004).astype(float) * rng.uniform(0.3, 1, len(t))
    x = bp(noise(dur) * 0.15 + crack * 3, lo, hi)
    env = np.sin(np.pi * t / dur) ** 0.5
    return x * env


def clunk(f=120, tau=0.05):
    d = 0.4
    t = t_axis(d)
    return np.sin(2 * np.pi * f * t) * env_exp(d, tau) + bp(noise(d), 200, 3000) * env_exp(d, 0.015) * 0.8


def fusebox_open():
    c = creak(0.7, 40, 20, res=(1100, 2300, 3400), seed_shift=2) * 0.6
    return reverb(np.concatenate([clunk(180, 0.03) * 0.5, c]), 1.0, 0.18)


def fuse_insert():
    a = bp(noise(0.06), 2000, 8000) * env_exp(0.06, 0.006)
    gap = np.zeros(int(0.12 * SR))
    return reverb(np.concatenate([a * 0.5, gap, clunk(240, 0.02) * 0.9]), 0.7, 0.12)


def breaker_on():
    d = 1.2
    t = t_axis(d)
    thunk = clunk(90, 0.07)
    zap = bp(noise(0.25), 2000, 9000) * (rng.random(int(0.25 * SR)) < 0.08) * 3
    hum_in = (np.sin(2 * np.pi * 50 * t) + 0.5 * np.sin(2 * np.pi * 100 * t) + 0.3 * np.sin(2 * np.pi * 150 * t)) * np.clip(t / 0.8, 0, 1) * 0.3
    x = pad(thunk, d)
    x[: len(zap)] += zap * 0.4
    return reverb(x + hum_in, 1.5, 0.25)


def power_hum(dur=4.0):
    t = t_axis(dur)
    x = sum(np.sin(2 * np.pi * 50 * k * t) * (0.7 / k) for k in range(1, 8))
    x += bp(noise(dur), 80, 600) * 0.08
    return x


def light_buzz(dur=3.0):
    t = t_axis(dur)
    base = signal.sawtooth(2 * np.pi * 100 * t) * 0.3 + np.sin(2 * np.pi * 120 * t) * 0.2
    base = bp(base, 90, 3000)
    crackle = hp(noise(dur), 4000) * (rng.random(len(t)) < 0.002) * 4
    return base + crackle * 0.3


def light_on():
    out = []
    for k in range(3):
        d = 0.09
        tink = np.sin(2 * np.pi * 3200 * t_axis(d)) * env_exp(d, 0.01) + bp(noise(d), 3000, 9000) * env_exp(d, 0.004)
        out += [tink, np.zeros(int(rng.uniform(0.08, 0.25) * SR))]
    buzz = light_buzz(0.6) * np.linspace(1, 0.3, int(0.6 * SR))
    return reverb(np.concatenate(out + [buzz]), 1.2, 0.2)


def light_pop():
    d = 0.4
    pop = bp(noise(d), 500, 8000) * env_exp(d, 0.02) * 1.5
    glass = sum(np.sin(2 * np.pi * f * t_axis(d)) * env_exp(d, 0.06) for f in (4100, 5300, 6900)) * 0.15
    return reverb(pop + glass, 1.5, 0.3)


def stinger():
    d = 3.2
    t = t_axis(d)
    swell = np.clip(t / 2.2, 0, 1) ** 2.5
    cut = (t < 2.3).astype(float)
    freqs = [146.8, 155.6, 220.0, 233.1, 311.1, 329.6]
    x = sum(signal.sawtooth(2 * np.pi * f * t * (1 + 0.02 * t)) for f in freqs)
    x = lp(x, 1800) * swell * cut * 0.25
    hit = np.zeros_like(t)
    s = int(2.3 * SR)
    hb = t_axis(d - 2.3)
    nb = bp(rng.standard_normal(len(hb)), 80, 2000)
    hit[s:s + len(hb)] = (np.sin(2 * np.pi * 45 * hb) * np.exp(-hb / 0.4) + nb * np.exp(-hb / 0.1))[: len(t) - s]
    return reverb(x + hit, 3.0, 0.4, 2500)


def knock3():
    out = []
    for k in range(3):
        out += [clunk(95 + rng.uniform(-8, 8), 0.04) * 0.8, np.zeros(int(0.28 * SR))]
    return reverb(lp(np.concatenate(out), 1500), 2.0, 0.35)


def distant_metal():
    x = metal_bang()
    return lp(x, 1200) * 0.7


def ghost_steps():
    out = []
    for k in range(7):
        st = footstep(k % 4)
        out += [lp(st, 1400 - k * 60) * (0.6 + 0.4 * np.sin(np.pi * k / 6)), np.zeros(int(rng.uniform(0.32, 0.45) * SR))]
    return reverb(np.concatenate(out), 1.8, 0.35, 1800)


def whisper_breath():
    d = 2.5
    t = t_axis(d)
    env = np.sin(np.pi * t / d) ** 2
    x = bp(noise(d), 600, 4000) * env
    x = resonator(x, 900, 3) * 0.3 + resonator(x, 1800, 4) * 0.2
    return reverb(x, 2.0, 0.4)


# ---------------------------------------------------------------- loops
def wind_loop(dur=24.0):
    t = t_axis(dur + 2)
    gust = 0.5 + 0.5 * np.sin(2 * np.pi * t / 7.3) * np.sin(2 * np.pi * t / 3.1 + 1)
    base = lp(noise(dur + 2), 500) * 0.6
    howl_f = 300 + 250 * gust
    howl = np.zeros_like(t)
    n = noise(dur + 2)
    # proměnný pásmový filtr po blocích
    blk = 2048
    for i in range(0, len(t), blk):
        f = howl_f[i]
        seg = n[max(0, i - 4096): i + blk]
        y = resonator(seg, f, 12)
        howl[i: i + blk] = y[-len(howl[i: i + blk]):]
    x = base * (0.5 + gust * 0.6) + howl * 0.08 * gust
    x = hp(x, 40)
    return loopify(x, 2.0)


def drone_loop(dur=32.0):
    t = t_axis(dur)
    # frekvence zvoleny jako násobky 1/dur => bezešvá smyčka
    def q(f):
        return round(f * dur) / dur
    x = np.zeros_like(t)
    for f, a in [(41.2, 0.6), (41.5, 0.5), (61.9, 0.25), (82.4, 0.2), (98.1, 0.12), (123.6, 0.08)]:
        fq = q(f)
        x += a * np.sin(2 * np.pi * fq * t)
    lfo = 0.6 + 0.4 * np.sin(2 * np.pi * q(1 / 8) * t)
    x *= lfo
    air = loopify(bp(noise(dur + 2), 100, 900), 2.0) * 0.06
    return x + air[: len(x)]


# ---------------------------------------------------------------- music
def music_menu(dur=64.0):
    t = t_axis(dur)
    out = np.zeros_like(t)
    # tmavý pad v d moll (D, A, F, C) s pomalým filtrem
    chords = [[73.4, 110.0, 174.6, 220.0], [69.3, 103.8, 164.8, 207.7], [65.4, 98.0, 155.6, 196.0], [73.4, 110.0, 174.6, 233.1]]
    seg = dur / len(chords)
    for ci, ch in enumerate(chords):
        s, e = int(ci * seg * SR), int((ci + 1) * seg * SR)
        tt = t[s:e] - t[s]
        env = np.clip(tt / 4, 0, 1) * np.clip((seg - tt) / 4, 0, 1)
        y = np.zeros_like(tt)
        for f in ch:
            for det in (-0.15, 0.0, 0.17):
                y += signal.sawtooth(2 * np.pi * (f + det) * tt + rng.uniform(0, 6)) * 0.12
        y = lp(y, 700)
        out[s:e] += y * env
    # řídké tóny "hrací skříňky"
    notes = [587.3, 440.0, 349.2, 523.3, 466.2, 392.0, 349.2, 293.7]
    tm = 2.0
    k = 0
    while tm < dur - 4:
        f = notes[k % len(notes)]
        d = 4.0
        tt = t_axis(d)
        y = (np.sin(2 * np.pi * f * tt) + 0.3 * np.sin(2 * np.pi * f * 3.01 * tt) + 0.15 * np.sin(2 * np.pi * f * 5.2 * tt)) * np.exp(-tt / 1.1)
        y *= 1 + 0.004 * np.sin(2 * np.pi * 4 * tt)
        s = int(tm * SR)
        out[s:s + len(y)] += y[: len(out) - s] * 0.35
        tm += rng.choice([2.5, 3.5, 5.0, 6.0])
        k += 1
    out += lp(noise(dur), 300) * 0.02
    wet = reverb(out, 4.0, 0.5, 2500)
    wet = wet[: len(out)] + np.concatenate([wet[len(out):], np.zeros(len(out) - len(wet[len(out):]))])
    # stereo rozšíření
    d_samples = int(0.013 * SR)
    left = wet
    right = np.concatenate([np.zeros(d_samples), wet[:-d_samples]])
    return wet, np.stack([left, right], axis=1)


def music_end(dur=40.0):
    t = t_axis(dur)
    out = np.zeros_like(t)
    # klidnější, ale stále znepokojivý závěr – D dur s malou sextou
    ch = [73.4, 110.0, 185.0, 233.1, 293.7]
    for f in ch:
        for det in (-0.2, 0.2):
            out += np.sin(2 * np.pi * (f + det) * t) * 0.12
    out *= np.clip(t / 6, 0, 1) * np.clip((dur - t) / 8, 0, 1)
    out += lp(noise(dur), 400) * 0.015
    wet = reverb(out, 4.0, 0.5)[: len(out)]
    return wet


if __name__ == "__main__":
    print("Generuji zvuky do", SND)
    for i in range(4):
        save(f"step_{i + 1}", footstep(i), 0.7)
    save("door_open", door_open())
    save("door_close", door_close())
    save("door_slam", door_slam())
    save("door_locked", door_locked(), 0.7)
    save("door_unlock", unlock(), 0.7)
    save("sliding_door", sliding_door())
    save("nurse_bell", bell_dingdong(), 0.8)
    save("nurse_buzzer", nurse_buzzer(), 0.6)
    save("metal_bang", metal_bang())
    for i in range(3):
        save(f"drip_{i + 1}", drip(i), 0.5)
    save("flashlight_click", click_flash(), 0.6)
    save("pickup_key", key_jingle(), 0.7)
    save("pickup_item", rustle(0.5, 800, 6000), 0.6)
    save("paper", rustle(0.8), 0.6)
    save("fusebox_open", fusebox_open(), 0.8)
    save("fuse_insert", fuse_insert(), 0.8)
    save("breaker_on", breaker_on())
    save("light_on", light_on(), 0.7)
    save("light_pop", light_pop(), 0.8)
    save("stinger", stinger())
    save("knock", knock3(), 0.8)
    save("distant_metal", distant_metal(), 0.7)
    save("ghost_steps", ghost_steps(), 0.85)
    save("breath", whisper_breath(), 0.5)
    save_ogg("wind_loop", wind_loop())
    save_ogg("drone_loop", drone_loop(), peak=0.7)
    save_ogg("power_hum_loop", power_hum(), peak=0.5)
    save_ogg("light_buzz_loop", light_buzz(), peak=0.5)
    print("Generuji hudbu do", MUS)
    mono, st = music_menu()
    save_ogg("menu_theme", mono, MUS, 0.8, stereo=st)
    save_ogg("end_theme", music_end(), MUS, 0.7)
    print("Hotovo.")
