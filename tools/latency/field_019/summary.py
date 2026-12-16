"""Aggregate immutable Field 01 QA logs. Outputs contain no codes, names, run IDs or solutions.

python -B tools/latency/field_019/summary.py PATH_TO_QA --private-zip PATH_TO_QA/results.zip
python -B tools/latency/field_019/summary.py PATH_TO_QA/results.zip --check docs/atlas-0.19/investigation.json
python -B tools/latency/field_019/summary.py PATH_TO_QA/results02.zip --field02 --check docs/atlas-0.19/investigation02.json
"""
import argparse
from collections import Counter
import hashlib
import json
from math import ceil, isfinite
from pathlib import Path
import re
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[3]
MAPS = ("St. Anne’s Hospital", "Greywick Picture House", "North Quay Sorting Office", "Blackthorn Chapel")
LEVELS = ("Beginner", "Investigator", "Specialist", "Expert")
MODES = ("base", "consult", "restart")
NEG = {
    "empty": ["Bez odpovědi", "Bez odpovědi"],
    "weak": ["Správně, chybí opora"] * 2,
    "wrong": ["Chybný závěr", "Správně doloženo"],
}
OK = "Správně doloženo"
CODE = re.compile(r"N([1-4])([1-4])6-[A-Z0-9]{5}-[A-Z0-9]")
CANDIDATES = (("0.19-dev Field 01", "76f373b4"), ("0.19-dev Field 02", "1f3ac852"))
FIELD02 = {
    "exe": "e2c48fe71eea0350ce56ac6816978121aa4f06516c791a4b08dc11e32e348530",
    "pck": "b05fe9f2a22a9ae27cdc2b6a502fbd1829c7c0a0c96d8937770985f9293b004f",
    "driver": "9762e628e31b3ec82be149b91d9b9279920ea70e79e45677bf5e7f37e2132ed3",
}
FIELD_PROOF = {"blood", "chain", "clock", "witness"}
TRAILS = {"press", "counter", "duplicate", "overnight"}
CLAIMS = {"who", "item", "place", "window", "sync"}


def require(condition, reason):
    if not condition:
        raise ValueError(reason)


def canonical_files(field02):
    for batch in range(8):
        for name in ("batch.log", "verify.txt", "metric.json"):
            yield f"final{batch}/{name}"
    for i in range(48):
        for part in (["only"] if i < 32 else ["first", "second"]):
            for ext in ("json", "log"):
                yield f"matrix/{i}/{part}.{ext}"
    for test in NEG:
        yield f"invalid-{test}/run.log"
        if field02:
            yield f"invalid-{test}/metric.json"


def allowlist(field02):
    # Use distinct source and ZIP paths even when row formats match across candidates.
    paths = {}
    for key in canonical_files(field02):
        actual = key
        if field02:
            if key.startswith("final"):
                actual = "batch02/" + key
            else:
                actual = key.replace("matrix/", "matrix02/").replace("invalid-", "invalid02-")
        paths[key] = actual
    return paths


def check_build(root, files):
    # Audit the hardlinked exports at collection time. ZIP replay needs only the logs.
    dirs = {root / Path(name).parent for name in files}
    for ext in ("exe", "pck"):
        name = "Odlozene-spisy." + ext
        original = root / "field02" / name
        digest = hashlib.sha256()
        with original.open("rb") as binary:
            for block in iter(lambda: binary.read(1 << 20), b""):
                digest.update(block)
        require(digest.hexdigest() == FIELD02[ext], "Field 02 build mismatch")
        for d in dirs:
            require((d / name).samefile(original), "Different build in " + d.name)


def load(source, field02):
    files = list(allowlist(field02).values())
    if source.is_file():
        with zipfile.ZipFile(source) as z:
            require(sorted(z.namelist()) == sorted(files), "Unexpected private bundle contents")
            require(all(z.getinfo(n).file_size <= 2_000_000 for n in files), "Log too large")
            return {k:z.read(k) for k in files}
    records = {}
    for name in files:
        p = source / name
        require(p.is_file() and p.resolve().is_relative_to(source) and not p.is_symlink(),
                f"Missing or redirected {name}")
        require(p.stat().st_size <= 2_000_000, f"Unexpected size in {name}")
        records[name] = p.read_bytes()
    if field02:
        check_build(source, files)
    return records


