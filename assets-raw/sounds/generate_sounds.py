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


def spark():
    """Elektrické jiskření: rychlé praskavé výboje s kovovým cvaknutím."""
    d = 0.7
    x = np.zeros(int(d * SR))
    r = np.random.default_rng(77)
    for _ in range(14):
        p = int(r.uniform(0, 0.45) * SR)
        n = int(r.uniform(0.004, 0.02) * SR)
        x[p:p + n] += hp(r.normal(0, 1, n), 2500) * r.uniform(0.3, 1.0)
    x += bp(noise(d), 3000, 9000) * env_exp(d, 0.12) * 0.25
    return reverb(x, 0.8, 0.18)


def thunder(i):
    """Hrom v dálce: prvotní prásk (u bližších) a dlouhé nízké dunění s ozvěnami."""
    d = 7.0 + i
    r = np.random.default_rng(300 + i)
    t = t_axis(d)
    rumble = lp(r.normal(0, 1, len(t)), 140 - i * 25, 3)
    swell = np.minimum(t / (0.25 + 0.4 * i), 1.0) * np.exp(-t / (1.6 + 0.5 * i))
    mod = 0.55 + 0.45 * np.abs(lp(r.normal(0, 1, len(t)), 3.0, 1)) * 8
    x = rumble * swell * np.clip(mod, 0, 2)
    for k in range(4):
        o = int(r.uniform(0.6, 3.5) * SR)
        y = np.zeros_like(x)
        y[o:] = x[:-o] * r.uniform(0.25, 0.5)
        x += lp(y, 220)
    if i == 0:
        crack = bp(r.normal(0, 1, len(t)), 300, 4500) * env_exp(d, 0.08) * 0.9
        x += crack
    return reverb(x, 3.0, 0.35, 900)


def rain_loop(dur=20.0):
    """Déšť venku slyšený přes okna: šum kapek, kapky o parapet, okapová voda."""
    r = np.random.default_rng(55)
    t = t_axis(dur + 2)
    base = lp(hp(noise(dur + 2), 400), 5200) * 0.35
    base *= 0.85 + 0.15 * np.sin(2 * np.pi * t / 9.0)
    x = base
    for _ in range(int(dur * 18)):
        p = int(r.uniform(0, dur + 1.9) * SR)
        f = r.uniform(1800, 5200)
        n = int(0.03 * SR)
        tt = np.arange(n) / SR
        ping = np.sin(2 * np.pi * f * tt) * np.exp(-tt / 0.006) * r.uniform(0.03, 0.12)
        x[p:p + n] += ping[: len(x[p:p + n])]
    gutter = lp(noise(dur + 2), 900) * 0.12 * (0.7 + 0.3 * np.sin(2 * np.pi * t / 4.3))
    x = lp(x + gutter, 7000)
    return loopify(x, 2.0)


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



# ---------------------------------------------------------------- v2: nové zvuky
def formant_noise(dur, formants, bw=80, src=None):
    x = noise(dur) if src is None else src
    return sum(resonator(x, f, f / bw) * a for f, a in formants)


def footstep_tile(i):
    """Krok po dlažbě – tvrdší, ostřejší klapnutí podpatku."""
    d = 0.4
    n = noise(d)
    click = bp(n, 1800, 7000) * env_exp(d, 0.006) * 1.2
    body = bp(noise(d), 250, 2500) * env_exp(d, 0.02 + 0.004 * i)
    t = t_axis(d)
    thump = np.sin(2 * np.pi * (95 + 10 * i) * t) * env_exp(d, 0.03) * 0.6
    ring = sum(np.sin(2 * np.pi * f * t) for f in (2300 + 120 * i, 3400)) * env_exp(d, 0.025) * 0.08
    return reverb(click + body + thump + ring, 0.9, 0.18, 4000)[: int(0.6 * SR)]


def scream():
    """Hororový křik: zkreslený šum s formanty, které rychle stoupají, + nízký úder."""
    d = 1.6
    t = t_axis(d)
    f0 = 260 + 520 * np.clip(t / 0.25, 0, 1) - 120 * np.clip((t - 0.6) / 1.0, 0, 1)
    f0 *= 1 + 0.06 * np.sin(2 * np.pi * 9 * t) + 0.03 * rng.standard_normal(len(t)).cumsum() / 400
    phase = np.cumsum(f0) / SR
    src = signal.sawtooth(2 * np.pi * phase) + 0.6 * noise(d)
    v = sum(resonator(src, f, 6) * a for f, a in ((900, 1.0), (1400, 0.8), (2600, 0.6), (3900, 0.3)))
    v = np.tanh(v * 0.004)
    env = np.clip(t / 0.03, 0, 1) * np.clip((d - t) / 0.6, 0, 1)
    hiss = hp(noise(d), 3000) * env_exp(d, 0.4) * 0.3
    x = v * env + hiss
    return reverb(x, 1.6, 0.25, 6000)


