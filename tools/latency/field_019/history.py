"""Run 16 independent N6 histories twice. Keep all raw answers outside the repo."""
import argparse
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import json
import os
from pathlib import Path
import subprocess
import time

ROOT = Path(__file__).resolve().parents[3]
SRC = ROOT / "src"


def snapshot():
    return {f.name: sha256(f.read_bytes().replace(b"\r\n", b"\n")).hexdigest()
            for f in [*(SRC / "scripts/cases").glob("nc_*.gd"), SRC / "tests/field_history.gd", SRC / "scripts/events/dread_atmosphere.gd"]}


def simulate(godot, folder, split):
    target = folder / ("restart" if split else "control")
    for sub in ("app", "local", "tmp", "data"):
        (target / sub).mkdir(parents=True)
    env = dict(os.environ, APPDATA=str(target / "app"), LOCALAPPDATA=str(target / "local"),
               TEMP=str(target / "tmp"), TMP=str(target / "tmp"), XDG_DATA_HOME=str(target / "app"),
               XDG_CONFIG_HOME=str(target / "local"), XDG_CACHE_HOME=str(target / "tmp"))
    (target / "data/history_fixture.ok").touch()
    for part in (["part", "resume"] if split else ["full"]):
        cmd = [godot, "--headless", "--path", SRC, "--fixed-fps", "60", "--log-file", target / f"{part}.log",
               "res://tests/field_history.tscn", "--", "--data-dir=" + (target / "data").as_posix(), "--"+part]
        start = time.monotonic()
        print("starting", part, flush=True)
        with (target / f"{part}.txt").open("wb") as out:
            result = subprocess.run(cmd, env=env, cwd=SRC, stdout=out, stderr=subprocess.STDOUT, timeout=1800,
                                    creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
        text = (target / f"{part}.txt").read_text(encoding="utf-8", errors="replace")
        if result.returncode or text.count("HISTORY_OK ") != 16 or "ERROR:" in text:
            raise RuntimeError(f"{part} failed, see private logs: {text[-400:]}")
        print("completed", part, round(time.monotonic() - start, 1), flush=True)


def check(folder):
    for series in range(16):
        base = f"data/{series:02d}"
        full = folder / "control" / base
        split = folder / "restart" / base
        rows = (full / "private_0.jsonl").read_bytes().splitlines()
        first, second = [(split / f"private_{start}.jsonl").read_bytes().splitlines() for start in [0, 50]]
        if len(first) != 50 or len(second) != 50 or first + second != rows:
            raise ValueError(f"History differs for {series}")
        for suffix in ("", ".old"):
            name = "case_history_v6.json" + suffix
            if (full / name).read_bytes() != (split / name).read_bytes():
                raise ValueError(f"Final save differs for {series}")
    print("PASS 16 histories match 100/100, including history backups", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("godot", type=Path)
    parser.add_argument("output", type=Path, help="New empty private folder outside project")
    parser.add_argument("--parallel", action="store_true", help="Run control and restart streams at once")
    args = parser.parse_args()
    godot, folder = args.godot.resolve(strict=True), args.output.resolve()
    if folder.is_relative_to(ROOT):
        raise SystemExit("Never save test profiles and answers in the repository")
    folder.mkdir(parents=True, exist_ok=False)
    initial = snapshot()
    (folder / "sources.json").write_text(json.dumps(initial, indent=2), encoding="utf-8")
    with ThreadPoolExecutor(max_workers=2 if args.parallel else 1) as pool:
        tasks = [pool.submit(simulate, godot, folder, split) for split in [False, True]]
        for task in tasks:
            task.result()
    check(folder)
    if initial != snapshot():
        raise SystemExit("Code changed during measurement, compare sources and repeat")


if __name__ == "__main__":
    main()
