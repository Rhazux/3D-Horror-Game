"""Frozen replay across R5 Windows and a working copy. Outputs never contain answer text."""
import argparse
from collections import Counter
import csv
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import json
import os
from pathlib import Path
import re
import subprocess
import time

ROOT = Path(__file__).resolve().parents[3]
ATLAS = ROOT / "docs/atlas-0.18/data"
FIXTURE = ROOT / "src/tests/fixtures/nc_v1_codes.json"
REGRESSIONS = """N215-AF7BQ-A N223-AD5JS-A N114-AFU7S-A N124-AFVGA-A N214-AFUXF-A
N224-AFVGE-A N314-AFU72-A N324-AFVGJ-A N414-AFU76-A N424-AFUXQ-A""".split()
FROZEN = {"refZ.log": "51c3dd27ed804fea2e2aef0770b9325fad874a8d60d50a18ac7afe7b1261678e",
          "samplesZ.log": "3b4eb3c1df34beb4848da8c160dead356c89fbdf6f771d58d8f555d800cb0646"}


def require(ok, message):
    if not ok:
        raise ValueError(message)


def digest(p):
    return sha256(p.read_bytes()).hexdigest()


def read_inputs(old):
    for name, signature in FROZEN.items():
        require(digest(old / name) == signature, f"Wrong frozen fixture: {name}")
    v1 = json.loads(FIXTURE.read_text(encoding="utf-8-sig"))
    baseline_rows = [line.split() for line in (old / "refZ.log").read_text(encoding="utf-8").splitlines()
                     if line.startswith("N")]
    baseline = dict(baseline_rows)
    require(len(baseline) == len(baseline_rows), "Repeated historical code")
    codes = [json.loads(line[4:])["code"] for line in (old / "samplesZ.log").read_text(
        encoding="utf-8").splitlines() if line.startswith("ROW ")]
    sets = {"1": sorted(v1), "5": sorted(set(codes))}
    for v in "234":
        sets[v] = sorted(k for k in baseline if k[3] == v)
    sizes = {k: len(v) for k, v in sets.items()}
    require(sizes == dict(zip("12345", [262, 160, 160, 10100, 10400])), str(sizes))
    for version, items in sets.items():
        require(all(re.fullmatch(r"N[1-4][1-4][1-5]-[A-Z0-9]{5}-[A-Z0-9]", code) and
                    code[3] == version for code in items), "Fixture code format")
    reports = {}
    for suffix in ("", "03", "04"):
        with (ATLAS / f"cases{suffix}.csv").open(encoding="utf-8-sig", newline="") as stream:
            rows = list(csv.DictReader(stream))
        group = {r["code"]: int(r["claims"]) for r in rows}
        require(len(group) == len(rows) == 55 and sum(group.values()) == 150, "Report cardinality")
        require(not reports or reports == group, "Original report identifiers changed")
        reports = group
    return sets, v1, baseline, reports


