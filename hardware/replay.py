from pathlib import Path
import argparse, csv, hashlib, json, os, shutil, statistics, subprocess, tempfile


def digest(p):
    with p.open('rb') as f:
        return hashlib.file_digest(f, 'sha256').hexdigest()


def main():
    parser = argparse.ArgumentParser(description="One isolated replay. Close the game before testing.")
    parser.add_argument('unpacked', type=Path)
    parser.add_argument('--map', type=int, choices=range(1,5), default=1)
    parser.add_argument('--size', default="1920x1080", choices=['1280x720', '1920x1080', '2560x1440'])
    parser.add_argument('--quality', choices=['Low','Medium','High','Ultra'],default='High')
    parser.add_argument('--check', action="store_true", help="Check the inputs only")
    opt = parser.parse_args()
    base = Path(__file__).resolve().parent
    src = opt.unpacked.resolve()
    data = base.parent / 'data'
    meta = json.loads((data/'windows.json').read_text('utf8'))
    for file,h in meta["files"].items():
        if digest(src/file)!=h:
            raise SystemExit('Wrong build: '+file)
    ids = ["N113-AAA8T-A","N213-AD4CK-A","N313-AD885-A","N413-AED43-A"]
    route = base/f'path{opt.map-1}.json'
    if not json.loads(route.read_text('utf8')) or not (base/'route.gd').exists():
        raise SystemExit('Missing test resources')
    if opt.check:
        print("Validated files for", meta["build"])
        return
    work = Path(tempfile.mkdtemp(prefix="Ledger04-")).resolve()
    for part in ('data','profile','tmp'):
        (work/part).mkdir()
    env = dict(os.environ, APPDATA=str(work/'profile'), LOCALAPPDATA=str(work/'profile'),
               TEMP=str(work/'tmp'), TMP=str(work/'tmp'))
    print('Local, disposable test folder', work, flush=True)
    for name in ('Odlozene-spisy.exe', 'Odlozene-spisy.pck'):
        shutil.copyfile(src/name,work/name)
    shutil.copyfile(route, work/'walk.json')
    shutil.copyfile(base/'route.gd',work/'route.gd')
    (work/'override.cfg').write_text('[autoload]\nReplay="*'+(work/'route.gd').as_posix()+'"\n',encoding='utf8')
    args = [work/'Odlozene-spisy.exe','--screen','0','--windowed','--borderless','--position','0,0',
            '--log-file',work/'engine.log','--','--data-dir='+(work/'data').as_posix(),
            '--solve='+ids[opt.map-1],'--out='+work.as_posix(),'--size='+opt.size,
            '--quality='+opt.quality]
    with (work/'run.log').open('wb') as f:
        rc = subprocess.run(args,cwd=work,env=env,stdout=f,stderr=subprocess.STDOUT).returncode
    logs = (work/'run.log').read_text('utf8', errors='replace')
    if rc!=0 or 'ERROR:' in logs or 'rendered_count' not in logs:
        raise SystemExit('Incomplete run. See run.log')
    rows = list(csv.DictReader((work/'samples.csv').open(encoding='utf8')))
    print('Captured',len(rows),'frames. Preserve the CSV, actual settings and hardware information.')
    # This quick check includes transitions. Use the paired report for release numbers.
    series = [float(x['wall_ms']) for x in rows if float(x['wall_ms'])>0]
    print('Preliminary mean',round(statistics.mean(series),2),'ms')


if __name__ == '__main__':
    main()
