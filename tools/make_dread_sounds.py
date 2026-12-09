"""Procedural variants for the shared horror atmosphere (deterministic, seed 1995)."""
import numpy as np, scipy.io.wavfile as w, scipy.signal as sg, sys, os
D = sys.argv[1]
SR = 44100
rng = np.random.default_rng(1995)

def load(n):
    sr, d = w.read(os.path.join(D, n))
    d = d.astype(np.float32) / 32768.0
    if d.ndim > 1: d = d.mean(1)
    return d

def save(n, x, peak=0.7):
    x = x / (np.max(np.abs(x)) + 1e-9) * peak
    fade = int(0.02 * SR)
    x[:fade] *= np.linspace(0, 1, fade); x[-fade:] *= np.linspace(1, 0, fade)
    w.write(os.path.join(D, n), SR, (x * 32767).astype(np.int16))
    print(n, round(len(x) / SR, 2))

def resample(x, factor):  # factor > 1 lower pitch / longer
    return sg.resample(x, int(len(x) * factor))

def band(x, lo, hi):
    sos = sg.butter(4, [lo, hi], btype='band', fs=SR, output='sos')
    return sg.sosfilt(sos, x)

def low(x, f):
    return sg.sosfilt(sg.butter(4, f, fs=SR, output='sos'), x)

def env_noise(n):
    e = np.abs(sg.sosfilt(sg.butter(2, 6, fs=SR, output='sos'), rng.standard_normal(n)))
    return e / (e.max() + 1e-9)