def impact():
    d = 1.5
    t = t_axis(d)
    boom = np.sin(2 * np.pi * 42 * t * (1 - 0.4 * t)) * env_exp(d, 0.35)
    hit = bp(noise(d), 60, 3000) * env_exp(d, 0.05) * 1.5
    whoosh = bp(noise(d), 400, 4000) * np.clip(1 - t / 0.15, 0, 1) * 0.6
    return reverb(boom + hit + whoosh, 2.0, 0.3, 2000)


def whisper():
    """Šepot – neznělé formanty měnící se jako slabiky."""
    d = 3.2
    t = t_axis(d)
    out = np.zeros_like(t)
    vowels = [(700, 1200), (400, 2000), (300, 2300), (500, 900), (600, 1700)]
    pos = 0.1
    while pos < d - 0.3:
        syl = rng.uniform(0.12, 0.3)
        f1, f2 = vowels[rng.integers(len(vowels))]
        s0, s1 = int(pos * SR), int((pos + syl) * SR)
        seg = rng.standard_normal(s1 - s0)
        y = resonator(seg, f1, 8) + resonator(seg, f2, 10) * 0.7 + hp(seg, 4000) * 0.15
        e = np.sin(np.pi * np.linspace(0, 1, len(y))) ** 1.5
        out[s0:s1] += y * e
        pos += syl + rng.uniform(0.02, 0.2)
    trem = 0.6 + 0.4 * np.sin(2 * np.pi * 0.7 * t)
    return reverb(out * trem, 2.5, 0.45, 5000)


def heartbeat_loop(bpm=72, dur=10.0):
    t = t_axis(dur)
    out = np.zeros_like(t)
    beat = 60.0 / bpm
    k = 0.0
    while k < dur - 0.4:
        for off, amp in ((0.0, 1.0), (0.18, 0.7)):
            s = int((k + off) * SR)
            dd = 0.25
            tt = t_axis(dd)
            y = np.sin(2 * np.pi * 50 * tt) * env_exp(dd, 0.06) * amp + lp(noise(dd), 120) * env_exp(dd, 0.03) * amp * 0.8
            out[s:s + len(y)] += y[: len(out) - s]
        k += beat
    return lp(out, 200)


def breath_fast_loop(dur=6.0):
    t = t_axis(dur)
    out = np.zeros_like(t)
    k = 0.0
    while k < dur - 0.6:
        for inhale, length, amp in ((True, 0.32, 0.8), (False, 0.38, 1.0)):
            s = int(k * SR)
            seg = noise(length)
            y = bp(seg, 500 if inhale else 350, 3500 if inhale else 2500)
            y = resonator(y, 1100 if inhale else 800, 3) * 0.3 + y * 0.5
            e = np.sin(np.pi * np.linspace(0, 1, len(y))) ** (0.7 if inhale else 1.2)
            out[s:s + len(y)] += (y * e * amp)[: len(out) - s]
            k += length + 0.06
        k += 0.12
    return out


def generator_pull():
    d = 0.9
    t = t_axis(d)
    f = 30 + 120 * np.clip(t / 0.5, 0, 1)
    whirr = signal.sawtooth(2 * np.pi * np.cumsum(f) / SR) * np.clip((0.6 - t) / 0.2, 0, 1) * np.clip(t / 0.05, 0, 1)
    rope = bp(noise(d), 1500, 6000) * np.clip((0.55 - t) / 0.1, 0, 1) * 0.5
    return reverb(lp(whirr, 1200) * 0.6 + rope, 1.0, 0.2)


def engine(dur, rpm_curve, rough=1.0):
    t = t_axis(dur)
    f = rpm_curve(t)
    ph = np.cumsum(f) / SR
    pulses = (np.sin(2 * np.pi * ph) > 0.85).astype(float) * (1 + 0.3 * rng.standard_normal(len(t)) * rough)
    x = lp(pulses, 400) * 2 + bp(noise(dur), 80, 600) * 0.3 + lp(signal.sawtooth(2 * np.pi * ph * 2), 300) * 0.3
    return x


