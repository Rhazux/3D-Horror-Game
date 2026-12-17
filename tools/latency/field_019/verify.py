"""Offline release checks for Shelved Files 0.19-dev Field 06 (Python 3.11+).

Run from any directory. --self-test mutates copies in memory. --package verifies
the private ZIP itself. URL checks cover the advertised destination, not HTTP.
"""
import argparse
import copy
import hashlib
import json
import re
import stat
import subprocess
import sys
import zipfile
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parents[3]
ATLAS = ROOT / "docs/atlas-0.19"
VERSION, BUILD = "0.19-dev", "Field 06"
PUBLIC = "0.18-dev Ledger 05"
CODELOAD = "https://codeload.github.com/Rhazux/3D-Horror-Game/zip/"
PAGES = ("README.md", "wiki/README.md", "wiki/hra/navod-pro-hrace.md",
         "wiki/vyvoj/stav-0-19.md", "ASTRA-START-HERE.md", "OPUS-START-HERE.md",
         "docs/atlas-0.19/index.html", "docs/atlas-0.19/README.md")
PROJECT = "src/project.godot"
PRESETS = "src/export_presets.cfg"
OFFICE = "src/scripts/cases/records_office.gd"
EXE, PCK = "Odlozene-spisy.exe", "Odlozene-spisy.pck"
INTRO = "START_HERE.txt"


def require(condition, label):
    if not condition:
        raise ValueError(label)


def read(path):
    return (ROOT / path).read_text(encoding="utf-8-sig")


def git(*args):
    return subprocess.check_output(["git", "-C", str(ROOT), *args], text=True).strip()


def sha(stream):
    return hashlib.file_digest(stream, "sha256").hexdigest()


def check_name(name):
    require("\\" not in name and ":" not in name
            and all(part not in ("", ".", "..") for part in name.split("/")), "unsafe path " + name)


def check_manifest(manifest, archived):
    public = manifest["windows"]
    candidate = manifest["private_candidate"]
    for key in ("build", "source", "source_tree", "rev", "url", "files", "template"):
        require(public[key] == archived[key], "public identity mismatch: " + key)
    require(public["build"] == PUBLIC, "public version")
    require(re.fullmatch("[a-f0-9]{40}", public["rev"]) and
            public["url"] == CODELOAD + public["rev"], "public destination")
    require(not candidate.get("url"), "private candidate advertised as public")
    expected_id = "019-F06-" + candidate["source"][:8] + "-" + candidate["files"][PCK][:8]
    require(candidate["export_id"] == expected_id, "export identity")
    require("Field-06-" in candidate["archive_name"], "archive label")
    for field, value in (("build", VERSION + " " + BUILD), ("game_version", VERSION), ("build_id", BUILD)):
        require(candidate[field] == value, "candidate " + field)
    for record, tree, size in ((public, "source_tree", "size"), (candidate, "tree", "bytes")):
        require(re.fullmatch("[a-f0-9]{40}", record["source"]) and
                re.fullmatch("[a-f0-9]{40}", record[tree]), "source or tree SHA")
        require(re.fullmatch("[a-f0-9]{64}", record["sha256"]), "ZIP SHA-256")
        require(type(record[size]) is int and record[size] > 0, "ZIP bytes")
        files = record["files"]
        require({EXE, PCK, INTRO, "LICENSE.txt", "THIRD_PARTY.txt"} <= files.keys(), "required files")
        require(len({name.casefold() for name in files}) == len(files), "duplicate Windows paths")
        for name, digest in files.items():
            check_name(name)
            require(re.fullmatch("[a-f0-9]{64}", digest), "file SHA-256 " + name)
        require(files[EXE] == record["template"] == (public["template"] if record is public else manifest["high_h_trial"]["template"]), "unexpected Windows template")
    require(candidate["files"][PCK] != public["files"][PCK], "unchanged public PCK")


