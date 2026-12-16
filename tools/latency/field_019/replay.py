"""Run one recorded Windows route against a known package, always in a new folder."""
import argparse
import csv
import ctypes
import gzip
import hashlib
import json
import os
import shutil
import subprocess
import time
from pathlib import Path


def digest(path):
    with path.open('rb') as f:
        return hashlib.file_digest(f, 'sha256').hexdigest()


def run(*, renderer_trial=False, trial_folder="high-r6", probes=None):
    ap = argparse.ArgumentParser(description="Replay a renderer trial using Field 02." if renderer_trial else __doc__)
    ap.add_argument("build", type=Path, help="Local clean unpacked x64 build")
    ap.add_argument("run", help="Renderer run, e.g. D-1-hospital" if renderer_trial else "Run identifier from runs.json, e.g. Field02-1-hospital")
    ap.add_argument("out", type=Path, help="New directory for an isolated test")
    if probes:
        ap.add_argument("--probe", choices=probes.MODES, help="Untimed diagnostic instead of a benchmark")
    args = ap.parse_args()
    probe = getattr(args, "probe", None)
    if os.name != 'nt':
        ap.error("Windows x64 is required")
    root = Path(__file__).resolve().parents[3]
    routes = Path(__file__).with_name('routes')
    index = json.loads((root / "docs/atlas-0.19/perf/runs.json").read_text(encoding="utf-8"))
    trial = None
    if renderer_trial:
        directory = root / "docs/atlas-0.19" / trial_folder
        records = json.loads((directory / "runs.json").read_text(encoding="utf-8"))
        trial = next((r for r in records if r["name"] == args.run), None)
        if not trial:
            ap.error("Unknown renderer trial")
        item = next((r for r in index if r["version"] == "Field02" and r["area"] == trial["area"]), None)
    else:
        item = next((r for r in index if r["name"] == args.run), None)
    if not item:
        ap.error("Unknown run")
    manifest = json.loads((root / "CURRENT.json").read_text(encoding="utf-8"))
    pkg = manifest['windows' if item["version"] == 'R5' else 'private_candidate']
    source, dest = args.build.resolve(), args.out.resolve()
    if dest.exists() or dest.is_relative_to(source) or dest.is_relative_to(root):
        ap.error("Choose a new folder outside the game and repository")
    app, pack = 'Odlozene-spisy.exe', 'Odlozene-spisy.pck'
    for name in (app,pack):
        expected = pkg['files'][name]
        if trial:
            expected = trial['exe' if name == app else 'pck']
        if digest(source / name) != expected:
            ap.error('Different '+name)
    if digest(routes / 'driver.gd') != item['driver_sha256']:
        ap.error("Different driver")
    data = gzip.decompress((routes / (item['area'] + '.json.gz')).read_bytes())
    if hashlib.sha256(data).hexdigest() != item['route_sha256']:
        ap.error('Different route')
    dest.mkdir(parents=True)
    env = os.environ.copy()
    for key in ('APPDATA','LOCALAPPDATA','TEMP','TMP'):
        sub = dest / ('app' if key.endswith('DATA') else 'tmp')
        sub.mkdir(exist_ok=True)
        env[key] = str(sub)
    (dest / 'data').mkdir()
    for name in (app,pack):
        shutil.copyfile(source / name,dest / name)
    shutil.copyfile(routes / 'driver.gd',dest / 'driver.gd')
    (dest / 'walk.json').write_bytes(data)
    cfg = '[autoload]\nAstraTest="*'+(dest/'driver.gd').as_posix()+'"\n'
    (dest / 'override.cfg').write_text(cfg,encoding='utf-8')
    flags = ['--windowed','--borderless','--screen','0','--position','0,0',
             '--resolution','1920x1080','--disable-vsync','--log-file',str(dest/'engine.log'),'--',
             '--data-dir='+(dest/'data').as_posix(),'--out='+dest.as_posix(),
             '--solve='+item['code'],'--primary-borderless']
    if probe:
        script = dest / 'driver.gd'
        text, extra_flags, marker = probes.assemble(probe, item["area"], script.read_text(encoding="utf-8-sig"))
        script.write_text(text, encoding="utf-8", newline="\n")
        flags = extra_flags + flags
    ps = ctypes.create_string_buffer(12)
    if not ctypes.windll.kernel32.GetSystemPowerStatus(ps) or ps.raw[0] != 1:
        ap.error('Connect AC power for a comparable run')
    t0 = time.perf_counter()
    with (dest/'run.log').open('wb') as log:
        proc = subprocess.run([dest/app,*flags], env=env, cwd=dest, stdout=log,
                              stderr=subprocess.STDOUT,timeout=180)
    s = (dest / 'run.log').read_text(encoding='utf8')
    if probe:
        if proc.returncode or "ERROR:" in s or marker not in s:
            raise RuntimeError("Inspect diagnostic run.log")
        print("Diagnostic only", probe, dest)
        return
    if proc.returncode or 'ERROR:' in s or item['settings'] not in s or 'CAMERA_END 0 0' not in s:
        raise RuntimeError("Inspect run.log")
    with (dest / 'samples.csv').open(encoding='utf8') as fp:
        rows = list(csv.DictReader(fp))
    if not rows or abs(float(rows[-1]['metres'])-item['metres'])>.4:
        raise RuntimeError('Unexpected route length')
    if trial:
        end = next((line.split() for line in s.splitlines() if line.startswith("END ")), [])
        if (len(end) != 10 or int(end[1]) != trial["ticks"] or int(end[7]) != trial["inputs"]
                or int(end[9]) != trial["evidence"]):
            raise RuntimeError("Unexpected tick, action or collection count")
    print("Elapsed seconds", round(time.perf_counter()-t0,2), "frames", len(rows))
    print("Open", dest/'run.log', "and compare events, evidence, temperatures and route before pooling.")


if __name__ == '__main__':
    run()
