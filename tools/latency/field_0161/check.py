from pathlib import Path
import math, json, statistics, csv, sys, re, hashlib

# Usage: python check.py QA0161  (private test output, not the live profile)
root = Path(sys.argv[1])
exe = root / 'unpacked' / 'Odlozene-spisy.pck'
def sha(p):
    with p.open('rb') as f:
        return hashlib.file_digest(f, 'sha256').hexdigest()

def validate(condition, label):
    if not condition:
        raise ValueError(label)

def log(folder):
    validate(sha(folder / exe.name) == sha(exe), folder.name)
    s = (folder / 'run.log').read_text(encoding='utf-8')
    validate('ERROR' not in s, folder.name)
    return s

chapel = log(root / 'finalchapel')
validate('PASSAGES 4/4' in chapel, 'return along hinges')
validate('CHECKED 4 REACHABLE 20 BLOCKED 12 MISMATCH 0' in chapel, 'contact')
angles = [float(t) for t in re.findall(r'RESTORED (\S+)', chapel)]
validate(sorted(angles) == [-171, 171], 'saved hinges')
for i in [0, 1]:
    gear = log(root / f'gear{i}')
    validate(gear.count('USED ') == 4 and len(re.findall(r'USED \S+ 1\b', gear)) == 4, 'kit')
    validate('PICTURES 1' in gear, 'camera')
    if not i:
        validate(len(re.findall(r'REOPEN \S+ true true true true', gear)) == 4, 'reopen')
for n in range(4):
    name = str(n)
    before = root / ('base' + name)
    after = root / ((root / ('match' + name)).read_text().strip() + name)
    validate(sha(before / 'walk.json') == sha(after / 'walk.json'), 'input')
    for folder in (before, after):
        s = log(folder) if folder == after else (folder / 'run.log').read_text(encoding='utf-8')
        validate('CAMERA_END 0 0' in s and 'ratio 1.0' in s and 'MSAA 2 fog true SSR true SDFGI true' in s, 'camera')
        end = re.search(r'm ([0-9.]+) events (\d+) collected (\d+)', s).groups()
        if folder == before:
            ref = end
        validate(abs(float(ref[0]) - float(end[0])) < .7 and ref[1:] == end[1:], 'mismatched route')
        with (folder / 'samples.csv').open() as f:
            frames = list(csv.DictReader(f))[1:]
        ms = sorted(float(f['wall_ms']) for f in frames)
        peak = max(float(f['wall_ms']) for f in frames if f['action'] == 'input_interact')
        print(folder.name, 'avg, 1% low, E max ms', *(round(v, 2) for v in
            (1000/statistics.mean(ms), 1000/statistics.mean(ms[-math.ceil(len(ms)/100):]), peak)))
solved = list(root.glob('full-*/done'))
validate(len(solved) == 17, 'matrix')
for p in solved:
    score = json.loads(log(p.parent).split('SOLVED ')[-1].splitlines()[0])['score']
    validate(score[0] == score[1] and (p.parent/'data/case_archive.json').is_file(), p.parent.name)
validate('SHELVE true' in log(root / 'visit'), 'save')
validate('LIFECYCLE PASS' in log(root / 'cycles'), 'return')
print('OK', sha(exe))