def check_trial(manifest):
    """Keep the original candidate binding intact. Only the extra H pair is supported."""
    base = manifest["field02_archive"]
    trial = manifest["high_h_trial"]
    for field in ("build", "game_version", "build_id", "edition", "save_schema", "account_version"):
        require(base[field] == trial[field], "trial " + field)
    require(not trial.get("url") and trial["variant"] == "High H", "trial distribution")
    require(trial["template"] == "04496d8b9526cf3c6183bb7613989072c15511db501eb6473b6efbbfcb2b69d4", "trial template")
    require(trial["files"][EXE] == trial["template"], "trial executable")
    require(trial["files"][PCK] == "5be38567e7b84729592dc55d751fa0d998bb734bf6eb92bf1a9b3c2369d926e0", "trial pack")
    require(re.fullmatch("[a-f0-9]{64}", trial["sha256"]) and trial["bytes"] > 0, "trial ZIP")
    require(re.fullmatch("[a-f0-9]{40}", trial["source"]) and
            re.fullmatch("[a-f0-9]{40}", trial["tree"]), "trial revision")
    patch = "field-opaque-weather.patch"
    require(set(trial["files"]) == set(base["files"]) | {"Licence/" + patch}, "trial file list")
    for path, digest in base["files"].items():
        if path not in (INTRO, EXE, PCK):
            require(trial["files"][path] == digest, "trial changed " + path)
    with (ROOT / "tools/engine" / patch).open("rb") as stream:
        require(trial["files"]["Licence/" + patch] == sha(stream), "trial patch")
    if (ROOT / ".git").exists():
        require(git("rev-parse", "--verify", base["source"] + ":src") == base["tree"], "R5 tree")
        require(git("diff", "--name-only", base["source"], trial["source"], "--", "src") ==
                "src/scripts/events/dread_atmosphere.gd", "trial scope")


def check_sources(candidate):
    if not (ROOT / ".git").exists():
        print("SKIP Git proof: no .git in this source copy")
        return
    source = candidate["source"]
    require(git("rev-parse", "--verify", source + ":src") == candidate["tree"], "candidate src tree")
    changed = git("-c", "core.safecrlf=false", "diff", "--no-ext-diff", "--name-only",
                  "--ignore-cr-at-eol", source, "--", "src")
    require(not changed, "changed src files: " + changed)
    extra = git("ls-files", "-o", "--exclude-standard", "--", "src")
    require(not extra, "untracked src files: " + extra)
    print("PASS candidate source tree", candidate["tree"])


def has_version(text, label):
    for token in (VERSION, BUILD):
        require(re.search(r"(?<![\w.-])" + re.escape(token) + r"(?![\w-]|\.\d)", text),
                f"{label} missing {token}")


def check_docs(texts, public):
    for path in PAGES:
        current = re.split(r"<!--\s*history\s*-->|^## Historie\b", texts[path], maxsplit=1, flags=re.M)[0]
        has_version(current, path)
    top = texts["README.md"].split("<!-- history -->", 1)[0].split("\n## Historie", 1)[0]
    top = re.sub(r"<!--.*?-->|^\x60\x60\x60.*?^\x60\x60\x60", "", top, flags=re.S | re.M)
    links = re.findall(r'(?<!!)\[[^\]\n]*]\(\s*<?(https://[^>\s)]+)', top)
    links += re.findall(r'<a\b[^>]*\bhref=["\x27]([^"\x27]+)', top, re.I)
    require(public["url"] in links, "README public download link")
    require("0.18-dev" in top and "Ledger 05" in top, "README public build")
    project = dict(re.findall(r'^config/(\w+)="([^"]+)"', texts[PROJECT], re.M))
    require(project["version"] == VERSION and project["build_id"] == BUILD, "project build")
    require(project["custom_user_dir_name"] == "Odlozene-spisy", "saved profile directory")
    for key in ("version", "build_id"):
        require("application/config/" + key in texts[OFFICE], "in-game build display: " + key)
    for key in ("file_version", "product_version"):
        require(f'application/{key}="0.19.0.6"' in texts[PRESETS], "Windows preset " + key)