# --- whispers: same voice material, different phrases, pitch and air
wh = load('whisper.wav')
segs = [wh[int(a * SR):int(b * SR)] for a, b in [(0.2, 2.1), (1.8, 3.9), (3.4, 5.6)]]
save('whisper_2.wav', band(resample(segs[1][::-1], 1.08), 300, 6000) * np.concatenate([np.linspace(0.3, 1, len(resample(segs[1], 1.08)) // 2), np.linspace(1, .2, len(resample(segs[1], 1.08)) - len(resample(segs[1], 1.08)) // 2)]), .55)
save('whisper_3.wav', band(np.concatenate([resample(segs[2], .94), np.zeros(int(.4 * SR)), resample(segs[0][:int(.9*SR)], .97)]), 250, 7000), .5)
save('whisper_4.wav', band(resample(segs[0], 1.16) + 0.35 * np.pad(resample(segs[0], 1.16), (int(.11 * SR), 0))[:len(resample(segs[0], 1.16))], 200, 4500), .5)

# --- pipe knocks: inharmonic damped partials, a few hits with irregular spacing
def knock(t0, f0, dur=1.6, gain=1.0):
    n = int(dur * SR); t = np.arange(n) / SR
    parts = sum(a * np.sin(2 * np.pi * f0 * r * t + rng.uniform(0, 6)) * np.exp(-t * d)
                for r, a, d in [(1, 1, 5), (2.76, .55, 8), (5.4, .3, 13), (8.93, .18, 19)])
    click = rng.standard_normal(n) * np.exp(-t * 140) * .4
    x = np.zeros(int(t0 * SR) + n); x[int(t0 * SR):] += (parts + click) * gain
    return x
def mix(*xs):
    L = max(len(x) for x in xs); out = np.zeros(L)
    for x in xs: out[:len(x)] += x
    return out
save('pipe_knock_1.wav', low(mix(knock(0, 182), knock(.34, 176, gain=.7), knock(1.1, 190, gain=.45)), 5000), .6)
save('pipe_knock_2.wav', low(mix(knock(0, 121, 2.2), knock(.9, 118, 2.2, .6)), 3500), .6)
save('pipe_knock_3.wav', low(mix(knock(0, 240, 1.2, .5), knock(.16, 236, 1.2, .4), knock(.31, 244, 1.2, .35), knock(.52, 230, 1.4, .3)), 6000), .5)

# --- structure creaks: stick-slip pulse trains through wood/metal resonances
def creak(dur, f_start, f_end, res, seed_gain=1.0):
    n = int(dur * SR); t = np.arange(n) / SR
    rate = np.linspace(f_start, f_end, n) * (1 + .25 * np.sin(2 * np.pi * .7 * t))
    phase = np.cumsum(rate / SR); pulses = np.diff(np.floor(phase), prepend=0) > 0
    x = pulses.astype(float) * (0.6 + 0.4 * rng.random(n))
    out = sum(band(x, f * .9, f * 1.1) * g for f, g in res)
    return out * env_noise(n) ** .5
save('creak_1.wav', creak(2.6, 35, 18, [(420, 1), (1150, .6), (2600, .25)]), .55)
save('creak_2.wav', creak(1.8, 60, 25, [(310, 1), (870, .7), (1900, .3)]), .55)
hw = load('hinge_wood.wav')
save('creak_3.wav', low(resample(hw, 1.7), 3000), .5)
save('door_creak_1.wav', resample(hw, 1.22), .6)
save('door_creak_2.wav', band(resample(load('hinge_metal.wav'), 1.35), 150, 7000), .55)

# --- electrical crackle of a failing tube
def crackle(dur):
    n = int(dur * SR); x = np.zeros(n)
    for _ in range(int(dur * 18)):
        p = rng.integers(0, n - 2000); L = rng.integers(60, 900)
        x[p:p + L] += rng.standard_normal(L) * np.exp(-np.arange(L) / (L / 4)) * rng.uniform(.3, 1)
    t = np.arange(n) / SR
    hum = .06 * np.sin(2 * np.pi * 100 * t) * (env_noise(n) > .4)
    return band(x, 900, 9000) + hum
save('light_crackle_1.wav', crackle(1.2), .5)
save('light_crackle_2.wav', crackle(0.7), .5)

# --- 0.14 storm and physical events -------------------------------------------
def clank(f0, dur, ratios, decay, noise=.5):
    n = int(dur * SR); t = np.arange(n) / SR
    x = sum(a * np.sin(2 * np.pi * f0 * r * t + rng.uniform(0, 6)) * np.exp(-t * d * decay)
            for r, a, d in ratios)
    x += rng.standard_normal(n) * np.exp(-t * 90) * noise
    return x
BAR = [(1, 1, 3), (2.76, .7, 4), (5.4, .5, 6), (8.93, .35, 9), (13.3, .2, 12)]
for i, f in enumerate([410, 520, 365, 610]):
    save('bar_hit_%d.wav' % (i + 1), band(clank(f, 1.6, BAR, 1.0 + .25 * i), 120, 12000), .75)
for i, f in enumerate([980, 1250]):
    save('can_hit_%d.wav' % (i + 1), band(clank(f, .7, [(1, 1, 9), (1.71, .6, 12), (2.9, .4, 16)], 1.0, .8), 300, 14000), .6)
for i in range(2):
    n = int(.5 * SR); t = np.arange(n) / SR
    th = np.sin(2 * np.pi * (70 + 30 * i) * t) * np.exp(-t * 18) + rng.standard_normal(n) * np.exp(-t * 60) * .6
    save('wood_thud_%d.wav' % (i + 1), low(th, 2500), .7)
# distant fall: bar falling far away, filtered and with tail
far = mix(clank(380, 2.4, BAR, .7), np.pad(clank(400, 1.6, BAR, 1.2) * .5, (int(.32 * SR), 0)), np.pad(clank(390, 1.2, BAR, 1.6) * .25, (int(.55 * SR), 0)))
save('distant_fall.wav', low(far, 2200), .6)
# more whispers for corridors: slowed, breathy, layered
save('whisper_5.wav', band(resample(segs[2], 1.25), 200, 3800), .45)
save('whisper_6.wav', band(mix(resample(segs[1], .92), np.pad(resample(segs[0], 1.05) * .6, (int(.7 * SR), 0))), 260, 6500), .45)