def launch(name, executable, folder, requests, smoke, pack=None):
    target = folder / name
    for sub in ("app", "local", "tmp", "data"):
        (target / sub).mkdir(parents=True)
    env = dict(os.environ, APPDATA=str(target / "app"), LOCALAPPDATA=str(target / "local"),
               TEMP=str(target / "tmp"), TMP=str(target / "tmp"))
    (target / "data/requests.json").write_text(json.dumps(requests), encoding="utf-8")
    option = ["--path", ROOT / "src"] if name == "current" else []
    if pack is not None:
        option = ["--main-pack", pack]
    cmd = [executable, "--headless", *option, "--log-file", target / "engine.log",
           "--script", Path(__file__).resolve().with_suffix(".gd"), "--", "--data-dir="+(target / "data").as_posix()]
    start = time.monotonic()
    with (target / "run.log").open("wb") as stream:
        result = subprocess.run(cmd, env=env, cwd=target, stdout=stream, stderr=subprocess.STDOUT,
                                timeout=45 if smoke else 1200, creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
    log = (target / "run.log").read_text(encoding="utf-8", errors="replace")
    check = (target / "engine.log").read_text(encoding="utf-8", errors="replace")
    print(name, result.returncode, "seconds", round(time.monotonic()-start,1), log[:140], check[-150:], flush=True)
    require(result.returncode == 0 and "ERROR:" not in log + check and
            f"LEGACY_PASS {len(requests)}" in log + check, "Engine failure. Review private logs.")
    rows = [json.loads(line) for line in (target / "data/checks.jsonl").read_text(encoding="utf-8").splitlines()]
    require([r["code"] for r in rows] == list(requests), "Unexpected output order")
    return {r["code"]: r for r in rows}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("godot", type=Path)
    parser.add_argument("r5", type=Path)
    parser.add_argument("originals", type=Path, help="Local QA018 frozen logs")
    parser.add_argument("output", type=Path, help="NEW private output folder outside project")
    parser.add_argument("--smoke", action="store_true")
    parser.add_argument("--main-pack", action="store_true", required=True, help="Run the frozen R5 bytecode through Godot 4.7.2")
    parser.add_argument("--parallel", action="store_true")
    args = parser.parse_args()
    godot = args.godot.resolve(strict=True)
    directory = args.r5.resolve(strict=True)
    r5 = directory / "Odlozene-spisy.exe"
    reference = json.loads((ATLAS / "windows-r5.json").read_text(encoding="utf-8"))["files"]
    require(all(reference[p.name] == digest(p) for p in (r5, r5.with_suffix(".pck"))), "R5 mismatch")
    sets, v1, historical, reports = read_inputs(args.originals)
    requests = {k: True for k in [*REGRESSIONS, *reports]}
    for codes in sets.values():
        for code in (codes[:2] if args.smoke else codes):
            requests.setdefault(code, False)
    output = args.output.resolve()
    require(not output.is_relative_to(ROOT) and not output.is_relative_to(directory), "Use private storage")
    output.mkdir(parents=True, exist_ok=False)
    print("Original rows", {k: len(v) for k,v in sets.items()}, len(requests), "unique requests", flush=True)
    with ThreadPoolExecutor(max_workers=2 if args.parallel else 1) as pool:
        a, b = [pool.submit(launch, name, exe, output, requests, args.smoke,
                            r5.with_suffix(".pck") if name == "r5" else None)
                for name, exe in [("r5",godot),("current",godot)]]
        original, candidate = a.result(), b.result()
    changed = [k for k in requests if original[k] != candidate[k]]
    invalid = [k for k in requests if not original[k]["valid_case"] or not candidate[k]["valid_case"]]
    historical_diff = [k for k in requests if k in historical and historical[k] != original[k]["sha256"]]
    v1_diff = [k for k in requests if k in v1 and v1[k] != original[k]["v1"]]
    grades = [k for k in requests if requests[k] and (not original[k].get("valid") or
              original[k]["valid"] != original[k]["claims"] or original[k]["valid"] != reports.get(k,original[k]["valid"]))]
    print("invalid", invalid[:5], "changed", changed[:5], "historical", historical_diff[:5],
          "v1", v1_diff[:5], "grading", grades[:10], flush=True)
    require(not any([invalid, changed, historical_diff, v1_diff, grades]), "Compatibility mismatch")
    if args.smoke:
        return
    frozen = output / "baseline.tsv"
    with frozen.open("x", encoding="utf-8", newline="\n") as out:
        for code in sorted(requests):
            out.write(code + "\t" + original[code]["sha256"] + "\t" + original[code].get("grade", "-") + "\n")
    summary = {"r5_runtime": "godot --main-pack", "fixtures": FROZEN, "sha256_baseline_tsv": digest(frozen), "requests": len(requests),
               "original_codes": {k: len(v) for k,v in sets.items()},
               "regression_claims": {k: original[k]["valid"] for k in REGRESSIONS},
               "report_versions": dict(Counter(k[3] for k in reports)),
               "report_count":len(reports), "report_claims": sum(original[k]["valid"] for k in reports),
               "r5_exe": digest(r5), "r5_pck": digest(r5.with_suffix(".pck")), "changed":len(changed),
               "invalid":len(invalid), "historical_diff":len(historical_diff), "v1_diff":len(v1_diff)}
    (output / "summary.json").write_text(json.dumps(summary, indent=2)+"\n", encoding="utf-8")
    print("PASS", summary)


if __name__ == "__main__":
    main()
