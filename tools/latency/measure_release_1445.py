"""Replay four field investigations in a Windows export, using isolated save data."""
import argparse
import csv
import gzip
import json
import math
import os
from pathlib import Path
import shutil
import statistics
import subprocess

HERE = Path(__file__).resolve().parent
TAPES = HERE.parents[1] / "docs" / "atlas-0.14.4.5" / "data"
MAPS = {
    "hospital": "N113-AAA8T-A",
    "cinema": "N213-AD4CK-A",
    "sorting": "N313-AD885-A",
    "chapel": "N413-AED43-A",
}


# Tick 280 is the forced flash in world_replay_1444.gd (144 physics ticks/s).
# These are time windows on the recorded hospital route, not a sensor for the weather.
HOSPITAL_WINDOWS = {
    "entrance_turn": (155, 220),
    "flash_window": (280, 448),
    "counter_approach": (448, 880),
    "counter_inspection": (880, 1480),
    "reception_return": (5970, 6550),
}


def frame_summary(intervals):
    times = sorted(intervals)
    tail = math.ceil(len(times) / 100)
    return {
        "frames": len(times),
        "average_fps": round(1000 / statistics.mean(times), 2),
        "one_percent_low_fps": round(1000 / statistics.mean(times[-tail:]), 2),
        "p99_ms": times[math.ceil(0.99 * len(times)) - 1],
        "max_ms": times[-1],
    }


def measured_frames(path, hospital=False):
    with path.open(encoding="utf-8-sig", newline="") as fp:
        frames = [(int(r["tick"]), int(r["frame_us"]) / 1000) for r in csv.DictReader(fp)]
    if not frames or any(ms <= 0 for _, ms in frames):
        raise ValueError(f"Missing or invalid frame times in {path}")
    summary = frame_summary(ms for _, ms in frames)
    if hospital:
        summary["route_segments"] = {}
        for label, (start, end) in HOSPITAL_WINDOWS.items():
            segment = [ms for tick, ms in frames if start <= tick < end]
            if segment:
                summary["route_segments"][label] = frame_summary(segment)
    return summary


def play(folder, build, code, controlled_weather=False):
    folder.mkdir()
    for name in ("Odlozene-spisy.exe", "Odlozene-spisy.pck"):
        # Copying also works if the export and output use different volumes.
        shutil.copyfile(build / name, folder / name)
    driver = folder / "driver.gd"
    shutil.copyfile(HERE / "world_replay_1444.gd", driver)
    (folder / "override.cfg").write_text(
        f'[autoload]\nAstraTest="*{driver.as_posix()}"\n', encoding="utf-8"
    )
    with gzip.open(TAPES / f"{code}-input.json.gz", "rb") as source:
        (folder / "input.json").write_bytes(source.read())
    app, data, temp = (folder / x for x in ("app", "data", "temp"))
    for directory in (app, data, temp):
        directory.mkdir()
    env = dict(os.environ, APPDATA=str(app), LOCALAPPDATA=str(app), TEMP=str(temp), TMP=str(temp))
    args = [
        str(folder / "Odlozene-spisy.exe"), "--audio-driver", "WASAPI", "--log-file",
        str(folder / "engine.log"), "--", f"--data-dir={data.as_posix()}",
        f"--out={folder.as_posix()}", f"--solve={code}", "--frametimes-only",
    ]
    if controlled_weather:
        args.append("--controlled-weather")
    log = folder / "run.log"
    with log.open("wb") as stream:
        subprocess.run(args, cwd=folder, env=env, stdout=stream, stderr=subprocess.STDOUT,
                       timeout=360, check=True)
    message = log.read_text(encoding="utf-8-sig", errors="replace")
    if (f"FINISH {code} " not in message or "panels 1" not in message
            or "(1920.0, 1080.0) scale 1.0 preset 2" not in message or "ERROR:" in message):
        raise RuntimeError(f"Incomplete replay or incorrect graphics settings. See {log}")
    return measured_frames(folder / "samples.csv", hospital=code == MAPS["hospital"])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("build", type=Path, help="directory with the extracted EXE and PCK")
    parser.add_argument("output", type=Path, help="new directory for test profiles, logs and results")
    parser.add_argument("--map", choices=MAPS, help="run a single route")
    parser.add_argument("--controlled-weather", action="store_true",
                        help="use the same storm and atmosphere countdowns as the 0.14.4.6 A/B runs")
    args = parser.parse_args()
    build = args.build.resolve()
    output = args.output.resolve()
    selected = {args.map: MAPS[args.map]} if args.map else MAPS
    required = [build / "Odlozene-spisy.exe", build / "Odlozene-spisy.pck",
                *[TAPES / f"{code}-input.json.gz" for code in selected.values()]]
    for file in required:
        if not file.is_file():
            parser.error(f"Missing {file}")
    output.mkdir(parents=True, exist_ok=False)
    results = {}
    for location, code in selected.items():
        results[location] = play(output / location, build, code, args.controlled_weather)
        print(location, results[location], flush=True)
        (output / "results.json").write_text(json.dumps(results, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
