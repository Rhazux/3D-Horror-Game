"""Produce a private inventory from the source checkout and actual PCK import descriptors.
This is a technical cross-reference, not a licence determination or a public upload.
"""
import argparse
from collections import Counter
import csv
import hashlib
import json
from pathlib import Path
import re
from check import HERE, REVIEW, check_templates, inspect_pck, require, validate

ROOT = HERE.parents[1]
SRC = ROOT / "src"
PRIOR = ROOT / "docs/atlas-0.18/data/provenance.csv"
SPECIAL = {
    "assets/ui/pressed_cork.webp": "Project | assets-raw/graphics/desk_cork.gd | procedural",
    "assets/ui/skin_plates.png": "Project | src/tests/kit_plates.tscn | 30 renders and underlying models",
}
DETAILS = [
    ("MakeHuman", "MakeHuman Team + Mindfront", "CC0 1.0", "assets-raw/blender/field_hand.md"),
    ("Poly Haven", "Poly Haven", "CC0 1.0", "docs/distribution/THIRD_PARTY.txt"),
    ("Audio group", "Multiple authors", "Mixed, verify by clip", "tools/SOUND-SOURCES.md"),
    ("OpenAI", "Fictional faces", "Owner review needed", "assets-raw/blender/unit16/NightDesk.md"),
    ("OFL · Liberation", "Google + Red Hat", "SIL OFL 1.1", "Licence/Liberation-2-OFL.txt"),
    ("OFL · Anton", "Anton authors", "SIL OFL 1.1", "Licence/Anton-OFL.txt"),
    ("OFL · Crimson", "Crimson Text authors", "SIL OFL 1.1", "Licence/CrimsonText-OFL.txt"),
    ("GUST ·", "GUST e-foundry", "GUST Font License", "Licence/TeXGyreCursor-GUST.txt"),
    ("Liberation 1", "Oracle and affiliates", "GPL-2.0 with font exception", "Licence/Liberation-1-LICENSE.txt"),
    ("CHECK ·", "Unknown", "Unresolved", "docs/atlas-0.18/puvod.md"),
    ("Procedural", "Project", "Confirm owner rights", "assets-raw/graphics/generate_ui.py"),
    ("Godot capture", "Project", "Review underlying assets", "tools/latency/field_018/prints.gd"),
    ("Windows capture", "Project", "Review underlying assets", "docs/atlas-0.18/puvod.md"),
]


def rights(group):
    for prefix, owner, licence, source in DETAILS:
        if group.startswith(prefix):
            return owner, licence, source
    return "To verify", "To verify", group