def bundle(path, records, field02):
    path = path.resolve()
    require(not path.is_relative_to(ROOT) and path.suffix.lower() == ".zip", "Private ZIP only, outside project")
    with zipfile.ZipFile(path, "x", zipfile.ZIP_DEFLATED) as z:
        for name in allowlist(field02).values():
            info = zipfile.ZipInfo(name, date_time=(2026, 12, 16, 0, 0, 0))
            z.writestr(info, records[name], compress_type=zipfile.ZIP_DEFLATED, compresslevel=6)
    require(load(path, field02) == records, "Archive verification failed")


def cell(index):
    return f"{index // 4 + 1}.{index % 4 + 1}"


def codeslot(code):
    m = CODE.fullmatch(code)
    require(m, "Malformed case code")
    return (int(m[1])-1)*4 + int(m[2])-1


def timing(values):
    require(values and all(isfinite(x) and x >= 0 for x in values), "Invalid timing")
    items = sorted(values)
    return {f"p{p}": round(items[ceil(p*len(items)/100) - 1], 3) for p in (50, 95, 99, 100)}


def count_by(rows, k):
    return dict(sorted(Counter(str(row[k]) for row in rows).items()))


def generated(rows):
    return {"accepted":len(rows), "claims":sum(r["claims"] for r in rows),
            "layout_rejected":sum(r["invalid"] for r in rows),
            "rerolled":sum(r["attempt"]>0 for r in rows),
            "by_method":count_by(rows,"method"), "by_trail":count_by(rows,"trail"),
            "by_edge":count_by(rows,"edge"), "by_proof":count_by(rows,"proof"),
            "by_claim_count":count_by(rows,"claims"), "by_attempt":count_by(rows,"attempt"),
            "by_time_rule":count_by(rows,"time"), "moved":sum(r["split"] for r in rows),
            "generation_ms":timing([r["us"]/1000 for r in rows])}


def batches(data):
    groups = [[] for _ in range(16)]
    cases = {}
    metrics = []
    for i in range(8):
        folder = f"final{i}/"
        log = data[folder+"batch.log"]
        metric = json.loads(data[folder+"metric.json"])
        verify = data[folder+"verify.txt"].strip()
        require(metric["begin"] == i*1250 and metric["end"] == (i+1)*1250 and
                0 < metric["duration"] < 100000, folder+"incomplete measurement")
        require(log.rstrip().endswith("VALIDATED 1250") and verify == "Unique responses 1250" and
                not re.search(r"(?m)^(?:EMPTY|WARNING:|ERROR:|SCRIPT ERROR:|AREA |SUBMISSION )",log),
                folder+"unverified, interrupted or unexpected event")
        rows = [json.loads(line[4:]) for line in log.splitlines() if line.startswith("ROW ")]
        require(len(rows) == 1250, folder+"unexpected count")
        for index,r in enumerate(rows, metric["begin"]):
            place = f"batch {i}, row {index}"
            group = codeslot(r["code"])
            require(group == index % 16 and r["code"] not in cases,place+" duplicate or wrong cell")
            require(r["edge_total"] == len(r["areas"]) == 8 and set(r["areas"]) == set("VRSTLAXO"),
                    place+" missing sector")
            require(2 <= r["claims"] <= 5 and r["edge"] in {"notch","stripe","stud"},place+" invalid report")
            require(r["invalid"] == len(r["failures"]) == r["attempt"] and r["attempt"] in range(24)
                    and r["failures"] == [f"layout rejected: {a}" for a in range(r["attempt"])],
                    place+" unexpected selection or validation rejection")
            method, trail = r["proof"].split("/")
            require(method==r["method"] and method in FIELD_PROOF and trail in TRAILS,place+" unknown proof")
            # Whitelist public categorical values before building any aggregates.
            require(r["time"] in ("bounded","corrected","fixed") and type(r["split"]) is bool,
                    place+" unexpected public category")
            safe = {k:r[k] for k in ("claims","attempt","invalid","method","proof","edge","time","split","us")}
            safe["trail"] = trail
            cases[r["code"]] = safe
            groups[group].append(safe)
        metrics.append({"first_index":metric["begin"], "verified":1250,"seconds":round(metric["duration"],3)})
    require(all(len(g)==625 for g in groups), "Insufficient cases per group")
    result = generated(list(cases.values()))
    result.update({"candidate_attempts":len(cases)+result["layout_rejected"], "invalid_returned":0,
                   "bounded_choice":0, "data_replay_spot_checks":len(cases)//50, "independent_unique":len(cases),
                   "eight_sectors":len(cases), "by_cell":{cell(i):generated(rows) for i,rows in enumerate(groups)},
                   "batches":metrics})
    return cases,result


