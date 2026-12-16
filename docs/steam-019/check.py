"""Offline distribution check. No Steam client, SDK, credentials or uploads."""
import argparse
import hashlib
import json
from pathlib import Path, PurePosixPath
import re
import stat
import struct
import sys

HERE = Path(__file__).resolve().parent
REVIEW = ("county_survey.svg field_grips.png camera.png lift_tape.png print.png rail.png "
          "sample.png torch.png tray_stock.png tweezers.png office_cork.jpg "
          "sorting_pigeonholes.jpg workstation_ls3.png unit16/directory.png").split()


def require(test, reason):
    if not test:
        raise ValueError(reason)


def mismatch(expected, actual, label):
    diff = expected ^ actual
    require(not diff, f"{label} differs: {sorted(diff)}")


def tokens(s):
    # This intentionally accepts only the tiny subset used by the templates.
    expr = r'"[^"\r\n]*"|[{}]'
    require(not re.sub(expr, "", s).strip(), "Unknown directive")
    return re.findall(expr, s)


def check_templates(app, depot, names):
    require(tokens(app) == tokens(r'''"AppBuild"
{
    "AppID" "OWNER_APP_ID"
    "Desc" "Shelved Files | Field 01 | local mapping"
    "Preview" "1"
    "ContentRoot" "..\content"
    "BuildOutput" "..\output"
    "Depots"
    {
        "OWNER_DEPOT_ID" "depot_build.vdf"
    }
}'''), "Local preview template changed")
    parts = ['"DepotBuild" { "DepotID" "OWNER_DEPOT_ID"']
    for name in names:
        require(re.fullmatch(r"(?:Licence/)?[A-Za-z0-9_-]+(?:\.[0-9]+)?\.(txt|patch|exe|pck)", name),
                "Unapproved path in list")
        target = PurePosixPath(name).parent.as_posix()
        local = name.replace("/", "\\")
        parts.append(f'"FileMapping" {{ "LocalPath" "{local}" "DepotPath" "{target}" "Recursive" "0" }}')
    require(tokens(depot) == tokens("\n".join(parts) + "}"), "Depot paths or directives changed")
    require(len({x.lower() for x in names}) == len(names), "Repeated file in allowlist")


def inspect_pck(data, visit=None):
    require(data[:4] == b"GDPC" and struct.unpack_from("<I", data, 8)[0] == 4, "Expected Godot 4 PCK")
    base, directory = struct.unpack_from("<QQ", data, 24)
    count, = struct.unpack_from("<I", data, directory)
    require(0 < count <= 100000 and 40 <= base < directory < len(data), "Unexpected PCK layout")
    cursor = directory + 4
    records = {}
    for _ in range(count):
        size, = struct.unpack_from("<I", data, cursor)
        cursor += 4
        require(0 < size <= 4096, "Invalid PCK path length")
        path = data[cursor:cursor + size].rstrip(b"\0").decode().removeprefix("res://")
        cursor += size
        offset, length, checksum, flags = struct.unpack_from("<QQ16sI", data, cursor)
        cursor += 36
        start = base + offset
        require(path and "\\" not in path and ":" not in path and not path.startswith("/")
                and ".." not in path.split("/") and "\0" not in path, "Invalid PCK path")
        require(path not in records and not flags and start + length <= directory, "Invalid PCK entry")
        entry = memoryview(data)[start:start + length]
        # Verify the engine's internal checksum as well as recording SHA-256.
        require(hashlib.md5(entry, usedforsecurity=False).digest() == checksum, f"PCK checksum: {path}")
        records[path] = hashlib.sha256(entry).hexdigest()
        if visit is not None:
            visit(path, entry)
    blocked = [p for p in records if re.search(
        r"(^|/)(tests?|tools|qa|\.git|\.env|profiles?|saves?|logs?|steam_appid\.txt|override\.cfg)(/|\.|$)"
        r"|\.(zip|7z|pdb|pem|key|log|bak)$", p.lower())]
    require(not blocked, f"Developer or private paths in PCK: {blocked[:5]}")
    return records