def generator_sputter():
    d = 1.6
    t = t_axis(d)
    x = engine(d, lambda t: 6 + 10 * np.exp(-t * 2) * (1 + 0.5 * np.sin(t * 20)), 2.0)
    x *= np.clip((d - t) / 0.8, 0, 1)
    return reverb(x, 1.4, 0.25)


def generator_start():
    d = 2.5
    t = t_axis(d)
    x = engine(d, lambda t: 6 + 22 * np.clip(t / 1.2, 0, 1) + 3 * np.sin(t * 9) * np.exp(-t), 1.0)
    x *= np.clip(t / 0.05, 0, 1)
    return reverb(x, 1.2, 0.2)


def generator_loop(dur=4.0):
    x = engine(dur + 2, lambda t: 28 + 0.6 * np.sin(t * 2.0), 0.5)
    hum = sum(np.sin(2 * np.pi * 50 * k * t_axis(dur + 2)) / k for k in range(1, 5)) * 0.15
    return loopify(x + hum, 1.0)


def chain_snap():
    d = 0.8
    t = t_axis(d)
    snap = bp(noise(d), 2000, 9000) * env_exp(d, 0.01) * 2
    ring = sum(np.sin(2 * np.pi * f * t) * np.exp(-t / tau) for f, tau in ((1900, 0.15), (3100, 0.1), (4700, 0.07))) * 0.4
    crunch = bp(noise(d), 300, 2000) * env_exp(d, 0.03)
    return reverb(snap + ring + crunch, 1.2, 0.25)


def chain_fall():
    d = 1.4
    out = np.zeros(int(d * SR))
    pos = 0.0
    for k in range(14):
        s = int(pos * SR)
        dd = 0.15
        tt = t_axis(dd)
        y = sum(np.sin(2 * np.pi * rng.uniform(1500, 4500) * tt) for _ in range(3)) * np.exp(-tt / 0.03) * 0.3
        y += bp(noise(dd), 1000, 6000) * env_exp(dd, 0.008)
        out[s:s + len(y)] += y[: len(out) - s] * (1 - k / 16)
        pos += rng.uniform(0.02, 0.09)
    return reverb(out, 1.0, 0.2)


def beep(f, d=0.09, a=0.5):
    t = t_axis(d)
    return np.sign(np.sin(2 * np.pi * f * t)) * a * np.clip((d - t) / 0.01, 0, 1) * np.clip(t / 0.003, 0, 1)


def drawer_slide():
    d = 2.8
    t = t_axis(d)
    roll = bp(noise(d), 200, 1500) * (0.6 + 0.4 * np.sin(2 * np.pi * 13 * t))
    squeal = creak(d, 60, 30, res=(1800, 3200, 4400), seed_shift=4) * 0.4
    env = np.clip(t / 0.2, 0, 1) * np.clip((d - t) / 0.3, 0, 1)
    stop = np.zeros_like(t)
    s = int((d - 0.25) * SR)
    stop[s:] = clunk(130, 0.05)[: len(t) - s]
    return reverb((roll + squeal) * env + stop, 2.0, 0.35, 3000)


def phone_ring():
    """Starý zvonkový telefon: dva zvonečky rozkmitané kladívkem."""
    d = 2.2
    t = t_axis(d)
    hammer = (np.sin(2 * np.pi * 20 * t) > 0).astype(float) * (t < 1.6)
    hits = np.diff(np.concatenate([[0], hammer])) > 0
    exc = hits.astype(float)
    bell = sum(resonator(exc, f, 600) * a for f, a in ((1150, 1.0), (2710, 0.5), (1220, 0.8), (3350, 0.3)))
    return reverb(bell * 0.02, 1.5, 0.3)


def wheelchair_roll():
    d = 3.8
    t = t_axis(d)
    rumble = bp(noise(d), 80, 600) * 0.6
    squeak = creak(d, 9, 4, res=(2200, 3500), seed_shift=6) * 0.35
    env = np.clip(t / 0.3, 0, 1) * np.clip((d - t) / 1.2, 0, 1)
    return reverb((rumble + squeak) * env, 1.6, 0.3)


def lamp_creak():
    x = creak(3.2, 5, 3, res=(700, 1300, 2100), seed_shift=8)
    return reverb(x, 2.0, 0.35)