def report(log, label, prefix):
    require(not re.search(r"(?m)^(?:ERROR:|SCRIPT ERROR:|CASE FAIL)",log),label+" run error")
    archive = re.findall(r"(?m)^ARCHIVED FIELD KEYS (\d+)",log)
    require(len(archive)==1 and int(archive[0])>0,label+" missing archive check")
    markers = [line[len(prefix):] for line in log.splitlines() if line.startswith(prefix)]
    require(len(markers)==1,label+" result marker")
    result = json.loads(markers[0])
    rows = result["dimensions"]
    keys = [x["key"] for x in rows]
    require(set(keys)<=CLAIMS and len(set(keys))==len(keys) and "who" in keys and "item" in keys,
            label+" unexpected dimensions")
    require(result["score"]==[sum(x["state"]==OK for x in rows),len(keys)],label+" score mismatch")
    counts = re.findall(r"(?m)^ENGLISH \S+ result counts Evidence found: (\d+) of (\d+) · Attached: (\d+) · Questions answered: (\d+) of (\d+)",log)
    require(len(counts)==2 and counts[0]==counts[1],label+" archive presentation mismatch")
    found,total,attached,filled,asked = map(int,counts[0])
    require(found == total == len(result["evidence"]) and asked==len(keys)
            and filled==sum(bool(x["answer"]) for x in rows), label+" question totals")
    return result, {"matched_archive_fields":int(archive[0]),"found":found,"attached":attached,
                    "filled":filled,"claims":asked,"keys":keys}