def check_zip(path, record):
    require(path.stat().st_size == record["bytes"], "ZIP byte length")
    with path.open("rb") as stream:
        require(sha(stream) == record["sha256"], "ZIP SHA-256")
    with zipfile.ZipFile(path) as z:
        files = [entry for entry in z.infolist() if not entry.is_dir()]
        for entry in z.infolist():
            check_name(entry.filename.rstrip("/"))
            require(not stat.S_ISLNK(entry.external_attr >> 16), "ZIP symlink")
        expected = record["files"]
        require(len(files) == len(expected), "extra or missing ZIP members")
        prefix = "" if EXE in z.namelist() else files[0].filename.partition("/")[0] + "/"
        require({entry.filename for entry in files} == {prefix + f for f in expected}, "ZIP paths")
        for name, digest in expected.items():
            with z.open(prefix + name) as stream:
                require(sha(stream) == digest, "ZIP content " + name)
        start = z.read(prefix + INTRO).decode("utf-8-sig")
        has_version(start[:400], "ZIP startup guide")
        require(record["source"] in start, "ZIP source revision")
    print("PASS private ZIP", len(files), "files, CRC and SHA-256")


def self_test(manifest, archived, texts):
    def reject(label, check, *args):
        try:
            check(*args)
        except ValueError as exc:
            require(label in str(exc), "unexpected test error " + str(exc))
            print("PASS rejected", exc)
            return
        raise ValueError("negative test not detected: " + label)

    public = manifest["windows"]
    bad = texts.copy()
    bad["README.md"] = bad["README.md"].replace(public["url"], CODELOAD + "0" * 40)
    bad["README.md"] += "\n<!-- history -->\n[Old link](" + public["url"] + ")"
    reject("README public download link", check_docs, bad, public)
    bad = texts.copy()
    bad[PROJECT] = bad[PROJECT].replace('config/build_id="' + BUILD + '"', 'config/build_id="Field 01"')
    reject("project build", check_docs, bad, public)
    bad = copy.deepcopy(manifest)
    bad["private_candidate"]["build_id"] = "Field 01"
    reject("candidate build_id", check_manifest, bad, archived)
    bad = copy.deepcopy(manifest)
    bad["high_h_trial"]["files"][PCK] = bad["private_candidate"]["files"][PCK]
    reject("trial pack", check_trial, bad)
    bad["high_h_trial"]["files"][PCK] = manifest["high_h_trial"]["files"][PCK]
    bad["high_h_trial"]["files"][EXE] = bad["field02_archive"]["files"][EXE]
    reject("trial executable", check_trial, bad)
    bad = texts.copy()
    bad[PAGES[-1]] = bad[PAGES[-1]].replace(BUILD, "Field 01")
    reject(PAGES[-1], check_docs, bad, public)

def css_urls(source):
    return [next(x for x in group if x) for group in
            re.findall(r"""url\(\s*(?:"([^"]+)"|'([^']+)'|([^()\s]+))\s*\)""", source, re.I)]


class AtlasPage(HTMLParser):
    def __init__(self, path):
        super().__init__()
        self.ids, self.urls = set(), set()
        self.path = path
        self.source = read(path)
        self.feed(self.source)
        self.close()

    def handle_starttag(self, tag, raw):
        attrs = dict(raw)
        anchor = attrs.get("id") or (attrs.get("name") if tag == "a" else None)
        if anchor:
            require(anchor not in self.ids, f"{self.path} duplicate #{anchor}")
            self.ids.add(anchor)
        for key in ("href", "src", "poster", "xlink:href"):
            if key in attrs:
                require(attrs[key], f"{self.path} empty {key}")
                self.urls.add(attrs[key])
        if "srcset" in attrs:
            self.urls.update(p.strip().split()[0] for p in attrs["srcset"].split(",") if p.strip())
        self.urls.update(css_urls(attrs.get("style", "")))

    def handle_data(self, data):
        if self.lasttag == "style":
            self.urls.update(css_urls(data))