def index_pck(folder):
    imports = {}
    def visit(path, entry):
        if path.endswith(".import"):
            text = bytes(entry).decode("utf-8")
            imports[path.removesuffix(".import")] = sorted(set(re.findall(
                r'"res://(\.godot/imported/[^"]+)"', text)))
    entries = inspect_pck((folder / "Odlozene-spisy.pck").read_bytes(), visit)
    return entries, imports


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("candidate", type=Path)
    parser.add_argument("r5", type=Path)
    parser.add_argument("output", type=Path, help="New private folder outside repository and distributions")
    parser.add_argument("--marketing", type=Path, help="Optional clean directory of marketing deliverables")
    args = parser.parse_args()
    output = args.output.resolve()
    require(not any(output.is_relative_to(x.resolve()) for x in
                    [ROOT, args.candidate, args.r5] + ([args.marketing] if args.marketing else [])), "Private folder required")
    app, depot, files = [(HERE / name).read_text(encoding="utf-8") for name in
                         ("app_build.vdf", "depot_build.vdf", "files.txt")]
    expected = files.splitlines()
    check_templates(app, depot, expected)
    record = validate(args.candidate, expected)
    entries, imports = index_pck(args.candidate)
    require(entries == record["pck_entries"], "Candidate changed while reading")
    original_paths, original_imports = index_pck(args.r5)
    original_hash = hashlib.sha256((args.r5 / "Odlozene-spisy.pck").read_bytes()).hexdigest()
    reference = json.loads((ROOT / "docs/atlas-0.18/data/windows-r5.json").read_text(encoding="utf-8"))
    require(original_hash == reference["files"]["Odlozene-spisy.pck"], "Wrong baseline")
    with PRIOR.open(encoding="utf-8-sig", newline="") as stream:
        old = {r["asset"].removeprefix("src/"): r for r in csv.DictReader(stream)}
    unresolved = [k for k, row in old.items() if row["source_group"].startswith("CHECK ·")]
    require(sorted(Path(k).name for k in unresolved) == sorted(REVIEW[:-1]), "Baseline watch list mismatch")
    sources = {p.relative_to(SRC).as_posix():p for p in (SRC / "assets").rglob("*")
               if p.is_file() and p.suffix not in {".import", ".uid"}}
    catalog = []
    summary = Counter()
    watch = {}
    known_digests = set()
    for name in sorted(set(old) | set(sources)):
        previous = old.get(name, {})
        digest = hashlib.sha256(sources[name].read_bytes()).hexdigest() if name in sources else ""
        state = ("removed" if not digest else "new" if not previous else
                 "unchanged" if digest == previous["sha256"] else "modified")
        summary[state] += 1
        group = SPECIAL.get(name, previous.get("source_group", "New source") if state == "unchanged"
                            else "Verify change | " + previous.get("source_group", "New source"))
        ids = sorted({p for p in [name, name+".import", name+".remap", *imports.get(name, [])] if p in entries})
        owner, licence, ref = rights(group)
        if name.startswith("assets/ap2/"):
            group = "AP-2 temporary voice audition"
            owner, licence, ref = "Production review", "Private QA only", "docs/steam-019/rights.md"
        catalog.append([name, digest, state, previous.get("sha256",""), group, owner, licence, ref,
                        " | ".join(ids), " | ".join(entries[p] for p in ids)])
        summary["linked" if ids else "no_direct_link"] += 1
        if name in unresolved or name.endswith("unit16/directory.png"):
            original = sorted({p for p in [name, name+".import", *original_imports.get(name, [])] if p in original_paths})
            watch[name] = {"r5":len(original),"candidate":len(ids),"source":state}
            if name in unresolved:
                known_digests.add(previous["sha256"])
                known_digests.update(original_paths[p] for p in original)
    duplicates = [path for path,h in entries.items() if h in known_digests]
    summary["duplicated_unresolved_payloads"] = len(duplicates)
    summary["candidate_pck_entries"] = len(entries)
    summary["r5_pck_entries"] = len(original_paths)
    summary["baseline_sources"] = len(old)
    summary["candidate_sources"] = len(sources)
    summary["distributed_files"] = len(record["files"])
    media = {}
    if args.marketing:
        for path in args.marketing.rglob("*"):
            if path.is_file() and not path.is_symlink() and path.resolve().is_relative_to(args.marketing.resolve()):
                h = hashlib.sha256()
                with path.open("rb") as stream:
                    for block in iter(lambda: stream.read(1024 * 1024), b""):
                        h.update(block)
                media[path.relative_to(args.marketing).as_posix()] = h.hexdigest()
    output.mkdir(parents=True, exist_ok=False)
    with (output / "source_register.csv").open("x", encoding="utf-8-sig", newline="") as handle:
        writer = csv.writer(handle)
        writer.writerow(["asset","sha256","vs_018","sha256_018","group","owner_or_review","licence_to_check",
                         "reference","pck_paths","pck_sha256"])
        writer.writerows(catalog)
    data = {"r5_pck":original_hash,"candidate_pck":record["files"]["Odlozene-spisy.pck"],
            "summary":dict(summary),"watch":watch,"direct_reuse":duplicates,
            "new_graphics":{p:len([k for k in imports.get(p,[]) if k in entries]) for p in SPECIAL},
            "marketing_files":len(media) if args.marketing else None}
    (output / "summary.json").write_text(json.dumps(data,indent=2)+"\n", encoding="utf-8")
    (output / "private.json").write_text(json.dumps({**record, "media":media},indent=2)+"\n", encoding="utf-8")
    print(summary, data["new_graphics"], data["candidate_pck"])
    if duplicates or any(watch[x]["candidate"] for x in unresolved):
        print("HOLD - unresolved graphics appear directly in this package")


if __name__ == "__main__":
    main()