def walks(data, cases):
    runs = []
    seen = set()
    for i in range(48):
        folder = f"matrix/{i}/"
        phases = ["only"] if i<32 else ["first","second"]
        mode = MODES[i//16]
        logs = []
        seconds = 0
        warnings = 0
        for phase in phases:
            stat = json.loads(data[folder+phase+".json"])
            log = data[folder+phase+".log"]
            require(stat["index"]==i and stat["phase"]==phase and stat["rc"]==0 and stat["ok"] is True
                    and stat["details"]==[] and 0<stat["seconds"]<3600,folder+" phase result")
            require(not re.search(r"(?m)^(?:ERROR:|SCRIPT ERROR:|CASE FAIL)",log),folder+" process error")
            if logs:
                require(code==stat["code"],folder+" code changed on restart")
            code=stat["code"]
            logs.append(log)
            seconds+=stat["seconds"]
            for msg in re.findall(r"(?m)^WARNING:[^\r\n]*",log):
                require(msg.strip()=="WARNING: Málo místa u zdi v R",folder+" new warning needs review")
                warnings+=1
        require(codeslot(code)==i%16 and code not in seen,folder+" duplicate or incorrect cell")
        seen.add(code)
        require(f"OFFICE DISPATCH {code} " in logs[0] and f"NOTE CHECKPOINT {code} " in logs[0],folder+" office/note")
        result,r = report(logs[-1],folder,"SOLVED ")
        require(result["code"]==code and result["mode"]=="standard" and result["metres"]>0
                and all(d["state"]==OK and d["source_ids"] for d in result["dimensions"]),folder+" unsupported report")
        if mode=="restart":
            token=code+" "+str(result["run_id"])+" "
            require("SHELVED "+token in logs[0] and "RESUMED "+token in logs[1] and "pinned note on reverse" in logs[1],
                    folder+" restart mismatch")
        if mode=="consult":
            require("AID OPTION 4 Optional service   /   Desk consultation" in logs[0] and
                    logs[0].count("AID RECEIPT ")==1 and
                    "AID RECEIPT "+str(result["run_id"])+" before 40.0 after 30.0 restored false" in logs[0],
                    folder+" consultation receipt")
        else:
            require(all("AID RECEIPT " not in log for log in logs),folder+" unexpected service")
        # A fixed introductory cinema case is independent of the frozen random draws.
        if code in cases:
            source = cases[code]
            require(source["claims"]==r["claims"],folder+" batch and walk dimension counts")
        else:
            require(code=="N216-AAAAA-A" and i==4,folder+" unexpected fixture")
            source = {"method":"witness","trail":"press","edge":"notch"}
        runs.append({**r,"method":source["method"],"trail":source["trail"],"edge":source["edge"],
                     "mode":mode,"seconds":seconds,"cell":cell(i%16),"warnings":warnings})
    require(len(seen)==48, "Matrix coverage")
    def summary(group):
        return {"solved":len(group),"claims":sum(r["claims"] for r in group),
                "dimensions":dict(sorted(Counter(k for r in group for k in r["keys"]).items())),
                "by_method":count_by(group,"method"),"by_trail":count_by(group,"trail"),
                "by_edge":count_by(group,"edge"),"by_mode":count_by(group,"mode"),
                "found":sum(r["found"] for r in group),"attachments":sum(r["attached"] for r in group),
                "matched_archive_fields":sum(r["matched_archive_fields"] for r in group),
                "warnings":sum(r["warnings"] for r in group),
                "driver_seconds":timing([r["seconds"] for r in group])}
    return {**summary(runs),"failed":0,"processes":64,"archived":48,"overlap_with_batch":len(seen & set(cases)),
            "by_cell":{cell(i):summary([r for r in runs if r["cell"]==cell(i)]) for i in range(16)},
            "runs_by_mode":{m:summary([r for r in runs if r["mode"]==m]) for m in MODES}}


def negative(data, field02):
    out={}
    for mode,states in NEG.items():
        log = data[f"invalid-{mode}/run.log"]
        result,r = report(log,mode,"NEGATIVE "+mode+" ")
        require(result["code"]=="N216-AAAAA-A" and r["keys"]==["who","item"]
                and [x["state"] for x in result["dimensions"]]==states,mode+" negative mismatch")
        out[mode]={"filled":r["filled"],"claims":r["claims"],"supported":result["score"][0],
                   "attached":r["attached"],"archive_reopened":True}
        if field02:
            info = json.loads(data[f"invalid-{mode}/metric.json"])
            require(info["mode"] == mode and info["rc"] == 0 and info["ok"] is True and
                    0 < info["seconds"] < 3600 and info["build"] == FIELD02,
                    mode+" negative process mismatch")
            out[mode].update(return_code=0, driver_seconds=round(info["seconds"], 3))
    return out


def aggregate(records, field02):
    version, revision = CANDIDATES[field02]
    data = {name:records[path].decode("utf-8-sig") for name,path in allowlist(field02).items()}
    cases, batch = batches(data)
    ids = {cell(i):{"address":MAPS[i//4],"level":LEVELS[i%4]} for i in range(16)}
    chain = "".join(name+"\t"+hashlib.sha256(records[name]).hexdigest()+"\n" for name in sorted(records))
    return {"candidate":version,"source_ref":revision,"input_count":len(records),
            **({"sha256":FIELD02} if field02 else {}),
            "input_sha256":hashlib.sha256(chain.encode()).hexdigest(),
            "cells":ids,"generation":batch,"walks":walks(data,cases),"negative":negative(data, field02)}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source",type=Path,help="Private QA019 directory or a private results.zip")
    parser.add_argument("--field02",action="store_true",help="Require Field 02 paths and process checks")
    parser.add_argument("--private-zip",type=Path,help="Create a new private ZIP of allowlisted logs")
    parser.add_argument("--output",type=Path,help="Create a new public JSON summary")
    parser.add_argument("--check",type=Path,help="Compare to an existing public JSON")
    args = parser.parse_args()
    records = load(args.source.resolve(strict=True), args.field02)
    summary = aggregate(records, args.field02)
    if args.check:
        require(summary==json.loads(args.check.read_text(encoding="utf-8")),"Summary mismatch")
    if args.private_zip:
        bundle(args.private_zip, records, args.field02)
    if args.output:
        with args.output.open("x",encoding="utf-8",newline="\n") as out:
            json.dump(summary,out,indent=2,ensure_ascii=False)
            out.write("\n")
    for section in ("generation","walks","negative"):
        print(section,{k:v for k,v in summary[section].items() if k not in ("by_cell","batches","runs_by_mode","by_proof")})


if __name__=="__main__":
    try:
        main()
    except (OSError, KeyError, ValueError, zipfile.BadZipFile) as exc:
        sys.exit(f"FAIL {exc}")