def flashlight_die():
    d = 0.7
    t = t_axis(d)
    buzz = signal.square(2 * np.pi * 120 * t) * 0.2 * (rng.random(len(t)) < 0.6)
    fizz = hp(noise(d), 3000) * 0.3
    env = np.clip((d - t) / d, 0, 1) ** 2
    x = (bp(buzz, 200, 4000) + fizz) * env
    c = click_flash()
    x[: len(c)] += c * 0.6
    return x


def sheet_rustle():
    return rustle(1.2, 300, 5000) * 1.4


def wind_gust():
    d = 3.5
    t = t_axis(d)
    env = np.sin(np.pi * t / d) ** 2
    x = bp(noise(d), 150, 1200) * env
    howl = resonator(noise(d), 420, 10) * env * 0.15
    return reverb(x + howl, 1.5, 0.2)


def ui_hover():
    d = 0.08
    t = t_axis(d)
    return np.sin(2 * np.pi * 1800 * t) * env_exp(d, 0.012) * 0.4 + hp(noise(d), 5000) * env_exp(d, 0.004) * 0.2


def music_chase(dur=32.0):
    """Hudba pro honičku: pulzující basa, tikání, disonantní smyčce, 120 BPM."""
    t = t_axis(dur)
    out = np.zeros_like(t)
    beat = 0.5
    k = 0.0
    i = 0
    while k < dur - 0.3:
        s = int(k * SR)
        dd = 0.45
        tt = t_axis(dd)
        f = 41.2 if (i // 8) % 2 == 0 else 43.65
        kick = np.sin(2 * np.pi * f * 2 * tt * (1 - 0.5 * tt)) * np.exp(-tt / 0.18)
        out[s:s + len(kick)] += kick[: len(out) - s] * 0.9
        tick = hp(noise(0.05), 6000) * env_exp(0.05, 0.008)
        s2 = int((k + beat / 2) * SR)
        out[s2:s2 + len(tick)] += tick[: len(out) - s2] * 0.4
        k += beat
        i += 1
    strings = np.zeros_like(t)
    for f in (146.8, 155.6, 207.7, 220.0, 311.1):
        for det in (-0.3, 0.3):
            strings += signal.sawtooth(2 * np.pi * (f + det) * t + rng.uniform(0, 6)) * 0.05
    swell = 0.5 + 0.5 * np.sin(2 * np.pi * t / 8.0 - np.pi / 2)
    out += lp(strings, 1400) * (0.4 + 0.6 * swell)
    return reverb(out, 2.0, 0.25)[: len(out)]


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
    for i in range(4):
        save(f"step_t_{i + 1}", footstep_tile(i), 0.7)
    save("scream", scream(), 0.95)
    save("impact", impact(), 0.95)
    save("whisper", whisper(), 0.7)
    save("generator_pull", generator_pull(), 0.8)
    save("generator_sputter", generator_sputter(), 0.8)
    save("generator_start", generator_start(), 0.9)
    save("chain_snap", chain_snap(), 0.9)
    save("chain_fall", chain_fall(), 0.8)
    save("keypad_beep", beep(1450), 0.5)
    save("keypad_ok", np.concatenate([beep(1450), np.zeros(1500), beep(1900, 0.18)]), 0.5)
    save("keypad_err", beep(320, 0.45, 0.6), 0.5)
    save("drawer_slide", drawer_slide(), 0.85)
    save("phone_ring", phone_ring(), 0.8)
    save("wheelchair_roll", wheelchair_roll(), 0.8)
    save("lamp_creak", lamp_creak(), 0.8)
    save("flashlight_die", flashlight_die(), 0.6)
    save("sheet_rustle", sheet_rustle(), 0.8)
    save("wind_gust", wind_gust(), 0.8)
    save("ui_hover", ui_hover(), 0.4)
    save_ogg("heartbeat_loop", heartbeat_loop(), peak=0.9)
    save_ogg("breath_fast_loop", breath_fast_loop(), peak=0.7)
    save_ogg("generator_loop", generator_loop(), peak=0.8)
    save("spark", spark(), 0.6)
    for i in range(3):
        save(f"thunder_{i + 1}", thunder(i), 0.95)
    save_ogg("rain_loop", rain_loop(), peak=0.6)
    print("Generuji hudbu do", MUS)
    save_ogg("chase_theme", music_chase(), MUS, 0.85)
    mono, st = music_menu()
    save_ogg("menu_theme", mono, MUS, 0.8, stereo=st)
    save_ogg("end_theme", music_end(), MUS, 0.7)
    print("Hotovo.")