def validate(root, expected):
    def plain(p):
        flags = getattr(p.lstat(), "st_file_attributes", 0)
        require(not p.is_symlink() and not flags & stat.FILE_ATTRIBUTE_REPARSE_POINT, "Link or junction")
    plain(root)
    require(root.is_dir(), "Provide an unpacked build folder")
    files = {}
    for item in root.rglob("*"):
        plain(item)
        name = item.relative_to(root).as_posix()
        if item.is_dir():
            require(name == "Licence", "Unexpected directory")
            continue
        require(item.is_file() and item.stat().st_size, "Empty or non-file entry")
        files[name] = item
    mismatch(set(expected), set(files), "Directory")
    result = {}
    for name, item in sorted(files.items()):
        blob = item.read_bytes()
        if name == "Odlozene-spisy.exe":
            offset, = struct.unpack_from("<I", blob, 60)
            require(blob[:2] == b"MZ" and blob[offset:offset+6] == b"PE\x00\x00\x64\x86",
                    "Windows x64 PE expected")
        if name == "Odlozene-spisy.pck":
            entries = inspect_pck(blob)
        result[name] = hashlib.sha256(blob).hexdigest()
    matches = {n: sorted(p for p in entries if re.search(
        r"(?:^|/)" + re.escape(n) + r"(?:$|\.import$|\.remap$|-[a-f0-9]{32}\.)", p)) for n in REVIEW}
    return {"files": result, "watch_paths": matches, "pck_entries": entries}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path)
    parser.add_argument("--reference", type=Path, help="Compare 'files' against an independent manifest")
    parser.add_argument("--manifest", type=Path, help="Save a private NEW JSON file outside the build")
    parser.add_argument("--self-test", action="store_true")
    args = parser.parse_args()
    app, depot, raw = [(HERE / name).read_text(encoding="utf-8") for name in
                       ("app_build.vdf", "depot_build.vdf", "files.txt")]
    expected = raw.splitlines()
    check_templates(app, depot, expected)
    if args.self_test:
        for a, d in [(app.replace('"1"', '"0"'), depot), (app + '"SetLive" "default"', depot),
                     (app.replace("OWNER_APP_ID", "0"), depot), (app, depot.replace("Licence", "..")),
                     (app, depot.replace("LICENSE.txt", "*")), (app, depot.replace('"0"', '"1"'))]:
            try:
                check_templates(a, d, expected)
            except ValueError:
                continue
            raise ValueError("Unsafe mapping accepted")
        print("PASS 6 invalid template variants rejected")
    report = validate(args.folder, expected)
    files = report["files"]
    if args.reference:
        reference = json.loads(args.reference.read_text(encoding="utf-8-sig"))["files"]
        mismatch(set(reference), set(files), "Reference")
        require(all(reference[p].lower() == h for p, h in files.items()), "SHA-256 mismatch")
        print("PASS independent folder hashes")
    if args.manifest:
        target = args.manifest.resolve()
        require(target.suffix.lower() == ".json" and not target.is_relative_to(args.folder.resolve()),
                "Write private metadata outside the build")
        with target.open("x", encoding="utf-8") as handle:
            json.dump(report, handle, ensure_ascii=False, indent=2)
            handle.write("\n")
    print(f"PASS offline only | {len(files)} mapped files | Windows x64 | {len(report['pck_entries'])} PCK entries")
    print("PCK SHA-256", files["Odlozene-spisy.pck"])
    print("Review by filename (derivatives still require manual review):",
          ", ".join(n for n, hits in report["watch_paths"].items() if hits) or "no direct hits")
    print("BLOCKED Steam upload | placeholder IDs | no client, SDK, entitlement or rights check")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, KeyError, OSError, struct.error) as error:
        sys.exit(f"FAIL {error}")