def model_links(page):
    # The offline viewer builds file paths and detail routes from embedded JSON.
    data = json.loads(read(ATLAS / "models-data.json"))
    raw = re.search(r'<script id="data" type="application/json">(.*?)</script>', page.source, re.S)
    require(raw and data == json.loads(raw[1]), "embedded model data")
    base = "../atlas-0.18/"
    for key, count in (("models", 189), ("items", 8), ("rooms", 61)):
        ids = [r["id"] for r in data[key]]
        require(ids == list(range(1, count + 1)), "atlas inventory " + key)
        page.ids.update(f"{key}-{n}" for n in ids)
    for r in data["models"]:
        page.urls.add("../../" + r["path"])
        page.urls.add("kit/models-%02d.jpg" % ((r["id"] - 1) // 36 + 1))
        for sub in ("before-modelsZ", "modelsZ"):
            for i in (0, 1):
                page.urls.add(f"{base}images/{sub}/{r['id']:03}-{i}.jpg")
    views = list(data["unplacedR5"])
    for room in data["rooms"]:
        page.urls.update(base + name for name in room["image"])
        views.extend(room["r5"])
    for v in views:
        for version in ("R4", "R5"):
            page.urls.add(f"{base}high-r5/images/{v['key']}-{version}-{v['tick']}.jpg")
    page.urls.update(("kit/finish1.jpg", "kit/finish2.jpg", "kit/before.jpg",
                      "kit/counter.jpg", "kit/cabinet.jpg"))
    for prefix, ref in re.findall(r'\blink\((baseline\+)?"([^"]+)"\s*,', page.source):
        page.urls.add((base if prefix else "") + ref)
    page.urls.update("../../" + ref for ref in re.findall(r'pathLink\("([^"]+)"', page.source))


def check_atlas():
    pages = {p.resolve(): AtlasPage(p) for p in ATLAS.rglob("*.html")}
    model_links(pages[ATLAS / "models.html"])
    pending = [(p, ref) for p, page in pages.items() for ref in page.urls]
    checked = set()
    while pending:
        parent, ref = pending.pop()
        url = urlsplit(ref)
        if url.scheme in ("https", "http", "mailto", "data") or ref.startswith("//"):
            continue
        require(not url.scheme, f"{parent}: non-portable link {ref}")
        target = (parent.parent / unquote(url.path)).resolve() if url.path else parent
        require(target.is_relative_to(ROOT), f"{parent}: outside repository {ref}")
        if target.is_dir():
            target /= "index.html"
        label = f"{parent.relative_to(ROOT)} -> {ref}"
        if target not in checked:
            require(target.is_file(), label)
            with target.open("rb") as stream:
                header = stream.read(80)
            require(header and not header.startswith(b"version https://git-lfs"), label + " empty or pointer")
            checked.add(target)
            if target.suffix == ".css":
                pending.extend((target, ref) for ref in css_urls(read(target)))
        if url.fragment and target.suffix in (".html", ".htm"):
            if target not in pages:
                pages[target] = AtlasPage(target)
            require(unquote(url.fragment) in pages[target].ids, "missing anchor " + label)
    print("PASS local atlas", len(pages), "HTML pages,", len(checked), "linked files")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--self-test", action="store_true")
    parser.add_argument("--package", type=Path, help="Local private Windows ZIP")
    args = parser.parse_args()
    manifest = json.loads(read("CURRENT.json"))
    archived = json.loads(read("docs/atlas-0.18/data/windows.json"))
    texts = {p: read(p) for p in (*PAGES, PROJECT, PRESETS, OFFICE)}
    check_manifest(manifest, archived)
    check_docs(texts, manifest["windows"])
    candidate = manifest["private_candidate"]
    check_trial(manifest)
    check_sources(candidate)
    check_atlas()
    if args.package:
        check_zip(args.package, candidate)
    else:
        print("SKIP private ZIP (supply --package to verify bytes)")
    if args.self_test:
        self_test(manifest, archived, texts)
    print("PASS", candidate["build"], "private /", PUBLIC, "public (offline)")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, KeyError, TypeError, subprocess.CalledProcessError, zipfile.BadZipFile) as exc:
        sys.exit(f"FAIL {exc}")
