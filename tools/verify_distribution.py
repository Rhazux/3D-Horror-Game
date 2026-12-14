"""Verify the active release without interpreting historical links as current."""
from pathlib import Path
import argparse
import copy
import hashlib
import json
import re
import subprocess
import zipfile

ROOT = Path(__file__).resolve().parents[1]
DIST = "https://codeload.github.com/Rhazux/3D-Horror-Game/zip/"
RAW = "https://raw.githubusercontent.com/Rhazux/3D-Horror-Game/"
ENTRY = ["README.md", "wiki/README.md", "ASTRA-START-HERE.md", "OPUS-START-HERE.md"]


def require(condition, label):
    if not condition:
        raise ValueError(label)


def checksum(file):
    with file.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT, text=True).strip()


def validate(man, texts, actual):
    m = man["windows"]
    build = m["build"]
    for sha in [m["source"], m["rev"], man["atlas"]["rev"]]:
        require(re.fullmatch("[a-f0-9]{40}", sha), "commit")
    require(m["url"] == DIST + m["rev"], "Windows URL")
    require(man["atlas"]["url"] == DIST + man["atlas"]["rev"], "atlas URL")
    require(m["template"] == m["files"]["Odlozene-spisy.exe"], "template")
    require({"START_HERE.txt", "LICENSE.txt", "Odlozene-spisy.exe",
             "Odlozene-spisy.pck"} <= m["files"].keys(), "missing files")
    require(actual == m["files"], "distribution checksums")
    for path in ENTRY:
        header = texts[path].split("<!-- history -->", 1)[0].split("\n## Historie", 1)[0]
        require(build in header[:520], path + " version")
        urls = re.findall(r"https://codeload.github.com/[^)\s>]+", header)
        require(urls and urls[0] == m["url"], path + " download")
        require(set(urls) <= {m["url"], man["atlas"]["url"]}, path + " ambiguous")
    top = texts["README.md"].split("<!-- history -->", 1)[0]
    require(man["atlas"]["url"] in top, "atlas link")
    for movie in ("adresy04.mp4", "pripad04.mp4"):
        require(RAW + man["atlas"]["rev"] + "/" + movie in top, movie)
    require(m["source"] in top, "game revision")
    app = texts["src/project.godot"]
    fields = dict(re.findall(r'^config/(\w+)="([^"]+)"', app, re.M))
    require(fields["version"] + " " + fields["build_id"] == build, "project.godot")
    require(fields["custom_user_dir_name"] == "Odlozene-spisy", "saved profiles")
    require(build in texts["docs/distribution/START_HERE.txt"], "player guide")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("windows", type=Path, help="Unpacked folder or GitHub zip")
    parser.add_argument("--self-test", action="store_true")
    args = parser.parse_args()
    man = json.loads((ROOT / "CURRENT.json").read_text("utf8"))
    m = man["windows"]
    atlas = ROOT / man["atlas"]["path"]
    require(atlas.resolve().is_relative_to(ROOT / "docs"), "atlas path")
    require(m == json.loads((atlas/"data/windows.json").read_text("utf8")), "atlas")
    texts = {name: (ROOT/name).read_text("utf-8-sig")
             for name in ENTRY + ["src/project.godot", "docs/distribution/START_HERE.txt"]}
    p = args.windows
    if p.is_file():
        with zipfile.ZipFile(p) as z:
            require(z.testzip() is None, "CRC")
            rows = [e for e in z.infolist() if not e.is_dir()]
            actual = {e.filename.split("/", 1)[1]: hashlib.sha256(z.read(e)).hexdigest()
                      for e in rows}
            require(len(rows) == len(actual), "duplicate names")
        if checksum(p) != m["sha256"]:
            print("ZIP metadata changed. Checking uncompressed bytes.")
    else:
        actual = {f.relative_to(p).as_posix(): checksum(f)
                  for f in p.rglob("*") if f.is_file()}
    validate(man, texts, actual)
    guide = (ROOT / "docs/distribution/START_HERE.txt").read_bytes()
    require(any(hashlib.sha256(candidate).hexdigest() == m["files"]["START_HERE.txt"]
                for candidate in (guide, guide.replace(b"\r\n", b"\n"))), "readme bytes")
    for photo in json.loads((atlas / "data/index.json").read_text("utf8")):
        for name in photo[2:4]:
            if name:
                require((atlas/name).is_file() and (atlas/name).resolve().is_relative_to(atlas),
                        name)
    for name in ("index.html", "entries.js", "atlas.js", "adresy04.mp4", "pripad04.mp4"):
        require((atlas/name).stat().st_size > 200, name)
    if (ROOT / ".git").exists():
        require(git("rev-parse", m["source"] + ":src") == m["source_tree"], "src tree")
        # The editor's physics fixture lives under tests/*, excluded by this preset.
        test = "src/tests/prop_test.gd"
        require('exclude_filter="tests/*,' in (ROOT / "src/export_presets.cfg").read_text("utf8"),
                "test included in export")
        changes = set(git("-c", "core.safecrlf=false", "diff", "--ignore-cr-at-eol",
                          "--name-only", m["source"], "--", "src").splitlines())
        require(not (changes - {test}), "modified game sources")
        if changes:
            digest = hashlib.sha256((ROOT / test).read_bytes().replace(b"\r\n", b"\n")).hexdigest()
            require(digest == man["test_only"][test], "unrecognized fixture")
            print("Documented editor-only change", test, digest)
        require(not git("ls-files", "-o", "--exclude-standard", "--", "src"),
                "untracked game sources")
    print("PASS", m["build"], m["source"], len(actual), "files")
    if args.self_test:
        for mode in ("version", "link", "missing", "content", "history"):
            a, b, d = copy.deepcopy(man), texts.copy(), actual.copy()
            if mode == "version":
                b["src/project.godot"] = b["src/project.godot"].replace("config/version=\"", "config/version=\"0")
            if mode == "link":
                b["README.md"] = b["README.md"].replace(m["url"], DIST + "0"*40, 1)
            if mode == "missing":
                del d["Odlozene-spisy.pck"]
            if mode == "content":
                d["Odlozene-spisy.exe"] = "0"*64
            if mode == "history":
                b["README.md"] += "\n<!-- history -->\n" + DIST + "0"*40
            try:
                validate(a, b, d)
            except ValueError as exc:
                if mode == "history":
                    raise
                print("Correctly rejected", mode, exc)
            else:
                require(mode == "history", "false positive " + mode)
                print("Retained historical link")


if __name__ == "__main__":
    main()
